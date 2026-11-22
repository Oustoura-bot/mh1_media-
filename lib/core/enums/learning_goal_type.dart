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
