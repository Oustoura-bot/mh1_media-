/// أهداف التعلم الأساسية
enum LearningGoalType {
  travel('travel', 'السفر والسياحة'),
  job('job', 'العمل والوظيفة'),
  study('study', 'الدراسة والجامعة'),
  conversation('conversation', 'المحادثة اليومية'),
  movies('movies', 'فهم الأفلام والمحتوى'),
  books('books', 'قراءة الكتب والمقالات'),
  immigration('immigration', 'الهجرة والاستقرار'),
  custom('custom', 'هدف مخصص');

  final String code;
  final String titleAr;

  const LearningGoalType(this.code, this.titleAr);

  static LearningGoalType fromString(String value) {
    return LearningGoalType.values.firstWhere(
      (e) => e.code.toLowerCase() == value.toLowerCase(),
      orElse: () => LearningGoalType.conversation,
    );
  }
}

/// أنواع التمارين داخل الدروس
enum ExerciseType {
  mcq('mcq', 'اختيار من متعدد'),
  wordOrder('word_order', 'ترتيب الكلمات'),
  dictation('dictation', 'إملاء صوتي'),
  fillBlank('fill_blank', 'إكمال الفراغ'),
  shadowing('shadowing', 'ترديد صوتي Shadowing'),
  minimalPair('minimal_pair', 'تمييز الأصوات المتشابهة'),
  writtenPrompt('written_prompt', 'إنشاء وكتابة جملة'),
  spokenPrompt('spoken_prompt', 'نطق ولفظ شفهي');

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
