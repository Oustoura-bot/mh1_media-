import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/enums/cefr_level.dart';
import '../../domain/models/session_models.dart';
import '../../core/services/local_session_service.dart';
import '../../core/services/supabase_account_store.dart';
import '../../core/services/supabase_auth_client.dart';
import '../../data/datasources/local/drift/app_database.dart';
import '../../data/providers/database_provider.dart';
import '../../data/repositories/supabase_progress_sync.dart';

final localSessionServiceProvider = Provider<LocalSessionService>((ref) {
  return LocalSessionService();
});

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

  Future<ActiveUserSession> register({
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
    await _registerCloudAccount(
      email: email,
      password: password,
      displayName: displayName,
    );
    return session;
  }

  /// كيصاوب حساب سحابي بنفس المعلومات، بلا ما يوقف التسجيل المحلي إلا فشل.
  Future<void> _registerCloudAccount({
    required String email,
    required String password,
    required String displayName,
  }) async {
    final client = SupabaseAuthClient.instance;
    if (!client.isEnabled || email.trim().isEmpty || password.isEmpty) {
      return;
    }
    try {
      final account = await client.signUp(
        email: email,
        password: password,
        displayName: displayName,
      );
      await SupabaseAccountStore.save(account);
    } catch (_) {
      // الحساب المحلي كيبقى خدام حتى إلا فشل الاتصال بالسحابة.
    }
  }

  Future<ActiveUserSession> loginWithEmailPassword({
    required String email,
    required String password,
  }) async {
    final session = await _service.loginWithEmailPassword(
      email: email,
      password: password,
    );
    state = session;
    await _restoreCloudProgress(email: email, password: password);
    return session;
  }

  /// كيدخل للسيرفر ويجيب التقدم اللي كان محفوظ تماك (مثلاً بعد مسح التطبيق).
  Future<void> _restoreCloudProgress({
    required String email,
    required String password,
  }) async {
    final client = SupabaseAuthClient.instance;
    if (!client.isEnabled || email.trim().isEmpty || password.isEmpty) {
      return;
    }
    final userId = state.profile?.userId;
    if (userId == null) {
      return;
    }
    try {
      final account = await client.signIn(email: email, password: password);
      await SupabaseAccountStore.save(account);
      await _adoptAccountName(client, account, userId);
      final AppDatabase db = await DatabaseManager.instance.databaseAsync;
      final sync = SupabaseProgressSync(db, client: client);
      // أولاً كنجيبو اللي فالسيرفر، ومن بعد كنرفعو اللي عندنا محلياً،
      // باش الجهاز الجديد يلقى التقدم والجهاز القديم ما يضيعش اللي دار.
      await sync.pull(account: account, userId: userId);
      await sync.push(account: account, userId: userId);
    } catch (_) {
      // بلا إنترنت: كنكملو محلياً والتزامن كيعاود من بعد.
    }
  }

  /// الاسم كيتاخد من الحساب المسجل إلا كان مختلف على المحلي،
  /// باش الحوارات كتعرض الاسم الصحيح حتى على جهاز جديد.
  Future<void> _adoptAccountName(
    SupabaseAuthClient client,
    SupabaseAccount account,
    String userId,
  ) async {
    final accountName = await client.fetchDisplayName(account: account);
    final profile = state.profile;
    if (accountName.isEmpty || profile == null) {
      return;
    }
    if (profile.displayName.trim() == accountName) {
      return;
    }
    final updated = profile.copyWith(displayName: accountName);
    await _service.saveUserProfile(updated);
    state = ActiveUserSession(
      status: state.status,
      profile: updated,
      activeSessionToken: state.activeSessionToken,
    );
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
    await SupabaseAccountStore.clear();
    await _service.signOut();
    state = const ActiveUserSession(status: LocalSessionStatus.signedOut);
  }

  Future<void> deleteAccount() async {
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

final sessionProvider = StateNotifierProvider<SessionNotifier, ActiveUserSession>((ref) {
  final service = ref.watch(localSessionServiceProvider);
  return SessionNotifier(service);
});

final savedProfilesProvider = FutureProvider<List<LocalUserProfile>>((ref) async {
  final service = ref.watch(localSessionServiceProvider);
  return service.getAllSavedProfiles();
});
