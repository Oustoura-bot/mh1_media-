import '../../domain/models/writing_models.dart';

/// فحص واحد من فحوصات تصحيح الفقرة.
class ParagraphCheck {
  final String labelAr;
  final bool passed;
  final String detailAr;

  const ParagraphCheck({
    required this.labelAr,
    required this.passed,
    required this.detailAr,
  });
}

/// نتيجة تصحيح فقرة: الأعداد + الفحوصات + النقاط.
class ParagraphEvaluation {
  final int wordCount;
  final int sentenceCount;
  final List<String> usedKeyWords;
  final List<String> missingKeyWords;
  final List<String> usedLinkWords;
  final List<String> missingLinkWords;
  final List<ParagraphCheck> checks;

  /// من 0 حتى 1.
  final double score;
  final String summaryAr;

  /// واش المتعلم ما كتبش حتى حاجة.
  final bool isEmpty;

  const ParagraphEvaluation({
    required this.wordCount,
    required this.sentenceCount,
    required this.usedKeyWords,
    required this.missingKeyWords,
    required this.usedLinkWords,
    required this.missingLinkWords,
    required this.checks,
    required this.score,
    required this.summaryAr,
    required this.isEmpty,
  });

  int get percent => (score * 100).round();

  List<ParagraphCheck> get failedChecks =>
      checks.where((check) => !check.passed).toList();
}

/// تصحيح فقرة بلا إنترنت وبلا أي خدمة خارجية.
///
/// كنفحصو غير الشكل: عدد الكلمات والجمل، الكلمات المفتاحية، روابط الربط،
/// الحرف الكبير فالبداية، وعلامة الترقيم فالآخر. **ماشي** تصحيح معنى ولا
/// نحو كامل، وهادشي كيتقال للمتعلم فكل مرة.
class ParagraphEvaluator {
  const ParagraphEvaluator._();

  static const String disclaimerAr =
      'تصحيح تقريبي بلا إنترنت: كنفحصو عدد الكلمات والجمل، الكلمات والروابط '
      'اللي طلبناها، الحرف الكبير فالبداية، وعلامة الترقيم فالآخر. ماشي تصحيح '
      'معنى ولا نحو كامل.';

  /// «كلمة» / «كلمتان» / «4 كلمات» / «49 كلمة» — بلا ما يبان النص مكسور.
  static String wordsLabelAr(int count) =>
      _countLabelAr(count, 'كلمة واحدة', 'كلمتان', 'كلمات', 'كلمة');

  /// «جملة» / «جملتان» / «4 جمل» / «49 جملة».
  static String sentencesLabelAr(int count) =>
      _countLabelAr(count, 'جملة واحدة', 'جملتان', 'جمل', 'جملة');

  static String _countLabelAr(
    int count,
    String one,
    String two,
    String few,
    String many,
  ) {
    if (count == 1) return one;
    if (count == 2) return two;
    if (count >= 3 && count <= 10) return '$count $few';
    return '$count $many';
  }

  /// كلمة إنجليزية: حروف + فاصلة عليا داخلية (don't، I'm).
  static final RegExp _wordPattern = RegExp(r"[A-Za-z][A-Za-z']*");

  /// الكلمة كتسالي عند نقطة ولا علامة استفهام ولا تعجب.
  static final RegExp _sentenceChunk = RegExp(r'[^.!?]+');

  /// كلمات النص بالحروف الصغيرة.
  static List<String> words(String text) {
    return _wordPattern
        .allMatches(text.replaceAll('\u2019', "'"))
        .map((match) => match.group(0)!.toLowerCase())
        .toList();
  }

  /// جمل النص، بلا فراغات.
  static List<String> sentences(String text) {
    return text
        .split(RegExp(r'[.!?]+'))
        .map((sentence) => sentence.trim())
        .where((sentence) => sentence.isNotEmpty)
        .toList();
  }

  /// واش الكلمة (ولا تصريف بسيط ديالها) موجودة فالنص.
  ///
  /// «work» كتقبل «works» و«working»؛ وهادشي كافي باش المتعلم ما يتحاسبش
  /// على التصريف حيت مازال ما وصلش ليه.
  static bool containsWord(List<String> tokens, String word) {
    final target = word.trim().toLowerCase();
    if (target.isEmpty) return false;
    for (final token in tokens) {
      if (token == target) return true;
      if (target.length >= 3 && token.startsWith(target)) return true;
    }
    return false;
  }

