/// قصة قصيرة متدرجة: نص قصير بمستوى CEFR، مع قاموس صغير للكلمات الصعيبة.
class Story {
  const Story({
    required this.id,
    required this.level,
    required this.titleAr,
    required this.titleEn,
    required this.sentences,
    required this.glossary,
    required this.minutes,
    this.questions = const [],
  });

  final String id;

  /// مستوى القصة (A1، A2، B1، B2...).
  final String level;
  final String titleAr;
  final String titleEn;

  /// جمل القصة: كل جملة عندها النص الإنجليزي والترجمة العربية.
  final List<StorySentence> sentences;

  /// الكلمات اللي كتوضح عند الضغط عليها: الكلمة بالإنجليزية والترجمة.
  final Map<String, String> glossary;

  /// تقريباً شحال من دقيقة كتاخد القراءة.
  final int minutes;

  /// أسئلة الفهم: القصة ما كتتسجلش مقروءة حتى يجاوب عليها المتعلم.
  final List<StoryQuestion> questions;

  String get fullText => sentences.map((s) => s.en).join(' ');

  int get wordCount => fullText.split(RegExp(r'\s+')).where((w) => w.isNotEmpty).length;
}

class StorySentence {
  const StorySentence({required this.en, required this.ar});

  final String en;
  final String ar;
}


/// نوع سؤال الفهم: تفصيل فالقصة، استنتاج، ولا معنى كلمة فالسياق.
enum StoryQuestionKind { detail, inference, vocabulary }

/// سؤال فهم بعد القصة، بتصحيح وشرح فوراً بعد الجواب.
class StoryQuestion {
  const StoryQuestion({
    required this.questionAr,
    required this.options,
    required this.correctIndex,
    required this.explanationAr,
    this.kind = StoryQuestionKind.detail,
  });

  final String questionAr;
  final List<String> options;
  final int correctIndex;
  final String explanationAr;
  final StoryQuestionKind kind;

  String get kindLabelAr {
    switch (kind) {
      case StoryQuestionKind.detail:
        return 'تفصيل';
      case StoryQuestionKind.inference:
        return 'استنتاج';
      case StoryQuestionKind.vocabulary:
        return 'كلمة فالسياق';
    }
  }
}
