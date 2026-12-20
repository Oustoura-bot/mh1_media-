import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../lib/core/algorithms/leitner_spaced_repetition.dart';
import '../../lib/core/enums/mastery_status.dart';
import '../../lib/core/services/review_schedule_service.dart';
import '../../lib/presentation/providers/leitner_provider.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('LeitnerSpacedRepetition 5-Box & SM-2 Tests', () {
    setUp(() {
      SharedPreferences.setMockInitialValues({});
    });

    test('Successful review increases box and applies 5-box intervals (1, 3, 7, 14, 30)', () {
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
    });

    test('Box 5 is the maximum cap for long-term retention', () {
      final now = DateTime(2026, 1, 1);
      final update = LeitnerSpacedRepetition.calculateNextReview(
        isSuccess: true,
        currentBox: 5,
        currentEaseFactor: 2.8,
        consecutiveSuccess: 5,
        failureCount: 0,
        lastReviewDate: now,
      );

      expect(update.nextBox, equals(5));
      expect(update.intervalDays, equals(30));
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
      expect(update.shouldPresentInDifferentContext, isTrue);
    });

    test('Soft demotion steps down by one box instead of dropping to box 1', () {
      final now = DateTime(2026, 1, 1);
      final update = LeitnerSpacedRepetition.calculateNextReview(
        isSuccess: false,
        currentBox: 4,
        currentEaseFactor: 2.5,
        consecutiveSuccess: 3,
        failureCount: 0,
        lastReviewDate: now,
        softDemotion: true,
      );

      expect(update.nextBox, equals(3));
    });

    test('Context tracking rotates through definition, cloze, dialogue, pronunciation', () {
      final now = DateTime(2026, 1, 1);
      final update1 = LeitnerSpacedRepetition.calculateNextReview(
        isSuccess: true,
        currentBox: 1,
        currentEaseFactor: 2.5,
        consecutiveSuccess: 0,
        failureCount: 0,
        lastReviewDate: now,
        currentContext: 'definition',
        testedContexts: ['definition'],
      );

      expect(update1.nextContext, equals('cloze'));

      final update2 = LeitnerSpacedRepetition.calculateNextReview(
        isSuccess: true,
        currentBox: 2,
        currentEaseFactor: 2.6,
        consecutiveSuccess: 1,
        failureCount: 0,
        lastReviewDate: now,
        currentContext: 'cloze',
        testedContexts: ['definition', 'cloze'],
      );

      expect(update2.nextContext, equals('dialogue'));
    });

    test('Daily review cap prevents cognitive fatigue', () {
      final mockList = List.generate(45, (i) => 'card_$i');
      final capped = LeitnerSpacedRepetition.applyDailyCap(dueCards: mockList, cap: 20);

      expect(capped.length, equals(20));
      expect(capped.first, equals('card_0'));
      expect(capped.last, equals('card_19'));
    });

    test('Mastery status requires multiple days and multiple contexts', () {
      final status = MasteryStatus.transferMastery;

      expect(
        status.isFullyMastered(successfulDaysCount: 1, distinctContextsCount: 1),
        isFalse,
      );

      expect(
        status.isFullyMastered(successfulDaysCount: 2, distinctContextsCount: 2),
        isTrue,
      );
    });

    test('LeitnerNotifier promotes and persists review state across reloads', () async {
      final notifier = LeitnerNotifier(
        scheduleService: ReviewScheduleService(studiedLessons: (_) async => <String>{}),
      );
      await notifier.loadCardsForActiveUser();

      // البطاقات التجريبية تحيدو، والجدول ولّى بكلمات المنهج الحقيقية.
      expect(notifier.state.cards.containsKey('c_tr_1'), isFalse);
      expect(notifier.state.cards, isNotEmpty);

      final cardId = notifier.state.cards.keys.first;
      final initialBox = notifier.state.cards[cardId]!.boxNumber;
      expect(initialBox, equals(1));

      await notifier.recordReview(cardId, true);
      expect(notifier.state.cards[cardId]!.boxNumber, equals(2));

      final reloadedNotifier = LeitnerNotifier(
        scheduleService: ReviewScheduleService(studiedLessons: (_) async => <String>{}),
      );
      await reloadedNotifier.loadCardsForActiveUser();
      expect(reloadedNotifier.state.cards[cardId]!.boxNumber, equals(2));
    });
  });
}
