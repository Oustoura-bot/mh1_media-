import 'package:befahm/core/services/say_it_engine.dart';
import 'package:flutter_test/flutter_test.dart';

/// محرك «قولها بالإنجليزية»: التصحيح خاصو يكون واضح ومحلي، والاختصارات
/// ما خاصهاش تتحاسب كغلط.
void main() {
  test('normalize expands contractions and strips punctuation', () {
    expect(SayItEngine.normalize("I'm hungry."), 'i am hungry');
    expect(SayItEngine.normalize('I do not know'), 'i do not know');
    expect(SayItEngine.normalize("Don't worry!"), 'do not worry');
    expect(SayItEngine.normalize('  I   am  tired  '), 'i am tired');
  });

  test('exact sentence is correct', () {
    final result = SayItEngine.evaluate(
      targetEn: 'I am hungry.',
      spokenEn: 'I am hungry',
    );
    expect(result.verdict, SayItVerdict.correct);
    expect(result.isCorrect, isTrue);
    expect(result.percent, 100);
    expect(result.missingWords, isEmpty);
  });

  test('contraction form is accepted as correct', () {
    final result = SayItEngine.evaluate(
      targetEn: 'I am hungry.',
      spokenEn: "I'm hungry",
    );
    expect(result.verdict, SayItVerdict.correct);
    expect(result.percent, 100);
  });

  test('missing word is close and listed', () {
    final result = SayItEngine.evaluate(
      targetEn: 'I am hungry.',
      spokenEn: 'I am',
    );
    expect(result.verdict, SayItVerdict.close);
    expect(result.missingWords, contains('hungry'));
    expect(result.headlineAr, contains('قريب'));
  });

  test('unrelated speech is wrong and shows the correction', () {
    final result = SayItEngine.evaluate(
      targetEn: 'I am hungry.',
      spokenEn: 'hello there',
    );
    expect(result.verdict, SayItVerdict.wrong);
    expect(result.headlineAr, contains('صحّح كلامك'));
    expect(result.headlineAr, contains('I am hungry.'));
  });

  test('correction keeps the English sentence LTR-isolated', () {
    final result = SayItEngine.evaluate(
      targetEn: 'Hello, how are you?',
      spokenEn: 'hello',
    );
    // \u2066\u2026\u2069: بلا هاد العزل، علامة الاستفهام كتقلب لبداية الجملة.
    expect(result.headlineAr, contains('\u2066Hello, how are you?\u2069'));
  });

  test('empty speech asks for a retry', () {
    final result = SayItEngine.evaluate(targetEn: 'I am hungry.', spokenEn: '  ');
    expect(result.verdict, SayItVerdict.noSpeech);
    expect(result.percent, 0);
  });

  test('mask hint shows first letters only', () {
    expect(SayItEngine.maskHint('I am hungry.'), 'I a\u2022 h\u2022\u2022\u2022\u2022\u2022');
    expect(SayItEngine.maskHint('I'), 'I');
  });
}
