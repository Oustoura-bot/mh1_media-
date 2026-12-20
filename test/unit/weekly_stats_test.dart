import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:befahm/data/datasources/local/drift/app_database.dart';
import 'package:befahm/data/repositories/weekly_stats_repository.dart';
import 'package:befahm/data/repositories/word_exposure_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// الهدف الأسبوعي: الأرقام كلها من اللي مسجل فقاعدة البيانات، بلا اختراع.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late AppDatabase db;
  late WeeklyStatsRepository repo;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    db = AppDatabase(NativeDatabase.memory());
    repo = WeeklyStatsRepository(db);
    await db.into(db.userProfilesTable).insert(
          UserProfilesTableCompanion.insert(
            id: 'u1',
            createdAt: DateTime(2026, 12, 1),
            lastActiveAt: DateTime(2026, 12, 16),
          ),
        );
  });

  tearDown(() async {
    await db.close();
  });

  Future<void> addDay(String ymd, int minutes,
      {double mastery = 0, int lessons = 0}) async {
    await db.into(db.dailyProgressTable).insert(
          DailyProgressTableCompanion.insert(
            id: 'dp_u1_$ymd',
            userId: 'u1',
            dateYmd: ymd,
            minutesSpent: Value(minutes),
            lessonsCompletedCount: Value(lessons),
            masteryScoreAvg: Value(mastery),
          ),
        );
  }

  test('the week starts on Monday', () {
    expect(
      WeeklyStatsRepository.startOfWeek(DateTime(2026, 12, 16, 18, 30)),
      DateTime(2026, 12, 14),
    );
    expect(
      WeeklyStatsRepository.startOfWeek(DateTime(2026, 12, 14)),
      DateTime(2026, 12, 14),
    );
    expect(
      WeeklyStatsRepository.startOfWeek(DateTime(2026, 12, 20)),
      DateTime(2026, 12, 14),
    );
  });

  test('reads the real minutes, accuracy and best day of the week', () async {
    await addDay('2026-12-14', 20, mastery: 0.8, lessons: 1);
    await addDay('2026-12-16', 40, mastery: 0.6);
    // الأسبوع اللي فات: ما كيتحسبش.
    await addDay('2026-12-10', 90, mastery: 0.9);

    final stats = await repo.load(userId: 'u1', now: DateTime(2026, 12, 16, 21));

    expect(stats.totalMinutes, 60);
    expect(stats.activeDays, 2);
    expect(stats.goalDays, WeeklyStatsRepository.defaultGoalDays);
    expect(stats.accuracy, closeTo(0.7, 0.001));
    expect(stats.accuracyPercent, 70);
    expect(stats.lessonsCompleted, 1);
    expect(stats.bestDay?.date, DateTime(2026, 12, 16));
    expect(stats.bestDay?.minutes, 40);
    expect(stats.hasData, isTrue);
  });

  test('an empty week reports zeroes, not invented numbers', () async {
    final stats = await repo.load(userId: 'u1', now: DateTime(2026, 12, 16));
    expect(stats.totalMinutes, 0);
    expect(stats.activeDays, 0);
    expect(stats.accuracy, equals(null));
    expect(stats.newWords, 0);
    expect(stats.bestDay, equals(null));
    expect(stats.hasData, isFalse);
  });

  test('new words come from the exposure log', () async {
    final exposure = WordExposureRepository(db);
    await exposure.recordSeen(
      userId: 'u1',
      vocabularyItemId: 'passport',
      at: DateTime(2026, 12, 15),
    );
    await exposure.recordSeen(
      userId: 'u1',
      vocabularyItemId: 'luggage',
      at: DateTime(2026, 11, 30),
    );
    // نفس الكلمة مرة أخرى ما كتحسبش كلمة جديدة.
    await exposure.recordSeen(
      userId: 'u1',
      vocabularyItemId: 'passport',
      at: DateTime(2026, 12, 16),
    );

    final stats = await repo.load(userId: 'u1', now: DateTime(2026, 12, 16, 22));
    expect(stats.newWords, 1);

    final rows = await db.select(db.vocabularyExposureTable).get();
    final passport = rows.firstWhere((r) => r.vocabularyItemId == 'passport');
    expect(passport.exposureCount, 2);
    expect(passport.firstSeenAt, DateTime(2026, 12, 15));
  });

  test('the weekly goal is saved and kept in range', () async {
    expect(await repo.loadGoalDays(), 5);
    await repo.saveGoalDays(6);
    expect(await repo.loadGoalDays(), 6);
    await repo.saveGoalDays(99);
    expect(await repo.loadGoalDays(), WeeklyStatsRepository.maxGoalDays);
    await repo.saveGoalDays(0);
    expect(await repo.loadGoalDays(), WeeklyStatsRepository.minGoalDays);

    final stats = await repo.load(userId: 'u1', now: DateTime(2026, 12, 16));
    expect(stats.goalDays, WeeklyStatsRepository.minGoalDays);
  });
}
