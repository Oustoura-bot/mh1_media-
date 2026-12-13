import test from 'node:test';
import assert from 'node:assert/strict';
import express from 'express';
import type { AddressInfo } from 'node:net';
import { createRateLimiter } from '../../server/rate_limit';

test('rate limiter blocks requests over the window limit with 429 and Retry-After', async () => {
  const app = express();
  app.use(
    createRateLimiter({
      windowMs: 60_000,
      max: 2,
      key: () => 'fixed-key',
      message: 'slow down',
    }),
  );
  app.get('/ping', (_req, res) => res.json({ success: true }));

  const server = app.listen(0, '127.0.0.1');
  await new Promise<void>((resolve) => server.once('listening', () => resolve()));
  const { port } = server.address() as AddressInfo;
  const url = `http://127.0.0.1:${port}/ping`;
  try {
    const first = await fetch(url);
    const second = await fetch(url);
    const third = await fetch(url);
    assert.equal(first.status, 200);
    assert.equal(second.status, 200);
    assert.equal(third.status, 429);
    assert.ok(Number(third.headers.get('retry-after')) >= 1);
    assert.deepEqual(await third.json(), { success: false, error: 'slow down' });
  } finally {
    await new Promise<void>((resolve) => server.close(() => resolve()));
  }
});
