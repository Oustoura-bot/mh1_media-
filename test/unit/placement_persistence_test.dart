import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../lib/core/enums/cefr_level.dart';
import '../../lib/core/enums/placement_status.dart';
import '../../lib/core/enums/skill_type.dart';
import '../../lib/domain/models/assessment_models.dart';
import '../../lib/data/repositories/user_session_repository.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('Placement Persistence Tests', () {
    late UserSessionRepository repository;

    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      repository = UserSessionRepository();
    });

    test('Initial placement status is notStarted', () async {
      final status = await repository.getPlacementStatus();
      expect(status, equals(PlacementStatus.notStarted));
    });

    test('Saving in-progress quiz updates status to inProgress and saves question state', () async {
      await repository.saveInProgressQuiz(
        questionIndex: 5,
        answers: {'q1': 0, 'q2': 1, 'q3': 2},
        currentLevelCode: 'a2',
        lastQuestionId: 'q5',
        answeredQuestionIds: ['q1', 'q2', 'q3', 'q4', 'q5'],
      );

      final status = await repository.getPlacementStatus();
      expect(status, equals(PlacementStatus.inProgress));

      final saved = await repository.getInProgressQuiz();
      expect(saved, isNotNull);
      expect(saved!['questionIndex'], equals(5));
      expect(saved['currentLevelCode'], equals('a2'));
      expect(saved['answeredQuestionIds'], equals(['q1', 'q2', 'q3', 'q4', 'q5']));
    });

    test('Recording placement completion locks status as completed and clears in-progress state', () async {
      // First save in-progress
      await repository.saveInProgressQuiz(
        questionIndex: 11,
        answers: {'q_1': 0},
        currentLevelCode: 'b1',
        lastQuestionId: 'q_12',
        answeredQuestionIds: ['q_1'],
      );

      // Now record completion
      final scores = [
        const SkillScore(
          id: 'sc_grammar_test_uuid_attempt_123',
          attemptId: 'test_uuid_attempt_123',
          skillType: SkillType.grammar,
          scorePercentage: 85.0,
          cefrEstimate: CefrLevel.b1,
          isMeasured: true,
        ),
        const SkillScore(
          id: 'sc_vocabulary_test_uuid_attempt_123',
          attemptId: 'test_uuid_attempt_123',
          skillType: SkillType.vocabulary,
          scorePercentage: 90.0,
          cefrEstimate: CefrLevel.b2,
          isMeasured: true,
        ),
      ];

      await repository.recordPlacementCompletion(
        finalLevel: CefrLevel.b1,
        skillScores: scores,
        scorePercentage: 87.5,
        customAttemptId: 'test_uuid_attempt_123',
      );

      final status = await repository.getPlacementStatus();
      expect(status, equals(PlacementStatus.completed));

      final inProgress = await repository.getInProgressQuiz();
      expect(inProgress, isNull);
    });

    test('30-day throttle prevents retake before cooldown expiration', () async {
      // Record completion today
      await repository.recordPlacementCompletion(
        finalLevel: CefrLevel.a2,
        skillScores: [],
        scorePercentage: 70.0,
      );

      final eligibility = await repository.checkRetakeEligibility();
      expect(eligibility['canRetake'], isFalse);
      expect(eligibility['daysRemaining'], inInclusiveRange(29, 30));

      // Attempting to reset without bypass should throw exception
      expect(
        () => repository.resetForRetake(bypassCooldown: false),
        throwsA(isA<Exception>()),
      );

      // Reset with bypassCooldown works
      await repository.resetForRetake(bypassCooldown: true);
      final status = await repository.getPlacementStatus();
      expect(status, equals(PlacementStatus.inProgress));
    });
  });
}
