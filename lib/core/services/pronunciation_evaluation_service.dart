import '../../domain/models/voice_tutor_models.dart';

/// درس نطق مصغر يركز على صوت إنجليزي شائع
class PronunciationPhonemeLesson {
  final String phonemeKey; // th, r, l, v, p, b, sh, ch, ed, s, z
  final String titleAr;
  final String cefrLevel;
  final String tipAr;
  final List<Map<String, String>> practiceSentences;

  const PronunciationPhonemeLesson({
    required this.phonemeKey,
    required this.titleAr,
    required this.cefrLevel,
    required this.tipAr,
    required this.practiceSentences,
  });
}

/// خدمة تقييم النطق التقريبي الصادقة ومقارنة النص المكتشف بالجملة المستهدفة
class PronunciationEvaluationService {
  static const String honestDisclaimerAr =
      'هذا تقييم تدريبي تقريبي وليس اختبارًا رسميًا للنطق.';

  /// مقارنة الكلمات المكتشفة من Speech-to-Text بالجملة المستهدفة دون أي نتائج مضللة
  static PronunciationFeedback evaluate({
    required String targetSentence,
    required String spokenTranscript,
    String focusPhoneme = '',
    String cefrLevel = 'A1',
  }) {
    final targetWords = _tokenize(targetSentence);
    final spokenWords = _tokenize(spokenTranscript);

    final remainingSpoken = List<String>.from(spokenWords);
    final missingWords = <String>[];
    int matched = 0;

    for (final targetWord in targetWords) {
      final idx = remainingSpoken.indexOf(targetWord);
      if (idx >= 0) {
        matched++;
        remainingSpoken.removeAt(idx);
      } else {
        missingWords.add(targetWord);
      }
    }

    final extraWords = remainingSpoken;
    final ratio = targetWords.isEmpty
        ? 0.0
        : (matched / targetWords.length).clamp(0.0, 1.0);

    final String ratingAr;
    if (spokenWords.isEmpty) {
      ratingAr = 'لم نسمع الجملة بوضوح، أعد المحاولة ببطء وبصوت واضح.';
    } else if (ratio >= 0.9 && extraWords.length <= 1) {
      ratingAr = 'ممتاز، الجملة مفهومة جدًا وقريبة من النطق الصحيح.';
    } else if (ratio >= 0.65) {
      if (focusPhoneme.isNotEmpty) {
        ratingAr = 'جيد، راجع نطق صوت $focusPhoneme وحاول إتمام بقية الكلمات.';
      } else if (missingWords.isNotEmpty) {
        ratingAr =
            'جيد، حاول نطق كلمة ${missingWords.first} مرة أخرى بوضوح.';
      } else {
        ratingAr = 'جيد، حافظ على نفس الإيقاع وأعد المحاولة ببطء.';
      }
    } else if (missingWords.isNotEmpty) {
      ratingAr =
          'حاول نطق كلمة ${missingWords.first} مرة أخرى، ثم أعد قراءة الجملة ببطء.';
    } else {
      ratingAr = 'أعد المحاولة ببطء مع الاستماع أولاً للنموذج الصوتي.';
    }

    final tipAr = _phonemeGuidanceAr(focusPhoneme, cefrLevel);

    return PronunciationFeedback(
      id: 'pron_${DateTime.now().millisecondsSinceEpoch}',
      targetSentence: targetSentence.trim(),
      spokenTranscript: spokenTranscript.trim(),
      missingWords: missingWords,
      extraWords: extraWords,
      matchedWordsCount: matched,
      totalTargetWords: targetWords.length,
      honestRatingAr: ratingAr,
      phonemeTipAr: tipAr,
      disclaimerAr: honestDisclaimerAr,
      approximateRatio: ratio,
      focusPhoneme: focusPhoneme,
      createdAt: DateTime.now(),
    );
  }

