/**
 * عقد المزامنة بين تطبيق BeFahm والخادم.
 *
 * التطبيق (SyncService) يرسل: { records: [{ id, userId, entityType, payload, version, updatedAt }], clientTime }
 * والخادم يعيد: { success, serverTime, applied, conflicts, records }
 * حيث `records` هي السجلات التي يجب على التطبيق أن يعتمدها (نسخة الخادم الأحدث).
 *
 * هوية الجهاز تأتي من رمز الجهاز (Bearer token) وليس من `userId` القادم من العميل:
 * `userId` يُحفظ للتوثيق فقط ولا يُستخدم أبداً في نطاق البيانات.
 */

export const MAX_RECORDS_PER_SYNC = 200;
export const MAX_PAYLOAD_BYTES = 16 * 1024;
export const ALLOWED_ENTITY_TYPES = ['progress', 'leitner', 'placement', 'settings'] as const;
export type EntityType = (typeof ALLOWED_ENTITY_TYPES)[number];

/** حقول تراكمية لا يُسمح أن تنقص أبداً أثناء حل التعارض. */
export const CUMULATIVE_NUMERIC_FIELDS = [
  'xpPoints',
  'completedDaysCount',
  'wordsMasteredCount',
  'totalStudyMinutes',
  'streakDays',
] as const;

export interface IncomingSyncRecord {
  id: string;
  entityType: EntityType;
  payload: Record<string, unknown>;
  version: number;
  updatedAt: string;
  userId: string | null;
}

export interface StoredSyncRecord {
  id: string;
  entityType: EntityType;
  version: number;
  updatedAt: string;
  payload: Record<string, unknown>;
}

export type SyncValidationResult =
  | { ok: true; records: IncomingSyncRecord[]; clientTime: string | null }
  | { ok: false; error: string };

const isPlainObject = (value: unknown): value is Record<string, unknown> =>
  typeof value === 'object' && value !== null && !Array.isArray(value);

const isIsoDate = (value: string): boolean => {
  if (!value) return false;
  const parsed = Date.parse(value);
  return Number.isFinite(parsed);
};

function parseRecord(raw: unknown, index: number): { ok: true; record: IncomingSyncRecord } | { ok: false; error: string } {
  if (!isPlainObject(raw)) {
    return { ok: false, error: `records[${index}] must be an object.` };
  }
  const id = typeof raw.id === 'string' ? raw.id.trim() : '';
  if (!id || id.length > 120) {
    return { ok: false, error: `records[${index}].id must be a non-empty string of at most 120 characters.` };
  }
  const entityType = typeof raw.entityType === 'string' ? raw.entityType.trim() : '';
  if (!(ALLOWED_ENTITY_TYPES as readonly string[]).includes(entityType)) {
    return {
      ok: false,
      error: `records[${index}].entityType must be one of: ${ALLOWED_ENTITY_TYPES.join(', ')}.`,
    };
  }
  if (!isPlainObject(raw.payload)) {
    return { ok: false, error: `records[${index}].payload must be an object.` };
  }
  const payloadBytes = Buffer.byteLength(JSON.stringify(raw.payload), 'utf8');
  if (payloadBytes > MAX_PAYLOAD_BYTES) {
    return {
      ok: false,
      error: `records[${index}].payload is too large (${payloadBytes} bytes, max ${MAX_PAYLOAD_BYTES}).`,
    };
  }
  const versionRaw = raw.version;
  const version = typeof versionRaw === 'number' ? versionRaw : Number.NaN;
  if (!Number.isInteger(version) || version < 1 || version > 1_000_000_000) {
    return { ok: false, error: `records[${index}].version must be an integer between 1 and 1000000000.` };
  }
  const updatedAt = typeof raw.updatedAt === 'string' ? raw.updatedAt.trim() : '';
  if (!isIsoDate(updatedAt)) {
    return { ok: false, error: `records[${index}].updatedAt must be an ISO-8601 timestamp.` };
  }
  const userId = typeof raw.userId === 'string' && raw.userId.trim() ? raw.userId.trim().slice(0, 120) : null;

  return {
    ok: true,
    record: { id, entityType: entityType as EntityType, payload: raw.payload, version, updatedAt, userId },
  };
}

