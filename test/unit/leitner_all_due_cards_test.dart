import 'package:flutter_test/flutter_test.dart';

import '../../lib/domain/models/progress_models.dart';
import '../../lib/presentation/providers/leitner_provider.dart';

ReviewCard _card(String id, {required DateTime nextReview, int box = 1}) => ReviewCard(
      id: id,
      userId: 'u1',
      vocabularyItemId: 'w_tr_01',
      hobbyId: 'travel',
      boxNumber: box,
      intervalDays: 1,
      easeFactor: 2.5,
      repetitionCount: 0,
      failureCount: 0,
      lastReviewedAt: DateTime(2026, 12, 1),
      nextReviewAt: nextReview,
    );

void main() {
  test('dueCards كتحترم الحد اليومي، وallDueCards كترجع كلشي', () {
    final now = DateTime.now();
    final due = now.subtract(const Duration(minutes: 5));
    final cards = <String, ReviewCard>{
      for (var i = 0; i < 14; i++) 'c$i': _card('c$i', nextReview: due),
    };

    const state = LeitnerState(
      cards: <String, ReviewCard>{},
      isLoaded: true,
    );
    final full = state.copyWith(cards: cards);

    expect(full.dueCards.length, 10);
    expect(full.allDueCards.length, 14);
  });

  test('البطاقات اللي مازال ما وصلاتش ما كتظهرش فالجوج', () {
    final now = DateTime.now();
    const state = LeitnerState(cards: <String, ReviewCard>{}, isLoaded: true);
    final cards = <String, ReviewCard>{
      'a': _card('a', nextReview: now.subtract(const Duration(hours: 1))),
      'b': _card('b', nextReview: now.add(const Duration(days: 3))),
    };
    final full = state.copyWith(cards: cards);
    expect(full.allDueCards.length, 1);
    expect(full.allDueCards.first.id, 'a');
  });
}
