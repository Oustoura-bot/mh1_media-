/// حالات إتقان الكلمات والوحدات التعليمية
enum MasteryStatus {
  notStarted('not_started', 'لم يبدأ الإتقان', 0),
  recognizes('recognizes', 'يتعرف على الكلمة', 1),
  usesWithHelp('uses_with_help', 'يستعملها مع مساعدة', 2),
  writtenMastery('written_mastery', 'أتقنها في تمرين مكتوب', 3),
  transferMastery('transfer_mastery', 'أتقنها في سياق جديد', 4),
  spokenApproximate('spoken_approximate', 'أتقنها شفهياً بدرجة تقريبية', 5);

  final String code;
  final String titleAr;
  final int levelWeight;

  const MasteryStatus(this.code, this.titleAr, this.levelWeight);

  static MasteryStatus fromString(String value) {
    return MasteryStatus.values.firstWhere(
      (e) => e.code.toLowerCase() == value.toLowerCase(),
      orElse: () => MasteryStatus.notStarted,
    );
  }

  /// هل تعتبر الكلمة متقنة نهائياً (يتطلب أكثر من يوم وسياق)
  bool isFullyMastered({required int successfulDaysCount, required int distinctContextsCount}) {
    return (this == MasteryStatus.transferMastery || this == MasteryStatus.spokenApproximate) &&
        successfulDaysCount >= 2 &&
        distinctContextsCount >= 2;
  }
}
