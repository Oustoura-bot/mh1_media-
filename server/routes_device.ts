import { Router } from 'express';
import crypto from 'node:crypto';
import type { Storage } from './storage';
import { clientKey, createDeviceToken, hashDeviceToken } from './auth';
import { createRateLimiter } from './rate_limit';

/**
 * تسجيل جهاز جديد: يعيد معرّفاً ورمزاً يُحفظ على الجهاز فقط.
 * الخادم يحفظ بصمة الرمز، ولا يعرف الرمز نفسه بعد ذلك.
 */
export function createDeviceRouter(storage: Storage, options: { now?: () => Date } = {}): Router {
  const router = Router();
  const now = options.now ?? (() => new Date());

  const limiter = createRateLimiter({
    windowMs: 60 * 60 * 1000,
    max: 20,
    key: (req) => clientKey(req.ip),
    message: 'Too many device registrations from this address.',
  });

  router.post('/api/device/register', limiter, (_req, res) => {
    const timestamp = now().toISOString();
    const deviceToken = createDeviceToken();
    const deviceId = crypto.randomUUID();

    storage.createDevice({
      id: deviceId,
      tokenHash: hashDeviceToken(deviceToken),
      createdAt: timestamp,
      lastSeenAt: timestamp,
    });

    res.status(201).json({
      success: true,
      deviceId,
      deviceToken,
      serverTime: timestamp,
    });
  });

  return router;
}
