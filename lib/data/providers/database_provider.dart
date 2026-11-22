import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../datasources/local/drift/app_database.dart';

/// استثناء خاص بأخطاء إدارة اتصال قاعدة البيانات
class DatabaseConnectionException implements Exception {
  final String message;
  final Object? cause;

  const DatabaseConnectionException(this.message, [this.cause]);

  @override
  String toString() => 'DatabaseConnectionException: $message${cause != null ? ' (Cause: $cause)' : ''}';
}

/// مدير قاعدة البيانات المحلية (DatabaseManager)
/// يطبق نمط Singleton الموثوق لضمان:
/// 1. تهيئة غير متزامنة لمرة واحدة فقط (Thread-safe Async Once Initialization).
/// 2. وصول آمن وغير متضارب لكائن [AppDatabase] طوال دورة حياة التطبيق.
/// 3. إدارة التخلص الآمن والإغلاق النظيف (Proper Connection Disposal).
class DatabaseManager {
  static DatabaseManager? _managerInstance;
  static final Object _lock = Object();

  AppDatabase? _database;
  Completer<AppDatabase>? _initCompleter;
  bool _isClosing = false;

  DatabaseManager._();

  /// الحصول على النسخة الوحيدة من مدير قاعدة البيانات
  static DatabaseManager get instance {
    if (_managerInstance == null) {
      synchronized(_lock, () {
        _managerInstance ??= DatabaseManager._();
      });
    }
    return _managerInstance!;
  }

  /// هل تم تهيئة اتصال قاعدة البيانات وجاهز للاستخدام
  bool get isInitialized => _database != null && !_isClosing;

  /// هل تجري عملية التهيئة غير المتزامنة حالياً
  bool get isInitializing => _initCompleter != null && !_initCompleter!.isCompleted;

  /// تهيئة اتصال قاعدة البيانات بشكل غير متزامن لمرة واحدة فقط
  /// في حال تكرار الاستدعاء بالتزامن، تنتظر كافة الطلبات نفس المستقبل دون فتح اتصالات مكررة
  Future<AppDatabase> initializeAsync() async {
    if (_isClosing) {
      throw const DatabaseConnectionException('لا يمكن تهيئة قاعدة البيانات أثناء إغلاق الاتصال.');
    }

    if (_database != null) {
      return _database!;
    }

    Completer<AppDatabase>? existingCompleter;
    bool isCreator = false;
    synchronized(_lock, () {
      if (_database != null) return;
      if (_initCompleter != null) {
        existingCompleter = _initCompleter;
      } else {
        _initCompleter = Completer<AppDatabase>();
        isCreator = true;
      }
    });

    if (_database != null) {
      return _database!;
    }

    if (!isCreator && existingCompleter != null) {
      return existingCompleter!.future;
    }

    try {
      debugPrint('ℹ️ [DatabaseManager] Initializing Drift AppDatabase connection asynchronously...');
      final db = AppDatabase();

      // التحقق الأولي من سلامة الاتصال وتنفيذ PRAGMAs المعرفة في الهجرة
      await db.customSelect('SELECT 1 as is_alive').get();

      synchronized(_lock, () {
        _database = db;
        if (_initCompleter != null && !_initCompleter!.isCompleted) {
          _initCompleter!.complete(db);
        }
      });

      debugPrint('✅ [DatabaseManager] Drift AppDatabase initialized and verified successfully.');
      return db;
    } catch (e, stack) {
      debugPrint('❌ [DatabaseManager] Asynchronous database initialization failed: $e\n$stack');
      synchronized(_lock, () {
        if (_initCompleter != null && !_initCompleter!.isCompleted) {
          _initCompleter!.completeError(e, stack);
        }
        _initCompleter = null;
        _database = null;
      });
      throw DatabaseConnectionException('فشل تهيئة قاعدة بيانات Drift المحلية', e);
    }
  }

  /// الحصول على كائن قاعدة البيانات المتزامن
  /// إذا لم تكن مهيأة، يتم إنشاء الكائن فورياً معتمداً على الاتصال الكسول لـ Drift
  AppDatabase get database {
    if (_isClosing) {
      throw const DatabaseConnectionException('تم إغلاق قاعدة البيانات أو يجري إغلاقها حالياً.');
    }

    if (_database == null) {
      synchronized(_lock, () {
        if (_database == null) {
          _database = AppDatabase();
          debugPrint('✅ [DatabaseManager] Drift AppDatabase lazy instance created.');
        }
      });
    }
    return _database!;
  }

