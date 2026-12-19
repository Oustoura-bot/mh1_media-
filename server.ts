import express from 'express';
import { createServer as createViteServer } from 'vite';
import { GoogleGenAI } from '@google/genai';
import dotenv from 'dotenv';
import {
  buildTutorSystemInstruction,
  normalizeTutorRequest,
  parseAiJson,
  toTutorResponse,
} from './shared/tutor_contract';
import { openStorage } from './server/storage';
import { createDeviceRouter } from './server/routes_device';
import { createSyncRouter } from './server/routes_sync';
import { createContentRouter } from './server/routes_content';
import { createHealthRouter } from './server/routes_health';
import { createAiGuard } from './server/ai_guard';

dotenv.config();

const app = express();
const PORT = 3000;

app.use(express.json({ limit: '64kb' }));

// التخزين الدائم للمزامنة والمحتوى: SQLite عبر node:sqlite، وبديل ملف JSON عند عدم توفره.
// البيانات تُخزَّن محلياً في مجلد BEFAHM_DATA_DIR (افتراضياً ./data)؛ لا نشر ولا خدمة خارجية.
const storage = await openStorage();

app.use(createDeviceRouter(storage));
app.use(createSyncRouter(storage));
app.use(createContentRouter(storage));
app.use(createHealthRouter(storage));

// حماية نقاط الـAI: حد قصير الأمد + سقف يومي، باش ما يستهلكش مستخدم واحد
// رصيد Gemini. القيم كتجي من AI_BURST_LIMIT / AI_DAILY_LIMIT.
const aiGuard = createAiGuard();

// Initialize Google Gemini SDK safely
const getAi = () => {
  const apiKey = process.env.GEMINI_API_KEY;
  if (!apiKey) return null;
  return new GoogleGenAI({
    apiKey,
    httpOptions: {
      headers: {
        'User-Agent': 'aistudio-build',
      },
    },
  });
};

const requireAi = () => {
  const ai = getAi();
  if (!ai) {
    const error = new Error('AI service is not configured on the server.') as Error & { statusCode?: number };
    error.statusCode = 503;
    throw error;
  }
  return ai;
};

// عقد المساعد الذكي الموحّد (المسار المعتمد لتطبيق Flutter عبر MH1_AI_PROXY_URL)
// الحقول المرجعة مطابقة تماماً لـ AiTutorResponse في التطبيق.
app.post('/api/tutor', aiGuard.burst, aiGuard.daily, async (req, res) => {
  const normalized = normalizeTutorRequest(req.body);
  if (!normalized.ok) {
    return res.status(400).json({ success: false, error: normalized.error });
  }
  const request = normalized.request;

  try {
    const ai = requireAi();
    const contents = [
      ...request.history.map((turn) => ({ role: turn.role, parts: [{ text: turn.text }] })),
      { role: 'user', parts: [{ text: request.userMessage }] },
    ];
    const config = {
      systemInstruction: buildTutorSystemInstruction(request),
      responseMimeType: 'application/json',
      temperature: 0.7,
    };

    let response;
    try {
      response = await ai.models.generateContent({
        model: 'gemini-3.8-flash',
        contents,
        config,
      });
    } catch (e: any) {
      console.warn('gemini-3.8-flash spike, trying gemini-flash-latest:', e?.message);
      response = await ai.models.generateContent({
        model: 'gemini-flash-latest',
        contents,
        config,
      });
    }

    const tutor = toTutorResponse(parseAiJson(response?.text || ''), {
      originalSentence: request.userMessage,
      defaultLevel: request.cefrLevel,
    });
    if (!tutor) {
      return res.status(502).json({
        success: false,
        error: 'The AI service returned an unusable response.',
      });
    }
    return res.json({ success: true, ...tutor });
  } catch (err: any) {
    const status = (err as { statusCode?: number })?.statusCode ?? 500;
    console.error('Tutor endpoint error:', err?.message || err);
    return res.status(status).json({
      success: false,
      error: status === 503
        ? 'AI service is not configured on the server.'
        : 'Failed to generate a tutor response.',
    });
  }
});

