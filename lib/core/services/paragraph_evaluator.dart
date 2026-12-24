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

  /// فحوصات الشكل (عدد الكلمات، الجمل، الترقيم…) اللي نجحو.
  final int formPassed;
  final int formTotal;

  /// فحوصات بنية النوع (أطروحة، حجج، مثال، خاتمة…) اللي نجحو.
  final int structurePassed;
  final int structureTotal;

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
    required this.formPassed,
    required this.formTotal,
    required this.structurePassed,
    required this.structureTotal,
    required this.score,
    required this.summaryAr,
    required this.isEmpty,
  });

  int get percent => (score * 100).round();

  /// نقطة البنية بوحدها: هادي اللي كتخص الفقرة ديال نوع معيّن.
  int get structurePercent =>
      structureTotal == 0 ? 0 : (structurePassed * 100 / structureTotal).round();

  /// نقطة الشكل بوحدها (الطول، الترقيم، الروابط…).
  int get formPercent =>
      formTotal == 0 ? 0 : (formPassed * 100 / formTotal).round();

  List<ParagraphCheck> get failedChecks =>
      checks.where((check) => !check.passed).toList();
}

/// تصحيح فقرة بلا إنترنت وبلا أي خدمة خارجية.
///
/// كنفحصو جوج حوايج:
/// 1. الشكل: عدد الكلمات والجمل، الحرف الكبير، علامة الترقيم، الكلمات المفروضة،
///    وروابط الربط.
/// 2. البنية ديال نوع الفقرة (إلا كان الموضوع عندو نوع): واش كاينة أطروحة،
///    جوج حجج، مثال، وخاتمة — كل نوع بالروابط اللي كتميزو.
///
/// **ماشي** تصحيح معنى ولا نحو كامل، وهادشي كيتقال للمتعلم فكل مرة.
class ParagraphEvaluator {
  const ParagraphEvaluator._();

  // ------------------------------------------------------------- العناوين

  static const String labelWords = 'عدد الكلمات';
  static const String labelSentences = 'عدد الجمل';
  static const String labelKeyWords = 'كلمات المستوى';
  static const String labelLinks = 'روابط الربط';
  static const String labelCapital = 'الحرف الكبير فالبداية';
  static const String labelPunctuation = 'علامة الترقيم فالآخر';
  static const String labelComplete = 'جملة كاملة';

  static const String disclaimerAr =
      'ملاحظات تقريبية بلا إنترنت على البنية والروابط: عدد الكلمات والجمل، '
      'الحرف الكبير، علامة الترقيم، وواش كتبت خطوات نوع الفقرة (أطروحة، حجج، '
      'مثال، خاتمة…) بكلمات جديدة ماشي تكرار. هادي ماشي نقطة على جودة الأفكار '
      'ولا تصحيح نحو — المحتوى كيتقيم من عند الأستاذ.';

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

  // ------------------------------------------------------------ أدوات النص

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

  /// رابط كيتحسب واجد: الكلمة بوحدها كتقبل التصريف، والعبارة (for example)
  /// كتقلب على حدود الكلمة باش «so» ما تتلقاش فـ«also».
  static bool usesConnector(List<String> tokens, String text, String connector) {
    final phrase = connector.trim().toLowerCase();
    if (phrase.isEmpty) return false;
    if (phrase.contains(' ')) return hasCue(text, phrase);
    return containsWord(tokens, phrase) || hasCue(text, phrase);
  }

  /// واش العبارة كاينة فالنص بحدود الكلمة (ماشي وسط كلمة أخرى).
  static bool hasCue(String text, String cue) {
    final t = _norm(text);
    final c = _norm(cue);
    if (t.isEmpty || c.isEmpty) return false;
    final pattern =
        RegExp(r'(^|[^a-z])' + RegExp.escape(c) + r'([^a-z]|$)');
    return pattern.hasMatch(t);
  }

  static String _norm(String text) => text
      .toLowerCase()
      .replaceAll('\u2019', "'")
      .replaceAll(RegExp(r'\s+'), ' ')
      .trim();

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

  // ------------------------------------------------------------- التصحيح

  /// العناوين اللي كيبان بيهم التصحيح لهاد الموضوع.
  static List<String> formLabels(ParagraphTask task) => [
        labelWords,
        labelSentences,
        if (task.minKeyWords > 0) labelKeyWords,
        labelLinks,
        labelCapital,
        labelPunctuation,
        labelComplete,
      ];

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
    final connectors = task.connectors;

    final typeChecks = task.type == null
        ? const <ParagraphCheck>[]
        : typeChecksFor(type: task.type!, sentences: sentenceList);

