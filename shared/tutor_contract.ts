/**
 * عقد (contract) موحّد بين خادم BeFahm وتطبيق Flutter للمساعد الذكي.
 *
 * التطبيق يرسل: { text, scenario, cefrLevel, turnCount, recentRepliesCount }
 * ويعيد قراءة: replyEn, replyAr, originalSentence, correctedSentence,
 * explanationAr, mistakeType, level, suggestions, encouragementAr,
 * bestPhraseEn, bestPhraseAr  (مطابقة لـ AiTutorResponse في Dart).
 *
 * واجهة الويب القديمة ترسل: { userMessage, scenario, targetLevel, hobby }
 * وتقرأ: { success, data: { responseEn, responseAr, grammarFeedback, ... } }
 *
 * هذا الملف يحوّل بين الصيغتين حتى يبقى مسار واحد موثّقاً ومختبَراً.
 */

export const MAX_USER_MESSAGE_CHARS = 800;
export const MAX_HISTORY_TURNS = 8;
export const MAX_SUGGESTIONS = 5;

export interface TutorHistoryTurn {
  role: 'user' | 'model';
  text: string;
}

export interface NormalizedTutorRequest {
  userMessage: string;
  scenario: string;
  cefrLevel: string;
  hobby: string;
  turnCount: number;
  history: TutorHistoryTurn[];
}

export interface TutorResponse {
  replyEn: string;
  replyAr: string;
  originalSentence: string;
  correctedSentence: string | null;
  explanationAr: string | null;
  mistakeType: string;
  level: string;
  suggestions: string[];
  encouragementAr: string;
  bestPhraseEn: string | null;
  bestPhraseAr: string | null;
}

export type NormalizeResult =
  | { ok: true; request: NormalizedTutorRequest }
  | { ok: false; error: string };

const asString = (value: unknown): string =>
  typeof value === 'string' ? value.trim() : '';

const asNullableString = (value: unknown): string | null => {
  const text = asString(value);
  return text.length > 0 ? text : null;
};

/** يقبل حمولة التطبيق (text) أو حمولة الويب (userMessage) ويعيد صيغة واحدة. */
export function normalizeTutorRequest(body: unknown): NormalizeResult {
  if (typeof body !== 'object' || body === null || Array.isArray(body)) {
    return { ok: false, error: 'Request body must be a JSON object.' };
  }
  const raw = body as Record<string, unknown>;

  const userMessage = asString(raw.text) || asString(raw.userMessage);
  if (!userMessage) {
    return { ok: false, error: 'A non-empty "text" (or "userMessage") is required.' };
  }
  if (userMessage.length > MAX_USER_MESSAGE_CHARS) {
    return {
      ok: false,
      error: `The message is too long (max ${MAX_USER_MESSAGE_CHARS} characters).`,
    };
  }

  const scenario = asString(raw.scenario) || 'introductions';
  const cefrLevel =
    asString(raw.cefrLevel) || asString(raw.targetLevel) || asString(raw.level) || 'A2';
  const hobby = asString(raw.hobby) || 'daily_life';

  const turnCountRaw = raw.turnCount;
  const turnCount =
    typeof turnCountRaw === 'number' && Number.isFinite(turnCountRaw) && turnCountRaw >= 0
      ? Math.min(Math.floor(turnCountRaw), 500)
      : 0;

  const history: TutorHistoryTurn[] = [];
  const rawHistory = raw.history;
  if (Array.isArray(rawHistory)) {
    for (const item of rawHistory.slice(-MAX_HISTORY_TURNS)) {
      if (typeof item !== 'object' || item === null) continue;
      const entry = item as Record<string, unknown>;
      const text = asString(entry.textEn) || asString(entry.text) || asString(entry.content);
      if (!text) continue;
      const sender = asString(entry.sender) || asString(entry.role);
      const isUser = sender === 'user' || sender === 'learner';
      history.push({ role: isUser ? 'user' : 'model', text: text.slice(0, MAX_USER_MESSAGE_CHARS) });
    }
  }

  return {
    ok: true,
    request: { userMessage, scenario, cefrLevel, hobby, turnCount, history },
  };
}

/** JSON من Gemini قد يصل داخل ```json ... ``` أو بنص زائد؛ نستخرج الكائن فقط. */
export function parseAiJson(text: string): Record<string, unknown> | null {
  if (!text) return null;
  let candidate = text.trim();
  const fenced = candidate.match(/```(?:json)?\s*([\s\S]*?)```/i);
  if (fenced && fenced[1]) candidate = fenced[1].trim();
  const firstBrace = candidate.indexOf('{');
  const lastBrace = candidate.lastIndexOf('}');
  if (firstBrace === -1 || lastBrace <= firstBrace) return null;
  candidate = candidate.slice(firstBrace, lastBrace + 1);
  try {
    const parsed = JSON.parse(candidate);
    if (typeof parsed !== 'object' || parsed === null || Array.isArray(parsed)) return null;
    return parsed as Record<string, unknown>;
  } catch {
    return null;
  }
}

