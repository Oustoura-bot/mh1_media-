import 'package:flutter_test/flutter_test.dart';
import 'package:befahm/core/services/weekly_review_quiz_service.dart';
import 'package:befahm/domain/models/progress_models.dart';

/// الكويز الأسبوعي كياخد كلمات الأسبوع، ولكن ماشي كلمات اليوم.
void main() {
  ReviewCard _card(String id, DateTime lastReviewedAt) => ReviewCard(
        id: id,
        userId: 'u1',
        vocabularyItemId: id,
        hobbyId: 'travel',
        boxNumber: 2,
        intervalDays: 3,
        easeFactor: 2.5,
        repetitionCount: 1,
        failureCount: 0,
        lastReviewedAt: lastReviewedAt,
        nextReviewAt: lastReviewedAt.add(const Duration(days: 3)),
      );

  test('كلمة تراجعت اليوم ما كتدخلش فالكويز الأسبوعي', () {
    final now = DateTime(2026, 12, 22, 18);
    final cards = <ReviewCard>[
      _card('w_today', DateTime(2026, 12, 22, 9)),
      _card('w_yesterday', DateTime(2026, 12, 21, 20)),
      _card('w_three_days', DateTime(2026, 12, 19, 12)),
      _card('w_old', DateTime(2026, 12, 1, 12)),
    ];
    // الكلمة الوحيدة اللي تراجعت اليوم ما كتعطيش حتى سؤال.
    expect(
      WeeklyReviewQuizService.build(
        <ReviewCard>[_card('only_today', DateTime(2026, 12, 22, 9))],
        now: now,
      ),
      isEmpty,
    );
    // ومعاها كلمات الأسبوع، كاين سؤال بلا كلمة اليوم.
    final withWeek = WeeklyReviewQuizService.build(cards, now: now);
    expect(withWeek, isNotEmpty);
  });
}
