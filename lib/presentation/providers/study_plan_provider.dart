import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/algorithms/study_planning_engine.dart';
import '../../core/algorithms/cefr_prediction_engine.dart';
import '../../core/enums/cefr_level.dart';
import '../../domain/models/user_models.dart';

/// حالة إدارة الخطة الزمنية وإعادة الحساب الأسبوعي
class StudyPlanState {
  final int totalDays; // 14, 30, 60, 90
  final int dailyMinutes; // 5, 10, 15, 20, 30, 45, 60
  final CefrLevel currentLevel;
  final CefrLevel targetLevel;

  // إحصائيات الدورة الأسبوعية الحالية (Day 1 to 7)
  final int currentDayInPlan;
  final int completedLessonsInPast7Days;
  final double reviewCompletionRate;
  final double weeklyQuizScore;

  // النتائج المحسوبة
  final LessonTimeDistribution timeDistribution;
  final CefrPredictionResult initialPrediction;
  final WeeklyRecalculationResult? weeklyRecalculation;

  const StudyPlanState({
    required this.totalDays,
    required this.dailyMinutes,
    required this.currentLevel,
    required this.targetLevel,
    required this.currentDayInPlan,
    required this.completedLessonsInPast7Days,
    required this.reviewCompletionRate,
    required this.weeklyQuizScore,
    required this.timeDistribution,
    required this.initialPrediction,
    this.weeklyRecalculation,
  });

  int get totalMinutes => StudyPlanningEngine.calculateTotalMinutes(totalDays, dailyMinutes);
  double get totalHours => StudyPlanningEngine.calculateTotalHours(totalDays, dailyMinutes);
  int get daysRemaining => (totalDays - currentDayInPlan).clamp(0, totalDays);

  StudyPlanState copyWith({
    int? totalDays,
    int? dailyMinutes,
    CefrLevel? currentLevel,
    CefrLevel? targetLevel,
    int? currentDayInPlan,
    int? completedLessonsInPast7Days,
    double? reviewCompletionRate,
    double? weeklyQuizScore,
    LessonTimeDistribution? timeDistribution,
    CefrPredictionResult? initialPrediction,
    WeeklyRecalculationResult? weeklyRecalculation,
  }) {
    return StudyPlanState(
      totalDays: totalDays ?? this.totalDays,
      dailyMinutes: dailyMinutes ?? this.dailyMinutes,
      currentLevel: currentLevel ?? this.currentLevel,
      targetLevel: targetLevel ?? this.targetLevel,
      currentDayInPlan: currentDayInPlan ?? this.currentDayInPlan,
      completedLessonsInPast7Days: completedLessonsInPast7Days ?? this.completedLessonsInPast7Days,
      reviewCompletionRate: reviewCompletionRate ?? this.reviewCompletionRate,
      weeklyQuizScore: weeklyQuizScore ?? this.weeklyQuizScore,
      timeDistribution: timeDistribution ?? this.timeDistribution,
      initialPrediction: initialPrediction ?? this.initialPrediction,
      weeklyRecalculation: weeklyRecalculation ?? this.weeklyRecalculation,
    );
  }
}

class StudyPlanNotifier extends StateNotifier<StudyPlanState> {
  StudyPlanNotifier()
      : super(
          _buildInitialState(
            days: 60,
            minutes: 15,
            current: CefrLevel.preA1,
            target: CefrLevel.b1,
          ),
        );

  static StudyPlanState _buildInitialState({
    required int days,
    required int minutes,
    required CefrLevel current,
    required CefrLevel target,
  }) {
    final dist = StudyPlanningEngine.calculateDistribution(minutes);
    final pred = CefrPredictionEngine.calculatePrediction(
      currentLevel: current,
      targetLevel: target,
      days: days,
      dailyMinutes: minutes,
    );

    return StudyPlanState(
      totalDays: days,
      dailyMinutes: minutes,
      currentLevel: current,
      targetLevel: target,
      currentDayInPlan: 7,
      completedLessonsInPast7Days: 6,
      reviewCompletionRate: 0.85,
      weeklyQuizScore: 82.0,
      timeDistribution: dist,
      initialPrediction: pred,
      weeklyRecalculation: null,
    );
  }

  void updateDays(int days) {
    final dist = StudyPlanningEngine.calculateDistribution(state.dailyMinutes);
    final pred = CefrPredictionEngine.calculatePrediction(
      currentLevel: state.currentLevel,
      targetLevel: state.targetLevel,
      days: days,
      dailyMinutes: state.dailyMinutes,
    );
    state = state.copyWith(
      totalDays: days,
      timeDistribution: dist,
      initialPrediction: pred,
    );
    _recalculateIfAuditReady();
  }

  void updateDailyMinutes(int minutes) {
    final dist = StudyPlanningEngine.calculateDistribution(minutes);
    final pred = CefrPredictionEngine.calculatePrediction(
      currentLevel: state.currentLevel,
      targetLevel: state.targetLevel,
      days: state.totalDays,
      dailyMinutes: minutes,
    );
    state = state.copyWith(
      dailyMinutes: minutes,
      timeDistribution: dist,
      initialPrediction: pred,
    );
    _recalculateIfAuditReady();
  }

  void updateLevels({required CefrLevel current, required CefrLevel target}) {
    final pred = CefrPredictionEngine.calculatePrediction(
      currentLevel: current,
      targetLevel: target,
      days: state.totalDays,
      dailyMinutes: state.dailyMinutes,
    );
    state = state.copyWith(
      currentLevel: current,
      targetLevel: target,
      initialPrediction: pred,
    );
    _recalculateIfAuditReady();
  }

  void updateWeeklyMetrics({
    required int completedLessons,
    required double reviewRate,
    required double quizScore,
  }) {
    state = state.copyWith(
      completedLessonsInPast7Days: completedLessons.clamp(0, 7),
      reviewCompletionRate: reviewRate.clamp(0.0, 1.0),
      weeklyQuizScore: quizScore.clamp(0.0, 100.0),
    );
    triggerWeeklyRecalculation();
  }

  void triggerWeeklyRecalculation() {
    final now = DateTime.now();
    final startDate = now.subtract(const Duration(days: 7));
    final mockPlan = StudyPlan(
      id: 'current_active_plan',
      userId: 'offline_user',
      startDate: startDate,
      endDate: startDate.add(Duration(days: state.totalDays)),
      totalDays: state.totalDays,
      dailyMinutes: state.dailyMinutes,
      conservativeExpectedCefr: state.initialPrediction.conservativeLevel,
      optimisticExpectedCefr: state.initialPrediction.optimisticLevel,
      targetCefr: state.targetLevel,
      lastRecalculatedAt: now,
    );

    final result = StudyPlanningEngine.recalculateWeeklyProjection(
      currentPlan: mockPlan,
      currentLevel: state.currentLevel,
      completedLessonsInPast7Days: state.completedLessonsInPast7Days,
      reviewCompletionRate: state.reviewCompletionRate,
      weeklyQuizScorePercentage: state.weeklyQuizScore,
      daysRemaining: state.daysRemaining,
    );

    state = state.copyWith(weeklyRecalculation: result);
  }

  void _recalculateIfAuditReady() {
    if (state.weeklyRecalculation != null) {
      triggerWeeklyRecalculation();
    }
  }
}

final studyPlanProvider = StateNotifierProvider<StudyPlanNotifier, StudyPlanState>((ref) {
  return StudyPlanNotifier();
});
