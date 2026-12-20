import 'package:flutter_test/flutter_test.dart';

import '../../lib/domain/models/progress_models.dart';
import '../../lib/presentation/providers/leitner_provider.dart';

ReviewCard _card(String id, {int box = 1, DateTime? nextReviewAt, int failures = 0}) {
  final now = DateTime.now();
  return ReviewCard(
    id: id,
    userId: 'user_test',
    vocabularyItemId: 'w_$id',
    hobbyId: 'travel',
    boxNumber: box,
    intervalDays: 1,
    easeFactor: 2.5,
    repetitionCount: 0,
    failureCount: failures,
    lastReviewedAt: now,
    nextReviewAt: nextReviewAt ?? now,
  );
}

void main() {
  test('الكلمة اللي غلط فيها كترجع أول الجلسة', () {
    final now = DateTime.now();
    final state = LeitnerState(
      cards: {
        'a': _card('a'),
        'b': _card('b', nextReviewAt: now.add(const Duration(days: 5))),
      },
      retryQueue: const ['b'],
      isLoaded: true,
    );
    final due = state.dueCards;
    expect(due.first.id, 'b');
    expect(due.map((card) => card.id), contains('a'));
  });

  test('الكلمة الصحيحة ما كترجعش فالجلسة', () {
    final state = LeitnerState(
      cards: {'a': _card('a'), 'b': _card('b')},
      retryQueue: const [],
      isLoaded: true,
    );
    expect(state.dueCards.length, 2);
  });

  test('جلسة اليوم محدودة بـ10 كلمات', () {
    final cards = {
      for (var i = 0; i < 15; i++) 'c$i': _card('c$i'),
    };
    final state = LeitnerState(cards: cards, isLoaded: true);
    expect(state.dailyReviewCap, 10);
    expect(state.dueCards.length, 10);
  });
}
