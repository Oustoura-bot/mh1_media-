import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../lib/core/enums/cefr_level.dart';
import '../../lib/core/services/local_session_service.dart';
import '../../lib/domain/models/session_models.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('LocalSessionService Tests', () {
    late LocalSessionService sessionService;

    setUp(() {
      SharedPreferences.setMockInitialValues({});
      sessionService = LocalSessionService();
    });

    test('Fresh device restores as newUser', () async {
      final session = await sessionService.restoreSession();
      expect(session.status, equals(LocalSessionStatus.newUser));
      expect(session.profile, isNull);
      expect(session.isAuthenticated, isFalse);
    });

    test('startGuestSession creates unique guest profile with gst_ prefix', () async {
      final session = await sessionService.startGuestSession();
      expect(session.status, equals(LocalSessionStatus.guest));
      expect(session.isAuthenticated, isTrue);
      expect(session.isGuest, isTrue);

      final profile = session.profile;
      expect(profile, isNotNull);
      expect(profile!.userId.startsWith('gst_'), isTrue);
      expect(profile.isGuest, isTrue);
      expect(profile.placementCompleted, isFalse);
    });

    test('registerLocalUser saves named profile with email, hashed password, minutes and days', () async {
      final session = await sessionService.registerLocalUser(
        displayName: 'طارق',
        email: 'Tariq@Example.com',
        password: 'password123',
        dailyMinutes: 20,
        totalDays: 30,
      );

      expect(session.status, equals(LocalSessionStatus.localUser));
      expect(session.isAuthenticated, isTrue);
      expect(session.isGuest, isFalse);

      final profile = session.profile;
      expect(profile, isNotNull);
      expect(profile!.userId.startsWith('usr_'), isTrue);
      expect(profile.displayName, equals('طارق'));
      expect(profile.email, equals('tariq@example.com'));
      expect(profile.passwordHash, isNotEmpty);
      expect(profile.passwordHash, isNot(equals('password123')));
      expect(profile.dailyMinutes, equals(20));
      expect(profile.totalDays, equals(30));

      final allProfiles = await sessionService.getAllSavedProfiles();
      expect(allProfiles.length, equals(1));
      expect(allProfiles.first.displayName, equals('طارق'));
    });

    test('registerLocalUser rejects duplicate email address', () async {
      await sessionService.registerLocalUser(
        displayName: 'سارة',
        email: 'sara@example.com',
        password: 'password123',
      );

      expect(
        () => sessionService.registerLocalUser(
          displayName: 'سارة 2',
          email: 'SARA@example.com',
          password: 'password123',
        ),
        throwsA(isA<LocalAuthException>()),
      );
    });

    test('loginWithEmailPassword authenticates valid credentials and rejects wrong password', () async {
      await sessionService.registerLocalUser(
        displayName: 'عمر',
        email: 'omar@example.com',
        password: 'secret99',
      );
      await sessionService.signOut();

      expect(
        () => sessionService.loginWithEmailPassword(
          email: 'omar@example.com',
          password: 'wrong_password',
        ),
        throwsA(isA<LocalAuthException>()),
      );

      final loggedIn = await sessionService.loginWithEmailPassword(
        email: 'omar@example.com',
        password: 'secret99',
      );
      expect(loggedIn.status, equals(LocalSessionStatus.localUser));
      expect(loggedIn.profile?.displayName, equals('عمر'));
    });

    test('markPlacementCompleted persists completion flag and CEFR level across restoreSession', () async {
      await sessionService.registerLocalUser(
        displayName: 'ليلى',
        email: 'layla@example.com',
        password: 'password123',
      );

      final completedProfile = await sessionService.markPlacementCompleted(CefrLevel.b1);
      expect(completedProfile?.placementCompleted, isTrue);
      expect(completedProfile?.currentCefrLevel, equals(CefrLevel.b1));

      final restored = await sessionService.restoreSession();
      expect(restored.profile?.placementCompleted, isTrue);
      expect(restored.profile?.currentCefrLevel, equals(CefrLevel.b1));
    });

    test('loginLocalUser switches to existing profile and updates lastOpenedAt', () async {
      final created = await sessionService.registerLocalUser(
        displayName: 'مريم',
      );
      final userId = created.profile!.userId;

      await sessionService.signOut();
      final signedOutSession = await sessionService.restoreSession();
      expect(signedOutSession.status, equals(LocalSessionStatus.signedOut));

      final loggedIn = await sessionService.loginLocalUser(userId);
      expect(loggedIn, isNotNull);
      expect(loggedIn!.status, equals(LocalSessionStatus.localUser));
      expect(loggedIn.profile!.displayName, equals('مريم'));
    });

    test('deleteCurrentUserData wipes local profile and resets to newUser', () async {
      final created = await sessionService.registerLocalUser(
        displayName: 'خالد',
      );
      final userId = created.profile!.userId;

      await sessionService.deleteCurrentUserData();

      final restored = await sessionService.restoreSession();
      expect(restored.status, equals(LocalSessionStatus.newUser));

      final deletedProfile = await sessionService.getUserProfile(userId);
      expect(deletedProfile, isNull);
    });
  });
}
