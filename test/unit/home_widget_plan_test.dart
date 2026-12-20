import 'dart:convert';

import 'package:befahm/core/services/home_widget_plan.dart';
import 'package:befahm/domain/models/progress_models.dart';
import 'package:flutter_test/flutter_test.dart';

ReviewCard _card({
  required String id,
  required String wordId,
  required DateTime nextReview,
  int repetitionCount = 1,
}) {
  return ReviewCard(
    id: id,
    userId: 'u1',
    vocabularyItemId: wordId,
    hobbyId: 'general',
    boxNumber: 1,
    intervalDays: 1,
    easeFactor: 2.5,
    repetitionCount: repetitionCount,
    failureCount: 0,
    lastReviewedAt: DateTime(2026, 12, 1),
    nextReviewAt: nextReview,
  );
}

void main() {
  final now = DateTime(2026, 12, 20, 9);
  const vocabulary = <String, Map<String, String>>{
    'w_1': {'id': 'w_1', 'en': 'passport', 'ar': 'جواز سفر'},
    'w_2': {'id': 'w_2', 'en': 'ticket', 'ar': 'تذكرة'},
    'w_3': {'id': 'w_3', 'en': 'luggage', 'ar': 'الأمتعة'},
  };
  const fallback = <Map<String, String>>[
    {'id': 'w_f1', 'en': 'hello', 'ar': 'مرحباً'},
    {'id': 'w_f2', 'en': 'thanks', 'ar': 'شكراً'},
  ];

  test('today word is the word of the first due card', () {
    final plan = HomeWidgetPlan.build(
      cards: [
        _card(id: 'c3', wordId: 'w_3', nextReview: now.add(const Duration(days: 5))),
        _card(id: 'c1', wordId: 'w_1', nextReview: now.subtract(const Duration(hours: 2))),
        _card(id: 'c2', wordId: 'w_2', nextReview: now.subtract(const Duration(hours: 1))),
      ],
      vocabulary: vocabulary,
      fallbackWords: fallback,
      dueCount: 2,
      now: now,
    );
    expect(plan.todayWord, 'passport');
    expect(plan.todayMeaning, 'جواز سفر');
    expect(plan.dueCount, 2);
  });

  test('schedule covers 14 days starting today with real dates', () {
    final plan = HomeWidgetPlan.build(
      cards: [
        _card(id: 'c1', wordId: 'w_1', nextReview: now),
      ],
      vocabulary: vocabulary,
      fallbackWords: fallback,
      now: now,
    );
    expect(plan.days.length, 14);
    expect(plan.days.first.dateKey, '2026-12-20');
    expect(plan.days[1].dateKey, '2026-12-21');
    expect(plan.days.last.dateKey, '2027-01-02');
  });

  test('words rotate through the pool without repeating inside a day', () {
    final plan = HomeWidgetPlan.build(
      cards: [
        _card(id: 'c1', wordId: 'w_1', nextReview: now),
        _card(id: 'c2', wordId: 'w_2', nextReview: now),
      ],
      vocabulary: vocabulary,
      fallbackWords: fallback,
      now: now,
      horizonDays: 4,
    );
    expect(plan.days.map((d) => d.word).toList(),
        ['passport', 'ticket', 'passport', 'ticket']);
  });

  test('no cards yet falls back to the first curriculum words', () {
    final plan = HomeWidgetPlan.build(
      cards: const [],
      vocabulary: vocabulary,
      fallbackWords: fallback,
      now: now,
      horizonDays: 3,
    );
    expect(plan.todayWord, 'hello');
    expect(plan.days.length, 3);
  });

  test('encoded schedule is the JSON shape the Android widget reads', () {
    final plan = HomeWidgetPlan.build(
      cards: [_card(id: 'c1', wordId: 'w_1', nextReview: now)],
      vocabulary: vocabulary,
      fallbackWords: fallback,
      now: now,
      horizonDays: 1,
    );
    final decoded = jsonDecode(plan.encodeSchedule()) as List<dynamic>;
    expect(decoded, hasLength(1));
    final day = decoded.first as Map<String, dynamic>;
    expect(day['d'], '2026-12-20');
    expect(day['w'], 'passport');
    expect(day['m'], 'جواز سفر');
  });

  test('date keys are zero padded', () {
    expect(HomeWidgetPlan.dateKeyFor(DateTime(2027, 1, 5)), '2027-01-05');
  });
}
