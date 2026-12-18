import { Router } from 'express';
import type { Storage } from './storage';
import { clientKey, hashDeviceToken, readBearerToken } from './auth';
import { createRateLimiter } from './rate_limit';
import { reconcileRecord, validateSyncRequest } from '../shared/sync_contract';

/**
 * POST /api/sync — مزامنة تقدم المتعلم.
 * الهوية من رمز الجهاز فقط؛ أي `userId` قادم من العميل يُحفظ للتوثيق ولا يحدد نطاق البيانات.
 */
export function createSyncRouter(storage: Storage, options: { now?: () => Date } = {}): Router {
  const router = Router();
  const now = options.now ?? (() => new Date());

  const limiter = createRateLimiter({
    windowMs: 60 * 1000,
    max: 60,
    key: (req) => clientKey(req.ip),
    message: 'Too many sync requests. Please retry shortly.',
  });

  router.post('/api/sync', limiter, (req, res) => {
    const token = readBearerToken(req.headers.authorization);
    if (!token) {
      return res.status(401).json({
        success: false,
        error: 'A device token is required (Authorization: Bearer <deviceToken>).',
      });
    }

    const device = storage.findDeviceByTokenHash(hashDeviceToken(token));
    if (!device) {
      return res.status(401).json({ success: false, error: 'Unknown device token.' });
    }

    const validated = validateSyncRequest(req.body);
    if (!validated.ok) {
      return res.status(400).json({ success: false, error: validated.error });
    }

    const serverTime = now().toISOString();
    let applied = 0;
    let duplicates = 0;
    const conflicts: Array<{ id: string; entityType: string; reason: string; serverRecord: unknown }> = [];
    const serverRecords: unknown[] = [];

    for (const incoming of validated.records) {
      const existing = storage.getRecord(device.id, incoming.entityType, incoming.id);
      const outcome = reconcileRecord(existing, incoming);
      if (outcome.action === 'duplicate') {
        // إعادة إرسال سجل موجود بنفس النسخة والتوقيت: تأكيد بلا تغيير وبلا تعارض.
        duplicates += 1;
        continue;
      }
      if (outcome.action === 'conflict') {
        conflicts.push({
          id: outcome.record.id,
          entityType: outcome.record.entityType,
          reason: outcome.reason,
          serverRecord: outcome.record,
        });
        serverRecords.push(outcome.record);
        continue;
      }
      storage.putRecord(device.id, outcome.record);
      applied += 1;
    }

    storage.touchDevice(device.id, serverTime);

    return res.json({
      success: true,
      serverTime,
      applied,
      duplicates,
      conflicts,
      records: serverRecords,
      storedRecords: storage.countRecords(device.id),
    });
  });

  return router;
}
