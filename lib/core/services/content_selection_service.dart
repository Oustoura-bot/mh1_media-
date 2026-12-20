import '../enums/cefr_level.dart';
import '../../data/datasources/local/content/comprehensive_curriculum_data.dart';

/// حزمة المحتوى اليومي المكيّف التي تفصل بوضوح بين:
/// - المحتوى الجديد (New Content) غير المصادف سابقاً
/// - محتوى المراجعة (Review Content)
/// - الكلمات الضعيفة (Weak Words) التي تحتاج تثبيتاً
/// - الكلمات المتقنة (Mastered Words) المستبعدة من قائمة الكلمات الجديدة
/// - هدف النطق السريع وجلسة المحادثة الصوتية الاختيارية
class ContentSelectionBundle {
  final CurriculumLessonData lesson;
  final List<Map<String, String>> newVocabulary;
  final List<Map<String, String>> reviewVocabulary;
  final List<Map<String, String>> weakWordsToPractice;
  final int masteredWordsCount;
  final CefrLevel effectiveCefrLevel;
  final String adaptationNoteAr;
  final String dailyPronunciationTargetAr;
  final String suggestedVoiceScenario;

  const ContentSelectionBundle({
    required this.lesson,
    required this.newVocabulary,
    required this.reviewVocabulary,
    required this.weakWordsToPractice,
    required this.masteredWordsCount,
    required this.effectiveCefrLevel,
    required this.adaptationNoteAr,
    required this.dailyPronunciationTargetAr,
    required this.suggestedVoiceScenario,
  });
}

