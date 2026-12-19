import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:befahm/data/datasources/local/drift/app_database.dart';
import 'package:befahm/data/repositories/production_progress_repository.dart';

/// نتائج تمارين الإنتاج كتتحفظ فقاعدة البيانات، ماشي غير فحالة الشاشة.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late AppDatabase db;
  late ProductionProgressRepository repository;

  setUp(() async {
    db = AppDatabase(NativeDatabase.memory());
    repository = ProductionProgressRepository(db);
    await db.into(db.userProfilesTable).insert(
          UserProfilesTableCompanion.insert(
            id: 'u1',
            createdAt: DateTime(2026, 12, 1),
            lastActiveAt: DateTime(2026, 12, 19),
          ),
        );
  });

  tearDown(() async {
    await db.close();
  });

  test('a first attempt is stored with its score and one attempt', () async {
    final saved = await repository.recordAttempt(
      userId: 'u1',
      lessonId: 'lsn_tr_01',
      dayNumber: 3,
      score: 0.8,
      at: DateTime(2026, 12, 19, 9),
    );

    expect(saved.attemptsCount, 1);
    expect(saved.bestScore, closeTo(0.8, 0.001));
    expect(saved.masteryScore, closeTo(0.8, 0.001));

    final row = await repository.latestForLesson(
      userId: 'u1',
      lessonId: 'lsn_tr_01',
    );
    expect(row == null, isFalse);
    expect(row!.bestScorePercent, 80);
    expect(row.attemptsCount, 1);
  });

  test('a weaker second attempt keeps the best score but lowers mastery',
      () async {
    await repository.recordAttempt(
      userId: 'u1',
      lessonId: 'lsn_tr_01',
      dayNumber: 3,
      score: 0.9,
      at: DateTime(2026, 12, 19, 9),
    );
    final second = await repository.recordAttempt(
      userId: 'u1',
      lessonId: 'lsn_tr_01',
      dayNumber: 3,
      score: 0.5,
      at: DateTime(2026, 12, 19, 10),
    );

    expect(second.attemptsCount, 2);
    expect(second.bestScore, closeTo(0.9, 0.001));
    expect(second.masteryScore, closeTo(0.7, 0.001));
  });

  test('the daily summary collects the minutes and the best mastery', () async {
    await repository.recordAttempt(
      userId: 'u1',
      lessonId: 'lsn_tr_01',
      dayNumber: 3,
      score: 0.6,
      at: DateTime(2026, 12, 19, 9),
    );
    await repository.recordAttempt(
      userId: 'u1',
      lessonId: 'lsn_fb_01',
      dayNumber: 3,
      score: 0.95,
      at: DateTime(2026, 12, 19, 11),
    );

    final day = await (db.select(db.dailyProgressTable)
          ..where((t) => t.userId.equals('u1') & t.dateYmd.equals('2026-12-19')))
        .getSingle();
    expect(day.minutesSpent, 2);
    expect(day.masteryScoreAvg, closeTo(0.95, 0.001));
  });

  test('a score outside zero to one is clamped', () async {
    final saved = await repository.recordAttempt(
      userId: 'u1',
      lessonId: 'lsn_tr_01',
      dayNumber: 1,
      score: 1.7,
      at: DateTime(2026, 12, 19, 9),
    );
    expect(saved.bestScore, closeTo(1.0, 0.001));
  });
}
