import React, { useState, useRef, useEffect } from 'react';
import {
  Mic,
  MicOff,
  Volume2,
  VolumeX,
  Send,
  Sparkles,
  RefreshCw,
  Trophy,
  Plane,
  Cpu,
  Coffee,
  Briefcase,
  AlertCircle,
  CheckCircle2,
  ChevronDown,
  Layers,
  ArrowRight,
  Bookmark,
  Wifi,
  WifiOff,
  Flame,
  Bot,
  User,
  Sliders,
  HelpCircle
} from 'lucide-react';
import {
  OfflineNlpEngine,
  availableScenarios,
  ChatScenario,
  GrammarCorrection
} from '../data/offlineNlpEngine';

interface AiMessage {
  id: string;
  sender: 'user' | 'agent';
  textEn: string;
  textAr?: string;
  phoneticGuide?: string;
  cefrLevelDetected?: string;
  grammarFeedback?: {
    hasError: boolean;
    userOriginalSnippet?: string;
    correctionSnippet?: string;
    explanationAr?: string;
  };
  vocabularyTips?: Array<{
    word: string;
    level: string;
    meaningAr: string;
  }>;
  suggestedRepliesEn?: string[];
  timestamp: string;
  isAudioPlaying?: boolean;
}

export function AiSpeakingAgentTab() {
  // Engine Mode: 'gemini' (Gemini 3.8 Flash Online) vs 'offline' (100% Local Rule Engine)
  const [engineMode, setEngineMode] = useState<'gemini' | 'offline'>('gemini');

  // Conversation Scenarios
  const scenarios = [
    {
      id: 'football_match',
      titleAr: 'تكتيك كرة القدم والمؤتمر الصحفي',
      titleEn: 'Football Tactics & Post-Match Press',
      hobby: 'football',
      icon: Trophy,
      level: 'B1-B2',
      defaultPromptEn: 'Welcome! What tactical changes did the manager make in the second half to turn the game around?',
      defaultPromptAr: 'أهلاً بك! ما هي التغييرات التكتيكية التي أجراها المدرب في الشوط الثاني لتغيير مجرى المباراة؟',
    },
    {
      id: 'airport_checkin',
      titleAr: 'مكتب السفر والجوازات بالمطار',
      titleEn: 'Airport Check-in & Immigration',
      hobby: 'travel',
      icon: Plane,
      level: 'A1-A2',
      defaultPromptEn: 'Good morning! Welcome to London Heathrow. May I please see your passport and boarding pass?',
      defaultPromptAr: 'صباح الخير! مرحباً بك في مطار لندن هيثرو. هل يمكنني رؤية جواز سفرك وبطاقة صعود الطائرة من فضلك؟',
    },
    {
      id: 'tech_interview',
      titleAr: 'مقابلة عمل برمجية وتقنية',
      titleEn: 'Software Engineering Job Interview',
      hobby: 'tech',
      icon: Cpu,
      level: 'B2-C1',
      defaultPromptEn: 'Hi there! Could you explain how you designed the offline data persistence architecture in your recent project?',
      defaultPromptAr: 'أهلاً بك! هل يمكنك شرح كيفية تصميم معمارية حفظ البيانات دون إنترنت في مشروعك الأخير؟',
    },
    {
      id: 'coffee_social',
      titleAr: 'مقهى ولقاء تعارف غير رسمي',
      titleEn: 'Coffee Shop & Casual Small Talk',
      hobby: 'general',
      icon: Coffee,
      level: 'A2-B1',
      defaultPromptEn: 'Hey! Nice coffee shop, isn’t it? What drink did you order today?',
      defaultPromptAr: 'مرحباً! مقهى جميل، أليس كذلك؟ ما هو المشروب الذي طلبته اليوم؟',
    },
    {
      id: 'business_pitch',
      titleAr: 'عرض فكرة مشروع وتفاوض',
      titleEn: 'Startup Pitch & Client Meeting',
      hobby: 'business',
      icon: Briefcase,
      level: 'B2-C1',
      defaultPromptEn: 'Good afternoon. We are reviewing your app proposal. What makes your solution unique compared to competitors?',
      defaultPromptAr: 'مساء الخير. نحن نراجع مقترح تطبيقك. ما الذي يجعل حلك فريداً مقارنة بالمنافسين؟',
    },
  ];

  const [selectedScenarioId, setSelectedScenarioId] = useState<string>('football_match');
  const [targetLevel, setTargetLevel] = useState<'A1' | 'A2' | 'B1' | 'B2' | 'C1'>('B1');
  const [inputText, setInputText] = useState<string>('');
  const [isLoading, setIsLoading] = useState<boolean>(false);
  const [isRecording, setIsRecording] = useState<boolean>(false);
  const [autoSpeak, setAutoSpeak] = useState<boolean>(true);
  const [speechRate, setSpeechRate] = useState<number>(1.0);
  const [currentlySpeakingId, setCurrentlySpeakingId] = useState<string | null>(null);
  const [savedWords, setSavedWords] = useState<string[]>([]);
  const [showSavedToast, setShowSavedToast] = useState<string | null>(null);

  const activeScenario = scenarios.find((s) => s.id === selectedScenarioId) || scenarios[0];
  const chatEndRef = useRef<HTMLDivElement>(null);
  const recognitionRef = useRef<any>(null);

  // Initial greeting
  const [messages, setMessages] = useState<AiMessage[]>([
    {
      id: 'msg_init',
      sender: 'agent',
      textEn: activeScenario.defaultPromptEn,
      textAr: activeScenario.defaultPromptAr,
      phoneticGuide: '/ˈwel.kəm/ • What tactical changes did the manager make?',
      cefrLevelDetected: activeScenario.level.split('-')[0],
      vocabularyTips: [
        { word: 'tactical changes', level: 'B1', meaningAr: 'تغييرات تكتيكية' },
        { word: 'turn the game around', level: 'B2', meaningAr: 'قلب مجريات المباراة' },
      ],
      suggestedRepliesEn: [
        'He switched to a 4-3-3 formation and pressed higher.',
        'The substitutions brought fresh energy to the midfield.',
        'They focused on quick counter-attacks down the flanks.',
      ],
      timestamp: new Date().toLocaleTimeString('ar-EG', { hour: '2-digit', minute: '2-digit' }),
    },
  ]);

  // Scroll to bottom on new message
  useEffect(() => {
    chatEndRef.current?.scrollIntoView({ behavior: 'smooth' });
  }, [messages, isLoading]);

  // Speech Recognition setup (Web Speech API)
  useEffect(() => {
    const SpeechRecognition =
      (window as any).SpeechRecognition || (window as any).webkitSpeechRecognition;
    if (SpeechRecognition) {
      const recognition = new SpeechRecognition();
      recognition.continuous = false;
      recognition.interimResults = false;
      recognition.lang = 'en-US';

      recognition.onstart = () => {
        setIsRecording(true);
      };

      recognition.onresult = (event: any) => {
        const transcript = event.results[0][0].transcript;
        if (transcript) {
          setInputText(transcript);
          // Automatically send after voice capture
          handleSendMessage(transcript);
        }
      };

      recognition.onerror = (event: any) => {
        console.warn('Speech recognition error:', event.error);
        setIsRecording(false);
      };

      recognition.onend = () => {
        setIsRecording(false);
      };

      recognitionRef.current = recognition;
    }
  }, [selectedScenarioId, engineMode, targetLevel]);

  // Play spoken text with browser TTS
  const speakText = (text: string, msgId: string) => {
    if (!('speechSynthesis' in window)) return;

    window.speechSynthesis.cancel();
    if (currentlySpeakingId === msgId) {
      setCurrentlySpeakingId(null);
      return;
    }

    const utterance = new SpeechSynthesisUtterance(text);
    utterance.lang = 'en-US';
    utterance.rate = speechRate;

    // Pick best native English voice if available
    const voices = window.speechSynthesis.getVoices();
    const englishVoice =
      voices.find((v) => v.lang.startsWith('en') && (v.name.includes('Natural') || v.name.includes('Google') || v.name.includes('Samantha'))) ||
      voices.find((v) => v.lang.startsWith('en'));
    if (englishVoice) {
      utterance.voice = englishVoice;
    }

    utterance.onstart = () => setCurrentlySpeakingId(msgId);
    utterance.onend = () => setCurrentlySpeakingId(null);
    utterance.onerror = () => setCurrentlySpeakingId(null);

    window.speechSynthesis.speak(utterance);
  };

  // Switch scenario
  const handleSelectScenario = (sc: typeof scenarios[0]) => {
    setSelectedScenarioId(sc.id);
    if ('speechSynthesis' in window) window.speechSynthesis.cancel();
    setCurrentlySpeakingId(null);

    const initMsg: AiMessage = {
      id: `init_${Date.now()}`,
      sender: 'agent',
      textEn: sc.defaultPromptEn,
      textAr: sc.defaultPromptAr,
      cefrLevelDetected: sc.level.split('-')[0],
      suggestedRepliesEn:
        sc.id === 'airport_checkin'
          ? [
              'Good morning! Here is my passport and ticket.',
              'I would like to request a window seat, please.',
              'How many bags am I allowed to check in?',
            ]
          : sc.id === 'tech_interview'
          ? [
              'We implemented a local SQLite database with Drift and Riverpod.',
              'All queries run asynchronously with sub-millisecond latency.',
              'We separated presentation from domain logic following Clean Architecture.',
            ]
          : sc.id === 'coffee_social'
          ? [
              'I ordered an iced caramel latte. It’s my favorite.',
              'The atmosphere here is really calm and productive.',
              'Are you working on something interesting today?',
            ]
          : [
              'He switched to a 4-3-3 formation and pressed higher.',
              'The substitutions brought fresh energy to the midfield.',
              'They focused on quick counter-attacks down the flanks.',
            ],
      timestamp: new Date().toLocaleTimeString('ar-EG', { hour: '2-digit', minute: '2-digit' }),
    };

    setMessages([initMsg]);
    if (autoSpeak) {
      speakText(initMsg.textEn, initMsg.id);
    }
  };

  // Toggle voice recording
  const handleToggleRecord = () => {
    if (isRecording) {
      recognitionRef.current?.stop();
      setIsRecording(false);
    } else {
      if (recognitionRef.current) {
        try {
          recognitionRef.current.start();
        } catch {
          setIsRecording(false);
        }
      } else {
        alert('ميزة التعرف الصوتي غير مدعومة في هذا المتصفح. يمكنك الكتابة مباشرة.');
      }
    }
  };

  // Send message to Gemini AI or Offline Engine
  const handleSendMessage = async (textToSend?: string) => {
    const text = (textToSend || inputText).trim();
    if (!text || isLoading) return;

    setInputText('');
    const userMsgId = `user_${Date.now()}`;
    const userMsg: AiMessage = {
      id: userMsgId,
      sender: 'user',
      textEn: text,
      timestamp: new Date().toLocaleTimeString('ar-EG', { hour: '2-digit', minute: '2-digit' }),
    };

    const newMessages = [...messages, userMsg];
    setMessages(newMessages);
    setIsLoading(true);

    if (engineMode === 'offline') {
      // Offline 100% Local Rule Engine
      setTimeout(() => {
        const nlpResult = OfflineNlpEngine.processUserInput(
          text,
          activeScenario.id,
          newMessages.length
        );

        const agentMsgId = `agent_${Date.now()}`;
        const agentMsg: AiMessage = {
          id: agentMsgId,
          sender: 'agent',
          textEn: nlpResult.responseTextEn,
          textAr: nlpResult.responseTextAr,
          cefrLevelDetected: targetLevel,
          grammarFeedback: nlpResult.grammarCorrection
            ? {
                hasError: true,
                userOriginalSnippet: nlpResult.grammarCorrection.originalInput,
                correctionSnippet: nlpResult.grammarCorrection.correctedSentenceEn,
                explanationAr: nlpResult.grammarCorrection.explanationAr,
              }
            : { hasError: false },
          suggestedRepliesEn: nlpResult.quickSuggestionsEn || [
            'Could you please clarify that?',
            'Yes, that makes total sense.',
            'What would you recommend next?',
          ],
          timestamp: new Date().toLocaleTimeString('ar-EG', { hour: '2-digit', minute: '2-digit' }),
        };

        setMessages((prev) => [...prev, agentMsg]);
        setIsLoading(false);
        if (autoSpeak) {
          speakText(agentMsg.textEn, agentMsg.id);
        }
      }, 400);
      return;
    }

    // Online Gemini 3.8 Flash Agent
    try {
      const response = await fetch('/api/ai-tutor/chat', {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({
          userMessage: text,
          history: newMessages.slice(-6).map((m) => ({
            sender: m.sender,
            textEn: m.textEn,
          })),
          scenario: activeScenario.titleEn,
          hobby: activeScenario.hobby,
          targetLevel,
        }),
      });

      const resJson = await response.json();
      if (!resJson.success) {
        throw new Error(resJson.error || 'Server error');
      }

      const data = resJson.data;
      const agentMsgId = `agent_${Date.now()}`;
      const agentMsg: AiMessage = {
        id: agentMsgId,
        sender: 'agent',
        textEn: data.responseEn || 'Great! Let us continue our practice.',
        textAr: data.responseAr || 'ممتاز! دعنا نواصل تدريبنا.',
        phoneticGuide: data.phoneticGuide,
        cefrLevelDetected: data.cefrLevelDetected || targetLevel,
        grammarFeedback: data.grammarFeedback,
        vocabularyTips: data.vocabularyTips || [],
        suggestedRepliesEn: data.suggestedRepliesEn || [
          'Yes, I understand.',
          'Could you repeat that more slowly?',
          'Let’s move to the next point.',
        ],
        timestamp: new Date().toLocaleTimeString('ar-EG', { hour: '2-digit', minute: '2-digit' }),
      };

      setMessages((prev) => [...prev, agentMsg]);
      if (autoSpeak) {
        speakText(agentMsg.textEn, agentMsg.id);
      }
    } catch (err: any) {
      console.warn('Gemini chat fallback to offline rule:', err);
      // Seamless fallback to offline engine if server is unreachable
      const fallbackResult = OfflineNlpEngine.processUserInput(text, activeScenario.id, 2);
      const agentMsgId = `agent_fb_${Date.now()}`;
      const fallbackMsg: AiMessage = {
        id: agentMsgId,
        sender: 'agent',
        textEn: fallbackResult.responseTextEn,
        textAr: fallbackResult.responseTextAr + ' (وضع الطوارئ دون إنترنت)',
        grammarFeedback: fallbackResult.grammarCorrection
          ? {
              hasError: true,
              userOriginalSnippet: fallbackResult.grammarCorrection.originalInput,
              correctionSnippet: fallbackResult.grammarCorrection.correctedSentenceEn,
              explanationAr: fallbackResult.grammarCorrection.explanationAr,
            }
          : { hasError: false },
        suggestedRepliesEn: fallbackResult.quickSuggestionsEn,
        timestamp: new Date().toLocaleTimeString('ar-EG', { hour: '2-digit', minute: '2-digit' }),
      };

      setMessages((prev) => [...prev, fallbackMsg]);
      if (autoSpeak) {
        speakText(fallbackMsg.textEn, fallbackMsg.id);
      }
    } finally {
      setIsLoading(false);
    }
  };

  // Save word to Leitner deck
  const handleSaveWord = (word: string) => {
    if (!savedWords.includes(word)) {
      setSavedWords((prev) => [...prev, word]);
      setShowSavedToast(word);
      setTimeout(() => setShowSavedToast(null), 3000);
    }
  };

  return (
    <div className="space-y-6">
      {/* Top Banner & AI Agent Hologram Header */}
      <div className="bg-gradient-to-r from-[#070b14] via-[#0e172a] to-[#070b14] border border-[#00e5b0]/30 rounded-3xl p-6 sm:p-7 relative overflow-hidden shadow-2xl">
        {/* Ambient Glow Orbs */}
        <div className="absolute -top-12 -right-12 w-48 h-48 bg-[#00e5b0]/15 rounded-full blur-3xl pointer-events-none"></div>
        <div className="absolute -bottom-12 -left-12 w-48 h-48 bg-[#38bdf8]/15 rounded-full blur-3xl pointer-events-none"></div>

        <div className="flex flex-col lg:flex-row lg:items-center justify-between gap-6 relative z-10">
          <div className="flex items-start sm:items-center gap-4">
            {/* Hologram Voice Avatar with Animated Pulse Rings */}
            <div className="relative shrink-0">
              <div
                className={`w-16 h-16 sm:w-20 sm:h-20 rounded-2xl flex items-center justify-center transition-all duration-500 shadow-xl border ${
                  isRecording
                    ? 'bg-gradient-to-tr from-rose-500 to-amber-500 border-rose-400 shadow-rose-500/30 animate-pulse'
                    : currentlySpeakingId
                    ? 'bg-gradient-to-tr from-[#00e5b0] to-cyan-400 border-[#00e5b0] shadow-[#00e5b0]/40'
                    : 'bg-[#141f33] border-[#22334f]'
                }`}
              >
                {isRecording ? (
                  <Mic className="w-8 h-8 text-white animate-bounce" />
                ) : currentlySpeakingId ? (
                  <Volume2 className="w-8 h-8 text-[#070a12] animate-pulse" />
                ) : (
                  <Bot className="w-8 h-8 text-[#00e5b0]" />
                )}
              </div>

              {/* Pulsing audio rings */}
              {(isRecording || currentlySpeakingId) && (
                <span className="absolute -inset-1 rounded-2xl border-2 border-[#00e5b0]/60 animate-ping pointer-events-none"></span>
              )}

              <span className="absolute -bottom-1 -right-1 flex h-4 w-4">
                <span className="animate-ping absolute inline-flex h-full w-full rounded-full bg-[#00e5b0] opacity-75"></span>
                <span className="relative inline-flex rounded-full h-4 w-4 bg-[#00e5b0] border-2 border-[#070b14]"></span>
              </span>
            </div>

            <div className="space-y-1.5">
              <div className="flex flex-wrap items-center gap-2">
                <span className="text-xs font-black uppercase tracking-wider text-[#00e5b0] bg-[#00e5b0]/15 border border-[#00e5b0]/30 px-2.5 py-0.5 rounded-full flex items-center gap-1">
                  <Sparkles className="w-3 h-3" />
                  Aero Voice AI Agent
                </span>
                <span className="text-[11px] font-bold text-slate-400 bg-[#141f33] px-2 py-0.5 rounded-full border border-[#22334f]">
                  Powered by Gemini 3.8 Flash & Offline Engine
                </span>
              </div>
              <h2 className="text-xl sm:text-2xl font-black text-white">
                المساعد الصوتي الذكي للتحدث التفاعلي • AI Speaking Partner
              </h2>
              <p className="text-xs sm:text-sm text-[#8b9bb4] max-w-2xl leading-relaxed">
                تحدث بحرية باللغة الإنجليزية في مواقف واقعية مستوحاة من هواياتك، واستمع لنطق متحدث أصلي مع تصحيح فوري لقواعدك اللغوية وترجمة دقيقة لكل جملة.
              </p>
            </div>
          </div>

          {/* Engine Mode Switch & Level Selector */}
          <div className="bg-[#0b101d]/90 border border-[#1f2b42] rounded-2xl p-4 sm:w-84 shrink-0 space-y-3 shadow-xl backdrop-blur">
            <div className="flex items-center justify-between text-xs font-bold text-white pb-2 border-b border-[#1f2b42]">
              <span className="flex items-center gap-1.5">
                <Sliders className="w-3.5 h-3.5 text-[#00e5b0]" />
                محرك المحادثة:
              </span>
              <div className="flex items-center p-0.5 bg-[#141f33] rounded-xl border border-[#22334f]">
                <button
                  onClick={() => setEngineMode('gemini')}
                  className={`px-2.5 py-1 rounded-lg text-[10px] font-black transition flex items-center gap-1 cursor-pointer ${
                    engineMode === 'gemini'
                      ? 'bg-[#00e5b0] text-[#070b14] shadow'
                      : 'text-[#8b9bb4] hover:text-white'
                  }`}
                >
                  <Wifi className="w-3 h-3" />
                  Gemini AI
                </button>
                <button
                  onClick={() => setEngineMode('offline')}
                  className={`px-2.5 py-1 rounded-lg text-[10px] font-black transition flex items-center gap-1 cursor-pointer ${
                    engineMode === 'offline'
                      ? 'bg-[#00e5b0] text-[#070b14] shadow'
                      : 'text-[#8b9bb4] hover:text-white'
                  }`}
                >
                  <WifiOff className="w-3 h-3" />
                  أوفلاين 100%
                </button>
              </div>
            </div>

            {/* Target CEFR Level Slider */}
            <div className="space-y-1.5">
              <div className="flex items-center justify-between text-[11px] font-bold">
                <span className="text-[#8b9bb4]">المستوى المستهدف (CEFR):</span>
                <span className="text-[#00e5b0] font-mono font-black">{targetLevel}</span>
              </div>
              <div className="grid grid-cols-5 gap-1">
                {(['A1', 'A2', 'B1', 'B2', 'C1'] as const).map((lvl) => (
                  <button
                    key={lvl}
                    onClick={() => setTargetLevel(lvl)}
                    className={`py-1 rounded-lg text-[10px] font-bold border transition cursor-pointer ${
                      targetLevel === lvl
                        ? 'bg-[#00e5b0] text-[#070b14] border-[#00e5b0] font-black'
                        : 'bg-[#141f33] text-[#8b9bb4] border-[#22334f] hover:text-white'
                    }`}
                  >
                    {lvl}
                  </button>
                ))}
              </div>
            </div>

            {/* Auto-Speech & Speed Controls */}
            <div className="flex items-center justify-between pt-1 text-[11px]">
              <label className="flex items-center gap-1.5 text-[#8b9bb4] cursor-pointer">
                <input
                  type="checkbox"
                  checked={autoSpeak}
                  onChange={(e) => setAutoSpeak(e.target.checked)}
                  className="rounded accent-[#00e5b0] w-3.5 h-3.5"
                />
                <span>نطق الرد تلقائياً 🔊</span>
              </label>

              <div className="flex items-center gap-1 text-[10px] font-bold">
                <span className="text-[#8b9bb4]">السرعة:</span>
                {[0.8, 1.0, 1.2].map((rate) => (
                  <button
                    key={rate}
                    onClick={() => setSpeechRate(rate)}
                    className={`px-1.5 py-0.5 rounded border ${
                      speechRate === rate
                        ? 'bg-[#00e5b0]/20 text-[#00e5b0] border-[#00e5b0]'
                        : 'bg-[#141f33] text-[#8b9bb4] border-[#22334f]'
                    }`}
                  >
                    {rate}x
                  </button>
                ))}
              </div>
            </div>
          </div>
        </div>
      </div>

      {/* Scenarios Carousel Selector */}
      <div className="space-y-2">
        <div className="flex items-center justify-between px-1">
          <span className="text-xs font-black text-white flex items-center gap-1.5">
            <Flame className="w-4 h-4 text-[#00e5b0]" />
            اختر سياق المحادثة المفضل لديك:
          </span>
          <span className="text-[11px] text-[#8b9bb4]">
            {scenarios.length} سيناريوهات جاهزة للمحادثة الصوتية
          </span>
        </div>

        <div className="grid grid-cols-1 sm:grid-cols-2 lg:grid-cols-5 gap-2.5">
          {scenarios.map((sc) => {
            const Icon = sc.icon;
            const isSelected = selectedScenarioId === sc.id;
            return (
              <button
                key={sc.id}
                onClick={() => handleSelectScenario(sc)}
                className={`p-3.5 rounded-2xl text-right transition border cursor-pointer relative flex flex-col justify-between gap-2 ${
                  isSelected
                    ? 'bg-gradient-to-br from-[#12223a] to-[#0c1626] border-[#00e5b0] shadow-lg shadow-[#00e5b0]/15'
                    : 'bg-[#0b101d] border-[#1a2538] hover:border-[#2b3a55] hover:bg-[#0f172a]'
                }`}
              >
                <div className="flex items-center justify-between w-full">
                  <div
                    className={`w-8 h-8 rounded-xl flex items-center justify-center ${
                      isSelected ? 'bg-[#00e5b0] text-[#070b14]' : 'bg-[#141f33] text-[#00e5b0]'
                    }`}
                  >
                    <Icon className="w-4 h-4" />
                  </div>
                  <span
                    className={`text-[9px] font-mono px-2 py-0.5 rounded-full font-bold ${
                      isSelected
                        ? 'bg-[#00e5b0]/20 text-[#00e5b0] border border-[#00e5b0]/40'
                        : 'bg-[#141f33] text-[#8b9bb4]'
                    }`}
                  >
                    {sc.level}
                  </span>
                </div>

                <div>
                  <div className="text-xs font-bold text-white">{sc.titleAr}</div>
                  <div className="text-[10px] text-[#8b9bb4] font-sans truncate" dir="ltr">
                    {sc.titleEn}
                  </div>
                </div>

                {isSelected && (
                  <div className="w-full h-1 bg-[#00e5b0] rounded-full mt-1 shadow-sm"></div>
                )}
              </button>
            );
          })}
        </div>
      </div>

      {/* Main Chat & Speaking Stage */}
      <div className="bg-[#090e1a] border border-[#1a2538] rounded-3xl overflow-hidden shadow-2xl flex flex-col min-h-[560px]">
        {/* Chat Stage Header */}
        <div className="px-5 py-3.5 bg-[#0e1626] border-b border-[#1a2538] flex items-center justify-between flex-wrap gap-2">
          <div className="flex items-center gap-2.5">
            <span className="w-2.5 h-2.5 rounded-full bg-[#00e5b0] animate-pulse"></span>
            <div>
              <span className="text-xs font-black text-white">
                {activeScenario.titleAr} • {activeScenario.titleEn}
              </span>
              <div className="text-[10px] text-[#00e5b0]">
                {engineMode === 'gemini' ? 'متصل بنموذج Gemini 3.8 Flash المتحدث' : 'يعمل بالكامل داخل المتصفح أوفلاين'}
              </div>
            </div>
          </div>

          <div className="flex items-center gap-2">
            <button
              onClick={() => handleSelectScenario(activeScenario)}
              className="px-3 py-1 rounded-xl bg-[#141f33] border border-[#22334f] text-[#8b9bb4] hover:text-white text-xs font-bold transition flex items-center gap-1 cursor-pointer"
            >
              <RefreshCw className="w-3.5 h-3.5" />
              <span>إعادة بدء المحادثة</span>
            </button>
          </div>
        </div>

        {/* Message Stream */}
        <div className="flex-1 p-4 sm:p-6 overflow-y-auto space-y-4 max-h-[480px]">
          {messages.map((msg) => {
            const isAgent = msg.sender === 'agent';
            const isSpeakingThis = currentlySpeakingId === msg.id;

            return (
              <div
                key={msg.id}
                className={`flex gap-3 max-w-3xl ${isAgent ? 'mr-auto' : 'ml-auto flex-row-reverse'}`}
              >
                {/* Avatar Icon */}
                <div
                  className={`w-9 h-9 rounded-2xl shrink-0 flex items-center justify-center font-bold text-xs ${
                    isAgent
                      ? 'bg-gradient-to-tr from-[#00e5b0] to-cyan-400 text-[#070b14] shadow-md shadow-[#00e5b0]/20'
                      : 'bg-[#1e293b] text-white border border-[#334155]'
                  }`}
                >
                  {isAgent ? <Bot className="w-4 h-4" /> : <User className="w-4 h-4" />}
                </div>

                {/* Message Bubble Card */}
                <div className="space-y-2 max-w-2xl">
                  <div
                    className={`p-4 rounded-3xl space-y-2.5 transition border ${
                      isAgent
                        ? 'bg-[#0f172a]/90 border-[#1e293b] text-white shadow-xl'
                        : 'bg-[#00e5b0]/15 border-[#00e5b0]/40 text-white'
                    }`}
                  >
                    {/* Header line with timestamp and speaker button */}
                    <div className="flex items-center justify-between gap-3 text-[11px] pb-1 border-b border-[#1e293b]/60">
                      <div className="flex items-center gap-1.5 font-bold">
                        <span className={isAgent ? 'text-[#00e5b0]' : 'text-slate-300'}>
                          {isAgent ? 'Aero (Speaking Coach)' : 'أنت'}
                        </span>
                        {msg.cefrLevelDetected && (
                          <span className="px-1.5 py-0.2 rounded bg-[#070b14] text-[#00e5b0] border border-[#00e5b0]/30 font-mono text-[9px]">
                            {msg.cefrLevelDetected}
                          </span>
                        )}
                      </div>

                      <div className="flex items-center gap-2">
                        <span className="text-[#64748b] text-[10px] font-mono">{msg.timestamp}</span>
                        {isAgent && (
                          <button
                            onClick={() => speakText(msg.textEn, msg.id)}
                            className={`p-1 rounded-lg transition cursor-pointer ${
                              isSpeakingThis
                                ? 'bg-[#00e5b0] text-[#070b14] animate-pulse'
                                : 'text-[#00e5b0] hover:bg-[#00e5b0]/15'
                            }`}
                            title="استمع للنطق الصوتي"
                          >
                            <Volume2 className="w-4 h-4" />
                          </button>
                        )}
                      </div>
                    </div>

                    {/* Spoken English sentence */}
                    <div
                      className="text-sm sm:text-base font-sans text-left leading-relaxed text-white font-medium"
                      dir="ltr"
                    >
                      {msg.textEn}
                    </div>

                    {/* Phonetic Pronunciation Guide */}
                    {msg.phoneticGuide && (
                      <div className="text-[11px] font-mono text-cyan-300/90 text-left bg-[#070b14]/60 px-2.5 py-1 rounded-xl border border-cyan-500/20" dir="ltr">
                        🗣️ {msg.phoneticGuide}
                      </div>
                    )}

                    {/* Arabic Translation */}
                    {msg.textAr && (
                      <div className="text-xs text-[#94a3b8] pt-1.5 border-t border-[#1e293b]/80 leading-relaxed">
                        {msg.textAr}
                      </div>
                    )}

                    {/* Grammar Feedback / Doctor */}
                    {msg.grammarFeedback && msg.grammarFeedback.hasError && (
                      <div className="bg-rose-500/10 border border-rose-500/30 rounded-2xl p-3 text-xs text-rose-200 space-y-1.5">
                        <div className="flex items-center gap-1.5 font-bold text-rose-400">
                          <AlertCircle className="w-3.5 h-3.5" />
                          <span>تصحيح نحوي دقيق (Grammar Doctor):</span>
                        </div>
                        {msg.grammarFeedback.userOriginalSnippet && (
                          <div className="text-[11px] line-through text-slate-400 font-sans" dir="ltr">
                            {msg.grammarFeedback.userOriginalSnippet}
                          </div>
                        )}
                        {msg.grammarFeedback.correctionSnippet && (
                          <div className="text-xs font-bold text-emerald-400 font-sans" dir="ltr">
                            ✓ {msg.grammarFeedback.correctionSnippet}
                          </div>
                        )}
                        {msg.grammarFeedback.explanationAr && (
                          <div className="text-[11px] text-rose-100">
                            {msg.grammarFeedback.explanationAr}
                          </div>
                        )}
                      </div>
                    )}

                    {/* Vocabulary Tips */}
                    {msg.vocabularyTips && msg.vocabularyTips.length > 0 && (
                      <div className="flex flex-wrap gap-1.5 pt-1">
                        {msg.vocabularyTips.map((tip, idx) => (
                          <div
                            key={idx}
                            onClick={() => handleSaveWord(tip.word)}
                            className="bg-[#0b1324] hover:bg-[#142340] border border-[#1e293b] hover:border-[#00e5b0]/40 rounded-xl px-2.5 py-1 text-[11px] text-[#00e5b0] transition flex items-center gap-1.5 cursor-pointer"
                            title="اضغط للحفظ في صندوق المراجعة المتباعدة"
                          >
                            <Bookmark className="w-3 h-3 text-[#00e5b0]" />
                            <span className="font-sans font-bold" dir="ltr">
                              {tip.word}
                            </span>
                            <span className="text-[#64748b]">({tip.meaningAr})</span>
                            <span className="px-1 rounded bg-[#00e5b0]/15 text-[#00e5b0] text-[9px] font-mono">
                              {tip.level}
                            </span>
                          </div>
                        ))}
                      </div>
                    )}
                  </div>

                  {/* Suggested Replies for Agent */}
                  {isAgent && msg.suggestedRepliesEn && msg.suggestedRepliesEn.length > 0 && (
                    <div className="space-y-1 pt-0.5">
                      <div className="text-[10px] text-[#8b9bb4] font-bold">
                        أفكار جاهزة للرد الصوتي (اضغط للتحدث بها):
                      </div>
                      <div className="flex flex-wrap gap-1.5">
                        {msg.suggestedRepliesEn.map((reply, rIdx) => (
                          <button
                            key={rIdx}
                            onClick={() => handleSendMessage(reply)}
                            className="bg-[#141f33] hover:bg-[#00e5b0] hover:text-[#070b14] text-slate-300 border border-[#22334f] hover:border-[#00e5b0] px-3 py-1 rounded-xl text-xs transition cursor-pointer font-sans text-left"
                            dir="ltr"
                          >
                            💬 "{reply}"
                          </button>
                        ))}
                      </div>
                    </div>
                  )}
                </div>
              </div>
            );
          })}

          {/* Typing / Processing Indicator */}
          {isLoading && (
            <div className="flex items-center gap-3 max-w-md">
              <div className="w-8 h-8 rounded-2xl bg-[#00e5b0] text-[#070b14] flex items-center justify-center font-bold">
                <Bot className="w-4 h-4 animate-spin" />
              </div>
              <div className="bg-[#0f172a] border border-[#1e293b] p-3 rounded-2xl text-xs text-[#00e5b0] flex items-center gap-2">
                <span className="w-2 h-2 rounded-full bg-[#00e5b0] animate-ping"></span>
                <span>Aero يفكر في الرد ويحلل النطق والقواعد...</span>
              </div>
            </div>
          )}

          <div ref={chatEndRef} />
        </div>

        {/* Live Audio Input Form with Big Mic Button */}
        <div className="p-4 sm:p-5 bg-[#0e1626] border-t border-[#1a2538] space-y-3">
          {/* Active Recording Waveform Indicator */}
          {isRecording && (
            <div className="bg-rose-500/10 border border-rose-500/30 rounded-2xl p-3 flex items-center justify-between animate-pulse">
              <div className="flex items-center gap-2 text-rose-300 text-xs font-bold">
                <span className="w-3 h-3 rounded-full bg-rose-500 animate-ping"></span>
                <span>الميكروفون نشط الآن: تحدث بالإنجليزية بوضوح...</span>
              </div>
              <button
                onClick={handleToggleRecord}
                className="px-3 py-1 rounded-xl bg-rose-500 text-white text-xs font-bold cursor-pointer"
              >
                إيقاف التسجيل
              </button>
            </div>
          )}

          <form
            onSubmit={(e) => {
              e.preventDefault();
              handleSendMessage();
            }}
            className="flex items-center gap-2"
          >
            {/* Big Voice Mic Button */}
            <button
              type="button"
              onClick={handleToggleRecord}
              className={`w-12 h-12 rounded-2xl flex items-center justify-center transition-all cursor-pointer shrink-0 shadow-lg ${
                isRecording
                  ? 'bg-rose-500 text-white animate-bounce shadow-rose-500/50'
                  : 'bg-[#141f33] border border-[#22334f] text-[#00e5b0] hover:bg-[#00e5b0] hover:text-[#070b14]'
              }`}
              title={isRecording ? 'إيقاف التسجيل' : 'اضغط للتحدث بالصوت بالإنجليزية'}
            >
              {isRecording ? <MicOff className="w-5 h-5" /> : <Mic className="w-5 h-5" />}
            </button>

            {/* Input field */}
            <div className="flex-1 relative">
              <input
                type="text"
                value={inputText}
                onChange={(e) => setInputText(e.target.value)}
                placeholder="اكتب بالإنجليزية أو اضغط الميكروفون للتحدث (e.g. In my opinion, the coach made...)"
                dir="ltr"
                className="w-full bg-[#070b14] border border-[#1f2b42] focus:border-[#00e5b0] rounded-2xl py-3 px-4 text-sm text-white placeholder-slate-500 focus:outline-none transition font-sans"
              />
            </div>

            {/* Send Button */}
            <button
              type="submit"
              disabled={!inputText.trim() || isLoading}
              className={`w-12 h-12 rounded-2xl flex items-center justify-center transition cursor-pointer shrink-0 ${
                inputText.trim() && !isLoading
                  ? 'bg-[#00e5b0] text-[#070b14] shadow-md shadow-[#00e5b0]/30 font-bold'
                  : 'bg-[#141f33] text-slate-500 cursor-not-allowed border border-[#1e293b]'
              }`}
            >
              <Send className="w-5 h-5" />
            </button>
          </form>

          {/* Micro Footer Guide */}
          <div className="flex items-center justify-between text-[11px] text-[#64748b]">
            <span>💡 نصيحة: تحدث بجمل كاملة لتفعيل مصحح القواعد واكتساب كلمات جديدة.</span>
            <span>English Journey 60 • by mouh ait mbark</span>
          </div>
        </div>
      </div>

      {/* Toast Notification for Saved Word */}
      {showSavedToast && (
        <div className="fixed bottom-6 left-6 bg-[#00e5b0] text-[#070b14] px-4 py-2.5 rounded-2xl shadow-2xl font-bold text-xs flex items-center gap-2 z-50 animate-bounce">
          <CheckCircle2 className="w-4 h-4" />
          <span>تم حفظ كلمة "{showSavedToast}" بنجاح في صندوق لايتنر للمراجعة المتباعدة!</span>
        </div>
      )}
    </div>
  );
}