// Gemini AI Speaking & Conversation Partner Endpoint
app.post('/api/ai-tutor/chat', aiGuard.burst, aiGuard.daily, async (req, res) => {
  try {
    // يقبل حمولة التطبيق (text/cefrLevel) أو حمولة الويب القديمة (userMessage/targetLevel)
    const normalized = normalizeTutorRequest(req.body);
    if (!normalized.ok) {
      return res.status(400).json({ success: false, error: normalized.error });
    }
    const tutorRequest = normalized.request;
    const { userMessage, scenario, targetLevel, hobby, history } = {
      userMessage: tutorRequest.userMessage,
      scenario: tutorRequest.scenario,
      targetLevel: tutorRequest.cefrLevel,
      hobby: tutorRequest.hobby,
      history: tutorRequest.history.map((turn) => ({
        sender: turn.role === 'user' ? 'user' : 'ai',
        textEn: turn.text,
      })),
    };

    const systemInstruction = `You are "Aero", an inspiring, supportive, and highly capable English Speaking Coach & Conversational Partner in the "BeFahm" app (created by mouh ait mbark).
The learner is practicing their spoken English for real life.
Current topic/scenario: "${scenario}"
User's primary hobby/interest: "${hobby}"
Target CEFR Level: "${targetLevel}"

YOUR RESPONSIBILITIES:
1. Speak naturally and warmly in conversational English. Keep your spoken response brief (2-3 natural sentences), appropriate for the learner's level, and invite a natural reply.
2. Provide a clear and accurate Arabic translation of your response.
3. Provide phonetic transcription (IPA or readable phonetics) for the key phrase.
4. Analyze the user's sentence for grammar, tense, word choice, or preposition mistakes. If there is an error, highlight it kindly, provide the native correction, and explain why in Arabic. If there are no errors, set hasError to false and praise them.
5. Identify 1 or 2 high-value vocabulary words or collocations in the context.
6. Provide 3 natural follow-up suggested replies that the user could speak or click.

CRITICAL: Return ONLY a valid JSON object with NO markdown formatting, NO \`\`\`json wrappers:
{
  "responseEn": "Natural conversational English response here.",
  "responseAr": "ترجمة عربية دقيقة للجملة.",
  "phoneticGuide": "IPA or phonetic guide for the core sentence",
  "cefrLevelDetected": "A1" | "A2" | "B1" | "B2" | "C1",
  "grammarFeedback": {
    "hasError": boolean,
    "userOriginalSnippet": "the snippet user said with the mistake (or empty)",
    "correctionSnippet": "the corrected native English version (or empty)",
    "explanationAr": "شرح الخطأ النحوي باللغة العربية بطريقة مبسطة (أو فارغ إذا كان صحيحاً)"
  },
  "vocabularyTips": [
    {
      "word": "word or idiom",
      "level": "B1",
      "meaningAr": "المعنى بالعربية"
    }
  ],
  "suggestedRepliesEn": [
    "Suggested reply 1",
    "Suggested reply 2",
    "Suggested reply 3"
  ]
}`;

    // Format chat contents
    const contents = [
      ...history.slice(-8).map((msg: any) => ({
        role: msg.sender === 'user' ? 'user' : 'model',
        parts: [{ text: msg.textEn || msg.content || '' }],
      })),
      {
        role: 'user',
        parts: [{ text: userMessage }],
      },
    ];

    const ai = requireAi();
    let response;
    if (ai) {
      try {
        response = await ai.models.generateContent({
          model: 'gemini-3.8-flash',
          contents,
          config: {
            systemInstruction,
            responseMimeType: 'application/json',
            temperature: 0.7,
          },
        });
      } catch (e: any) {
        console.warn('gemini-3.8-flash spike, trying gemini-flash-latest:', e?.message);
        response = await ai.models.generateContent({
          model: 'gemini-flash-latest',
          contents,
          config: {
            systemInstruction,
            responseMimeType: 'application/json',
            temperature: 0.7,
          },
        });
      }
    }

    const text = response?.text || '{}';
    let data;
    try {
      data = JSON.parse(text);
    } catch {
      data = {
        responseEn: text,
        responseAr: 'ترجمة فورية للمحادثة التفاعلية',
        phoneticGuide: '',
        cefrLevelDetected: targetLevel,
        grammarFeedback: { hasError: false },
        vocabularyTips: [],
        suggestedRepliesEn: ['Yes, exactly.', 'Could you tell me more?', 'Thank you for your advice.'],
      };
    }

    // نفس الرد متاح بصيغة عقد Flutter (AiTutorResponse) حتى يصلح هذا المسار كـ proxy للتطبيق أيضاً
    const tutorFields = toTutorResponse(data, {
      originalSentence: userMessage,
      defaultLevel: targetLevel,
    });
    res.json({ success: true, data, ...(tutorFields ?? {}) });
  } catch (err: any) {
    console.error('Gemini AI Tutor Error:', err);
    res.status((err as { statusCode?: number })?.statusCode ?? 500).json({
      success: false,
      error: err?.message || 'Failed to generate response from Gemini AI',
    });
  }
});

