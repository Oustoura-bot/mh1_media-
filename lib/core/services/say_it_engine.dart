import 'pronunciation_scorer.dart';

/// حكم محاولة واحدة فـ«قولها بالإنجليزية».
enum SayItVerdict { correct, close, wrong, noSpeech }

/// نتيجة محاولة: شنو سمعنا، شحال قرب من الجملة الهدف، وشنو ناقص.
class SayItResult {
  const SayItResult({
    required this.verdict,
    required this.percent,
    required this.targetEn,
    required this.spokenEn,
    required this.missingWords,
  });

  final SayItVerdict verdict;
  final int percent;

  /// الجملة الصحيحة اللي خاص المتعلم يقولها.
  final String targetEn;

  /// اللي تعرف عليه المحرك من نطق المتعلم.
  final String spokenEn;

  /// الكلمات اللي ما تلعباتش (ولا تلعبات ناقصة).
  final List<String> missingWords;

  bool get isCorrect => verdict == SayItVerdict.correct;

  String get headlineAr {
    switch (verdict) {
      case SayItVerdict.correct:
        return 'مزيان! هادي هي الجملة.';
      case SayItVerdict.close:
        return 'قريب بزاف — كمّل الكلمات اللي ناقصة.';
      case SayItVerdict.wrong:
        // \u2066…\u2069 (LTR isolate): الجملة الإنجليزية كتبقى LTR وسط السطر
        // العربي، وإلا علامة الاستفهام كتقلب للبداية («?Hello»).
        return 'صحّح كلامك: قول «\u2066$targetEn\u2069»';
      case SayItVerdict.noSpeech:
        return 'ما سمعناش كلام واضح. عاود بصوت عالي شوية.';
    }
  }
}

/// محرك «قولها بالإنجليزية»: كيقارن الجملة اللي قالها المتعلم بالجملة الهدف
/// محلياً 100% (بلا شبكة وبلا أي API)، وكيرجع تصحيح واضح.
///
/// قبل المقارنة كنوحّدو الاختصارات («I'm» = «I am»، «don't» = «do not»)
/// باش المتعلم ما يتحاسبش على شكل الكتابة وهو كيهدر.
class SayItEngine {
  const SayItEngine._();

  /// من هنا لفوق: صحيحة.
  static const int correctPercent = 80;

  /// من هنا لفوق: قريبة (خاصها غير كلمة ولا جوج).
  static const int closePercent = 45;

  static const Map<String, String> _contractions = {
    "i'm": 'i am',
    'im': 'i am',
    "i've": 'i have',
    "i'll": 'i will',
    "i'd": 'i would',
    "you're": 'you are',
    "you've": 'you have',
    "you'll": 'you will',
    "he's": 'he is',
    "she's": 'she is',
    "it's": 'it is',
    "we're": 'we are',
    "they're": 'they are',
    "that's": 'that is',
    "there's": 'there is',
    "what's": 'what is',
    "don't": 'do not',
    "doesn't": 'does not',
    "didn't": 'did not',
    "can't": 'can not',
    'cannot': 'can not',
    "won't": 'will not',
    "isn't": 'is not',
    "aren't": 'are not',
    "wasn't": 'was not',
    "weren't": 'were not',
    "haven't": 'have not',
    "hasn't": 'has not',
    "couldn't": 'could not',
    "wouldn't": 'would not',
    "shouldn't": 'should not',
    "let's": 'let us',
  };

  /// تطبيع النص: حروف صغيرة، بلا ترقيم، والاختصارات مفتوحة.
  static String normalize(String text) {
    final lowered = text
        .toLowerCase()
        .replaceAll('\u2019', "'")
        .replaceAll('\u2018', "'")
        .replaceAll(RegExp(r"[^a-z0-9']"), ' ');
    final words = <String>[];
    for (final raw in lowered.split(RegExp(r'\s+'))) {
      final word = raw.trim();
      if (word.isEmpty) continue;
      final expanded = _contractions[word];
      if (expanded != null) {
        words.addAll(expanded.split(' '));
      } else {
        words.add(word.replaceAll("'", ''));
      }
    }
    return words.where((w) => w.isNotEmpty).join(' ');
  }

  static SayItResult evaluate({
    required String targetEn,
    required String spokenEn,
  }) {
    final target = targetEn.trim();
    final spoken = spokenEn.trim();
    if (spoken.isEmpty) {
      return SayItResult(
        verdict: SayItVerdict.noSpeech,
        percent: 0,
        targetEn: target,
        spokenEn: '',
        missingWords: const <String>[],
      );
    }

    final score = PronunciationScorer.score(
      target: normalize(target),
      spoken: normalize(spoken),
    );

    final SayItVerdict verdict;
    if (score.percent >= correctPercent) {
      verdict = SayItVerdict.correct;
    } else if (score.percent >= closePercent) {
      verdict = SayItVerdict.close;
    } else {
      verdict = SayItVerdict.wrong;
    }

    final missing = <String>[];
    for (final problem in score.problems) {
      final word = problem.targetWord;
      if (word.isNotEmpty && !missing.contains(word)) missing.add(word);
    }

    return SayItResult(
      verdict: verdict,
      percent: score.percent,
      targetEn: target,
      spokenEn: spoken,
      missingWords: missing,
    );
  }

  /// تلميح بلا ما نكشف الجملة: أول حرف من كل كلمة، والباقي نقط.
  static String maskHint(String targetEn) {
    final parts = <String>[];
    for (final word in targetEn.split(RegExp(r'\s+'))) {
      final letters = word.replaceAll(RegExp(r'[^A-Za-z0-9]'), '');
      if (letters.isEmpty) continue;
      if (letters.length == 1) {
        parts.add(letters);
      } else {
        parts.add('${letters[0]}${'\u2022' * (letters.length - 1)}');
      }
    }
    return parts.join(' ');
  }
}
