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

  test('بلا كلام: ما كنسجلوش نتيجة (ماشي 7 غلطات)', () {
    final result = ReadingAlignmentEngine.align(sentence: sentence, transcript: '');
    expect(result.heardNothing, isTrue);
    expect(result.words, isEmpty);
    expect(result.wrongCount, 0);
    expect(result.correctCount, 0);
    expect(result.uncertainCount, 0);
    expect(result.wordsToRetry, isEmpty);
    expect(result.isPerfect, isFalse);
  });

  test('نص مسموع ما عندو شي حاجة مشتركة = ما كنسجلوش نتيجة', () {
    final result = ReadingAlignmentEngine.align(
      sentence: sentence,
      transcript: 'hello there my friend',
    );
    expect(result.heardNothing, isTrue);
    expect(result.wrongCount, 0);
  });

  test('كلمات الحشو اللي كيزيدها المحرك ما كتأثرش', () {
    final result = ReadingAlignmentEngine.align(
      sentence: sentence,
      transcript: 'um I wake up uh at seven every morning',
    );
    expect(result.heardNothing, isFalse);
    expect(result.correctCount, 7);
    expect(result.extraWords, isEmpty);
    expect(result.scorePercent, 100);
  });

  test('كلمة كتنطق بحال بحال (their / there) كتتحسب صحيحة', () {
    final result = ReadingAlignmentEngine.align(
      sentence: 'Their house is near the sea.',
      transcript: 'there house is near the sea',
    );
    expect(result.correctCount, 6);
    expect(result.wrongCount, 0);
  });

  test('to / too كتتحسب صحيحة', () {
    final result = ReadingAlignmentEngine.align(
      sentence: 'I go to work by bus.',
      transcript: 'I go too work by bus',
    );
    expect(result.correctCount, 6);
    expect(result.wrongCount, 0);
  });

  test('خطأ حرف واحد فكلمة من 4+ حروف = صحيحة ماشي غلطة', () {
    final result = ReadingAlignmentEngine.align(
      sentence: 'I drink water every morning.',
      transcript: 'I drink wader every morning',
    );
    expect(result.wrongCount, 0);
    expect(result.uncertainCount, 0);
    expect(result.correctCount, 5);
    expect(result.scorePercent, 100);
  });

  test('«sevan» فبلاصة «seven» كتتحسب صحيحة', () {
    final result = ReadingAlignmentEngine.align(
      sentence: sentence,
      transcript: 'I wake up at sevan every morning',
    );
    expect(result.correctCount, 7);
    expect(result.wrongCount, 0);
  });

  test('الرقم 7 كيتقرا «seven»', () {
    final result = ReadingAlignmentEngine.align(
      sentence: sentence,
      transcript: 'I wake up at 7 every morning',
    );
    expect(result.correctCount, 7);
    expect(result.wrongCount, 0);
  });

  test('التشكيل والحروف المشكولة ما كيأثروش', () {
    final result = ReadingAlignmentEngine.align(
      sentence: 'I drink café au lait every morning.',
      transcript: 'I drink cafe au lait every morning',
    );
    expect(result.correctCount, 7);
    expect(result.wrongCount, 0);
  });

  test('كلمة زايدة فوسط الجملة ما كتخلطش المحاذاة', () {
    final result = ReadingAlignmentEngine.align(
      sentence: sentence,
      transcript: 'so I wake up at seven every single morning today',
    );
    expect(result.correctCount, 7);
    expect(result.wrongCount, 0);
    expect(result.extraWords.length, 3);
  });

  test('كلمة ناقصة كتحيد غير هي، والباقي كيبقى فبلاصتو', () {
    final result = ReadingAlignmentEngine.align(
      sentence: sentence,
      transcript: 'I wake seven every morning',
    );
    expect(result.correctCount, 5);
    expect(result.wrongCount, 1);
    expect(result.uncertainCount, 1);
    expect(result.wordsToRetry, contains('up'));
  });

  test('كلمة وظيفية ضاعت (the) = مشكوك فيها ماشي غلطة', () {
    final result = ReadingAlignmentEngine.align(
      sentence: 'The bus is slow, but I am happy.',
      transcript: 'bus is slow but I am happy',
    );
    expect(result.wrongCount, 0);
    expect(result.uncertainCount, 1);
  });

  test('ثقة 0 (المحرك ما عطاناش ثقة) ما كتخليش الكلمات مشكوك فيها', () {
    final result = ReadingAlignmentEngine.align(
      sentence: sentence,
      transcript: 'I wake up at seven every morning',
      confidence: 0,
    );
    expect(result.correctCount, 7);
    expect(result.uncertainCount, 0);
    expect(result.scorePercent, 100);
  });

  test('ثقة ضعيفة فالمحرك كتحول الغلط لمشكوك فيه', () {
    final result = ReadingAlignmentEngine.align(
      sentence: 'My sister drinks tea, not coffee.',
      transcript: 'My sister drinks milk, not coffee',
      confidence: 0.25,
    );
    expect(result.wrongCount, 0);
    expect(result.uncertainCount, greaterThan(0));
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

  test('ثقة ضعيفة كتولي مشكوك فيها، وما كتعطيش 100%', () {
    final result = ReadingAlignmentEngine.align(
      sentence: sentence,
      transcript: 'I wake up at seven every morning',
      confidence: 0.2,
    );
    expect(result.correctCount, 0);
    expect(result.uncertainCount, 7);
    expect(result.wrongCount, 0);
    // قبل: 100% حيت المشكوك فيه ما كيتحسبش، فالمقام كيبقى 0.
    expect(result.hasScore, isFalse);
    expect(result.scorePercent, 0);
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

  test('كل الكلمات مشكوك فيها = ما كاينة حتى نتيجة، ماشي 100%', () {
    final result = ReadingAlignmentEngine.align(
      sentence: sentence,
      transcript: 'I wake up at seven every morning',
      confidence: 0.2,
    );
    expect(result.uncertainCount, 7);
    expect(result.countedCount, 0);
    expect(result.hasScore, isFalse);
    expect(result.scorePercent, 0);
  });

  test('كلام ما عندو حتى علاقة بالجملة = ما تسجلش، ماشي 0%', () {
    final result = ReadingAlignmentEngine.align(
      sentence: sentence,
      transcript: 'we walk down to the shop today',
    );
    expect(result.heardNothing, isTrue);
    expect(result.hasScore, isFalse);
    expect(result.scorePercent, 0);
  });

  test('غلطة وحدة فسبعة كتتحسب 86% كيف كانت', () {
    final result = ReadingAlignmentEngine.align(
      sentence: sentence,
      transcript: 'I wake up at six every morning',
    );
    expect(result.correctCount, 6);
    expect(result.wrongCount, 1);
    expect(result.hasScore, isTrue);
    expect(result.scorePercent, 86);
  });
}