  /// تقييم تقريبي بلا إنترنت: ما كاينش محرك تعرف صوتي محلي، فكنقيسو مدة النطق
  /// ونقارنوها بالمدة المتوقعة للجملة. هادشي ما كيقولش واش الحروف صحيحة،
  /// ولذلك كيتكتب صراحة «تقييم تقريبي بلا إنترنت» وماشي «تعذر التعرف».
  static const String offlineDisclaimerAr =
      'تقييم تقريبي بلا إنترنت: لم يتوفر محرك تعرف صوتي محلي، فالتقييم مبني على مدة نطقك فقط وليس على دقة الحروف.';

  /// متوسط سرعة نطق معقول للمتعلم: حوالي 0.42 ثانية للكلمة.
  static const double _secondsPerWord = 0.42;

  static PronunciationFeedback evaluateOfflineAttempt({
    required String targetSentence,
    required Duration attemptDuration,
    String focusPhoneme = '',
    String cefrLevel = 'A1',
  }) {
    final targetWords = _tokenize(targetSentence);
    final expectedSeconds =
        (targetWords.length * _secondsPerWord).clamp(1.2, 30.0);
    final spokenSeconds = attemptDuration.inMilliseconds / 1000.0;
    final ratio = (1.0 -
            ((spokenSeconds - expectedSeconds).abs() / expectedSeconds))
        .clamp(0.0, 1.0);

    final String ratingAr;
    if (spokenSeconds < 0.7) {
      ratingAr =
          'لم نسمع نطقاً كافياً. اضغط «ابدأ التحدث» وانطق الجملة كاملة بصوت واضح.';
    } else if (spokenSeconds < expectedSeconds * 0.6) {
      ratingAr =
          'نطقت أسرع من اللازم (${spokenSeconds.toStringAsFixed(1)} ثانية مقابل حوالي ${expectedSeconds.toStringAsFixed(1)} ثانية). انطق كل كلمة بوضوح وخذ وقتك.';
    } else if (spokenSeconds > expectedSeconds * 1.8) {
      ratingAr =
          'نطقت أبطأ بكثير من اللازم (${spokenSeconds.toStringAsFixed(1)} ثانية مقابل حوالي ${expectedSeconds.toStringAsFixed(1)} ثانية). جرّب إيقاعاً طبيعياً متصلاً.';
    } else {
      ratingAr =
          'إيقاع النطق قريب من الطبيعي (${spokenSeconds.toStringAsFixed(1)} ثانية مقابل حوالي ${expectedSeconds.toStringAsFixed(1)} ثانية). أعد المحاولة مع الاستماع للنموذج وقارن بنفسك.';
    }

    return PronunciationFeedback(
      id: 'pron_offline_${DateTime.now().millisecondsSinceEpoch}',
      targetSentence: targetSentence.trim(),
      spokenTranscript: '',
      missingWords: const [],
      extraWords: const [],
      matchedWordsCount: 0,
      totalTargetWords: targetWords.length,
      honestRatingAr: ratingAr,
      phonemeTipAr: _phonemeGuidanceAr(focusPhoneme, cefrLevel),
      disclaimerAr: offlineDisclaimerAr,
      approximateRatio: ratio,
      focusPhoneme: focusPhoneme,
      isOfflineApproximation: true,
      createdAt: DateTime.now(),
    );
  }

  static List<String> _tokenize(String input) {
    return input
        .toLowerCase()
        .replaceAll(RegExp(r"[^\w\s']"), ' ')
        .split(RegExp(r'\s+'))
        .map((w) => w.trim())
        .where((w) => w.isNotEmpty)
        .toList();
  }

