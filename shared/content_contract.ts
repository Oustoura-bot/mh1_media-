/**
 * عقد حزم المحتوى بين خادم BeFahm وتطبيق Flutter.
 *
 * التطبيق (RemoteContentRepository) يقرأ: { lessons: [...], vocabulary: [...] }
 * مع باراميترات اختيارية: level (CEFR)، topic/hobby، exclude (معرّفات سابقة)، version.
 *
 * الشكل المتوقع للدرس مطابق لـ RemoteLessonModel في Dart:
 * { id, topicKey, cefrLevel, titleAr, titleEn, summaryAr, vocabulary[], phrases[], dialogue[], exercises[] }
 */

export const MAX_LESSONS_PER_REQUEST = 50;
export const MAX_WORDS_PER_LESSON = 40;
export const MAX_EXCLUDE_IDS = 200;
export const ALLOWED_CEFR_LEVELS = ['pre-a1', 'a1', 'a2', 'b1', 'b2', 'c1'] as const;
export const ALLOWED_TOPICS = [
  'travel',
  'football',
  'tech',
  'work',
  'study',
  'restaurant',
  'hotel',
  'shopping',
  'health',
  'daily_life',
  'basics',
] as const;

export type CefrLevel = (typeof ALLOWED_CEFR_LEVELS)[number];

export interface ContentLesson {
  id: string;
  topicKey: string;
  cefrLevel: string;
  titleAr: string;
  titleEn: string;
  summaryAr: string;
  vocabulary: Array<Record<string, string>>;
  phrases: Array<Record<string, string>>;
  dialogue: Array<Record<string, string>>;
  exercises: Array<Record<string, unknown>>;
}

export type ContentValidationResult =
  | { ok: true; lessons: ContentLesson[]; version: number | null }
  | { ok: false; error: string };

const isPlainObject = (value: unknown): value is Record<string, unknown> =>
  typeof value === 'object' && value !== null && !Array.isArray(value);

const asString = (value: unknown): string => (typeof value === 'string' ? value.trim() : '');

/** توحيد شكل الكلمة لمقارنة التكرار: حروف صغيرة وبلا فراغات زائدة. */
export const normalizeWord = (word: string): string =>
  word.trim().toLowerCase().replace(/\s+/g, ' ');

const stringMapList = (value: unknown, field: string): Array<Record<string, string>> | string => {
  if (value === undefined) return [];
  if (!Array.isArray(value)) return `${field} must be an array.`;
  const out: Array<Record<string, string>> = [];
  for (const item of value) {
    if (!isPlainObject(item)) return `${field} entries must be objects.`;
    const entry: Record<string, string> = {};
    for (const [key, raw] of Object.entries(item)) {
      if (raw === null || raw === undefined) continue;
      if (typeof raw === 'object') return `${field}.${key} must be a string or number.`;
      entry[key] = String(raw).trim();
    }
    out.push(entry);
  }
  return out;
};

