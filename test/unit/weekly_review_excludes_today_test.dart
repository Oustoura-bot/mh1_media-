import 'package:flutter_test/flutter_test.dart';
import 'package:befahm/core/services/vocabulary_index.dart';
import 'package:befahm/core/services/weekly_review_quiz_service.dart';
import 'package:befahm/domain/models/progress_models.dart';

/// الكويز الأسبوعي كياخد كلمات الأسبوع، ولكن ماشي كلمات اليوم.
void main() {
  ReviewCard _card(String wordId, DateTime lastReviewedAt) => ReviewCard(
        id: 'card_$wordId',
        userId: 'u1',
        vocabularyItemId: wordId,
        hobbyId: 'travel',
        boxNumber: 2,
        intervalDays: 3,
        easeFactor: 2.5,
        repetitionCount: 1,
        failureCount: 0,
        lastReviewedAt: lastReviewedAt,
        nextReviewAt: lastReviewedAt.add(const Duration(days: 3)),
      );

  test('كلمة تراجعت اليوم ما كتدخلش، وكلمة الأسبوع كتدخل', () {
    final ids = VocabularyIndex.byId.keys.take(6).toList();
    expect(ids.length, greaterThanOrEqualTo(5));
    final now = DateTime(2026, 12, 22, 18);
    final today = DateTime(2026, 12, 22, 9);
    final yesterday = DateTime(2026, 12, 21, 20);
    final threeDaysAgo = DateTime(2026, 12, 19, 12);

    final todayOnly = WeeklyReviewQuizService.build(
      <ReviewCard>[_card(ids[0], today), _card(ids[1], today)],
      now: now,
    );
    expect(todayOnly, isEmpty, reason: 'كلمات اليوم دخلو للكويز');

    final lastWeek = WeeklyReviewQuizService.build(
      <ReviewCard>[
        _card(ids[0], yesterday),
        _card(ids[1], yesterday),
        _card(ids[2], threeDaysAgo),
        _card(ids[3], threeDaysAgo),
      ],
      now: now,
    );
    expect(lastWeek, isNotEmpty, reason: 'كلمات الأسبوع ما دخلوش للكويز');

    final mixed = WeeklyReviewQuizService.build(
      <ReviewCard>[
        _card(ids[0], today),
        _card(ids[1], yesterday),
        _card(ids[2], yesterday),
        _card(ids[3], threeDaysAgo),
        _card(ids[4], threeDaysAgo),
      ],
      now: now,
    );
    expect(
      mixed.map((q) => q.vocabularyItemId),
      isNot(contains(ids[0])),
      reason: 'كلمة اليوم دخلت مع الكويز المختلط',
    );
  });
}
