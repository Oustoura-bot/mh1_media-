import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../../data/datasources/local/content/comprehensive_curriculum_data.dart';
import '../../domain/models/progress_models.dart';
import '../utils/calendar_date.dart';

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
  static const int _optionsPerQuestion = 4;

  /// مدة الانتظار قبل ما يسمح بإعادة الاختبار: بلا هادي كان يمكن للمتعلم
  /// يشوف الأجوبة ويعاود نيشان ويطلع بنتيجة ما كاتعني والو.
  static const Duration retakeCooldown = Duration(hours: 20);

  static const String _attemptKeyPrefix = 'ej60_weekly_quiz_attempt_';

  /// كيبني الأسئلة غير من الكلمات اللي تمرّن عليها المتعلم فعلاً
  /// (عندها سجل مراجعة فآخر 7 أيام). ما كنزيدوش كلمات ما شافهاش المستخدم
  /// حتى لو بقاو الأسئلة قلال: قياس على كلمات ما تمرّنش عليها ما كيقيس والو.
  static List<WeeklyQuizQuestion> build(
    Iterable<ReviewCard> cards, {
    DateTime? now,
  }) {
    final today = now ?? DateTime.now();
    final weekAgo = CalendarDate.addDays(today, -7);
    final all = cards.toList();
    if (all.isEmpty) return const [];

    // كلمات اليوم ما كيدخلوش: الكويز الأسبوعي كيختبر اللي تعلم قبل اليوم،
    // ماشي الكلمة اللي شافها دابا.
    final startOfToday = DateTime(today.year, today.month, today.day);
    final pool = all
        .where((c) =>
            c.lastReviewedAt.isAfter(weekAgo) &&
            c.lastReviewedAt.isBefore(startOfToday))
        .toList()
      ..sort((a, b) => b.lastReviewedAt.compareTo(a.lastReviewedAt));
    if (pool.isEmpty) return const [];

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

  /// نتيجة آخر اختبار (محفوظة محلياً) باش ما تضعش وما تتعاودش نيشان.
  static Future<WeeklyQuizAttempt?> lastAttempt(String userId) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString('$_attemptKeyPrefix$userId');
      if (raw == null || raw.isEmpty) return null;
      final decoded = jsonDecode(raw);
      if (decoded is! Map) return null;
      return WeeklyQuizAttempt.fromMap(Map<String, dynamic>.from(decoded));
    } catch (_) {
      return null;
    }
  }

  static Future<void> saveAttempt(String userId, WeeklyQuizAttempt attempt) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('$_attemptKeyPrefix$userId', jsonEncode(attempt.toMap()));
    } catch (_) {}
  }

  /// واش مسموح يعاود الاختبار دابا؟
  static bool canRetake(WeeklyQuizAttempt? attempt, {DateTime? now}) {
    if (attempt == null) return true;
    final current = now ?? DateTime.now();
    return current.difference(attempt.at) >= retakeCooldown;
  }
}

/// محاولة واحدة فاختبار الأسبوع: النتيجة والوقت اللي تسجلت فيه.
class WeeklyQuizAttempt {
  const WeeklyQuizAttempt({
    required this.at,
    required this.score,
    required this.total,
  });

  final DateTime at;
  final int score;
  final int total;

  int get percent => total == 0 ? 0 : ((score / total) * 100).round();

  Map<String, dynamic> toMap() => {
        'at': at.toIso8601String(),
        'score': score,
        'total': total,
      };

  static WeeklyQuizAttempt fromMap(Map<String, dynamic> map) => WeeklyQuizAttempt(
        at: DateTime.tryParse(map['at']?.toString() ?? '') ?? DateTime.now(),
        score: (map['score'] as num?)?.toInt() ?? 0,
        total: (map['total'] as num?)?.toInt() ?? 0,
      );
}
