import express from 'express';
import fs from 'node:fs';
import os from 'node:os';
import path from 'node:path';
import type { AddressInfo } from 'node:net';
import { openStorage, type Storage } from '../../server/storage';
import { createDeviceRouter } from '../../server/routes_device';
import { createSyncRouter } from '../../server/routes_sync';
import { createContentRouter } from '../../server/routes_content';
import { createHealthRouter } from '../../server/routes_health';

export interface TestContext {
  base: string;
  storage: Storage;
  driver: 'sqlite' | 'json';
}

export const TEST_ADMIN_TOKEN = 'test-admin-token-0123456789';

export async function withServer(
  driver: 'sqlite' | 'json',
  run: (ctx: TestContext) => Promise<void>,
  options: { adminToken?: string } = {},
): Promise<void> {
  const dir = fs.mkdtempSync(path.join(os.tmpdir(), `befahm-${driver}-`));
  const storage = await openStorage({ dir, driver });
  const app = express();
  app.use(express.json({ limit: '64kb' }));
  app.use(createDeviceRouter(storage));
  app.use(createSyncRouter(storage));
  app.use(createContentRouter(storage, { adminToken: options.adminToken ?? TEST_ADMIN_TOKEN }));
  app.use(createHealthRouter(storage));

  const server = app.listen(0, '127.0.0.1');
  await new Promise<void>((resolve) => server.once('listening', () => resolve()));
  const { port } = server.address() as AddressInfo;
  try {
    await run({ base: `http://127.0.0.1:${port}`, storage, driver });
  } finally {
    await new Promise<void>((resolve) => server.close(() => resolve()));
    storage.close();
    fs.rmSync(dir, { recursive: true, force: true });
  }
}

export async function postJson(
  url: string,
  body: unknown,
  headers: Record<string, string> = {},
): Promise<{ status: number; json: any }> {
  const response = await fetch(url, {
    method: 'POST',
    headers: { 'Content-Type': 'application/json', ...headers },
    body: JSON.stringify(body),
  });
  const text = await response.text();
  let json: any = null;
  try {
    json = text ? JSON.parse(text) : null;
  } catch {
    json = { raw: text };
  }
  return { status: response.status, json };
}

export async function getJson(url: string): Promise<{ status: number; json: any }> {
  const response = await fetch(url);
  const text = await response.text();
  let json: any = null;
  try {
    json = text ? JSON.parse(text) : null;
  } catch {
    json = { raw: text };
  }
  return { status: response.status, json };
}

export function makeRecord(overrides: Record<string, unknown> = {}): Record<string, unknown> {
  return {
    id: 'progress-1',
    userId: 'local-user-1',
    entityType: 'progress',
    payload: { xpPoints: 10, completedDaysCount: 1 },
    version: 1,
    updatedAt: '2026-12-13T10:00:00.000Z',
    ...overrides,
  };
}