  static String _phonemeGuidanceAr(String phoneme, String cefrLevel) {
    switch (phoneme.toLowerCase()) {
      case 'th':
        return 'ضع طرف اللسان برفق بين الأسنان عند نطق th (مثل think أو the) ولا تنطقها s أو z.';
      case 'r':
        return 'لفّ طرف اللسان قليلاً للخلف دون لمس سقف الحلق عند نطق صوت r الإنجليزي.';
      case 'l':
        return 'اجعل طرف اللسان يلامس اللثة العليا خلف الأسنان الأمامية بوضوح لصوت l.';
      case 'v':
        return 'اجعل الأسنان العليا تلامس الشفة السفلى مع اهتزاز الصوت لتمييز v عن f.';
      case 'p':
        return 'اجمع الشفتين ثم أطلقهما مع دفعة هواء خفيفة لتمييز p عن b.';
      case 'b':
        return 'انطق b بانغلاق لطيف للشفتين مع اهتزاز الحبال الصوتية دون نفخ زائد.';
      case 'sh':
        return 'قرّب الشفتين للأمام قليلاً لإخراج صوت sh الناعم (مثل ship وshop).';
      case 'ch':
        return 'ابدأ بصوت t خفيف متبوعاً بـ sh لإخراج ch بوضوح (مثل check وchair).';
      case 'ed':
        return 'نهاية الماضي ed تُنطق /t/ بعد الأفعال المهموسة مثل worked، و/d/ بعد played، و/ɪd/ بعد wanted.';
      case 's':
        return 'أخرج هواءً صافياً دون اهتزاز الحنجرة لصوت s (مثل see وbus).';
      case 'z':
        return 'حافظ على اهتزاز واضح في الحنجرة لصوت z ليميز الكلمة مثل zoo وis.';
      default:
        return 'ركّز على التوقف القصير بين الكلمات ومقارنة نطقك بالاستماع السريع أو البطيء ($cefrLevel).';
    }
  }

