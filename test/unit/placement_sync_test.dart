import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:befahm/core/enums/cefr_level.dart';
import 'package:befahm/core/enums/placement_status.dart';
import 'package:befahm/core/services/local_session_service.dart';
import 'package:befahm/core/services/supabase_auth_client.dart';
import 'package:befahm/data/repositories/placement_sync.dart';
import 'package:befahm/data/repositories/user_session_repository.dart';

/// نتيجة اختبار تحديد المستوى كتسافر مع الحساب، وكترجع بعد المسح.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late List<Map<String, dynamic>> serverRecords;
  late List<Object?> pushed;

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
          pushed.add(body);
          return (statusCode: 201, body: '');
        },
      );

  setUpAll(() {
    SharedPreferences.setMockInitialValues(<String, Object>{});
  });

  setUp(() {
    serverRecords = [];
    pushed = [];
  });

  test('push sends the finished placement level as one record', () async {
    final session = await LocalSessionService().registerLocalUser(
      displayName: 'موح',
      email: 'push@example.com',
      password: 'secret123',
    );
    final userId = session.profile!.userId;

    await UserSessionRepository().setPlacementStatus(PlacementStatus.completed);
    await LocalSessionService().markPlacementCompleted(CefrLevel.b1);

    final sent = await PlacementSync(client: client())
        .push(account: account, userId: userId);

    expect(sent, 1);
    final records = pushed.single as List<dynamic>;
    final record = records.single as Map<String, dynamic>;
    expect(record['entity_type'], 'placement');
    expect(record['id'], 'placement_$userId');
    expect(record['user_id'], 'a1b2c3');
    final payload = record['payload'] as Map<String, dynamic>;
    expect(payload['finalLevel'], 'B1');
    expect(payload['completedAt'], isNotEmpty);
  });

  test('push sends nothing when the test was not finished', () async {
    final session = await LocalSessionService().registerLocalUser(
      displayName: 'موح',
      email: 'push-none@example.com',
      password: 'secret123',
    );
    // الحالة محفوظة فمفتاح واحد للجهاز: كنرجعوها «ما بداش» قبل الفحص.
    await UserSessionRepository().setPlacementStatus(PlacementStatus.notStarted);

    final sent = await PlacementSync(client: client())
        .push(account: account, userId: session.profile!.userId);

    expect(sent, 0);
    expect(pushed, isEmpty);
  });

  test('pull restores the level on a device that never did the test',
      () async {
    final session = await LocalSessionService().registerLocalUser(
      displayName: 'موح',
      email: 'pull@example.com',
      password: 'secret123',
    );
    final userId = session.profile!.userId;
    await UserSessionRepository().setPlacementStatus(PlacementStatus.notStarted);

    serverRecords = [
      {
        'id': 'placement_$userId',
        'entity_type': 'placement',
        'payload': {
          'finalLevel': 'B2',
          'completedAt': '2026-12-10T09:00:00.000Z',
        },
      },
    ];

    final applied = await PlacementSync(client: client())
        .pull(account: account, userId: userId);

    expect(applied, isTrue);
    expect(
      await UserSessionRepository().getPlacementStatus(),
      PlacementStatus.completed,
    );
    final profile = await LocalSessionService().getUserProfile(userId);
    expect(profile!.placementCompleted, isTrue);
    expect(profile.currentCefrLevel, CefrLevel.b2);
  });

  test('pull never touches a device that already finished the test', () async {
    final session = await LocalSessionService().registerLocalUser(
      displayName: 'موح',
      email: 'pull-done@example.com',
      password: 'secret123',
    );
    final userId = session.profile!.userId;
    await UserSessionRepository().setPlacementStatus(PlacementStatus.completed);
    await LocalSessionService().markPlacementCompleted(CefrLevel.a2);

    serverRecords = [
      {
        'id': 'placement_$userId',
        'entity_type': 'placement',
        'payload': {'finalLevel': 'C1'},
      },
    ];

    final applied = await PlacementSync(client: client())
        .pull(account: account, userId: userId);

    expect(applied, isFalse);
    final profile = await LocalSessionService().getUserProfile(userId);
    expect(profile!.currentCefrLevel, CefrLevel.a2);
  });
}
