import 'package:drift/drift.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../datasources/local/drift/app_database.dart';
import 'study_progress_repository.dart';

/// نهار واحد من الأسبوع.
class WeeklyDay {
  const WeeklyDay({
    required this.date,
    required this.minutes,
    required this.lessons,
    required this.wordsReviewed,
  });

  final DateTime date;
  final int minutes;
  final int lessons;
  final int wordsReviewed;

  bool get active => minutes > 0;
}

/// أرقام الأسبوع الحالي، كلها من اللي كيسجلو التطبيق فعلاً.
class WeeklyStats {
  const WeeklyStats({
    required this.weekStart,
    required this.days,
    required this.goalDays,
    required this.accuracy,
    required this.newWords,
    required this.totalMinutes,
    required this.lessonsCompleted,
    required this.wordsReviewed,
  });

  /// الاثنين 00:00 ديال الأسبوع الحالي.
  final DateTime weekStart;
  final List<WeeklyDay> days;

  /// هدف الأسبوع بالأيام (2..7).
  final int goalDays;

  /// متوسط الإتقان المسجل هاد الأسبوع (0..1)، ولا null إلا ما تسجل حتى شي.
  final double? accuracy;

  /// كلمات شافها المتعلم أول مرة هاد الأسبوع.
  final int newWords;
  final int totalMinutes;
  final int lessonsCompleted;
  final int wordsReviewed;

  int get activeDays => days.where((day) => day.active).length;

  double get goalProgress => goalDays <= 0 ? 0 : (activeDays / goalDays).clamp(0.0, 1.0);

  bool get hasData => totalMinutes > 0 || lessonsCompleted > 0 || newWords > 0;

  WeeklyDay? get bestDay {
    WeeklyDay? best;
    for (final day in days) {
      if (!day.active) continue;
      if (best == null || day.minutes > best.minutes) best = day;
    }
    return best;
  }

  int get accuracyPercent =>
      accuracy == null ? 0 : (accuracy! * 100).round().clamp(0, 100);
}

/// الهدف الأسبوعي والإحصائيات: كيقرا من `daily_progress` (الدقائق والدروس
/// ومتوسط الإتقان)، من `lesson_progress` (الدروس المكملة) ومن
/// `vocabulary_exposure` (الكلمات الجديدة). ما كيعرضش حتى رقم ما مسجلش.
class WeeklyStatsRepository {
  WeeklyStatsRepository(this._db);

  final AppDatabase _db;

  static const String goalKey = 'ej60_weekly_goal_days';
  static const int defaultGoalDays = 5;
  static const int minGoalDays = 2;
  static const int maxGoalDays = 7;

  /// بداية الأسبوع: الاثنين 00:00.
  static DateTime startOfWeek(DateTime day) {
    final date = DateTime(day.year, day.month, day.day);
    return date.subtract(Duration(days: date.weekday - DateTime.monday));
  }

  Future<int> loadGoalDays() async {
    final prefs = await SharedPreferences.getInstance();
    final stored = prefs.getInt(goalKey);
    if (stored == null) return defaultGoalDays;
    return stored.clamp(minGoalDays, maxGoalDays);
  }

  Future<void> saveGoalDays(int days) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(goalKey, days.clamp(minGoalDays, maxGoalDays));
  }

  Future<WeeklyStats> load({
    required String userId,
    DateTime? now,
  }) async {
    final moment = now ?? DateTime.now();
    final weekStart = startOfWeek(moment);
    final weekEnd = weekStart.add(const Duration(days: 7));
    final startYmd = StudyProgressRepository.dateYmdOf(weekStart);
    final endYmd = StudyProgressRepository.dateYmdOf(weekEnd);

    final rows = await (_db.select(_db.dailyProgressTable)
          ..where((t) =>
              t.userId.equals(userId) &
              t.dateYmd.isBiggerOrEqualValue(startYmd) &
              t.dateYmd.isSmallerThanValue(endYmd)))
        .get();

    final byDate = <String, DailyProgressTableData>{
      for (final row in rows) row.dateYmd: row,
    };

    final days = <WeeklyDay>[];
    for (var i = 0; i < 7; i++) {
      final date = weekStart.add(Duration(days: i));
      final row = byDate[StudyProgressRepository.dateYmdOf(date)];
      days.add(
        WeeklyDay(
          date: date,
          minutes: row?.minutesSpent ?? 0,
          lessons: row?.lessonsCompletedCount ?? 0,
          wordsReviewed: row?.wordsReviewedCount ?? 0,
        ),
      );
    }

    var totalMinutes = 0;
    var lessonsCompleted = 0;
    var wordsReviewed = 0;
    var accuracySum = 0.0;
    var accuracyDays = 0;
    for (final day in days) {
      totalMinutes += day.minutes;
      lessonsCompleted += day.lessons;
      wordsReviewed += day.wordsReviewed;
      final row = byDate[StudyProgressRepository.dateYmdOf(day.date)];
      final score = row?.masteryScoreAvg ?? 0;
      if (score > 0) {
        accuracySum += score;
        accuracyDays++;
      }
    }

    // الدروس المكملة هاد الأسبوع (إلا كان الجدول ما فيهش العداد).
    if (lessonsCompleted == 0) {
      final lessons = await (_db.select(_db.lessonProgressTable)
            ..where((t) =>
                t.userId.equals(userId) &
                t.status.isIn(const ['completed', 'mastered'])))
          .get();
      lessonsCompleted = lessons
          .where((row) =>
              row.completedAt != null &&
              !row.completedAt!.isBefore(weekStart) &&
              row.completedAt!.isBefore(weekEnd))
          .length;
    }

    final exposure = await (_db.select(_db.vocabularyExposureTable)
          ..where((t) => t.userId.equals(userId)))
        .get();
    final newWords = exposure
        .where((row) =>
            !row.firstSeenAt.isBefore(weekStart) &&
            row.firstSeenAt.isBefore(weekEnd))
        .length;

    return WeeklyStats(
      weekStart: weekStart,
      days: days,
      goalDays: await loadGoalDays(),
      accuracy: accuracyDays == 0 ? null : accuracySum / accuracyDays,
      newWords: newWords,
      totalMinutes: totalMinutes,
      lessonsCompleted: lessonsCompleted,
      wordsReviewed: wordsReviewed,
    );
  }
}
