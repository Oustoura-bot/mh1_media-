import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';

import '../../lib/core/services/home_widget_plan.dart';
import '../../lib/domain/models/progress_models.dart';

ReviewCard _card(String id, String wordId, DateTime nextReview) => ReviewCard(
      id: id,
      userId: 'u1',
      vocabularyItemId: wordId,
      hobbyId: 'travel',
      boxNumber: 1,
      intervalDays: 1,
      easeFactor: 2.5,
      repetitionCount: 0,
      failureCount: 0,
      lastReviewedAt: nextReview,
      nextReviewAt: nextReview,
      currentContextEn: '',
    );

void main() {
  final now = DateTime(2026, 12, 20, 9);

  test('المثال كيدخل للخطة وللـJSON ديال الودجت', () {
    final plan = HomeWidgetPlan.build(
      cards: [_card('c1', 'w_1', now)],
      vocabulary: {
        'w_1': {
          'id': 'w_1',
          'en': 'passport',
          'ar': 'جواز سفر',
          'phonetic': '/ˈpɑːs.pɔːt/',
          'example': 'Keep your passport in your hand.',
        },
      },
      fallbackWords: const [],
      now: now,
      horizonDays: 1,
    );

    expect(plan.todayExample, 'Keep your passport in your hand.');
    final decoded = jsonDecode(plan.encodeSchedule()) as List<dynamic>;
    final day = decoded.first as Map<String, dynamic>;
    expect(day['e'], 'Keep your passport in your hand.');
  });

  test('مثال طويل كيتقصّر باش يدخل فسطرين', () {
    final long = 'This is a very long example sentence that should be shortened ' * 3;
    final plan = HomeWidgetPlan.build(
      cards: [_card('c1', 'w_1', now)],
      vocabulary: {
        'w_1': {'id': 'w_1', 'en': 'word', 'ar': 'كلمة', 'example': long},
      },
      fallbackWords: const [],
      now: now,
      horizonDays: 1,
    );
    expect(plan.todayExample.length, lessThanOrEqualTo(65));
    expect(plan.todayExample.endsWith('…'), isTrue);
  });

  test('بلا مثال: ما كاينش مفتاح e فالخطة', () {
    final plan = HomeWidgetPlan.build(
      cards: [_card('c1', 'w_1', now)],
      vocabulary: {
        'w_1': {'id': 'w_1', 'en': 'word', 'ar': 'كلمة'},
      },
      fallbackWords: const [],
      now: now,
      horizonDays: 1,
    );
    expect(plan.todayExample, isEmpty);
    final decoded = jsonDecode(plan.encodeSchedule()) as List<dynamic>;
    expect((decoded.first as Map<String, dynamic>).containsKey('e'), isFalse);
  });
}
