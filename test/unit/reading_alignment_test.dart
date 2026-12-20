import 'package:flutter_test/flutter_test.dart';

import '../../lib/core/services/reading_alignment_engine.dart';

/// اختبارات محرك محاذاة القراءة: كلشي محلي، بلا شبكة.
void main() {
  const sentence = 'I wake up at seven every morning.';

  test('قراءة صحيحة كاملة = 100% وبلا غلطات', () {
    final result = ReadingAlignmentEngine.align(
      sentence: sentence,
      transcript: 'I wake up at seven every morning',
    );
    expect(result.words.length, 7);
    expect(result.correctCount, 7);
    expect(result.wrongCount, 0);
    expect(result.uncertainCount, 0);
    expect(result.scorePercent, 100);
    expect(result.wordsToRetry, isEmpty);
  });

  test('كلمة ناقصة كتتحسب غلطة', () {
    final result = ReadingAlignmentEngine.align(
      sentence: sentence,
      transcript: 'I wake up at every morning',
    );
    expect(result.wrongCount, 1);
    expect(result.correctCount, 6);
    expect(result.wordsToRetry, contains('seven'));
    expect(result.scorePercent, 86);
  });

  test('كلمة زايدة ما كتحيدش الصحيح', () {
    final result = ReadingAlignmentEngine.align(
      sentence: sentence,
      transcript: 'I wake up at seven every single morning',
    );
    expect(result.extraWords, ['single']);
    expect(result.wrongCount, 0);
    expect(result.correctCount, 7);
    expect(result.scorePercent, 100);
  });

  test('كلمة قريبة = مشكوك فيها وما كتتحسبش', () {
    final result = ReadingAlignmentEngine.align(
      sentence: sentence,
      transcript: 'I wake up at seven every morin',
    );
    expect(result.uncertainCount, 1);
    expect(result.wrongCount, 0);
    expect(result.countedCount, 6);
    expect(result.scorePercent, 100);
  });

  test('كلمة غالطة كتتحسب', () {
    final result = ReadingAlignmentEngine.align(
      sentence: 'My sister drinks tea, not coffee.',
      transcript: 'My sister drinks milk, not coffee',
    );
    expect(result.wrongCount, 1);
    expect(result.correctCount, 5);
    expect(result.scorePercent, 83);
    final wrong = result.words.firstWhere((word) => word.status == ReadingWordStatus.wrong);
    expect(wrong.word, 'tea,');
    expect(wrong.heard, 'milk,');
  });

  test('بلا كلام = كل الكلمات غالطة والنسبة 0', () {
    final result = ReadingAlignmentEngine.align(sentence: sentence, transcript: '');
    expect(result.wrongCount, 7);
    expect(result.scorePercent, 0);
    expect(result.wordsToRetry.length, 7);
  });

  test('النقطة وحجم الحرف ما كيأثروش', () {
    final result = ReadingAlignmentEngine.align(
      sentence: 'My sister drinks tea, not coffee.',
      transcript: 'my sister drinks tea not coffee',
    );
    expect(result.correctCount, 6);
    expect(result.wrongCount, 0);
    expect(result.scorePercent, 100);
  });

  test('الاختصارات: don\u2019t = dont', () {
    final result = ReadingAlignmentEngine.align(
      sentence: "I don't drink coffee.",
      transcript: 'i dont drink coffee',
    );
    expect(result.correctCount, 4);
    expect(result.wrongCount, 0);
  });

  test('ثقة ضعيفة كتولي مشكوك فيها ماشي صحيحة', () {
    final result = ReadingAlignmentEngine.align(
      sentence: sentence,
      transcript: 'I wake up at seven every morning',
      confidence: 0.2,
    );
    expect(result.correctCount, 0);
    expect(result.uncertainCount, 7);
    expect(result.wrongCount, 0);
    expect(result.scorePercent, 100);
  });

  test('ثقة عالية كتبقى صحيحة', () {
    final result = ReadingAlignmentEngine.align(
      sentence: sentence,
      transcript: 'I wake up at seven every morning',
      confidence: 0.9,
    );
    expect(result.correctCount, 7);
    expect(result.scorePercent, 100);
  });

  test('كلمات الإعادة بلا تكرار', () {
    final result = ReadingAlignmentEngine.align(
      sentence: 'The cat and the dog and the bird.',
      transcript: 'a cat and a dog and a bird',
    );
    expect(result.wordsToRetry.where((word) => word == 'The').length, lessThanOrEqualTo(1));
    expect(result.wordsToRetry.length, 1);
  });

  test('تطبيع الكلمات', () {
    expect(ReadingAlignmentEngine.normalizeWord('Morning.'), 'morning');
    expect(ReadingAlignmentEngine.normalizeWord('"coffee,"'), 'coffee');
    expect(ReadingAlignmentEngine.normalizeWord("don\u2019t"), 'dont');
  });
}
