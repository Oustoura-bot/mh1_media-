import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:befahm/core/services/supabase_auth_client.dart';
import 'package:befahm/data/datasources/local/drift/app_database.dart';
import 'package:befahm/data/repositories/supabase_progress_sync.dart';

/// مزامنة التقدم مع Supabase: الرفع والجلب بلا شبكة حقيقية.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late AppDatabase db;
  late List<({String method, Uri uri, Object? body})> calls;
  late List<Map<String, dynamic>> serverRecords;

  SupabaseAuthClient client() => SupabaseAuthClient(
        baseUrl: 'https://example.supabase.co',
        anonKey: 'anon-key',
        httpFn: (uri, method, headers, body, timeout) async {
          calls.add((method: method, uri: uri, body: body));
          if (method == 'GET') {
            return (statusCode: 200, body: jsonEncode(serverRecords));
          }
          return (statusCode: 201, body: '');
        },
      );

  const account = SupabaseAccount(
    userId: 'a1b2c3',
    email: 'mouh@example.com',
    accessToken: 'token-123',
  );

  setUp(() async {
    db = AppDatabase(NativeDatabase.memory());
    calls = [];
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

  test('push sends one record per lesson with the account user id', () async {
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

    final sent = await SupabaseProgressSync(db, client: client())
        .push(account: account, userId: 'u1');

    expect(sent, 1);
    expect(calls.single.method, 'POST');
    expect(calls.single.uri.query, contains('on_conflict=user_id,id'));
    final body = calls.single.body as List<dynamic>;
    final record = body.single as Map<String, dynamic>;
    expect(record['id'], 'progress_lsn_tr_01');
    expect(record['entity_type'], 'progress');
    expect(record['user_id'], 'a1b2c3');
    final payload = record['payload'] as Map<String, dynamic>;
    expect(payload['lessonId'], 'lsn_tr_01');
    expect(payload['attempts'], 2);
  });

  test('push does nothing when there is no local progress', () async {
    final sent = await SupabaseProgressSync(db, client: client())
        .push(account: account, userId: 'u1');
    expect(sent, 0);
    expect(calls, isEmpty);
  });

  test('pull writes the server rows into the local table', () async {
    serverRecords = [
      {
        'id': 'progress_lsn_fb_01',
        'entity_type': 'progress',
        'payload': {
          'lessonId': 'lsn_fb_01',
          'dayNumber': 4,
          'mastery': 0.6,
          'bestScore': 0.9,
          'attempts': 3,
          'status': 'in_progress',
          'lastViewedAt': '2026-12-18T10:00:00.000Z',
        },
      },
      {
        'id': 'settings_1',
        'entity_type': 'settings',
        'payload': {'theme': 'dark'},
      },
    ];

    final applied = await SupabaseProgressSync(db, client: client())
        .pull(account: account, userId: 'u1');

    expect(applied, 1);
    final row = await (db.select(db.lessonProgressTable)
          ..where((t) => t.userId.equals('u1')))
        .getSingle();
    expect(row.lessonId, 'lsn_fb_01');
    expect(row.attemptsCount, 3);
    expect(row.score, closeTo(0.9, 0.001));
    expect(row.masteryScore, closeTo(0.6, 0.001));
    expect(row.dayNumber, 4);
  });

  test('a second pull overwrites the same row instead of duplicating it',
      () async {
    serverRecords = [
      {
        'id': 'progress_lsn_fb_01',
        'entity_type': 'progress',
        'payload': {
          'lessonId': 'lsn_fb_01',
          'dayNumber': 4,
          'mastery': 0.6,
          'bestScore': 0.9,
          'attempts': 3,
          'lastViewedAt': '2026-12-18T10:00:00.000Z',
        },
      },
    ];

    final sync = SupabaseProgressSync(db, client: client());
    await sync.pull(account: account, userId: 'u1');
    serverRecords = [
      {
        'id': 'progress_lsn_fb_01',
        'entity_type': 'progress',
        'payload': {
          'lessonId': 'lsn_fb_01',
          'dayNumber': 4,
          'mastery': 0.95,
          'bestScore': 1.0,
          'attempts': 5,
          'lastViewedAt': '2026-12-19T10:00:00.000Z',
        },
      },
    ];
    await sync.pull(account: account, userId: 'u1');

    final rows = await (db.select(db.lessonProgressTable)
          ..where((t) => t.userId.equals('u1')))
        .get();
    expect(rows.length, 1);
    expect(rows.single.attemptsCount, 5);
    expect(rows.single.masteryScore, closeTo(0.95, 0.001));
  });
}
