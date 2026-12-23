import 'dart:math' as math;

/// بيانات الشهادة اللي كتتعرض وكتتشارك كصورة.
class CertificateData {
  const CertificateData({
    required this.learnerName,
    required this.learnerNameLatin,
    required this.levelCode,
    required this.completedDays,
    required this.totalDays,
    required this.streakDays,
    required this.wordsMastered,
    required this.finishedAt,
    required this.serial,
  });

  /// السمية زي ما كتكتب بالعربية فشهادة العربية.
  final String learnerName;

  /// السمية بالحروف اللاتينية فشهادة الإنجليزية (ماشي السمية العربية وسط جملة إنجليزية).
  final String learnerNameLatin;
  final String levelCode;
  final int completedDays;
  final int totalDays;
  final int streakDays;
  final int wordsMastered;
  final DateTime finishedAt;

  /// رقم تسلسلي ثابت للشهادة (مبني على الاسم والنهار) — باش ما يكونش رقم عشوائي.
  final String serial;

  String get dateLabel {
    final day = finishedAt.day.toString().padLeft(2, '0');
    final month = finishedAt.month.toString().padLeft(2, '0');
    return '$day/$month/${finishedAt.year}';
  }
}

/// شهادة إكمال المسار (60 يوم).
///
/// ما كتفتحش غير إلا كمّل المستخدم كل أيام الخطتك — ماشي شهادة مجانية.
class CertificateService {
  const CertificateService._();

  /// عدد الأيام اللي خاصين للشهادة (المسار الافتراضي).
  static const int requiredDays = 60;

  /// السمية اللي كتتحط ملي الحساب ما عندوش display name.
  static const String fallbackLearnerName = 'متعلم BeFahm';

  /// السمية اللاتينية الافتراضية ملي ما كاينش اسم لاتيني ولا عربي نترجم.
  static const String fallbackLatinLearnerName = 'BeFahm Learner';

  /// الأسماء العامة ديال السيستم — ما كنعرضوهاش فالشهادة.
  static const Set<String> _genericNames = {'المتعلم', 'ضيف المتعلم', 'المستخدم', 'مستخدم'};

  static final RegExp _arabicScript = RegExp(r'[\u0600-\u06FF]');

  /// واش فالنص حروف عربية؟
  static bool hasArabicScript(String value) => _arabicScript.hasMatch(value);

  /// سمية المتعلم بالعربية: من الحساب، وإلا «متعلم BeFahm».
  static String arabicLearnerName(String? displayName) {
    final value = (displayName ?? '').trim();
    if (value.isEmpty || _genericNames.contains(value)) return fallbackLearnerName;
    return value;
  }

  /// سمية المتعلم اللاتينية للشهادة الإنجليزية.
  ///
  /// الترتيب: الاسم اللاتيني اللي كتبو المستخدم فالإعدادات، وإلا اسم الحساب
  /// إلا كان أصلاً لاتيني، وإلا ترجمة حرفية بسيطة من العربي، وإلا fallback.
  static String latinLearnerName({String? latinName, String? displayName}) {
    final explicit = (latinName ?? '').trim();
    if (explicit.isNotEmpty) return explicit;

    final display = (displayName ?? '').trim();
    if (display.isEmpty || _genericNames.contains(display)) return fallbackLatinLearnerName;
    if (!hasArabicScript(display)) return display;

    final transliterated = transliterateArabic(display);
    return transliterated.isEmpty ? fallbackLatinLearnerName : transliterated;
  }

  /// ترجمة حرفية بسيطة من الحروف العربية للاتينية (للافال).
  static const Map<String, String> _translit = {
    'ا': 'a', 'أ': 'a', 'إ': 'i', 'آ': 'aa', 'ب': 'b', 'ت': 't', 'ث': 'th',
    'ج': 'j', 'ح': 'h', 'خ': 'kh', 'د': 'd', 'ذ': 'dh', 'ر': 'r', 'ز': 'z',
    'س': 's', 'ش': 'sh', 'ص': 's', 'ض': 'd', 'ط': 't', 'ظ': 'z', 'ع': '',
    'غ': 'gh', 'ف': 'f', 'ق': 'q', 'ك': 'k', 'ل': 'l', 'م': 'm', 'ن': 'n',
    'ه': 'h', 'و': 'ou', 'ي': 'i', 'ى': 'a', 'ة': 'a', 'ء': '', 'ئ': 'i',
    'ؤ': 'ou',
  };

  static String transliterateArabic(String value) {
    final buffer = StringBuffer();
    for (final char in value.split('')) {
      final mapped = _translit[char];
      if (mapped != null) {
        buffer.write(mapped);
      } else if (char.trim().isEmpty || char == '-' || char == '_') {
        buffer.write(' ');
      } else if (!hasArabicScript(char)) {
        buffer.write(char);
      }
    }
    return buffer
        .toString()
        .split(RegExp(r'\s+'))
        .where((word) => word.isNotEmpty)
        .join(' ')
        .trim();
  }

  /// شرط الشهادة: إكمال **دورة 60 يوم كاملة**.
  ///
  /// كنطلبوجوج حوايج: المستخدم كمّل كل أيام خطته، والخطة نفسها 60 يوم
  /// (ولا أكثر). خطة أقصر ما كتعطيش شهادة الدورة.
  static bool isEligible({required int completedDays, required int totalDays}) {
    if (totalDays <= 0) return false;
    if (totalDays < requiredDays) return false;
    return completedDays >= totalDays;
  }

  static CertificateData build({
    required String learnerName,
    String latinName = '',
    required String levelCode,
    required int completedDays,
    required int totalDays,
    required int streakDays,
    required int wordsMastered,
    DateTime? finishedAt,
  }) {
    final date = finishedAt ?? DateTime.now();
    final name = arabicLearnerName(learnerName);
    return CertificateData(
      learnerName: name,
      learnerNameLatin: latinLearnerName(latinName: latinName, displayName: learnerName),
      levelCode: levelCode,
      completedDays: completedDays,
      totalDays: totalDays,
      streakDays: streakDays,
      wordsMastered: wordsMastered,
      finishedAt: date,
      serial: serialFor(name: name, date: date),
    );
  }

  /// كود التحقق: 6 حروف/أرقام مبنيين على الرقم التسلسلي (ثابت لكل شهادة).
  static String verificationCodeFor(String serial) {
    const alphabet = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';
    var hash = 7;
    for (final code in serial.codeUnits) {
      hash = (hash * 37 + code) & 0x7fffffff;
    }
    final buffer = StringBuffer();
    for (var i = 0; i < 6; i++) {
      buffer.write(alphabet[hash % alphabet.length]);
      hash = (hash ~/ alphabet.length) + (hash % 13) + 11;
      if (hash == 0) hash = 19;
    }
    return buffer.toString();
  }

  /// رقم تسلسلي قصير وثابت: BE-<سنة>-<4 أرقام من الاسم+النهار>.
  static String serialFor({required String name, required DateTime date}) {
    var hash = 0;
    for (final code in name.codeUnits) {
      hash = (hash * 31 + code) & 0x7fffffff;
    }
    final mix = (hash + date.year * 7919 + date.month * 131 + date.day) & 0x7fffffff;
    final digits = (mix % 9000 + 1000).toString();
    return 'BE-${date.year}-$digits';
  }

  /// نسبة التقدم للشهادة (0..1) باش الشاشة توري شحال باقي.
  static double progress({required int completedDays, required int totalDays}) {
    if (totalDays <= 0) return 0;
    return math.min(1, completedDays / totalDays);
  }
}
