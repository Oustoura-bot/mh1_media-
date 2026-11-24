import 'package:shared_preferences/shared_preferences.dart';
import '../../core/enums/cefr_level.dart';
import '../../core/services/content_selection_service.dart';
import '../datasources/local/content/comprehensive_curriculum_data.dart';

import 'remote_content_repository.dart';

/// مستودع المحتوى التعليمي والدروس (Content Repository)
/// يضمن الوصول دون إنترنت لكامل مكتبة الدروس والمفردات والتمارين، ويدمج الكلمات الإضافية المحملة بأمان
class ContentRepository {
  static const String _keyEncounteredWordsPrefix = 'ej60_encountered_words_';
  static final ContentRepository _instance = ContentRepository._internal();
  factory ContentRepository() => _instance;
  ContentRepository._internal();

  /// جلب درس اليوم المخصص بناءً على رقم اليوم والهواية ومستوى المتعلم
  Future<CurriculumLessonData> getDailyLesson({
    required String userId,
    required int dayNumber,
    required String hobbyKey,
    required CefrLevel level,
    RemoteContentRepository? remoteRepo,
  }) async {
    final encounteredWords = await getEncounteredWordIds(userId);
    final baseLesson = ContentSelectionService.selectLessonForDay(
      dayNumber: dayNumber,
      primaryHobbyKey: hobbyKey,
      userLevel: level,
      encounteredWordIds: encounteredWords,
    );

    final remote = remoteRepo ?? RemoteContentRepository();
    final extraRemoteWords =
        await remote.getAvailableNewRemoteWords(encounteredWords);
    if (extraRemoteWords.isEmpty) {
      return baseLesson;
    }

    // دمج كلمات إضافية محملة مسبقاً دون تكرار الكلمات الموجودة
    final combinedVocab = List<Map<String, String>>.from(baseLesson.vocabulary);
    final existingIds = combinedVocab.map((v) => v['id'] ?? '').toSet();
    for (final w in extraRemoteWords) {
      final wId = w['id'] ?? '';
      if (wId.isNotEmpty &&
          !existingIds.contains(wId) &&
          !encounteredWords.contains(wId)) {
        combinedVocab.add(w);
        existingIds.add(wId);
        if (combinedVocab.length >= 10) break;
      }
    }

    return CurriculumLessonData(
      id: baseLesson.id,
      topicKey: baseLesson.topicKey,
      topicNameAr: baseLesson.topicNameAr,
      topicNameEn: baseLesson.topicNameEn,
      lessonNumber: baseLesson.lessonNumber,
      cefrLevel: baseLesson.cefrLevel,
      titleAr: baseLesson.titleAr,
      titleEn: baseLesson.titleEn,
      summaryAr: baseLesson.summaryAr,
      vocabulary: combinedVocab,
      phrases: baseLesson.phrases,
      dialogue: baseLesson.dialogue,
      exercises: baseLesson.exercises,
    );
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

  /// جلب جميع المواضيع المتاحة
  List<Map<String, String>> getAvailableTopics() {
    return ComprehensiveCurriculumData.topics;
  }

  /// جلب إحصائيات المحتوى المحلي الكامل
  Map<String, int> getMetrics() {
    return ContentSelectionService.getCurriculumMetrics();
  }
}
