import 'dart:convert';
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';

import '../../lib/core/services/supabase_auth_client.dart';
import '../../lib/data/repositories/challenge_service.dart';

typedef _Call = ({String url, String method, Map<String, dynamic>? body});

void main() {
  const account = SupabaseAccount(
    userId: 'user-1',
    email: '',
    accessToken: 'token-1',
    refreshToken: 'refresh-1',
  );

  ChallengeService build(
    List<_Call> calls,
    Future<({int statusCode, String body})> Function(_Call call) handler,
  ) {
    return ChallengeService(
      baseUrl: 'https://project.supabase.co',
      anonKey: 'anon',
      httpFn: (uri, method, headers, body, timeout) {
        final call = (
          url: uri.toString(),
          method: method,
          body: body is Map<String, dynamic> ? body : null,
        );
        calls.add(call);
        return handler(call);
      },
    );
  }

  test('create goes through the rpc and sends the code and the name', () async {
    final calls = <_Call>[];
    final service = build(calls, (call) async {
      return (
        statusCode: 200,
        body: jsonEncode([
          {'id': 'c1', 'code': call.body!['p_code'], 'created_by': 'user-1'}
        ]),
      );
    });

    final challenge = await service.create(
      account: account,
      displayName: 'موح',
      random: Random(3),
    );

    expect(calls.single.url, 'https://project.supabase.co/rest/v1/rpc/create_challenge');
    expect(calls.single.method, 'POST');
    expect(calls.single.body!['p_display_name'], 'موح');
    expect((calls.single.body!['p_code'] as String).length, 6);
    expect(challenge.id, 'c1');
    expect(challenge.code, calls.single.body!['p_code']);
  });

  test('create retries with another code when the code is taken', () async {
    final calls = <_Call>[];
    var attempt = 0;
    final service = build(calls, (call) async {
      attempt++;
      if (attempt == 1) {
        return (statusCode: 409, body: '{"code":"23505"}');
      }
      return (
        statusCode: 200,
        body: jsonEncode([
          {'id': 'c2', 'code': call.body!['p_code'], 'created_by': 'user-1'}
        ]),
      );
    });

    final challenge = await service.create(
      account: account,
      displayName: 'موح',
      random: Random(9),
    );

    expect(calls.length, 2);
    expect(challenge.id, 'c2');
  });

  test('join sends the code in upper case and fails clearly when it is unknown', () async {
    final calls = <_Call>[];
    final service = build(calls, (call) async => (statusCode: 200, body: '[]'));

    await expectLater(
      service.joinByCode(account: account, code: 'ab12cd', displayName: 'موح'),
      throwsA(isA<SupabaseAuthException>()),
    );
    expect(calls.single.url, 'https://project.supabase.co/rest/v1/rpc/join_challenge');
    expect(calls.single.body!['p_code'], 'AB12CD');
  });

  test('join rejects a code that is not six characters before any request', () async {
    final calls = <_Call>[];
    final service = build(calls, (call) async => (statusCode: 200, body: '[]'));

    await expectLater(
      service.joinByCode(account: account, code: 'abc', displayName: 'موح'),
      throwsA(isA<SupabaseAuthException>()),
    );
    expect(calls, isEmpty);
  });

  test('minutes are pushed for the Monday of the week', () async {
    final calls = <_Call>[];
    final service = build(calls, (call) async => (statusCode: 204, body: ''));

    // 19 Dec 2026 is a Saturday, so the week starts on Monday 14 Dec.
    await service.pushMinutes(
      account: account,
      challengeId: 'c1',
      week: DateTime(2026, 12, 19),
      minutes: 42,
    );

    expect(calls.single.url, 'https://project.supabase.co/rest/v1/rpc/set_challenge_minutes');
    expect(calls.single.body!['p_week_start'], '2026-12-14');
    expect(calls.single.body!['p_minutes'], 42);
  });

  test('the leaderboard merges the names with the minutes and ranks them', () async {
    final calls = <_Call>[];
    final service = build(calls, (call) async {
      if (call.url.contains('/challenge_minutes')) {
        return (
          statusCode: 200,
          body: jsonEncode([
            {'user_id': 'a', 'minutes': 30},
            {'user_id': 'b', 'minutes': 45},
          ]),
        );
      }
      return (
        statusCode: 200,
        body: jsonEncode([
          {'user_id': 'a', 'display_name': 'زينب'},
          {'user_id': 'b', 'display_name': 'موح'},
        ]),
      );
    });

    final board = await service.leaderboard(
      account: account,
      challengeId: 'c1',
      week: DateTime(2026, 12, 19),
    );

    expect(board.map((e) => e.displayName).toList(), ['موح', 'زينب']);
    expect(board.first.minutes, 45);
    expect(calls.first.url, contains('week_start=eq.2026-12-14'));
  });

  test('the service is disabled without a url and key', () {
    final service = ChallengeService(baseUrl: '', anonKey: '');
    expect(service.isEnabled, isFalse);
  });
}
