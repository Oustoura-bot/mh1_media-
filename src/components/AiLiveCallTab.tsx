import React, { useState, useEffect, useRef } from 'react';
import {
  Phone,
  PhoneOff,
  PhoneCall,
  Mic,
  MicOff,
  Volume2,
  VolumeX,
  Sparkles,
  Award,
  BookOpen,
  CheckCircle2,
  AlertCircle,
  HelpCircle,
  User,
  Bot,
  Flame,
  Clock,
  RotateCcw,
  Sliders,
  ChevronDown,
  Layers,
  GraduationCap,
  FileCheck,
  TrendingUp,
  ShieldCheck,
  Share2,
  Printer
} from 'lucide-react';

export type CallMode = 'placement_test' | 'direct_lesson' | 'roleplay_call';

interface CallTranscriptItem {
  id: string;
  sender: 'user' | 'agent';
  textEn: string;
  translationAr?: string;
  phoneticGuide?: string;
  grammarCorrection?: {
    hasError: boolean;
    userOriginal?: string;
    corrected?: string;
    explanationAr?: string;
  };
  teacherTipAr?: string;
  timestamp: string;
}

interface LevelAssessmentResult {
  assignedLevel: 'A1' | 'A2' | 'B1' | 'B2' | 'C1';
  levelTitleAr: string;
  levelDescriptionAr: string;
  grammarScore: number;
  pronunciationScore: number;
  vocabularyScore: number;
  fluencyScore: number;
  overallConfidence: number;
  strengthsAr: string[];
  areasToImproveAr: string[];
  correctedMistakes: Array<{
    original: string;
    corrected: string;
    explanationAr: string;
  }>;
  recommendedStudyTrackAr: string;
}

