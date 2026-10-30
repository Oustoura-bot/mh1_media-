import '../enums/cefr_level.dart';
import '../../domain/models/user_models.dart';
import '../../domain/models/progress_models.dart';

/// توزيع وقت الدرس اليومي بالدقائق
class LessonTimeDistribution {
  final int totalDailyMinutes;
  final int spacedReviewMinutes;
  final int vocabularyMinutes;
  final int grammarMinutes;
  final int listeningMinutes;
  final int readingMinutes;
  final int writingSpeakingMinutes;
  final bool isCompactMode; // مفعل إذا كان الوقت أقل من 10 دقائق

  const LessonTimeDistribution({
    required this.totalDailyMinutes,
    required this.spacedReviewMinutes,
    required this.vocabularyMinutes,
    required this.grammarMinutes,
    required this.listeningMinutes,
    required this.readingMinutes,
    required this.writingSpeakingMinutes,
    required this.isCompactMode,
  });

  Map<String, int> toMap() => {
        'total': totalDailyMinutes,
        'spaced_review': spacedReviewMinutes,
        'vocabulary': vocabularyMinutes,
        'grammar': grammarMinutes,
        'listening': listeningMinutes,
        'reading': readingMinutes,
        'writing_speaking': writingSpeakingMinutes,
      };
}

/// نتيجة التحديث الأسبوعي للخطة (كل 7 أيام)
class WeeklyRecalculationResult {
  final CefrLevel conservativeLevel;
  final CefrLevel optimisticLevel;
  final CefrLevel targetLevel;
  final double commitmentIndex; // من 0.0 إلى 1.0
  final int completedDaysInCycle;
  final String explanationReasonAr;
  final bool recommendedPaceAdjustment;

  const WeeklyRecalculationResult({
    required this.conservativeLevel,
    required this.optimisticLevel,
    required this.targetLevel,
    required this.commitmentIndex,
    required this.completedDaysInCycle,
    required this.explanationReasonAr,
    required this.recommendedPaceAdjustment,
  });
}

/// خوارزمية الخطة الزمنية وتحديث التوقعات كل 7 أيام
class StudyPlanningEngine {
  /// 1. حساب إجمالي الدقائق والساعات المتاحة
  static int calculateTotalMinutes(int totalDays, int dailyMinutes) {
    return totalDays * dailyMinutes;
  }

  static double calculateTotalHours(int totalDays, int dailyMinutes) {
    return (totalDays * dailyMinutes) / 60.0;
  }

  /// 2. توزيع وقت الدرس اليومي وفق النسب المحددة:
  /// - 20% مراجعة متباعدة
  /// - 20% مفردات وعبارات بسياق الهواية
  /// - 20% قواعد داخل جمل
  /// - 15% استماع
  /// - 15% قراءة
  /// - 10% كتابة أو تحدث
  /// إذا كان الوقت أقل من 10 دقائق: تقليص الأنشطة مع الحفاظ على المراجعة والاستماع
  static LessonTimeDistribution calculateDistribution(int dailyMinutes) {
    if (dailyMinutes < 10) {
      // وضع مصغر للأوقات القصيرة (5 إلى 9 دقائق): حماية المراجعة والاستماع
      final review = (dailyMinutes * 0.40).round().clamp(2, dailyMinutes);
      final listening = (dailyMinutes * 0.35).round().clamp(1, dailyMinutes);
      final vocab = (dailyMinutes - review - listening).clamp(1, dailyMinutes);

      return LessonTimeDistribution(
        totalDailyMinutes: dailyMinutes,
        spacedReviewMinutes: review,
        vocabularyMinutes: vocab,
        grammarMinutes: 0,
        listeningMinutes: listening,
        readingMinutes: 0,
        writingSpeakingMinutes: 0,
        isCompactMode: true,
      );
    }

    // التوزيع القياسي المتوازن (10 إلى 60 دقيقة)
    final review = (dailyMinutes * 0.20).round();
    final vocab = (dailyMinutes * 0.20).round();
    final grammar = (dailyMinutes * 0.20).round();
    final listening = (dailyMinutes * 0.15).round();
    final reading = (dailyMinutes * 0.15).round();
    // المتبقي يخصص للكتابة والتحدث (تقريباً 10%)
    final allocated = review + vocab + grammar + listening + reading;
    final writingSpeaking = (dailyMinutes - allocated).clamp(1, dailyMinutes);

    return LessonTimeDistribution(
      totalDailyMinutes: dailyMinutes,
      spacedReviewMinutes: review,
      vocabularyMinutes: vocab,
      grammarMinutes: grammar,
      listeningMinutes: listening,
      readingMinutes: reading,
      writingSpeakingMinutes: writingSpeaking,
      isCompactMode: false,
    );
  }

