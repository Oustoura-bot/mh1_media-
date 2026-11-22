import '../../core/enums/cefr_level.dart';
import '../../core/enums/learning_goal_type.dart';

/// الملف الشخصي للمتعلم
class UserProfile {
  final String id;
  final String displayName;
  final CefrLevel currentCefr;
  final CefrLevel targetCefr;
  final int dailyMinutes;
  final int totalDays;
  final DateTime createdAt;
  final DateTime lastActiveAt;
  final int streakDays;
  final int xpPoints;
  final bool isOfflineOnlyAccepted;

  const UserProfile({
    required this.id,
    required this.displayName,
    required this.currentCefr,
    required this.targetCefr,
    required this.dailyMinutes,
    required this.totalDays,
    required this.createdAt,
    required this.lastActiveAt,
    this.streakDays = 0,
    this.xpPoints = 0,
    this.isOfflineOnlyAccepted = true,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'display_name': displayName,
      'current_cefr': currentCefr.code,
      'target_cefr': targetCefr.code,
      'daily_minutes': dailyMinutes,
      'total_days': totalDays,
      'created_at': createdAt.toIso8601String(),
      'last_active_at': lastActiveAt.toIso8601String(),
      'streak_days': streakDays,
      'xp_points': xpPoints,
      'is_offline_only_accepted': isOfflineOnlyAccepted ? 1 : 0,
    };
  }

  factory UserProfile.fromMap(Map<String, dynamic> map) {
    return UserProfile(
      id: map['id'] as String,
      displayName: map['display_name'] as String? ?? 'المتعلم',
      currentCefr: CefrLevel.fromString(map['current_cefr'] as String? ?? 'preA1'),
      targetCefr: CefrLevel.fromString(map['target_cefr'] as String? ?? 'b1'),
      dailyMinutes: (map['daily_minutes'] as int?) ?? 15,
      totalDays: (map['total_days'] as int?) ?? 60,
      createdAt: DateTime.tryParse(map['created_at'] as String? ?? '') ?? DateTime.now(),
      lastActiveAt: DateTime.tryParse(map['last_active_at'] as String? ?? '') ?? DateTime.now(),
      streakDays: (map['streak_days'] as int?) ?? 0,
      xpPoints: (map['xp_points'] as int?) ?? 0,
      isOfflineOnlyAccepted: (map['is_offline_only_accepted'] as int? ?? 1) == 1,
    );
  }

  UserProfile copyWith({
    String? displayName,
    CefrLevel? currentCefr,
    CefrLevel? targetCefr,
    int? dailyMinutes,
    int? totalDays,
    DateTime? lastActiveAt,
    int? streakDays,
    int? xpPoints,
    bool? isOfflineOnlyAccepted,
  }) {
    return UserProfile(
      id: id,
      displayName: displayName ?? this.displayName,
      currentCefr: currentCefr ?? this.currentCefr,
      targetCefr: targetCefr ?? this.targetCefr,
      dailyMinutes: dailyMinutes ?? this.dailyMinutes,
      totalDays: totalDays ?? this.totalDays,
      createdAt: createdAt,
      lastActiveAt: lastActiveAt ?? this.lastActiveAt,
      streakDays: streakDays ?? this.streakDays,
      xpPoints: xpPoints ?? this.xpPoints,
      isOfflineOnlyAccepted: isOfflineOnlyAccepted ?? this.isOfflineOnlyAccepted,
    );
  }
}

/// هدف التعلم
class LearningGoal {
  final String id;
  final String userId;
  final LearningGoalType goalType;
  final String? customGoalText;
  final DateTime targetDate;

  const LearningGoal({
    required this.id,
    required this.userId,
    required this.goalType,
    this.customGoalText,
    required this.targetDate,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'user_id': userId,
      'goal_type': goalType.code,
      'custom_goal_text': customGoalText,
      'target_date': targetDate.toIso8601String(),
    };
  }

  factory LearningGoal.fromMap(Map<String, dynamic> map) {
    return LearningGoal(
      id: map['id'] as String,
      userId: map['user_id'] as String,
      goalType: LearningGoalType.fromString(map['goal_type'] as String? ?? 'conversation'),
      customGoalText: map['custom_goal_text'] as String?,
      targetDate: DateTime.tryParse(map['target_date'] as String? ?? '') ?? DateTime.now().add(const Duration(days: 60)),
    );
  }
}