    if (clean.isEmpty) {
      final labels = formLabels(task);
      return ParagraphEvaluation(
        formPassed: 0,
        formTotal: labels.length,
        structurePassed: 0,
        structureTotal: typeChecks.length,
        wordCount: 0,
        sentenceCount: 0,
        usedKeyWords: const [],
        missingKeyWords: task.keyWords,
        usedLinkWords: const [],
        missingLinkWords: connectors,
        checks: [
          for (final label in labels)
            ParagraphCheck(
              labelAr: label,
              passed: false,
              detailAr: 'ما كاين حتى نص باش نفحصوه.',
            ),
          ...typeChecks,
        ],
        score: 0,
        summaryAr: _emptySummaryAr(task),
        isEmpty: true,
      );
    }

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
    for (final link in connectors) {
      if (usesConnector(tokens, clean, link)) {
        usedLinkWords.add(link);
      } else {
        missingLinkWords.add(link);
      }
    }

    final checks = <ParagraphCheck>[
      ParagraphCheck(
        labelAr: labelWords,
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
        labelAr: labelSentences,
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
      if (task.minKeyWords > 0)
        ParagraphCheck(
          labelAr: labelKeyWords,
          passed: usedKeyWords.length >= task.minKeyWords,
          detailAr: usedKeyWords.length >= task.minKeyWords
              ? 'استعملت ${usedKeyWords.length} من ${task.keyWords.length} كلمة '
                  'من كلمات المستوى: ${usedKeyWords.join('، ')}.'
              : 'استعملت ${usedKeyWords.length} من ${task.keyWords.length} كلمة '
                  '(خاصك على الأقل ${task.minKeyWords}). '
                  '${missingKeyWords.isEmpty ? '' : 'ما لقيتش: ${missingKeyWords.join('، ')}.'}',
        ),
      ParagraphCheck(
        labelAr: labelLinks,
        passed: usedLinkWords.length >= task.minLinkWords,
        detailAr: usedLinkWords.length >= task.minLinkWords
            ? 'ربطت الجمل بـ: ${usedLinkWords.take(6).join('، ')}.'
            : 'لقيت ${usedLinkWords.length} رابط من ${connectors.length} '
                '(خاصك على الأقل ${task.minLinkWords}). جرّب: '
                '${connectors.take(6).join(' / ')}.',
      ),
      ParagraphCheck(
        labelAr: labelCapital,
        passed: startsWithCapital(sentenceList),
        detailAr: startsWithCapital(sentenceList)
            ? 'كل جملة كتبدا بحرف كبير.'
            : 'شي جملة كتبدا بحرف صغير. كل جملة خاصها تبدا بحرف كبير '
                '(My / I / The …).',
      ),
      ParagraphCheck(
        labelAr: labelPunctuation,
        passed: endsWithPunctuation(clean),
        detailAr: endsWithPunctuation(clean)
            ? 'كل جملة كتسالي بعلامة ترقيم.'
            : 'شي جملة ما كتساليش بنقطة. حط «.» فآخر كل جملة، و«?» فالسؤال.',
      ),
      ParagraphCheck(
        labelAr: labelComplete,
        passed: everySentenceIsComplete(sentenceList),
        detailAr: everySentenceIsComplete(sentenceList)
            ? 'كل جملة فيها على الأقل 3 كلمات.'
            : 'كاينة جملة قصيرة بزاف (أقل من 3 كلمات). كمّلها بفاعل وفعل.',
      ),
      ...typeChecks,
    ];

    final passed = checks.where((check) => check.passed).length;
    final score = checks.isEmpty ? 0.0 : passed / checks.length;
    final formTotal = formLabels(task).length;
    final formPassed =
        checks.take(formTotal).where((check) => check.passed).length;
    final structurePassed =
        checks.skip(formTotal).where((check) => check.passed).length;

    return ParagraphEvaluation(
      formPassed: formPassed,
      formTotal: formTotal,
      structurePassed: structurePassed,
      structureTotal: typeChecks.length,
      wordCount: wordCount,
      sentenceCount: sentenceCount,
      usedKeyWords: usedKeyWords,
      missingKeyWords: missingKeyWords,
      usedLinkWords: usedLinkWords,
      missingLinkWords: missingLinkWords,
      checks: checks,
      score: score,
      summaryAr: _summaryAr(
        score: score,
        passed: passed,
        total: checks.length,
        type: task.type,
        structurePassed: structurePassed,
        structureTotal: typeChecks.length,
      ),
      isEmpty: false,
    );
  }

