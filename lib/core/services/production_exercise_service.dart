import '../../data/datasources/local/content/comprehensive_curriculum_data.dart';

/// تمرين إنتاج: المتعلم كيكتب (ولا كينطق) جملة من عندو، ماشي كيختار من خيارات.
class ProductionPrompt {
  final String id;
  final String type; // 'compose' أو 'situation'
  final String instructionAr;
  final String situationAr;
  final List<String> requiredWords;
  final List<String> sampleAnswers;
  final List<String> checklistAr;

  const ProductionPrompt({
    required this.id,
    required this.type,
    required this.instructionAr,
    required this.situationAr,
    this.requiredWords = const [],
    this.sampleAnswers = const [],
    this.checklistAr = const [],
  });
}

/// فحص واحد من الفحوصات المحلية.
class ProductionCheck {
  final String labelAr;
  final bool passed;
  final String? hintAr;

  const ProductionCheck({
    required this.labelAr,
    required this.passed,
    this.hintAr,
  });
}

/// نتيجة التصحيح المحلي: نقاط + الفحوصات + جملة مصححة + أمثلة.
class ProductionFeedback {
  final double score;
  final List<ProductionCheck> checks;
  final String summaryAr;
  final String correctedSentence;
  final List<String> sampleAnswers;
  final String disclaimerAr;

  const ProductionFeedback({
    required this.score,
    required this.checks,
    required this.summaryAr,
    required this.correctedSentence,
    required this.sampleAnswers,
    required this.disclaimerAr,
  });

  List<ProductionCheck> get failedChecks =>
      checks.where((c) => !c.passed).toList();
}

/// تمارين الإنتاج والتصحيح المحلي بقواعد ثابتة.
///
/// التصحيح هنا **ماشي** ذكاءً اصطناعياً ولا خدمة سحابية: قواعد إنجليزية
/// بسيطة (تطابق الفاعل والفعل، a/an، علامة الترقيم، تكرار الكلمة، الكلمات
/// المطلوبة) كتخدم بلا إنترنت وكتعطي ملاحظات مفهومة. الأمثلة من محتوى
/// الدرس نفسه.
class ProductionExerciseService {
  static const String disclaimerAr =
      'تصحيح محلي بقواعد ثابتة وليس اختباراً رسمياً ولا نموذج ذكاء اصطناعي.';

  static const List<String> _vowelLetters = ['a', 'e', 'i', 'o', 'u'];

  /// كلمات كتبدا بحرف ساكن ولكن صوتها صوت علة (h صامتة) → "an".
  static const List<String> _vowelSoundStarts = [
    'hour',
    'honest',
    'honor',
    'honour',
    'heir',
    'herb',
  ];

  /// كلمات كتبدا بحرف علة ولكن صوتها صوت ساكن (you / w) → "a".
  static const List<String> _consonantSoundWords = [
    'university',
    'universities',
    'universal',
    'universe',
    'union',
    'unique',
    'uniform',
    'unit',
    'united',
    'user',
    'users',
    'use',
    'used',
    'useful',
    'usual',
    'usually',
    'utility',
    'utensil',
    'european',
    'europe',
    'eulogy',
    'euphemism',
    'ufo',
    'uk',
    'usa',
    'one',
    'once',
    'unanimous',
  ];

  /// أفعال be/have/do الصحيحة حسب الفاعل. الفعل الغالط كيتبدل بالصحيح،
  /// والفعل اللي ديجا صحيح كيبقى كيف ما هو (I was ماشي غلط).
  static const Map<String, Map<String, String>> _agreement = {
    'i': {
      'am': 'am',
      'is': 'am',
      'are': 'am',
      'was': 'was',
      'were': 'was',
      'have': 'have',
      'has': 'have',
      'do': 'do',
      'does': 'do',
    },
    'singular': {
      'am': 'is',
      'is': 'is',
      'are': 'is',
      'was': 'was',
      'were': 'was',
      'have': 'has',
      'has': 'has',
      'do': 'does',
      'does': 'does',
    },
    'plural': {
      'am': 'are',
      'is': 'are',
      'are': 'are',
      'was': 'were',
      'were': 'were',
      'have': 'have',
      'has': 'have',
      'do': 'do',
      'does': 'do',
    },
  };

  static const Map<String, String> _subjectGroup = {
    'i': 'i',
    'he': 'singular',
    'she': 'singular',
    'it': 'singular',
    'they': 'plural',
    'we': 'plural',
    'you': 'plural',
  };

  /// كلمات إلا جات قبل الفاعل ما كنصلحوش التطابق (سؤال ولا نفي):
  /// "Does he have a car?" ماشي "Does he has a car?".
  static const List<String> _auxiliaries = [
    'do',
    'does',
    'did',
    'will',
    'would',
    'can',
    'could',
    'should',
    'may',
    'might',
    'must',
    'to',
    'not',
    'never',
    "don't",
    "doesn't",
    "didn't",
    "won't",
    "can't",
    "cannot",
  ];

