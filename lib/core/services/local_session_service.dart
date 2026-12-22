import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';
import '../enums/cefr_level.dart';
import 'password_hasher.dart';
import '../../domain/models/session_models.dart';

/// استثناء مصادقة محلية واضح باللغة العربية
class LocalAuthException implements Exception {
  final String messageAr;

  /// رمز تقني اختياري (مثلاً `email_not_confirmed`) باش الواجهة تعرف شنو
  /// تعرض: رسالة، ولا رسالة + زر «صيفط رابط التأكيد مرة أخرى».
  final String? code;

  const LocalAuthException(this.messageAr, {this.code});

  @override
  String toString() => messageAr;
}

/// خدمة الجلسة المحلية (Local Session Service)
/// تدير حالة المستخدم دون اتصال: جديد، ضيف، مستخدم محلي، أو مسجل خروج
/// مع التحقق من البريد وكلمة المرور ومنع تكرار البريد محلياً.
class LocalSessionService {
  static const String _keyCurrentUserId = 'ej60_session_active_user_id';
  static const String _keyRepoActiveUserId = 'ej60_active_user_id';
  static const String _keySessionStatus = 'ej60_session_current_status';
  static const String _keyProfilePrefix = 'ej60_local_profile_';
  static const String _keyProfilesList = 'ej60_saved_profiles_list';

  static final LocalSessionService _instance = LocalSessionService._internal();
  factory LocalSessionService() => _instance;
  LocalSessionService._internal();

  SharedPreferences? _prefs;

  Future<SharedPreferences> _getPrefs() async {
    _prefs ??= await SharedPreferences.getInstance();
    return _prefs!;
  }

  /// دالة تجزئة محلية حتمية لكلمة المرور (بدون تخزين كلمة المرور كنص صريح)
  /// الدالة القديمة: تُستعمل فقط للتحقق من حسابات قديمة وترحيلها إلى PBKDF2.
  static String legacyHashPassword(String password) {
    if (password.isEmpty) return '';
    final bytes = utf8.encode('ej60_salt::$password');
    int h1 = 0x811c9dc5;
    int h2 = 0x9e3779b9;
    for (final b in bytes) {
      h1 ^= b;
      h1 = (h1 * 0x01000193) & 0x7fffffff;
      h2 = ((h2 << 5) - h2 + b) & 0x7fffffff;
    }
    return '${h1.toRadixString(16)}_${h2.toRadixString(16)}_${bytes.length}';
  }

  /// التحقق من صيغة البريد الإلكتروني
  static bool isValidEmail(String email) {
    final trimmed = email.trim();
    return RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(trimmed);
  }

  /// فحص حالة الجلسة عند بدء تشغيل التطبيق
  Future<ActiveUserSession> restoreSession() async {
    final prefs = await _getPrefs();
    final statusStr = prefs.getString(_keySessionStatus);
    final activeUserId = prefs.getString(_keyCurrentUserId);

    if (statusStr == null || activeUserId == null || activeUserId.isEmpty) {
      return const ActiveUserSession(status: LocalSessionStatus.newUser);
    }

    if (statusStr == 'signedOut') {
      return const ActiveUserSession(status: LocalSessionStatus.signedOut);
    }

    final profile = await getUserProfile(activeUserId);
    if (profile == null) {
      return const ActiveUserSession(status: LocalSessionStatus.newUser);
    }

    final now = DateTime.now();
    final updated = profile.copyWith(lastOpenedAt: now, lastActiveAt: now);
    await saveUserProfile(updated);
    await prefs.setString(_keyRepoActiveUserId, updated.userId);

    final status = profile.isGuest ? LocalSessionStatus.guest : LocalSessionStatus.localUser;
    return ActiveUserSession(status: status, profile: updated);
  }

  /// بدء جلسة كضيف (Guest Mode) بمعرف فريد دائم
  Future<ActiveUserSession> startGuestSession() async {
    final prefs = await _getPrefs();
    final guestId = 'gst_${const Uuid().v4().substring(0, 8)}';
    final now = DateTime.now();

    final profile = LocalUserProfile(
      userId: guestId,
      displayName: 'ضيف المتعلم',
      createdAt: now,
      lastActiveAt: now,
      lastOpenedAt: now,
      isGuest: true,
      placementCompleted: false,
    );

    await saveUserProfile(profile);
    await prefs.setString(_keyCurrentUserId, guestId);
    await prefs.setString(_keyRepoActiveUserId, guestId);
    await prefs.setString(_keySessionStatus, 'guest');

    return ActiveUserSession(status: LocalSessionStatus.guest, profile: profile);
  }