  /// 3. التحديث الأسبوعي للتوقع كل 7 أيام (Weekly Recalculation Engine)
  /// يعتمد على:
  /// - عدد الدروس المكتملة في الـ 7 أيام الماضية
  /// - نسبة مراجعة بطاقات لايتنر المستحقة
  /// - معدل الاختبار الأسبوعي التراكمي
  /// لا يغير المستوى بشكل مفاجئ، ويقدم تفسيراً عربياً لطيفاً
  static WeeklyRecalculationResult recalculateWeeklyProjection({
    required StudyPlan currentPlan,
    required CefrLevel currentLevel,
    required int completedLessonsInPast7Days, // المتوقع 7
    required double reviewCompletionRate,     // 0.0 إلى 1.0
    required double weeklyQuizScorePercentage,// 0.0 إلى 100.0
    required int daysRemaining,
  }) {
    // حساب مؤشر الالتزام التراكمي الموزون (Commitment Index)
    final lessonsRate = (completedLessonsInPast7Days / 7.0).clamp(0.0, 1.2);
    final quizRate = (weeklyQuizScorePercentage / 100.0).clamp(0.0, 1.0);

    // الأوزان: 40% دروس مكتملة + 35% مراجعة متباعدة + 25% نتيجة الاختبار الأسبوعي
    final commitmentIndex = (lessonsRate * 0.40) + (reviewCompletionRate * 0.35) + (quizRate * 0.25);

    final remainingHours = (daysRemaining * currentPlan.dailyMinutes) / 60.0;
    final effectiveRemainingHours = remainingHours * commitmentIndex;

    // توقع محافظ ومتقدم ناعم بدون قفزات مفاجئة
    CefrLevel updatedConservative;
    CefrLevel updatedOptimistic;
    String reasonAr;
    bool recommendedAdjustment = false;

    if (commitmentIndex >= 0.85) {
      // التزام عالي ومثالي
      updatedConservative = _softStepLevel(currentLevel, effectiveRemainingHours * 0.85);
      updatedOptimistic = _softStepLevel(currentLevel, effectiveRemainingHours * 1.25);
      reasonAr = 'أداء رائع في الأسبوع الماضي! التزامك بنسبة ${(commitmentIndex * 100).toInt()}% '
          'مع إكمال $completedLessonsInPast7Days دروس وتثبيت المراجعات المتباعدة بانتظام. '
          'ارتفعت موثوقية وصولك للمستوى المتوقع بثبات أكبر.';
    } else if (commitmentIndex >= 0.60) {
      // وتيرة متوسطة مستقرة
      updatedConservative = _softStepLevel(currentLevel, effectiveRemainingHours * 0.70);
      updatedOptimistic = _softStepLevel(currentLevel, effectiveRemainingHours * 1.05);
      reasonAr = 'وتيرة جيدة ومستمرة. حققت التزاماً بنسبة ${(commitmentIndex * 100).toInt()}% خلال الأيام السبعة الماضية. '
          'توقعات الخطة مستقرة ومتوافقة مع هدفك دون الحاجة لأي تعديل.';
    } else {
      // انشغال أو تأخر بعض الأيام: خطة عودة لطيفة بدون عقاب ولا هبوط حاد
      updatedConservative = currentLevel; // الحفاظ على المستوى دون هبوط محبط
      updatedOptimistic = _softStepLevel(currentLevel, effectiveRemainingHours * 0.90);
      recommendedAdjustment = true;
      reasonAr = 'لاحظنا انشغالك في بعض أيام الأسبوع الماضي (${completedLessonsInPast7Days} من أصل 7 دروس). '
          'لا تقلق! حافظنا على مستواك الحالي وسنركز هذا الأسبوع على جلسات مراجعة خفيفة لترسيخ المفردات بأريحية تامة.';
    }

    return WeeklyRecalculationResult(
      conservativeLevel: updatedConservative,
      optimisticLevel: updatedOptimistic,
      targetLevel: currentPlan.targetCefr,
      commitmentIndex: commitmentIndex,
      completedDaysInCycle: completedLessonsInPast7Days,
      explanationReasonAr: reasonAr,
      recommendedPaceAdjustment: recommendedAdjustment,
    );
  }

  static CefrLevel _softStepLevel(CefrLevel base, double effectiveHours) {
    if (effectiveHours >= 120) {
      final idx = (base.orderIndex + 2).clamp(0, CefrLevel.values.length - 1);
      return CefrLevel.values[idx];
    } else if (effectiveHours >= 45) {
      final idx = (base.orderIndex + 1).clamp(0, CefrLevel.values.length - 1);
      return CefrLevel.values[idx];
    }
    return base;
  }
}