// Prompt generator for speaking practice topics
app.post('/api/ai-tutor/topic-starter', aiGuard.burst, aiGuard.daily, async (req, res) => {
  try {
    const { scenario = 'airport', hobby = 'travel', targetLevel = 'B1' } = req.body;

    const systemInstruction = `You are "Aero", the English Speaking Coach. Create an engaging opening line in English to start a speaking conversation with the learner about "${scenario}" related to "${hobby}" at CEFR level "${targetLevel}".
Return ONLY a valid JSON object:
{
  "starterEn": "Opening question or statement to prompt the learner to speak.",
  "starterAr": "الترجمة العربية للبداية.",
  "suggestedRepliesEn": [
    "Quick reply 1",
    "Quick reply 2",
    "Quick reply 3"
  ]
}`;

    const ai = requireAi();
    let response;
    if (ai) {
      response = await ai.models.generateContent({
        model: 'gemini-3.8-flash',
        contents: [{ role: 'user', parts: [{ text: `Generate starter for scenario: ${scenario}, hobby: ${hobby}` }] }],
        config: {
          systemInstruction,
          responseMimeType: 'application/json',
          temperature: 0.7,
        },
      });
    }

    const text = response?.text || '{}';
    let data;
    try {
      data = JSON.parse(text);
    } catch {
      data = {
        starterEn: 'Hello! Are you ready to practice speaking English today?',
        starterAr: 'مرحباً! هل أنت مستعد للتدرب على تحدث الإنجليزية اليوم؟',
        suggestedRepliesEn: ['Yes, let’s do it!', 'I am ready.', 'Let’s start.'],
      };
    }

    res.json({ success: true, data });
  } catch (err: any) {
    console.error('Starter generation error:', err);
    res.status((err as { statusCode?: number })?.statusCode ?? 500).json({ success: false, error: err?.message });
  }
});

