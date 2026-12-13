/**
 * طبقة التخزين الدائمة للخادم.
 *
 * - SQLite عبر وحدة Node المدمجة `node:sqlite` (ملف دائم، بلا أي تبعية خارجية).
 * - بديل JSON بملف واحد مع كتابة ذرّية (tmp + rename) للبيئات التي لا تدعم node:sqlite.
 *
 * البيانات تبقى محلية على الجهاز/الخادم الذي يشغّل الملف؛ لا يوجد أي نشر أو خدمة سحابية.
 */
import fs from 'node:fs';
import path from 'node:path';
import type { EntityType, StoredSyncRecord } from '../shared/sync_contract';

export interface DeviceRow {
  id: string;
  tokenHash: string;
  createdAt: string;
  lastSeenAt: string;
}

export interface StoredLessonRow {
  id: string;
  cefrLevel: string;
  topicKey: string;
  payload: string;
  version: number;
  updatedAt: string;
}

export interface Storage {
  readonly kind: 'sqlite' | 'json';
  readonly location: string;
  createDevice(device: DeviceRow): void;
  findDeviceByTokenHash(tokenHash: string): DeviceRow | null;
  touchDevice(id: string, at: string): void;
  getRecord(deviceId: string, entityType: EntityType, id: string): StoredSyncRecord | null;
  putRecord(deviceId: string, record: StoredSyncRecord): void;
  countRecords(deviceId: string): number;
  listLessons(): StoredLessonRow[];
  upsertLessons(rows: StoredLessonRow[], version: number, updatedAt: string): void;
  getMeta(key: string): string | null;
  setMeta(key: string, value: string): void;
  close(): void;
}

interface JsonStoreShape {
  devices: DeviceRow[];
  records: Array<{ deviceId: string; entityType: EntityType; record: StoredSyncRecord }>;
  lessons: StoredLessonRow[];
  meta: Record<string, string>;
}

class JsonStorage implements Storage {
  readonly kind = 'json' as const;
  readonly location: string;
  private data: JsonStoreShape = { devices: [], records: [], lessons: [], meta: {} };

  constructor(location: string) {
    this.location = location;
    if (fs.existsSync(location)) {
      try {
        const parsed = JSON.parse(fs.readFileSync(location, 'utf8')) as Partial<JsonStoreShape>;
        this.data = {
          devices: Array.isArray(parsed.devices) ? parsed.devices : [],
          records: Array.isArray(parsed.records) ? parsed.records : [],
          lessons: Array.isArray(parsed.lessons) ? parsed.lessons : [],
          meta: parsed.meta && typeof parsed.meta === 'object' ? parsed.meta : {},
        };
      } catch {
        this.data = { devices: [], records: [], lessons: [], meta: {} };
      }
    }
  }

  private persist(): void {
    const tmp = `${this.location}.tmp`;
    fs.writeFileSync(tmp, JSON.stringify(this.data), 'utf8');
    fs.renameSync(tmp, this.location);
  }

  createDevice(device: DeviceRow): void {
    this.data.devices.push(device);
    this.persist();
  }

  findDeviceByTokenHash(tokenHash: string): DeviceRow | null {
    return this.data.devices.find((device) => device.tokenHash === tokenHash) ?? null;
  }

  touchDevice(id: string, at: string): void {
    const device = this.data.devices.find((entry) => entry.id === id);
    if (!device) return;
    device.lastSeenAt = at;
    this.persist();
  }

  getRecord(deviceId: string, entityType: EntityType, id: string): StoredSyncRecord | null {
    const row = this.data.records.find(
      (entry) => entry.deviceId === deviceId && entry.entityType === entityType && entry.record.id === id,
    );
    return row ? row.record : null;
  }

  putRecord(deviceId: string, record: StoredSyncRecord): void {
    const index = this.data.records.findIndex(
      (entry) => entry.deviceId === deviceId && entry.entityType === record.entityType && entry.record.id === record.id,
    );
    if (index >= 0) {
      this.data.records[index] = { deviceId, entityType: record.entityType, record };
    } else {
      this.data.records.push({ deviceId, entityType: record.entityType, record });
    }
    this.persist();
  }

