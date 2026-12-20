import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../lib/core/services/weekly_review_quiz_service.dart';
import '../../lib/domain/models/progress_models.dart';

/// اختبار الأسبوع: غير الكلمات اللي تمرّن عليها المتعلم، والنتيجة كاتبقى
/// مسجلة وما كتتعاودش نيشان.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  ReviewCard card(String wordId, DateTime lastReviewed) => ReviewCard(
        id: 'card_$wordId',
        userId: 'u1',
        vocabularyItemId: wordId,
        hobbyId: 'travel',
        boxNumber: 2,
        intervalDays: 3,
        easeFactor: 2.5,
        repetitionCount: 2,
        failureCount: 0,
        lastReviewedAt: lastReviewed,
        nextReviewAt: lastReviewed.add(const Duration(days: 3)),
      );

  final now = DateTime(2026, 12, 20, 10);

  group('WeeklyReviewQuizService.build', () {
    test('uses only words the learner actually reviewed this week', () {
      // هادو معروفة فالمحتوى: passport / boarding pass / luggage / delay / destination / baggage claim
      final cards = [
        card('w_tr_01', now.subtract(const Duration(days: 1))),
        card('w_tr_02', now.subtract(const Duration(days: 2))),
        card('w_tr_03', now.subtract(const Duration(days: 3))),
        card('w_tr_04', now.subtract(const Duration(days: 4))),
        card('w_tr_05', now.subtract(const Duration(days: 5))),
        // ما تمرّنش عليهم هاد السيمانة
        card('w_tr_06', now.subtract(const Duration(days: 40))),
        card('w_tr_07', now.subtract(const Duration(days: 60))),
      ];

      final questions = WeeklyReviewQuizService.build(cards, now: now);
      expect(questions, isNotEmpty);
      final usedIds = questions.map((q) => q.vocabularyItemId).toSet();
      expect(usedIds.contains('w_tr_06'), isFalse);
      expect(usedIds.contains('w_tr_07'), isFalse);
      expect(usedIds.every((id) => ['w_tr_01', 'w_tr_02', 'w_tr_03', 'w_tr_04', 'w_tr_05'].contains(id)), isTrue);
    });

    test('returns nothing when no word was reviewed this week', () {
      final cards = [
        card('w_tr_01', now.subtract(const Duration(days: 40))),
        card('w_tr_02', now.subtract(const Duration(days: 60))),
      ];
      expect(WeeklyReviewQuizService.build(cards, now: now), isEmpty);
    });

    test('does not pad a short quiz with unreviewed words', () {
      final cards = [
        card('w_tr_01', now.subtract(const Duration(days: 1))),
        card('w_tr_02', now.subtract(const Duration(days: 2))),
        card('w_tr_03', now.subtract(const Duration(days: 3))),
        card('w_tr_04', now.subtract(const Duration(days: 50))),
        card('w_tr_05', now.subtract(const Duration(days: 55))),
      ];
      final questions = WeeklyReviewQuizService.build(cards, now: now);
      final usedIds = questions.map((q) => q.vocabularyItemId).toSet();
      expect(usedIds.contains('w_tr_04'), isFalse);
      expect(usedIds.contains('w_tr_05'), isFalse);
    });
  });

  group('WeeklyReviewQuizService attempt lock', () {
    setUp(() {
      SharedPreferences.setMockInitialValues({});
    });

    test('the saved attempt survives and blocks an immediate retake', () async {
      final attempt = WeeklyQuizAttempt(at: now, score: 3, total: 4);
      await WeeklyReviewQuizService.saveAttempt('u1', attempt);

      final loaded = await WeeklyReviewQuizService.lastAttempt('u1');
      expect(loaded, isNotNull);
      expect(loaded!.score, 3);
      expect(loaded.total, 4);
      expect(loaded.percent, 75);

      expect(WeeklyReviewQuizService.canRetake(loaded, now: now.add(const Duration(minutes: 5))), isFalse);
      expect(WeeklyReviewQuizService.canRetake(loaded, now: now.add(const Duration(hours: 21))), isTrue);
    });

    test('no attempt means a retake is allowed', () {
      expect(WeeklyReviewQuizService.canRetake(null), isTrue);
    });
  });
}