  /// كل جملة كتبدا بحرف كبير.
  static bool startsWithCapital(List<String> sentences) {
    for (final sentence in sentences) {
      final first = sentence.isEmpty ? '' : sentence[0];
      if (!RegExp(r'[A-Z]').hasMatch(first)) return false;
    }
    return sentences.isNotEmpty;
  }

  /// كل جملة كتسالي بنقطة ولا علامة استفهام ولا تعجب.
  static bool endsWithPunctuation(String text) {
    final matches = _sentenceChunk.allMatches(text);
    var found = false;
    for (final match in matches) {
      final chunk = match.group(0)!.trim();
      if (chunk.isEmpty) continue;
      found = true;
      if (match.end >= text.length) return false;
      if (!'.!?'.contains(text[match.end])) return false;
    }
    return found;
  }

  /// جملة كاملة: على الأقل 3 كلمات (ماشي «Yes.» ولا «My family.»).
  static bool everySentenceIsComplete(List<String> sentences) {
    if (sentences.isEmpty) return false;
    for (final sentence in sentences) {
      if (words(sentence).length < 3) return false;
    }
    return true;
  }

  /// تصحيح فقرة كاملة مقابل الموضوع.
  static ParagraphEvaluation evaluate({
    required ParagraphTask task,
    required String text,
  }) {
    final clean = text.trim();
    final tokens = words(clean);
    final sentenceList = sentences(clean);
    final wordCount = tokens.length;
    final sentenceCount = sentenceList.length;

    final usedKeyWords = <String>[];
    final missingKeyWords = <String>[];
    for (final word in task.keyWords) {
      if (containsWord(tokens, word)) {
        usedKeyWords.add(word);
      } else {
        missingKeyWords.add(word);
      }
    }

    final usedLinkWords = <String>[];
    final missingLinkWords = <String>[];
    for (final link in task.linkWords) {
      if (containsWord(tokens, link)) {
        usedLinkWords.add(link);
      } else {
        missingLinkWords.add(link);
      }
    }

    if (clean.isEmpty) {
      return ParagraphEvaluation(
        wordCount: 0,
        sentenceCount: 0,
        usedKeyWords: const [],
        missingKeyWords: task.keyWords,
        usedLinkWords: const [],
        missingLinkWords: task.linkWords,
        checks: [
          for (final label in _labels)
            ParagraphCheck(
              labelAr: label,
              passed: false,
              detailAr: 'ما كاين حتى نص باش نفحصوه.',
            ),
        ],
        score: 0,
        summaryAr: 'ما كتبتي حتى حاجة. كتب 4 حتى 6 جمل بالإنجليزية على الموضوع '
            'ديال المستوى ${task.levelCode}، من بعد دوس على «صحّح الفقرة».',
        isEmpty: true,
      );
    }

    final checks = <ParagraphCheck>[
      ParagraphCheck(
        labelAr: _labels[0],
        passed: wordCount >= task.minWords && wordCount <= task.maxWords,
        detailAr: wordCount < task.minWords
            ? 'كتبت ${wordsLabelAr(wordCount)}. زيد شحال ${task.minWords - wordCount} '
                'كلمة باش توصل للحد الأدنى (${task.wordRangeAr}).'
            : wordCount > task.maxWords
                ? 'كتبت ${wordsLabelAr(wordCount)}. نقص شحال ${wordCount - task.maxWords} '
                    'كلمة، الفقرة خاصها تبقى (${task.wordRangeAr}).'
                : 'كتبت ${wordsLabelAr(wordCount)}، وداخل فالمطلوب (${task.wordRangeAr}).',
      ),
      ParagraphCheck(
        labelAr: _labels[1],
        passed: sentenceCount >= task.minSentences &&
            sentenceCount <= task.maxSentences,
        detailAr: sentenceCount < task.minSentences
            ? 'عندك ${sentencesLabelAr(sentenceCount)}. زيد حتى ${task.minSentences} جمل '
                '(${task.sentenceRangeAr}).'
            : sentenceCount > task.maxSentences
                ? 'عندك ${sentencesLabelAr(sentenceCount)}. جمع جوج جمل فجملة وحدة باش تبقى '
                    '(${task.sentenceRangeAr}).'
                : 'عندك ${sentencesLabelAr(sentenceCount)}، وداخل فالمطلوب (${task.sentenceRangeAr}).',
      ),
      ParagraphCheck(
        labelAr: _labels[2],
        passed: usedKeyWords.length >= task.minKeyWords,
        detailAr: usedKeyWords.length >= task.minKeyWords
            ? 'استعملت ${usedKeyWords.length} من ${task.keyWords.length} كلمة '
                'من كلمات المستوى: ${usedKeyWords.join('، ')}.'
            : 'استعملت ${usedKeyWords.length} من ${task.keyWords.length} كلمة '
                '(خاصك على الأقل ${task.minKeyWords}). '
                '${missingKeyWords.isEmpty ? '' : 'ما لقيتش: ${missingKeyWords.join('، ')}.'}',
      ),
      ParagraphCheck(
        labelAr: _labels[3],
        passed: usedLinkWords.length >= task.minLinkWords,
        detailAr: usedLinkWords.length >= task.minLinkWords
            ? 'ربطت الجمل بـ: ${usedLinkWords.join('، ')}.'
            : 'لقيت ${usedLinkWords.length} رابط من ${task.linkWords.length} '
                '(خاصك على الأقل ${task.minLinkWords}). جرّب: '
                '${task.linkWords.join(' / ')}.',
      ),
      ParagraphCheck(
        labelAr: _labels[4],
        passed: startsWithCapital(sentenceList),
        detailAr: startsWithCapital(sentenceList)
            ? 'كل جملة كتبدا بحرف كبير.'
            : 'شي جملة كتبدا بحرف صغير. كل جملة خاصها تبدا بحرف كبير '
                '(My / I / The …).',
      ),
      ParagraphCheck(
        labelAr: _labels[5],
        passed: endsWithPunctuation(clean),
        detailAr: endsWithPunctuation(clean)
            ? 'كل جملة كتسالي بعلامة ترقيم.'
            : 'شي جملة ما كتساليش بنقطة. حط «.» فآخر كل جملة، و«?» فالسؤال.',
      ),
      ParagraphCheck(
        labelAr: _labels[6],
        passed: everySentenceIsComplete(sentenceList),
        detailAr: everySentenceIsComplete(sentenceList)
            ? 'كل جملة فيها على الأقل 3 كلمات.'
            : 'كاينة جملة قصيرة بزاف (أقل من 3 كلمات). كمّلها بفاعل وفعل.',
      ),
    ];

    final passed = checks.where((check) => check.passed).length;
    final score = checks.isEmpty ? 0.0 : passed / checks.length;

    return ParagraphEvaluation(
      wordCount: wordCount,
      sentenceCount: sentenceCount,
      usedKeyWords: usedKeyWords,
      missingKeyWords: missingKeyWords,
      usedLinkWords: usedLinkWords,
      missingLinkWords: missingLinkWords,
      checks: checks,
      score: score,
      summaryAr: _summaryAr(score, passed, checks.length),
      isEmpty: false,
    );
  }

  static const List<String> _labels = [
    'عدد الكلمات',
    'عدد الجمل',
    'كلمات المستوى',
    'روابط الربط',
    'الحرف الكبير فالبداية',
    'علامة الترقيم فالآخر',
    'جملة كاملة',
  ];

  static String _summaryAr(double score, int passed, int total) {
    final percent = (score * 100).round();
    if (passed == total) {
      return 'مزيان بزاف: $percent٪. الفقرة كاملة على المستوى المطلوب. قارنها '
          'بالفقرة النموذجية وسجلها فالدفتر.';
    }
    if (percent >= 70) {
      return 'قريبة: $percent٪. بقاو ${total - passed} ديال الحوايج باش تكمل. '
          'صلحهم فالنص وعاود صحح.';
    }
    if (percent >= 40) {
      return 'بداية مزيانة: $percent٪. شوف الفحوصات الحمراء وصلحهم وحدة بوحدة، '
          'من بعد عاود صحح.';
    }
    return 'مازال خاصها خدمة: $percent٪. ابدا بالقالب: جملة رئيسية، جوج دعم، '
        'وجملة ختام — كل جملة بالإنجليزية وكتسالي بنقطة.';
  }
}