// Live Interactive Voice Call Endpoint (Continuous Call Partner & Teacher)
app.post('/api/ai-tutor/call-turn', aiGuard.burst, aiGuard.daily, async (req, res) => {
  try {
    const {
      userSpeech,
      history = [],
      callMode = 'placement_test', // 'placement_test' | 'direct_lesson' | 'roleplay_call'
      turnIndex = 1,
      topic = 'Football & Sports',
      currentCefrEstimate = 'B1',
    } = req.body;

    let modeInstruction = '';
    if (callMode === 'placement_test') {
      modeInstruction = `You are conducting an interactive spoken English Placement Test (اختبار تحديد المستوى الشفهي).
Turn ${turnIndex}: Ask the learner a question tailored to test their CEFR level progression (start A1/A2, then progress to B1/B2/C1 based on their responses).
Evaluate their grammar, vocabulary, and sentence structure.
Be warmly conversational as an examiner. Keep your spoken response to 1-2 natural spoken sentences so it feels like a real phone call.`;
    } else if (callMode === 'direct_lesson') {
      modeInstruction = `You are a private 1-on-1 English Teacher (معلم إنجليزي خصوصي ومباشر) teaching the learner.
Topic: "${topic}".
Turn ${turnIndex}: Directly teach them a key grammar rule, idiom, or pronunciation tip relevant to the topic.
Give one clear example, and challenge the learner to speak a sentence using what you just taught them.
Keep your response conversational, concise (2 sentences), and encouraging.`;
    } else {
      modeInstruction = `You are a native English conversational partner in an active phone call simulation.
Scenario: "${topic}".
Speak naturally, use realistic idioms, and keep the conversation flowing smoothly.
Keep your response to 2 short natural spoken sentences.`;
    }

    const systemInstruction = `You are "Aero", a top-tier, friendly native English Voice Call Coach in the "BeFahm" app (by mouh ait mbark).
You are currently on a LIVE VOICE CALL with the user.

${modeInstruction}

IMPORTANT RULES:
1. Spoken response must be concise, warm, natural, and conversational (1-2 sentences maximum) so it sounds like a real phone conversation.
2. Provide an instant, clean Arabic translation.
3. Detect grammar or phrasing mistakes kindly in grammarFeedback.
4. Provide a phonetic guide for the core sentence.
5. Provide a preliminary estimated CEFR level based on what the user just said.
6. Provide 2-3 quick suggested phrases the user could say in response.

Return STRICTLY a JSON object without markdown formatting:
{
  "spokenResponseEn": "What Aero says out loud on the call",
  "translationAr": "الترجمة العربية للرد",
  "phoneticGuide": "IPA transcription for key spoken part",
  "estimatedCefr": "A1" | "A2" | "B1" | "B2" | "C1",
  "grammarCorrection": {
    "hasError": boolean,
    "userOriginal": "what user said incorrectly",
    "corrected": "native corrected version",
    "explanationAr": "شرح الخطأ بالعربية"
  },
  "teacherTipAr": "نصيحة تعليمية فورية من المعلم",
  "suggestedRepliesEn": [
    "Suggested phrase 1",
    "Suggested phrase 2"
  ]
}`;

    const contents = [
      ...history.slice(-8).map((msg: any) => ({
        role: msg.sender === 'user' ? 'user' : 'model',
        parts: [{ text: msg.textEn || msg.content || '' }],
      })),
      {
        role: 'user',
        parts: [{ text: userSpeech || 'Hello!' }],
      },
    ];

    const ai = requireAi();
    let response;
    if (ai) {
      try {
        response = await ai.models.generateContent({
          model: 'gemini-3.8-flash',
          contents,
          config: {
            systemInstruction,
            responseMimeType: 'application/json',
            temperature: 0.7,
          },
        });
      } catch (e: any) {
        console.warn('Fallback to gemini-flash-latest for call-turn:', e?.message);
        response = await ai.models.generateContent({
          model: 'gemini-flash-latest',
          contents,
          config: {
            systemInstruction,
            responseMimeType: 'application/json',
            temperature: 0.7,
          },
        });
      }
    }

    const text = response?.text || '{}';
    let data;
    try {
      data = JSON.parse(text);
    } catch {
      data = {
        spokenResponseEn: "That's great! Could you tell me a little more about your experience?",
        translationAr: "رائع جداً! هل يمكنك إخباري بالمزيد عن تجربتك؟",
        estimatedCefr: currentCefrEstimate,
        grammarCorrection: { hasError: false },
        teacherTipAr: "واصل التحدث بجمل واضحة وثقة.",
        suggestedRepliesEn: ["Yes, absolutely.", "I would love to."],
      };
    }

    res.json({ success: true, data });
  } catch (err: any) {
    console.error('Call turn error:', err);
    res.status((err as { statusCode?: number })?.statusCode ?? 500).json({ success: false, error: err?.message || 'Error processing call turn' });
  }
});