  countRecords(deviceId: string): number {
    return this.data.records.filter((entry) => entry.deviceId === deviceId).length;
  }

  listLessons(): StoredLessonRow[] {
    return [...this.data.lessons];
  }

  upsertLessons(rows: StoredLessonRow[], version: number, updatedAt: string): void {
    for (const row of rows) {
      const index = this.data.lessons.findIndex((entry) => entry.id === row.id);
      if (index >= 0) this.data.lessons[index] = row;
      else this.data.lessons.push(row);
    }
    this.data.meta.content_version = String(version);
    this.data.meta.content_updated_at = updatedAt;
    this.persist();
  }

  getMeta(key: string): string | null {
    return Object.prototype.hasOwnProperty.call(this.data.meta, key) ? this.data.meta[key] : null;
  }

  setMeta(key: string, value: string): void {
    this.data.meta[key] = value;
    this.persist();
  }

  close(): void {
    this.persist();
  }
}

interface SqliteStatement {
  run(...params: unknown[]): unknown;
  get(...params: unknown[]): unknown;
  all(...params: unknown[]): unknown[];
}

interface SqliteDatabase {
  exec(sql: string): void;
  prepare(sql: string): SqliteStatement;
  close(): void;
}

class SqliteStorage implements Storage {
  readonly kind = 'sqlite' as const;
  readonly location: string;
  private db: SqliteDatabase;

  constructor(location: string, DatabaseSync: new (file: string) => SqliteDatabase) {
    this.location = location;
    this.db = new DatabaseSync(location);
    this.db.exec(`
      PRAGMA journal_mode = WAL;
      CREATE TABLE IF NOT EXISTS devices (
        id TEXT PRIMARY KEY,
        token_hash TEXT NOT NULL UNIQUE,
        created_at TEXT NOT NULL,
        last_seen_at TEXT NOT NULL
      );
      CREATE TABLE IF NOT EXISTS sync_records (
        device_id TEXT NOT NULL,
        entity_type TEXT NOT NULL,
        record_id TEXT NOT NULL,
        version INTEGER NOT NULL,
        updated_at TEXT NOT NULL,
        payload TEXT NOT NULL,
        PRIMARY KEY (device_id, entity_type, record_id)
      );
      CREATE TABLE IF NOT EXISTS content_lessons (
        lesson_id TEXT PRIMARY KEY,
        cefr_level TEXT NOT NULL,
        topic_key TEXT NOT NULL,
        payload TEXT NOT NULL,
        version INTEGER NOT NULL,
        updated_at TEXT NOT NULL
      );
      CREATE TABLE IF NOT EXISTS meta (
        key TEXT PRIMARY KEY,
        value TEXT NOT NULL
      );
    `);
  }

  createDevice(device: DeviceRow): void {
    this.db
      .prepare('INSERT INTO devices (id, token_hash, created_at, last_seen_at) VALUES (?, ?, ?, ?)')
      .run(device.id, device.tokenHash, device.createdAt, device.lastSeenAt);
  }

  findDeviceByTokenHash(tokenHash: string): DeviceRow | null {
    const row = this.db
      .prepare('SELECT id, token_hash, created_at, last_seen_at FROM devices WHERE token_hash = ?')
      .get(tokenHash) as
      | { id: string; token_hash: string; created_at: string; last_seen_at: string }
      | undefined;
    if (!row) return null;
    return {
      id: row.id,
      tokenHash: row.token_hash,
      createdAt: row.created_at,
      lastSeenAt: row.last_seen_at,
    };
  }

  touchDevice(id: string, at: string): void {
    this.db.prepare('UPDATE devices SET last_seen_at = ? WHERE id = ?').run(at, id);
  }

  getRecord(deviceId: string, entityType: EntityType, id: string): StoredSyncRecord | null {
    const row = this.db
      .prepare(
        'SELECT record_id, version, updated_at, payload FROM sync_records WHERE device_id = ? AND entity_type = ? AND record_id = ?',
      )
      .get(deviceId, entityType, id) as
      | { record_id: string; version: number; updated_at: string; payload: string }
      | undefined;
    if (!row) return null;
    return {
      id: row.record_id,
      entityType,
      version: Number(row.version),
      updatedAt: row.updated_at,
      payload: JSON.parse(row.payload) as Record<string, unknown>,
    };
  }

