import 'package:flutter_test/flutter_test.dart';

import '../../lib/core/services/pronunciation_scorer.dart';

/// تقييم النطق: النسبة والغلط بالحرف/المقطع.
void main() {
  test('a perfect match scores 100 with no problems', () {
    final score = PronunciationScorer.score(
      target: 'Where can I plug in my laptop?',
      spoken: 'where can i plug in my laptop',
    );
    expect(score.percent, 100);
    expect(score.problems, isEmpty);
    expect(score.isGood, isTrue);
  });

  test('nothing recognised scores 0 and lists every word', () {
    final score = PronunciationScorer.score(target: 'boarding pass', spoken: '');
    expect(score.percent, 0);
    expect(score.problems.length, 2);
    expect(score.problems.first.targetWord, 'boarding');
  });

  test('one wrong word keeps most of the score and names the wrong letter', () {
    final score = PronunciationScorer.score(
      target: 'the gate is open',
      spoken: 'the kate is open',
    );
    expect(score.percent, inInclusiveRange(70, 95));
    expect(score.problems.length, 1);
    expect(score.problems.first.targetWord, 'gate');
    expect(score.problems.first.spokenWord, 'kate');
    expect(score.problems.first.detailAr, contains('g'));
    expect(score.problems.first.detailAr, contains('k'));
  });

  test('a near miss gets partial credit and a syllable hint', () {
    final score = PronunciationScorer.score(
      target: 'delay',
      spoken: 'dely',
    );
    expect(score.percent, greaterThan(0));
    expect(score.problems.single.detailAr, contains('المقطع'));
  });

  test('punctuation and case do not matter', () {
    final score = PronunciationScorer.score(
      target: 'Hello, world!',
      spoken: 'hello world',
    );
    expect(score.percent, 100);
  });
}
