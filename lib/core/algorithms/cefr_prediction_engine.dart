import '../enums/cefr_level.dart';

/// نتيجة التوقع الزمني لمستوى CEFR
class CefrPredictionResult {
  final CefrLevel conservativeLevel;
  final CefrLevel optimisticLevel;
  final CefrLevel targetLevel;
  final int totalMinutes;
  final double totalHours;
  final bool isTargetRealistic;
  final String gentleExplanationAr;
  final CefrLevel suggestedMilestone;
  final Map<String, int> lessonTimeDistributionMinutes;

  const CefrPredictionResult({
    required this.conservativeLevel,
    required this.optimisticLevel,
    required this.targetLevel,
    required this.totalMinutes,
    required this.totalHours,
    required this.isTargetRealistic,
    required this.gentleExplanationAr,
    required this.suggestedMilestone,
    required this.lessonTimeDistributionMinutes,
  });
}

/// محرك التوقع الواقعي لمستوى CEFR وخطة الوقت
class CefrPredictionEngine {
  /// حساب التوقع الواقعي وفق إطار CEFR وساعات الدراسة المتاحة
  static CefrPredictionResult calculatePrediction({
    required CefrLevel currentLevel,
    required CefrLevel targetLevel,
    required int days, // 14, 30, 60, 90
    required int dailyMinutes, // 5, 10, 15, 20, 30, 45, 60
    double historicalCommitmentRate = 1.0, // 0.0 إلى 1.0
  }) {
    final totalMinutes = days * dailyMinutes;
    final totalHours = totalMinutes / 60.0;
    final effectiveHours = totalHours * historicalCommitmentRate;

    // وفقاً للمراجع الدولية (Cambridge English / ALTE):
    // الانتقال من Pre-A1 إلى A1 يحتاج تقريباً 80-100 ساعة موجهة
    // من A1 إلى A2 يحتاج تقريباً 100-120 ساعة إضافية (إجمالي ~200)
    // من A2 إلى B1 يحتاج تقريباً 150-180 ساعة إضافية (إجمالي ~360)
    // من B1 إلى B2 يحتاج تقريباً 180-220 ساعة إضافية (إجمالي ~560)

    // حساب التقدم المحتمل بالساعات الفعالة:
    final conservativeAddedHours = effectiveHours * 0.70; // وتيرة تعلم محافِظة
    final optimisticAddedHours = effectiveHours * 1.15;   // وتيرة عالية الالتزام والممارسة

    final conservativeLevel = _projectLevelFromHours(currentLevel, conservativeAddedHours);
    final optimisticLevel = _projectLevelFromHours(currentLevel, optimisticAddedHours);

    // التحقق من واقعية الهدف (خصوصاً مبتدئ يريد B2 في 60 يوماً)
    final hoursNeededForTarget = currentLevel.hoursToNextLevel(targetLevel);
    final bool isTargetRealistic = effectiveHours >= (hoursNeededForTarget * 0.85);

    String explanation;
    CefrLevel suggestedMilestone;

    if (currentLevel.orderIndex <= CefrLevel.a1.orderIndex && targetLevel.orderIndex >= CefrLevel.b2.orderIndex) {
      suggestedMilestone = (currentLevel == CefrLevel.preA1) ? CefrLevel.a1 : CefrLevel.a2;
      explanation = 'مرحباً بك! الوصول إلى مستوى B2 خلال هذه المدة غير متوقع؛ يتطلب B2 الحقيقي ما بين 400 إلى 600 ساعة تدريب وتفاعل لغوي. '
          'خلال خطتك الحالية ($days يوماً بمعدل $dailyMinutes دقيقة يومياً = ${(totalHours).toStringAsFixed(1)} ساعة إجمالية)، '
          'الهدف الواقعي والصلب هو إتقان مستوى (${suggestedMilestone.code} - ${suggestedMilestone.titleAr}) بكل ثقة، '
          'وهو إنجاز ممتاز يؤسس لانطلاقة أسرع نحو المراحل المتقدمة دون إحباط.';
    } else if (!isTargetRealistic) {
      suggestedMilestone = optimisticLevel;
      explanation = 'هدفك المستهدف (${targetLevel.code}) طموح ورائع! مع وتيرة $dailyMinutes دقيقة يومياً، '
          'المستوى المتوقع هو (${conservativeLevel.code})، ومع أقصى التزام يمكنك ملامسة (${optimisticLevel.code}). '
          'نقترح جعل (${suggestedMilestone.code}) محطتك الأولى للاحتفال بإتقانها.';
    } else {
      suggestedMilestone = targetLevel;
      explanation = 'هدفك المستهدف (${targetLevel.code}) متناسق مع وقتك ومستواك الحالي. بالالتزام اليومي المنتظم '
          'ستحقق تقدماً متيناً يضمن لك التحدث والفهم بأريحية.';
    }

    final distribution = calculateLessonTimeDistribution(dailyMinutes);

    return CefrPredictionResult(
      conservativeLevel: conservativeLevel,
      optimisticLevel: optimisticLevel,
      targetLevel: targetLevel,
      totalMinutes: totalMinutes,
      totalHours: totalHours,
      isTargetRealistic: isTargetRealistic,
      gentleExplanationAr: explanation,
      suggestedMilestone: suggestedMilestone,
      lessonTimeDistributionMinutes: distribution,
    );
  }

  /// توزيع وقت الدرس اليومي
  static Map<String, int> calculateLessonTimeDistribution(int dailyMinutes) {
    if (dailyMinutes < 10) {
      // أقل من 10 دقائق: تقليص الأنشطة مع الحفاظ على المراجعة والاستماع
      final review = (dailyMinutes * 0.40).round().clamp(2, dailyMinutes);
      final listening = (dailyMinutes * 0.35).round().clamp(1, dailyMinutes);
      final vocab = dailyMinutes - review - listening;
      return {
        'spaced_review': review,
        'listening': listening,
        'vocabulary': vocab > 0 ? vocab : 1,
        'grammar': 0,
        'reading': 0,
        'writing_speaking': 0,
      };
    }

    // التوزيع القياسي:
    // 20% مراجعة متباعدة
    // 20% مفردات وعبارات بسياق الهواية
    // 20% قواعد داخل جمل
    // 15% استماع
    // 15% قراءة
    // 10% كتابة أو تحدث
    final review = (dailyMinutes * 0.20).round();
    final vocab = (dailyMinutes * 0.20).round();
    final grammar = (dailyMinutes * 0.20).round();
    final listening = (dailyMinutes * 0.15).round();
    final reading = (dailyMinutes * 0.15).round();
    final writingSpeaking = dailyMinutes - (review + vocab + grammar + listening + reading);

    return {
      'spaced_review': review,
      'vocabulary': vocab,
      'grammar': grammar,
      'listening': listening,
      'reading': reading,
      'writing_speaking': writingSpeaking > 0 ? writingSpeaking : 1,
    };
  }

  static CefrLevel _projectLevelFromHours(CefrLevel current, double addedHours) {
    if (addedHours < 25) {
      return current;
    } else if (addedHours < 70) {
      return _nextLevel(current, 1);
    } else if (addedHours < 140) {
      return _nextLevel(current, 2);
    } else {
      return _nextLevel(current, 3);
    }
  }

  static CefrLevel _nextLevel(CefrLevel current, int steps) {
    final newIndex = (current.orderIndex + steps).clamp(0, CefrLevel.values.length - 1);
    return CefrLevel.values[newIndex];
  }
}