  static String _emptySummaryAr(ParagraphTask task) {
    final type = task.type;
    if (type == null) {
      return 'ما كتبتي حتى حاجة. كتب 4 حتى 6 جمل بالإنجليزية على الموضوع '
          'ديال المستوى ${task.levelCode}، من بعد دوس على «صحّح الفقرة».';
    }
    return 'ما كتبتي حتى حاجة. كتب فقرة ${type.labelAr} (بين ${task.minWords} '
        'و${task.maxWords} كلمة) على هاد الموضوع، من بعد دوس على «صحّح الفقرة».';
  }

  static String _summaryAr({
    required double score,
    required int passed,
    required int total,
    required ParagraphType? type,
    required int structurePassed,
    required int structureTotal,
  }) {
    if (type != null) {
      // فقرة من نوع: الحكم على الخطوات، ماشي نسبة على المقال.
      final steps = '$structurePassed من $structureTotal خطوات';
      if (structurePassed == structureTotal) {
        return 'مزيان بزاف: $steps. النوع: ${type.labelAr}. الفقرة كاملة على '
            'المستوى المطلوب — قارنها بالفقرة النموذجية وسجلها فالدفتر.';
      }
      if (structurePassed * 2 >= structureTotal) {
        return 'قريبة: $steps. النوع: ${type.labelAr}. بقاو '
            '${structureTotal - structurePassed} ديال الخطوات — صلحهم فالنص '
            'وعاود صحح.';
      }
      return 'مازال خاصها خدمة: $steps. النوع: ${type.labelAr}. ابدا بالبنية: '
          'شوف خطوات النوع فالفوق، وكتب كل خطوة بجملة وحدة.';
    }
    final percent = (score * 100).round();
    if (passed == total) {
      return 'مزيان بزاف: $percent٪. الفقرة كاملة على المستوى المطلوب. '
          'قارنها بالفقرة النموذجية وسجلها فالدفتر.';
    }
    if (percent >= 70) {
      return 'قريبة: $percent٪. بقاو ${total - passed} ديال الحوايج باش '
          'تكمل. صلحهم فالنص وعاود صحح.';
    }
    if (percent >= 40) {
      return 'بداية مزيانة: $percent٪. شوف الفحوصات الحمراء وصلحهم وحدة '
          'بوحدة، من بعد عاود صحح.';
    }
    return 'مازال خاصها خدمة: $percent٪. ابدا بالقالب: جملة رئيسية، جوج دعم، '
        'وجملة ختام — كل جملة بالإنجليزية وكتسالي بنقطة.';
  }

  // -------------------------------------------------------- فحوصات النوع

  /// فحوصات بنية النوع: كلشي بالروابط والكلمات المفاتيح اللي كتميز النوع،
  /// ماشي تحليل لغوي كامل.
  static List<ParagraphCheck> typeChecksFor({
    required ParagraphType type,
    required List<String> sentences,
  }) {
    switch (type.code) {
      case 'argumentative':
        return _argumentativeChecks(sentences);
      case 'descriptive':
        return _descriptiveChecks(sentences);
      case 'narrative':
        return _narrativeChecks(sentences);
      case 'expository':
        return _expositoryChecks(sentences);
      case 'opinion':
        return _opinionChecks(sentences);
      default:
        return const [];
    }
  }

  // ---------------------------------------------------------- الحجاجية

  static const List<String> _thesisCues = [
    'i think', 'i believe', 'in my opinion', 'in my view',
    'from my point of view', 'i agree', 'i disagree', 'should',
    'should not', 'must', 'ought to', 'need to',
    'needs to', 'is important', 'are important', 'is necessary',
    'are necessary', 'is better', 'are better', 'the best',
    'is useful', 'are useful', 'is harmful', 'are harmful',
    'is dangerous', 'it is clear', 'it is true', 'we have to',
    'i am sure', 'is a good idea', 'is a bad idea', 'is worth',
    'plays a big role',
  ];

  static const List<String> _firstArgumentCues = [
    'first', 'firstly', 'first of all', 'to begin with',
    'the first reason', 'one reason', 'on the one hand',
  ];

  static const List<String> _secondArgumentCues = [
    'second', 'secondly', 'moreover', 'in addition',
    'furthermore', 'besides', 'another reason', 'what is more',
    'also',
  ];

  static const List<String> _exampleCues = [
    'for example', 'for instance', 'such as', 'e.g',
    'a good example', 'for this reason', 'in my experience', 'in my school',
    'in my city', 'research shows', 'studies show', 'we can see',
  ];

  static const List<String> _conclusionCues = [
    'in conclusion', 'to conclude', 'in short', 'in summary',
    'to sum up', 'all in all', 'therefore', 'thus',
    'as a result', 'for all these reasons', 'for these reasons', 'finally',
    'i still think',
  ];

