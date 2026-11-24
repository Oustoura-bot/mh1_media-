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

  static CefrLevel fromString(String? value) {
    if (value == null || value.trim().isEmpty) return CefrLevel.preA1;
    final normalized = value.trim().toLowerCase();
    return CefrLevel.values.firstWhere(
      (e) => e.code.toLowerCase() == normalized || e.name.toLowerCase() == normalized,
      orElse: () => CefrLevel.preA1,
    );
  }

  String get label => '$code — $titleAr';

  String get descriptionAr {
    switch (this) {
      case CefrLevel.preA1:
        return 'مرحلة التأسيس الأولى: التعرف على الكلمات الأساسية وبناء جمل قصيرة للحياة اليومية.';
      case CefrLevel.a1:
        return 'مستوى المبتدئ: فهم واستخدام التعبيرات اليومية المألوفة والتعريف بالنفس والآخرين.';
      case CefrLevel.a2:
        return 'فوق المبتدئ: التواصل في المواقف اليومية المباشرة وتبادل المعلومات حول العمل والاهتمامات.';
      case CefrLevel.b1:
        return 'المستوى المتوسط: فهم الأفكار الرئيسية والتعامل بثقة أثناء السفر والعمل والنقاشات اليومية.';
      case CefrLevel.b2:
        return 'فوق المتوسط: التحدث بطلاقة وتلقائية وفهم النصوص المعقدة والموضوعات التخصصية.';
      case CefrLevel.c1:
        return 'المستوى المتقدم: التعبير بطلاقة ودقة عالية في المجالات الأكاديمية والمهنية دون عناء.';
      case CefrLevel.c2:
        return 'مستوى الإتقان: فهم وإنتاج اللغة بدقة متناهية وطلاقة تضاهي الناطقين بها.';
    }
  }

  bool isHigherOrEqual(CefrLevel other) => orderIndex >= other.orderIndex;
  bool isLowerThan(CefrLevel other) => orderIndex < other.orderIndex;

  /// الساعات المتبقية للوصول للمستوى التالي
  int hoursToNextLevel(CefrLevel target) {
    if (target.orderIndex <= orderIndex) return 0;
    return target.cumulativeHoursEstimate - cumulativeHoursEstimate;
  }
}
