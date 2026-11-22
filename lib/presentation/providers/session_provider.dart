import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/enums/cefr_level.dart';
import '../../domain/models/session_models.dart';
import '../../core/services/local_session_service.dart';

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
    return session;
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
    return session;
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