  /// تسجيل مستخدم محلي جديد (Local Register) مع منع تكرار البريد الإلكتروني
  Future<ActiveUserSession> registerLocalUser({
    required String displayName,
    String email = '',
    String password = '',
    int dailyMinutes = 15,
    int totalDays = 60,
  }) async {
    final prefs = await _getPrefs();
    final normalizedEmail = email.trim().toLowerCase();

    if (normalizedEmail.isNotEmpty) {
      if (!isValidEmail(normalizedEmail)) {
        throw const LocalAuthException('صيغة البريد الإلكتروني غير صحيحة');
      }
      final existingProfiles = await getAllSavedProfiles();
      final duplicate = existingProfiles.any(
        (p) => p.email.trim().toLowerCase() == normalizedEmail,
      );
      if (duplicate) {
        throw const LocalAuthException('هذا البريد الإلكتروني مسجل مسبقاً، يمكنك تسجيل الدخول');
      }
    }

    if (password.isNotEmpty && password.length < 6) {
      throw const LocalAuthException('يجب أن تتكون كلمة المرور من 6 أحرف على الأقل');
    }

    final userId = 'usr_${const Uuid().v4().substring(0, 8)}';
    final now = DateTime.now();

    final profile = LocalUserProfile(
      userId: userId,
      displayName: displayName.trim().isNotEmpty ? displayName.trim() : 'المتعلم',
      email: normalizedEmail,
      passwordHash: password.isNotEmpty ? PasswordHasher.hash(password) : '',
      createdAt: now,
      lastActiveAt: now,
      lastOpenedAt: now,
      dailyMinutes: dailyMinutes,
      totalDays: totalDays,
      isGuest: false,
      placementCompleted: false,
    );

    await saveUserProfile(profile);
    await prefs.setString(_keyCurrentUserId, userId);
    await prefs.setString(_keyRepoActiveUserId, userId);
    await prefs.setString(_keySessionStatus, 'localUser');

    final profiles = prefs.getStringList(_keyProfilesList) ?? [];
    if (!profiles.contains(userId)) {
      profiles.add(userId);
      await prefs.setStringList(_keyProfilesList, profiles);
    }

    return ActiveUserSession(status: LocalSessionStatus.localUser, profile: profile);
  }

  /// تسجيل الدخول بالبريد الإلكتروني وكلمة المرور محلياً
  Future<ActiveUserSession> loginWithEmailPassword({
    required String email,
    required String password,
  }) async {
    final normalizedEmail = email.trim().toLowerCase();
    if (normalizedEmail.isEmpty || password.isEmpty) {
      throw const LocalAuthException('يرجى إدخال البريد الإلكتروني وكلمة المرور');
    }
    if (!isValidEmail(normalizedEmail)) {
      throw const LocalAuthException('يرجى إدخال بريد إلكتروني صحيح');
    }

    final profiles = await getAllSavedProfiles();
    final matched = profiles.where(
      (p) => p.email.trim().toLowerCase() == normalizedEmail,
    );

    if (matched.isEmpty) {
      throw const LocalAuthException('لم يتم العثور على حساب محلي بهذا البريد الإلكتروني');
    }

    final target = matched.first;
    if (target.passwordHash.isNotEmpty) {
      final stored = target.passwordHash;
      final ok = PasswordHasher.isModern(stored)
          ? PasswordHasher.verify(password, stored)
          : stored == legacyHashPassword(password);
      if (!ok) {
        throw const LocalAuthException('كلمة المرور غير صحيحة، يرجى التحقق والمحاولة مجدداً');
      }
      // ترحيل الحساب القديم إلى التجزئة الجديدة عند أول دخول ناجح
      if (!PasswordHasher.isModern(stored)) {
        await saveUserProfile(
          target.copyWith(passwordHash: PasswordHasher.hash(password)),
        );
      }
    }

    final session = await loginLocalUser(target.userId);
    if (session == null) {
      throw const LocalAuthException('تعذر فتح الحساب المحلي');
    }
    return session;
  }

  /// كيحدّث كلمة المرور المحلية لكاع الحسابات اللي عندهم هاد الإيميل.
  /// كيتنادى بعد إعادة تعيين كلمة المرور فالسيرفر، باش الدخول المحلي
  /// (بلا إنترنت) يقبل الكلمة الجديدة.
  Future<bool> updateLocalPasswordByEmail({
    required String email,
    required String password,
  }) async {
    final normalizedEmail = email.trim().toLowerCase();
    if (normalizedEmail.isEmpty || password.isEmpty) return false;

    final profiles = await getAllSavedProfiles();
    final matched = profiles.where(
      (p) => p.email.trim().toLowerCase() == normalizedEmail,
    );
    if (matched.isEmpty) return false;

    final hash = PasswordHasher.hash(password);
    for (final profile in matched) {
      await saveUserProfile(profile.copyWith(passwordHash: hash));
    }
    return true;
  }

