import test from 'node:test';
import assert from 'node:assert/strict';
import {
  MAX_USER_MESSAGE_CHARS,
  buildTutorSystemInstruction,
  normalizeTutorRequest,
  parseAiJson,
  toTutorResponse,
} from '../../shared/tutor_contract';

const flutterPayload = {
  text: 'I go to school yesterday',
  scenario: 'school',
  cefrLevel: 'A2',
  turnCount: 3,
  recentRepliesCount: 2,
};

const webPayload = {
  userMessage: 'I go to school yesterday',
  scenario: 'school',
  targetLevel: 'A2',
  hobby: 'football',
};

test('accepts the Flutter payload (text/cefrLevel)', () => {
  const result = normalizeTutorRequest(flutterPayload);
  assert.equal(result.ok, true);
  if (!result.ok) return;
  assert.equal(result.request.userMessage, 'I go to school yesterday');
  assert.equal(result.request.cefrLevel, 'A2');
  assert.equal(result.request.turnCount, 3);
});

test('accepts the legacy web payload (userMessage/targetLevel)', () => {
  const result = normalizeTutorRequest(webPayload);
  assert.equal(result.ok, true);
  if (!result.ok) return;
  assert.equal(result.request.cefrLevel, 'A2');
  assert.equal(result.request.hobby, 'football');
});

test('rejects empty, oversized and non-object bodies', () => {
  assert.equal(normalizeTutorRequest({}).ok, false);
  assert.equal(normalizeTutorRequest({ text: '   ' }).ok, false);
  assert.equal(normalizeTutorRequest(null).ok, false);
  assert.equal(normalizeTutorRequest('hello').ok, false);
  const tooLong = normalizeTutorRequest({ text: 'a'.repeat(MAX_USER_MESSAGE_CHARS + 1) });
  assert.equal(tooLong.ok, false);
});

test('caps history to the last turns and normalizes roles', () => {
  const history = Array.from({ length: 20 }, (_, index) => ({
    sender: index % 2 === 0 ? 'user' : 'ai',
    textEn: `turn ${index}`,
  }));
  const result = normalizeTutorRequest({ ...flutterPayload, history });
  assert.equal(result.ok, true);
  if (!result.ok) return;
  assert.equal(result.request.history.length, 8);
  assert.equal(result.request.history[0].role, 'user');
  assert.equal(result.request.history[1].role, 'model');
});

test('parses JSON wrapped in markdown fences or extra text', () => {
  const fenced = parseAiJson('```json\n{"replyEn":"Hi"}\n```');
  assert.equal(fenced?.replyEn, 'Hi');
  const noisy = parseAiJson('Here you go: {"replyEn":"Hi"} thanks');
  assert.equal(noisy?.replyEn, 'Hi');
  assert.equal(parseAiJson('not json at all'), null);
  assert.equal(parseAiJson(''), null);
});

test('maps a web-shaped AI reply to the Flutter contract', () => {
  const tutor = toTutorResponse(
    {
      responseEn: 'Almost! You should say "I went to school yesterday".',
      responseAr: 'تقريباً! يجب أن تقول...',
      cefrLevelDetected: 'A2',
      grammarFeedback: {
        hasError: true,
        userOriginalSnippet: 'I go to school yesterday',
        correctionSnippet: 'I went to school yesterday',
        explanationAr: 'الفعل go في الماضي يصبح went.',
      },
      vocabularyTips: [{ word: 'yesterday', meaningAr: 'أمس' }],
      suggestedRepliesEn: ['I went to school by bus.', 'I studied English.'],
    },
    { originalSentence: 'I go to school yesterday', defaultLevel: 'A2' },
  );
  assert.ok(tutor);
  assert.equal(tutor.replyEn, 'Almost! You should say "I went to school yesterday".');
  assert.equal(tutor.correctedSentence, 'I went to school yesterday');
  assert.equal(tutor.explanationAr, 'الفعل go في الماضي يصبح went.');
  assert.equal(tutor.mistakeType, 'grammar');
  assert.equal(tutor.level, 'A2');
  assert.deepEqual(tutor.suggestions, ['I went to school by bus.', 'I studied English.']);
  assert.equal(tutor.bestPhraseEn, 'yesterday');
  assert.equal(tutor.bestPhraseAr, 'أمس');
});

test('keeps a Flutter-shaped AI reply unchanged and marks a clean turn', () => {
  const tutor = toTutorResponse(
    {
      replyEn: 'Great job! What did you eat for breakfast?',
      replyAr: 'عمل رائع! ماذا أكلت في الفطور؟',
      correctedSentence: '',
      explanationAr: '',
      mistakeType: 'none',
      level: 'A2',
      suggestions: ['I ate bread and eggs.'],
      encouragementAr: 'ممتاز!',
      bestPhraseEn: 'for breakfast',
      bestPhraseAr: 'في الفطور',
    },
    { originalSentence: 'I ate bread', defaultLevel: 'A2' },
  );
  assert.ok(tutor);
  assert.equal(tutor.correctedSentence, null);
  assert.equal(tutor.explanationAr, null);
  assert.equal(tutor.mistakeType, 'none');
  assert.equal(tutor.bestPhraseEn, 'for breakfast');
  assert.equal(tutor.encouragementAr, 'ممتاز!');
});

test('returns null instead of a fake success when there is nothing usable', () => {
  assert.equal(toTutorResponse(null, { originalSentence: 'x', defaultLevel: 'A2' }), null);
  assert.equal(toTutorResponse({}, { originalSentence: 'x', defaultLevel: 'A2' }), null);
  assert.equal(
    toTutorResponse({ success: true, data: {} }, { originalSentence: 'x', defaultLevel: 'A2' }),
    null,
  );
});

test('caps suggestions and drops empty entries', () => {
  const tutor = toTutorResponse(
    {
      replyEn: 'Nice!',
      suggestions: ['  one  ', '', 'two', 'three', 'four', 'five', 'six'],
    },
    { originalSentence: 'x', defaultLevel: 'B1' },
  );
  assert.ok(tutor);
  assert.deepEqual(tutor.suggestions, ['one', 'two', 'three', 'four', 'five']);
  assert.equal(tutor.level, 'B1');
});

test('system instruction carries the scenario and level', () => {
  const result = normalizeTutorRequest(flutterPayload);
  assert.equal(result.ok, true);
  if (!result.ok) return;
  const instruction = buildTutorSystemInstruction(result.request);
  assert.match(instruction, /school/);
  assert.match(instruction, /A2/);
  assert.match(instruction, /"replyEn"/);
});