function toStringList(value: unknown): string[] {
  if (!Array.isArray(value)) return [];
  const out: string[] = [];
  for (const item of value) {
    const text = typeof item === 'string' ? item.trim() : '';
    if (text) out.push(text);
    if (out.length >= MAX_SUGGESTIONS) break;
  }
  return out;
}

/**
 * يحوّل رد Gemini (بصيغة التطبيق أو بصيغة الويب) إلى عقد Flutter الموحّد.
 * يعيد null إذا لم يوجد أي محتوى قابل للعرض (حتى لا يُرسل نجاح زائف).
 */
export function toTutorResponse(
  aiJson: Record<string, unknown> | null,
  options: { originalSentence: string; defaultLevel: string },
): TutorResponse | null {
  if (!aiJson) return null;

  const grammarRaw = aiJson.grammarFeedback;
  const grammar =
    typeof grammarRaw === 'object' && grammarRaw !== null
      ? (grammarRaw as Record<string, unknown>)
      : {};

  const replyEn = asString(aiJson.replyEn) || asString(aiJson.responseEn);
  const replyAr = asString(aiJson.replyAr) || asString(aiJson.responseAr);
  const correctedSentence =
    asNullableString(aiJson.correctedSentence) || asNullableString(grammar.correctionSnippet);
  const explanationAr =
    asNullableString(aiJson.explanationAr) || asNullableString(grammar.explanationAr);
  const originalSentence =
    asNullableString(aiJson.originalSentence) ||
    asNullableString(grammar.userOriginalSnippet) ||
    options.originalSentence;
  const level =
    asString(aiJson.level) || asString(aiJson.cefrLevelDetected) || options.defaultLevel;

  if (!replyEn && !correctedSentence) return null;

  const mistakeType =
    asString(aiJson.mistakeType) || (correctedSentence ? 'grammar' : 'none');

  const suggestions =
    toStringList(aiJson.suggestions).length > 0
      ? toStringList(aiJson.suggestions)
      : toStringList(aiJson.suggestedRepliesEn);

  const vocabularyTips = Array.isArray(aiJson.vocabularyTips) ? aiJson.vocabularyTips : [];
  const firstTip =
    vocabularyTips.length > 0 && typeof vocabularyTips[0] === 'object' && vocabularyTips[0] !== null
      ? (vocabularyTips[0] as Record<string, unknown>)
      : {};

  return {
    replyEn,
    replyAr: replyAr || 'رد من المساعد الذكي عبر الإنترنت.',
    originalSentence,
    correctedSentence,
    explanationAr,
    mistakeType,
    level,
    suggestions,
    encouragementAr: asString(aiJson.encouragementAr) || 'أحسنت! استمر في الممارسة اليومية.',
    bestPhraseEn: asNullableString(aiJson.bestPhraseEn) || asNullableString(firstTip.word),
    bestPhraseAr: asNullableString(aiJson.bestPhraseAr) || asNullableString(firstTip.meaningAr),
  };
}

/** تعليمة النظام الموحّدة: تطلب نفس حقول عقد Flutter حتى لا يحتاج الخادم أي تحويل إضافي. */
export function buildTutorSystemInstruction(request: NormalizedTutorRequest): string {
  return `You are "Aero", a warm and encouraging English speaking coach in the "BeFahm" app for Arabic speakers.
Topic/scenario: "${request.scenario}". Learner interest: "${request.hobby}". Target CEFR level: "${request.cefrLevel}". Turn: ${request.turnCount}.

Rules:
1. Reply in short natural conversational English (1-3 sentences) and end with a question or a small task that keeps the learner talking.
2. Give a short Arabic translation hint of your English reply.
3. If the learner made a grammar, tense, word-choice or preposition mistake, put the corrected native sentence in correctedSentence and explain the fix briefly in Arabic in explanationAr. If there is no mistake, set correctedSentence and explanationAr to empty strings and mistakeType to "none".
4. Provide up to 3 natural follow-up replies the learner could say next.
5. Give one short Arabic encouragement.
6. Pick one high-value phrase from the conversation as bestPhraseEn with bestPhraseAr.

Return ONLY a valid JSON object, no markdown, with exactly these keys:
{
  "replyEn": "string",
  "replyAr": "string",
  "correctedSentence": "string or empty",
  "explanationAr": "string or empty",
  "mistakeType": "none" | "grammar" | "vocabulary" | "tense" | "preposition" | "spelling",
  "level": "A1" | "A2" | "B1" | "B2" | "C1",
  "suggestions": ["string", "string"],
  "encouragementAr": "string",
  "bestPhraseEn": "string",
  "bestPhraseAr": "string"
}`;
}