export function validateSyncRequest(body: unknown): SyncValidationResult {
  if (!isPlainObject(body)) {
    return { ok: false, error: 'Request body must be a JSON object.' };
  }
  const rawRecords = body.records;
  if (!Array.isArray(rawRecords) || rawRecords.length === 0) {
    return { ok: false, error: 'records must be a non-empty array.' };
  }
  if (rawRecords.length > MAX_RECORDS_PER_SYNC) {
    return { ok: false, error: `Too many records in one request (max ${MAX_RECORDS_PER_SYNC}).` };
  }

  const records: IncomingSyncRecord[] = [];
  const seen = new Set<string>();
  for (let index = 0; index < rawRecords.length; index += 1) {
    const parsed = parseRecord(rawRecords[index], index);
    if (!parsed.ok) return { ok: false, error: parsed.error };
    const key = `${parsed.record.entityType}:${parsed.record.id}`;
    if (seen.has(key)) {
      return { ok: false, error: `Duplicate record in the request: ${key}.` };
    }
    seen.add(key);
    records.push(parsed.record);
  }

  const clientTimeRaw = body.clientTime;
  const clientTime =
    typeof clientTimeRaw === 'string' && isIsoDate(clientTimeRaw) ? clientTimeRaw : null;

  return { ok: true, records, clientTime };
}

/** دمج الحقول: القيم التراكمية تأخذ الأكبر دائماً حتى لا يضيع تقدم المتعلم. */
export function mergePayload(
  existing: Record<string, unknown>,
  incoming: Record<string, unknown>,
): Record<string, unknown> {
  const merged: Record<string, unknown> = { ...existing, ...incoming };
  for (const field of CUMULATIVE_NUMERIC_FIELDS) {
    const before = typeof existing[field] === 'number' ? (existing[field] as number) : undefined;
    const after = typeof incoming[field] === 'number' ? (incoming[field] as number) : undefined;
    if (before !== undefined || after !== undefined) {
      merged[field] = Math.max(before ?? 0, after ?? 0);
    }
  }
  return merged;
}

export type ReconcileOutcome =
  | { action: 'insert' | 'update'; record: StoredSyncRecord }
  /** نفس النسخة ونفس التوقيت: إعادة إرسال، الخادم عنده السجل أصلاً. ليست تعارضاً. */
  | { action: 'duplicate'; record: StoredSyncRecord }
  | {
      action: 'conflict';
      record: StoredSyncRecord;
      reason: 'server-newer' | 'server-newer-or-equal';
    };

/**
 * حل التعارض دون حذف أي تقدم:
 * - لا يوجد سجل على الخادم: إدراج.
 * - نسخة العميل أكبر: تحديث مع دمج الحقول التراكمية.
 * - نسخة الخادم أكبر: يفوز الخادم ويُعاد للسجّل للعميل.
 * - نفس النسخة: الأحدث زمنياً يفوز، وإلا يفوز الخادم.
 */
export function reconcileRecord(
  existing: StoredSyncRecord | null,
  incoming: IncomingSyncRecord,
): ReconcileOutcome {
  if (!existing) {
    return {
      action: 'insert',
      record: {
        id: incoming.id,
        entityType: incoming.entityType,
        version: incoming.version,
        updatedAt: incoming.updatedAt,
        payload: incoming.payload,
      },
    };
  }

  if (incoming.version > existing.version) {
    return {
      action: 'update',
      record: {
        id: incoming.id,
        entityType: incoming.entityType,
        version: incoming.version,
        updatedAt: incoming.updatedAt,
        payload: mergePayload(existing.payload, incoming.payload),
      },
    };
  }

  if (incoming.version === existing.version) {
    const incomingTime = Date.parse(incoming.updatedAt);
    const existingTime = Date.parse(existing.updatedAt);
    // إعادة إرسال نفس السجل (نفس النسخة ونفس updatedAt) بعد رد ضاع في الطريق:
    // نعتبرها مقبولة مسبقاً، وإلا بقي العميل يعيدها للأبد ويراها تعارضاً دائماً.
    if (incomingTime === existingTime) {
      return { action: 'duplicate', record: existing };
    }
    if (incomingTime > existingTime) {
      return {
        action: 'update',
        record: {
          id: incoming.id,
          entityType: incoming.entityType,
          version: existing.version + 1,
          updatedAt: incoming.updatedAt,
          payload: mergePayload(existing.payload, incoming.payload),
        },
      };
    }
    return { action: 'conflict', record: existing, reason: 'server-newer-or-equal' };
  }

  return { action: 'conflict', record: existing, reason: 'server-newer' };
}