  static List<ParagraphCheck> _argumentativeChecks(List<String> sentences) {
    final first = _firstSentence(sentences);
    final last = _lastSentence(sentences);
    final thesisContent = _contentWords(first);
    final hasThesis =
        _hasAny(first, _thesisCues) || _hasAny(first, _stanceCues);

    final firstArgument = _argumentIndex(
      sentences,
      from: 1,
      known: thesisContent,
      markers: _firstArgumentCues,
    );
    final secondArgument = _argumentIndex(
      sentences,
      from: firstArgument >= 0 ? firstArgument + 1 : 1,
      known: <String>{
        ...thesisContent,
        if (firstArgument >= 0) ..._contentWords(sentences[firstArgument]),
      },
      markers: _secondArgumentCues,
    );
    final example = _exampleIndex(sentences, thesisContent);
    final hasConclusion = _hasAny(last, _conclusionCues);
    final freshIdeas = _distinctContentCount(sentences);

    return [
      ParagraphCheck(
        labelAr: 'الأطروحة (جملة الرأي)',
        passed: hasThesis,
        detailAr: hasThesis
            ? 'الجملة الأولى فيها موقف واضح — هادي هي الأطروحة.'
            : 'الجملة الأولى كتوصف بلا موقف. عطي رأيك بوضوح: «… should …»، '
                '«… is better»، ولا «In my opinion, …».',
      ),
      ParagraphCheck(
        labelAr: 'الحجة الأولى',
        passed: firstArgument >= 0,
        detailAr: firstArgument >= 0
            ? 'الحجة الأولى كتزيد معلومة جديدة وكتسند الأطروحة.'
            : 'ما لقيتش حجة أولى حقيقية. الحجة ماشي جملة كتعاود الأطروحة: عطي '
                'سبب جديد وربطو بـ«First, …» ولا «because».',
      ),
      ParagraphCheck(
        labelAr: 'مثال ولا دليل',
        passed: example >= 0,
        detailAr: example >= 0
            ? 'دعمت الفكرة بمثال ولا بتجربة من الواقع.'
            : 'ما كاين حتى دليل ملموس. زيد مثال: «For example, in my school …» '
                'ولا تجربة ديالك.',
      ),
      ParagraphCheck(
        labelAr: 'الحجة الثانية',
        passed: secondArgument >= 0,
        detailAr: secondArgument >= 0
            ? 'الحجة الثانية كتزيد سبب آخر، ماشي تكرار.'
            : 'ما كاينش سبب ثاني جديد. زيد حجة أخرى: «Moreover, …» ولا «In '
                'addition, …».',
      ),
      ParagraphCheck(
        labelAr: 'الخاتمة',
        passed: hasConclusion,
        detailAr: hasConclusion
            ? 'ختمت الفقرة برابط خاتمة.'
            : 'الجملة الأخيرة ما فيهاش خاتمة. سالي بـ«In conclusion, …» ولا '
                '«For all these reasons, …».',
      ),
      ParagraphCheck(
        labelAr: 'أفكار جديدة (بلا تكرار)',
        passed: freshIdeas >= 10,
        detailAr: freshIdeas >= 10
            ? 'الفقرة فيها $freshIdeas كلمة معنى جديدة — ماشي تكرار.'
            : 'الفقرة كتعاود نفس الكلمات ($freshIdeas كلمة معنى). زيد أفكار '
                'وأمثلة جديدة بدل ما تعاود نفس الجملة بكلمات أخرى.',
      ),
    ];
  }

  // ------------------------------------------------------------ الوصفية

  static const List<String> _descriptionCues = [
    'beautiful', 'big', 'small', 'large',
    'tall', 'short', 'quiet', 'noisy',
    'clean', 'dirty', 'old', 'new',
    'modern', 'crowded', 'calm', 'warm',
    'cold', 'bright', 'dark', 'lovely',
    'amazing', 'wonderful', 'nice', 'great',
    'huge', 'tiny', 'peaceful', 'busy',
    'colourful', 'colorful', 'looks', 'seems',
  ];

  static const List<String> _detailCues = [
    'colour', 'color', 'red', 'blue',
    'green', 'white', 'black', 'yellow',
    'brown', 'grey', 'gray', 'orange',
    'big', 'small', 'large', 'tall',
    'wide', 'narrow', 'round', 'square',
    'wall', 'door', 'window', 'roof',
    'floor', 'room', 'garden', 'tree',
    'table', 'chair', 'street', 'building',
    'light', 'sound', 'smell',
  ];

  static const List<String> _spatialCues = [
    'near', 'next to', 'behind', 'in front of',
    'on the left', 'on the right', 'in the middle', 'at the top',
    'at the bottom', 'between', 'around', 'inside',
    'outside', 'opposite', 'above', 'below',
    'along', 'there is', 'there are',
  ];

