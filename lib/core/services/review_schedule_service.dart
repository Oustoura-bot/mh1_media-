import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../../data/datasources/local/content/comprehensive_curriculum_data.dart';
import '../../data/providers/database_provider.dart';
import '../../data/repositories/user_session_repository.dart';
import '../../domain/models/progress_models.dart';
import 'lesson_lookup.dart';
import 'review_schedule_builder.dart';

/// نتيجة تعمير جدول المراجعة بكلمات المتعلم الحقيقية.
class ReviewScheduleSyncResult {
  const ReviewScheduleSyncResult({
    required this.cards,
    required this.realWordCount,
    required this.newCardsCount,
    required this.removedSampleCount,
    required this.replacedSamples,
  });

  final Map<String, ReviewCard> cards;
  final int realWordCount;
  final int newCardsCount;
  final int removedSampleCount;
  final bool replacedSamples;

  bool get changed => newCardsCount > 0 || removedSampleCount > 0;
}

/// كيعمّر جدول المراجعة المتباعدة بكلمات الدروس اللي قراها المتعلم فعلاً.
///
/// الحفظ كيبقى فنفس بلاصة التطبيق (SharedPreferences، نفس مفتاح محرك
/// التكرار المتباعد)، وبلا أي تغيير فقاعدة البيانات ولا فالمزامنة.
typedef StudiedLessonsLoader = Future<Set<String>> Function(String userId);

class ReviewScheduleService {
  /// [studiedLessons] كتسمح للاختبارات (ولأي مصدر آخر) تعطي الدروس
  /// المقروءة بلا ما تقرب لقاعدة البيانات.
  ReviewScheduleService({StudiedLessonsLoader? studiedLessons}) : _studiedLessons = studiedLessons;

  final StudiedLessonsLoader? _studiedLessons;

  /// نفس المفتاح اللي كيستعملو LeitnerNotifier.
  static const String storagePrefix = 'ej60_leitner_cards_';

  /// الدروس اللي حلّها ولا كمّلها المتعلم (من سجل التقدم المحلي).
  Future<Set<String>> studiedLessonIds(String userId) async {
    final loader = _studiedLessons;
    if (loader != null) return loader(userId);
    try {
      final db = await getAppDatabaseAsync();
      final rows = await (db.select(db.lessonProgressTable)
            ..where((table) => table.userId.equals(userId)))
          .get();
      return rows.map((row) => row.lessonId).toSet();
    } catch (_) {
      return <String>{};
    }
  }

  /// كلمات المراجعة: دروس المتعلم إلا كان، وإلا أول دروس المنهج.
  Future<List<ReviewWordSeed>> seedWords(String userId) async {
    final lessons = ComprehensiveCurriculumData.allLessons;
    if (lessons.isEmpty) return const <ReviewWordSeed>[];
    final studied = await studiedLessonIds(userId);
    var selected = studied.isEmpty
        ? lessons.take(3).toList()
        : lessons.where((lesson) => studied.contains(lesson.id)).toList();
    if (selected.isEmpty) {
      selected = lessons.take(3).toList();
    }
    return ReviewScheduleBuilder.wordsFromLessons(selected);
  }

  /// شحال من كلمة مستحقة اليوم فالجدول المحفوظ.
  Future<int> dueCount({String? userId, DateTime? now}) async {
    final activeUserId = userId ?? await UserSessionRepository().getActiveUserId();
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString('$storagePrefix$activeUserId');
    if (raw == null || raw.isEmpty) return 0;
    final moment = now ?? DateTime.now();
    final endOfToday = DateTime(moment.year, moment.month, moment.day, 23, 59, 59);
    var count = 0;
    try {
      final decoded = jsonDecode(raw) as List<dynamic>;
      for (final item in decoded) {
        final card = ReviewCard.fromMap(Map<String, dynamic>.from(item as Map));
        if (!card.nextReviewAt.isAfter(endOfToday)) count++;
      }
    } catch (_) {
      return 0;
    }
    return count;
  }

  /// كتزيد كلمات درس واحد (الكلمات الأساسية) لجدول المراجعة فالصندوق 1،
  /// وكتخلي تقدم أي كلمة ديجا فالجدول كيفما هو (الصندوق والمواعيد).
  ///
  /// كترجع شحال من بطاقة جديدة تزادت (0 إلا كانت الكلمات كلها مسجلة من قبل).
  Future<int> addLessonWords({
    required String lessonId,
    String? userId,
    DateTime? now,
  }) async {
    final lesson = LessonLookup.findById(lessonId);
    if (lesson == null) return 0;
    final words = ReviewScheduleBuilder.wordsFromLesson(lesson, coreOnly: true);
    if (words.isEmpty) return 0;

    final activeUserId = userId ?? await UserSessionRepository().getActiveUserId();
    final prefs = await SharedPreferences.getInstance();
    final key = '$storagePrefix$activeUserId';

    final existing = <ReviewCard>[];
    final raw = prefs.getString(key);
    if (raw != null && raw.isNotEmpty) {
      try {
        final decoded = jsonDecode(raw) as List<dynamic>;
        for (final item in decoded) {
          existing.add(ReviewCard.fromMap(Map<String, dynamic>.from(item as Map)));
        }
      } catch (_) {
        // جدول تالف: كنعاودو نبنيه من الكلمات الجديدة.
      }
    }

    final built = ReviewScheduleBuilder.build(
      userId: activeUserId,
      words: words,
      existing: existing,
      now: now,
      // كلمات الدرس كلها مستحقة اليوم: المتعلم غير سمعها فالجلسة.
      newWordsPerDay: words.length,
    );
    if (built.changed) {
      final serialized =
          jsonEncode(built.cards.values.map((card) => card.toMap()).toList());
      await prefs.setString(key, serialized);
    }
    return built.newCardsCount;
  }

  /// كيقرا الجدول المحفوظ، كيزيد الكلمات الحقيقية، وكيحيد البطاقات
  /// التجريبية، وكيرجع النتيجة بلا ما يمسح تقدم كاين.
  Future<ReviewScheduleSyncResult> ensureRealCards({String? userId, DateTime? now}) async {
    final activeUserId = userId ?? await UserSessionRepository().getActiveUserId();
    final prefs = await SharedPreferences.getInstance();
    final key = '$storagePrefix$activeUserId';

    final existing = <ReviewCard>[];
    final raw = prefs.getString(key);
    if (raw != null && raw.isNotEmpty) {
      try {
        final decoded = jsonDecode(raw) as List<dynamic>;
        for (final item in decoded) {
          existing.add(ReviewCard.fromMap(Map<String, dynamic>.from(item as Map)));
        }
      } catch (_) {
        // جدول تالف: كنبدلوه بكلمات حقيقية.
      }
    }

    final words = await seedWords(activeUserId);
    final built = ReviewScheduleBuilder.build(
      userId: activeUserId,
      words: words,
      existing: existing,
      now: now,
    );

    if (built.changed) {
      final serialized = jsonEncode(built.cards.values.map((card) => card.toMap()).toList());
      await prefs.setString(key, serialized);
    }

    return ReviewScheduleSyncResult(
      cards: built.cards,
      realWordCount: built.realWordCount,
      newCardsCount: built.newCardsCount,
      removedSampleCount: built.removedSampleCount,
      replacedSamples: built.replacedSamples,
    );
  }
}
