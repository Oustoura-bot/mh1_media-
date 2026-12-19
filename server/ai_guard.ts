/**
 * حماية نقاط الـAI: تحديد معدل قصير الأمد + سقف يومي للتكلفة لكل مستخدم/جهاز.
 *
 * الهدف: قبل أي نشر، ما يمكنش لمستخدم واحد (ولا سكربت) يستهلك رصيد الـAI.
 * القيم قابلة للتغيير من متغيرات البيئة:
 *   AI_BURST_LIMIT   عدد الطلبات فالنافذة القصيرة (افتراضي 12)
 *   AI_BURST_WINDOW_MS  طول النافذة بالميلي ثانية (افتراضي 60000)
 *   AI_DAILY_LIMIT   السقف اليومي لكل مفتاح (افتراضي 200)
 */
import type { Request, Response, NextFunction } from 'express';
import { createRateLimiter } from './rate_limit';

export interface AiGuardOptions {
  burstLimit?: number;
  burstWindowMs?: number;
  dailyLimit?: number;
  now?: () => number;
}

/** مفتاح التكلفة: المستخدم إلا كان، ومن بعد الجهاز، ومن بعد عنوان الشبكة. */
export function aiKey(req: Request): string {
  const body = req.body as Record<string, unknown> | undefined;
  const userId = typeof body?.userId === 'string' ? body.userId.trim() : '';
  if (userId) return `user:${userId}`;
  const device = req.header('x-device-id');
  if (device && device.trim()) return `device:${device.trim()}`;
  return `ip:${req.ip ?? 'unknown'}`;
}

const readInt = (value: string | undefined, fallback: number): number => {
  const parsed = Number.parseInt(value ?? '', 10);
  return Number.isFinite(parsed) && parsed > 0 ? parsed : fallback;
};

export interface AiGuard {
  /** حد قصير الأمد: كيمنع الرشقات المتكررة. */
  burst: (req: Request, res: Response, next: NextFunction) => void;
  /** سقف يومي: كيمنع الاستهلاك الكبير على مدار اليوم. */
  daily: (req: Request, res: Response, next: NextFunction) => void;
  /** للاختبارات: تصفير العدادات. */
  reset: () => void;
}

export function createAiGuard(options: AiGuardOptions = {}): AiGuard {
  const burstLimit = options.burstLimit ?? readInt(process.env.AI_BURST_LIMIT, 12);
  const burstWindowMs =
    options.burstWindowMs ?? readInt(process.env.AI_BURST_WINDOW_MS, 60_000);
  const dailyLimit = options.dailyLimit ?? readInt(process.env.AI_DAILY_LIMIT, 200);
  const now = options.now ?? (() => Date.now());

  const burst = createRateLimiter({
    windowMs: burstWindowMs,
    max: burstLimit,
    key: aiKey,
    message: 'طلبات كثيرة بزاف. عاود جرّب بعد شوية.',
  });

  const dailyCounts = new Map<string, { count: number; day: string }>();

  const dayKey = (at: number): string => new Date(at).toISOString().slice(0, 10);

  const daily = (req: Request, res: Response, next: NextFunction): void => {
    const at = now();
    const day = dayKey(at);
    const key = aiKey(req);
    const current = dailyCounts.get(key);
    const count = current && current.day === day ? current.count : 0;

    if (count >= dailyLimit) {
      res.setHeader('X-Ai-Daily-Limit', String(dailyLimit));
      res.status(429).json({
        success: false,
        error: 'وصلتي للسقف اليومي ديال المساعد الذكي. جرّب غدا.',
      });
      return;
    }

    dailyCounts.set(key, { count: count + 1, day });
    res.setHeader('X-Ai-Daily-Limit', String(dailyLimit));
    res.setHeader('X-Ai-Daily-Remaining', String(dailyLimit - count - 1));
    next();
  };

  return {
    burst,
    daily,
    reset: () => {
      dailyCounts.clear();
    },
  };
}