/// خدمة اختيار وترتيب المحتوى التكيفي ومنع التكرار (Adaptive & Non-Repeating Content Selection Service)
/// تدعم مستويات CEFR من Pre-A1 إلى C1 وتفصل بين New Content / Review Content / Weak Words / Mastered Words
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

  /// حساب مستوى CEFR الفعّال تكيّفياً بناءً على الأداء والأخطاء المتكررة وسرعة الإنجاز
  static ({CefrLevel level, String noteAr}) adaptDifficultyLevel({
    required CefrLevel baseLevel,
    required int dayNumber,
    int recentMistakesCount = 0,
    double? pronunciationAvgRatio,
    int masteredCount = 0,
    bool allowRaise = true,
  }) {
    int idx = baseLevel.orderIndex;
    String noteAr = 'مستوى ملائم لمسارك الحالي (${baseLevel.code})';

    // إذا تكررت الأخطاء كثيراً أو انخفضت نسبة النطق، نخفف الصعوبة مؤقتاً درجة واحدة
    if (recentMistakesCount >= 4 ||
        (pronunciationAvgRatio != null && pronunciationAvgRatio < 0.45)) {
      if (idx > CefrLevel.a1.orderIndex) {
        idx -= 1;
        final lowered = CefrLevel.values[idx];
        return (
          level: lowered,
          noteAr:
              'تم تيسير الصعوبة مؤقتاً إلى ${lowered.code} لتعزيز الأساسيات وتقليل الأخطاء.',
        );
      }
    }

    // إذا كان الأداء مرتفعاً والتقدم مستمراً، نرفع التحدي تدريجياً حتى C1.
    // [allowRaise] كتخلي الترقية مرة وحدة كل مدة (AdaptiveLevelService كتحسبها)
    // باش المستوى ما يطلعش درجة كل نهار.
    if (allowRaise &&
        (masteredCount >= 24 || dayNumber > 42) &&
        recentMistakesCount <= 1 &&
        (pronunciationAvgRatio == null || pronunciationAvgRatio >= 0.78)) {
      if (idx < CefrLevel.c1.orderIndex) {
        idx += 1;
        final raised = CefrLevel.values[idx];
        return (
          level: raised,
          noteAr:
              'تم ترقية التحدي إلى ${raised.code} بناءً على إتقانك المرتفع واستقرار أدائك.',
        );
      }
    }

    final resolved = CefrLevel.values[idx.clamp(0, CefrLevel.values.length - 1)];
    return (level: resolved, noteAr: noteAr);
  }

  /// اختيار حزمة اليوم المتكاملة مع فصل الكلمات الجديدة عن المراجعة والضعيفة والمتقنة
  static ContentSelectionBundle buildDailyBundle({
    required int dayNumber,
    required String primaryHobbyKey,
    required CefrLevel userLevel,
    required Set<String> encounteredWordIds,
    Set<String> completedLessonIds = const {},
    Set<String> weakWordIds = const {},
    Set<String> masteredWordIds = const {},
    List<CurriculumLessonData> additionalOfflineLessons = const [],
    int recentMistakesCount = 0,
    double? pronunciationAvgRatio,
    int dailyMinutes = 15,
    CefrLevel? levelOverride,
  }) {
    final normalizedPrimary =
        ComprehensiveCurriculumData.normalizeTopicKey(primaryHobbyKey);
    // [levelOverride] كتجي من AdaptiveLevelService اللي كيحفظ تقدم المستوى.
    // إلا كانت، كنستعملوها كيفما هي بلا ما نطبقو التكيّف مرة ثانية.
    final ({CefrLevel level, String noteAr}) adaptation = levelOverride != null
        ? (
            level: levelOverride,
            noteAr: 'مستوى ملائم لمسارك الحالي (${levelOverride.code})',
          )
        : adaptDifficultyLevel(
            baseLevel: userLevel,
            dayNumber: dayNumber,
            recentMistakesCount: recentMistakesCount,
            pronunciationAvgRatio: pronunciationAvgRatio,
            masteredCount: masteredWordIds.length,
          );

    // 1. تحديد الموضوع اليومي بدون تكرار ممل مع أولوية للمجال المختار
    final int topicIndex = (dayNumber - 1) % topicRotationOrder.length;
    // خطة 60 يوماً: الأيام الفردية حتى اليوم 51 دروس الأساسيات (26 درساً)،
    // والباقي دروس المواضيع كالمعتاد.
    final bool basicsDay = dayNumber <= 51 &&
        dayNumber.isOdd &&
        adaptation.level.index <= CefrLevel.a2.index;
    final String targetTopic = basicsDay
        ? 'basics'
        : (dayNumber % 3 != 0 &&
                topicRotationOrder.contains(normalizedPrimary))
            ? normalizedPrimary
            : topicRotationOrder[topicIndex];

    final allPool = [
      ...ComprehensiveCurriculumData.allLessons,
      ...additionalOfflineLessons,
    ];

    // 2. مستوى المتعلم كيتحترم: كنقبلو غير الدروس اللي فمستواه ±1 درجة
    // (المبتدئ A1 ما كيتعطاهش دروس B1/B2). إلا ما بقاش شي درس فهاد المجال
    // كنوسعو للكل باش المتعلم ما يبقاش بلا درس.
    bool nearLevel(CurriculumLessonData lesson) =>
        (CefrLevel.fromString(lesson.cefrLevel).orderIndex -
                    adaptation.level.orderIndex)
                .abs() <=
            1;

    // دروس «الأساسيات» للمبتدئين فقط: متعلم B1 ما كيتعطاهش درس A2 أساسيات.
    final basicsAllowed = adaptation.level.orderIndex <= CefrLevel.a2.orderIndex;
    final levelPool = allPool
        .where((l) => nearLevel(l) && (basicsAllowed || l.topicKey != 'basics'))
        .toList();
    final topicLessons =
        allPool.where((l) => l.topicKey == targetTopic).toList();
    final topicAtLevel = topicLessons.where(nearLevel).toList();

    final candidatePool = topicAtLevel.isNotEmpty
        ? topicAtLevel
        : (levelPool.isNotEmpty
            ? levelPool
            : (topicLessons.isNotEmpty ? topicLessons : allPool));

    // 3. استبعاد الدروس المكتملة مسبقاً واختيار الأقرب لمستوى المتعلم التكيفي
    final uncompleted = candidatePool
        .where((l) => !completedLessonIds.contains(l.id))
        .toList();
    final levelUncompleted =
        levelPool.where((l) => !completedLessonIds.contains(l.id)).toList();
    // آخر حل: كنوسعو المستوى إلا ما بقاش شي درس فالمجال، ولكن دروس
    // الأساسيات كتبقى حبيسة على المبتدئين حتى فهاد الحالة.
    final wideningPool = allPool
        .where((l) => basicsAllowed || l.topicKey != 'basics')
        .toList();
    final allUncompleted =
        wideningPool.where((l) => !completedLessonIds.contains(l.id)).toList();
    final effectiveCandidates = uncompleted.isNotEmpty
        ? uncompleted
        : (levelUncompleted.isNotEmpty
            ? levelUncompleted
            : (allUncompleted.isNotEmpty ? allUncompleted : wideningPool));
    final finalCandidates =
        effectiveCandidates.isNotEmpty ? effectiveCandidates : candidatePool;

    CurriculumLessonData selectedLesson = finalCandidates.first;
    int bestDistance = 999;
    for (final lesson in finalCandidates) {
      final lvl = CefrLevel.fromString(lesson.cefrLevel);
      final dist = (lvl.orderIndex - adaptation.level.orderIndex).abs();
      if (dist < bestDistance) {
        bestDistance = dist;
        selectedLesson = lesson;
      }
    }

    // 3. فصل الكلمات إلى:
    // - newVocabulary (غير مصادفة وغير متقنة)
    // - reviewVocabulary (صودفت وليست متقنة بعد)
    // - weakWordsToPractice (مصنفة ضعيفة)
    final excludedFromNew = <String>{
      ...encounteredWordIds,
      ...masteredWordIds,
    };

    final List<Map<String, String>> newVocab = [];
    final List<Map<String, String>> reviewVocab = [];
    final List<Map<String, String>> weakVocab = [];

    void classifyList(List<Map<String, String>> items) {
      for (final vocab in items) {
        final vocabId = vocab['id'] ?? vocab['en'] ?? '';
        if (vocabId.isEmpty) continue;
        if (weakWordIds.contains(vocabId) &&
            !weakVocab.any((w) => w['id'] == vocabId)) {
          weakVocab.add({...vocab, 'contentCategory': 'weak'});
        }
        if (masteredWordIds.contains(vocabId)) {
          continue; // المتقنة لا تعود أبداً ككلمات جديدة
        }
        if (!excludedFromNew.contains(vocabId)) {
          if (!newVocab.any((w) => w['id'] == vocabId)) {
            newVocab.add({...vocab, 'contentCategory': 'new'});
          }
        } else if (!reviewVocab.any((w) => w['id'] == vocabId)) {
          reviewVocab.add({...vocab, 'contentCategory': 'review'});
        }
      }
    }

    // الكلمات «الأساسية» فقط هي اللي كتدخل كجديدة فجلسة اليوم؛ كلمات
    // «التوسّع» كتبقى مواد إضافية فشاشة الدرس وماشي واجب حفظ.
    final coreWords = selectedLesson.vocabulary
        .take(selectedLesson.coreWordCount)
        .toList();
    classifyList(coreWords);

    // إذا قلّت الكلمات الجديدة في الدرس عن الهدف (5-8 كلمات)، نستعير كلمات جديدة فقط من نفس الموضوع ثم بقية المنهج
    final int wordCap = dailyMinutes >= 30 ? 10 : 8;
    if (newVocab.length < 5) {
      for (final other in candidatePool) {
        if (other.id == selectedLesson.id) continue;
        classifyList(
          other.vocabulary.take(other.coreWordCount).toList(),
        );
        if (newVocab.length >= wordCap) break;
      }
    }

    final limitedNew = newVocab.take(wordCap).toList();
    final limitedReview = reviewVocab.take(4).toList();

    // استخراج هدف النطق اليومي من عبارات الدرس أو الجملة الأولى
    final firstPhrase = selectedLesson.phrases.isNotEmpty
        ? (selectedLesson.phrases.first['en'] ?? '')
        : 'Could you please help me with this?';

    final builtLesson = CurriculumLessonData(
      id: selectedLesson.id,
      topicKey: selectedLesson.topicKey,
      topicNameAr: selectedLesson.topicNameAr,
      topicNameEn: selectedLesson.topicNameEn,
      lessonNumber: dayNumber,
      cefrLevel: selectedLesson.cefrLevel,
      titleAr: 'اليوم $dayNumber: ${selectedLesson.titleAr}',
      titleEn: 'Day $dayNumber: ${selectedLesson.titleEn}',
      summaryAr: selectedLesson.summaryAr,
      vocabulary: limitedNew.isNotEmpty
          ? limitedNew
          : (limitedReview.isNotEmpty ? limitedReview : coreWords),
      phrases: selectedLesson.phrases,
      dialogue: selectedLesson.dialogue,
      exercises: selectedLesson.exercises,
    );

    return ContentSelectionBundle(
      lesson: builtLesson,
      newVocabulary: limitedNew,
      reviewVocabulary: limitedReview,
      weakWordsToPractice: weakVocab,
      masteredWordsCount: masteredWordIds.length,
      effectiveCefrLevel: adaptation.level,
      adaptationNoteAr: adaptation.noteAr,
      dailyPronunciationTargetAr:
          'تدريب نطق سريع (دقيقتان): $firstPhrase',
      suggestedVoiceScenario: _mapTopicToVoiceScenario(targetTopic),
    );
  }

  /// اختيار الدرس اليومي مع الحفاظ على التوافق الكامل مع النداءات الحالية
  static CurriculumLessonData selectLessonForDay({
    required int dayNumber,
    required String primaryHobbyKey,
    required CefrLevel userLevel,
    required Set<String> encounteredWordIds,
    Set<String> completedLessonIds = const {},
    Set<String> weakWordIds = const {},
    Set<String> masteredWordIds = const {},
    List<CurriculumLessonData> additionalOfflineLessons = const [],
    int recentMistakesCount = 0,
    double? pronunciationAvgRatio,
    int dailyMinutes = 15,
  }) {
    return buildDailyBundle(
      dayNumber: dayNumber,
      primaryHobbyKey: primaryHobbyKey,
      userLevel: userLevel,
      encounteredWordIds: encounteredWordIds,
      completedLessonIds: completedLessonIds,
      weakWordIds: weakWordIds,
      masteredWordIds: masteredWordIds,
      additionalOfflineLessons: additionalOfflineLessons,
      recentMistakesCount: recentMistakesCount,
      pronunciationAvgRatio: pronunciationAvgRatio,
      dailyMinutes: dailyMinutes,
    ).lesson;
  }

  static String _mapTopicToVoiceScenario(String topicKey) {
    switch (topicKey) {
      case 'travel':
        return 'airport';
      case 'work':
        return 'business';
      case 'tech':
        return 'tech_review';
      case 'football':
        return 'football_tactics';
      case 'daily_life':
        return 'introductions';
      default:
        return topicKey;
    }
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