function parseLesson(raw: unknown, index: number): { ok: true; lesson: ContentLesson } | { ok: false; error: string } {
  if (!isPlainObject(raw)) return { ok: false, error: `lessons[${index}] must be an object.` };
  const id = asString(raw.id);
  if (!id || id.length > 120) {
    return { ok: false, error: `lessons[${index}].id must be a non-empty string of at most 120 characters.` };
  }
  const topicKey = asString(raw.topicKey).toLowerCase();
  if (!(ALLOWED_TOPICS as readonly string[]).includes(topicKey)) {
    return { ok: false, error: `lessons[${index}].topicKey must be one of: ${ALLOWED_TOPICS.join(', ')}.` };
  }
  const cefrLevel = asString(raw.cefrLevel).toLowerCase();
  if (!(ALLOWED_CEFR_LEVELS as readonly string[]).includes(cefrLevel)) {
    return { ok: false, error: `lessons[${index}].cefrLevel must be one of: ${ALLOWED_CEFR_LEVELS.join(', ')}.` };
  }
  const titleAr = asString(raw.titleAr);
  const titleEn = asString(raw.titleEn);
  if (!titleAr || !titleEn) {
    return { ok: false, error: `lessons[${index}] must have non-empty titleAr and titleEn.` };
  }

  const vocabulary = stringMapList(raw.vocabulary, `lessons[${index}].vocabulary`);
  if (typeof vocabulary === 'string') return { ok: false, error: vocabulary };
  if (vocabulary.length === 0) {
    return { ok: false, error: `lessons[${index}].vocabulary must contain at least one word.` };
  }
  if (vocabulary.length > MAX_WORDS_PER_LESSON) {
    return {
      ok: false,
      error: `lessons[${index}].vocabulary has ${vocabulary.length} words (max ${MAX_WORDS_PER_LESSON}).`,
    };
  }
  for (const [wordIndex, word] of vocabulary.entries()) {
    if (!asString(word.en) || !asString(word.ar)) {
      return {
        ok: false,
        error: `lessons[${index}].vocabulary[${wordIndex}] must have non-empty "en" and "ar".`,
      };
    }
  }

  const phrases = stringMapList(raw.phrases, `lessons[${index}].phrases`);
  if (typeof phrases === 'string') return { ok: false, error: phrases };
  const dialogue = stringMapList(raw.dialogue, `lessons[${index}].dialogue`);
  if (typeof dialogue === 'string') return { ok: false, error: dialogue };

  const exercisesRaw = raw.exercises === undefined ? [] : raw.exercises;
  if (!Array.isArray(exercisesRaw)) {
    return { ok: false, error: `lessons[${index}].exercises must be an array.` };
  }
  const exercises: Array<Record<string, unknown>> = [];
  for (const exercise of exercisesRaw) {
    if (!isPlainObject(exercise)) {
      return { ok: false, error: `lessons[${index}].exercises entries must be objects.` };
    }
    exercises.push(exercise);
  }

  return {
    ok: true,
    lesson: {
      id,
      topicKey,
      cefrLevel,
      titleAr,
      titleEn,
      summaryAr: asString(raw.summaryAr),
      vocabulary,
      phrases,
      dialogue,
      exercises,
    },
  };
}

export function validateContentRequest(body: unknown): ContentValidationResult {
  if (!isPlainObject(body)) return { ok: false, error: 'Request body must be a JSON object.' };
  const rawLessons = body.lessons;
  if (!Array.isArray(rawLessons) || rawLessons.length === 0) {
    return { ok: false, error: 'lessons must be a non-empty array.' };
  }
  if (rawLessons.length > MAX_LESSONS_PER_REQUEST) {
    return { ok: false, error: `Too many lessons in one request (max ${MAX_LESSONS_PER_REQUEST}).` };
  }

  const lessons: ContentLesson[] = [];
  const ids = new Set<string>();
  for (let index = 0; index < rawLessons.length; index += 1) {
    const parsed = parseLesson(rawLessons[index], index);
    if (!parsed.ok) return { ok: false, error: parsed.error };
    if (ids.has(parsed.lesson.id)) {
      return { ok: false, error: `Duplicate lesson id in the request: ${parsed.lesson.id}.` };
    }
    ids.add(parsed.lesson.id);
    lessons.push(parsed.lesson);
  }

  const versionRaw = body.version;
  const version =
    typeof versionRaw === 'number' && Number.isInteger(versionRaw) && versionRaw > 0 ? versionRaw : null;

  return { ok: true, lessons, version };
}

/** كلمات مكررة داخل نفس الدرس أو بين دروس الحزمة (مقارنة بالكلمة الإنجليزية). */
export function findDuplicateWords(lessons: ContentLesson[]): string[] {
  const seen = new Set<string>();
  const duplicates = new Set<string>();
  for (const lesson of lessons) {
    for (const word of lesson.vocabulary) {
      const key = normalizeWord(asString(word.en));
      if (!key) continue;
      if (seen.has(key)) duplicates.add(key);
      seen.add(key);
    }
  }
  return [...duplicates];
}

/** ترتيب مستويات CEFR للمقارنة (الأقرب لمستوى المتعلم). */
const CEFR_ORDER: Record<string, number> = {
  'pre-a1': 0,
  a1: 1,
  a2: 2,
  b1: 3,
  b2: 4,
  c1: 5,
};

export function cefrDistance(level: string, target: string): number {
  const a = CEFR_ORDER[level.toLowerCase()];
  const b = CEFR_ORDER[target.toLowerCase()];
  if (a === undefined || b === undefined) return Number.MAX_SAFE_INTEGER;
  return Math.abs(a - b);
}

export function parseExcludeIds(raw: unknown): string[] {
  if (typeof raw !== 'string' || !raw.trim()) return [];
  return raw
    .split(',')
    .map((value) => value.trim())
    .filter((value) => value.length > 0)
    .slice(0, MAX_EXCLUDE_IDS);
}
