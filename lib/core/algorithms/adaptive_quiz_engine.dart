import '../enums/cefr_level.dart';
import '../enums/skill_type.dart';
import '../../domain/models/assessment_models.dart';

/// حالة جلسة الاختبار التكيفي
class AdaptiveQuizState {
  final List<QuizQuestion> allQuestionPool;
  final List<QuizQuestion> answeredQuestions;
  final Map<String, int> selectedAnswers; // questionId -> selectedIndex
  final QuizQuestion currentQuestion;
  final CefrLevel currentEstimatedLevel;
  final int consecutiveCorrect;
  final int consecutiveIncorrect;
  final bool isCompleted;
  final int maxQuestionsLimit;

  const AdaptiveQuizState({
    required this.allQuestionPool,
    required this.answeredQuestions,
    required this.selectedAnswers,
    required this.currentQuestion,
    this.currentEstimatedLevel = CefrLevel.a1,
    this.consecutiveCorrect = 0,
    this.consecutiveIncorrect = 0,
    this.isCompleted = false,
    this.maxQuestionsLimit = 15, // إيقاف ذكي بعد 15 سؤالاً لمنع الإجهاد
  });
}

/// محرك الاختبار التكيفي (Adaptive Quiz Engine)
/// ينتقل تلقائياً لأسئلة أصعب عند الإجابة الصحيحة أو أسهل عند الخطأ
class AdaptiveQuizEngine {
  /// اختيار أول سؤال ارتكازي (Anchor Question) بمستوى A1
  static QuizQuestion getInitialAnchorQuestion(List<QuizQuestion> pool) {
    return pool.firstWhere(
      (q) => q.isAdaptiveAnchor || q.cefrLevel == CefrLevel.a1,
      orElse: () => pool.first,
    );
  }

  /// تحديد السؤال التالي بناءً على أداء المستخدم التكيفي
  static QuizQuestion? selectNextAdaptiveQuestion({
    required List<QuizQuestion> pool,
    required List<QuizQuestion> answeredQuestions,
    required QuizQuestion lastQuestion,
    required bool wasCorrect,
    required CefrLevel currentLevelEstimate,
  }) {
    // استبعاد الأسئلة المجاب عنها سابقاً
    final answeredIds = answeredQuestions.map((q) => q.id).toSet();
    final remainingPool = pool.where((q) => !answeredIds.contains(q.id)).toList();

    if (remainingPool.isEmpty) return null;

    // تحديد المستوى المستهدف للسؤال التالي:
    // نعتمد مباشرة على التقدير الحالي المحسوب في جلسة الاختبار دون مضاعفة الخطوات
    final targetNextLevel = currentLevelEstimate;

    // تنويع المهارات: محاولة اختيار مهارة مختلفة عن السؤال السابق
    final nextSkillCandidates = remainingPool.where((q) => q.skillType != lastQuestion.skillType).toList();
    final effectivePool = nextSkillCandidates.isNotEmpty ? nextSkillCandidates : remainingPool;

    // البحث عن سؤال يطابق المستوى المستهدف
    final matchedByLevel = effectivePool.where((q) => q.cefrLevel == targetNextLevel).toList();
    if (matchedByLevel.isNotEmpty) {
      return matchedByLevel.first;
    }

    // إذا لم يتوفر سؤال بالمستوى الدقيق، نختار السؤال الأقرب فعلياً في سلم CEFR
    final sortedByDistance = List<QuizQuestion>.from(effectivePool);
    sortedByDistance.sort((a, b) {
      final distA = (a.cefrLevel.orderIndex - targetNextLevel.orderIndex).abs();
      final distB = (b.cefrLevel.orderIndex - targetNextLevel.orderIndex).abs();
      return distA.compareTo(distB);
    });

    return sortedByDistance.first;
  }

