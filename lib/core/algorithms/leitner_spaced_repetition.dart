/// محرك التكرار المتباعد (مبني على نظام Leitner المطور والمبسط من SM-2)
class LeitnerSpacedRepetition {
  /// الفواصل الزمنية بالصناديق (بالأيام)
  static const List<int> boxIntervalDays = [1, 3, 7, 14, 30, 60];

  /// حساب التحديث للبطاقة بعد استجابة المتعلم
  /// [isSuccess] هل أجاب المتعلم بنجاح وبدون مساعدة
  /// [currentBox] رقم الصندوق الحالي (1 إلى 6)
  /// [currentEaseFactor] معامل السهولة (يبدأ عادة من 2.5)
  /// [consecutiveSuccess] عدد مرات النجاح المتتالية
  /// [failureCount] عدد مرات الإخفاق الكلي
  static LeitnerUpdateResult calculateNextReview({
    required bool isSuccess,
    required int currentBox,
    required double currentEaseFactor,
    required int consecutiveSuccess,
    required int failureCount,
    required DateTime lastReviewDate,
  }) {
    int nextBox;
    int nextConsecutiveSuccess;
    int nextFailureCount = failureCount;
    double nextEaseFactor = currentEaseFactor;
    int intervalDays;

    if (isSuccess) {
      nextConsecutiveSuccess = consecutiveSuccess + 1;
      // الارتقاء في الصناديق حتى الصندوق الأخير (6)
      nextBox = (currentBox + 1).clamp(1, boxIntervalDays.length);
      // تحسين معامل السهولة تدريجياً
      nextEaseFactor = (currentEaseFactor + 0.1).clamp(1.3, 3.0);
      intervalDays = boxIntervalDays[nextBox - 1];
    } else {
      nextConsecutiveSuccess = 0;
      nextFailureCount = failureCount + 1;
      // عند الخطأ: العودة إلى الصندوق الأول لضمان التثبيت في سياق مختلف
      nextBox = 1;
      // تقليل معامل السهولة
      nextEaseFactor = (currentEaseFactor - 0.2).clamp(1.3, 3.0);
      intervalDays = 1; // مراجعة غداً
    }

    final nextReviewDate = lastReviewDate.add(Duration(days: intervalDays));

    return LeitnerUpdateResult(
      nextBox: nextBox,
      intervalDays: intervalDays,
      easeFactor: nextEaseFactor,
      consecutiveSuccess: nextConsecutiveSuccess,
      failureCount: nextFailureCount,
      nextReviewDate: nextReviewDate,
      shouldPresentInDifferentContext: !isSuccess,
    );
  }
}

class LeitnerUpdateResult {
  final int nextBox;
  final int intervalDays;
  final double easeFactor;
  final int consecutiveSuccess;
  final int failureCount;
  final DateTime nextReviewDate;
  final bool shouldPresentInDifferentContext;

  const LeitnerUpdateResult({
    required this.nextBox,
    required this.intervalDays,
    required this.easeFactor,
    required this.consecutiveSuccess,
    required this.failureCount,
    required this.nextReviewDate,
    required this.shouldPresentInDifferentContext,
  });
}