  /// دروس النطق الـ 11 للأصوات الشائعة متدرجة حسب مستوى CEFR
  static const List<PronunciationPhonemeLesson> phonemeLessons = [
    PronunciationPhonemeLesson(
      phonemeKey: 'th',
      titleAr: 'صوت th (ث / ذ)',
      cefrLevel: 'Pre-A1',
      tipAr: 'ضع طرف اللسان بين الأسنان دون تشديد.',
      practiceSentences: [
        {
          'en': 'Thank you for helping with this thick book.',
          'ar': 'شكراً لمساعدتك في هذا الكتاب السميك.',
        },
        {
          'en': 'They think this weather is smooth.',
          'ar': 'يعتقدون أن هذا الطقس لطيف.',
        },
      ],
    ),
    PronunciationPhonemeLesson(
      phonemeKey: 'p',
      titleAr: 'صوت p مع الهواء (تمييزه عن b)',
      cefrLevel: 'Pre-A1',
      tipAr: 'أخرج دفعة هواء واضحة عند نطق p مثل passport وpark.',
      practiceSentences: [
        {
          'en': 'Please put the passport in your pocket.',
          'ar': 'من فضلك ضع جواز السفر في جيبك.',
        },
      ],
    ),
    PronunciationPhonemeLesson(
      phonemeKey: 'b',
      titleAr: 'صوت b الجهوري (تمييزه عن p)',
      cefrLevel: 'A1',
      tipAr: 'انطق b باهتزاز صوتي دون نفخ هواء قوي.',
      practiceSentences: [
        {
          'en': 'Bob bought a blue bag before boarding.',
          'ar': 'اشترى بوب حقيبة زرقاء قبل الصعود للطائرة.',
        },
      ],
    ),
    PronunciationPhonemeLesson(
      phonemeKey: 'v',
      titleAr: 'صوت v (تمييزه عن f)',
      cefrLevel: 'A1',
      tipAr: 'الأسنان العليا على الشفة السفلى مع اهتزاز واضح.',
      practiceSentences: [
        {
          'en': 'I visit very lovely villages every vacation.',
          'ar': 'أزور قرى جميلة جداً في كل إجازة.',
        },
      ],
    ),
    PronunciationPhonemeLesson(
      phonemeKey: 'r',
      titleAr: 'صوت r الإنجليزي',
      cefrLevel: 'A1',
      tipAr: 'لا تكرر الراء العربية؛ قرّب اللسان دون لمس سقف الفم.',
      practiceSentences: [
        {
          'en': 'Right now we are ready for our road trip.',
          'ar': 'نحن جاهزون الآن لرحلتنا البرية.',
        },
      ],
    ),
    PronunciationPhonemeLesson(
      phonemeKey: 'l',
      titleAr: 'صوت l الواضح والغامق',
      cefrLevel: 'A2',
      tipAr: 'ارفع طرف اللسان إلى اللثة العليا لإبراز اللام.',
      practiceSentences: [
        {
          'en': 'Local learners listen carefully to long lectures.',
          'ar': 'يستمع المتعلمون المحليون بتركيز للمحاضرات الطويلة.',
        },
      ],
    ),
    PronunciationPhonemeLesson(
      phonemeKey: 'sh',
      titleAr: 'صوت sh (ش)',
      cefrLevel: 'A2',
      tipAr: 'استخدم تدفق هواء مستمر مع استدارة خفيفة للشفتين.',
      practiceSentences: [
        {
          'en': 'She should finish shopping before the show starts.',
          'ar': 'يجب أن تنهي التسوق قبل بدء العرض.',
        },
      ],
    ),
    PronunciationPhonemeLesson(
      phonemeKey: 'ch',
      titleAr: 'صوت ch (تش)',
      cefrLevel: 'A2',
      tipAr: 'انفجار خفيف باللسان عند سقف الحلق لتمييزه عن sh.',
      practiceSentences: [
        {
          'en': 'Check the coach schedule before changing trains.',
          'ar': 'تحقق من جدول المدرب قبل تبديل القطارات.',
        },
      ],
    ),
    PronunciationPhonemeLesson(
      phonemeKey: 'ed',
      titleAr: 'نهايات الماضي ed (-t / -d / -id)',
      cefrLevel: 'B1',
      tipAr: 'انطق wanted بـ /ɪd/ وworked بـ /t/ وcleaned بـ /d/.',
      practiceSentences: [
        {
          'en': 'We checked the itinerary, booked rooms, and wanted rest.',
          'ar': 'راجعنا خط السير وحجزنا الغرف وأردنا الراحة.',
        },
      ],
    ),
    PronunciationPhonemeLesson(
      phonemeKey: 's',
      titleAr: 'صوت s ونهايات الجمع',
      cefrLevel: 'B1',
      tipAr: 'أخرج صوت س واضحاً دون تحويله إلى z في نهاية words مثل books.',
      practiceSentences: [
        {
          'en': 'Six students solved several science questions fast.',
          'ar': 'حل ستة طلاب عدة أسئلة علمية بسرعة.',
        },
      ],
    ),
    PronunciationPhonemeLesson(
      phonemeKey: 'z',
      titleAr: 'صوت z (الزاي المهتزة)',
      cefrLevel: 'B2',
      tipAr: 'حافظ على اهتزاز الصوت في words مثل zero وresults وalways.',
      practiceSentences: [
        {
          'en': 'Zero errors remain when developers organize their tools.',
          'ar': 'لا تبقى أخطاء عندما ينظم المطورون أدواتهم.',
        },
      ],
    ),
  ];

  static List<PronunciationPhonemeLesson> lessonsForCefr(String cefrCode) {
    final normalized = cefrCode.toUpperCase();
    // نعرض أولاً الدروس المطابقة أو الأقرب لمستوى المتعلم، ثم البقية للتدرج
    final matching = phonemeLessons
        .where((l) => l.cefrLevel.toUpperCase() == normalized)
        .toList();
    final others = phonemeLessons
        .where((l) => l.cefrLevel.toUpperCase() != normalized)
        .toList();
    return [...matching, ...others];
  }
}
