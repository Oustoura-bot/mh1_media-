/// بطاقة المراجعة المتباعدة (نظام Leitner / SM-2)
class ReviewCard {
  final String id;
  final String userId;
  final String vocabularyItemId;
  final String hobbyId;
  final int boxNumber; // 1 إلى 6
  final int intervalDays;
  final double easeFactor; // يبدأ من 2.5
  final int repetitionCount;
  final int failureCount;
  final DateTime lastReviewedAt;
  final DateTime nextReviewAt;
  final String currentContextEn; // السياق الذي عُرضت فيه آخر مرة

  const ReviewCard({
    required this.id,
    required this.userId,
    required this.vocabularyItemId,
    required this.hobbyId,
    required this.boxNumber,
    required this.intervalDays,
    required this.easeFactor,
    required this.repetitionCount,
    required this.failureCount,
    required this.lastReviewedAt,
    required this.nextReviewAt,
    this.currentContextEn = '',
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'user_id': userId,
      'vocabulary_item_id': vocabularyItemId,
      'hobby_id': hobbyId,
      'box_number': boxNumber,
      'interval_days': intervalDays,
      'ease_factor': easeFactor,
      'repetition_count': repetitionCount,
      'failure_count': failureCount,
      'last_reviewed_at': lastReviewedAt.toIso8601String(),
      'next_review_at': nextReviewAt.toIso8601String(),
      'current_context_en': currentContextEn,
    };
  }

  factory ReviewCard.fromMap(Map<String, dynamic> map) {
    return ReviewCard(
      id: map['id'] as String,
      userId: map['user_id'] as String,
      vocabularyItemId: map['vocabulary_item_id'] as String,
      hobbyId: map['hobby_id'] as String? ?? 'general',
      boxNumber: (map['box_number'] as int?) ?? 1,
      intervalDays: (map['interval_days'] as int?) ?? 1,
      easeFactor: (map['ease_factor'] as num?)?.toDouble() ?? 2.5,
      repetitionCount: (map['repetition_count'] as int?) ?? 0,
      failureCount: (map['failure_count'] as int?) ?? 0,
      lastReviewedAt: DateTime.tryParse(map['last_reviewed_at'] as String? ?? '') ?? DateTime.now(),
      nextReviewAt: DateTime.tryParse(map['next_review_at'] as String? ?? '') ?? DateTime.now(),
      currentContextEn: map['current_context_en'] as String? ?? '',
    );
  }
}

/// التقدم اليومي للمتعلم
class DailyProgress {
  final String id;
  final String userId;
  final String dateYmd; // YYYY-MM-DD
  final int minutesSpent;
  final int lessonsCompletedCount;
  final int wordsReviewedCount;
  final double masteryScoreAvg;
  final bool streakMaintained;

  const DailyProgress({
    required this.id,
    required this.userId,
    required this.dateYmd,
    required this.minutesSpent,
    required this.lessonsCompletedCount,
    required this.wordsReviewedCount,
    required this.masteryScoreAvg,
    required this.streakMaintained,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'user_id': userId,
      'date_ymd': dateYmd,
      'minutes_spent': minutesSpent,
      'lessons_completed_count': lessonsCompletedCount,
      'words_reviewed_count': wordsReviewedCount,
      'mastery_score_avg': masteryScoreAvg,
      'streak_maintained': streakMaintained ? 1 : 0,
    };
  }

  factory DailyProgress.fromMap(Map<String, dynamic> map) {
    return DailyProgress(
      id: map['id'] as String,
      userId: map['user_id'] as String,
      dateYmd: map['date_ymd'] as String,
      minutesSpent: (map['minutes_spent'] as int?) ?? 0,
      lessonsCompletedCount: (map['lessons_completed_count'] as int?) ?? 0,
      wordsReviewedCount: (map['words_reviewed_count'] as int?) ?? 0,
      masteryScoreAvg: (map['mastery_score_avg'] as num?)?.toDouble() ?? 0.0,
      streakMaintained: (map['streak_maintained'] as int? ?? 0) == 1,
    );
  }
}
