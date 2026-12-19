/// نتيجة تقييم النطق: نسبة من 100، والكلمات اللي خاصها تصحيح.
class PronunciationScore {
  const PronunciationScore({
    required this.percent,
    required this.matchedWords,
    required this.totalWords,
    required this.problems,
  });

  /// النسبة من 0 لـ100.
  final int percent;
  final int matchedWords;
  final int totalWords;

  /// كل مشكل: الكلمة الهدف، اللي تعرف عليه، والحرف/المقطع اللي فيه الغلط.
  final List<PronunciationProblem> problems;

  bool get isGood => percent >= 80;
}

class PronunciationProblem {
  const PronunciationProblem({
    required this.targetWord,
    required this.spokenWord,
    required this.detailAr,
  });

  final String targetWord;
  final String spokenWord;

  /// وصف بالعربية: أشمن حرف ولا مقطع اللي فيه المشكل.
  final String detailAr;
}

/// تقييم النطق محلياً 100% (بلا شبكة): كيقارن الكلمة الهدف مع اللي تعرف عليه
/// محرك التعرف على الكلام، وكيحسب نسبة وكيقول فين الغلط بالحرف/المقطع.
///
/// كيفاش كيتحسب:
/// 1. كنقادو الكلمات الهدف والكلمات اللي تعرف عليهم (حروف صغيرة، بلا ترقيم).
/// 2. كل كلمة هدف كتتقارن مع أقرب كلمة مكتشفة (مسافة Levenshtein على الحروف).
/// 3. الكلمة اللي المسافة ديالها 0 = صحيحة، واللي المسافة <= 2 = قريبة (نص نقطة).
/// 4. النسبة = (صحيحة + 0.5 × قريبة) / عدد الكلمات × 100.
/// 5. الكلمات الغالطة كيتحدد فيها أول حرف مختلف + المقطع التقريبي.
class PronunciationScorer {
  const PronunciationScorer._();

  static PronunciationScore score({
    required String target,
    required String spoken,
  }) {
    final targetWords = _words(target);
    final spokenWords = _words(spoken);

    if (targetWords.isEmpty) {
      return const PronunciationScore(
        percent: 0,
        matchedWords: 0,
        totalWords: 0,
        problems: [],
      );
    }
    if (spokenWords.isEmpty) {
      return PronunciationScore(
        percent: 0,
        matchedWords: 0,
        totalWords: targetWords.length,
        problems: [
          for (final word in targetWords)
            PronunciationProblem(
              targetWord: word,
              spokenWord: '',
              detailAr: 'ما سمعناش هاد الكلمة. عاود قولها بصوت واضح.',
            ),
        ],
      );
    }

    final used = List<bool>.filled(spokenWords.length, false);
    var credit = 0.0;
    final problems = <PronunciationProblem>[];

    for (final word in targetWords) {
      var bestIndex = -1;
      var bestDistance = 1 << 30;
      for (var i = 0; i < spokenWords.length; i++) {
        if (used[i]) continue;
        final distance = _levenshtein(word, spokenWords[i]);
        if (distance < bestDistance) {
          bestDistance = distance;
          bestIndex = i;
        }
      }

      if (bestIndex >= 0 && bestDistance == 0) {
        used[bestIndex] = true;
        credit += 1;
        continue;
      }
      if (bestIndex >= 0 && bestDistance <= 2) {
        used[bestIndex] = true;
        credit += 0.5;
        problems.add(_problemFor(word, spokenWords[bestIndex], bestDistance));
        continue;
      }
      problems.add(
        PronunciationProblem(
          targetWord: word,
          spokenWord: bestIndex >= 0 ? spokenWords[bestIndex] : '',
          detailAr: bestIndex >= 0
              ? _problemFor(word, spokenWords[bestIndex], bestDistance).detailAr
              : 'ما سمعناش هاد الكلمة. عاود قولها بصوت واضح.',
        ),
      );
    }

    final percent = ((credit / targetWords.length) * 100).round().clamp(0, 100);
    return PronunciationScore(
      percent: percent,
      matchedWords: credit.round(),
      totalWords: targetWords.length,
      problems: problems,
    );
  }

  static PronunciationProblem _problemFor(String target, String spoken, int distance) {
    final targetLower = target.toLowerCase();
    final spokenLower = spoken.toLowerCase();
    var index = 0;
    while (index < targetLower.length &&
        index < spokenLower.length &&
        targetLower[index] == spokenLower[index]) {
      index++;
    }

    final targetChar = index < targetLower.length ? targetLower[index] : '';
    final spokenChar = index < spokenLower.length ? spokenLower[index] : '';
    final syllable = _syllableAt(targetLower, index);

    String detail;
    if (spoken.isEmpty) {
      detail = 'الكلمة ما تعرفاتش.';
    } else if (targetChar.isNotEmpty && spokenChar.isNotEmpty) {
      detail = 'الحرف "$targetChar" تبدل بـ"$spokenChar" فالمقطع "$syllable".';
    } else if (targetChar.isNotEmpty) {
      detail = 'ناقص الحرف "$targetChar" فالمقطع "$syllable".';
    } else {
      detail = 'كاين حرف زايد فآخر الكلمة.';
    }
    if (distance > 2) {
      detail = 'الكلمة بعيدة على الهدف (المسافة $distance). $detail';
    }
    return PronunciationProblem(targetWord: target, spokenWord: spoken, detailAr: detail);
  }

  /// مقطع تقريبي: من الحرف للي قبلو حتى الحرف للي من بعدو.
  static String _syllableAt(String word, int index) {
    if (word.isEmpty) return '';
    final start = (index - 1).clamp(0, word.length - 1);
    final end = (index + 2).clamp(0, word.length);
    return word.substring(start, end);
  }

  static List<String> _words(String text) => text
      .toLowerCase()
      .replaceAll(RegExp(r"[^a-z' ]"), ' ')
      .split(RegExp(r'\s+'))
      .where((w) => w.isNotEmpty)
      .toList();

  static int _levenshtein(String a, String b) {
    if (a == b) return 0;
    if (a.isEmpty) return b.length;
    if (b.isEmpty) return a.length;
    var previous = List<int>.generate(b.length + 1, (i) => i);
    for (var i = 0; i < a.length; i++) {
      final current = <int>[i + 1];
      for (var j = 0; j < b.length; j++) {
        final cost = a[i] == b[j] ? 0 : 1;
        final insert = current[j] + 1;
        final delete = previous[j + 1] + 1;
        final replace = previous[j] + cost;
        current.add([insert, delete, replace].reduce((x, y) => x < y ? x : y));
      }
      previous = current;
    }
    return previous.last;
  }
}
