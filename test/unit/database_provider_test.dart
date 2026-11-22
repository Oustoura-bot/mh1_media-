import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:drift/native.dart';
import '../../lib/data/datasources/local/drift/app_database.dart';
import '../../lib/data/providers/database_provider.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('DatabaseManager & databaseProvider Robust Lifecycle Tests', () {
    late AppDatabase testDb;

    setUp(() {
      DatabaseManager.resetForTesting();
      testDb = AppDatabase(NativeDatabase.memory());
      DatabaseManager.instance.setDatabaseForTesting(testDb);
    });

    tearDown(() async {
      await DatabaseManager.instance.close();
      DatabaseManager.resetForTesting();
    });

    test('DatabaseManager provides the exact same singleton instance', () {
      final db1 = DatabaseManager.instance.database;
      final db2 = DatabaseManager.instance.database;
      final db3 = getAppDatabaseInstance();

      expect(identical(db1, db2), isTrue);
      expect(identical(db1, db3), isTrue);
      expect(DatabaseManager.instance.isInitialized, isTrue);
    });

    test('initializeAsync and databaseAsync resolve to the singleton database instance', () async {
      final asyncDb1 = await DatabaseManager.instance.initializeAsync();
      final asyncDb2 = await DatabaseManager.instance.databaseAsync;
      final syncDb = DatabaseManager.instance.database;

      expect(identical(asyncDb1, testDb), isTrue);
      expect(identical(asyncDb2, testDb), isTrue);
      expect(identical(syncDb, testDb), isTrue);
    });

    test('Concurrent calls to initializeAsync await the same single initialization future', () async {
      final futures = await Future.wait([
        DatabaseManager.instance.initializeAsync(),
        DatabaseManager.instance.initializeAsync(),
        DatabaseManager.instance.databaseAsync,
      ]);

      expect(identical(futures[0], futures[1]), isTrue);
      expect(identical(futures[1], futures[2]), isTrue);
      expect(identical(futures[0], testDb), isTrue);
    });

    test('Riverpod databaseProvider exposes the singleton AppDatabase and triggers disposal on container dispose', () async {
      final container = ProviderContainer();

      final dbFromProvider = container.read(databaseProvider);
      expect(identical(dbFromProvider, testDb), isTrue);
      expect(DatabaseManager.instance.isInitialized, isTrue);

      container.dispose();
      // Allow async disposal event loop tick to finish
      await Future<void>.delayed(const Duration(milliseconds: 10));
      expect(DatabaseManager.instance.isInitialized, isFalse);
    });

    test('Riverpod asyncDatabaseProvider initializes asynchronously and disposes safely', () async {
      // Reset for testing async provider lifecycle
      final memoryDb = AppDatabase(NativeDatabase.memory());
      DatabaseManager.instance.setDatabaseForTesting(memoryDb);

      final container = ProviderContainer();
      final dbFromAsyncProvider = await container.read(asyncDatabaseProvider.future);

      expect(identical(dbFromAsyncProvider, memoryDb), isTrue);

      container.dispose();
      await Future<void>.delayed(const Duration(milliseconds: 10));
      expect(DatabaseManager.instance.isInitialized, isFalse);
    });

    test('verifyConnection returns true for functional database connection', () async {
      final isHealthy = await DatabaseManager.instance.verifyConnection();
      expect(isHealthy, isTrue);
    });

    test('safelyCloseDatabase safely closes connection and resets state idempotently', () async {
      expect(DatabaseManager.instance.isInitialized, isTrue);

      await safelyCloseDatabase();
      expect(DatabaseManager.instance.isInitialized, isFalse);

      // Calling close a second time should not throw
      await expectLater(safelyCloseDatabase(), completes);
    });
  });
}
