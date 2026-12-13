import { Router } from 'express';
import type { Storage } from './storage';

/** فحص سريع: نوع التخزين والوقت. لا يكشف أي بيانات أو أسرار. */
export function createHealthRouter(storage: Storage, options: { now?: () => Date } = {}): Router {
  const router = Router();
  const now = options.now ?? (() => new Date());
  router.get('/api/health', (_req, res) => {
    res.json({ success: true, storage: storage.kind, serverTime: now().toISOString() });
  });
  return router;
}
