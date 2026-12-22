import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/services/connectivity_service.dart';
import '../../core/enums/cefr_level.dart';
import '../../domain/models/session_models.dart';
import '../../core/services/local_session_service.dart';
import '../../core/services/supabase_account_store.dart';
import '../../core/services/supabase_auth_client.dart';
import '../../data/datasources/local/drift/app_database.dart';
import '../../data/providers/database_provider.dart';
import '../../data/repositories/placement_sync.dart';
import '../../data/repositories/supabase_progress_sync.dart';

final localSessionServiceProvider = Provider<LocalSessionService>((ref) {
  return LocalSessionService();
});

/// نتيجة محاولة إنشاء الحساب السحابي مع التسجيل المحلي.
class CloudSignupResult {
  const CloudSignupResult({
    required this.session,
    this.needsEmailConfirmation = false,
    this.cloudErrorAr,
  });

  final ActiveUserSession session;

  /// true إلا كان الحساب السحابي كيتسنى تأكيد الإيميل.
  final bool needsEmailConfirmation;

  /// رسالة عربية ملي فشل الاتصال بالسحابة (الحساب المحلي كيبقى خدام).
  final String? cloudErrorAr;
}

class SessionNotifier extends StateNotifier<ActiveUserSession> {
  final LocalSessionService _service;

  SessionNotifier(this._service)
      : super(const ActiveUserSession(status: LocalSessionStatus.newUser)) {
    init();
  }

  Future<void> init() async {
    final session = await _service.restoreSession();
    state = session;
  }

  Future<ActiveUserSession> startGuest() async {
    final session = await _service.startGuestSession();
    state = session;
    return session;
  }

  /// تسجيل حساب محلي (كيتخدم بلا إنترنت)، ومن بعد محاولة حساب سحابي بنفس المعلومات.
  /// إلا طلب السيرفر تأكيد الإيميل، الحساب المحلي كيبقى خدام والواجهة كتوري
  /// «أكّد الإيميل ومن بعد دخل».
  Future<CloudSignupResult> register({
    required String displayName,
    String email = '',
    String password = '',
    int dailyMinutes = 15,
    int totalDays = 60,
  }) async {
    final session = await _service.registerLocalUser(
      displayName: displayName,
      email: email,
      password: password,
      dailyMinutes: dailyMinutes,
      totalDays: totalDays,
    );
    state = session;

    final client = SupabaseAuthClient.instance;
    if (!client.isEnabled || email.trim().isEmpty || password.isEmpty) {
      return CloudSignupResult(session: session);
    }
    // بلا إنترنت: ما كنتسناوش الشبكة، الحساب المحلي كيبقى خدام.
    if (!await ConnectivityService().hasInternetConnection()) {
      return CloudSignupResult(session: session);
    }

    try {
      final account = await client.signUp(
        email: email,
        password: password,
        displayName: displayName,
      );
      if (account.isSignedIn) {
        await SupabaseAccountStore.save(account);
        return CloudSignupResult(session: session);
      }
      // تأكيد الإيميل مفعّل: ما كاينش جلسة دابا.
      return CloudSignupResult(session: session, needsEmailConfirmation: true);
    } on SupabaseAuthException catch (e) {
      return CloudSignupResult(session: session, cloudErrorAr: e.messageAr);
    } catch (_) {
      // بلا إنترنت: الحساب المحلي كيبقى خدام.
      return CloudSignupResult(session: session);
    }
  }