  static List<ProductionPrompt> promptsForLesson(CurriculumLessonData lesson) {
    final prompts = <ProductionPrompt>[];

    final words = lesson.vocabulary
        .where((w) => (w['en'] ?? '').trim().isNotEmpty)
        .toList();
    if (words.length >= 2) {
      final first = words[0];
      final second = words[1];
      final firstEn = first['en']!.trim();
      final secondEn = second['en']!.trim();
      prompts.add(ProductionPrompt(
        id: 'prod_compose_${lesson.id}',
        type: 'compose',
        instructionAr: 'كوّن جملة من عندك بالإنجليزية فيها الكلمتين: '
            '$firstEn و $secondEn.',
        situationAr: 'اكتب جملة واحدة كاملة، ماشي ترجمة حرفية.',
        requiredWords: [firstEn, secondEn],
        sampleAnswers: [
          if ((first['example'] ?? '').toString().isNotEmpty)
            first['example'].toString(),
          if ((second['example'] ?? '').toString().isNotEmpty)
            second['example'].toString(),
        ],
        checklistAr: [
          'الجملة فيها الكلمتين المطلوبتين',
          'الفاعل والفعل متطابقين',
          'بداية بحرف كبير ونهاية بعلامة ترقيم',
        ],
      ));
    }

    final phrase = lesson.phrases.firstWhere(
      (p) => (p['en'] ?? '').trim().isNotEmpty && (p['ar'] ?? '').trim().isNotEmpty,
      orElse: () => const <String, String>{},
    );
    if (phrase.isNotEmpty) {
      prompts.add(ProductionPrompt(
        id: 'prod_situation_${lesson.id}',
        type: 'situation',
        instructionAr: 'جاوب على هاد الموقف بالإنجليزية بجملة واحدة أو جملتين.',
        situationAr: 'الموقف: ${phrase['ar']}',
        requiredWords: const [],
        sampleAnswers: [phrase['en']!.trim()],
        checklistAr: [
          'الجواب مناسب للموقف',
          'جملة كاملة (3 كلمات على الأقل)',
          'بداية بحرف كبير ونهاية بعلامة ترقيم',
        ],
      ));
    }

    return prompts;
  }

  static ProductionFeedback evaluate({
    required ProductionPrompt prompt,
    required String answer,
  }) {
    final raw = answer.trim();
    final words = raw
        .split(RegExp(r'\s+'))
        .map((w) => w.trim())
        .where((w) => w.isNotEmpty)
        .toList();

    final checks = <ProductionCheck>[];
    var corrected = raw;

    // 1) جملة كاملة
    checks.add(ProductionCheck(
      labelAr: 'جملة كاملة (3 كلمات على الأقل)',
      passed: words.length >= 3,
      hintAr: words.length >= 3 ? null : 'زيد كلمات حتى تولي جملة كاملة.',
    ));

    // 2) الكلمات المطلوبة
    for (final required in prompt.requiredWords) {
      final present = raw.toLowerCase().contains(required.toLowerCase());
      checks.add(ProductionCheck(
        labelAr: 'استعملت الكلمة: $required',
        passed: present,
        hintAr: present ? null : 'زيد الكلمة «$required» فالجملة.',
      ));
    }

    // 3) تطابق الفاعل والفعل
    final agreement = _fixAgreement(corrected);
    checks.add(ProductionCheck(
      labelAr: 'تطابق الفاعل والفعل',
      passed: agreement.changed == false,
      hintAr: agreement.changed ? agreement.noteAr : null,
    ));
    corrected = agreement.text;

    // 4) a / an
    final article = _fixArticle(corrected);
    checks.add(ProductionCheck(
      labelAr: 'استعمال a / an بشكل صحيح',
      passed: article.changed == false,
      hintAr: article.changed ? article.noteAr : null,
    ));
    corrected = article.text;

    // 5) تكرار الكلمة
    final duplicate = _fixDuplicateWord(corrected);
    checks.add(ProductionCheck(
      labelAr: 'بلا تكرار كلمة',
      passed: duplicate.changed == false,
      hintAr: duplicate.changed ? 'كاينة كلمة معاودة، حيّد التكرار.' : null,
    ));
    corrected = duplicate.text;

    // 6) بداية بحرف كبير
    final capitalized = _capitalize(corrected);
    checks.add(ProductionCheck(
      labelAr: 'البداية بحرف كبير',
      passed: capitalized == corrected && corrected.isNotEmpty,
      hintAr: capitalized == corrected ? null : 'بدا الجملة بحرف كبير.',
    ));
    corrected = capitalized;

    // 7) علامة ترقيم فالنهاية
    final punctuated = _ensureEndPunctuation(corrected);
    checks.add(ProductionCheck(
      labelAr: 'علامة ترقيم فالنهاية',
      passed: punctuated == corrected && corrected.isNotEmpty,
      hintAr: punctuated == corrected ? null : 'زيد نقطة ولا علامة استفهام فالنهاية.',
    ));
    corrected = punctuated;

    final passed = checks.where((c) => c.passed).length;
    final score = checks.isEmpty ? 0.0 : passed / checks.length;

    return ProductionFeedback(
      score: score,
      checks: checks,
      summaryAr: _summaryAr(score, words.isEmpty),
      correctedSentence: corrected,
      sampleAnswers: prompt.sampleAnswers,
      disclaimerAr: disclaimerAr,
    );
  }

