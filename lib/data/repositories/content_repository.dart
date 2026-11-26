import 'package:shared_preferences/shared_preferences.dart';
import '../../core/enums/cefr_level.dart';
import '../../core/services/content_selection_service.dart';
import '../datasources/local/content/comprehensive_curriculum_data.dart';
import 'remote_content_repository.dart';

/// مستودع المحتوى التعليمي والدروس (Content Repository)
/// يضمن الوصول دون إنترنت لكامل مكتبة الدروس والمفردات، ويدمج الدروس السحابية المحققة لاحقاً دون تكرار
class ContentRepository {
  static const String _keyEncounteredWordsPrefix = 'ej60_encountered_words_';
  static const String _keyCompletedLessonsPrefix = 'ej60_completed_lessons_';
  static final ContentRepository _instance = ContentRepository._internal();
  factory ContentRepository() => _instance;
  ContentRepository._internal();

  /// جلب حزمة اليوم الكاملة المفصولة إلى (محتوى جديد / مراجعة / كلمات ضعيفة / متقنة)
  Future<ContentSelectionBundle> getDailyContentBundle({
    required String userId,
    required int dayNumber,
    required String hobbyKey,
    required CefrLevel level,
    Set<String> weakWordIds = const {},
    Set<String> masteredWordIds = const {},
    int recentMistakesCount = 0,
    double? pronunciationAvgRatio,
    int dailyMinutes = 15,
    RemoteContentRepository? remoteRepo,
  }) async {
    final encounteredWords = await getEncounteredWordIds(userId);
    final completedLessons = await getCompletedLessonIds(userId);
    final remote = remoteRepo ?? RemoteContentRepository();
    final remoteLessons = await remote.getCachedRemoteLessons();
    final additionalLessons = <CurriculumLessonData>[
      for (int i = 0; i < remoteLessons.length; i++)
        remoteLessons[i].toCurriculumLesson(100 + i),
    ];

    final bundle = ContentSelectionService.buildDailyBundle(
      dayNumber: dayNumber,
      primaryHobbyKey: hobbyKey,
      userLevel: level,
      encounteredWordIds: encounteredWords,
      completedLessonIds: completedLessons,
      weakWordIds: weakWordIds,
      masteredWordIds: masteredWordIds,
      additionalOfflineLessons: additionalLessons,
      recentMistakesCount: recentMistakesCount,
      pronunciationAvgRatio: pronunciationAvgRatio,
      dailyMinutes: dailyMinutes,
    );

    final extraRemoteWords =
        await remote.getAvailableNewRemoteWords({
      ...encounteredWords,
      ...masteredWordIds,
    });
    if (extraRemoteWords.isEmpty) {
      return bundle;
    }

    final combinedNew = List<Map<String, String>>.from(bundle.newVocabulary);
    final existingIds = combinedNew.map((v) => v['id'] ?? '').toSet();
    for (final w in extraRemoteWords) {
      final wId = w['id'] ?? '';
      if (wId.isNotEmpty &&
          !existingIds.contains(wId) &&
          !encounteredWords.contains(wId) &&
          !masteredWordIds.contains(wId)) {
        combinedNew.add({...w, 'contentCategory': 'new'});
        existingIds.add(wId);
        if (combinedNew.length >= 10) break;
      }
    }

    final updatedLesson = CurriculumLessonData(
      id: bundle.lesson.id,
      topicKey: bundle.lesson.topicKey,
      topicNameAr: bundle.lesson.topicNameAr,
      topicNameEn: bundle.lesson.topicNameEn,
      lessonNumber: bundle.lesson.lessonNumber,
      cefrLevel: bundle.lesson.cefrLevel,
      titleAr: bundle.lesson.titleAr,
      titleEn: bundle.lesson.titleEn,
      summaryAr: bundle.lesson.summaryAr,
      vocabulary: combinedNew.isNotEmpty ? combinedNew : bundle.lesson.vocabulary,
      phrases: bundle.lesson.phrases,
      dialogue: bundle.lesson.dialogue,
      exercises: bundle.lesson.exercises,
    );

    return ContentSelectionBundle(
      lesson: updatedLesson,
      newVocabulary: combinedNew,
      reviewVocabulary: bundle.reviewVocabulary,
      weakWordsToPractice: bundle.weakWordsToPractice,
      masteredWordsCount: bundle.masteredWordsCount,
      effectiveCefrLevel: bundle.effectiveCefrLevel,
      adaptationNoteAr: bundle.adaptationNoteAr,
      dailyPronunciationTargetAr: bundle.dailyPronunciationTargetAr,
      suggestedVoiceScenario: bundle.suggestedVoiceScenario,
    );
  }

  /// جلب درس اليوم المخصص بناءً على رقم اليوم والهواية ومستوى المتعلم
  Future<CurriculumLessonData> getDailyLesson({
    required String userId,
    required int dayNumber,
    required String hobbyKey,
    required CefrLevel level,
    RemoteContentRepository? remoteRepo,
  }) async {
    final bundle = await getDailyContentBundle(
      userId: userId,
      dayNumber: dayNumber,
      hobbyKey: hobbyKey,
      level: level,
      remoteRepo: remoteRepo,
    );
    return bundle.lesson;
  }

  /// جلب الكلمات التي صادفها المستخدم سابقاً لمنع تكرارها ككلمات جديدة
  Future<Set<String>> getEncounteredWordIds(String userId) async {
    final prefs = await SharedPreferences.getInstance();
    final list = prefs.getStringList('$_keyEncounteredWordsPrefix$userId') ?? [];
    return list.toSet();
  }

  /// تسجيل الكلمات التي درسها المستخدم اليوم في ذاكرته المحلية
  Future<void> markWordsAsEncountered(String userId, List<String> wordIds) async {
    final prefs = await SharedPreferences.getInstance();
    final current = (prefs.getStringList('$_keyEncounteredWordsPrefix$userId') ?? []).toSet();
    current.addAll(wordIds);
    await prefs.setStringList('$_keyEncounteredWordsPrefix$userId', current.toList());
  }

  /// جلب معرفات الدروس المكتملة لمنع تكرار نفس الدرس في الأيام التالية
  Future<Set<String>> getCompletedLessonIds(String userId) async {
    final prefs = await SharedPreferences.getInstance();
    final list = prefs.getStringList('$_keyCompletedLessonsPrefix$userId') ?? [];
    return list.toSet();
  }

  /// تسجيل إكمال درس معين في السجل المحلي
  Future<void> markLessonCompleted(String userId, String lessonId) async {
    final prefs = await SharedPreferences.getInstance();
    final current = (prefs.getStringList('$_keyCompletedLessonsPrefix$userId') ?? []).toSet();
    current.add(lessonId);
    await prefs.setStringList('$_keyCompletedLessonsPrefix$userId', current.toList());
  }

  /// جلب جميع المواضيع المتاحة
  List<Map<String, String>> getAvailableTopics() {
    return ComprehensiveCurriculumData.topics;
  }

  /// جلب إحصائيات المحتوى المحلي الكامل
  Map<String, int> getMetrics() {
    return ContentSelectionService.getCurriculumMetrics();
  }
}
