import '../../data/datasources/local/content/comprehensive_curriculum_data.dart';
import '../../domain/models/progress_models.dart';

/// سؤال فاختبار الأسبوع: نعطيه المعنى بالعربية ونختارو الكلمة الإنجليزية.
class WeeklyQuizQuestion {
  const WeeklyQuizQuestion({
    required this.vocabularyItemId,
    required this.promptAr,
    required this.correctAnswer,
    required this.options,
    required this.correctIndex,
  });

  final String vocabularyItemId;
  final String promptAr;
  final String correctAnswer;
  final List<String> options;
  final int correctIndex;
}

/// اختبار قصير بعد أسبوع: كيقيس واش الكلمات اللي راجعها المتعلم بقاو
/// فذاكرتو، ماشي غير واش حافظهم فديك اللحظة.
///
/// ما كيبدلش مواعيد المراجعة المتباعدة؛ هو قياس، والمراجعة كتبقى فبلاصتها.
class WeeklyReviewQuizService {
  const WeeklyReviewQuizService._();

  static const int maxQuestions = 8;
  static const int _minQuestions = 4;
  static const int _optionsPerQuestion = 4;

  /// كيبني الأسئلة من البطاقات اللي تراجعت فآخر 7 أيام.
  /// إلا كانت قليلة، كيكمل من باقي البطاقات باش الاختبار يبقى مفيد.
  static List<WeeklyQuizQuestion> build(
    Iterable<ReviewCard> cards, {
    DateTime? now,
  }) {
    final today = now ?? DateTime.now();
    final weekAgo = today.subtract(const Duration(days: 7));
    final all = cards.toList();
    if (all.isEmpty) return const [];

    final recent = all
        .where((c) => c.lastReviewedAt.isAfter(weekAgo))
        .toList()
      ..sort((a, b) => b.lastReviewedAt.compareTo(a.lastReviewedAt));

    final pool = <ReviewCard>[...recent];
    if (pool.length < _minQuestions) {
      for (final card in all) {
        if (pool.length >= _minQuestions) break;
        if (pool.any((c) => c.id == card.id)) continue;
        pool.add(card);
      }
    }

    final resolved = <String, Map<String, String>>{};
    for (final card in pool) {
      final details = _resolve(card.vocabularyItemId);
      if (details == null) continue;
      resolved[card.vocabularyItemId] = details;
    }
    if (resolved.length < _optionsPerQuestion) return const [];

    final questions = <WeeklyQuizQuestion>[];
    for (final entry in resolved.entries) {
      if (questions.length >= maxQuestions) break;
      final correct = entry.value['en'] ?? '';
      final prompt = entry.value['ar'] ?? '';
      if (correct.isEmpty || prompt.isEmpty) continue;

      final distractors = <String>[];
      for (final other in resolved.values) {
        final word = other['en'] ?? '';
        if (word.isEmpty || word == correct || distractors.contains(word)) continue;
        distractors.add(word);
        if (distractors.length == _optionsPerQuestion - 1) break;
      }
      if (distractors.length < _optionsPerQuestion - 1) continue;

      final slot = (entry.key.hashCode.abs() % _optionsPerQuestion);
      final options = <String>[];
      var d = 0;
      for (var i = 0; i < _optionsPerQuestion; i++) {
        if (i == slot) {
          options.add(correct);
        } else {
          options.add(distractors[d]);
          d++;
        }
      }
      questions.add(WeeklyQuizQuestion(
        vocabularyItemId: entry.key,
        promptAr: prompt,
        correctAnswer: correct,
        options: options,
        correctIndex: slot,
      ));
    }
    return questions;
  }

  static Map<String, String>? _resolve(String wordId) {
    for (final lesson in ComprehensiveCurriculumData.allLessons) {
      for (final word in lesson.vocabulary) {
        if (word['id'] != wordId) continue;
        final en = (word['en'] ?? '').trim();
        final ar = (word['ar'] ?? '').trim();
        if (en.isEmpty || ar.isEmpty) return null;
        return {'en': en, 'ar': ar};
      }
    }
    return null;
  }
}
