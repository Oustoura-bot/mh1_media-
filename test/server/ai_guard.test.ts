import test from 'node:test';
import assert from 'node:assert/strict';
import express from 'express';
import type { AddressInfo } from 'node:net';
import { createAiGuard } from '../../server/ai_guard';

async function withGuardedApp(
  options: { burstLimit?: number; dailyLimit?: number },
  run: (base: string) => Promise<void>,
): Promise<void> {
  const guard = createAiGuard({
    burstLimit: options.burstLimit ?? 100,
    burstWindowMs: 60_000,
    dailyLimit: options.dailyLimit ?? 100,
  });
  const app = express();
  app.use(express.json({ limit: '16kb' }));
  app.post('/api/ai-tutor/chat', guard.burst, guard.daily, (_req, res) => {
    res.json({ success: true });
  });

  const server = app.listen(0);
  await new Promise<void>((resolve) => server.once('listening', () => resolve()));
  const { port } = server.address() as AddressInfo;
  try {
    await run(`http://127.0.0.1:${port}`);
  } finally {
    await new Promise<void>((resolve) => server.close(() => resolve()));
  }
}

const post = (base: string, body: Record<string, unknown>) =>
  fetch(`${base}/api/ai-tutor/chat`, {
    method: 'POST',
    headers: { 'content-type': 'application/json' },
    body: JSON.stringify(body),
  });

test('the burst limit stops a flood from one user', async () => {
  await withGuardedApp({ burstLimit: 3 }, async (base) => {
    for (let i = 0; i < 3; i += 1) {
      const res = await post(base, { userId: 'u1', text: 'hello' });
      assert.equal(res.status, 200);
    }
    const blocked = await post(base, { userId: 'u1', text: 'hello' });
    assert.equal(blocked.status, 429);
    const payload = (await blocked.json()) as { success: boolean };
    assert.equal(payload.success, false);
  });
});

test('one user hitting the limit does not block another user', async () => {
  await withGuardedApp({ burstLimit: 2 }, async (base) => {
    await post(base, { userId: 'u1', text: 'a' });
    await post(base, { userId: 'u1', text: 'a' });
    const blocked = await post(base, { userId: 'u1', text: 'a' });
    assert.equal(blocked.status, 429);

    const other = await post(base, { userId: 'u2', text: 'a' });
    assert.equal(other.status, 200);
  });
});

test('the daily cap stops the day after the configured number of calls', async () => {
  await withGuardedApp({ burstLimit: 100, dailyLimit: 2 }, async (base) => {
    const first = await post(base, { userId: 'u3', text: 'a' });
    assert.equal(first.status, 200);
    assert.equal(first.headers.get('x-ai-daily-remaining'), '1');

    const second = await post(base, { userId: 'u3', text: 'a' });
    assert.equal(second.status, 200);
    assert.equal(second.headers.get('x-ai-daily-remaining'), '0');

    const third = await post(base, { userId: 'u3', text: 'a' });
    assert.equal(third.status, 429);
  });
});

test('requests without a user id are counted per device header', async () => {
  await withGuardedApp({ burstLimit: 100, dailyLimit: 1 }, async (base) => {
    const call = (device: string) =>
      fetch(`${base}/api/ai-tutor/chat`, {
        method: 'POST',
        headers: { 'content-type': 'application/json', 'x-device-id': device },
        body: JSON.stringify({ text: 'a' }),
      });

    assert.equal((await call('dev-a')).status, 200);
    assert.equal((await call('dev-a')).status, 429);
    assert.equal((await call('dev-b')).status, 200);
  });
});