  static String _summaryAr(double score, bool empty) {
    if (empty) {
      return 'ما كتبتي حتى جملة. جرّب تكتب جملة قصيرة، حتى لو فيها غلط — التصحيح كيساعدك تتعلم.';
    }
    if (score >= 0.95) {
      return 'جملة سليمة من ناحية القواعد اللي كنفحصو هنا. زيد كلمة جديدة فالمرة الجاية.';
    }
    if (score >= 0.7) {
      return 'قريبة. شوف الملاحظات اللي تحت وصلّح وحدة ولا جوج.';
    }
    if (score >= 0.4) {
      return 'بداية مزيانة، ولكن كاينين أخطاء خاصهم يتصلحو. قرا الأمثلة اللي تحت.';
    }
    return 'الجملة مازال فيها بزاف ديال الأخطاء. ابدا بجملة قصيرة: فاعل + فعل + مفعول.';
  }

  static ({String text, bool changed, String? noteAr}) _fixAgreement(String text) {
    var changed = false;

    final out = text.replaceAllMapped(
      RegExp(
        r'\b(i|he|she|it|they|we|you)\s+(am|is|are|was|were|has|have|does|do)\b',
        caseSensitive: false,
      ),
      (m) {
        final subject = m.group(1)!;
        final verb = m.group(2)!.toLowerCase();
        final group = _subjectGroup[subject.toLowerCase()]!;
        final correct = _agreement[group]![verb]!;
        if (correct == verb) {
          return m.group(0)!;
        }
        final before = text.substring(0, m.start).trimRight();
        final lastWord =
            before.isEmpty ? '' : before.split(RegExp(r'\s+')).last.toLowerCase();
        if (_auxiliaries.contains(lastWord)) {
          return m.group(0)!;
        }
        changed = true;
        return '$subject $correct';
      },
    );

    return (
      text: out,
      changed: changed,
      noteAr: changed
          ? 'الفاعل والفعل ما متطابقينش: "I am / he has / they were" ماشي "I is / he have / they was".'
          : null,
    );
  }

  /// واش الكلمة كتبدا بصوت علة؟ (الصوت ماشي الحرف: an hour / a university)
  static bool _startsWithVowelSound(String word) {
    final lower = word.toLowerCase();
    if (lower.isEmpty) {
      return false;
    }
    if (_vowelSoundStarts.any(lower.startsWith)) {
      return true;
    }
    if (_consonantSoundWords.contains(lower)) {
      return false;
    }
    return _vowelLetters.contains(lower[0]);
  }

  static ({String text, bool changed, String? noteAr}) _fixArticle(String text) {
    var changed = false;

    final out = text.replaceAllMapped(
      RegExp(r"\b(a|an)\s+([A-Za-z][A-Za-z'-]*)", caseSensitive: false),
      (m) {
        final article = m.group(1)!;
        final word = m.group(2)!;
        final wantsAn = _startsWithVowelSound(word);
        final isAn = article.toLowerCase() == 'an';
        if (wantsAn == isAn) {
          return m.group(0)!;
        }
        changed = true;
        final fixed = wantsAn ? 'an' : 'a';
        final first = article[0];
        final cased = first == first.toUpperCase()
            ? fixed[0].toUpperCase() + fixed.substring(1)
            : fixed;
        return '$cased $word';
      },
    );

    return (
      text: out,
      changed: changed,
      noteAr: changed
          ? 'قاعدة a/an كتبيع الصوت ماشي الحرف: a book / an apple / an hour / a university.'
          : null,
    );
  }

  static ({String text, bool changed, String? noteAr}) _fixDuplicateWord(String text) {
    final pattern = RegExp(r'\b([A-Za-z]+)(\s+)\1\b', caseSensitive: false);
    if (!pattern.hasMatch(text)) {
      return (text: text, changed: false, noteAr: null);
    }
    final out = text.replaceAllMapped(pattern, (m) => m.group(1)!);
    return (
      text: out,
      changed: true,
      noteAr: 'كاينين كلمات معاودين بحال "the the".',
    );
  }

  static String _capitalize(String text) {
    if (text.isEmpty) return text;
    final firstLetter = RegExp(r'[A-Za-z]').firstMatch(text);
    if (firstLetter == null) return text;
    final index = firstLetter.start;
    final upper = text[index].toUpperCase();
    if (text[index] == upper) return text;
    return text.substring(0, index) + upper + text.substring(index + 1);
  }

  static String _ensureEndPunctuation(String text) {
    if (text.isEmpty) return text;
    final last = text.trimRight();
    if (last.isEmpty) return last;
    if (RegExp(r'[.!?]$').hasMatch(last)) return last;
    return '$last.';
  }
}