  /// كيحدّث كلمة المرور المحلية لحساب واحد بمعرّفه.
  Future<bool> updateLocalPasswordForUser({
    required String userId,
    required String password,
  }) async {
    if (userId.isEmpty || password.isEmpty) return false;
    final profile = await getUserProfile(userId);
    if (profile == null) return false;
    await saveUserProfile(profile.copyWith(passwordHash: PasswordHasher.hash(password)));
    return true;
  }

  /// تسجيل الدخول إلى حساب محلي موجود عبر معرفه (Profile Switcher)
  Future<ActiveUserSession?> loginLocalUser(String userId) async {
    final profile = await getUserProfile(userId);
    if (profile == null) return null;

    final prefs = await _getPrefs();
    final now = DateTime.now();
    final updated = profile.copyWith(lastOpenedAt: now, lastActiveAt: now);
    await saveUserProfile(updated);

    await prefs.setString(_keyCurrentUserId, userId);
    await prefs.setString(_keyRepoActiveUserId, userId);
    await prefs.setString(
      _keySessionStatus,
      updated.isGuest ? 'guest' : 'localUser',
    );

    return ActiveUserSession(
      status: updated.isGuest ? LocalSessionStatus.guest : LocalSessionStatus.localUser,
      profile: updated,
    );
  }

  /// تعليم اختبار تحديد المستوى كمكتمل في الملف النشط
  Future<LocalUserProfile?> markPlacementCompleted(CefrLevel finalLevel) async {
    final prefs = await _getPrefs();
    final activeUserId = prefs.getString(_keyCurrentUserId);
    if (activeUserId == null || activeUserId.isEmpty) return null;

    final profile = await getUserProfile(activeUserId);
    if (profile == null) return null;

    final updated = profile.copyWith(
      placementCompleted: true,
      currentCefrLevel: finalLevel,
      lastActiveAt: DateTime.now(),
    );
    await saveUserProfile(updated);
    return updated;
  }

  /// تسجيل الخروج (لا يحذف بيانات المستخدم بل يتيح التبديل أو الدخول كضيف)
  Future<void> signOut() async {
    final prefs = await _getPrefs();
    await prefs.setString(_keySessionStatus, 'signedOut');
  }

  /// جلب الملف الشخصي لمستخدم محدد
  Future<LocalUserProfile?> getUserProfile(String userId) async {
    final prefs = await _getPrefs();
    final raw = prefs.getString('$_keyProfilePrefix$userId');
    if (raw == null || raw.isEmpty) return null;

    try {
      final map = jsonDecode(raw) as Map<String, dynamic>;
      return LocalUserProfile.fromMap(map);
    } catch (_) {
      return null;
    }
  }

  /// حفظ وتحديث الملف الشخصي
  Future<void> saveUserProfile(LocalUserProfile profile) async {
    final prefs = await _getPrefs();
    await prefs.setString('$_keyProfilePrefix${profile.userId}', jsonEncode(profile.toMap()));
  }

  /// جلب قائمة جميع الحسابات المحلية على هذا الجهاز
  Future<List<LocalUserProfile>> getAllSavedProfiles() async {
    final prefs = await _getPrefs();
    // قارئ متسامح: إلا كان المفتاح مكتوب بصيغة أخرى (نص ولا لائحة مختلطة)،
    // ما كنخليوهش يطيّح تسجيل الدخول كامل.
    late final List<String> userIds;
    try {
      userIds = prefs.getStringList(_keyProfilesList) ?? const <String>[];
    } catch (_) {
      final raw = prefs.get(_keyProfilesList);
      if (raw is List) {
        userIds = raw.map((value) => value.toString()).toList(growable: false);
      } else {
        userIds = const <String>[];
      }
    }
    final List<LocalUserProfile> list = [];

    for (final id in userIds) {
      final p = await getUserProfile(id);
      if (p != null) list.add(p);
    }
    return list;
  }

  /// حذف بيانات المستخدم الحالي بالكامل دون مسح المحتوى العام
  Future<void> deleteCurrentUserData() async {
    final prefs = await _getPrefs();
    final currentId = prefs.getString(_keyCurrentUserId);
    if (currentId != null) {
      await prefs.remove('$_keyProfilePrefix$currentId');
      final profiles = prefs.getStringList(_keyProfilesList) ?? [];
      profiles.remove(currentId);
      await prefs.setStringList(_keyProfilesList, profiles);
    }
    await prefs.remove(_keyCurrentUserId);
    await prefs.remove(_keyRepoActiveUserId);
    await prefs.setString(_keySessionStatus, 'newUser');
  }
}
