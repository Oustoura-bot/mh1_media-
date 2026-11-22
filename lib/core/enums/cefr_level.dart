/// مستويات الإطار الأوروبي المرجعي العام للغات (CEFR)
/// Pre-A1, A1, A2, B1, B2, C1, C2
enum CefrLevel {
  preA1('Pre-A1', 'مبتدئ تمهيدي', 0, 0),
  a1('A1', 'مبتدئ أساسي', 1, 90),
  a2('A2', 'فوق المبتدئ', 2, 180),
  b1('B1', 'متوسط منخفض', 3, 350),
  b2('B2', 'فوق المتوسط', 4, 550),
  c1('C1', 'متقدم', 5, 800),
  c2('C2', 'إتقان تام', 6, 1100);

  final String code;
  final String titleAr;
  final int orderIndex;
  /// الحد الأدنى التقديري لساعات الدراسة الموجهة التراكمية
  final int cumulativeHoursEstimate;

  const CefrLevel(
    this.code,
    this.titleAr,
    this.orderIndex,
    this.cumulativeHoursEstimate,
  );

  /// أسماء توافقية تستخدمها بعض واجهات العرض والإصدارات السابقة.
  String get label => code;
  String get descriptionAr => titleAr;

  static CefrLevel fromString(String value) {
    return CefrLevel.values.firstWhere(
      (e) => e.code.toLowerCase() == value.toLowerCase() || e.name.toLowerCase() == value.toLowerCase(),
      orElse: () => CefrLevel.preA1,
    );
  }

  bool isHigherOrEqual(CefrLevel other) => orderIndex >= other.orderIndex;
  bool isLowerThan(CefrLevel other) => orderIndex < other.orderIndex;

  /// الساعات المتبقية للوصول للمستوى التالي
  int hoursToNextLevel(CefrLevel target) {
    if (target.orderIndex <= orderIndex) return 0;
    return target.cumulativeHoursEstimate - cumulativeHoursEstimate;
  }
}