export function AiLiveCallTab() {
  // Call States: 'idle' | 'calling' | 'connected' | 'ended'
  const [callState, setCallState] = useState<'idle' | 'calling' | 'connected' | 'ended'>('idle');
  const [callMode, setCallMode] = useState<CallMode>('placement_test');
  const [selectedTopic, setSelectedTopic] = useState<string>('Football & Sports');
  const [targetHobby, setTargetHobby] = useState<string>('football');

  // Audio Controls
  const [isMuted, setIsMuted] = useState<boolean>(false);
  const [isSpeakerOn, setIsSpeakerOn] = useState<boolean>(true);
  const [speechSpeed, setSpeechSpeed] = useState<number>(1.0);
  const [callSeconds, setCallSeconds] = useState<number>(0);
  const [isAgentSpeaking, setIsAgentSpeaking] = useState<boolean>(false);
  const [isUserSpeaking, setIsUserSpeaking] = useState<boolean>(false);
  const [currentLiveSpeech, setCurrentLiveSpeech] = useState<string>('');

  // Call Data & Transcripts
  const [transcript, setTranscript] = useState<CallTranscriptItem[]>([]);
  const [currentTurn, setCurrentTurn] = useState<number>(1);
  const [latestCorrection, setLatestCorrection] = useState<any>(null);
  const [isGeneratingResponse, setIsGeneratingResponse] = useState<boolean>(false);

  // Level Assessment Report
  const [isAssessingLevel, setIsAssessingLevel] = useState<boolean>(false);
  const [assessmentResult, setAssessmentResult] = useState<LevelAssessmentResult | null>(null);

  const recognitionRef = useRef<any>(null);
  const timerRef = useRef<any>(null);
  const transcriptBottomRef = useRef<HTMLDivElement>(null);

  // Topics for call
  const callTopics = [
    { id: 'football', label: '⚽ كرة القدم والتكتيك والبطولات', topic: 'Football & Sports' },
    { id: 'tech', label: '💻 البرمجة والذكاء الاصطناعي وهندسة النظم', topic: 'Technology & Programming' },
    { id: 'travel', label: '✈️ السفر والمطارات وحجوزات الفنادق', topic: 'Travel, Airports & Tourism' },
    { id: 'general', label: '☕ المحادثات اليومية والتعارف والوظيفة', topic: 'Daily Life & Careers' },
  ];

  // Call timer effect
  useEffect(() => {
    if (callState === 'connected') {
      timerRef.current = setInterval(() => {
        setCallSeconds((prev) => prev + 1);
      }, 1000);
    } else {
      if (timerRef.current) clearInterval(timerRef.current);
    }
    return () => {
      if (timerRef.current) clearInterval(timerRef.current);
    };
  }, [callState]);

  // Scroll to bottom of transcript
  useEffect(() => {
    transcriptBottomRef.current?.scrollIntoView({ behavior: 'smooth' });
  }, [transcript, currentLiveSpeech]);

  // Web Speech Synthesis (Agent Voice)
  const speakAgentResponse = (text: string, onDone?: () => void) => {
    if (!('speechSynthesis' in window) || !isSpeakerOn) {
      if (onDone) onDone();
      return;
    }

    window.speechSynthesis.cancel();
    const utterance = new SpeechSynthesisUtterance(text);
    utterance.lang = 'en-US';
    utterance.rate = speechSpeed;

    const voices = window.speechSynthesis.getVoices();
    const naturalVoice =
      voices.find((v) => v.lang.startsWith('en') && (v.name.includes('Natural') || v.name.includes('Google') || v.name.includes('Samantha'))) ||
      voices.find((v) => v.lang.startsWith('en'));
    if (naturalVoice) utterance.voice = naturalVoice;

    utterance.onstart = () => {
      setIsAgentSpeaking(true);
    };

    utterance.onend = () => {
      setIsAgentSpeaking(false);
      if (onDone) onDone();
    };

    utterance.onerror = () => {
      setIsAgentSpeaking(false);
      if (onDone) onDone();
    };

    window.speechSynthesis.speak(utterance);
  };

  // Web Speech Recognition (User Voice in Call)
  const startListeningUser = () => {
    if (isMuted || callState !== 'connected') return;

    const SpeechRec = (window as any).SpeechRecognition || (window as any).webkitSpeechRecognition;
    if (!SpeechRec) return;

    if (recognitionRef.current) {
      try {
        recognitionRef.current.abort();
      } catch {}
    }

    const recognition = new SpeechRec();
    recognition.lang = 'en-US';
    recognition.continuous = false;
    recognition.interimResults = true;

    recognition.onstart = () => {
      setIsUserSpeaking(true);
      setCurrentLiveSpeech('');
    };

    recognition.onresult = (event: any) => {
      let interim = '';
      for (let i = event.resultIndex; i < event.results.length; ++i) {
        if (event.results[i].isFinal) {
          const finalSpeech = event.results[i][0].transcript;
          setCurrentLiveSpeech('');
          handleProcessUserSpeech(finalSpeech);
          return;
        } else {
          interim += event.results[i][0].transcript;
        }
      }
      setCurrentLiveSpeech(interim);
    };

    recognition.onerror = (event: any) => {
      setIsUserSpeaking(false);
      if (callState === 'connected' && !isMuted && !isAgentSpeaking) {
        // Retry listening after 1 second if no speech was heard
        setTimeout(() => {
          if (callState === 'connected' && !isMuted && !isAgentSpeaking) {
            startListeningUser();
          }
        }, 1200);
      }
    };

    recognition.onend = () => {
      setIsUserSpeaking(false);
    };

    recognitionRef.current = recognition;
    try {
      recognition.start();
    } catch {}
  };

  // Start the call
  const handleStartCall = (mode: CallMode = callMode) => {
    setCallMode(mode);
    setCallState('calling');
    setCallSeconds(0);
    setTranscript([]);
    setCurrentTurn(1);
    setLatestCorrection(null);
    setAssessmentResult(null);

    // Simulated ringing sound / pause then connect
    setTimeout(async () => {
      setCallState('connected');

      let openingEn = '';
      let openingAr = '';

      if (mode === 'placement_test') {
        openingEn = "Hello! I am Aero, your examiner today. Let's start with something simple: Could you introduce yourself and tell me what you like doing in your free time?";
        openingAr = "مرحباً! أنا آيرو، فاحصك اليوم. لنبدأ بسؤال بسيط: هل يمكنك تقديم نفسك وإخباري بما تحب فعله في وقت فراغك؟";
      } else if (mode === 'direct_lesson') {
        openingEn = `Welcome to your private English lesson on ${selectedTopic}! Today I'm going to teach you how to express tactical ideas clearly. Are you ready?`;
        openingAr = `أهلاً بك في درسك الخصوصي المباشر حول ${selectedTopic}! سأعلمك اليوم كيفية التعبير عن الأفكار التكتيكية بوضوح. هل أنت مستعد؟`;
      } else {
        openingEn = `Hey there! Great to connect with you. How has your day been so far?`;
        openingAr = `مرحباً بك! يسعدني التواصل معك. كيف كان يومك حتى الآن؟`;
      }

      const initItem: CallTranscriptItem = {
        id: `call_${Date.now()}`,
        sender: 'agent',
        textEn: openingEn,
        translationAr: openingAr,
        timestamp: new Date().toLocaleTimeString('ar-EG', { hour: '2-digit', minute: '2-digit' }),
      };

      setTranscript([initItem]);
      speakAgentResponse(openingEn, () => {
        // Start listening to the learner once agent finishes greeting
        startListeningUser();
      });
    }, 1800);
  };

  // End Call & Trigger Level Assessment
  const handleEndCall = async () => {
    if ('speechSynthesis' in window) window.speechSynthesis.cancel();
    if (recognitionRef.current) {
      try {
        recognitionRef.current.abort();
      } catch {}
    }
    setCallState('ended');
    setIsAgentSpeaking(false);
    setIsUserSpeaking(false);

    // If in placement test mode or had at least 2 exchanges, trigger level diagnosis
    if (transcript.length >= 2) {
      setIsAssessingLevel(true);
      try {
        const response = await fetch('/api/ai-tutor/level-assessment', {
          method: 'POST',
          headers: { 'Content-Type': 'application/json' },
          body: JSON.stringify({
            transcript,
            targetHobby,
            durationSeconds: callSeconds,
          }),
        });
        const resJson = await response.json();
        if (resJson.success && resJson.data) {
          setAssessmentResult(resJson.data);
        }
      } catch (e) {
        console.error('Assessment failed:', e);
      } finally {
        setIsAssessingLevel(false);
      }
    }
  };

  // Process user's speech turn
  const handleProcessUserSpeech = async (speechText: string) => {
    if (!speechText.trim() || isGeneratingResponse) return;

    const userItem: CallTranscriptItem = {
      id: `usr_${Date.now()}`,
      sender: 'user',
      textEn: speechText.trim(),
      timestamp: new Date().toLocaleTimeString('ar-EG', { hour: '2-digit', minute: '2-digit' }),
    };

    const newHistory = [...transcript, userItem];
    setTranscript(newHistory);
    setIsGeneratingResponse(true);

    try {
      const response = await fetch('/api/ai-tutor/call-turn', {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({
          userSpeech: speechText.trim(),
          history: newHistory,
          callMode,
          turnIndex: currentTurn + 1,
          topic: selectedTopic,
        }),
      });

      const resJson = await response.json();
      if (resJson.success && resJson.data) {
        const data = resJson.data;

        const agentItem: CallTranscriptItem = {
          id: `ag_${Date.now()}`,
          sender: 'agent',
          textEn: data.spokenResponseEn,
          translationAr: data.translationAr,
          phoneticGuide: data.phoneticGuide,
          grammarCorrection: data.grammarCorrection,
          teacherTipAr: data.teacherTipAr,
          timestamp: new Date().toLocaleTimeString('ar-EG', { hour: '2-digit', minute: '2-digit' }),
        };

        if (data.grammarCorrection && data.grammarCorrection.hasError) {
          setLatestCorrection(data.grammarCorrection);
        }

        setTranscript((prev) => [...prev, agentItem]);
        setCurrentTurn((prev) => prev + 1);

        // Speak the agent's response out loud on the call
        speakAgentResponse(data.spokenResponseEn, () => {
          // Listen to user again after speech ends
          startListeningUser();
        });
      }
    } catch (err) {
      console.error('Call turn error:', err);
      // Fallback response
      const fallbackText = "I see. That's a very interesting point! What else can you share?";
      const fallbackItem: CallTranscriptItem = {
        id: `ag_fb_${Date.now()}`,
        sender: 'agent',
        textEn: fallbackText,
        translationAr: "أفهم ذلك. هذه نقطة مثيرة للاهتمام! ما الذي يمكنك مشاركته أيضاً؟",
        timestamp: new Date().toLocaleTimeString('ar-EG', { hour: '2-digit', minute: '2-digit' }),
      };
      setTranscript((prev) => [...prev, fallbackItem]);
      speakAgentResponse(fallbackText, () => {
        startListeningUser();
      });
    } finally {
      setIsGeneratingResponse(false);
    }
  };

  // Format seconds to mm:ss
  const formatTime = (secs: number) => {
    const mins = Math.floor(secs / 60);
    const rem = secs % 60;
    return `${mins.toString().padStart(2, '0')}:${rem.toString().padStart(2, '0')}`;
  };

  return (
    <div className="space-y-6">
      {/* Top Header Card */}
      <div className="bg-gradient-to-r from-[#060a14] via-[#0d1627] to-[#060a14] border border-[#00e5b0]/30 rounded-3xl p-6 sm:p-7 relative overflow-hidden shadow-2xl">
        <div className="absolute top-0 right-0 w-80 h-80 bg-[#00e5b0]/10 rounded-full blur-3xl pointer-events-none"></div>

        <div className="flex flex-col lg:flex-row lg:items-center justify-between gap-6 relative z-10">
          <div className="space-y-2">
            <div className="flex flex-wrap items-center gap-2">
              <span className="w-2.5 h-2.5 rounded-full bg-emerald-400 animate-ping"></span>
              <span className="text-xs font-black uppercase tracking-wider text-[#00e5b0] bg-[#00e5b0]/15 border border-[#00e5b0]/30 px-3 py-0.5 rounded-full flex items-center gap-1.5">
                <PhoneCall className="w-3.5 h-3.5" />
                مكالمة صوتية حية ومباشرة • Live AI Audio Call
              </span>
              <span className="text-[11px] font-bold text-slate-400 bg-[#141f33] px-2.5 py-0.5 rounded-full border border-[#22334f]">
                تقييم شفوي دقيق + دروس خصوصية مع Aero
              </span>
            </div>

            <h2 className="text-2xl sm:text-3xl font-black text-white tracking-tight">
              تحدث مباشرة مع الذكاء الاصطناعي كمكالمة واختبر مستواك وتعلّم فوراً
            </h2>
            <p className="text-xs sm:text-sm text-[#8b9bb4] max-w-2xl leading-relaxed">
              اتصال صوتي مستمر وتلقائي دون الحاجة للكتابة؛ تحدث بحرية ليقوم المعلم الذكي آيرو بالاستماع إليك، وتصحيح نطقك وقواعدك، وتدريسك مباشرة، وإصدار شهادة تقييم لمستواك في إطار CEFR.
            </p>
          </div>

          {/* Quick Call Starter Buttons */}
          <div className="flex flex-col sm:flex-row gap-2.5 shrink-0">
            <button
              onClick={() => handleStartCall('placement_test')}
              disabled={callState === 'calling' || callState === 'connected'}
              className="flex items-center justify-center gap-2 px-5 py-3 rounded-2xl bg-gradient-to-r from-[#00e5b0] to-emerald-400 text-slate-950 font-black text-xs sm:text-sm shadow-xl shadow-[#00e5b0]/20 hover:scale-[1.02] active:scale-[0.98] transition cursor-pointer disabled:opacity-50"
            >
              <Award className="w-4 h-4 text-slate-950" />
              <span>بدء مكالمة اختبار المستوى (CEFR)</span>
            </button>

            <button
              onClick={() => handleStartCall('direct_lesson')}
              disabled={callState === 'calling' || callState === 'connected'}
              className="flex items-center justify-center gap-2 px-5 py-3 rounded-2xl bg-[#141f33] border border-[#00e5b0]/50 text-[#00e5b0] hover:text-white hover:bg-[#1a2844] font-bold text-xs sm:text-sm transition cursor-pointer disabled:opacity-50"
            >
              <GraduationCap className="w-4 h-4" />
              <span>مكالمة درس تدريسي مباشر</span>
            </button>
          </div>
        </div>
      </div>

      {/* Main Call Interface Container */}
      <div className="grid grid-cols-1 lg:grid-cols-12 gap-6">
        {/* Left Column (8 cols): The Live Phone Call Screen */}
        <div className="lg:col-span-8 bg-[#070b14] border border-[#1a2538] rounded-3xl overflow-hidden shadow-2xl flex flex-col relative min-h-[580px]">
          {/* Call Top Status Bar */}
          <div className="px-5 py-3.5 bg-[#0b101d] border-b border-[#1a2538] flex items-center justify-between text-xs font-bold text-white flex-wrap gap-2">
            <div className="flex items-center gap-2">
              <span
                className={`w-3 h-3 rounded-full ${
                  callState === 'connected'
                    ? 'bg-emerald-400 animate-pulse'
                    : callState === 'calling'
                    ? 'bg-amber-400 animate-ping'
                    : 'bg-slate-600'
                }`}
              ></span>
              <span className="font-mono">
                {callState === 'connected'
                  ? `مكالمة نشطة • ${formatTime(callSeconds)}`
                  : callState === 'calling'
                  ? 'جاري الاتصال بـ Aero...'
                  : 'المكالمة متوقفة • جاهز للاتصال'}
              </span>
            </div>

            <div className="flex items-center gap-2">
              <span className="text-[11px] text-[#8b9bb4]">النمط:</span>
              <span className="px-2.5 py-0.5 rounded-full bg-[#141f33] text-[#00e5b0] border border-[#22334f] text-[10px] font-bold">
                {callMode === 'placement_test'
                  ? '🎯 اختبار مستوى شفهي'
                  : callMode === 'direct_lesson'
                  ? '👨‍🏫 درس خصوصي وتدريس مباشر'
                  : '🎭 تمثيل أدوار واقعية'}
              </span>
            </div>
          </div>

          {/* Active Call Stage: Hologram Visualizer & Avatar */}
          <div className="flex-1 p-6 sm:p-8 flex flex-col items-center justify-center relative overflow-hidden bg-gradient-to-b from-[#090e1b] via-[#070b14] to-[#070b14]">
            {/* Concentric Ambient Waves when Speaking */}
            <div className="relative flex items-center justify-center my-6">
              {/* Outer wave 3 */}
              <div
                className={`absolute w-64 h-64 sm:w-72 sm:h-72 rounded-full border border-[#00e5b0]/20 transition-all duration-700 pointer-events-none ${
                  isAgentSpeaking
                    ? 'scale-125 opacity-100 animate-ping'
                    : isUserSpeaking
                    ? 'scale-110 opacity-70 border-cyan-400/40'
                    : 'scale-90 opacity-20'
                }`}
              ></div>

              {/* Outer wave 2 */}
              <div
                className={`absolute w-48 h-48 sm:w-56 sm:h-56 rounded-full border-2 border-[#00e5b0]/40 transition-all duration-500 pointer-events-none ${
                  isAgentSpeaking
                    ? 'scale-115 opacity-90'
                    : isUserSpeaking
                    ? 'scale-105 opacity-80 border-cyan-400/60'
                    : 'scale-95 opacity-30'
                }`}
              ></div>

              {/* Central Glowing Orb & Avatar */}
              <div
                className={`w-32 h-32 sm:w-36 sm:h-36 rounded-full flex flex-col items-center justify-center relative z-10 transition-all duration-500 shadow-2xl border-4 ${
                  isAgentSpeaking
                    ? 'bg-gradient-to-tr from-[#00e5b0] to-emerald-400 border-white shadow-[#00e5b0]/50 scale-105'
                    : isUserSpeaking
                    ? 'bg-gradient-to-tr from-cyan-500 to-blue-500 border-cyan-200 shadow-cyan-500/50 scale-105'
                    : callState === 'connected'
                    ? 'bg-[#141f33] border-[#00e5b0]/50 shadow-black'
                    : 'bg-[#0f172a] border-[#22334f]'
                }`}
              >
                {isAgentSpeaking ? (
                  <>
                    <Volume2 className="w-12 h-12 text-slate-950 animate-pulse" />
                    <span className="text-[10px] font-black text-slate-950 mt-1">Aero يتحدث...</span>
                  </>
                ) : isUserSpeaking ? (
                  <>
                    <Mic className="w-12 h-12 text-white animate-bounce" />
                    <span className="text-[10px] font-black text-white mt-1">أنت تتحدث...</span>
                  </>
                ) : isGeneratingResponse ? (
                  <>
                    <Sparkles className="w-10 h-10 text-[#00e5b0] animate-spin" />
                    <span className="text-[10px] font-bold text-[#00e5b0] mt-1">يفكر في الرد...</span>
                  </>
                ) : (
                  <>
                    <Bot className="w-12 h-12 text-[#00e5b0]" />
                    <span className="text-[10px] font-bold text-slate-400 mt-1">
                      {callState === 'connected' ? 'بانتظار كلامك...' : 'جاهز للمكالمة'}
                    </span>
                  </>
                )}
              </div>
            </div>

            {/* Partner Label & Real-time Live Subtitle */}
            <div className="text-center space-y-2 max-w-xl z-10 px-4">
              <div className="flex items-center justify-center gap-2">
                <h3 className="text-xl font-black text-white">Aero • المعلم الذكي</h3>
                <span className="w-2 h-2 rounded-full bg-emerald-400"></span>
              </div>

              {/* Dynamic Transcript Subtitle Bubble */}
              {transcript.length > 0 && (
                <div className="bg-[#0b101d]/90 border border-[#1e2a3f] rounded-2xl p-4 shadow-xl text-right space-y-1.5 transition">
                  <div className="flex items-center justify-between text-[11px] text-[#8b9bb4]">
                    <span className="font-bold text-[#00e5b0]">
                      {transcript[transcript.length - 1].sender === 'agent' ? 'Aero قال:' : 'أنت قلت:'}
                    </span>
                    <span className="font-mono">{transcript[transcript.length - 1].timestamp}</span>
                  </div>

                  <div className="text-sm sm:text-base font-sans text-left text-white leading-relaxed font-medium" dir="ltr">
                    "{transcript[transcript.length - 1].textEn}"
                  </div>

                  {transcript[transcript.length - 1].translationAr && (
                    <div className="text-xs text-[#94a3b8] pt-1 border-t border-[#1e2a3f]">
                      {transcript[transcript.length - 1].translationAr}
                    </div>
                  )}

                  {transcript[transcript.length - 1].phoneticGuide && (
                    <div className="text-[10px] font-mono text-cyan-300 text-left pt-0.5" dir="ltr">
                      🗣️ {transcript[transcript.length - 1].phoneticGuide}
                    </div>
                  )}
                </div>
              )}

              {/* Real-time live speech being spoken by user */}
              {currentLiveSpeech && (
                <div className="bg-cyan-500/10 border border-cyan-500/30 rounded-2xl px-4 py-2 text-xs text-cyan-300 font-sans text-left animate-pulse" dir="ltr">
                  🎙️ {currentLiveSpeech}...
                </div>
              )}
            </div>
          </div>

          {/* Call Controls Toolbar (Bottom) */}
          <div className="p-4 sm:p-5 bg-[#0b101d] border-t border-[#1a2538] flex items-center justify-center gap-3 sm:gap-4 flex-wrap">
            {callState === 'connected' ? (
              <>
                {/* Mute Mic Button */}
                <button
                  onClick={() => setIsMuted(!isMuted)}
                  className={`w-12 h-12 rounded-2xl flex items-center justify-center transition cursor-pointer shadow-lg ${
                    isMuted
                      ? 'bg-amber-500 text-slate-950'
                      : 'bg-[#141f33] border border-[#22334f] text-white hover:border-[#00e5b0]'
                  }`}
                  title={isMuted ? 'إلغاء كتم الميكروفون' : 'كتم الميكروفون'}
                >
                  {isMuted ? <MicOff className="w-5 h-5" /> : <Mic className="w-5 h-5" />}
                </button>

                {/* Speaker Toggle */}
                <button
                  onClick={() => setIsSpeakerOn(!isSpeakerOn)}
                  className={`w-12 h-12 rounded-2xl flex items-center justify-center transition cursor-pointer shadow-lg ${
                    !isSpeakerOn
                      ? 'bg-amber-500 text-slate-950'
                      : 'bg-[#141f33] border border-[#22334f] text-white hover:border-[#00e5b0]'
                  }`}
                  title={isSpeakerOn ? 'كتم صوت المعلم' : 'تشغيل صوت المعلم'}
                >
                  {isSpeakerOn ? <Volume2 className="w-5 h-5" /> : <VolumeX className="w-5 h-5" />}
                </button>

                {/* Red End Call Button */}
                <button
                  onClick={handleEndCall}
                  className="px-6 h-12 rounded-2xl bg-rose-600 hover:bg-rose-500 text-white font-bold text-xs sm:text-sm flex items-center gap-2 shadow-xl shadow-rose-600/30 transition cursor-pointer"
                >
                  <PhoneOff className="w-5 h-5" />
                  <span>إنهاء المكالمة وإصدار التقرير</span>
                </button>

                {/* Push-to-Talk helper if browser speech didn't auto-trigger */}
                <button
                  onClick={() => startListeningUser()}
                  className="px-4 h-12 rounded-2xl bg-[#141f33] border border-[#00e5b0]/40 text-[#00e5b0] hover:text-white hover:bg-[#00e5b0]/20 font-bold text-xs flex items-center gap-1.5 transition cursor-pointer"
                >
                  <Mic className="w-4 h-4" />
                  <span>تحدث الآن 🎙️</span>
                </button>
              </>
            ) : (
              <div className="flex items-center gap-3">
                <button
                  onClick={() => handleStartCall('placement_test')}
                  className="px-6 py-3 rounded-2xl bg-[#00e5b0] hover:bg-[#00c598] text-slate-950 font-black text-xs sm:text-sm flex items-center gap-2 shadow-xl shadow-[#00e5b0]/20 transition cursor-pointer"
                >
                  <Phone className="w-4 h-4" />
                  <span>بدء مكالمة اختبار المستوى</span>
                </button>

                <button
                  onClick={() => handleStartCall('direct_lesson')}
                  className="px-6 py-3 rounded-2xl bg-[#141f33] border border-[#22334f] hover:border-[#00e5b0] text-white font-bold text-xs sm:text-sm flex items-center gap-2 transition cursor-pointer"
                >
                  <GraduationCap className="w-4 h-4 text-[#00e5b0]" />
                  <span>بدء مكالمة درس خصوصي</span>
                </button>
              </div>
            )}
          </div>
        </div>

        {/* Right Column (4 cols): Live Grammar Doctor & Assessment Details */}
        <div className="lg:col-span-4 space-y-4">
          {/* Quick Call Settings & Topics */}
          <div className="bg-[#0b101d] border border-[#1a2538] rounded-3xl p-5 space-y-3.5 shadow-xl">
            <h4 className="text-xs font-black text-white flex items-center gap-1.5 pb-2 border-b border-[#1a2538]">
              <Sliders className="w-4 h-4 text-[#00e5b0]" />
              إعدادات المكالمة وموضوع التدريس:
            </h4>

            {/* Topic Select */}
            <div className="space-y-1.5">
              <label className="text-[11px] font-bold text-[#8b9bb4]">موضوع المحادثة والدرس:</label>
              <div className="space-y-1">
                {callTopics.map((top) => (
                  <button
                    key={top.id}
                    onClick={() => {
                      setSelectedTopic(top.topic);
                      setTargetHobby(top.id);
                    }}
                    className={`w-full text-right p-2.5 rounded-xl text-xs font-bold transition cursor-pointer border flex items-center justify-between ${
                      selectedTopic === top.topic
                        ? 'bg-[#14223b] border-[#00e5b0] text-[#00e5b0]'
                        : 'bg-[#070b14] border-[#1a2538] text-slate-400 hover:text-white'
                    }`}
                  >
                    <span>{top.label}</span>
                    {selectedTopic === top.topic && <CheckCircle2 className="w-3.5 h-3.5 text-[#00e5b0]" />}
                  </button>
                ))}
              </div>
            </div>

            {/* Speech Rate */}
            <div className="flex items-center justify-between pt-2 border-t border-[#1a2538] text-[11px]">
              <span className="text-[#8b9bb4] font-bold">سرعة كلام المعلم:</span>
              <div className="flex items-center gap-1">
                {[0.8, 1.0, 1.2].map((rate) => (
                  <button
                    key={rate}
                    onClick={() => setSpeechSpeed(rate)}
                    className={`px-2 py-0.5 rounded-lg border text-[10px] font-bold ${
                      speechSpeed === rate
                        ? 'bg-[#00e5b0] text-slate-950 border-[#00e5b0]'
                        : 'bg-[#141f33] text-slate-400 border-[#22334f]'
                    }`}
                  >
                    {rate}x
                  </button>
                ))}
              </div>
            </div>
          </div>

          {/* Live Call Doctor Card (Real-time corrections during the call) */}
          <div className="bg-[#0b101d] border border-[#1a2538] rounded-3xl p-5 space-y-3 shadow-xl">
            <div className="flex items-center justify-between">
              <span className="text-xs font-black text-white flex items-center gap-1.5">
                <AlertCircle className="w-4 h-4 text-emerald-400" />
                طبيب القواعد الفوري في المكالمة
              </span>
              <span className="w-2 h-2 rounded-full bg-emerald-400 animate-pulse"></span>
            </div>

            {latestCorrection && latestCorrection.hasError ? (
              <div className="bg-rose-500/10 border border-rose-500/30 rounded-2xl p-3.5 space-y-2 text-xs">
                <div className="text-[11px] text-rose-300 font-bold">⚠️ تم رصد خطأ شفهي وتصحيحه:</div>
                <div className="line-through text-slate-400 font-sans text-left" dir="ltr">
                  "{latestCorrection.userOriginal}"
                </div>
                <div className="font-bold text-emerald-400 font-sans text-left" dir="ltr">
                  ✓ "{latestCorrection.corrected}"
                </div>
                {latestCorrection.explanationAr && (
                  <div className="text-[11px] text-slate-300 pt-1 border-t border-rose-500/20">
                    {latestCorrection.explanationAr}
                  </div>
                )}
              </div>
            ) : (
              <div className="bg-[#070b14] border border-[#1a2538] rounded-2xl p-4 text-center space-y-1.5 text-xs text-[#8b9bb4]">
                <CheckCircle2 className="w-6 h-6 text-[#00e5b0] mx-auto opacity-70" />
                <div className="text-white font-bold">نطق وقواعد سليمة حتى الآن!</div>
                <div className="text-[11px]">
                  عندما ترتكب أي خطأ في النطق أو القواعد أثناء المكالمة، سيظهر التصحيح والشرح فوراً هنا.
                </div>
              </div>
            )}
          </div>
        </div>
      </div>

      {/* Post-Call Comprehensive Assessment Modal / Certificate */}
      {isAssessingLevel && (
        <div className="bg-[#0b101d] border border-[#00e5b0]/40 rounded-3xl p-8 text-center space-y-4 shadow-2xl">
          <Sparkles className="w-12 h-12 text-[#00e5b0] animate-spin mx-auto" />
          <h3 className="text-xl font-black text-white">جاري تحليل نطقك وقواعدك وإصدار تقرير المستوى الشفهي...</h3>
          <p className="text-xs text-[#8b9bb4]">يتم تقييم الطلاقة، دقة المفردات، استخدام الأزمنة، والنطق الصوتي وفق معايير إطار CEFR الأوروبي.</p>
        </div>
      )}

      {assessmentResult && (
        <div className="bg-gradient-to-br from-[#0c1322] via-[#090d16] to-[#060a12] border-2 border-[#00e5b0]/50 rounded-3xl p-6 sm:p-8 space-y-6 shadow-2xl relative overflow-hidden">
          <div className="flex flex-col sm:flex-row sm:items-center justify-between gap-4 pb-4 border-b border-[#1f2b42]">
            <div className="space-y-1">
              <div className="flex items-center gap-2">
                <Award className="w-6 h-6 text-[#00e5b0]" />
                <span className="text-xs font-black uppercase tracking-wider text-[#00e5b0]">
                  شهادة وتقرير تحديد المستوى الشفهي الرسمي • CEFR Oral Proficiency Report
                </span>
              </div>
              <h3 className="text-2xl font-black text-white">
                {assessmentResult.levelTitleAr}
              </h3>
            </div>

            <div className="flex items-center gap-3">
              <div className="bg-[#00e5b0] text-slate-950 font-black text-2xl font-mono px-5 py-2 rounded-2xl shadow-lg shadow-[#00e5b0]/30">
                {assessmentResult.assignedLevel}
              </div>
            </div>
          </div>

          <p className="text-xs sm:text-sm text-slate-300 leading-relaxed max-w-3xl">
            {assessmentResult.levelDescriptionAr}
          </p>

          {/* 4 Core Competency Progress Bars */}
          <div className="grid grid-cols-1 sm:grid-cols-2 lg:grid-cols-4 gap-4">
            <div className="bg-[#141f33]/80 border border-[#22334f] rounded-2xl p-4 space-y-2">
              <div className="flex items-center justify-between text-xs font-bold text-white">
                <span>الدقة النحوية (Grammar)</span>
                <span className="text-[#00e5b0] font-mono">{assessmentResult.grammarScore}%</span>
              </div>
              <div className="w-full bg-[#070b14] h-2 rounded-full overflow-hidden">
                <div
                  className="bg-[#00e5b0] h-full rounded-full"
                  style={{ width: `${assessmentResult.grammarScore}%` }}
                ></div>
              </div>
            </div>

            <div className="bg-[#141f33]/80 border border-[#22334f] rounded-2xl p-4 space-y-2">
              <div className="flex items-center justify-between text-xs font-bold text-white">
                <span>وضوح النطق (Pronunciation)</span>
                <span className="text-cyan-400 font-mono">{assessmentResult.pronunciationScore}%</span>
              </div>
              <div className="w-full bg-[#070b14] h-2 rounded-full overflow-hidden">
                <div
                  className="bg-cyan-400 h-full rounded-full"
                  style={{ width: `${assessmentResult.pronunciationScore}%` }}
                ></div>
              </div>
            </div>

            <div className="bg-[#141f33]/80 border border-[#22334f] rounded-2xl p-4 space-y-2">
              <div className="flex items-center justify-between text-xs font-bold text-white">
                <span>ثراء المفردات (Vocabulary)</span>
                <span className="text-amber-400 font-mono">{assessmentResult.vocabularyScore}%</span>
              </div>
              <div className="w-full bg-[#070b14] h-2 rounded-full overflow-hidden">
                <div
                  className="bg-amber-400 h-full rounded-full"
                  style={{ width: `${assessmentResult.vocabularyScore}%` }}
                ></div>
              </div>
            </div>

            <div className="bg-[#141f33]/80 border border-[#22334f] rounded-2xl p-4 space-y-2">
              <div className="flex items-center justify-between text-xs font-bold text-white">
                <span>الطلاقة الشفهية (Fluency)</span>
                <span className="text-emerald-400 font-mono">{assessmentResult.fluencyScore}%</span>
              </div>
              <div className="w-full bg-[#070b14] h-2 rounded-full overflow-hidden">
                <div
                  className="bg-emerald-400 h-full rounded-full"
                  style={{ width: `${assessmentResult.fluencyScore}%` }}
                ></div>
              </div>
            </div>
          </div>

          {/* Strengths & Action Plan */}
          <div className="grid grid-cols-1 md:grid-cols-2 gap-4 pt-2">
            <div className="bg-[#0b101d] border border-[#1f2b42] rounded-2xl p-4 space-y-2">
              <h5 className="text-xs font-bold text-emerald-400 flex items-center gap-1.5">
                <CheckCircle2 className="w-4 h-4" />
                أبرز نقاط القوة التي أظهرتها في المكالمة:
              </h5>
              <ul className="space-y-1 text-xs text-slate-300">
                {assessmentResult.strengthsAr.map((st, i) => (
                  <li key={i} className="flex items-center gap-2">
                    <span className="w-1.5 h-1.5 rounded-full bg-emerald-400"></span>
                    <span>{st}</span>
                  </li>
                ))}
              </ul>
            </div>

            <div className="bg-[#0b101d] border border-[#1f2b42] rounded-2xl p-4 space-y-2">
              <h5 className="text-xs font-bold text-amber-400 flex items-center gap-1.5">
                <TrendingUp className="w-4 h-4" />
                الخطة المقترحة للأيام الـ 60 القادمة:
              </h5>
              <p className="text-xs text-slate-300 leading-relaxed">
                {assessmentResult.recommendedStudyTrackAr}
              </p>
            </div>
          </div>
        </div>
      )}
    </div>
  );
}