  putRecord(deviceId: string, record: StoredSyncRecord): void {
    this.db
      .prepare(
        `INSERT INTO sync_records (device_id, entity_type, record_id, version, updated_at, payload)
         VALUES (?, ?, ?, ?, ?, ?)
         ON CONFLICT(device_id, entity_type, record_id)
         DO UPDATE SET version = excluded.version, updated_at = excluded.updated_at, payload = excluded.payload`,
      )
      .run(deviceId, record.entityType, record.id, record.version, record.updatedAt, JSON.stringify(record.payload));
  }

  countRecords(deviceId: string): number {
    const row = this.db
      .prepare('SELECT COUNT(*) AS total FROM sync_records WHERE device_id = ?')
      .get(deviceId) as { total: number } | undefined;
    return Number(row?.total ?? 0);
  }

  listLessons(): StoredLessonRow[] {
    const rows = this.db
      .prepare('SELECT lesson_id, cefr_level, topic_key, payload, version, updated_at FROM content_lessons')
      .all() as Array<{
      lesson_id: string;
      cefr_level: string;
      topic_key: string;
      payload: string;
      version: number;
      updated_at: string;
    }>;
    return rows.map((row) => ({
      id: row.lesson_id,
      cefrLevel: row.cefr_level,
      topicKey: row.topic_key,
      payload: row.payload,
      version: Number(row.version),
      updatedAt: row.updated_at,
    }));
  }

  upsertLessons(rows: StoredLessonRow[], version: number, updatedAt: string): void {
    const statement = this.db.prepare(
      `INSERT INTO content_lessons (lesson_id, cefr_level, topic_key, payload, version, updated_at)
       VALUES (?, ?, ?, ?, ?, ?)
       ON CONFLICT(lesson_id)
       DO UPDATE SET cefr_level = excluded.cefr_level, topic_key = excluded.topic_key,
                     payload = excluded.payload, version = excluded.version, updated_at = excluded.updated_at`,
    );
    for (const row of rows) {
      statement.run(row.id, row.cefrLevel, row.topicKey, row.payload, version, updatedAt);
    }
    this.setMeta('content_version', String(version));
    this.setMeta('content_updated_at', updatedAt);
  }

  getMeta(key: string): string | null {
    const row = this.db.prepare('SELECT value FROM meta WHERE key = ?').get(key) as { value: string } | undefined;
    return row ? row.value : null;
  }

  setMeta(key: string, value: string): void {
    this.db
      .prepare('INSERT INTO meta (key, value) VALUES (?, ?) ON CONFLICT(key) DO UPDATE SET value = excluded.value')
      .run(key, value);
  }

  close(): void {
    this.db.close();
  }
}

export interface OpenStorageOptions {
  dir?: string;
  driver?: 'auto' | 'sqlite' | 'json';
}

export async function openStorage(options: OpenStorageOptions = {}): Promise<Storage> {
  const dir = options.dir ?? process.env.BEFAHM_DATA_DIR ?? path.join(process.cwd(), 'data');
  fs.mkdirSync(dir, { recursive: true });
  const driver =
    options.driver ?? ((process.env.BEFAHM_STORAGE as OpenStorageOptions['driver']) || 'auto');

  if (driver !== 'json') {
    try {
      const sqlite = (await import('node:sqlite')) as unknown as {
        DatabaseSync: new (file: string) => SqliteDatabase;
      };
      return new SqliteStorage(path.join(dir, 'befahm.sqlite'), sqlite.DatabaseSync);
    } catch (error) {
      if (driver === 'sqlite') {
        throw new Error(
          `node:sqlite is not available in this Node runtime: ${(error as Error)?.message ?? error}`,
        );
      }
    }
  }

  return new JsonStorage(path.join(dir, 'befahm-store.json'));
}
