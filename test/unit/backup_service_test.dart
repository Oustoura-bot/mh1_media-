import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:befahm/data/datasources/local/drift/app_database.dart';
import 'package:befahm/data/repositories/backup_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// النسخة الاحتياطية: تصدير كامل، تحقق، واستيراد بلا سيرفر.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late AppDatabase db;
  late BackupService service;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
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

  /// المحتوى (هواية، درس، كلمة) كيجي مع التطبيق وكيتم استعمالو فالمفاتيح الأجنبية.
  Future<void> seedContent(AppDatabase target) async {
    await target.into(target.hobbiesTable).insert(
          HobbiesTableCompanion.insert(
            id: 'travel',
            key: 'travel',
            nameAr: 'السفر',
            nameEn: 'Travel',
            icon: 'flight',
          ),
          mode: InsertMode.insertOrIgnore,
        );
    await target.into(target.lessonsTable).insert(
          LessonsTableCompanion.insert(
            id: 'lsn_tr_01',
            hobbyId: 'travel',
            unitNumber: 1,
            lessonNumber: 1,
            titleAr: 'فالمطار',
            titleEn: 'At the airport',
            cefrLevel: 'A1',
            targetSkill: 'vocabulary',
          ),
          mode: InsertMode.insertOrIgnore,
        );
    await target.into(target.vocabularyItemsTable).insert(
          VocabularyItemsTableCompanion.insert(
            id: 'passport',
            lessonId: 'lsn_tr_01',
            wordEn: 'passport',
            meaningAr: 'باسبورت',
            exampleSentenceEn: 'Show me your passport.',
            exampleSentenceAr: 'وريني الباسبورت.',
          ),
          mode: InsertMode.insertOrIgnore,
        );
  }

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

  Future<void> seedReviewAndDictionary() async {
    await seedContent(db);
    await db.into(db.reviewCardsTable).insert(
          ReviewCardsTableCompanion.insert(
            id: 'rc_u1_passport',
            userId: 'u1',
            vocabularyItemId: 'passport',
            hobbyId: 'travel',
            lastReviewedAt: DateTime(2026, 12, 18),
            nextReviewAt: DateTime(2026, 12, 22),
            boxNumber: const Value(3),
            intervalDays: const Value(8),
            repetitionCount: const Value(4),
          ),
        );
    await db.into(db.masteryResultsTable).insert(
          MasteryResultsTableCompanion.insert(
            id: 'mr_u1_passport',
            userId: 'u1',
            lessonId: 'lsn_tr_01',
            vocabularyItemId: 'passport',
            lastTestedAt: DateTime(2026, 12, 19),
            status: const Value('mastered'),
            attemptsCount: const Value(3),
          ),
        );
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      'ej60_leitner_cards_u1',
      jsonEncode([
        {
          'id': 'card-1',
          'user_id': 'u1',
          'vocabulary_item_id': 'passport',
          'hobby_id': 'travel',
          'box_number': 4,
          'interval_days': 16,
          'ease_factor': 2.5,
          'repetition_count': 5,
          'failure_count': 1,
          'last_reviewed_at': '2026-12-18T09:00:00.000',
          'next_review_at': '2026-12-30T09:00:00.000',
          'current_context_en': 'definition',
          'mastery_state_code': 'recognizes',
        },
      ]),
    );
    await prefs.setString(
      'weak_words_v1',
      jsonEncode([
        {'en': 'passport', 'ar': 'باسبورت', 'wrong': 2, 'streak': 0},
        {'en': 'luggage', 'ar': 'شنطة', 'wrong': 1, 'streak': 1},
      ]),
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

  test('export carries review boxes, mastery and the personal dictionary',
      () async {
    await seedReviewAndDictionary();
    final raw = await service.exportToJson(userId: 'u1');
    final decoded = jsonDecode(raw) as Map<String, dynamic>;

    expect((decoded['reviewCards'] as List).length, 1);
    expect((decoded['masteryResults'] as List).length, 1);
    final prefs = decoded['prefs'] as Map;
    expect(prefs.containsKey('ej60_leitner_cards_u1'), isTrue);
    expect(prefs.containsKey('weak_words_v1'), isTrue);
    // الأسرار والتوكن ما كيتصدروش.
    expect(prefs.keys.any((k) => k.toString().startsWith('ej60_sync_')), isFalse);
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

  test('a bad day inside an otherwise valid file is refused', () {
    final raw = jsonEncode({
      'format': BackupService.formatName,
      'version': BackupService.formatVersion,
      'lessonProgress': [],
      'dailyProgress': [
        {'dateYmd': '19-12-2026', 'minutesSpent': 10},
      ],
    });
    expect(BackupService.validate(raw), contains('بتاريخ ماشي صحيح'));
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
    expect(rows.single.userId, 'u2');
    expect(rows.single.attemptsCount, 2);
    expect(rows.single.masteryScore, closeTo(0.75, 0.001));
  });

  test('a full round trip keeps the boxes, the words and the dictionary',
      () async {
    await seedReviewAndDictionary();
    final raw = await service.exportToJson(userId: 'u1');

    final fresh = AppDatabase(NativeDatabase.memory());
    addTearDown(fresh.close);
    await seedContent(fresh);
    SharedPreferences.setMockInitialValues({});

    final result =
        await BackupService(fresh).importFromJson(raw: raw, userId: 'u2');

    expect(result.ok, isTrue);
    expect(result.reviewCardsRestored, 1);
    expect(result.wordsRestored, 2);

    final cards = await fresh.select(fresh.reviewCardsTable).get();
    expect(cards.single.boxNumber, 3);
    expect(cards.single.repetitionCount, 4);

    final prefs = await SharedPreferences.getInstance();
    final leitner = prefs.getString('ej60_leitner_cards_u2');
    expect(leitner, isA<String>());
    expect(leitner, contains('"box_number":4'));
    expect(leitner, isNot(contains('u1')));
    final dictionary = prefs.getString('weak_words_v1');
    expect(dictionary, contains('passport'));
    expect(dictionary, contains('luggage'));
  });

  test('a broken file changes nothing at all', () async {
    await seedProgress();
    final raw = await service.exportToJson(userId: 'u1');
    final decoded = jsonDecode(raw) as Map<String, dynamic>;
    // سطر نتيجة كيشير لمحاولة ما كايناش: قاعدة البيانات كترفض، والتراكنز كترجع.
    decoded['skillScores'] = [
      {
        'id': 'ss_ghost',
        'attemptId': 'qa_that_does_not_exist',
        'skillType': 'vocabulary',
        'scorePercentage': 0.9,
      },
    ];
    final broken = jsonEncode(decoded);

    final fresh = AppDatabase(NativeDatabase.memory());
    addTearDown(fresh.close);
    final result =
        await BackupService(fresh).importFromJson(raw: broken, userId: 'u2');

    expect(result.ok, isFalse);
    expect(result.messageAr, contains('ما تبدّل حتى شي'));
    final lessons = await fresh.select(fresh.lessonProgressTable).get();
    expect(lessons, isEmpty);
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
