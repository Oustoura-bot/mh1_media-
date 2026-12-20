import 'package:flutter_test/flutter_test.dart';

import '../../lib/domain/models/progress_models.dart';
import '../../lib/presentation/providers/leitner_provider.dart';

ReviewCard _card(String id, int failures) {
  final now = DateTime.now();
  return ReviewCard(
    id: id,
    userId: 'user_test',
    vocabularyItemId: 'w_$id',
    hobbyId: 'travel',
    boxNumber: 1,
    intervalDays: 1,
    easeFactor: 2.5,
    repetitionCount: 0,
    failureCount: failures,
    lastReviewedAt: now,
    nextReviewAt: now,
  );
}

void main() {
  test('أكثر الكلمات غلط كتجي الأول', () {
    final state = LeitnerState(
      cards: {
        'a': _card('a', 1),
        'b': _card('b', 5),
        'c': _card('c', 3),
        'd': _card('d', 0),
      },
      isLoaded: true,
    );
    final missed = state.mostMissed(limit: 10);
    expect(missed.map((card) => card.id).toList(), ['b', 'c', 'a']);
  });

  test('الحد 10 كلمات', () {
    final cards = {
      for (var i = 0; i < 15; i++) 'c$i': _card('c$i', i + 1),
    };
    final state = LeitnerState(cards: cards, isLoaded: true);
    expect(state.mostMissed().length, 10);
  });

  test('بلا غلطات الورقة خاوية', () {
    final state = LeitnerState(cards: {'a': _card('a', 0)}, isLoaded: true);
    expect(state.mostMissed(), isEmpty);
  });
}