  static const List<String> _impressionCues = [
    'finally', 'in short', 'all in all', 'overall',
    'i feel', 'it makes me', 'i like it', 'i love it',
    'my favourite', 'my favorite', 'in conclusion', 'every time',
  ];

  static List<ParagraphCheck> _descriptiveChecks(List<String> sentences) {
    final first = _firstSentence(sentences);
    final last = _lastSentence(sentences);
    final hasOpening = _hasAny(first, _descriptionCues);
    final details = _countCues(sentences, _detailCues);
    final hasOrder = _anyHas(sentences, _spatialCues);
    final hasImpression = _hasAny(last, _impressionCues);
    return [
      ParagraphCheck(
        labelAr: 'جملة الافتتاح (الموضوع + الانطباع)',
        passed: hasOpening,
        detailAr: hasOpening
            ? 'عرفت بالموضوع وعطيت انطباع فالجملة الأولى.'
            : 'الجملة الأولى ما فيهاش وصف ولا انطباع. جرّب: «My school is big, '
                'quiet and full of light.»',
      ),
      ParagraphCheck(
        labelAr: 'تفاصيل الوصف (شكل، حجم، لون)',
        passed: details >= 2,
        detailAr: details >= 2
            ? 'عندك $details تفاصيل ملموسة (شكل/حجم/لون/أجزاء).'
            : 'التفاصيل قليلة ($details). زيد الشكل، الحجم، اللون، ولا أجزاء '
                'البلاصة (door, window, garden…).',
      ),
      ParagraphCheck(
        labelAr: 'ترتيب المكان',
        passed: hasOrder,
        detailAr: hasOrder
            ? 'رتبت التفاصيل فالبلاصة (near / behind / in the middle).'
            : 'ما كاينش ترتيب مكاني. استعمل: near, next to, behind, in the '
                'middle.',
      ),
      ParagraphCheck(
        labelAr: 'الانطباع فالخاتمة',
        passed: hasImpression,
        detailAr: hasImpression
            ? 'سليت بالانطباع ديالك — هادشي كيكمل الوصف.'
            : 'الجملة الأخيرة ما فيهاش كيفاش كتحس. سالي بـ«Finally, I feel …».',
      ),
    ];
  }

  // ------------------------------------------------------------ السردية

  static const List<String> _timeCues = [
    'yesterday', 'last week', 'last night', 'last year',
    'last summer', 'last weekend', 'one day', 'one morning',
    'in the morning', 'in the evening', 'at night', 'two days ago',
    'when i was', 'on friday', 'on saturday', 'on sunday',
    'during', 'it was',
  ];

  static const List<String> _sequenceCues = [
    'then', 'after that', 'suddenly', 'while',
    'later', 'as soon as', 'before', 'after',
    'meanwhile', 'at that moment', 'next', 'in the end',
    'finally', 'first',
  ];

  static const List<String> _pastCues = [
    'was', 'were', 'went', 'saw',
    'had', 'took', 'made', 'got',
    'came', 'said', 'felt', 'found',
    'gave', 'told', 'thought', 'knew',
    'ran', 'ate', 'wrote', 'heard',
    'met', 'left', 'began', 'brought',
    'bought', 'caught', 'chose', 'drove',
    'fell', 'flew', 'forgot', 'kept',
    'lost', 'paid', 'sat', 'slept',
    'spoke', 'spent', 'stood', 'taught',
    'threw', 'understood', 'woke', 'won',
    'wore',
  ];

  static const List<String> _endingCues = [
    'in the end', 'finally', 'after that', 'i felt',
    'i was happy', 'i was tired', 'i learned', 'i will never forget',
    'it was a', 'we laughed', 'i realised', 'i realized',
    'from that day',
  ];

