/// المهارات اللغوية الست المقيمة بشكل منفصل
enum SkillType {
  vocabulary('vocabulary', 'المفردات', true),
  grammar('grammar', 'القواعد والاستعمال', true),
  reading('reading', 'القراءة والاستيعاب', true),
  listening('listening', 'الاستماع والفهم', true),
  writing('writing', 'الكتابة', false),
  speaking('speaking', 'التحدث والنطق', false);

  final String code;
  final String titleAr;
  /// هل تقاس تلقائياً وبدقة دون اتصال بدون خادم خارجي
  final bool isAccurateOffline;

  const SkillType(this.code, this.titleAr, this.isAccurateOffline);

  static SkillType fromString(String value) {
    return SkillType.values.firstWhere(
      (e) => e.code.toLowerCase() == value.toLowerCase() || e.name.toLowerCase() == value.toLowerCase(),
      orElse: () => SkillType.vocabulary,
    );
  }
}
