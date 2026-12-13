import test from 'node:test';
import assert from 'node:assert/strict';
import { getJson, postJson, withServer, TEST_ADMIN_TOKEN } from './api_helpers';

const lesson = {
  id: 'lsn_remote_01',
  topicKey: 'travel',
  cefrLevel: 'a2',
  titleAr: 'في المطار',
  titleEn: 'At the Airport',
  summaryAr: 'كلمات المطار الأساسية',
  vocabulary: [
    { id: 'w_remote_01', en: 'boarding pass', ar: 'بطاقة الصعود' },
    { id: 'w_remote_02', en: 'gate', ar: 'بوابة' },
  ],
  phrases: [{ en: 'Where is gate 4?', ar: 'أين البوابة 4؟' }],
  dialogue: [{ speaker: 'A', en: 'Hello', ar: 'مرحبا' }],
  exercises: [{ question: 'gate?', options: ['بوابة'], correctIndex: 0 }],
};

for (const driver of ['sqlite', 'json'] as const) {
  test(`[${driver}] serves published content and filters by level, topic and exclude`, async () => {
    await withServer(driver, async ({ base }) => {
      const publish = await postJson(
        `${base}/api/content`,
        { lessons: [lesson] },
        { Authorization: `Bearer ${TEST_ADMIN_TOKEN}` },
      );
      assert.equal(publish.status, 200);
      assert.equal(publish.json.success, true);
      assert.equal(publish.json.version, 1);
      assert.equal(publish.json.lessons, 1);

      const all = await getJson(`${base}/api/content`);
      assert.equal(all.status, 200);
      assert.equal(all.json.lessons.length, 1);
      assert.equal(all.json.lessons[0].id, 'lsn_remote_01');
      assert.equal(all.json.vocabulary.length, 2);

      const byLevel = await getJson(`${base}/api/content?level=A2`);
      assert.equal(byLevel.json.lessons.length, 1);

      const byOtherTopic = await getJson(`${base}/api/content?topic=football`);
      assert.equal(byOtherTopic.json.lessons.length, 1, 'falls back to all when the topic has nothing');

      const excluded = await getJson(`${base}/api/content?exclude=lsn_remote_01`);
      assert.equal(excluded.json.lessons.length, 0);

      const notModified = await getJson(`${base}/api/content?version=1`);
      assert.equal(notModified.json.notModified, true);
    });
  });

  test(`[${driver}] rejects invalid content packs`, async () => {
    await withServer(driver, async ({ base }) => {
      const auth = { Authorization: `Bearer ${TEST_ADMIN_TOKEN}` };
      const cases: Array<[string, unknown]> = [
        ['empty lessons', { lessons: [] }],
        ['unknown topic', { lessons: [{ ...lesson, topicKey: 'crypto' }] }],
        ['unknown cefr', { lessons: [{ ...lesson, cefrLevel: 'z9' }] }],
        ['missing titles', { lessons: [{ ...lesson, titleAr: '' }] }],
        ['empty vocabulary', { lessons: [{ ...lesson, vocabulary: [] }] }],
        ['word without arabic', { lessons: [{ ...lesson, vocabulary: [{ en: 'gate' }] }] }],
        [
          'duplicate words',
          {
            lessons: [
              { ...lesson, id: 'lsn_a', vocabulary: [{ en: 'gate', ar: 'بوابة' }] },
              { ...lesson, id: 'lsn_b', vocabulary: [{ en: 'Gate ', ar: 'بوابة' }] },
            ],
          },
        ],
      ];
      for (const [label, body] of cases) {
        const response = await postJson(`${base}/api/content`, body, auth);
        assert.equal(response.status, 400, `${label} should be rejected`);
        assert.equal(response.json.success, false);
      }
    });
  });

  test(`[${driver}] refuses publishing without the admin token`, async () => {
    await withServer(driver, async ({ base }) => {
      const wrong = await postJson(
        `${base}/api/content`,
        { lessons: [lesson] },
        { Authorization: 'Bearer wrong-token-000000000000' },
      );
      assert.equal(wrong.status, 401);

      const none = await postJson(`${base}/api/content`, { lessons: [lesson] });
      assert.equal(none.status, 401);
    });
  });

  test(`[${driver}] disables publishing when no admin token is configured`, async () => {
    await withServer(
      driver,
      async ({ base }) => {
        const response = await postJson(
          `${base}/api/content`,
          { lessons: [lesson] },
          { Authorization: `Bearer ${TEST_ADMIN_TOKEN}` },
        );
        assert.equal(response.status, 503);
        assert.equal(response.json.success, false);
      },
      { adminToken: '' },
    );
  });
}
