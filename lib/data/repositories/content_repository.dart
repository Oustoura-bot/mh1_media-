import 'package:shared_preferences/shared_preferences.dart';
import '../../core/enums/cefr_level.dart';
import '../../core/services/content_selection_service.dart';
import '../datasources/local/content/comprehensive_curriculum_data.dart';

/// مستودع المحتوى التعليمي والدروس (Content Repository)
/// يضمن الوصول دون إنترنت لكامل مكتبة الدروس والمفردات والتمارين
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
  }) async {
    final encounteredWords = await getEncounteredWordIds(userId);
    return ContentSelectionService.selectLessonForDay(
      dayNumber: dayNumber,
      primaryHobbyKey: hobbyKey,
      userLevel: level,
      encounteredWordIds: encounteredWords,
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
