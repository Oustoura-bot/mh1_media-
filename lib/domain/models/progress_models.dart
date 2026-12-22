/// حالات التعلم لكل درس (Lesson Learning Status)
enum LessonLearningStatus {
  newLesson('new', 'درس جديد'),
  inProgress('in_progress', 'قيد التعلم'),
  completed('completed', 'مكتمل اليوم'),
  review('review', 'مستحق للمراجعة'),
  mastered('mastered', 'متقن تماماً');

  final String code;
  final String titleAr;

  const LessonLearningStatus(this.code, this.titleAr);

  static LessonLearningStatus fromString(String? val) {
    if (val == null || val.isEmpty) return LessonLearningStatus.newLesson;
    return LessonLearningStatus.values.firstWhere(
      (e) => e.code.toLowerCase() == val.toLowerCase() || e.name.toLowerCase() == val.toLowerCase(),
      orElse: () => LessonLearningStatus.newLesson,
    );
  }
}

/// سجل تقدم الدرس الفردي
class LessonProgress {
  final String id;
  final String userId;
  final String lessonId;
  final int dayNumber;
  final LessonLearningStatus status;
  final double score;
  final int timeSpentSeconds;
  final DateTime? completedAt;
  final DateTime lastStudiedAt;

  const LessonProgress({
    required this.id,
    required this.userId,
    required this.lessonId,
    required this.dayNumber,
    required this.status,
    this.score = 0.0,
    this.timeSpentSeconds = 0,
    this.completedAt,
    required this.lastStudiedAt,
  });

  bool get isDone => status == LessonLearningStatus.completed || status == LessonLearningStatus.mastered;

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'user_id': userId,
      'lesson_id': lessonId,
      'day_number': dayNumber,
      'status': status.code,
      'score': score,
      'time_spent_seconds': timeSpentSeconds,
      'completed_at': completedAt?.toIso8601String(),
      'last_studied_at': lastStudiedAt.toIso8601String(),
    };
  }

  factory LessonProgress.fromMap(Map<String, dynamic> map) {
    return LessonProgress(
      id: map['id'] as String,
      userId: map['user_id'] as String,
      lessonId: map['lesson_id'] as String,
      dayNumber: (map['day_number'] as int?) ?? 1,
      status: LessonLearningStatus.fromString(map['status'] as String?),
      score: (map['score'] as num?)?.toDouble() ?? 0.0,
      timeSpentSeconds: (map['time_spent_seconds'] as int?) ?? 0,
      completedAt: map['completed_at'] != null ? DateTime.tryParse(map['completed_at'] as String) : null,
      lastStudiedAt: DateTime.tryParse(map['last_studied_at'] as String? ?? '') ?? DateTime.now(),
    );
  }

  LessonProgress copyWith({
    LessonLearningStatus? status,
    double? score,
    int? timeSpentSeconds,
    DateTime? completedAt,
    DateTime? lastStudiedAt,
  }) {
    return LessonProgress(
      id: id,
      userId: userId,
      lessonId: lessonId,
      dayNumber: dayNumber,
      status: status ?? this.status,
      score: score ?? this.score,
      timeSpentSeconds: timeSpentSeconds ?? this.timeSpentSeconds,
      completedAt: completedAt ?? this.completedAt,
      lastStudiedAt: lastStudiedAt ?? this.lastStudiedAt,
    );
  }
}

/// حالة تقدم المتعلم اليومية والشاملة (UserLearningState)
/// تحسب اليوم الحالي بناءً على الأنشطة المنجزة وتاريخ بدء الخطة
/// وتحافظ على التقدم عند الأيام الفائتة وتتيح وضع الاستدراك (Catch-up)
class UserLearningState {
  final String userId;
  final int currentActiveDay; // اليوم النشط الذي يدرسه المستخدم حالياً (1 إلى totalPlanDays)
  final int totalPlanDays; // 14, 30, 60, 90
  final DateTime planStartDate;
  final int completedDaysCount;
  final List<int> completedDayNumbers;
  final int streakDays;
  final int totalMinutesSpent;
  final int wordsMasteredCount;
  final int wordsInReviewCount;
  final bool todayActivitiesCompleted;
  final DateTime? lastActivityDate;

  const UserLearningState({
    required this.userId,
    required this.currentActiveDay,
    required this.totalPlanDays,
    required this.planStartDate,
    this.completedDaysCount = 0,
    this.completedDayNumbers = const [],
    this.streakDays = 0,
    this.totalMinutesSpent = 0,
    this.wordsMasteredCount = 0,
    this.wordsInReviewCount = 0,
    this.todayActivitiesCompleted = false,
    this.lastActivityDate,
  });

  /// Calendar days, not 24-hour periods, so a clock change cannot skip a day.
  int? daysSinceLastActivity(DateTime now) {
    final last = lastActivityDate?.toLocal();
    if (last == null) return null;
    final local = now.toLocal();
    return DateTime.utc(local.year, local.month, local.day)
        .difference(DateTime.utc(last.year, last.month, last.day))
        .inDays;
  }

  /// Yesterday's streak stays live until the end of today.
  int currentStreakOn(DateTime now) {
    final days = daysSinceLastActivity(now);
    return (days == 0 || days == 1) && streakDays > 0 ? streakDays : 0;
  }

  /// عدد الأيام التقويمية منذ بدء الخطة
  int get calendarDaysPassed {
    final now = DateTime.now();
    final difference = now.difference(DateTime(planStartDate.year, planStartDate.month, planStartDate.day)).inDays;
    return (difference + 1).clamp(1, totalPlanDays);
  }

  /// هل فات المتعلم أيام تقويمية لم ينجز فيها الدرس؟
  bool get hasMissedDays => calendarDaysPassed > currentActiveDay;