/// الخطة الدراسية المحسوبة
class StudyPlan {
  final String id;
  final String userId;
  final DateTime startDate;
  final DateTime endDate;
  final int totalDays;
  final int dailyMinutes;
  final CefrLevel conservativeExpectedCefr;
  final CefrLevel optimisticExpectedCefr;
  final CefrLevel targetCefr;
  final DateTime lastRecalculatedAt;
  final bool isActive;
  final String recalculationReasonAr;

  // أسماء توافقية للإصدارات السابقة والاختبارات القديمة.
  final String titleAr;
  final CefrLevel startLevel;
  final CefrLevel conservativeCefr;
  final CefrLevel optimisticCefr;
  final DateTime createdAt;
  final DateTime updatedAt;

  StudyPlan({
    required this.id,
    required this.userId,
    DateTime? startDate,
    DateTime? endDate,
    required this.totalDays,
    required this.dailyMinutes,
    CefrLevel? conservativeExpectedCefr,
    CefrLevel? optimisticExpectedCefr,
    required this.targetCefr,
    DateTime? lastRecalculatedAt,
    this.isActive = true,
    this.recalculationReasonAr = 'خطة التأسيس المبدئية',
    String? titleAr,
    CefrLevel? startLevel,
    CefrLevel? conservativeCefr,
    CefrLevel? optimisticCefr,
    DateTime? createdAt,
    DateTime? updatedAt,
  })  : startDate = startDate ?? createdAt ?? DateTime.now(),
        endDate = endDate ?? updatedAt ?? DateTime.now(),
        conservativeExpectedCefr = conservativeExpectedCefr ?? conservativeCefr ?? CefrLevel.a1,
        optimisticExpectedCefr = optimisticExpectedCefr ?? optimisticCefr ?? CefrLevel.a2,
        lastRecalculatedAt = lastRecalculatedAt ?? updatedAt ?? DateTime.now(),
        titleAr = titleAr ?? 'خطة $totalDays يوماً',
        startLevel = startLevel ?? CefrLevel.preA1,
        conservativeCefr = conservativeCefr ?? conservativeExpectedCefr ?? CefrLevel.a1,
        optimisticCefr = optimisticCefr ?? optimisticExpectedCefr ?? CefrLevel.a2,
        createdAt = createdAt ?? startDate ?? DateTime.now(),
        updatedAt = updatedAt ?? lastRecalculatedAt ?? endDate ?? DateTime.now();

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'user_id': userId,
      'start_date': startDate.toIso8601String(),
      'end_date': endDate.toIso8601String(),
      'total_days': totalDays,
      'daily_minutes': dailyMinutes,
      'conservative_expected_cefr': conservativeExpectedCefr.code,
      'optimistic_expected_cefr': optimisticExpectedCefr.code,
      'target_cefr': targetCefr.code,
      'last_recalculated_at': lastRecalculatedAt.toIso8601String(),
      'is_active': isActive ? 1 : 0,
      'recalculation_reason_ar': recalculationReasonAr,
    };
  }

  factory StudyPlan.fromMap(Map<String, dynamic> map) {
    return StudyPlan(
      id: map['id'] as String,
      userId: map['user_id'] as String,
      startDate: DateTime.tryParse(map['start_date'] as String? ?? ''),
      endDate: DateTime.tryParse(map['end_date'] as String? ?? ''),
      totalDays: (map['total_days'] as int?) ?? 60,
      dailyMinutes: (map['daily_minutes'] as int?) ?? 15,
      conservativeExpectedCefr: CefrLevel.fromString(map['conservative_expected_cefr'] as String? ?? 'a1'),
      optimisticExpectedCefr: CefrLevel.fromString(map['optimistic_expected_cefr'] as String? ?? 'a2'),
      targetCefr: CefrLevel.fromString(map['target_cefr'] as String? ?? 'b1'),
      lastRecalculatedAt: DateTime.tryParse(map['last_recalculated_at'] as String? ?? ''),
      isActive: (map['is_active'] as int? ?? 1) == 1,
      recalculationReasonAr: map['recalculation_reason_ar'] as String? ?? 'خطة التأسيس المبدئية',
    );
  }
}

/// إعدادات التطبيق والخصوصية
class AppSettings {
  final String key;
  final String value;
  final DateTime updatedAt;

  const AppSettings({
    required this.key,
    required this.value,
    required this.updatedAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'key': key,
      'value': value,
      'updated_at': updatedAt.toIso8601String(),
    };
  }

  factory AppSettings.fromMap(Map<String, dynamic> map) {
    return AppSettings(
      key: map['key'] as String,
      value: map['value'] as String,
      updatedAt: DateTime.tryParse(map['updated_at'] as String? ?? '') ?? DateTime.now(),
    );
  }
}