  static List<ParagraphCheck> _narrativeChecks(List<String> sentences) {
    final first = _firstSentence(sentences);
    final last = _lastSentence(sentences);
    final hasTime = _hasAny(first, _timeCues);
    final sequences = _countCues(sentences, _sequenceCues);
    final pastVerbs = _pastVerbCount(sentences.join(' '));
    final hasEnding = _hasAny(last, _endingCues);
    return [
      ParagraphCheck(
        labelAr: 'البداية: الزمان والمكان',
        passed: hasTime,
        detailAr: hasTime
            ? 'بديت بالزمان — القاري عارف امتى بدات الحكاية.'
            : 'الجملة الأولى ما فيهاش زمان. بدا بـ«Last Friday, …» ولا «One '
                'day, …» ولا «Yesterday, …».',
      ),
      ParagraphCheck(
        labelAr: 'تسلسل الأحداث',
        passed: sequences >= 2,
        detailAr: sequences >= 2
            ? 'ربطت الأحداث بروابط تسلسل ($sequences روابط).'
            : 'الروابط ديال التسلسل قليلة ($sequences). استعمل: then, after '
                'that, suddenly, while, later.',
      ),
      ParagraphCheck(
        labelAr: 'الأفعال فالماضي',
        passed: pastVerbs >= 3,
        detailAr: pastVerbs >= 3
            ? 'السرد فالماضي ($pastVerbs أفعال).'
            : 'لقيت غير $pastVerbs أفعال فالماضي. السرد كيتكتب فالماضي: went, '
                'saw, took, felt…',
      ),
      ParagraphCheck(
        labelAr: 'النهاية والشعور',
        passed: hasEnding,
        detailAr: hasEnding
            ? 'سليت بالنهاية والشعور ديالك.'
            : 'الجملة الأخيرة ما فيهاش كيفاش سالات ولا كيفاش حسيت. سالي '
                'بـ«In the end, I felt …».',
      ),
    ];
  }

  static int _pastVerbCount(String text) {
    var count = 0;
    for (final token in words(text)) {
      if (_pastCues.contains(token)) {
        count++;
        continue;
      }
      if (token.length >= 4 && token.endsWith('ed')) count++;
    }
    return count;
  }

  // ----------------------------------------------------------- التفسيرية

  static const List<String> _definitionCues = [
    'is a', 'is an', 'is one of', 'refers to',
    'means', 'is when', 'is called', 'is known as',
    'is important', 'is a serious', 'is a big', 'is a common',
    'plays a big role', 'is the process', 'is the', 'are a',
    'are the',
  ];

  static const List<String> _causeCues = [
    'because', 'since', 'due to', 'the reason',
    'this happens because', 'causes', 'cause of', 'one cause',
    'another cause', 'why',
  ];

  static const List<String> _effectCues = [
    'so', 'therefore', 'as a result', 'this leads to',
    'consequently', 'that is why', 'which means', 'effect',
    'result', 'makes people', 'can cause', 'leads to',
  ];

  static const List<String> _expositoryConclusionCues = [
    'in short', 'in conclusion', 'to sum up', 'overall',
    'therefore', 'in other words', 'that is why', 'as a result',
    'so we can say',
  ];

  static List<ParagraphCheck> _expositoryChecks(List<String> sentences) {
    final first = _firstSentence(sentences);
    final last = _lastSentence(sentences);
    final hasDefinition = _hasAny(first, _definitionCues);
    final hasCause = _anyHas(sentences, _causeCues);
    final hasEffect = _anyHas(sentences, _effectCues);
    final hasConclusion = _hasAny(last, _expositoryConclusionCues);
    return [
      ParagraphCheck(
        labelAr: 'التعريف بالموضوع',
        passed: hasDefinition,
        detailAr: hasDefinition
            ? 'بديت بتعريف الموضوع — هادي القاعدة ديال الفقرة التفسيرية.'
            : 'الجملة الأولى ما كتعرفش الموضوع. جرّب: «Air pollution is a '
                'serious problem in…».',
      ),
      ParagraphCheck(
        labelAr: 'الأسباب',
        passed: hasCause,
        detailAr: hasCause
            ? 'شرحت الأسباب (because / since / due to).'
            : 'ما كاينش سبب واضح. زيد: «This happens because …» ولا «One cause '
                'is …».',
      ),
      ParagraphCheck(
        labelAr: 'النتائج',
        passed: hasEffect,
        detailAr: hasEffect
            ? 'بينت النتائج (as a result / therefore).'
            : 'ما كايناش النتيجة. زيد: «As a result, …» ولا «This leads to …».',
      ),
      ParagraphCheck(
        labelAr: 'الخلاصة',
        passed: hasConclusion,
        detailAr: hasConclusion
            ? 'ختمت بخلاصة كتجمع الفكرة.'
            : 'سالي بخلاصة: «In short, …» ولا «To sum up, …».',
      ),
    ];
  }

  // -------------------------------------------------------- الرأي والإقناع

  static const List<String> _opinionCues = [
    'i think', 'i believe', 'in my opinion', 'in my view',
    'personally', 'from my point of view', 'i feel that', 'i am sure',
    'it seems to me', 'i agree', 'i disagree',
  ];

  static const List<String> _reasonFirstCues = [
    'first', 'firstly', 'first of all', 'to begin with',
    'one reason', 'the first reason',
  ];

  static const List<String> _reasonSecondCues = [
    'second', 'secondly', 'another reason', 'moreover',
    'in addition', 'also', 'furthermore', 'besides',
    'what is more',
  ];

