import 'package:flutter_test/flutter_test.dart';
import '../../lib/core/enums/cefr_level.dart';
import '../../lib/core/algorithms/cefr_prediction_engine.dart';

void main() {
  group('CefrPredictionEngine Tests', () {
    test('Beginner aiming for B2 in 60 days with 15 mins/day is NOT promised B2', () {
      final result = CefrPredictionEngine.calculatePrediction(
        currentLevel: CefrLevel.preA1,
        targetLevel: CefrLevel.b2,
        days: 60,
        dailyMinutes: 15, // 15 hours total
      );

      // Verify safety rules
      expect(result.isTargetRealistic, isFalse);
      expect(result.conservativeLevel, isNot(equals(CefrLevel.b2)));
      expect(result.optimisticLevel, isNot(equals(CefrLevel.b2)));
      // Suggested milestone should be A1 or A2, not B2
      expect(result.suggestedMilestone.orderIndex, lessThan(CefrLevel.b2.orderIndex));
      expect(result.gentleExplanationAr, contains('B2'));
      expect(result.gentleExplanationAr, contains('غير متوقع'));
    });

    test('Prediction adapts when study time is increased significantly', () {
      final shortPlan = CefrPredictionEngine.calculatePrediction(
        currentLevel: CefrLevel.a1,
        targetLevel: CefrLevel.b1,
        days: 30,
        dailyMinutes: 10, // 5 hours total
      );

      final intensivePlan = CefrPredictionEngine.calculatePrediction(
        currentLevel: CefrLevel.a1,
        targetLevel: CefrLevel.b1,
        days: 90,
        dailyMinutes: 60, // 90 hours total
      );

      expect(intensivePlan.totalHours, greaterThan(shortPlan.totalHours));
      expect(intensivePlan.optimisticLevel.orderIndex, greaterThanOrEqualTo(shortPlan.optimisticLevel.orderIndex));
    });

    test('Lesson distribution under 10 minutes preserves spaced repetition and listening', () {
      final distribution = CefrPredictionEngine.calculateLessonTimeDistribution(5);

      expect(distribution['spaced_review'], greaterThan(0));
      expect(distribution['listening'], greaterThan(0));
      expect(distribution['grammar'], equals(0)); // Non-essential trimmed
      expect(distribution['reading'], equals(0));
    });

    test('Lesson distribution at standard 15 minutes assigns proper proportions', () {
      final distribution = CefrPredictionEngine.calculateLessonTimeDistribution(15);

      expect(distribution['spaced_review'], greaterThan(0));
      expect(distribution['vocabulary'], greaterThan(0));
      expect(distribution['grammar'], greaterThan(0));
      expect(distribution['listening'], greaterThan(0));
      expect(distribution['reading'], greaterThan(0));
    });
  });
}