// Comprehensive CEFR Diagnostic Assessment & Report Generator
app.post('/api/ai-tutor/level-assessment', aiGuard.burst, aiGuard.daily, async (req, res) => {
  try {
    const { transcript = [], targetHobby = 'football', durationSeconds = 120 } = req.body;

    const transcriptText = transcript
      .map((t: any) => `${t.sender.toUpperCase()}: ${t.textEn}`)
      .join('\n');

    const systemInstruction = `You are the Chief CEFR Examiner for "BeFahm" app (created by mouh ait mbark).
Analyze this oral conversation transcript of a learner during a live phone call test.
Assess their exact CEFR level according to Council of Europe guidelines (A1, A2, B1, B2, C1).

Return STRICTLY a JSON object without markdown formatting:
{
  "assignedLevel": "A1" | "A2" | "B1" | "B2" | "C1",
  "levelTitleAr": "e.g. المستوى المتوسط B1 - قادر على إجراء محادثات رياضية ويومية",
  "levelDescriptionAr": "وصف تفصيلي ودقيق لمستوى المتعلم ونقاط قوته الشفهية",
  "grammarScore": number between 40 and 98,
  "pronunciationScore": number between 45 and 95,
  "vocabularyScore": number between 40 and 96,
  "fluencyScore": number between 35 and 98,
  "overallConfidence": number between 50 and 95,
  "strengthsAr": [
    "نقطة قوة 1 تميز بها في المكالمة",
    "نقطة قوة 2"
  ],
  "areasToImproveAr": [
    "مجال للتحسين 1",
    "مجال للتحسين 2"
  ],
  "correctedMistakes": [
    {
      "original": "الجملة الخاطئة التي قالها المتعلم",
      "corrected": "الصياغة الأصلية الصحيحة بالإنجليزية",
      "explanationAr": "شرح الخطأ بالعربية"
    }
  ],
  "recommendedStudyTrackAr": "الخطة المقترحة للأيام الـ 60 القادمة بناءً على هذا المستوى واهتماماته في ${targetHobby}"
}`;

    const ai = requireAi();
    let response;
    if (ai) {
      try {
        response = await ai.models.generateContent({
          model: 'gemini-3.8-flash',
          contents: [{ role: 'user', parts: [{ text: `Evaluate this oral interview transcript:\n${transcriptText}` }] }],
          config: {
            systemInstruction,
            responseMimeType: 'application/json',
            temperature: 0.5,
          },
        });
      } catch (e: any) {
        console.warn('Fallback to gemini-flash-latest for assessment:', e?.message);
        response = await ai.models.generateContent({
          model: 'gemini-flash-latest',
          contents: [{ role: 'user', parts: [{ text: `Evaluate this oral interview transcript:\n${transcriptText}` }] }],
          config: {
            systemInstruction,
            responseMimeType: 'application/json',
            temperature: 0.5,
          },
        });
      }
    }

    const text = response?.text || '{}';
    let data;
    try {
      data = JSON.parse(text);
    } catch {
      data = {
        assignedLevel: 'B1',
        levelTitleAr: 'المستوى المتوسط B1 - جاهز للانطلاق نحو الطلاقة',
        levelDescriptionAr: 'أظهرت قدرة جيدة على التعبير وصياغة الجمل الأساسية في المحادثة الشفهية.',
        grammarScore: 78,
        pronunciationScore: 82,
        vocabularyScore: 75,
        fluencyScore: 80,
        overallConfidence: 85,
        strengthsAr: ['القدرة على المبادرة بالإجابة', 'فهم سريع لأسئلة المعلم'],
        areasToImproveAr: ['استخدام أدوات التعريف a / the', 'الربط بين الأزمنة الماضية'],
        correctedMistakes: [],
        recommendedStudyTrackAr: 'خطة 60 يوماً تركز على المحادثات الرياضية وبناء الجمل المعقدة.',
      };
    }

    res.json({ success: true, data });
  } catch (err: any) {
    console.error('Level assessment error:', err);
    res.status((err as { statusCode?: number })?.statusCode ?? 500).json({ success: false, error: err?.message });
  }
});

// Vite middleware in development, static files in production
if (process.env.NODE_ENV === 'production') {
  app.use(express.static('dist'));
  app.get('*', (req, res) => {
    res.sendFile('dist/index.html', { root: '.' });
  });
} else {
  const vite = await createViteServer({
    server: { middlewareMode: true, hmr: false },
    appType: 'spa',
  });
  app.use(vite.middlewares);
}

const server = app.listen(PORT, '0.0.0.0', () => {
  console.log(`Server listening on http://0.0.0.0:${PORT} (storage: ${storage.kind})`);
});

const shutdown = () => {
  storage.close();
  server.close(() => process.exit(0));
};
process.on('SIGINT', shutdown);
process.on('SIGTERM', shutdown);
