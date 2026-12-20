import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../lib/core/services/supabase_auth_client.dart';
import '../../lib/data/repositories/challenge_cache.dart';
import '../../lib/data/repositories/challenge_hub.dart';
import '../../lib/data/repositories/challenge_service.dart';

void main() {
  const identity = SupabaseAccount(
    userId: 'user-1',
    email: '',
    accessToken: 'token-1',
    refreshToken: 'refresh-1',
  );

  ChallengeService service({bool enabled = true, List<String>? urls}) {
    return ChallengeService(
      baseUrl: enabled ? 'https://project.supabase.co' : '',
      anonKey: enabled ? 'anon' : '',
      httpFn: (uri, method, headers, body, timeout) async {
        urls?.add(uri.toString());
        if (uri.toString().contains('create_challenge')) {
          return (
            statusCode: 200,
            body: jsonEncode([
              {'id': 'c1', 'code': 'ABC123', 'created_by': 'user-1'}
            ]),
          );
        }
        if (uri.toString().contains('set_challenge_minutes')) {
          return (statusCode: 204, body: '');
        }
        if (uri.toString().contains('/challenge_minutes')) {
          return (
            statusCode: 200,
            body: jsonEncode([
              {'user_id': 'user-1', 'minutes': 45}
            ]),
          );
        }
        return (
          statusCode: 200,
          body: jsonEncode([
            {'user_id': 'user-1', 'display_name': 'موح'}
          ]),
        );
      },
    );
  }

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('create works without any account and stores the challenge', () async {
    var saved = 0;
    final hub = ChallengeHub(
      service: service(),
      auth: SupabaseAuthClient(
        baseUrl: 'https://project.supabase.co',
        anonKey: 'anon',
        httpFn: (uri, method, headers, body, timeout) async => (
          statusCode: 200,
          body: jsonEncode({
            'user': {'id': 'user-1', 'email': ''},
            'access_token': 'token-1',
            'refresh_token': 'refresh-1',
          }),
        ),
      ),
      cache: ChallengeCache(),
      loadAccount: () async => null,
      saveAccount: (account) async => saved++,
      loadDisplayName: () async => 'موح',
      loadWeekMinutes: () async => 45,
    );

    final snapshot = await hub.create();

    expect(snapshot.challenge?.code, 'ABC123');
    expect(snapshot.board.first.minutes, 45);
    expect(snapshot.online, isTrue);
    expect(saved, 1, reason: 'the anonymous device identity is saved once');
    expect((await ChallengeCache().load())?.code, 'ABC123');
  });

  test('an existing identity is reused instead of a new one', () async {
    var saved = 0;
    var anonymousSignIns = 0;
    final hub = ChallengeHub(
      service: service(),
      auth: SupabaseAuthClient(
        baseUrl: 'https://project.supabase.co',
        anonKey: 'anon',
        httpFn: (uri, method, headers, body, timeout) async {
          anonymousSignIns++;
          return (statusCode: 200, body: '{}');
        },
      ),
      cache: ChallengeCache(),
      loadAccount: () async => identity,
      saveAccount: (account) async => saved++,
      loadDisplayName: () async => 'موح',
      loadWeekMinutes: () async => 10,
    );

    final snapshot = await hub.create();

    expect(snapshot.challenge?.code, 'ABC123');
    expect(anonymousSignIns, 0);
    expect(saved, 0);
  });

  test('offline it keeps the local minutes and says so in one line', () async {
    final hub = ChallengeHub(
      service: service(enabled: false),
      cache: ChallengeCache(),
      loadAccount: () async => identity,
      saveAccount: (account) async {},
      loadDisplayName: () async => 'موح',
      loadWeekMinutes: () async => 30,
    );

    final snapshot = await hub.create();

    expect(snapshot.online, isFalse);
    expect(snapshot.challenge, isNull);
    expect(snapshot.myMinutes, 30);
    expect(snapshot.notice, ChallengeHub.offlineLine);
  });

  test('an expired session is renewed and the call is retried once', () async {
    var refreshes = 0;
    var creates = 0;
    final hub = ChallengeHub(
      service: ChallengeService(
        baseUrl: 'https://project.supabase.co',
        anonKey: 'anon',
        httpFn: (uri, method, headers, body, timeout) async {
          creates++;
          if (headers['Authorization'] == 'Bearer token-1') {
            return (statusCode: 401, body: '{"message":"expired"}');
          }
          return (
            statusCode: 200,
            body: jsonEncode([
              {'id': 'c1', 'code': 'ABC123', 'created_by': 'user-1'}
            ]),
          );
        },
      ),
      auth: SupabaseAuthClient(
        baseUrl: 'https://project.supabase.co',
        anonKey: 'anon',
        httpFn: (uri, method, headers, body, timeout) async {
          refreshes++;
          return (
            statusCode: 200,
            body: jsonEncode({
              'user': {'id': 'user-1', 'email': ''},
              'access_token': 'token-2',
              'refresh_token': 'refresh-2',
            }),
          );
        },
      ),
      cache: ChallengeCache(),
      loadAccount: () async => identity,
      saveAccount: (account) async {},
      loadDisplayName: () async => 'موح',
      loadWeekMinutes: () async => 0,
    );

    final snapshot = await hub.create();

    expect(snapshot.challenge?.code, 'ABC123');
    expect(refreshes, 1);
    expect(creates, greaterThanOrEqualTo(2));
  });
}
