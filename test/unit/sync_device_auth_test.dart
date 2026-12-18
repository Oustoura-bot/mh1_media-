import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:befahm/core/services/connectivity_service.dart';
import 'package:befahm/core/services/sync_service.dart';

/// عقد المزامنة الجديد: هوية الجهاز (Bearer token)، ولا مسح للطابور إلا بنجاح حقيقي.
void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  SyncRecord sampleRecord() => SyncRecord(
        id: 'progress-1',
        userId: 'local-1',
        entityType: 'progress',
        payload: const {'xpPoints': 120, 'completedDaysCount': 4},
        version: 3,
        updatedAt: DateTime.parse('2026-12-13T10:00:00.000Z'),
      );

  ConnectivityService online() =>
      ConnectivityService.withProbe(({required timeout}) async => true);

  test('registers a device once and sends its token on every sync', () async {
    var registerCalls = 0;
    String? registerUrl;
    final authHeaders = <String?>[];

    final service = SyncService(
      connectivityService: online(),
      syncUrl: 'https://example.com/api/sync',
      deviceRegister: (uri, payload, timeout, {headers}) async {
        registerCalls += 1;
        registerUrl = uri.toString();
        return (
          statusCode: 201,
          body: jsonEncode({
            'success': true,
            'deviceId': 'dev-1',
            'deviceToken': 'token-0123456789abcdef',
          }),
        );
      },
      syncPost: (uri, payload, timeout, {headers}) async {
        authHeaders.add(headers?['Authorization']);
        return (
          statusCode: 200,
          body: jsonEncode({'success': true, 'applied': 1, 'records': <dynamic>[]}),
        );
      },
    );

    await service.enqueueMutation(sampleRecord());
    final first = await service.syncNow();
    expect(registerUrl, 'https://example.com/api/device/register');
    expect(first.syncedToCloud, isTrue, reason: first.messageAr);
    expect(first.pendingCount, 0);
    expect(authHeaders.single, 'Bearer token-0123456789abcdef');

    await service.enqueueMutation(sampleRecord());
    final second = await service.syncNow();
    expect(second.syncedToCloud, isTrue);
    expect(registerCalls, 1, reason: 'the device token is reused, not re-registered');
    expect(authHeaders.last, 'Bearer token-0123456789abcdef');
  });

  test('keeps the queue when the server does not confirm success', () async {
    final service = SyncService(
      connectivityService: online(),
      syncUrl: 'https://example.com/api/sync',
      deviceRegister: (uri, payload, timeout, {headers}) async => (
        statusCode: 201,
        body: jsonEncode({
          'success': true,
          'deviceId': 'dev-1',
          'deviceToken': 'token-0123456789abcdef',
        }),
      ),
      syncPost: (uri, payload, timeout, {headers}) async =>
          (statusCode: 200, body: jsonEncode({'ok': true})),
    );

    await service.enqueueMutation(sampleRecord());
    final result = await service.syncNow();

    expect(result.syncedToCloud, isFalse);
    expect(result.pendingCount, 1);
    expect(await service.getPendingRecords(), hasLength(1));
  });

  test('keeps local data when the server reports newer records', () async {
    final service = SyncService(
      connectivityService: online(),
      syncUrl: 'https://example.com/api/sync',
      deviceRegister: (uri, payload, timeout, {headers}) async => (
        statusCode: 201,
        body: jsonEncode({
          'success': true,
          'deviceId': 'dev-1',
          'deviceToken': 'token-0123456789abcdef',
        }),
      ),
      syncPost: (uri, payload, timeout, {headers}) async => (
        statusCode: 200,
        body: jsonEncode({
          'success': true,
          'applied': 0,
          'conflicts': [
            {'id': 'progress-1', 'entityType': 'progress', 'reason': 'server-newer'},
          ],
          'records': [
            {
              'id': 'progress-1',
              'entityType': 'progress',
              'version': 9,
              'updatedAt': '2026-12-13T11:00:00.000Z',
              'payload': {'xpPoints': 900, 'completedDaysCount': 20},
            },
          ],
        }),
      ),
    );

    await service.enqueueMutation(sampleRecord());
    final result = await service.syncNow();

    expect(result.syncedToCloud, isTrue);
    expect(result.conflictCount, 1);
    expect(await service.getPendingRecords(), hasLength(1),
        reason: 'local queue is preserved until the conflict is reviewed');
  });

  test('drains the queue once the server accepts the records', () async {
    var syncCall = 0;

    final service = SyncService(
      connectivityService: online(),
      syncUrl: 'https://example.com/api/sync',
      deviceRegister: (uri, payload, timeout, {headers}) async => (
        statusCode: 201,
        body: jsonEncode({
          'success': true,
          'deviceId': 'dev-1',
          'deviceToken': 'token-0123456789abcdef',
        }),
      ),
      syncPost: (uri, payload, timeout, {headers}) async {
        syncCall += 1;
        if (syncCall == 1) {
          // الخادم عندو نسخة أحدث: كيرجعها وكيطلب من العميل يحتفظ بيها.
          return (
            statusCode: 200,
            body: jsonEncode({
              'success': true,
              'applied': 0,
              'conflicts': [
                {'id': 'progress-1', 'entityType': 'progress', 'reason': 'server-newer'},
              ],
              'records': [
                {
                  'id': 'progress-1',
                  'entityType': 'progress',
                  'version': 9,
                  'updatedAt': '2026-12-13T11:00:00.000Z',
                  'payload': {'xpPoints': 900, 'completedDaysCount': 20},
                },
              ],
            }),
          );
        }
        // المرة الثانية: الخادم قبل السجل، ما كاين حتى تعارض.
        return (
          statusCode: 200,
          body: jsonEncode({'success': true, 'applied': 1, 'records': <dynamic>[]}),
        );
      },
    );

    await service.enqueueMutation(sampleRecord());
    final conflicted = await service.syncNow();
    expect(conflicted.conflictCount, 1);
    expect(await service.getPendingRecords(), hasLength(1));

    final drained = await service.syncNow();
    expect(drained.syncedToCloud, isTrue);
    expect(drained.pendingCount, 0);
    expect(drained.conflictCount, 0);
    expect(await service.getPendingRecords(), isEmpty,
        reason: 'the acknowledged record is not retried forever');
  });

  test('fails safely when the device cannot be registered', () async {
    final service = SyncService(
      connectivityService: online(),
      syncUrl: 'https://example.com/api/sync',
      deviceRegister: (uri, payload, timeout, {headers}) async =>
          (statusCode: 500, body: '{"success":false}'),
      syncPost: (uri, payload, timeout, {headers}) async =>
          (statusCode: 200, body: '{"success":true,"records":[]}'),
    );

    await service.enqueueMutation(sampleRecord());
    final result = await service.syncNow();

    expect(result.syncedToCloud, isFalse);
    expect(result.pendingCount, 1);
  });
}