  /// تسجيل الدخول: محلياً أولاً (باش يخدم بلا إنترنت)، ومن بعد السحابة.
  /// إلا ما كانش حساب محلي بهاد الإيميل (مثلاً بعد مسح التطبيق) كنصاوبو
  /// من الحساب السحابي وكنجيبو التقدم من السيرفر.
  Future<ActiveUserSession> loginWithEmailPassword({
    required String email,
    required String password,
  }) async {
    ActiveUserSession? localSession;
    Object? localError;
    try {
      localSession = await _service.loginWithEmailPassword(
        email: email,
        password: password,
      );
    } catch (e) {
      localError = e;
    }

    final client = SupabaseAuthClient.instance;
    if (!client.isEnabled) {
      if (localSession != null) {
        state = localSession;
        return localSession;
      }
      throw _asAuthException(localError);
    }

    // الحساب المحلي صحيح: كندخلو دغيا بلا ما نسنو الشبكة، والحساب السحابي
    // والمزامنة كيدورو فالخلفية.
    if (localSession != null) {
      state = localSession;
      unawaited(_syncCloudInBackground(email: email, password: password));
      return localSession;
    }

    // ما كاينش حساب محلي (مثلاً بعد مسح التطبيق): خاصنا السحابة باش نعاودو نبنيوه.
    if (!await ConnectivityService().hasInternetConnection()) {
      throw _asAuthException(localError,
          fallback: 'تعذر الاتصال بالسيرفر، تحقق من الإنترنت');
    }

    SupabaseAccount account;
    try {
      account = await client.signIn(email: email, password: password);
    } on SupabaseAuthException catch (e) {
      // أخطاء السحابة كتوصل للشاشة كرسالة مفهومة، ماشي كاستثناء خام.
      throw LocalAuthException(_cloudLoginMessageAr(e), code: e.code);
    } catch (_) {
      throw localError is LocalAuthException
          ? localError
          : const LocalAuthException('تعذر الاتصال بالسيرفر، تحقق من الإنترنت');
    }

    // مسح التطبيق: ما كاينش حساب محلي، كنصاوبو واحد من الحساب السحابي.
    final ActiveUserSession activeSession = localSession ??
        await _restoreLocalProfileFromCloud(
          account: account,
          email: email,
          password: password,
        );

    state = activeSession;
    await SupabaseAccountStore.save(account);
    await _adoptAccountName(client, account, activeSession.profile?.userId);
    await syncNow(account: account, userId: activeSession.profile?.userId);
    return activeSession;
  }

  /// كيدير الدخول السحابي والمزامنة فالخلفية بلا ما يعطّل الواجهة.
  /// أي فشل كيتسكت (بلا إنترنت، السيرفر طايح...) والتطبيق كيبقى محلياً.
  Future<void> _syncCloudInBackground({
    required String email,
    required String password,
  }) async {
    try {
      final client = SupabaseAuthClient.instance;
      final account = await client.signIn(email: email, password: password);
      await SupabaseAccountStore.save(account);
      await _adoptAccountName(client, account, state.profile?.userId);
      await syncNow(account: account, userId: state.profile?.userId);
    } catch (_) {
      // ما كاين ما نديرو: الحساب المحلي هو الأساس.
    }
  }

  /// كيصاوب حساب محلي من الحساب السحابي (بعد مسح التطبيق ولا جهاز جديد).
  Future<ActiveUserSession> _restoreLocalProfileFromCloud({
    required SupabaseAccount account,
    required String email,
    required String password,
  }) async {
    final name = await SupabaseAuthClient.instance.fetchDisplayName(account: account);

    final existing = (await _service.getAllSavedProfiles())
        .where((p) => p.email.trim().toLowerCase() == email.trim().toLowerCase())
        .toList();
    if (existing.isNotEmpty) {
      // الحساب كاين محلياً بكلمة مرور قديمة: السيرفر هو المرجع دابا.
      final profile = existing.first;
      await _service.updateLocalPasswordForUser(
        userId: profile.userId,
        password: password,
      );
      final session = await _service.loginLocalUser(profile.userId);
      if (session != null) return session;
    }

    return _service.registerLocalUser(
      displayName: name.isEmpty ? 'المتعلم' : name,
      email: email,
      password: password,
    );
  }

  /// كيجيب الاسم من الحساب السحابي إلا كان مختلف على المحلي.
  Future<void> _adoptAccountName(
    SupabaseAuthClient client,
    SupabaseAccount account,
    String? userId,
  ) async {
    if (userId == null || userId.isEmpty) return;
    final accountName = await client.fetchDisplayName(account: account);
    final profile = state.profile;
    if (accountName.isEmpty || profile == null) return;
    if (profile.displayName.trim() == accountName) return;

    final updated = profile.copyWith(displayName: accountName);
    await _service.saveUserProfile(updated);
    state = ActiveUserSession(
      status: state.status,
      profile: updated,
      activeSessionToken: state.activeSessionToken,
    );
  }

  /// كيجدد رمز الوصول إلا كان خاصو. كيرجع false إلا سالات الجلسة
  /// (فهاد الحالة كنرجعو لشاشة الدخول بلا ما نمسحو التقدم المحلي).
  Future<bool> ensureCloudSessionFresh() async {
    final account = await SupabaseAccountStore.load();
    if (account == null) return false;
    if (account.accessToken.isEmpty && account.refreshToken.isEmpty) return false;
    if (account.accessToken.isNotEmpty && account.refreshToken.isEmpty) {
      return true;
    }

    try {
      final renewed =
          await SupabaseAuthClient.instance.refreshSession(account.refreshToken);
      await SupabaseAccountStore.save(renewed);
      return true;
    } catch (_) {
      await SupabaseAccountStore.clear();
      return false;
    }
  }

