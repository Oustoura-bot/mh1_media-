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

  test('ثقة ضعيفة ما كتخبيش الغلط', () {
    // الأجهزة كترجع 0.3 على قراءة صحيحة، فالثقة ما كتقلبش الغلط
    // لـ«مشكوك فيها» — وإلا كل خطأ كيختفي على الهاتف.
    final result = ReadingAlignmentEngine.align(
      sentence: 'My sister drinks tea, not coffee.',
      transcript: 'My sister drinks milk, not coffee',
      confidence: 0.25,
    );
    expect(result.wrongCount, 1);
    expect(result.correctCount, 5);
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

  test('الاختصارات: don\u2019t = do not = dont', () {
    final spelled = ReadingAlignmentEngine.align(
      sentence: "I don't drink coffee.",
      transcript: 'i dont drink coffee',
    );
    expect(spelled.correctCount, 5);
    expect(spelled.wrongCount, 0);

    final expanded = ReadingAlignmentEngine.align(
      sentence: "I don't drink coffee.",
      transcript: 'I do not drink coffee',
    );
    expect(expanded.correctCount, 5);
    expect(expanded.wrongCount, 0);
  });

  test('ثقة ضعيفة ما كتحيدش الكلمات اللي تطابقات بالضبط', () {
    // الثقة اللي كيرجعها المحرك على الجملة ماشي على كل كلمة: أجهزة حقيقية
    // كترجع 0.3 على قراءة صحيحة، وما خاصهاش تحيد النتيجة كاملة.
    final result = ReadingAlignmentEngine.align(
      sentence: sentence,
      transcript: 'I wake up at seven every morning',
      confidence: 0.2,
    );
    expect(result.correctCount, 7);
    expect(result.uncertainCount, 0);
    expect(result.hasScore, isTrue);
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

  test('كل الكلمات مشكوك فيها = ما كاينة حتى نتيجة، ماشي 100%', () {
    // حالة نظرية: ما تأكداتش حتى كلمة (كلها مشكوك فيها) — ما كنعطيوش 100%.
    const result = SentenceReadingResult(
      sentence: sentence,
      transcript: 'I wake up at seven every morning',
      words: [
        ReadingWordResult(word: 'I', status: ReadingWordStatus.uncertain),
        ReadingWordResult(word: 'wake', status: ReadingWordStatus.uncertain),
      ],
      extraWords: <String>[],
      confidence: 0.2,
    );
    expect(result.countedCount, 0);
    expect(result.hasScore, isFalse);
    expect(result.scorePercent, 0);
  });

  // تقرير المستعمل 22 دجنبر: النص المسموع كان صحيح تقريباً ولكن ما تعطاتش
  // حتى نتيجة. هاد الجوج اختبارات كيمنعو رجوع المشكل.
  test('جملة المستعمل: «I\'ll» فبلاصة «I» = 8 صحيحة وغلطة وحدة (89%)', () {
    final result = ReadingAlignmentEngine.align(
      sentence: 'I make coffee and I eat bread with cheese.',
      transcript: "I'll make coffee and I eat bread with cheese",
    );
    expect(result.heardNothing, isFalse);
    expect(result.hasScore, isTrue);
    expect(result.correctCount, 8);
    expect(result.wrongCount, 1);
    expect(result.scorePercent, 89);
  });

  test('نفس الجملة بثقة ضعيفة (0.3) كتبقى 89% (الغلط ما كيتخباش)', () {
    final result = ReadingAlignmentEngine.align(
      sentence: 'I make coffee and I eat bread with cheese.',
      transcript: "I'll make coffee and I eat bread with cheese",
      confidence: 0.3,
    );
    expect(result.hasScore, isTrue);
    expect(result.correctCount, 8);
    expect(result.wrongCount, 1);
    expect(result.scorePercent, 89);
  });

  test('الاختصار والنقطة فآخر الجملة ما كيكسروش المقارنة', () {
    final apostrophe = ReadingAlignmentEngine.align(
      sentence: "I don't drink coffee.",
      transcript: "I don't drink coffee",
    );
    expect(apostrophe.correctCount, 5);
    expect(apostrophe.wrongCount, 0);
    expect(apostrophe.hasScore, isTrue);

    final trailingPeriod = ReadingAlignmentEngine.align(
      sentence: 'I make coffee and I eat bread with cheese.',
      transcript: 'I make coffee and I eat bread with cheese.',
    );
    expect(trailingPeriod.correctCount, 9);
    expect(trailingPeriod.wrongCount, 0);
  });

  test('«I\'ll» ماشي «I»: كتتحسب غلطة (قرار المستعمل)', () {
    final result = ReadingAlignmentEngine.align(
      sentence: 'I make coffee and I eat bread with cheese.',
      transcript: "I'll make coffee and I eat bread with cheese",
    );
    expect(result.wrongCount, 1);
    expect(result.scorePercent, 89);
  });

  test('«can\'t» ماشي «can»: كتتحسب غلطة', () {
    final result = ReadingAlignmentEngine.align(
      sentence: 'I can swim.',
      transcript: "I can't swim",
    );
    expect(result.wrongCount, 1);
    expect(result.correctCount, 3);
  });

  test('الاختصارات الحقيقية (نفس الكلمة مكتوبة قصيرة) ما كتتحسبش غلطات', () {
    final pairs = <String, String>{
      "I don't drink coffee.": 'I do not drink coffee',
      "I'm happy today.": 'I am happy today',
      "It's cold today.": 'It is cold today',
      "We're going home.": 'We are going home',
    };
    for (final entry in pairs.entries) {
      final result = ReadingAlignmentEngine.align(
        sentence: entry.key,
        transcript: entry.value,
      );
      expect(result.wrongCount, 0, reason: entry.key);
      expect(result.hasScore, isTrue, reason: entry.key);
    }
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
