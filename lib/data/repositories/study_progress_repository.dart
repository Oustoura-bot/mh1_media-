import 'package:drift/drift.dart';

import '../../core/services/achievements_engine.dart';
import '../datasources/local/drift/app_database.dart';

/// قراءة وكتابة وقت الدراسة اليومي فجدول `daily_progress` اللي كاين من قبل.
///
/// هاد الجدول هو نفسو اللي كيكتب فيه تقدم تمارين الإنتاج، وهو اللي كيتم
/// تزامنو مع الحساب (شوف SupabaseProgressSync)، فالإنجازات والسلسلة
/// كتبقى محفوظة وكتسافر مع المستخدم بلا جدول جديد.
class StudyProgressRepository {
  StudyProgressRepository(this._db);

  final AppDatabase _db;

  /// شحال من يوم كنقراو من التاريخ باش نحسبو السلسلة والإنجازات.
  static const int historyDays = 400;

  /// كيزيد دقائق الدراسة لليوم المعطى (تراكمي)، وكيحافظ على باقي حقول اليوم.
  Future<void> recordMinutes({
    required String userId,
    required int minutes,
    DateTime? at,
  }) async {
    if (minutes <= 0) return;
    final now = at ?? DateTime.now();
    final dateYmd = dateYmdOf(now);

    final existing = await (_db.select(_db.dailyProgressTable)
          ..where((t) => t.userId.equals(userId) & t.dateYmd.equals(dateYmd)))
        .getSingleOrNull();

    await _db.into(_db.dailyProgressTable).insertOnConflictUpdate(
          DailyProgressTableCompanion.insert(
            id: existing?.id ?? dailyRowId(userId, dateYmd),
            userId: userId,
            dateYmd: dateYmd,
            minutesSpent: Value((existing?.minutesSpent ?? 0) + minutes),
            lessonsCompletedCount: Value(existing?.lessonsCompletedCount ?? 0),
            wordsReviewedCount: Value(existing?.wordsReviewedCount ?? 0),
            masteryScoreAvg: Value(existing?.masteryScoreAvg ?? 0.0),
            streakMaintained: Value(existing?.streakMaintained ?? false),
          ),
        );
  }

  /// كيزيد درس مكمّل لليوم (كتستعملها شاشة اختبار الإتقان).
  Future<void> recordLessonCompleted({
    required String userId,
    required int minutes,
    DateTime? at,
  }) async {
    final now = at ?? DateTime.now();
    await recordMinutes(userId: userId, minutes: minutes, at: now);
    final dateYmd = dateYmdOf(now);
    final existing = await (_db.select(_db.dailyProgressTable)
          ..where((t) => t.userId.equals(userId) & t.dateYmd.equals(dateYmd)))
        .getSingleOrNull();
    if (existing == null) return;
    await _db.into(_db.dailyProgressTable).insertOnConflictUpdate(
          DailyProgressTableCompanion.insert(
            id: existing.id,
            userId: userId,
            dateYmd: dateYmd,
            minutesSpent: Value(existing.minutesSpent),
            lessonsCompletedCount: Value(existing.lessonsCompletedCount + 1),
            wordsReviewedCount: Value(existing.wordsReviewedCount),
            masteryScoreAvg: Value(existing.masteryScoreAvg),
            streakMaintained: Value(existing.streakMaintained),
          ),
        );
  }

  /// كل الأيام اللي فيهم دقائق دراسة، مرتّبة تصاعدياً.
  Future<List<StudyDay>> loadDays({
    required String userId,
    DateTime? today,
    int days = historyDays,
  }) async {
    final now = today ?? DateTime.now();
    final cutoff = dateYmdOf(now.subtract(Duration(days: days)));
    final rows = await (_db.select(_db.dailyProgressTable)
          ..where((t) => t.userId.equals(userId) & t.dateYmd.isBiggerOrEqualValue(cutoff))
          ..orderBy([(t) => OrderingTerm(expression: t.dateYmd)]))
        .get();

    final result = <StudyDay>[];
    for (final row in rows) {
      final parsed = parseDateYmd(row.dateYmd);
      if (parsed == null) continue;
      result.add(StudyDay(date: parsed, minutes: row.minutesSpent));
    }
    return result;
  }

  /// دقائق الدراسة فنهار معيّن.
  Future<int> minutesOnDay(String userId, DateTime day) async {
    final dateYmd = dateYmdOf(day);
    final row = await (_db.select(_db.dailyProgressTable)
          ..where((t) => t.userId.equals(userId) & t.dateYmd.equals(dateYmd)))
        .getSingleOrNull();
    return row?.minutesSpent ?? 0;
  }

  /// مجموع دقائق الدراسة من الاثنين (بداية الأسبوع) حتى اليوم — للتحدي.
  Future<int> minutesInWeek(String userId, DateTime day) async {
    final start = day.subtract(Duration(days: day.weekday - DateTime.monday));
    final from = dateYmdOf(DateTime(start.year, start.month, start.day));
    final to = dateYmdOf(DateTime(day.year, day.month, day.day));
    final rows = await (_db.select(_db.dailyProgressTable)
          ..where((t) =>
              t.userId.equals(userId) &
              t.dateYmd.isBiggerOrEqualValue(from) &
              t.dateYmd.isSmallerOrEqualValue(to)))
        .get();
    var total = 0;
    for (final row in rows) {
      total += row.minutesSpent;
    }
    return total;
  }

  /// عدد الدروس المكمّلة (من جدول تقدم الدروس).
  Future<int> completedLessonsCount(String userId) async {
    final rows = await (_db.select(_db.lessonProgressTable)
          ..where((t) =>
              t.userId.equals(userId) &
              t.status.isIn(const ['completed', 'mastered'])))
        .get();
    return rows.length;
  }

  /// عدد الكلمات المتقنة المحفوظة فجدول نتائج الإتقان (كيتزاد مع عدّاد لايتنر).
  Future<int> masteredWordsCount(String userId) async {
    final rows = await (_db.select(_db.masteryResultsTable)
          ..where((t) => t.userId.equals(userId) & t.status.equals('mastered')))
        .get();
    return rows.length;
  }

  /// كل أرقام الإنجازات مجمّعة.
  Future<AchievementStats> loadStats({
    required String userId,
    required DateTime today,
    int goalMinutes = AchievementsEngine.defaultGoalMinutes,
    int wordsMastered = 0,
    int? lessonsCompleted,
  }) async {
    final days = await loadDays(userId: userId, today: today);
    final lessons = lessonsCompleted ?? await completedLessonsCount(userId);
    final words = wordsMastered > 0 ? wordsMastered : await masteredWordsCount(userId);
    return AchievementsEngine.statsFrom(
      days: days,
      today: today,
      goalMinutes: goalMinutes,
      wordsMastered: words,
      lessonsCompleted: lessons,
    );
  }

  static String dailyRowId(String userId, String dateYmd) => 'dp_${userId}_$dateYmd';

  static String dateYmdOf(DateTime at) {
    final month = at.month.toString().padLeft(2, '0');
    final day = at.day.toString().padLeft(2, '0');
    return '${at.year}-$month-$day';
  }

  static DateTime? parseDateYmd(String value) {
    final parts = value.split('-');
    if (parts.length != 3) return null;
    final year = int.tryParse(parts[0]);
    final month = int.tryParse(parts[1]);
    final day = int.tryParse(parts[2]);
    if (year == null || month == null || day == null) return null;
    if (month < 1 || month > 12 || day < 1 || day > 31) return null;
    return DateTime(year, month, day);
  }
}
