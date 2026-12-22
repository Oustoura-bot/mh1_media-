import '../../data/datasources/local/content/comprehensive_curriculum_data.dart';

/// كلمة فجلسة «5 دقايق».
class QuickWord {
  const QuickWord({
    required this.en,
    required this.ar,
    this.phonetic = '',
    this.example = '',
  });

  final String en;
  final String ar;
  final String phonetic;
  final String example;

  bool get hasExample => example.trim().isNotEmpty;
}

/// سؤال واحد: شنو معنى الكلمة.
class QuickQuestion {
  const QuickQuestion({
    required this.wordEn,
    required this.optionsAr,
    required this.correctIndex,
    required this.exampleEn,
  });

  final String wordEn;
  final List<String> optionsAr;
  final int correctIndex;

  /// مثال إنجليزي من الدرس كيتعرض من بعد الجواب (تثبيت).
  final String exampleEn;

  bool isCorrect(int index) => index == correctIndex;
}

/// خطة جلسة «5 دقايق»: نفس كلمات درس اليوم، بتمارين أقصر.
class QuickSessionPlan {
  const QuickSessionPlan({
    required this.lessonId,
    required this.titleAr,
    required this.words,
    required this.questions,
  });

  final String lessonId;
  final String titleAr;
  final List<QuickWord> words;
  final List<QuickQuestion> questions;

  bool get isEmpty => words.isEmpty || questions.isEmpty;

  /// الوقت المعلن للجلسة: 5 دقايق، وكيتحسب كامل فالسلسلة.
  static const int minutes = 5;
}

/// كيبني جلسة «5 دقايق» من درس اليوم بلا إنترنت وبلا أي خدمة خارجية.
///
/// القاعدة: 4 كلمات و3 أسئلة، والاختيارات كتجيب معاني كلمات أخرى من نفس
/// الدرس (باش التمرين يبان طبيعي، ماشي معنى عشوائي). الترتيب ثابت بالنسبة
/// لنفس الدرس، إذن نفس الجلسة كتتعاود بنفس الشكل.
class QuickSessionBuilder {
  const QuickSessionBuilder._();

  static const int defaultWordCount = 4;
  static const int defaultQuestionCount = 3;
  static const int optionsPerQuestion = 4;

  static QuickSessionPlan build({
    required CurriculumLessonData lesson,
    int wordCount = defaultWordCount,
    int questionCount = defaultQuestionCount,
  }) {
    final words = <QuickWord>[];
    final seenEn = <String>{};
    for (final entry in lesson.vocabulary) {
      final en = (entry['en'] ?? '').trim();
      final ar = (entry['ar'] ?? '').trim();
      if (en.isEmpty || ar.isEmpty || !seenEn.add(en.toLowerCase())) continue;
      words.add(
        QuickWord(
          en: en,
          ar: ar,
          phonetic: (entry['phonetic'] ?? '').trim(),
          example: (entry['example'] ?? '').trim(),
        ),
      );
      if (words.length >= wordCount) break;
    }

    final questions = <QuickQuestion>[];
    if (words.length >= 2) {
      final meanings = words.map((word) => word.ar).toList(growable: false);
      final total = questionCount < words.length ? questionCount : words.length;
      for (var index = 0; index < total; index++) {
        final word = words[index];
        final distractors = <String>[];
        for (var step = 1; step < meanings.length && distractors.length < optionsPerQuestion - 1; step++) {
          final candidate = meanings[(index + step) % meanings.length];
          if (candidate == word.ar || distractors.contains(candidate)) continue;
          distractors.add(candidate);
        }
        if (distractors.isEmpty) continue;
        // المكان الصحيح كيدور مع رقم السؤال: ماشي دايمًا فالبلاصة الأولى.
        final correctIndex = index % (distractors.length + 1);
        final options = <String>[...distractors];
        options.insert(correctIndex, word.ar);
        questions.add(
          QuickQuestion(
            wordEn: word.en,
            optionsAr: options,
            correctIndex: correctIndex,
            exampleEn: word.example,
          ),
        );
      }
    }

    return QuickSessionPlan(
      lessonId: lesson.id,
      titleAr: lesson.titleAr,
      words: List<QuickWord>.unmodifiable(words),
      questions: List<QuickQuestion>.unmodifiable(questions),
    );
  }
}
