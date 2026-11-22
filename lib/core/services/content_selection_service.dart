import '../enums/cefr_level.dart';
import '../../data/datasources/local/content/comprehensive_curriculum_data.dart';

/// خدمة اختيار وترتيب المحتوى الحتمية (Deterministic Content Selection Service)
/// تمنع تكرار الكلمات ككلمات جديدة للمتعلم، وتختار الدروس والمفردات بناءً على:
/// 1. اليوم في الخطة (1 إلى 60)
/// 2. مستوى CEFR المقدر للمتعلم
/// 3. الهواية أو الموضوع المفضل
/// 4. الكلمات غير المصادفة سابقاً (Unencountered Words)
/// 5. تكامل كلمات المراجعة المتباعدة من نظام لايتنر
class ContentSelectionService {
  /// ترتيب المواضيع العشرة لتنويع التجربة اليومية دون ملل
  static const List<String> topicRotationOrder = [
    'travel',
    'football',
    'tech',
    'restaurant',
    'work',
    'hotel',
    'shopping',
    'health',
    'study',
    'daily_life',
  ];

  /// اختيار الدرس اليومي بناءً على اليوم ومستوى المتعلق وهوايته
  static CurriculumLessonData selectLessonForDay({
    required int dayNumber,
    required String primaryHobbyKey,
    required CefrLevel userLevel,
    required Set<String> encounteredWordIds,
  }) {
    // 1. تحديد الموضوع المناسب لليوم:
    // إذا كان اليوم من أيام الهواية الرئيسية (مثلاً اليوم 1، 5، 10...)، أو التناوب عبر المواضيع العشرة
    String targetTopic = primaryHobbyKey;
    final int topicIndex = (dayNumber - 1) % topicRotationOrder.length;
    
    // الهواية الرئيسية تحصل على أولويات أكبر (اليوم 1 وجميع مضاعفات 3)
    if (dayNumber % 3 != 0 && topicRotationOrder.contains(primaryHobbyKey)) {
      targetTopic = primaryHobbyKey;
    } else {
      targetTopic = topicRotationOrder[topicIndex];
    }

    final topicLessons = ComprehensiveCurriculumData.getLessonsByTopic(targetTopic);
    if (topicLessons.isEmpty) {
      return ComprehensiveCurriculumData.allLessons.first;
    }

    // 2. اختيار الدرس الملائم لمستوى CEFR (1=A1, 2=A2, 3=B1)
    int targetLessonIdx = 0;
    if (userLevel.orderIndex >= CefrLevel.b1.orderIndex) {
      targetLessonIdx = 2; // B1 lesson
    } else if (userLevel.orderIndex >= CefrLevel.a2.orderIndex) {
      targetLessonIdx = 1; // A2 lesson
    } else {
      targetLessonIdx = 0; // A1 lesson
    }

    // تعديل الفهرس بحسب التقدم الزمني في الخطة (الأيام المتقدمة 30-60 تنتقل للمستويات الأعلى)
    if (dayNumber > 40 && topicLessons.length > 2) {
      targetLessonIdx = 2;
    } else if (dayNumber > 20 && topicLessons.length > 1) {
      targetLessonIdx = 1;
    }

    final selectedLesson = topicLessons[targetLessonIdx % topicLessons.length];

    // 3. تصفية المفردات لضمان عدم تكرار الكلمات التي أتقنها أو صادفها المتعلم ككلمات جديدة
    final List<Map<String, String>> unencounteredVocab = [];
    final List<Map<String, String>> reviewVocab = [];

    for (final vocab in selectedLesson.vocabulary) {
      final vocabId = vocab['id'] ?? vocab['en'] ?? '';
      if (!encounteredWordIds.contains(vocabId)) {
        unencounteredVocab.add(vocab);
      } else {
        reviewVocab.add(vocab);
      }
    }

    // إذا كانت جميع كلمات الدرس قد صودفت، نستعير كلمات جديدة غير مصادفة من نفس الموضوع
    List<Map<String, String>> finalVocabList = List.from(unencounteredVocab);
    if (finalVocabList.length < 5) {
      for (final otherLesson in topicLessons) {
        if (otherLesson.id == selectedLesson.id) continue;
        for (final v in otherLesson.vocabulary) {
          final id = v['id'] ?? v['en'] ?? '';
          if (!encounteredWordIds.contains(id) && !finalVocabList.any((x) => x['id'] == id)) {
            finalVocabList.add(v);
            if (finalVocabList.length >= 8) break;
          }
        }
        if (finalVocabList.length >= 8) break;
      }
    }

    // إذا تعذر استكمال 8 كلمات جديدة، نضيف كلمات تحتاج مراجعة
    if (finalVocabList.length < 8 && reviewVocab.isNotEmpty) {
      finalVocabList.addAll(reviewVocab.take(8 - finalVocabList.length));
    }

    // الحفاظ على 8 إلى 10 كلمات كحد أقصى للدرس اليومي لمنع الإجهاد المعرفي
    final clampedVocab = finalVocabList.take(8).toList();

    return CurriculumLessonData(
      id: selectedLesson.id,
      topicKey: selectedLesson.topicKey,
      topicNameAr: selectedLesson.topicNameAr,
      topicNameEn: selectedLesson.topicNameEn,
      lessonNumber: dayNumber,
      cefrLevel: selectedLesson.cefrLevel,
      titleAr: 'اليوم $dayNumber: ${selectedLesson.titleAr}',
      titleEn: 'Day $dayNumber: ${selectedLesson.titleEn}',
      summaryAr: selectedLesson.summaryAr,
      vocabulary: clampedVocab.isNotEmpty ? clampedVocab : selectedLesson.vocabulary,
      phrases: selectedLesson.phrases,
      dialogue: selectedLesson.dialogue,
      exercises: selectedLesson.exercises,
    );
  }

  /// إحصائيات المنهج المكتمل
  static Map<String, int> getCurriculumMetrics() {
    return {
      'totalTopics': ComprehensiveCurriculumData.topics.length,
      'totalLessons': ComprehensiveCurriculumData.allLessons.length,
      'totalWords': ComprehensiveCurriculumData.getAllVocabularyItems().length,
      'totalPhrases': ComprehensiveCurriculumData.getAllPhrases().length,
      'totalDialogues': ComprehensiveCurriculumData.getAllDialogues().length,
    };
  }
}
