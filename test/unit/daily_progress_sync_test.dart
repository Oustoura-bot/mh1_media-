import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:befahm/core/services/supabase_auth_client.dart';
import 'package:befahm/data/datasources/local/drift/app_database.dart';
import 'package:befahm/data/repositories/supabase_progress_sync.dart';

/// مزامنة الأيام الدراسية (دقائق/سلسلة) مع الحساب، بلا شبكة حقيقية.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late AppDatabase db;
  late List<({String method, Uri uri, Object? body})> calls;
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
          calls.add((method: method, uri: uri, body: body));
          if (method == 'GET') {
            return (statusCode: 200, body: jsonEncode(serverRecords));
          }
          return (statusCode: 201, body: '');
        },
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

  Future<void> seedDay(String ymd, int minutes) async {
    await db.into(db.dailyProgressTable).insert(
          DailyProgressTableCompanion.insert(
            id: 'dp_u1_$ymd',
            userId: 'u1',
            dateYmd: ymd,
            minutesSpent: Value(minutes),
            lessonsCompletedCount: const Value(1),
          ),
        );
  }

  test('push كيرفع الأيام الدراسية بمعرّف خاص ونفس نوع progress', () async {
    await seedDay('2026-12-19', 30);

    final sent = await SupabaseProgressSync(db, client: client())
        .push(account: account, userId: 'u1');

    expect(sent, 1);
    final body = calls.single.body as List<dynamic>;
    final record = body.single as Map<String, dynamic>;
    expect(record['id'], 'progress_daily_2026-12-19');
    expect(record['entity_type'], 'progress');
    expect(record['version'], 1 + 300 + 1);
    final payload = record['payload'] as Map<String, dynamic>;
    expect(payload['kind'], 'daily');
    expect(payload['dateYmd'], '2026-12-19');
    expect(payload['minutesSpent'], 30);
  });

  test('push كيرفع الدروس والأيام فنفس الطلب', () async {
    await db.into(db.lessonProgressTable).insert(
          LessonProgressTableCompanion.insert(
            id: 'lp_u1_lsn_1',
            userId: 'u1',
            lessonId: 'lsn_1',
            dayNumber: 2,
            startedAt: DateTime(2026, 12, 19, 9),
            lastViewedAt: DateTime(2026, 12, 19, 10),
          ),
        );
    await seedDay('2026-12-19', 15);

    final sent = await SupabaseProgressSync(db, client: client())
        .push(account: account, userId: 'u1');

    expect(sent, 2);
    final body = calls.single.body as List<dynamic>;
    final ids = body.map((item) => (item as Map<String, dynamic>)['id']).toList();
    expect(ids, containsAll(<String>['progress_lsn_1', 'progress_daily_2026-12-19']));
  });

  test('pull كيدمج اليوم من السيرفر وكياخد الأكبر فقط', () async {
    await seedDay('2026-12-18', 20);
    serverRecords = [
      {
        'id': 'progress_daily_2026-12-18',
        'entity_type': 'progress',
        'payload': {
          'kind': 'daily',
          'dateYmd': '2026-12-18',
          'minutesSpent': 45,
          'lessonsCompleted': 2,
        },
      },
      {
        'id': 'progress_daily_2026-12-17',
        'entity_type': 'progress',
        'payload': {
          'kind': 'daily',
          'dateYmd': '2026-12-17',
          'minutesSpent': 15,
          'lessonsCompleted': 1,
        },
      },
    ];

    final applied = await SupabaseProgressSync(db, client: client())
        .pull(account: account, userId: 'u1');

    expect(applied, 2);
    final rows = await db.select(db.dailyProgressTable).get();
    final byDate = {for (final row in rows) row.dateYmd: row};
    expect(byDate['2026-12-18']!.minutesSpent, 45);
    expect(byDate['2026-12-18']!.lessonsCompletedCount, 2);
    expect(byDate['2026-12-17']!.minutesSpent, 15);
  });

  test('pull ما كينقصش الدقائق المحلية إلا كانو أكبر', () async {
    await seedDay('2026-12-18', 60);
    serverRecords = [
      {
        'id': 'progress_daily_2026-12-18',
        'entity_type': 'progress',
        'payload': {
          'kind': 'daily',
          'dateYmd': '2026-12-18',
          'minutesSpent': 10,
        },
      },
    ];

    final applied = await SupabaseProgressSync(db, client: client())
        .pull(account: account, userId: 'u1');

    expect(applied, 0);
    final row = await db.select(db.dailyProgressTable).getSingle();
    expect(row.minutesSpent, 60);
  });

  test('pull كيتجاهل اليوم بلا تاريخ صالح', () async {
    serverRecords = [
      {
        'id': 'progress_daily_x',
        'entity_type': 'progress',
        'payload': {'kind': 'daily', 'minutesSpent': 15},
      },
    ];

    final applied = await SupabaseProgressSync(db, client: client())
        .pull(account: account, userId: 'u1');

    expect(applied, 0);
    expect(await db.select(db.dailyProgressTable).get(), isEmpty);
  });
}
