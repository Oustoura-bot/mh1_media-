import 'dart:math' as math;

/// بيانات الشهادة اللي كتتعرض وكتتشارك كصورة.
class CertificateData {
  const CertificateData({
    required this.learnerName,
    required this.levelCode,
    required this.completedDays,
    required this.totalDays,
    required this.streakDays,
    required this.wordsMastered,
    required this.finishedAt,
    required this.serial,
  });

  final String learnerName;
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
    required String levelCode,
    required int completedDays,
    required int totalDays,
    required int streakDays,
    required int wordsMastered,
    DateTime? finishedAt,
  }) {
    final date = finishedAt ?? DateTime.now();
    final name = learnerName.trim().isEmpty ? fallbackLearnerName : learnerName.trim();
    return CertificateData(
      learnerName: name,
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
