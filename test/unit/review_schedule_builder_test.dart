import 'package:flutter_test/flutter_test.dart';

import '../../lib/core/services/review_schedule_builder.dart';
import '../../lib/domain/models/progress_models.dart';

ReviewCard _card({
  required String id,
  required String vocabularyItemId,
  String userId = 'user_real',
  int box = 2,
  int intervalDays = 3,
  DateTime? nextReviewAt,
}) {
  final now = DateTime(2026, 12, 20, 10);
  return ReviewCard(
    id: id,
    userId: userId,
    vocabularyItemId: vocabularyItemId,
    hobbyId: 'travel',
    boxNumber: box,
    intervalDays: intervalDays,
    easeFactor: 2.5,
    repetitionCount: 1,
    failureCount: 0,
    lastReviewedAt: now.subtract(const Duration(days: 3)),
    nextReviewAt: nextReviewAt ?? now,
    currentContextEn: 'definition',
    masteryStateCode: 'recognizes',
  );
}

List<ReviewWordSeed> _words(int count) => [
      for (var i = 1; i <= count; i++)
        ReviewWordSeed(
          id: 'w_$i',
          lessonId: 'l_1',
          topicKey: 'travel',
          wordEn: 'word$i',
          meaningAr: 'كلمة$i',
        ),
    ];

void main() {
  final now = DateTime(2026, 12, 20, 10);

  test('البطاقات التجريبية كتتحيد وكتعوض بكلمات حقيقية', () {
    final result = ReviewScheduleBuilder.build(
      userId: 'user_real',
      words: _words(6),
      existing: [
        _card(id: 'c_tr_1', vocabularyItemId: 'w_tr_01', userId: 'user_1'),
        _card(id: 'c_fb_1', vocabularyItemId: 'w_fb_01', userId: 'user_1'),
      ],
      now: now,
    );
    expect(result.removedSampleCount, 2);
    expect(result.replacedSamples, isTrue);
    expect(result.realWordCount, 6);
    expect(result.newCardsCount, 6);
    expect(result.cards.values.any(ReviewScheduleBuilder.isSampleCard), isFalse);
  });

  test('تقدم البطاقة الحقيقية ما كيتمسحش', () {
    final existingCard = _card(
      id: 'rc_w_1',
      vocabularyItemId: 'w_1',
      box: 4,
      intervalDays: 14,
      nextReviewAt: DateTime(2026, 12, 28),
    );
    final result = ReviewScheduleBuilder.build(
      userId: 'user_real',
      words: _words(3),
      existing: [existingCard],
      now: now,
    );
    final kept = result.cards['rc_w_1']!;
    expect(kept.boxNumber, 4);
    expect(kept.intervalDays, 14);
    expect(kept.nextReviewAt, DateTime(2026, 12, 28));
    expect(result.newCardsCount, 2);
    expect(result.realWordCount, 3);
  });

  test('الكلمات الجديدة كتتوزع 10 فكل نهار', () {
    final result = ReviewScheduleBuilder.build(
      userId: 'user_real',
      words: _words(25),
      existing: const [],
      now: now,
    );
    final dates = result.cards.values.map((card) => card.nextReviewAt).toList();
    final today = DateTime(2026, 12, 20);
    expect(dates.where((date) => date == today).length, 10);
    expect(dates.where((date) => date == today.add(const Duration(days: 1))).length, 10);
    expect(dates.where((date) => date == today.add(const Duration(days: 2))).length, 5);
  });

  test('بلا كلمات جديدة الجدول كيبقى كيفما هو', () {
    final existingCard = _card(id: 'rc_w_1', vocabularyItemId: 'w_1');
    final result = ReviewScheduleBuilder.build(
      userId: 'user_real',
      words: _words(1),
      existing: [existingCard],
      now: now,
    );
    expect(result.changed, isFalse);
    expect(result.cards.length, 1);
  });

  test('كلمة مكررة ما كتزادش جوج مرات', () {
    final words = [
      ..._words(2),
      const ReviewWordSeed(
        id: 'w_1',
        lessonId: 'l_2',
        topicKey: 'tech',
        wordEn: 'word1',
        meaningAr: 'كلمة1',
      ),
    ];
    final result = ReviewScheduleBuilder.build(
      userId: 'user_real',
      words: words,
      existing: const [],
      now: now,
    );
    expect(result.newCardsCount, 2);
  });

  test('wordsFromLessons كتجمع الكلمات بلا تكرار', () {
    final seeds = ReviewScheduleBuilder.wordsFromLessons(const []);
    expect(seeds, isEmpty);
  });
}
