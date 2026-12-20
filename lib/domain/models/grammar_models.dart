/// درس قواعد قصير: شرح بالدارجة، أمثلة إنجليزية، وتمرين فالآخر.
///
/// كلشي محلي وكيخدم بلا إنترنت، وما كاين حتى شي اتصال بالخادم.
class GrammarLesson {
  const GrammarLesson({
    required this.id,
    required this.titleAr,
    required this.titleEn,
    required this.summaryAr,
    required this.explanationAr,
    required this.examples,
    required this.exercises,
  });

  final String id;

  /// عنوان بالعربية (بالدارجة): «المضارع البسيط».
  final String titleAr;

  /// العنوان بالإنجليزية باش يتعرف عليه المستخدم فالكتب.
  final String titleEn;

  /// جملة وحدة: على شنو هاد الدرس.
  final String summaryAr;

  /// الشرح، فقرة بفقرة. قصير: 2 ولا 3 فقرات.
  final List<String> explanationAr;

  /// 4 حتى 6 أمثلة إنجليزية مع الترجمة.
  final List<GrammarExample> examples;

  /// 3 حتى 5 أسئلة اختيار من متعدد.
  final List<GrammarExercise> exercises;
}

/// مثال إنجليزي مع الترجمة العربية ديالو.
class GrammarExample {
  const GrammarExample({required this.en, required this.ar});

  final String en;
  final String ar;
}

/// سؤال فالتمرين: الجملة الناقصة بالعربية، والاختيارات بالإنجليزية.
class GrammarExercise {
  const GrammarExercise({
    required this.promptAr,
    required this.options,
    required this.correctIndex,
    required this.explanationAr,
  });

  final String promptAr;
  final List<String> options;
  final int correctIndex;

  /// علاش هادي هي الجواب الصحيح.
  final String explanationAr;

  String get correctOption => options[correctIndex];
}
