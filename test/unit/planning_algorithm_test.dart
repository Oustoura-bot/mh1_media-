import 'package:flutter_test/flutter_test.dart';
import '../../lib/core/algorithms/study_planning_engine.dart';
import '../../lib/core/enums/cefr_level.dart';
import '../../lib/domain/models/user_models.dart';

void main() {
  group('StudyPlanningEngine Unit Tests - Phase 6', () {
    test('1. Total minutes and hours calculations', () {
      // 60 days * 15 minutes = 900 minutes = 15.0 hours
      final totalMinutes60 = StudyPlanningEngine.calculateTotalMinutes(60, 15);
      final totalHours60 = StudyPlanningEngine.calculateTotalHours(60, 15);
      expect(totalMinutes60, equals(900));
      expect(totalHours60, equals(15.0));

      // 30 days * 30 minutes = 900 minutes = 15.0 hours
      final totalMinutes30 = StudyPlanningEngine.calculateTotalMinutes(30, 30);
      expect(totalMinutes30, equals(900));

      // 90 days * 45 minutes = 4050 minutes = 67.5 hours
      final totalMinutes90 = StudyPlanningEngine.calculateTotalMinutes(90, 45);
      final totalHours90 = StudyPlanningEngine.calculateTotalHours(90, 45);
      expect(totalMinutes90, equals(4050));
      expect(totalHours90, equals(67.5));
    });

    test('2. Standard daily time distribution (>= 10 minutes)', () {
      // For 20 minutes daily
      final dist20 = StudyPlanningEngine.calculateDistribution(20);
      expect(dist20.isCompactMode, isFalse);
      expect(dist20.totalDailyMinutes, equals(20));
      // 20% of 20 = 4 min
      expect(dist20.spacedReviewMinutes, equals(4));
      // 20% of 20 = 4 min
      expect(dist20.vocabularyMinutes, equals(4));
      // 20% of 20 = 4 min
      expect(dist20.grammarMinutes, equals(4));
      // 15% of 20 = 3 min
      expect(dist20.listeningMinutes, equals(3));
      // 15% of 20 = 3 min
      expect(dist20.readingMinutes, equals(3));
      // remaining for writing/speaking = 20 - (4+4+4+3+3) = 2 min (10%)
      expect(dist20.writingSpeakingMinutes, equals(2));

      final sum = dist20.spacedReviewMinutes +
          dist20.vocabularyMinutes +
          dist20.grammarMinutes +
          dist20.listeningMinutes +
          dist20.readingMinutes +
          dist20.writingSpeakingMinutes;
      expect(sum, equals(20));
    });

    test('3. Compact mode for under 10 minutes (protects review and listening)', () {
      // 7 minutes daily
      final dist7 = StudyPlanningEngine.calculateDistribution(7);
      expect(dist7.isCompactMode, isTrue);
      expect(dist7.totalDailyMinutes, equals(7));
      // Review must be protected (at least 2 minutes)
      expect(dist7.spacedReviewMinutes, greaterThanOrEqualTo(2));
      // Listening must be protected (at least 1 minute)
      expect(dist7.listeningMinutes, greaterThanOrEqualTo(1));
      // Grammar and reading are removed in compact micro-sessions
      expect(dist7.grammarMinutes, equals(0));
      expect(dist7.readingMinutes, equals(0));
      expect(dist7.writingSpeakingMinutes, equals(0));
    });

    test('4. 7-Day recalculation with high commitment (100% attendance)', () {
      final now = DateTime.now();
      final mockPlan = StudyPlan(
        id: 'plan_test_1',
        userId: 'user_1',
        startDate: now,
        endDate: now.add(const Duration(days: 60)),
        totalDays: 60,
        dailyMinutes: 20,
        conservativeExpectedCefr: CefrLevel.a2,
        optimisticExpectedCefr: CefrLevel.b1,
        targetCefr: CefrLevel.b1,
        lastRecalculatedAt: now,
      );

      final result = StudyPlanningEngine.recalculateWeeklyProjection(
        currentPlan: mockPlan,
        currentLevel: CefrLevel.a1,
        completedLessonsInPast7Days: 7,
        reviewCompletionRate: 0.95,
        weeklyQuizScorePercentage: 90.0,
        daysRemaining: 53,
      );

      expect(result.commitmentIndex, greaterThanOrEqualTo(0.85));
      expect(result.recommendedPaceAdjustment, isFalse);
      expect(result.explanationReasonAr, contains('أداء رائع'));
    });

    test('5. 7-Day recalculation with lower attendance (gentle soft step without harsh drop)', () {
      final now = DateTime.now();
      final mockPlan = StudyPlan(
        id: 'plan_test_2',
        userId: 'user_2',
        startDate: now,
        endDate: now.add(const Duration(days: 60)),
        totalDays: 60,
        dailyMinutes: 15,
        conservativeExpectedCefr: CefrLevel.a2,
        optimisticExpectedCefr: CefrLevel.b1,
        targetCefr: CefrLevel.b2,
        lastRecalculatedAt: now,
      );

      final result = StudyPlanningEngine.recalculateWeeklyProjection(
        currentPlan: mockPlan,
        currentLevel: CefrLevel.a2,
        completedLessonsInPast7Days: 2, // only 2 days completed out of 7
        reviewCompletionRate: 0.30,
        weeklyQuizScorePercentage: 50.0,
        daysRemaining: 40,
      );

      expect(result.commitmentIndex, lessThan(0.60));
      // Conservative level must not drop below current level
      expect(result.conservativeLevel.orderIndex, greaterThanOrEqualTo(CefrLevel.a2.orderIndex));
      expect(result.recommendedPaceAdjustment, isTrue);
      // Gentle Arabic explanation without guilt or harsh punishment
      expect(result.explanationReasonAr, contains('لا تقلق'));
    });
  });
}
