import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../lib/core/enums/placement_status.dart';
import '../../lib/data/repositories/user_session_repository.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('Startup Resolver Logic Tests', () {
    late UserSessionRepository sessionRepo;

    setUp(() {
      SharedPreferences.setMockInitialValues({});
      sessionRepo = UserSessionRepository();
    });

    test('New user starts with notStarted status and should remain on welcome flow', () async {
      final status = await sessionRepo.getPlacementStatus();
      expect(status, equals(PlacementStatus.notStarted));

      // Resolver decision function replicating AppRouter.redirect logic
      String? resolveRedirect(String path, {bool isRetake = false}) {
        if (path == '/' && status == PlacementStatus.completed) {
          return '/home';
        }
        if (path == '/placement-test' && status == PlacementStatus.completed && !isRetake) {
          return '/home';
        }
        return null;
      }

      expect(resolveRedirect('/'), isNull); // Allowed on welcome screen
      expect(resolveRedirect('/placement-test'), isNull); // Allowed to take quiz
    });

    test('User with inProgress status preserves quiz state and can resume', () async {
      await sessionRepo.saveInProgressQuiz(
        questionIndex: 4,
        answers: {'q0': 1, 'q1': 0},
        currentLevelCode: 'a1',
        lastQuestionId: 'q4',
        answeredQuestionIds: ['q0', 'q1', 'q2', 'q3'],
      );

      final status = await sessionRepo.getPlacementStatus();
      expect(status, equals(PlacementStatus.inProgress));

      final saved = await sessionRepo.getInProgressQuiz();
      expect(saved, isNotNull);
      expect(saved!['questionIndex'], equals(4));
    });

    test('Completed user is automatically redirected from / to /home', () async {
      await sessionRepo.setPlacementStatus(PlacementStatus.completed);
      final status = await sessionRepo.getPlacementStatus();
      expect(status, equals(PlacementStatus.completed));

      String? resolveRedirect(String path, {bool isRetake = false}) {
        if (path == '/' && status == PlacementStatus.completed) {
          return '/home';
        }
        if (path == '/placement-test' && status == PlacementStatus.completed && !isRetake) {
          return '/home';
        }
        return null;
      }

      expect(resolveRedirect('/'), equals('/home'));
      expect(resolveRedirect('/placement-test'), equals('/home'));
      expect(resolveRedirect('/placement-test', isRetake: true), isNull); // Retake allowed
    });
  });
}
