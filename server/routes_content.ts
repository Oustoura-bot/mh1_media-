import { Router } from 'express';
import type { Storage } from './storage';
import { clientKey, readBearerToken } from './auth';
import { createRateLimiter } from './rate_limit';
import {
  cefrDistance,
  findDuplicateWords,
  parseExcludeIds,
  validateContentRequest,
  type ContentLesson,
} from '../shared/content_contract';

const MAX_RETURNED_VOCABULARY = 200;

function flattenVocabulary(lessons: ContentLesson[]): Array<Record<string, string>> {
  const seen = new Set<string>();
  const out: Array<Record<string, string>> = [];
  for (const lesson of lessons) {
    for (const word of lesson.vocabulary) {
      const key = (word.en ?? '').trim().toLowerCase();
      if (!key || seen.has(key)) continue;
      seen.add(key);
      out.push(word);
      if (out.length >= MAX_RETURNED_VOCABULARY) return out;
    }
  }
  return out;
}

/**
 * GET  /api/content — حزم المحتوى الإضافية (مع تحقق schema قبل الإرجاع).
 * POST /api/content — نشر حزمة محتوى (يتطلب CONTENT_ADMIN_TOKEN).
 */
export function createContentRouter(
  storage: Storage,
  options: { adminToken?: string; now?: () => Date } = {},
): Router {
  const router = Router();
  const now = options.now ?? (() => new Date());
  const adminToken = (options.adminToken ?? process.env.CONTENT_ADMIN_TOKEN ?? '').trim();

  const readLimiter = createRateLimiter({
    windowMs: 60 * 1000,
    max: 120,
    key: (req) => clientKey(req.ip),
    message: 'Too many content requests. Please retry shortly.',
  });
  const writeLimiter = createRateLimiter({
    windowMs: 60 * 1000,
    max: 10,
    key: (req) => clientKey(req.ip),
    message: 'Too many content publishes. Please retry shortly.',
  });

  const currentVersion = (): number => Number(storage.getMeta('content_version') ?? '0') || 0;
  const currentUpdatedAt = (): string | null => storage.getMeta('content_updated_at');

  router.get('/api/content', readLimiter, (req, res) => {
    const version = currentVersion();
    const updatedAt = currentUpdatedAt();

    const requestedVersion = typeof req.query.version === 'string' ? req.query.version.trim() : '';
    if (requestedVersion && Number(requestedVersion) === version) {
      return res.json({ success: true, notModified: true, version, updatedAt });
    }

    const requestedLevel = typeof req.query.level === 'string' ? req.query.level.trim().toLowerCase() : '';
    const requestedTopicRaw = req.query.topic ?? req.query.hobby;
    const requestedTopic = typeof requestedTopicRaw === 'string' ? requestedTopicRaw.trim().toLowerCase() : '';
    const exclude = new Set(parseExcludeIds(req.query.exclude));

    let rows = storage.listLessons();

    if (requestedTopic) {
      const byTopic = rows.filter((row) => row.topicKey === requestedTopic);
      if (byTopic.length > 0) rows = byTopic;
    }

    if (requestedLevel && rows.length > 0) {
      const best = Math.min(...rows.map((row) => cefrDistance(row.cefrLevel, requestedLevel)));
      if (Number.isFinite(best)) {
        const closest = rows.filter((row) => cefrDistance(row.cefrLevel, requestedLevel) === best);
        if (closest.length > 0) rows = closest;
      }
    }

    const lessons: ContentLesson[] = [];
    for (const row of rows) {
      if (exclude.has(row.id)) continue;
      try {
        const parsed = JSON.parse(row.payload) as ContentLesson;
        // تحقق خفيف قبل الإرجاع: لا نرسل درساً بلا معرّف أو كلمات
        if (!parsed?.id || !Array.isArray(parsed.vocabulary) || parsed.vocabulary.length === 0) continue;
        lessons.push(parsed);
      } catch {
        continue;
      }
    }

    return res.json({
      success: true,
      notModified: false,
      version,
      updatedAt,
      lessons,
      vocabulary: flattenVocabulary(lessons),
    });
  });

  router.post('/api/content', writeLimiter, (req, res) => {
    if (!adminToken) {
      return res.status(503).json({
        success: false,
        error: 'Content publishing is not configured on this server (CONTENT_ADMIN_TOKEN is unset).',
      });
    }
    const token = readBearerToken(req.headers.authorization);
    if (!token || token !== adminToken) {
      return res.status(401).json({ success: false, error: 'A valid content admin token is required.' });
    }

    const validated = validateContentRequest(req.body);
    if (!validated.ok) {
      return res.status(400).json({ success: false, error: validated.error });
    }

    const duplicates = findDuplicateWords(validated.lessons);
    if (duplicates.length > 0) {
      return res.status(400).json({
        success: false,
        error: `Duplicate vocabulary across the pack: ${duplicates.slice(0, 10).join(', ')}.`,
      });
    }

    const timestamp = now().toISOString();
    const version = validated.version ?? currentVersion() + 1;
    const rows = validated.lessons.map((lesson) => ({
      id: lesson.id,
      cefrLevel: lesson.cefrLevel,
      topicKey: lesson.topicKey,
      payload: JSON.stringify(lesson),
      version,
      updatedAt: timestamp,
    }));
    storage.upsertLessons(rows, version, timestamp);

    const words = validated.lessons.reduce((total, lesson) => total + lesson.vocabulary.length, 0);
    return res.json({
      success: true,
      version,
      updatedAt: timestamp,
      lessons: validated.lessons.length,
      words,
      totalLessons: storage.listLessons().length,
    });
  });

  return router;
}
