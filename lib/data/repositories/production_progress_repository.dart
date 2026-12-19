import 'dart:math' as math;

import 'package:drift/drift.dart';

import '../datasources/local/drift/app_database.dart';

/// كيسجل محاولات تمارين الإنتاج فقاعدة البيانات المحلية.
///
/// قبل هاد المستودع كانت النتيجة كتبقى غير فحالة الشاشة وكتضيع ملي
/// كتخرج منها. دابا كل محاولة كتحدث تقدم الدرس (عدد المحاولات، أحسن نقطة،
/// متوسط الإتقان) والملخص اليومي (الدقائق ومتوسط الإتقان).
class ProductionProgressRepository {
  ProductionProgressRepository(this._db);

  final AppDatabase _db;

  /// كيسجل محاولة وحدة ويرجع تقدم الدرس بعد التحديث.
  Future<LessonProgressData> recordAttempt({
    required String userId,
    required String lessonId,
    required int dayNumber,
    required double score,
    DateTime? at,
    int minutes = 1,
  }) async {
    final now = at ?? DateTime.now();
    final clamped = score.isNaN ? 0.0 : score.clamp(0.0, 1.0).toDouble();

    final existing = await (_db.select(_db.lessonProgressTable)
          ..where((t) => t.userId.equals(userId) & t.lessonId.equals(lessonId)))
        .getSingleOrNull();

    final attempts = (existing?.attemptsCount ?? 0) + 1;
    final best = math.max(existing?.score ?? 0.0, clamped);
    final previousMastery = existing?.masteryScore ?? 0.0;
    final mastery =
        ((previousMastery * (attempts - 1)) + clamped) / attempts;

    await _db.into(_db.lessonProgressTable).insertOnConflictUpdate(
          LessonProgressTableCompanion.insert(
            id: existing?.id ?? 'lp_${userId}_$lessonId',
            userId: userId,
            lessonId: lessonId,
            dayNumber: dayNumber,
            startedAt: existing?.startedAt ?? now,
            lastViewedAt: now,
            status: Value(existing?.status ?? 'in_progress'),
            score: Value(best),
            masteryScore: Value(mastery),
            attemptsCount: Value(attempts),
            isNew: const Value(false),
          ),
        );

    await _recordDaily(
      userId: userId,
      now: now,
      minutes: minutes,
      mastery: mastery,
    );

    return LessonProgressData(
      lessonId: lessonId,
      attemptsCount: attempts,
      bestScore: best,
      masteryScore: mastery,
    );
  }

  /// الملخص اليومي: كنجمعو الدقائق ونخليو أعلى إتقان وصل ليه اليوم.
  Future<void> _recordDaily({
    required String userId,
    required DateTime now,
    required int minutes,
    required double mastery,
  }) async {
    final dateYmd = _dateYmd(now);
    final existing = await (_db.select(_db.dailyProgressTable)
          ..where((t) => t.userId.equals(userId) & t.dateYmd.equals(dateYmd)))
        .getSingleOrNull();

    final bestToday = math.max(existing?.masteryScoreAvg ?? 0.0, mastery);

    await _db.into(_db.dailyProgressTable).insertOnConflictUpdate(
          DailyProgressTableCompanion.insert(
            id: existing?.id ?? 'dp_${userId}_$dateYmd',
            userId: userId,
            dateYmd: dateYmd,
            minutesSpent: Value((existing?.minutesSpent ?? 0) + minutes),
            masteryScoreAvg: Value(bestToday),
            wordsReviewedCount: Value(existing?.wordsReviewedCount ?? 0),
            lessonsCompletedCount: Value(existing?.lessonsCompletedCount ?? 0),
            streakMaintained: Value(existing?.streakMaintained ?? false),
          ),
        );
  }

  /// آخر محاولة مسجلة لدرس، ولا null إلا ما كانش.
  Future<LessonProgressData?> latestForLesson({
    required String userId,
    required String lessonId,
  }) async {
    final row = await (_db.select(_db.lessonProgressTable)
          ..where((t) => t.userId.equals(userId) & t.lessonId.equals(lessonId)))
        .getSingleOrNull();
    if (row == null) {
      return null;
    }
    return LessonProgressData(
      lessonId: row.lessonId,
      attemptsCount: row.attemptsCount,
      bestScore: row.score,
      masteryScore: row.masteryScore,
    );
  }

  static String _dateYmd(DateTime at) {
    final month = at.month.toString().padLeft(2, '0');
    final day = at.day.toString().padLeft(2, '0');
    return '${at.year}-$month-$day';
  }
}

/// ملخص محاولات درس واحد.
class LessonProgressData {
  const LessonProgressData({
    required this.lessonId,
    required this.attemptsCount,
    required this.bestScore,
    required this.masteryScore,
  });

  final String lessonId;
  final int attemptsCount;
  final double bestScore;
  final double masteryScore;

  int get bestScorePercent => (bestScore * 100).round();
  int get masteryPercent => (masteryScore * 100).round();
}
