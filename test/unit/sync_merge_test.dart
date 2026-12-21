import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:befahm/core/services/supabase_auth_client.dart';
import 'package:befahm/data/datasources/local/drift/app_database.dart';
import 'package:befahm/data/repositories/supabase_progress_sync.dart';

/// دمج التقدم الجاي من السيرفر: «الأكبر كيربح» فكل خانة.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late AppDatabase db;
  late List<Map<String, dynamic>> serverRecords;

  const account = SupabaseAccount(
    userId: 'a1b2c3',
    email: 'mouh@example.com',
    accessToken: 'token-123',
  );

  SupabaseAuthClient client() => SupabaseAuthClient(
        baseUrl: 'https://example.supabase.co',
        anonKey: 'anon-key',
        httpFn: (uri, method, headers, body, timeout) async {
          if (method == 'GET') {
            return (statusCode: 200, body: jsonEncode(serverRecords));
          }
          return (statusCode: 201, body: '');
        },
      );

  setUp(() async {
    db = AppDatabase(NativeDatabase.memory());
    serverRecords = [];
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

  Future<void> seedLessonProgress({
    required double mastery,
    required double score,
    required int attempts,
    DateTime? lastViewedAt,
  }) async {
    await db.into(db.lessonProgressTable).insertOnConflictUpdate(
          LessonProgressTableCompanion.insert(
            id: 'lp_u1_lsn_01',
            userId: 'u1',
            lessonId: 'lsn_01',
            dayNumber: 2,
            startedAt: DateTime(2026, 12, 18),
            lastViewedAt: lastViewedAt ?? DateTime(2026, 12, 19, 10),
            score: Value(score),
            masteryScore: Value(mastery),
            attemptsCount: Value(attempts),
            status: const Value('in_progress'),
          ),
        );
  }

  Map<String, dynamic> lessonRecord({
    required double mastery,
    required double score,
    required int attempts,
    String lastViewedAt = '2026-12-18T10:00:00.000Z',
  }) =>
      {
        'id': 'progress_lsn_01',
        'entity_type': 'progress',
        'payload': {
          'lessonId': 'lsn_01',
          'dayNumber': 2,
          'mastery': mastery,
          'bestScore': score,
          'attempts': attempts,
          'status': 'in_progress',
          'lastViewedAt': lastViewedAt,
        },
      };

  test('a server row older than the device never lowers local progress',
      () async {
    await seedLessonProgress(mastery: 0.9, score: 0.95, attempts: 5);
    serverRecords = [
      lessonRecord(mastery: 0.4, score: 0.5, attempts: 2),
    ];

    await SupabaseProgressSync(db, client: client())
        .pull(account: account, userId: 'u1');

    final row = await (db.select(db.lessonProgressTable)
          ..where((t) => t.userId.equals('u1')))
        .getSingle();
    expect(row.masteryScore, closeTo(0.9, 0.001));
    expect(row.score, closeTo(0.95, 0.001));
    expect(row.attemptsCount, 5);
  });

  test('a newer server row raises the local values', () async {
    await seedLessonProgress(mastery: 0.3, score: 0.4, attempts: 1);
    serverRecords = [
      lessonRecord(
        mastery: 0.8,
        score: 0.85,
        attempts: 4,
        lastViewedAt: '2026-12-20T10:00:00.000Z',
      ),
    ];

    await SupabaseProgressSync(db, client: client())
        .pull(account: account, userId: 'u1');

    final row = await (db.select(db.lessonProgressTable)
          ..where((t) => t.userId.equals('u1')))
        .getSingle();
    expect(row.masteryScore, closeTo(0.8, 0.001));
    expect(row.score, closeTo(0.85, 0.001));
    expect(row.attemptsCount, 4);
  });

  test('a server row for an unknown lesson is created locally', () async {
    serverRecords = [
      lessonRecord(mastery: 0.5, score: 0.6, attempts: 2),
    ];

    await SupabaseProgressSync(db, client: client())
        .pull(account: account, userId: 'u1');

    final row = await (db.select(db.lessonProgressTable)
          ..where((t) => t.userId.equals('u1')))
        .getSingle();
    expect(row.lessonId, 'lsn_01');
    expect(row.attemptsCount, 2);
  });

  group('leitner cards', () {
    Future<void> seedWord(String wordId) async {
      await db.into(db.hobbiesTable).insertOnConflictUpdate(
            HobbiesTableCompanion.insert(
              id: 'hb_1',
              key: 'general',
              nameAr: 'عام',
              nameEn: 'General',
              icon: 'star',
            ),
          );
      await db.into(db.lessonsTable).insertOnConflictUpdate(
            LessonsTableCompanion.insert(
              id: 'lsn_01',
              hobbyId: 'hb_1',
              unitNumber: 1,
              lessonNumber: 1,
              titleAr: 'الدرس',
              titleEn: 'Lesson',
              cefrLevel: 'a1',
              targetSkill: 'vocab',
            ),
          );
      await db.into(db.vocabularyItemsTable).insertOnConflictUpdate(
            VocabularyItemsTableCompanion.insert(
              id: wordId,
              lessonId: 'lsn_01',
              wordEn: 'passport',
              meaningAr: 'جواز السفر',
              exampleSentenceEn: 'My passport is here.',
              exampleSentenceAr: 'جواز السفر ديالي هنا.',
            ),
          );
    }

    Map<String, dynamic> cardRecord({
      required String wordId,
      required int box,
      required int reps,
      String lastReviewedAt = '2026-12-20T09:00:00.000Z',
    }) =>
        {
          'id': 'leitner_$wordId',
          'entity_type': 'leitner',
          'payload': {
            'vocabularyItemId': wordId,
            'hobbyId': 'general',
            'boxNumber': box,
            'intervalDays': box * 2,
            'easeFactor': 2.5,
            'repetitionCount': reps,
            'failureCount': 0,
            'lastReviewedAt': lastReviewedAt,
            'nextReviewAt': '2026-12-25T09:00:00.000Z',
            'currentContextEn': 'travel',
          },
        };

    test('a card further along on the server wins', () async {
      await seedWord('voc_1');
      await db.into(db.reviewCardsTable).insertOnConflictUpdate(
            ReviewCardsTableCompanion.insert(
              id: 'rc_u1_voc_1',
              userId: 'u1',
              vocabularyItemId: 'voc_1',
              hobbyId: 'general',
              lastReviewedAt: DateTime.utc(2026, 12, 18, 9),
              nextReviewAt: DateTime.utc(2026, 12, 19, 9),
              boxNumber: const Value(1),
              intervalDays: const Value(1),
              repetitionCount: const Value(1),
            ),
          );

      serverRecords = [cardRecord(wordId: 'voc_1', box: 3, reps: 4)];

      final applied = await SupabaseProgressSync(db, client: client())
          .pull(account: account, userId: 'u1');

      expect(applied, 1);
      final card = await (db.select(db.reviewCardsTable)
            ..where((t) => t.userId.equals('u1')))
          .getSingle();
      expect(card.boxNumber, 3);
      expect(card.intervalDays, 6);
      expect(card.repetitionCount, 4);
    });

    test('a card behind the device does not regress it', () async {
      await seedWord('voc_1');
      await db.into(db.reviewCardsTable).insertOnConflictUpdate(
            ReviewCardsTableCompanion.insert(
              id: 'rc_u1_voc_1',
              userId: 'u1',
              vocabularyItemId: 'voc_1',
              hobbyId: 'general',
              lastReviewedAt: DateTime.utc(2026, 12, 20, 9),
              nextReviewAt: DateTime.utc(2026, 12, 26, 9),
              boxNumber: const Value(4),
              intervalDays: const Value(8),
              repetitionCount: const Value(6),
            ),
          );

      serverRecords = [cardRecord(wordId: 'voc_1', box: 2, reps: 2)];

      await SupabaseProgressSync(db, client: client())
          .pull(account: account, userId: 'u1');

      final card = await (db.select(db.reviewCardsTable)
            ..where((t) => t.userId.equals('u1')))
          .getSingle();
      expect(card.boxNumber, 4);
      expect(card.repetitionCount, 6);
    });

    test('a card for a word missing from the content is skipped', () async {
      serverRecords = [cardRecord(wordId: 'voc_unknown', box: 3, reps: 4)];

      final applied = await SupabaseProgressSync(db, client: client())
          .pull(account: account, userId: 'u1');

      expect(applied, 0);
      final cards = await db.select(db.reviewCardsTable).get();
      expect(cards, isEmpty);
    });
  });
}
