import express from 'express';
import { createServer as createViteServer } from 'vite';
import { GoogleGenAI } from '@google/genai';
import dotenv from 'dotenv';

dotenv.config();

const app = express();
const PORT = 3000;

app.use(express.json());

// Initialize Google Gemini SDK with system User-Agent header
const ai = new GoogleGenAI({
  apiKey: process.env.GEMINI_API_KEY,
  httpOptions: {
    headers: {
      'User-Agent': 'aistudio-build',
    },
  },
});

// Gemini AI Speaking & Conversation Partner Endpoint
app.post('/api/ai-tutor/chat', async (req, res) => {
  try {
    const {
      userMessage,
      history = [],
      scenario = 'airport',
      targetLevel = 'B1',
      hobby = 'football',
    } = req.body;

    if (!userMessage || typeof userMessage !== 'string') {
      return res.status(400).json({ success: false, error: 'User message is required.' });
    }

    const systemInstruction = `You are "Aero", an inspiring, supportive, and highly capable English Speaking Coach & Conversational Partner in the "English Journey 60" app (created by mouh ait mbark).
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

    let response;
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

    const text = response.text || '{}';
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

    res.json({ success: true, data });
  } catch (err: any) {
    console.error('Gemini AI Tutor Error:', err);
    res.status(500).json({
      success: false,
      error: err?.message || 'Failed to generate response from Gemini AI',
    });
  }
});

// Prompt generator for speaking practice topics
app.post('/api/ai-tutor/topic-starter', async (req, res) => {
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

    const response = await ai.models.generateContent({
      model: 'gemini-3.8-flash',
      contents: [{ role: 'user', parts: [{ text: `Generate starter for scenario: ${scenario}, hobby: ${hobby}` }] }],
      config: {
        systemInstruction,
        responseMimeType: 'application/json',
        temperature: 0.7,
      },
    });

    const text = response.text || '{}';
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
    res.status(500).json({ success: false, error: err?.message });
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
    server: { middlewareMode: true },
    appType: 'spa',
  });
  app.use(vite.middlewares);
}

app.listen(PORT, '0.0.0.0', () => {
  console.log(`Server listening on http://0.0.0.0:${PORT}`);
});
