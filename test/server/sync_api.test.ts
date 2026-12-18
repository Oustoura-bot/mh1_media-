import test from 'node:test';
import assert from 'node:assert/strict';
import { getJson, makeRecord, postJson, withServer } from './api_helpers';

for (const driver of ['sqlite', 'json'] as const) {
  test(`[${driver}] registers a device and stores a synced record`, async () => {
    await withServer(driver, async ({ base }) => {
      const device = await postJson(`${base}/api/device/register`, {});
      assert.equal(device.status, 201);
      assert.equal(device.json.success, true);
      assert.ok(device.json.deviceToken.length >= 32);

      const sync = await postJson(
        `${base}/api/sync`,
        { records: [makeRecord()], clientTime: '2026-12-13T10:00:05.000Z' },
        { Authorization: `Bearer ${device.json.deviceToken}` },
      );
      assert.equal(sync.status, 200);
      assert.equal(sync.json.success, true);
      assert.equal(sync.json.applied, 1);
      assert.equal(sync.json.storedRecords, 1);
      assert.deepEqual(sync.json.conflicts, []);
    });
  });

  test(`[${driver}] rejects sync without a valid device token`, async () => {
    await withServer(driver, async ({ base }) => {
      const noToken = await postJson(`${base}/api/sync`, { records: [makeRecord()] });
      assert.equal(noToken.status, 401);
      assert.equal(noToken.json.success, false);

      const badToken = await postJson(
        `${base}/api/sync`,
        { records: [makeRecord()] },
        { Authorization: 'Bearer not-a-real-device-token-000000' },
      );
      assert.equal(badToken.status, 401);
    });
  });

  test(`[${driver}] rejects invalid sync payloads with 400`, async () => {
    await withServer(driver, async ({ base }) => {
      const device = await postJson(`${base}/api/device/register`, {});
      const auth = { Authorization: `Bearer ${device.json.deviceToken}` };

      const cases: Array<[string, unknown]> = [
        ['missing records', {}],
        ['empty records', { records: [] }],
        ['bad entity type', { records: [makeRecord({ entityType: 'hacked' })] }],
        ['bad version', { records: [makeRecord({ version: 0 })] }],
        ['bad updatedAt', { records: [makeRecord({ updatedAt: 'yesterday' })] }],
        ['missing payload', { records: [makeRecord({ payload: 'nope' })] }],
        [
          'duplicate ids',
          { records: [makeRecord(), makeRecord({ version: 2 })] },
        ],
        [
          'oversized payload',
          { records: [makeRecord({ payload: { blob: 'x'.repeat(20000) } })] },
        ],
      ];

      for (const [label, body] of cases) {
        const response = await postJson(`${base}/api/sync`, body, auth);
        assert.equal(response.status, 400, `${label} should be rejected`);
        assert.equal(response.json.success, false);
      }
    });
  });

  test(`[${driver}] keeps the newer server version and returns it to the client`, async () => {
    await withServer(driver, async ({ base }) => {
      const device = await postJson(`${base}/api/device/register`, {});
      const auth = { Authorization: `Bearer ${device.json.deviceToken}` };

      await postJson(
        `${base}/api/sync`,
        { records: [makeRecord({ version: 5, payload: { xpPoints: 90, completedDaysCount: 9 } })] },
        auth,
      );

      const stale = await postJson(
        `${base}/api/sync`,
        { records: [makeRecord({ version: 2, payload: { xpPoints: 5, completedDaysCount: 1 } })] },
        auth,
      );
      assert.equal(stale.status, 200);
      assert.equal(stale.json.applied, 0);
      assert.equal(stale.json.conflicts.length, 1);
      assert.equal(stale.json.conflicts[0].reason, 'server-newer');
      assert.equal(stale.json.records[0].version, 5);
      assert.equal(stale.json.records[0].payload.xpPoints, 90);
    });
  });

  test(`[${driver}] treats a retried record as accepted, not as a conflict`, async () => {
    await withServer(driver, async ({ base }) => {
      const device = await postJson(`${base}/api/device/register`, {});
      const auth = { Authorization: `Bearer ${device.json.deviceToken}` };
      const record = makeRecord({ version: 2, payload: { xpPoints: 30, completedDaysCount: 2 } });

      const first = await postJson(`${base}/api/sync`, { records: [record] }, auth);
      assert.equal(first.json.applied, 1);

      // نفس السجل بالضبط: رد الخادم الأول ضاع قبل ما يوصل للعميل، فكيعاود يبعثو.
      const retry = await postJson(`${base}/api/sync`, { records: [record] }, auth);
      assert.equal(retry.status, 200);
      assert.equal(retry.json.success, true);
      assert.equal(retry.json.applied, 0);
      assert.equal(retry.json.duplicates, 1);
      assert.deepEqual(retry.json.conflicts, []);
      assert.deepEqual(retry.json.records, []);
      assert.equal(retry.json.storedRecords, 1);
    });
  });

  test(`[${driver}] never lowers cumulative progress when accepting a newer version`, async () => {
    await withServer(driver, async ({ base }) => {
      const device = await postJson(`${base}/api/device/register`, {});
      const auth = { Authorization: `Bearer ${device.json.deviceToken}` };

      await postJson(
        `${base}/api/sync`,
        { records: [makeRecord({ version: 3, payload: { xpPoints: 120, completedDaysCount: 12 } })] },
        auth,
      );
      const higher = await postJson(
        `${base}/api/sync`,
        { records: [makeRecord({ version: 4, payload: { xpPoints: 40, completedDaysCount: 2, lastLesson: 'lsn_bs_05' } })] },
        auth,
      );
      assert.equal(higher.json.applied, 1);

      // نقرأ النسخة المخزنة عبر إرسال نسخة أقدم → يعيدها الخادم في records
      const readBack = await postJson(
        `${base}/api/sync`,
        { records: [makeRecord({ version: 1 })] },
        auth,
      );
      const stored = readBack.json.records[0];
      assert.equal(stored.version, 4);
      assert.equal(stored.payload.xpPoints, 120, 'xpPoints must never decrease');
      assert.equal(stored.payload.completedDaysCount, 12, 'completedDaysCount must never decrease');
      assert.equal(stored.payload.lastLesson, 'lsn_bs_05', 'newer fields are kept');
    });
  });

  test(`[${driver}] scopes data by device token, so a forged userId cannot reach another device`, async () => {
    await withServer(driver, async ({ base, storage }) => {
      const deviceA = await postJson(`${base}/api/device/register`, {});
      const deviceB = await postJson(`${base}/api/device/register`, {});
      const authA = { Authorization: `Bearer ${deviceA.json.deviceToken}` };
      const authB = { Authorization: `Bearer ${deviceB.json.deviceToken}` };

      await postJson(
        `${base}/api/sync`,
        { records: [makeRecord({ userId: 'victim-user', version: 7, payload: { xpPoints: 500 } })] },
        authA,
      );

      // جهاز آخر ينتحل نفس userId: يجب ألا يرى أو يعدّل سجلات الجهاز الأول
      const forged = await postJson(
        `${base}/api/sync`,
        { records: [makeRecord({ userId: 'victim-user', version: 9, payload: { xpPoints: 1 } })] },
        authB,
      );
      assert.equal(forged.json.applied, 1);
      assert.deepEqual(forged.json.conflicts, []);

      const deviceARead = await postJson(
        `${base}/api/sync`,
        { records: [makeRecord({ version: 1 })] },
        authA,
      );
      assert.equal(deviceARead.json.records[0].version, 7);
      assert.equal(deviceARead.json.records[0].payload.xpPoints, 500);
      assert.equal(storage.countRecords(deviceA.json.deviceId), 1);
      assert.equal(storage.countRecords(deviceB.json.deviceId), 1);
    });
  });

  test(`[${driver}] exposes a health endpoint naming the storage driver`, async () => {
    await withServer(driver, async ({ base }) => {
      const health = await getJson(`${base}/api/health`);
      assert.equal(health.status, 200);
      assert.equal(health.json.success, true);
      assert.equal(health.json.storage, driver);
    });
  });
}
