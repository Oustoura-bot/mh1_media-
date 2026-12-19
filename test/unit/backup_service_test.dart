import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:befahm/data/datasources/local/drift/app_database.dart';
import 'package:befahm/data/repositories/backup_service.dart';

/// النسخة الاحتياطية: تصدير، تحقق، واستيراد بلا سيرفر.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late AppDatabase db;
  late BackupService service;

  setUp(() async {
    db = AppDatabase(NativeDatabase.memory());
    service = BackupService(db);
    await db.into(db.userProfilesTable).insert(
          UserProfilesTableCompanion.insert(
            id: 'u1',
            createdAt: DateTime(2026, 12, 1),
            lastActiveAt: DateTime(2026, 12, 19),
            displayName: const Value('Mouh'),
          ),
        );
  });

  tearDown(() async {
    await db.close();
  });

  Future<void> seedProgress() async {
    await db.into(db.lessonProgressTable).insert(
          LessonProgressTableCompanion.insert(
            id: 'lp_u1_lsn_tr_01',
            userId: 'u1',
            lessonId: 'lsn_tr_01',
            dayNumber: 3,
            startedAt: DateTime(2026, 12, 19, 9),
            lastViewedAt: DateTime(2026, 12, 19, 10),
            score: const Value(0.8),
            masteryScore: const Value(0.75),
            attemptsCount: const Value(2),
          ),
        );
    await db.into(db.dailyProgressTable).insert(
          DailyProgressTableCompanion.insert(
            id: 'dp_u1_2026-12-19',
            userId: 'u1',
            dateYmd: '2026-12-19',
            minutesSpent: const Value(12),
            masteryScoreAvg: const Value(0.75),
          ),
        );
  }

  test('export carries the profile, the lessons and the days', () async {
    await seedProgress();
    final raw = await service.exportToJson(userId: 'u1');
    final decoded = jsonDecode(raw) as Map<String, dynamic>;

    expect(decoded['format'], BackupService.formatName);
    expect(decoded['version'], BackupService.formatVersion);
    expect((decoded['profile'] as Map)['displayName'], 'Mouh');
    expect((decoded['lessonProgress'] as List).length, 1);
    expect((decoded['dailyProgress'] as List).length, 1);
    expect(BackupService.validate(raw) == null, isTrue);
  });

  test('a file from another app is refused with a clear message', () {
    expect(BackupService.validate('{"hello": 1}'), contains('ماشي نسخة'));
    expect(BackupService.validate('not json'), contains('JSON'));
    expect(BackupService.validate(''), contains('خاوي'));
  });

  test('a newer format version is refused', () {
    final raw = jsonEncode({
      'format': BackupService.formatName,
      'version': BackupService.formatVersion + 1,
      'lessonProgress': [],
    });
    expect(BackupService.validate(raw), contains('ماشي مدعومة'));
  });

  test('import restores the progress into a fresh database', () async {
    await seedProgress();
    final raw = await service.exportToJson(userId: 'u1');

    final fresh = AppDatabase(NativeDatabase.memory());
    addTearDown(fresh.close);
    await fresh.into(fresh.userProfilesTable).insert(
          UserProfilesTableCompanion.insert(
            id: 'u2',
            createdAt: DateTime(2026, 12, 1),
            lastActiveAt: DateTime(2026, 12, 19),
          ),
        );

    final result =
        await BackupService(fresh).importFromJson(raw: raw, userId: 'u2');

    expect(result.ok, isTrue);
    expect(result.lessonsRestored, 1);
    expect(result.daysRestored, 1);

    final rows = await fresh.select(fresh.lessonProgressTable).get();
    expect(rows.single.lessonId, 'lsn_tr_01');
    expect(rows.single.attemptsCount, 2);
    expect(rows.single.masteryScore, closeTo(0.75, 0.001));
  });

  test('importing the same file twice does not duplicate rows', () async {
    await seedProgress();
    final raw = await service.exportToJson(userId: 'u1');

    await service.importFromJson(raw: raw, userId: 'u1');
    await service.importFromJson(raw: raw, userId: 'u1');

    final rows = await db.select(db.lessonProgressTable).get();
    expect(rows.length, 1);
  });
}