  /// كم يوماً فائتاً يحتاج لاستدراك؟
  int get missedDaysCount => (calendarDaysPassed - currentActiveDay).clamp(0, totalPlanDays);

  /// نسبة إنجاز الخطة الإجمالية
  double get overallProgressPercentage =>
      totalPlanDays > 0 ? (completedDaysCount / totalPlanDays).clamp(0.0, 1.0) : 0.0;

  Map<String, dynamic> toMap() {
    return {
      'user_id': userId,
      'current_active_day': currentActiveDay,
      'total_plan_days': totalPlanDays,
      'plan_start_date': planStartDate.toIso8601String(),
      'completed_days_count': completedDaysCount,
      'completed_day_numbers': completedDayNumbers,
      'streak_days': streakDays,
      'total_minutes_spent': totalMinutesSpent,
      'words_mastered_count': wordsMasteredCount,
      'words_in_review_count': wordsInReviewCount,
      'today_activities_completed': todayActivitiesCompleted ? 1 : 0,
      'last_activity_date': lastActivityDate?.toIso8601String(),
    };
  }

  factory UserLearningState.fromMap(Map<String, dynamic> map) {
    final rawDays = map['completed_day_numbers'];
    final parsedDays = rawDays is List
        ? rawDays.map((e) => (e as num).toInt()).toList()
        : <int>[];

    return UserLearningState(
      userId: map['user_id'] as String,
      currentActiveDay: (map['current_active_day'] as int?) ?? 1,
      totalPlanDays: (map['total_plan_days'] as int?) ?? 60,
      planStartDate: DateTime.tryParse(map['plan_start_date'] as String? ?? '') ?? DateTime.now(),
      completedDaysCount: (map['completed_days_count'] as int?) ?? 0,
      completedDayNumbers: parsedDays,
      streakDays: (map['streak_days'] as int?) ?? 0,
      totalMinutesSpent: (map['total_minutes_spent'] as int?) ?? 0,
      wordsMasteredCount: (map['words_mastered_count'] as int?) ?? 0,
      wordsInReviewCount: (map['words_in_review_count'] as int?) ?? 0,
      todayActivitiesCompleted: (map['today_activities_completed'] as int? ?? 0) == 1,
      lastActivityDate: map['last_activity_date'] != null
          ? DateTime.tryParse(map['last_activity_date'] as String)
          : null,
    );
  }

  UserLearningState copyWith({
    int? currentActiveDay,
    int? totalPlanDays,
    DateTime? planStartDate,
    int? completedDaysCount,
    List<int>? completedDayNumbers,
    int? streakDays,
    int? totalMinutesSpent,
    int? wordsMasteredCount,
    int? wordsInReviewCount,
    bool? todayActivitiesCompleted,
    DateTime? lastActivityDate,
  }) {
    return UserLearningState(
      userId: userId,
      currentActiveDay: currentActiveDay ?? this.currentActiveDay,
      totalPlanDays: totalPlanDays ?? this.totalPlanDays,
      planStartDate: planStartDate ?? this.planStartDate,
      completedDaysCount: completedDaysCount ?? this.completedDaysCount,
      completedDayNumbers: completedDayNumbers ?? this.completedDayNumbers,
      streakDays: streakDays ?? this.streakDays,
      totalMinutesSpent: totalMinutesSpent ?? this.totalMinutesSpent,
      wordsMasteredCount: wordsMasteredCount ?? this.wordsMasteredCount,
      wordsInReviewCount: wordsInReviewCount ?? this.wordsInReviewCount,
      todayActivitiesCompleted: todayActivitiesCompleted ?? this.todayActivitiesCompleted,
      lastActivityDate: lastActivityDate ?? this.lastActivityDate,
    );
  }
}

/// بطاقة المراجعة المتباعدة (نظام Leitner / SM-2)
class ReviewCard {
  final String id;
  final String userId;
  final String vocabularyItemId;
  final String hobbyId;
  final int boxNumber; // 1 إلى 5 صناديق
  final int intervalDays;
  final double easeFactor; // يبدأ من 2.5
  final int repetitionCount;
  final int failureCount;
  final DateTime lastReviewedAt;
  final DateTime nextReviewAt;
  final String currentContextEn; // السياق الذي عُرضت فيه آخر مرة (definition, cloze, dialogue, pronunciation)
  final String masteryStateCode; // recognizes, usesWithHelp, writtenMastery, transferMastery, spokenApproximate

  /// السياقات اللي تجربت فيها الكلمة (definition, cloze, dialogue, pronunciation).
  /// بلا هادي المحرك كان كيعاود يعطي نفس السياقين، وحالة transferMastery
  /// (اللي كتطلب 3 سياقات) كانت مستحيلة.
  final List<String> testedContexts;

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
    this.masteryStateCode = 'not_started',
    this.testedContexts = const <String>[],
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
      'mastery_state_code': masteryStateCode,
      'tested_contexts': testedContexts,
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
      masteryStateCode: map['mastery_state_code'] as String? ?? 'not_started',
      // البطاقات القديمة ما عندهاش هاد الحقل: كتبدا بخاوي وما كتخسرش.
      testedContexts: (map['tested_contexts'] as List<dynamic>?)
              ?.map((value) => value.toString())
              .toList(growable: false) ??
          const <String>[],
    );
  }

  int get currentBox => boxNumber;
  String get cardType => hobbyId;
  DateTime get lastReviewDate => lastReviewedAt;
  DateTime get nextReviewDate => nextReviewAt;
  int get consecutiveSuccess => repetitionCount;
  String get lessonId => vocabularyItemId;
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
