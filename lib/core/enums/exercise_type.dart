/// أنواع التمارين والأنشطة التفاعلية داخل الدروس
enum ExerciseType {
  mcq('mcq', 'اختيار من متعدد'),
  wordOrder('word_order', 'ترتيب الكلمات في جملة مفيدة'),
  dictation('dictation', 'إملاء صوتي للاستماع والكتابة'),
  fillBlank('fill_blank', 'إكمال الفراغ بالسياق الصحيح'),
  shadowing('shadowing', 'ترديد صوتي ومحاكاة النطق Shadowing'),
  minimalPair('minimal_pair', 'التمييز بين الأصوات المتشابهة مثل ship/sheep'),
  writtenPrompt('written_prompt', 'إنشاء وكتابة جملة قصيرة'),
  spokenPrompt('spoken_prompt', 'نطق ولفظ شفهي اختياري');

  final String code;
  final String titleAr;

  const ExerciseType(this.code, this.titleAr);

  static ExerciseType fromString(String value) {
    return ExerciseType.values.firstWhere(
      (e) => e.code.toLowerCase() == value.toLowerCase(),
      orElse: () => ExerciseType.mcq,
    );
  }
}
