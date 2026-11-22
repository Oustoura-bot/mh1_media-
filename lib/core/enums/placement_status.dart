/// حالات اختبار تحديد المستوى لضمان عدم تكراره عند إعادة تشغيل التطبيق
enum PlacementStatus {
  notStarted('not_started', 'لم يبدأ بعد'),
  inProgress('in_progress', 'قيد الاختبار (محفوظ محلياً)'),
  completed('completed', 'مكتمل');

  final String code;
  final String titleAr;

  const PlacementStatus(this.code, this.titleAr);

  static PlacementStatus fromString(String? val) {
    if (val == null || val.isEmpty) return PlacementStatus.notStarted;
    return PlacementStatus.values.firstWhere(
      (e) => e.code.toLowerCase() == val.toLowerCase() || e.name.toLowerCase() == val.toLowerCase(),
      orElse: () => PlacementStatus.notStarted,
    );
  }
}