  static const List<String> _callCues = [
    'in conclusion', 'to conclude', 'in short', 'all in all',
    'i think we should', 'we should', 'we need to', 'let us',
    'i recommend', 'for these reasons', 'therefore', 'i hope',
  ];

  static List<ParagraphCheck> _opinionChecks(List<String> sentences) {
    final first = _firstSentence(sentences);
    final last = _lastSentence(sentences);
    final thesisContent = _contentWords(first);
    final hasOpinion = _hasAny(first, _opinionCues);
    final reasonOne = _markedArgumentIndex(
      sentences,
      from: 1,
      known: thesisContent,
      markers: _reasonFirstCues,
    );
    final reasonTwo = _markedArgumentIndex(
      sentences,
      from: reasonOne >= 0 ? reasonOne + 1 : 1,
      known: <String>{
        ...thesisContent,
        if (reasonOne >= 0) ..._contentWords(sentences[reasonOne]),
      },
      markers: _reasonSecondCues,
    );
    final hasCall = _hasAny(last, _callCues);
    return [
      ParagraphCheck(
        labelAr: 'الرأي',
        passed: hasOpinion,
        detailAr: hasOpinion
            ? 'عطيت رأيك بوضوح من أول جملة.'
            : 'الجملة الأولى ما فيهاش رأي شخصي. بدا بـ«I think that …» ولا «In '
                'my opinion, …».',
      ),
      ParagraphCheck(
        labelAr: 'السبب الأول',
        passed: reasonOne >= 0,
        detailAr: reasonOne >= 0
            ? 'عندك سبب أول مربوط وكتزيد معلومة جديدة.'
            : 'ما لقيتش سبب أول مربوط. بدا جملة بـ«First, … because …» وعطي '
                'سبب جديد ماشي تكرار.',
      ),
      ParagraphCheck(
        labelAr: 'السبب الثاني',
        passed: reasonTwo >= 0,
        detailAr: reasonTwo >= 0
            ? 'عندك سبب ثاني مربوط، ماشي تكرار ديال الأول.'
            : 'ما لقيتش سبب ثاني جديد. زيد: «Second, …» ولا «Moreover, …».',
      ),
      ParagraphCheck(
        labelAr: 'الخاتمة أو الدعوة',
        passed: hasCall,
        detailAr: hasCall
            ? 'ختمت برأي معاد ولا بدعوة واضحة.'
            : 'سالي بدعوة: «In conclusion, I think we should …».',
      ),
    ];
  }

  // ------------------------------------------------- أدوات المحتوى

  /// كلمات وظيفية ما كيتحسبوش كـ«معلومة».
  static const Set<String> _stopWords = {
    'the', 'and', 'that', 'this', 'these', 'those', 'with', 'without', 'from',
    'they', 'them', 'their', 'there', 'here', 'have', 'has', 'had', 'was',
    'were', 'are', 'is', 'for', 'but', 'not', 'you', 'your', 'our', 'we',
    'his', 'her', 'its', 'she', 'him', 'all', 'any', 'some', 'many', 'much',
    'more', 'most', 'very', 'also', 'only', 'just', 'than', 'then', 'when',
    'while', 'which', 'who', 'whom', 'whose', 'why', 'how', 'because',
    'since', 'such', 'into', 'onto', 'over', 'under', 'about', 'after',
    'before', 'during', 'between', 'both', 'each', 'every', 'other',
    'another', 'same', 'own', 'too', 'does', 'did', 'doing', 'done', 'been',
    'being', 'will', 'would', 'can', 'could', 'should', 'must', 'may',
    'might', 'shall', 'yes', 'said', 'says', 'like', 'really', 'always',
    'never', 'often', 'sometimes', 'again', 'still', 'even', 'well',
    'first', 'second', 'third', 'finally', 'moreover', 'furthermore',
    'besides', 'however', 'therefore', 'conclusion', 'example', 'instance',
    'addition', 'thus', 'result', 'reason', 'reasons', 'summary', 'overall',
    'begin', 'beginning', 'sum',
  };

  /// كلمات كتعطي موقف ولا حكم (ماشي غير وصف).
  static const List<String> _stanceCues = [
    'good', 'bad', 'better', 'best',
    'worse', 'worst', 'right', 'wrong',
    'equal', 'fair', 'unfair', 'useful',
    'useless', 'harmful', 'healthy', 'unhealthy',
    'dangerous', 'safe', 'important', 'necessary',
    'possible', 'impossible', 'true', 'false',
    'easy', 'difficult', 'hard', 'helpful',
    'strong', 'weak', 'serious', 'common',
    'cheap', 'cheaper', 'expensive', 'comfortable',
    'stressful', 'relaxing', 'boring', 'interesting',
    'exciting', 'tiring', 'should', 'must',
    'ought', 'need', 'needs', 'have to',
    'has to', 'agree', 'disagree', 'think',
    'believe', 'opinion', 'worth',
  ];