  /// حساب درجات المهارات الست المنفصلة
  static List<SkillScore> calculateIndividualSkillScores({
    required String attemptId,
    required List<QuizQuestion> answeredQuestions,
    required Map<String, int> userAnswers,
  }) {
    final Map<SkillType, List<bool>> skillPerformance = {
      SkillType.vocabulary: [],
      SkillType.grammar: [],
      SkillType.reading: [],
      SkillType.listening: [],
    };

    for (final q in answeredQuestions) {
      final userChoice = userAnswers[q.id];
      final isCorrect = userChoice != null && userChoice == q.correctOptionIndex;
      if (skillPerformance.containsKey(q.skillType)) {
        skillPerformance[q.skillType]!.add(isCorrect);
      }
    }

    final List<SkillScore> results = [];

    // تقييم المهارات المقاسة موضوعياً
    for (final entry in skillPerformance.entries) {
      final skill = entry.key;
      final resultsList = entry.value;

      if (resultsList.isEmpty) {
        results.add(SkillScore(
          id: 'sc_${skill.code}_$attemptId',
          attemptId: attemptId,
          skillType: skill,
          scorePercentage: 0.0,
          cefrEstimate: null,
          isMeasured: false,
          notesAr: 'غير مقاس في هذه الجلسة التكيفية',
        ));
        continue;
      }

      final sampleCount = resultsList.length;
      final correctCount = resultsList.where((b) => b).length;
      final percentage = (correctCount / sampleCount) * 100.0;
      final cefr = _estimateCefrFromPercentage(percentage);

      final String note;
      if (sampleCount < 3) {
        note = 'عينة أولية محدودة ($sampleCount أسئلة) - تقدير إرشادي مرن';
      } else {
        note = 'تم التقييم عبر أسئلة سياقية تكيفية ($sampleCount أسئلة)';
      }

      results.add(SkillScore(
        id: 'sc_${skill.code}_$attemptId',
        attemptId: attemptId,
        skillType: skill,
        scorePercentage: percentage,
        cefrEstimate: cefr,
        isMeasured: true,
        notesAr: note,
      ));
    }

    // إضافة الكتابة والتحدث بصفة «غير مقاس» صراحة كما طلبت التعليمات
    results.add(SkillScore(
      id: 'sc_writing_$attemptId',
      attemptId: attemptId,
      skillType: SkillType.writing,
      scorePercentage: 0.0,
      cefrEstimate: null,
      isMeasured: false,
      notesAr: 'غير مقاس في الاختبار الموضوعي دون اتصال',
    ));

    results.add(SkillScore(
      id: 'sc_speaking_$attemptId',
      attemptId: attemptId,
      skillType: SkillType.speaking,
      scorePercentage: 0.0,
      cefrEstimate: null,
      isMeasured: false,
      notesAr: 'غير مقاس في الاختبار الموضوعي دون اتصال',
    ));

    return results;
  }

  static CefrLevel _stepUpLevel(CefrLevel current) {
    switch (current) {
      case CefrLevel.preA1:
        return CefrLevel.a1;
      case CefrLevel.a1:
        return CefrLevel.a2;
      case CefrLevel.a2:
        return CefrLevel.b1;
      case CefrLevel.b1:
      case CefrLevel.b2:
      case CefrLevel.c1:
      case CefrLevel.c2:
        return CefrLevel.b2;
    }
  }

  static CefrLevel _stepDownLevel(CefrLevel current) {
    switch (current) {
      case CefrLevel.preA1:
      case CefrLevel.a1:
        return CefrLevel.preA1;
      case CefrLevel.a2:
        return CefrLevel.a1;
      case CefrLevel.b1:
        return CefrLevel.a2;
      case CefrLevel.b2:
      case CefrLevel.c1:
      case CefrLevel.c2:
        return CefrLevel.b1;
    }
  }

  static CefrLevel _estimateCefrFromPercentage(double percentage) {
    if (percentage >= 85) return CefrLevel.b2;
    if (percentage >= 65) return CefrLevel.b1;
    if (percentage >= 45) return CefrLevel.a2;
    if (percentage >= 25) return CefrLevel.a1;
    return CefrLevel.preA1;
  }
}
