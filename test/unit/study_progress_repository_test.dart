import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:befahm/data/datasources/local/drift/app_database.dart';
import 'package:befahm/data/repositories/study_progress_repository.dart';

/// مستودع وقت الدراسة: الكتابة التراكمية فالجدول الموجود، والقراءة للإنجازات.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late AppDatabase db;
  late StudyProgressRepository repo;

  setUp(() async {
    db = AppDatabase(NativeDatabase.memory());
    repo = StudyProgressRepository(db);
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

  test('الدقائق كتتراكم فنفس اليوم فصف واحد', () async {
    await repo.recordMinutes(userId: 'u1', minutes: 10, at: DateTime(2026, 12, 19, 9));
    await repo.recordMinutes(userId: 'u1', minutes: 5, at: DateTime(2026, 12, 19, 21));

    final rows = await db.select(db.dailyProgressTable).get();
    expect(rows.length, 1);
    expect(rows.single.minutesSpent, 15);
    expect(rows.single.dateYmd, '2026-12-19');
    expect(rows.single.id, 'dp_u1_2026-12-19');
  });

  test('إكمال درس كيزيد 15 دقيقة ودرس واحد', () async {
    await repo.recordLessonCompleted(userId: 'u1', minutes: 15, at: DateTime(2026, 12, 19, 18));

    final rows = await db.select(db.dailyProgressTable).get();
    expect(rows.single.minutesSpent, 15);
    expect(rows.single.lessonsCompletedCount, 1);

    await repo.recordLessonCompleted(userId: 'u1', minutes: 15, at: DateTime(2026, 12, 19, 20));
    final after = await db.select(db.dailyProgressTable).get();
    expect(after.single.minutesSpent, 30);
    expect(after.single.lessonsCompletedCount, 2);
  });

  test('الأيام كتترجع مرتبة وكتملأ StudyDay', () async {
    await repo.recordMinutes(userId: 'u1', minutes: 20, at: DateTime(2026, 12, 18, 10));
    await repo.recordMinutes(userId: 'u1', minutes: 15, at: DateTime(2026, 12, 17, 10));

    final days = await repo.loadDays(userId: 'u1', today: DateTime(2026, 12, 19));
    expect(days.length, 2);
    expect(days.first.date, DateTime(2026, 12, 17));
    expect(days.last.date, DateTime(2026, 12, 18));
    expect(days.last.minutes, 20);
  });

  test('الأرقام كتتجمع فـ AchievementStats مع السلسلة', () async {
    for (final day in [15, 16, 17]) {
      await repo.recordMinutes(userId: 'u1', minutes: 15, at: DateTime(2026, 12, day, 12));
    }

    final stats = await repo.loadStats(
      userId: 'u1',
      today: DateTime(2026, 12, 17, 22),
    );

    expect(stats.totalMinutes, 45);
    expect(stats.currentStreak, 3);
    expect(stats.studyDaysCount, 3);
  });

  test('عدد الدروس المكمّلة كيتقرا من جدول تقدم الدروس', () async {
    await db.into(db.lessonProgressTable).insert(
          LessonProgressTableCompanion.insert(
            id: 'lp_u1_a',
            userId: 'u1',
            lessonId: 'lsn_a',
            dayNumber: 1,
            startedAt: DateTime(2026, 12, 17),
            lastViewedAt: DateTime(2026, 12, 17),
            status: const Value('completed'),
          ),
        );
    await db.into(db.lessonProgressTable).insert(
          LessonProgressTableCompanion.insert(
            id: 'lp_u1_b',
            userId: 'u1',
            lessonId: 'lsn_b',
            dayNumber: 2,
            startedAt: DateTime(2026, 12, 18),
            lastViewedAt: DateTime(2026, 12, 18),
            status: const Value('in_progress'),
          ),
        );

    expect(await repo.completedLessonsCount('u1'), 1);
  });

  test('دقائق صفر ما كتكتبش صف', () async {
    await repo.recordMinutes(userId: 'u1', minutes: 0, at: DateTime(2026, 12, 19, 9));
    expect(await db.select(db.dailyProgressTable).get(), isEmpty);
  });

  test('تحويل التاريخ كيدور فالجوج الاتجاهات', () {
    expect(StudyProgressRepository.dateYmdOf(DateTime(2026, 1, 5)), '2026-01-05');
    expect(StudyProgressRepository.parseDateYmd('2026-01-05'), DateTime(2026, 1, 5));
    expect(StudyProgressRepository.parseDateYmd('bad'), null);
  });
}
