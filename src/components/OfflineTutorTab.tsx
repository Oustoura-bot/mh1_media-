import React, { useState, useRef, useEffect } from 'react';
import {
  MessageSquare,
  Send,
  Volume2,
  Sparkles,
  AlertCircle,
  CheckCircle2,
  RefreshCw,
  Plane,
  Building,
  Cpu,
  Trophy,
  Compass,
  ArrowRight,
  HelpCircle,
  Flame,
  Info,
  ChevronLeft
} from 'lucide-react';
import {
  OfflineNlpEngine,
  availableScenarios,
  ChatScenario,
  GrammarCorrection,
  NlpAnalysisResult
} from '../data/offlineNlpEngine';

interface MessageItem {
  id: string;
  sender: 'user' | 'tutor';
  textEn: string;
  textAr?: string;
  grammarCorrection?: GrammarCorrection;
  suggestionsEn?: string[];
  encouragementAr?: string;
  timestamp: string;
}

export function OfflineTutorTab() {
  const [selectedScenarioId, setSelectedScenarioId] = useState<string>('airport');
  const [inputText, setInputText] = useState<string>('');
  const [speakingId, setSpeakingId] = useState<string | null>(null);
  const [turnCount, setTurnCount] = useState<number>(0);
  const chatBottomRef = useRef<HTMLDivElement>(null);

  const activeScenario = availableScenarios.find((s) => s.id === selectedScenarioId) || availableScenarios[0];

  // Initialize messages for active scenario
  const [messages, setMessages] = useState<MessageItem[]>([
    {
      id: 'init_1',
      sender: 'tutor',
      textEn: activeScenario.initialPromptEn,
      textAr: activeScenario.initialPromptAr,
      suggestionsEn: [
        'Good morning! Here is my passport and e-ticket.',
        'I would like to check in for my flight, please.',
        'Can I request a window seat, please?',
      ],
      encouragementAr: 'المحادثة تعمل محلياً 100% دون إنترنت مع تصحيح فوري للأخطاء.',
      timestamp: new Date().toLocaleTimeString('ar-EG', { hour: '2-digit', minute: '2-digit' }),
    },
  ]);

  // Reset or switch scenario
  const handleSwitchScenario = (scenario: ChatScenario) => {
    setSelectedScenarioId(scenario.id);
    setTurnCount(0);
    setInputText('');

    let initialSuggestions: string[] = [];
    if (scenario.id === 'airport') {
      initialSuggestions = [
        'Good morning! Here is my passport and e-ticket.',
        'I would like to check in for my flight, please.',
        'Can I request a window seat, please?',
      ];
    } else if (scenario.id === 'hotel') {
      initialSuggestions = [
        'Hello! I have a reservation under the name Tariq.',
        'Do you have any available rooms for two nights?',
        'What time does check-in start?',
      ];
    } else if (scenario.id === 'tech_review') {
      initialSuggestions = [
        'Yes, I refactored the database query to reduce latency.',
        'Did you notice any syntax errors in the controller?',
        'The CI/CD pipeline deployed the changes to staging.',
      ];
    } else if (scenario.id === 'football_tactics') {
      initialSuggestions = [
        'We need to increase our counter-pressing on their midfield.',
        'Their full-back is tired, let us attack the left flank.',
        'Let us keep a clean sheet and secure the three points.',
      ];
    } else {
      initialSuggestions = [
        'How can I improve my English speaking confidence?',
        'What is the difference between "arrive in" and "arrive at"?',
        'Could we practice ordering food at an English café?',
      ];
    }

    setMessages([
      {
        id: `init_${Date.now()}`,
        sender: 'tutor',
        textEn: scenario.initialPromptEn,
        textAr: scenario.initialPromptAr,
        suggestionsEn: initialSuggestions,
        encouragementAr: `أهلاً بك في جلسة: ${scenario.titleAr} (${scenario.cefrLevel})`,
        timestamp: new Date().toLocaleTimeString('ar-EG', { hour: '2-digit', minute: '2-digit' }),
      },
    ]);
  };

  // Scroll to bottom when messages update
  useEffect(() => {
    chatBottomRef.current?.scrollIntoView({ behavior: 'smooth' });
  }, [messages]);

  // Audio speech synthesis (Offline Web Speech API)
  const speak = (text: string, id: string) => {
    if ('speechSynthesis' in window) {
      window.speechSynthesis.cancel();
      const u = new SpeechSynthesisUtterance(text);
      u.lang = 'en-US';
      u.rate = 0.9;
      setSpeakingId(id);
      u.onend = () => setSpeakingId(null);
      u.onerror = () => setSpeakingId(null);
      window.speechSynthesis.speak(u);
    }
  };

  // Process message submission
  const handleSendMessage = (textToSend?: string) => {
    const text = (textToSend || inputText).trim();
    if (!text) return;

    const timeStr = new Date().toLocaleTimeString('ar-EG', { hour: '2-digit', minute: '2-digit' });

    // User message
    const userMsg: MessageItem = {
      id: `usr_${Date.now()}`,
      sender: 'user',
      textEn: text,
      timestamp: timeStr,
    };

    // Process via Offline Rule-Based NLP Engine
    const nlpResult: NlpAnalysisResult = OfflineNlpEngine.processUserInput(
      text,
      selectedScenarioId,
      turnCount + 1
    );

    const tutorMsg: MessageItem = {
      id: `tut_${Date.now() + 1}`,
      sender: 'tutor',
      textEn: nlpResult.responseTextEn,
      textAr: nlpResult.responseTextAr,
      grammarCorrection: nlpResult.grammarCorrection,
      suggestionsEn: nlpResult.quickSuggestionsEn,
      encouragementAr: nlpResult.encouragementAr,
      timestamp: timeStr,
    };

    setMessages((prev) => [...prev, userMsg, tutorMsg]);
    setTurnCount((prev) => prev + 1);
    setInputText('');
  };

  // Get Scenario Icon
  const getScenarioIcon = (id: string) => {
    switch (id) {
      case 'airport':
        return <Plane className="w-4 h-4 text-emerald-400" />;
      case 'hotel':
        return <Building className="w-4 h-4 text-cyan-400" />;
      case 'tech_review':
        return <Cpu className="w-4 h-4 text-blue-400" />;
      case 'football_tactics':
        return <Trophy className="w-4 h-4 text-amber-400" />;
      default:
        return <Compass className="w-4 h-4 text-teal-400" />;
    }
  };

  return (
    <div className="space-y-6 max-w-5xl mx-auto font-['Cairo',sans-serif]" dir="rtl">
      {/* Top Header Card */}
      <div className="bg-[#0b0f19] border border-[#192337] rounded-3xl p-5 sm:p-6 shadow-2xl relative overflow-hidden">
        <div className="absolute top-0 right-0 w-80 h-80 bg-[#00e5b0]/5 rounded-full blur-3xl pointer-events-none"></div>

        <div className="flex flex-col md:flex-row md:items-center justify-between gap-4 relative z-10">
          <div className="space-y-1.5">
            <div className="flex items-center gap-2">
              <span className="w-2.5 h-2.5 rounded-full bg-[#00e5b0] animate-pulse"></span>
              <span className="text-xs font-bold text-[#00e5b0] tracking-wider uppercase">
                المرحلة 11 • المساعد الذكي أوفلاين (Rule-Based Offline NLP)
              </span>
            </div>
            <h2 className="text-2xl sm:text-3xl font-black text-white flex items-center gap-2">
              <span>المساعد الذكي للمحادثة التفاعلية</span>
              <span className="text-xs font-mono text-[#00e5b0] bg-[#141c2b] px-3 py-1 rounded-xl border border-[#222d42]">
                by mouh ait mbark
              </span>
            </h2>
            <p className="text-xs sm:text-sm text-[#8b9bb4] max-w-2xl leading-relaxed">
              معالج لغة طبيعية محلي 100% يعمل داخل المتصفح وجهاز الأندرويد دون أي اتصال بالإنترنت أو استدعاءات سحابية، 
              يقدم سيناريوهات تفاعلية لهواياتك مع كشف الأخطاء النحوية الشائعة وتقديم توجيهات فورية بالعربية.
            </p>
          </div>

          <div className="flex items-center gap-3 bg-[#141c2b] p-3 rounded-2xl border border-[#1e2a3f] shrink-0">
            <div className="w-10 h-10 rounded-xl bg-[#00e5b0]/15 flex items-center justify-center text-[#00e5b0]">
              <Sparkles className="w-5 h-5" />
            </div>
            <div className="text-right">
              <div className="text-[10px] text-[#8b9bb4]">حالة المحرك</div>
              <div className="text-xs font-black text-emerald-400 flex items-center gap-1">
                <span>أوفلاين 100% • محلي بالكامل</span>
              </div>
            </div>
          </div>
        </div>

        {/* Scenario Selector Carousel/Grid */}
        <div className="mt-6 pt-5 border-t border-[#192337]">
          <div className="text-xs font-bold text-white mb-3 flex items-center justify-between">
            <span>اختر سيناريو المحادثة السياقي:</span>
            <span className="text-[11px] text-[#8b9bb4]">5 سيناريوهات تدريبية متخصصة</span>
          </div>

          <div className="grid grid-cols-2 sm:grid-cols-3 lg:grid-cols-5 gap-2.5">
            {availableScenarios.map((scen) => {
              const isSelected = scen.id === selectedScenarioId;
              return (
                <button
                  key={scen.id}
                  onClick={() => handleSwitchScenario(scen)}
                  className={`flex flex-col text-right p-3 rounded-2xl border transition-all cursor-pointer ${
                    isSelected
                      ? 'bg-[#141c2b] border-[#00e5b0] shadow-lg shadow-[#00e5b0]/10 scale-[1.02]'
                      : 'bg-[#0f1523] border-[#1a2335] hover:border-[#27344d] opacity-80 hover:opacity-100'
                  }`}
                >
                  <div className="flex items-center justify-between mb-2">
                    <div className="p-1.5 rounded-lg bg-[#0b0f19] border border-[#1e2a3f]">
                      {getScenarioIcon(scen.id)}
                    </div>
                    <span className={`text-[10px] font-mono px-1.5 py-0.5 rounded-md ${
                      isSelected ? 'bg-[#00e5b0] text-[#0b0f19] font-bold' : 'bg-[#192337] text-[#8b9bb4]'
                    }`}>
                      {scen.cefrLevel}
                    </span>
                  </div>
                  <div className={`text-xs font-bold ${isSelected ? 'text-white' : 'text-[#cbd5e1]'}`}>
                    {scen.titleAr}
                  </div>
                  <div className="text-[10px] text-[#8b9bb4] font-sans truncate" dir="ltr">
                    {scen.titleEn}
                  </div>
                </button>
              );
            })}
          </div>
        </div>
      </div>

      {/* Main Interactive Chat Panel */}
      <div className="bg-[#0b0f19] border border-[#192337] rounded-3xl overflow-hidden shadow-2xl flex flex-col h-[620px]">
        {/* Chat Header Bar */}
        <div className="bg-[#101726] border-b border-[#192337] p-3.5 sm:p-4 flex items-center justify-between">
          <div className="flex items-center gap-3">
            <div className="w-9 h-9 rounded-xl bg-[#00e5b0]/15 flex items-center justify-center text-[#00e5b0] border border-[#00e5b0]/30">
              {getScenarioIcon(activeScenario.id)}
            </div>
            <div>
              <div className="text-sm font-bold text-white flex items-center gap-2">
                <span>{activeScenario.titleAr}</span>
                <span className="text-[10px] text-[#00e5b0] font-mono bg-[#141c2b] px-2 py-0.5 rounded-md border border-[#1e2a3f]">
                  {activeScenario.cefrLevel}
                </span>
              </div>
              <div className="text-[11px] text-[#8b9bb4]">{activeScenario.descriptionAr}</div>
            </div>
          </div>

          <button
            onClick={() => handleSwitchScenario(activeScenario)}
            className="flex items-center gap-1.5 px-3 py-1.5 rounded-xl bg-[#141c2b] border border-[#1e2a3f] text-xs text-[#8b9bb4] hover:text-white transition cursor-pointer"
            title="إعادة بدء المحادثة من الأول"
          >
            <RefreshCw className="w-3.5 h-3.5" />
            <span className="hidden sm:inline">إعادة البدء</span>
          </button>
        </div>

        {/* Chat Messages Body */}
        <div className="flex-1 overflow-y-auto p-4 sm:p-6 space-y-4">
          {messages.map((msg) => {
            const isTutor = msg.sender === 'tutor';
            return (
              <div
                key={msg.id}
                className={`flex flex-col ${isTutor ? 'items-start text-right' : 'items-end text-right'}`}
              >
                <div className="flex items-center gap-2 mb-1 px-1">
                  <span className={`text-[11px] font-bold ${isTutor ? 'text-[#00e5b0]' : 'text-slate-300'}`}>
                    {isTutor ? 'المساعد الذكي (English Coach)' : 'أنت (المتعلم)'}
                  </span>
                  <span className="text-[10px] text-[#5a6b85]">{msg.timestamp}</span>
                </div>

                {/* Message Bubble */}
                <div
                  className={`max-w-[85%] sm:max-w-[75%] rounded-3xl p-4 transition-all shadow-md ${
                    isTutor
                      ? 'bg-[#141c2b] border border-[#1f2b42] text-white rounded-tr-sm'
                      : 'bg-[#00e5b0]/15 border border-[#00e5b0]/40 text-white rounded-tl-sm'
                  }`}
                >
                  {/* English Utterance */}
                  <div className="flex items-start justify-between gap-3">
                    <p className="text-sm sm:text-base font-sans font-medium leading-relaxed" dir="ltr">
                      {msg.textEn}
                    </p>
                    <button
                      onClick={() => speak(msg.textEn, msg.id)}
                      className={`p-1.5 rounded-lg border transition shrink-0 ${
                        speakingId === msg.id
                          ? 'bg-[#00e5b0] text-[#0b0f19] border-[#00e5b0]'
                          : 'bg-[#0b0f19] border-[#1e2a3f] text-[#00e5b0] hover:scale-105'
                      }`}
                      title="استمع للنطق الصوتي أوفلاين"
                    >
                      <Volume2 className="w-4 h-4" />
                    </button>
                  </div>

                  {/* Arabic Translation if Tutor */}
                  {msg.textAr && (
                    <div className="mt-2 pt-2 border-t border-[#1e2a3f] text-xs text-[#8b9bb4] leading-relaxed">
                      {msg.textAr}
                    </div>
                  )}

                  {/* Grammar Correction Alert (Transfer Error Detection) */}
                  {msg.grammarCorrection && (
                    <div className="mt-3 p-3 rounded-2xl bg-amber-500/10 border border-amber-500/30 text-amber-200 text-xs space-y-1.5">
                      <div className="flex items-center gap-1.5 font-bold text-amber-300">
                        <AlertCircle className="w-4 h-4 shrink-0 text-amber-400" />
                        <span>ملاحظة نحوية وتصحيح فوري:</span>
                      </div>
                      <div className="space-y-1 pr-5">
                        <div className="line-through text-slate-400 font-sans" dir="ltr">
                          "{msg.grammarCorrection.originalInput}"
                        </div>
                        <div className="font-bold text-emerald-400 font-sans flex items-center gap-1.5" dir="ltr">
                          <CheckCircle2 className="w-3.5 h-3.5 text-emerald-400" />
                          <span>{msg.grammarCorrection.correctedSentenceEn}</span>
                        </div>
                        <div className="text-[11px] text-amber-100/90 leading-relaxed pt-1">
                          {msg.grammarCorrection.explanationAr}
                        </div>
                      </div>
                    </div>
                  )}

                  {/* Encouragement footer */}
                  {msg.encouragementAr && (
                    <div className="mt-2 text-[10px] text-[#00e5b0]/90 font-medium">
                      💡 {msg.encouragementAr}
                    </div>
                  )}
                </div>

                {/* Quick suggestions chips */}
                {isTutor && msg.suggestionsEn && msg.suggestionsEn.length > 0 && (
                  <div className="mt-2.5 max-w-[85%] sm:max-w-[75%] space-y-1">
                    <div className="text-[10px] text-[#8b9bb4] font-medium pr-1">ردود مقترحة بنقرة واحدة:</div>
                    <div className="flex flex-wrap gap-1.5">
                      {msg.suggestionsEn.map((sug, idx) => (
                        <button
                          key={idx}
                          onClick={() => handleSendMessage(sug)}
                          className="px-3 py-1.5 rounded-xl bg-[#101726] border border-[#1e2a3f] hover:border-[#00e5b0] text-[11px] font-sans text-slate-200 hover:text-white transition cursor-pointer text-left"
                          dir="ltr"
                        >
                          "{sug}"
                        </button>
                      ))}
                    </div>
                  </div>
                )}
              </div>
            );
          })}
          <div ref={chatBottomRef} />
        </div>

        {/* Input Bar */}
        <div className="bg-[#101726] border-t border-[#192337] p-3 sm:p-4">
          <form
            onSubmit={(e) => {
              e.preventDefault();
              handleSendMessage();
            }}
            className="flex items-center gap-2"
          >
            <input
              type="text"
              value={inputText}
              onChange={(e) => setInputText(e.target.value)}
              placeholder="اكتب ردك بالإنجليزية (مثال: I have one suitcase / Could you check the bug?)..."
              className="flex-1 bg-[#0b0f19] border border-[#1e2a3f] rounded-2xl px-4 py-3 text-sm text-white placeholder-[#5a6b85] focus:outline-none focus:border-[#00e5b0] font-sans text-left"
              dir="ltr"
            />

            <button
              type="submit"
              disabled={!inputText.trim()}
              className="p-3 bg-[#00e5b0] disabled:bg-[#1a2538] text-[#0b0f19] disabled:text-[#5a6b85] rounded-2xl font-black transition cursor-pointer hover:bg-[#00c99a] shrink-0"
              title="إرسال الرد"
            >
              <Send className="w-5 h-5 rotate-180" />
            </button>
          </form>

          {/* Quick interactive test buttons */}
          <div className="mt-2.5 flex items-center justify-between text-[11px] text-[#8b9bb4]">
            <div className="flex items-center gap-1.5">
              <span className="text-[#00e5b0] font-bold">جرب فحص الأخطاء النحوية:</span>
              <button
                type="button"
                onClick={() => handleSendMessage('I have 25 years')}
                className="underline hover:text-white cursor-pointer font-sans"
                dir="ltr"
              >
                "I have 25 years"
              </button>
              <span>•</span>
              <button
                type="button"
                onClick={() => handleSendMessage('he don\'t know the gate')}
                className="underline hover:text-white cursor-pointer font-sans"
                dir="ltr"
              >
                "he don't know"
              </button>
              <span>•</span>
              <button
                type="button"
                onClick={() => handleSendMessage('I can to help you')}
                className="underline hover:text-white cursor-pointer font-sans"
                dir="ltr"
              >
                "can to help"
              </button>
            </div>
            <div className="hidden sm:block font-mono text-[10px] text-[#5a6b85]">
              English Journey 60 • by mouh ait mbark
            </div>
          </div>
        </div>
      </div>
    </div>
  );
}