  /// مزامنة كاملة: جيب من السيرفر، ادمج، ومن بعد رفع.
  Future<void> syncNow({SupabaseAccount? account, String? userId}) async {
    final resolvedAccount = account ?? await SupabaseAccountStore.load();
    final resolvedUserId = userId ?? state.profile?.userId;
    if (resolvedAccount == null || resolvedUserId == null) return;
    if (!resolvedAccount.isSignedIn) return;

    try {
      final AppDatabase db = await DatabaseManager.instance.databaseAsync;
      final sync = SupabaseProgressSync(db);

      // 1) جيب من السيرفر ودمج «الأكبر كيربح» فالتقدم اليومي والدروس وبطاقات لايتنر.
      await sync.pull(account: resolvedAccount, userId: resolvedUserId);

      // 2) نفس الشي لاختبار تحديد المستوى (محفوظ فالإعدادات المحلية).
      final placement = PlacementSync();
      await placement.pull(account: resolvedAccount, userId: resolvedUserId);

      // 3) رفع النسخة المدمجة، باش الجوج يبقاو متساويين.
      await sync.push(account: resolvedAccount, userId: resolvedUserId);
      await placement.push(account: resolvedAccount, userId: resolvedUserId);
    } catch (_) {
      // بلا إنترنت ولا السيرفر طايح: التطبيق كيبقى خدام محلياً.
    }
  }

  Future<bool> login(String userId) async {
    final session = await _service.loginLocalUser(userId);
    if (session != null) {
      state = session;
      return true;
    }
    return false;
  }

  Future<void> markPlacementCompleted(CefrLevel finalLevel) async {
    final updated = await _service.markPlacementCompleted(finalLevel);
    if (updated != null) {
      state = ActiveUserSession(
        status: updated.isGuest ? LocalSessionStatus.guest : LocalSessionStatus.localUser,
        profile: updated,
        activeSessionToken: state.activeSessionToken,
      );
    }
  }

  Future<void> signOut() async {
    final account = await SupabaseAccountStore.load();
    if (account != null && account.isSignedIn) {
      try {
        await SupabaseAuthClient.instance.signOut(account);
      } catch (_) {
        // ما كاين ما نديرو.
      }
    }
    await SupabaseAccountStore.clear();
    await _service.signOut();
    state = const ActiveUserSession(status: LocalSessionStatus.signedOut);
  }

  Future<void> deleteAccount() async {
    await SupabaseAccountStore.clear();
    await _service.deleteCurrentUserData();
    state = const ActiveUserSession(status: LocalSessionStatus.newUser);
  }

  Future<void> updateProfile(LocalUserProfile updated) async {
    await _service.saveUserProfile(updated);
    state = ActiveUserSession(
      status: state.status,
      profile: updated,
      activeSessionToken: state.activeSessionToken,
    );
  }
}

/// رسالة مفهومة لخطأ دخول سحابي، وفيها الطريق الصحيح للمستخدم.
String _cloudLoginMessageAr(SupabaseAuthException error) {
  final status = error.statusCode;
  final code = error.code ?? '';
  if (code == 'email_not_confirmed') {
    return 'الحساب ديالك مازال ما تأكدش. شوف الإيميل ديالك وكليكي على الرابط، '
        'ولا صيفط رابط جديد.';
  }
  if (status == 400 || status == 401 || code == 'invalid_credentials') {
    return 'الإيميل ولا كلمة المرور ما تطابقوش. تحقق منهم، ولا استعمل '
        '«نسيت كلمة المرور» باش تصاوب كلمة جديدة.';
  }
  if (error.messageAr.trim().isNotEmpty) return error.messageAr;
  return 'تعذر تسجيل الدخول دابا. تحقق من الإنترنت وعاود المحاولة.';
}

/// كتحول أي خطأ غير متوقع لخطأ دخول مقروء، وكتسجل النوع الحقيقي فالسجل
/// باش نعرفو شنو وقع بدل «خطأ غير متوقع» بلا سبب.
LocalAuthException _asAuthException(
  Object? error, {
  String fallback = 'تعذر تسجيل الدخول محلياً',
}) {
  if (error is LocalAuthException) return error;
  if (error != null) {
    // السجل كيحمل النوع الحقيقي، والشاشة كتاخد رسالة إنسانية بلا مصطلحات.
    debugPrint('Local login failed: ${error.runtimeType}: $error');
  }
  return LocalAuthException(fallback);
}

final sessionProvider = StateNotifierProvider<SessionNotifier, ActiveUserSession>((ref) {
  final service = ref.watch(localSessionServiceProvider);
  return SessionNotifier(service);
});

final savedProfilesProvider = FutureProvider<List<LocalUserProfile>>((ref) async {
  final service = ref.watch(localSessionServiceProvider);
  return service.getAllSavedProfiles();
});
