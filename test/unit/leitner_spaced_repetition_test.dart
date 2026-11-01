import 'package:flutter_test/flutter_test.dart';
import '../../lib/core/algorithms/leitner_spaced_repetition.dart';
import '../../lib/core/enums/mastery_status.dart';

void main() {
  group('LeitnerSpacedRepetition & Mastery Tests', () {
    test('Successful review increases box and interval', () {
      final now = DateTime(2026, 1, 1);
      final update = LeitnerSpacedRepetition.calculateNextReview(
        isSuccess: true,
        currentBox: 1,
        currentEaseFactor: 2.5,
        consecutiveSuccess: 0,
        failureCount: 0,
        lastReviewDate: now,
      );

      expect(update.nextBox, equals(2));
      expect(update.intervalDays, equals(3));
      expect(update.consecutiveSuccess, equals(1));
      expect(update.shouldPresentInDifferentContext, isFalse);
    });

    test('Failed review resets to Box 1 and forces different context presentation', () {
      final now = DateTime(2026, 1, 1);
      final update = LeitnerSpacedRepetition.calculateNextReview(
        isSuccess: false,
        currentBox: 4,
        currentEaseFactor: 2.5,
        consecutiveSuccess: 5,
        failureCount: 1,
        lastReviewDate: now,
      );

      expect(update.nextBox, equals(1));
      expect(update.intervalDays, equals(1));
      expect(update.consecutiveSuccess, equals(0));
      expect(update.failureCount, equals(2));
      expect(update.shouldPresentInDifferentContext, isTrue); // Must be tested in a different context
    });

    test('Mastery status requires multiple days and multiple contexts', () {
      final status = MasteryStatus.transferMastery;

      // Single day or single context should NOT be considered final mastery
      expect(
        status.isFullyMastered(successfulDaysCount: 1, distinctContextsCount: 1),
        isFalse,
      );

      // Multiple days and multiple contexts qualifies for final mastery
      expect(
        status.isFullyMastered(successfulDaysCount: 2, distinctContextsCount: 2),
        isTrue,
      );
    });
  });
}