  /// روابط السبب والنتيجة: علامة أن الجملة كتفسر ماشي غير كتوصف.
  static const List<String> _causalCues = [
    'because', 'since', 'so', 'that is why',
    'which means', 'for this reason', 'as a result', 'therefore',
    'thus', 'due to', 'this is because',
  ];

  /// المقارنة كتعطي حجة حتى بلا عبارات جاهزة.
  static const List<String> _comparativeCues = [
    'more', 'less', 'fewer', 'most',
    'least', 'better', 'best', 'worse',
    'worst', 'enough', 'too much', 'too many',
  ];

  /// كلمات المعنى فجملة (بلا الكلمات الوظيفية).
  static Set<String> _contentWords(String text) {
    final result = <String>{};
    for (final token in words(text)) {
      if (token.length >= 4 && !_stopWords.contains(token)) result.add(token);
    }
    return result;
  }

  /// شحال من كلمة معنى جديدة كتزيدها الجملة على اللي معروف.
  static int _freshContentCount(String sentence, Set<String> known) {
    var fresh = 0;
    for (final word in _contentWords(sentence)) {
      if (!known.contains(word)) fresh++;
    }
    return fresh;
  }

  /// جملة كتزيد معلومة: 5 كلمات على الأقل + جوج كلمات معنى جديدة.
  static bool _addsInformation(String sentence, Set<String> known) {
    if (words(sentence).length < 5) return false;
    return _freshContentCount(sentence, known) >= 2;
  }

  /// شحال من كلمة معنى مختلفة فالفقرة كاملة (باش نكشفو التكرار).
  static int _distinctContentCount(List<String> sentences) {
    final all = <String>{};
    for (final sentence in sentences) {
      all.addAll(_contentWords(sentence));
    }
    return all.length;
  }

  /// أول جملة كتصلح كحجة: فيها علامة (رابط/موقف/مقارنة) وكتزيد معلومة.
  static int _argumentIndex(
    List<String> sentences, {
    required int from,
    required Set<String> known,
    required List<String> markers,
  }) {
    for (var i = from; i < sentences.length - 1; i++) {
      final sentence = sentences[i];
      final signal = _hasAny(sentence, markers) ||
          _hasAny(sentence, _causalCues) ||
          _hasAny(sentence, _stanceCues) ||
          _hasAny(sentence, _comparativeCues);
      if (signal && _addsInformation(sentence, known)) return i;
    }
    return -1;
  }

  /// نفس الشي ولكن برابط إجباري (فقرة الرأي: First / Second).
  static int _markedArgumentIndex(
    List<String> sentences, {
    required int from,
    required Set<String> known,
    required List<String> markers,
  }) {
    for (var i = from; i < sentences.length - 1; i++) {
      final sentence = sentences[i];
      if (_hasAny(sentence, markers) && _addsInformation(sentence, known)) {
        return i;
      }
    }
    return -1;
  }

  /// جملة فيها دليل ملموس: «for example»، رقم، ولا تجربة شخصية (my …)،
  /// وكتزيد معلومة جديدة.
  static int _exampleIndex(List<String> sentences, Set<String> thesisContent) {
    final personal = RegExp(r'\b[Mm]y\b');
    for (var i = 1; i < sentences.length; i++) {
      final sentence = sentences[i];
      final signal = _hasAny(sentence, _exampleCues) ||
          RegExp(r'\d').hasMatch(sentence) ||
          personal.hasMatch(sentence);
      if (signal && _addsInformation(sentence, thesisContent)) return i;
    }
    return -1;
  }

  // ------------------------------------------------------------- أدوات

  static String _firstSentence(List<String> sentences) =>
      sentences.isEmpty ? '' : sentences.first;

  static String _lastSentence(List<String> sentences) =>
      sentences.isEmpty ? '' : sentences.last;

  static bool _hasAny(String text, List<String> cues) {
    for (final cue in cues) {
      if (hasCue(text, cue)) return true;
    }
    return false;
  }

  static bool _anyHas(List<String> sentences, List<String> cues) {
    for (final sentence in sentences) {
      if (_hasAny(sentence, cues)) return true;
    }
    return false;
  }

  /// شحال من رابط مختلف من الليستة كاين فالنص.
  static int _countCues(List<String> sentences, List<String> cues) {
    var count = 0;
    for (final cue in cues) {
      if (_anyHas(sentences, [cue])) count++;
    }
    return count;
  }
}