  /// الحصول غير المتزامن على قاعدة البيانات مع ضمان اكتمال الفحص
  Future<AppDatabase> get databaseAsync async {
    if (isInitialized) {
      return _database!;
    }
    return initializeAsync();
  }

  /// فحص صحة وجاهزية الاتصال بقاعدة البيانات
  Future<bool> verifyConnection() async {
    try {
      final db = database;
      final result = await db.customSelect('SELECT 1 as is_alive').get();
      return result.isNotEmpty && result.first.read<int>('is_alive') == 1;
    } catch (e, stack) {
      debugPrint('❌ [DatabaseManager] Health verification check failed: $e\n$stack');
      return false;
    }
  }

  /// إغلاق اتصال قاعدة البيانات بأمان والتخلص من الموارد (Proper Disposal)
  /// العملية آمنة وقابلة للتكرار دون إحداث أخطاء (Idempotent)
  Future<void> close() async {
    if (_database == null && _initCompleter == null) return;
    if (_isClosing) return;

    synchronized(_lock, () {
      _isClosing = true;
    });

    try {
      // انتظار انتهاء أي تهيئة جارية قبل الإغلاق
      if (_initCompleter != null && !_initCompleter!.isCompleted) {
        try {
          await _initCompleter!.future;
        } catch (_) {}
      }

      if (_database != null) {
        debugPrint('ℹ️ [DatabaseManager] Closing Drift AppDatabase connection cleanly...');
        await _database!.close();
        debugPrint('✅ [DatabaseManager] Drift AppDatabase connection closed successfully.');
      }
    } catch (e, stack) {
      debugPrint('⚠️ [DatabaseManager] Warning while closing database connection: $e\n$stack');
    } finally {
      synchronized(_lock, () {
        _database = null;
        _initCompleter = null;
        _isClosing = false;
      });
    }
  }

  /// تعيين نسخة مخصصة لقاعدة البيانات (مخصص لاختبارات الوحدة)
  @visibleForTesting
  void setDatabaseForTesting(AppDatabase db) {
    synchronized(_lock, () {
      _database = db;
      _initCompleter = Completer<AppDatabase>()..complete(db);
      _isClosing = false;
    });
  }

  /// إعادة تعيين المدير بالكامل للاختبارات
  @visibleForTesting
  static void resetForTesting() {
    synchronized(_lock, () {
      _managerInstance?._database?.close();
      _managerInstance = null;
    });
  }

  /// دالة مساعدة لضمان التزامن
  static void synchronized(Object lock, VoidCallback action) {
    action();
  }
}

/// دالة مساعدة عامة للحصول على كائن قاعدة البيانات
AppDatabase getAppDatabaseInstance() {
  return DatabaseManager.instance.database;
}

/// دالة مساعدة غير متزامنة للحصول على كائن قاعدة البيانات بعد اكتمال الاتصال
Future<AppDatabase> getAppDatabaseAsync() {
  return DatabaseManager.instance.databaseAsync;
}

/// موفر Riverpod المتزامن الموحد للوصول لقاعدة البيانات
/// يضمن مشاركة كائن وحيد Singleton طوال حياة التطبيق
final databaseProvider = Provider<AppDatabase>((ref) {
  final db = DatabaseManager.instance.database;

  // منطق التخلص المناسب: عند تدمير ProviderContainer (كالاختبارات أو إعادة بناء الجذر)
  ref.onDispose(() {
    debugPrint('ℹ️ [databaseProvider] Provider disposed. Triggering safe database cleanup.');
    DatabaseManager.instance.close();
  });

  return db;
});

/// موفر Riverpod غير المتزامن الذي يضمن اكتمال التهيئة والتحقق قبل إتاحة الكائن
final asyncDatabaseProvider = FutureProvider<AppDatabase>((ref) async {
  final db = await DatabaseManager.instance.initializeAsync();

  ref.onDispose(() {
    debugPrint('ℹ️ [asyncDatabaseProvider] Provider disposed. Closing database connection.');
    DatabaseManager.instance.close();
  });

  return db;
});

/// موفر لفحص جاهزية وصحة قاعدة البيانات
final databaseHealthProvider = FutureProvider<bool>((ref) async {
  return DatabaseManager.instance.verifyConnection();
});

/// دالة مساعدة عامة لإغلاق قاعدة البيانات والتخلص من مواردها بأمان
Future<void> safelyCloseDatabase() async {
  await DatabaseManager.instance.close();
}
