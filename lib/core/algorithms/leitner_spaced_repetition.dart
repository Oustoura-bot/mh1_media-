import '../enums/mastery_status.dart';

/// محرك التكرار المتباعد (Leitner 5-Box & SM-2 Hybrid Engine)
/// يدعم:
/// 1. 5 صناديق تكرار: Box 1 (يومي)، Box 2 (3 أيام)، Box 3 (7 أيام)، Box 4 (14 يوماً)، Box 5 (30 يوماً).
/// 2. ترقية الصناديق (Promotion) وخفض الصناديق (Demotion).
/// 3. الحالات الست للإتقان (6 Mastery States).
/// 4. تتبع وتدوير السياقات (Context Tracking: definition, cloze, dialogue, pronunciation).
/// 5. سقف المراجعة اليومي (Daily Review Cap) لمنع الإجهاد المعرفي.
class LeitnerSpacedRepetition {
  /// الفواصل الزمنية بالصناديق الخمسة (بالأيام)
  static const List<int> boxIntervalDays = [1, 3, 7, 14, 30];

  /// السياقات الأربعة المتاحة لتقييم الكلمة
  static const List<String> availableContexts = [
    'definition',     // مطابقة المعنى
    'cloze',          // إكمال الفراغ في جملة
    'dialogue',       // الاستخدام داخل سياق حوار واقعي
    'pronunciation',  // الاستماع والإنتاج الصوتي
  ];

  /// الحد الأقصى الافتراضي لبطاقات المراجعة اليومية
  static const int defaultDailyReviewCap = 20;

  /// حساب التحديث للبطاقة بعد استجابة المتعلم
  static LeitnerUpdateResult calculateNextReview({
    required bool isSuccess,
    required int currentBox,
    required double currentEaseFactor,
    required int consecutiveSuccess,
    required int failureCount,
    required DateTime lastReviewDate,
    String? currentContext,
    List<String> testedContexts = const [],
    MasteryStatus currentMasteryStatus = MasteryStatus.notStarted,
    bool softDemotion = false, // خفض بصندوق واحد بدلاً من الصندوق 1
  }) {
    int nextBox;
    int nextConsecutiveSuccess;
    int nextFailureCount = failureCount;
    double nextEaseFactor = currentEaseFactor;
    int intervalDays;

    if (isSuccess) {
      nextConsecutiveSuccess = consecutiveSuccess + 1;
      // ترقية الصندوق حتى الصندوق الخامس الأقصى
      nextBox = (currentBox + 1).clamp(1, 5);
      nextEaseFactor = (currentEaseFactor + 0.1).clamp(1.3, 3.0);
      intervalDays = boxIntervalDays[nextBox - 1];
    } else {
      nextConsecutiveSuccess = 0;
      nextFailureCount = failureCount + 1;
      // خفض الصندوق: عند التخفيض اللين نهبط صندوقاً واحداً، أو نعود للصندوق 1
      nextBox = softDemotion ? (currentBox - 1).clamp(1, 5) : 1;
      nextEaseFactor = (currentEaseFactor - 0.2).clamp(1.3, 3.0);
      intervalDays = 1; // مراجعة غداً
    }

    final nextReviewDate = lastReviewDate.add(Duration(days: intervalDays));

    // تحديد السياق القادم (اختيار سياق لم يتم اختباره مؤخراً)
    final updatedTestedContexts = List<String>.from(testedContexts);
    if (currentContext != null && !updatedTestedContexts.contains(currentContext)) {
      updatedTestedContexts.add(currentContext);
    }

    String nextContext = availableContexts.first;
    for (final ctx in availableContexts) {
      if (!updatedTestedContexts.contains(ctx)) {
        nextContext = ctx;
        break;
      }
    }
    // إذا اختبرت في جميع السياقات، نعيد التدوير
    if (updatedTestedContexts.length >= availableContexts.length) {
      final nextIdx = (availableContexts.indexOf(currentContext ?? '') + 1) % availableContexts.length;
      nextContext = availableContexts[nextIdx];
    }

    // حساب حالة الإتقان من الحالات الست
    final nextMastery = _calculateNextMasteryStatus(
      currentStatus: currentMasteryStatus,
      isSuccess: isSuccess,
      nextBox: nextBox,
      distinctContextsCount: updatedTestedContexts.length,
    );

    return LeitnerUpdateResult(
      nextBox: nextBox,
      intervalDays: intervalDays,
      easeFactor: nextEaseFactor,
      consecutiveSuccess: nextConsecutiveSuccess,
      failureCount: nextFailureCount,
      nextReviewDate: nextReviewDate,
      nextContext: nextContext,
      testedContexts: updatedTestedContexts,
      masteryStatus: nextMastery,
      shouldPresentInDifferentContext: !isSuccess || updatedTestedContexts.length < availableContexts.length,
    );
  }

  /// حساب التطور عبر حالات الإتقان الست
  static MasteryStatus _calculateNextMasteryStatus({
    required MasteryStatus currentStatus,
    required bool isSuccess,
    required int nextBox,
    required int distinctContextsCount,
  }) {
    if (!isSuccess) {
      // عند الإخفاق، تعود الحالة إلى درجة المساعدة
      return MasteryStatus.usesWithHelp;
    }

    if (nextBox >= 5 && distinctContextsCount >= 3) {
      return MasteryStatus.transferMastery; // نقل الأثر وسياقات متعددة
    } else if (nextBox >= 4) {
      return MasteryStatus.writtenMastery; // إتقان كتابي
    } else if (nextBox >= 3) {
      return MasteryStatus.usesWithHelp;
    } else if (nextBox >= 2) {
      return MasteryStatus.recognizes; // يتعرف على الكلمة
    } else {
      return MasteryStatus.recognizes;
    }
  }

  /// تطبيق سقف المراجعة اليومي لفرز وترتيب أولويات البطاقات
  static List<T> applyDailyCap<T>({
    required List<T> dueCards,
    int cap = defaultDailyReviewCap,
  }) {
    if (dueCards.length <= cap) {
      return dueCards;
    }
    // اختيار أكثر البطاقات أولوية حتى الحد الأقصى
    return dueCards.take(cap).toList();
  }
}

class LeitnerUpdateResult {
  final int nextBox;
  final int intervalDays;
  final double easeFactor;
  final int consecutiveSuccess;
  final int failureCount;
  final DateTime nextReviewDate;
  final String nextContext;
  final List<String> testedContexts;
  final MasteryStatus masteryStatus;
  final bool shouldPresentInDifferentContext;

  const LeitnerUpdateResult({
    required this.nextBox,
    required this.intervalDays,
    required this.easeFactor,
    required this.consecutiveSuccess,
    required this.failureCount,
    required this.nextReviewDate,
    required this.nextContext,
    required this.testedContexts,
    required this.masteryStatus,
    required this.shouldPresentInDifferentContext,
  });
}
