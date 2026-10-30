import React, { useState } from 'react';
import {
  Smartphone,
  Menu,
  RotateCw,
  Calendar,
  BookOpen,
  RotateCcw,
  Sparkles,
  CheckCircle2,
  Volume2,
  Award,
  ChevronLeft,
  ChevronRight,
  X,
  Headphones,
  TrendingUp,
  Flame,
  Check,
  HelpCircle,
  Clock,
  Layers,
  Plane,
  Cpu,
  Trophy,
  MessageSquare,
  Bookmark,
  Play,
  Eye,
  EyeOff,
  User,
  Compass,
  ArrowRight,
  Send,
  AlertCircle
} from 'lucide-react';
import { travelLessons, TravelLesson } from '../data/travelCurriculumData';
import { techLessons, TechLesson } from '../data/techCurriculumData';
import { footballLessons, FootballLesson } from '../data/footballCurriculumData';
import { OfflineNlpEngine, availableScenarios, GrammarCorrection } from '../data/offlineNlpEngine';

interface MobileTutorMsg {
  id: string;
  sender: 'user' | 'tutor';
  textEn: string;
  textAr?: string;
  grammarCorrection?: GrammarCorrection;
  suggestionsEn?: string[];
  encouragementAr?: string;
}

export function MobileSimulator() {
  // Mobile app bottom navigation
  const [activeNavTab, setActiveNavTab] = useState<'plan' | 'lessons' | 'review' | 'tutor' | 'stats'>('lessons');
  const [activeHobby, setActiveHobby] = useState<'travel' | 'tech' | 'football'>('travel');
  const [selectedLevel, setSelectedLevel] = useState<'A1' | 'A2' | 'B1' | 'B2'>('A1');
  const [lessonSubTab, setLessonSubTab] = useState<'vocab' | 'phrases' | 'dialogue' | 'quiz'>('vocab');

  // Flashcards (Leitner) review state
  const [leitnerBox, setLeitnerBox] = useState<number>(2);
  const [isFlipped, setIsFlipped] = useState<boolean>(false);
  const [cardIndex, setCardIndex] = useState<number>(0);

  // Audio speech synthesis
  const [speakingId, setSpeakingId] = useState<string | null>(null);

  // Mobile quiz state
  const [selectedQuizIdx, setSelectedQuizIdx] = useState<number | null>(null);
  const [isQuizSubmitted, setIsQuizSubmitted] = useState<boolean>(false);

  // Mobile Tutor State (Phase 11 Offline NLP)
  const [tutorScenarioId, setTutorScenarioId] = useState<string>('airport');
  const [tutorInput, setTutorInput] = useState<string>('');
  const [tutorTurn, setTutorTurn] = useState<number>(0);
  const [tutorMessages, setTutorMessages] = useState<MobileTutorMsg[]>([
    {
      id: 'init_mobile_tut',
      sender: 'tutor',
      textEn: 'Good morning! Welcome to the airline check-in counter. May I please see your passport and booking reference?',
      textAr: 'صباح الخير! مرحباً بك في مكتب تسجيل الرحلات. هل يمكنني رؤية جواز سفرك ورمز الحجز؟',
      suggestionsEn: [
        'Good morning! Here is my passport and e-ticket.',
        'I would like to check in for my flight, please.',
        'Can I request a window seat, please?',
      ],
      encouragementAr: 'المحادثة تعمل محلياً 100% دون الحاجة لأي إنترنت.',
    },
  ]);

  // Settings & Info modal
  const [showDrawer, setShowDrawer] = useState<boolean>(false);

  // Speak text offline using Web Speech API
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

  // Get active lesson based on hobby and level
  const getCurrentLesson = () => {
    if (activeHobby === 'travel') {
      return travelLessons.find((l) => l.cefrLevel === selectedLevel) || travelLessons[0];
    } else if (activeHobby === 'tech') {
      return techLessons.find((l) => l.cefrLevel === selectedLevel) || techLessons[0];
    } else {
      return footballLessons.find((l) => l.cefrLevel === selectedLevel) || footballLessons[0];
    }
  };

  const currentLesson = getCurrentLesson();

  return (
    <div className="flex flex-col items-center justify-center space-y-6 py-2 font-['Cairo',sans-serif]" dir="rtl">
      {/* Top Mobile Bar Controller */}
      <div className="w-full max-w-4xl bg-[#0b0f19] border border-[#192337] rounded-3xl p-4 sm:p-5 flex flex-col sm:flex-row sm:items-center justify-between gap-4">
        <div className="space-y-1">
          <div className="flex items-center gap-2">
            <span className="w-2.5 h-2.5 rounded-full bg-[#00e5b0] animate-pulse"></span>
            <span className="text-xs font-bold text-[#00e5b0] uppercase tracking-wider">
              معاينة تطبيق أندرويد الحقيقي (Android Mobile Native Preview)
            </span>
          </div>
          <h3 className="text-lg sm:text-xl font-black text-white flex items-center gap-2">
            <span>English Journey 60</span>
            <span className="text-xs text-[#00e5b0] font-mono bg-[#141c2b] px-2.5 py-0.5 rounded-lg border border-[#222d42]">
              by mouh ait mbark
            </span>
          </h3>
          <p className="text-xs text-[#8b9bb4]">
            واجهة هاتف أندرويد تفاعلية 100% تعمل دون اتصال بالإنترنت • تم تضمين هواية <strong>السفر والسياحة</strong> (المرحلة 9)
          </p>
        </div>

        {/* Quick Hobby Switcher */}
        <div className="flex items-center gap-2 bg-[#141c2b] p-1.5 rounded-2xl border border-[#222d42] shrink-0">
          <button
            onClick={() => { setActiveHobby('travel'); setSelectedQuizIdx(null); setIsQuizSubmitted(false); }}
            className={`flex items-center gap-1.5 px-3 py-1.5 rounded-xl text-xs font-bold transition-all cursor-pointer ${
              activeHobby === 'travel'
                ? 'bg-[#00e5b0] text-[#0b0f19] shadow-md shadow-[#00e5b0]/20 font-black'
                : 'text-[#8b9bb4] hover:text-white'
            }`}
          >
            <Plane className="w-3.5 h-3.5" />
            <span>السفر والسياحة</span>
          </button>

          <button
            onClick={() => { setActiveHobby('tech'); setSelectedQuizIdx(null); setIsQuizSubmitted(false); }}
            className={`flex items-center gap-1.5 px-3 py-1.5 rounded-xl text-xs font-bold transition-all cursor-pointer ${
              activeHobby === 'tech'
                ? 'bg-[#00e5b0] text-[#0b0f19] shadow-md shadow-[#00e5b0]/20 font-black'
                : 'text-[#8b9bb4] hover:text-white'
            }`}
          >
            <Cpu className="w-3.5 h-3.5" />
            <span>التقنية</span>
          </button>

          <button
            onClick={() => { setActiveHobby('football'); setSelectedQuizIdx(null); setIsQuizSubmitted(false); }}
            className={`flex items-center gap-1.5 px-3 py-1.5 rounded-xl text-xs font-bold transition-all cursor-pointer ${
              activeHobby === 'football'
                ? 'bg-[#00e5b0] text-[#0b0f19] shadow-md shadow-[#00e5b0]/20 font-black'
                : 'text-[#8b9bb4] hover:text-white'
            }`}
          >
            <Trophy className="w-3.5 h-3.5" />
            <span>كرة القدم</span>
          </button>
        </div>
      </div>

      {/* Realistic Android Phone Device Shell */}
      <div className="relative w-[370px] sm:w-[395px] h-[780px] bg-[#05070d] rounded-[52px] p-3 shadow-2xl border-[6px] border-[#1e2a3f] flex flex-col justify-between overflow-hidden relative">
        {/* Android Punch Hole Camera */}
        <div className="absolute top-5 left-1/2 -translate-x-1/2 w-4 h-4 bg-black rounded-full z-50 border border-slate-800 flex items-center justify-center">
          <div className="w-1.5 h-1.5 bg-[#0e1626] rounded-full"></div>
        </div>

        {/* Screen Display Container */}
        <div className="relative w-full h-full bg-[#0b0f19] rounded-[42px] flex flex-col overflow-hidden text-right select-none">
          {/* 1. Android System Status Bar */}
          <div className="h-7 w-full px-7 flex items-center justify-between text-[11px] text-[#8b9bb4] pt-1 z-40 bg-[#0b0f19]/90 backdrop-blur">
            <span className="font-semibold text-white font-mono tracking-tight">08:13</span>
            <div className="flex items-center gap-2">
              <span className="text-[10px] font-mono text-[#00e5b0]">5G</span>
              {/* Battery Icon */}
              <div className="w-5 h-2.5 rounded-sm border border-slate-400 flex items-center p-0.5">
                <div className="w-full h-full bg-[#00e5b0] rounded-[1px]"></div>
              </div>
            </div>
          </div>

          {/* 2. Mobile App Top Bar */}
          <div className="h-14 px-4 flex items-center justify-between border-b border-[#141c2b] bg-[#0b0f19] shrink-0">
            <button
              onClick={() => setShowDrawer(true)}
              className="p-2 text-[#00e5b0] hover:bg-[#141c2b] rounded-xl transition cursor-pointer"
            >
              <Menu className="w-5 h-5" />
            </button>

            {/* Central Mobile Title with Developer Credit */}
            <div className="flex flex-col items-center">
              <div className="flex items-center gap-1">
                <span className="text-base font-black text-[#00e5b0] tracking-tight">English</span>
                <span className="text-base font-black text-white tracking-tight">Journey 60</span>
                <span className="w-1.5 h-1.5 rounded-full bg-[#00e5b0] animate-pulse"></span>
              </div>
              <span className="text-[9px] font-bold text-[#00e5b0] tracking-wider -mt-0.5">
                by mouh ait mbark
              </span>
            </div>

            <div className="flex items-center gap-1 text-[11px] font-bold text-[#00e5b0] bg-[#141c2b] px-2 py-1 rounded-xl border border-[#1e2a3f]">
              <Flame className="w-3.5 h-3.5 fill-current text-amber-400" />
              <span>7d</span>
            </div>
          </div>

          {/* 3. Mobile Dynamic Body Content */}
          <div className="flex-1 overflow-y-auto px-3.5 py-3 space-y-4 scrollbar-none">
            {/* ===================== TAB 1: LESSONS (PRIMARY) ===================== */}
            {activeNavTab === 'lessons' && (
              <div className="space-y-3.5 pb-2">
                {/* Active Hobby Card Header */}
                <div className="bg-gradient-to-r from-[#141c2b] to-[#0e1626] border border-[#1e2a3f] rounded-2xl p-3.5 space-y-2">
                  <div className="flex items-center justify-between">
                    <span className="text-[10px] font-mono px-2 py-0.5 rounded-md bg-[#00e5b0]/15 text-[#00e5b0] font-bold border border-[#00e5b0]/30">
                      {activeHobby === 'travel' ? 'هواية: السفر والسياحة' : activeHobby === 'tech' ? 'هواية: التقنية والبرمجة' : 'هواية: كرة القدم'}
                    </span>
                    <span className="text-[11px] text-[#8b9bb4] font-mono">15 دقيقة اليوم</span>
                  </div>
                  <h4 className="text-sm font-black text-white">
                    {currentLesson.titleAr}
                  </h4>
                  <div className="text-[11px] text-[#8b9bb4] font-sans" dir="ltr">
                    {currentLesson.titleEn}
                  </div>
                </div>

                {/* CEFR Level Selector Pills */}
                <div className="grid grid-cols-4 gap-1.5">
                  {(['A1', 'A2', 'B1', 'B2'] as const).map((lvl) => {
                    const isSelected = selectedLevel === lvl;
                    return (
                      <button
                        key={lvl}
                        onClick={() => {
                          setSelectedLevel(lvl);
                          setSelectedQuizIdx(null);
                          setIsQuizSubmitted(false);
                        }}
                        className={`py-1.5 rounded-xl text-xs font-bold transition cursor-pointer border ${
                          isSelected
                            ? 'bg-[#00e5b0] text-[#0b0f19] border-[#00e5b0] font-black shadow-md shadow-[#00e5b0]/20'
                            : 'bg-[#141c2b] text-[#8b9bb4] border-[#1e2a3f] hover:text-white'
                        }`}
                      >
                        {lvl}
                      </button>
                    );
                  })}
                </div>

                {/* Lesson Sub-Nav Pills */}
                <div className="flex items-center justify-between gap-1 bg-[#141c2b] p-1 rounded-xl border border-[#1e2a3f]">
                  {[
                    { id: 'vocab', label: 'المفردات', icon: Layers },
                    { id: 'phrases', label: 'العبارات', icon: Bookmark },
                    { id: 'dialogue', label: 'المحادثة', icon: MessageSquare },
                    { id: 'quiz', label: 'التمرين', icon: Award },
                  ].map((sub) => {
                    const isActive = lessonSubTab === sub.id;
                    return (
                      <button
                        key={sub.id}
                        onClick={() => setLessonSubTab(sub.id as any)}
                        className={`flex-1 py-1.5 rounded-lg text-[11px] font-bold transition flex items-center justify-center gap-1 cursor-pointer ${
                          isActive
                            ? 'bg-[#00e5b0] text-[#0b0f19] font-black shadow-sm'
                            : 'text-[#8b9bb4] hover:text-white'
                        }`}
                      >
                        <sub.icon className="w-3 h-3" />
                        <span>{sub.label}</span>
                      </button>
                    );
                  })}
                </div>

                {/* Sub-Tab 1: Mobile Vocabulary Cards */}
                {lessonSubTab === 'vocab' && (
                  <div className="space-y-2.5">
                    {currentLesson.vocabulary.map((vocab) => {
                      const isSpeaking = speakingId === vocab.id;
                      return (
                        <div
                          key={vocab.id}
                          className="bg-[#141c2b]/90 border border-[#1e2a3f] rounded-2xl p-3 space-y-2"
                        >
                          <div className="flex items-center justify-between">
                            <div>
                              <div className="flex items-center gap-1.5">
                                <span className="text-sm font-black text-white font-sans" dir="ltr">
                                  {vocab.wordEn}
                                </span>
                                <span className="text-[9px] font-mono px-1.5 py-0.2 rounded bg-[#0b0f19] text-[#00e5b0] border border-[#1f2b42]">
                                  {vocab.partOfSpeech}
                                </span>
                              </div>
                              <span className="text-[10px] text-[#8b9bb4] font-mono mt-0.5 block" dir="ltr">
                                {vocab.phonetic}
                              </span>
                            </div>

                            <button
                              onClick={() => speak(vocab.wordEn, vocab.id)}
                              className={`p-1.5 rounded-xl transition cursor-pointer ${
                                isSpeaking
                                  ? 'bg-[#00e5b0] text-[#0b0f19] animate-pulse'
                                  : 'bg-[#0b0f19] text-[#8b9bb4] hover:text-[#00e5b0]'
                              }`}
                            >
                              <Volume2 className="w-4 h-4" />
                            </button>
                          </div>

                          <div className="text-xs font-bold text-[#00e5b0] bg-[#0b0f19] px-2.5 py-1 rounded-lg border border-[#192337]">
                            {vocab.meaningAr}
                          </div>

                          <div className="text-[11px] text-slate-300 font-sans text-left bg-[#0e1624] p-2 rounded-lg" dir="ltr">
                            "{vocab.exampleSentenceEn}"
                          </div>
                          <div className="text-[10px] text-[#8b9bb4]">
                            {vocab.exampleSentenceAr}
                          </div>
                        </div>
                      );
                    })}
                  </div>
                )}

                {/* Sub-Tab 2: Mobile Phrases */}
                {lessonSubTab === 'phrases' && (
                  <div className="space-y-2.5">
                    {currentLesson.phrases.map((phrase) => {
                      const isSpeaking = speakingId === phrase.id;
                      return (
                        <div
                          key={phrase.id}
                          className="bg-[#141c2b]/90 border border-[#1e2a3f] rounded-2xl p-3 space-y-1.5"
                        >
                          <div className="flex items-center justify-between">
                            <span className="text-xs font-bold text-white font-sans text-left" dir="ltr">
                              {phrase.phraseEn}
                            </span>
                            <button
                              onClick={() => speak(phrase.phraseEn, phrase.id)}
                              className={`p-1.5 rounded-xl transition cursor-pointer shrink-0 ${
                                isSpeaking ? 'bg-[#00e5b0] text-[#0b0f19] animate-pulse' : 'bg-[#0b0f19] text-[#8b9bb4]'
                              }`}
                            >
                              <Volume2 className="w-3.5 h-3.5" />
                            </button>
                          </div>
                          <div className="text-xs font-bold text-[#00e5b0]">
                            {phrase.phraseAr}
                          </div>
                          <div className="text-[10px] text-[#8b9bb4] bg-[#0b0f19] p-2 rounded-lg border border-[#192337]">
                            💡 {phrase.usageNoteAr}
                          </div>
                        </div>
                      );
                    })}
                  </div>
                )}

                {/* Sub-Tab 3: Mobile Chat Dialogue */}
                {lessonSubTab === 'dialogue' && (
                  <div className="space-y-2.5">
                    <div className="bg-[#141c2b] border border-[#1e2a3f] rounded-xl p-2.5 flex items-center justify-between">
                      <span className="text-[11px] font-bold text-white">{currentLesson.dialogue.titleAr}</span>
                      <button
                        onClick={() => {
                          const full = currentLesson.dialogue.lines.map((l) => `${l.speaker}: ${l.textEn}`).join('. ');
                          speak(full, 'full_dlg');
                        }}
                        className="flex items-center gap-1 text-[10px] px-2 py-1 rounded-lg bg-[#00e5b0] text-[#0b0f19] font-black cursor-pointer"
                      >
                        <Play className="w-3 h-3 fill-current" />
                        <span>تشغيل الكل</span>
                      </button>
                    </div>

                    <div className="space-y-2">
                      {currentLesson.dialogue.lines.map((line, idx) => {
                        const isEven = idx % 2 === 0;
                        return (
                          <div
                            key={idx}
                            className={`p-2.5 rounded-xl border text-xs space-y-1 ${
                              isEven
                                ? 'bg-[#141c2b] border-[#1f2b42] mr-0 ml-4'
                                : 'bg-[#0e1624] border-[#00e5b0]/20 ml-0 mr-4'
                            }`}
                          >
                            <div className="flex items-center justify-between text-[10px] font-mono text-[#00e5b0]">
                              <span>{line.speaker}</span>
                              <button
                                onClick={() => speak(line.textEn, `dlg_${idx}`)}
                                className="text-[#8b9bb4] hover:text-[#00e5b0]"
                              >
                                <Volume2 className="w-3 h-3" />
                              </button>
                            </div>
                            <div className="text-white font-sans text-left font-medium" dir="ltr">
                              {line.textEn}
                            </div>
                            <div className="text-[10px] text-[#8b9bb4]">
                              {line.textAr}
                            </div>
                          </div>
                        );
                      })}
                    </div>
                  </div>
                )}

                {/* Sub-Tab 4: Mobile Quiz */}
                {lessonSubTab === 'quiz' && (
                  <div className="bg-[#141c2b] border border-[#1e2a3f] rounded-2xl p-4 space-y-3">
                    <div className="text-xs font-bold text-[#00e5b0]">تمرين التثبيت السريع:</div>
                    <div className="text-xs font-bold text-white">
                      {activeHobby === 'travel'
                        ? 'ما هي الوثيقة التي تُسلّم لك في المطار وتحدد بوابة الإقلاع ومقعدك في الطائرة؟'
                        : activeHobby === 'tech'
                        ? 'ما هو المصطلح البرمجي الذي يمثل دالة تقبل مدخلات وتُرجع نتيجة؟'
                        : 'ماذا يسمى الهدف المسجل في الدقيقة التسعين ليعادل النتيجة؟'}
                    </div>

                    <div className="space-y-1.5 pt-1">
                      {(activeHobby === 'travel'
                        ? ['Boarding Pass', 'Passport', 'Customs Receipt', 'Luggage Tag']
                        : activeHobby === 'tech'
                        ? ['Function', 'Syntax Error', 'Freeze', 'Browser']
                        : ['Equalizer', 'Penalty', 'Tackle', 'Offside']
                      ).map((opt, i) => {
                        const isSelected = selectedQuizIdx === i;
                        const isCorrect = i === 0;

                        let style = 'bg-[#0b0f19] text-white border-[#1e2a3f]';
                        if (isQuizSubmitted) {
                          if (isCorrect) style = 'bg-emerald-500/20 text-emerald-300 border-emerald-500 font-bold';
                          else if (isSelected) style = 'bg-rose-500/20 text-rose-300 border-rose-500';
                        } else if (isSelected) {
                          style = 'bg-[#00e5b0] text-[#0b0f19] border-[#00e5b0] font-black';
                        }

                        return (
                          <button
                            key={i}
                            disabled={isQuizSubmitted}
                            onClick={() => setSelectedQuizIdx(i)}
                            className={`w-full p-2.5 rounded-xl border text-right text-xs transition cursor-pointer flex items-center justify-between ${style}`}
                          >
                            <span>{opt}</span>
                            {isQuizSubmitted && isCorrect && <Check className="w-3.5 h-3.5 text-emerald-400" />}
                          </button>
                        );
                      })}
                    </div>

                    {!isQuizSubmitted ? (
                      <button
                        disabled={selectedQuizIdx === null}
                        onClick={() => setIsQuizSubmitted(true)}
                        className="w-full py-2.5 rounded-xl bg-[#00e5b0] disabled:opacity-40 text-[#0b0f19] font-black text-xs cursor-pointer shadow-md shadow-[#00e5b0]/20"
                      >
                        تأكيد الإجابة
                      </button>
                    ) : (
                      <div className="p-2.5 rounded-xl bg-[#0b0f19] border border-[#1e2a3f] text-[11px] text-[#00e5b0] text-center font-bold">
                        {selectedQuizIdx === 0 ? 'أحسنت! إجابة صحيحة تماماً 🎯' : 'إجابة غير صحيحة، حاول مجدداً!'}
                      </div>
                    )}
                  </div>
                )}
              </div>
            )}

            {/* ===================== TAB 2: PLAN ===================== */}
            {activeNavTab === 'plan' && (
              <div className="space-y-3.5 pb-2">
                <div className="bg-[#141c2b] border border-[#1e2a3f] rounded-2xl p-4 space-y-3">
                  <div className="flex items-center justify-between">
                    <span className="text-xs font-bold text-white">خطة الـ 60 يوماً</span>
                    <span className="text-xs font-mono text-[#00e5b0] font-bold">اليوم 7 من 60</span>
                  </div>

                  <div className="w-full bg-[#0b0f19] h-2 rounded-full overflow-hidden">
                    <div className="bg-[#00e5b0] h-full w-[12%] rounded-full shadow-md shadow-[#00e5b0]/50"></div>
                  </div>

                  <div className="grid grid-cols-2 gap-2 text-center pt-1">
                    <div className="bg-[#0b0f19] p-2.5 rounded-xl border border-[#192337]">
                      <div className="text-[10px] text-[#8b9bb4]">المستوى الحالي</div>
                      <div className="text-base font-black text-white font-mono">Pre-A1</div>
                    </div>
                    <div className="bg-[#0b0f19] p-2.5 rounded-xl border border-[#00e5b0]/30">
                      <div className="text-[10px] text-[#00e5b0]">المتوقع المحافظ</div>
                      <div className="text-base font-black text-[#00e5b0] font-mono">A2</div>
                    </div>
                  </div>
                </div>

                <div className="bg-[#141c2b]/70 border border-[#1e2a3f] rounded-2xl p-3.5 space-y-2">
                  <div className="text-xs font-bold text-white">توزيع وقت جلسة اليوم (15 دقيقة):</div>
                  <div className="space-y-1.5 text-[11px] text-[#8b9bb4]">
                    <div className="flex justify-between">
                      <span>• مراجعة لايتنر متباعدة</span>
                      <span className="font-mono text-[#00e5b0]">3 دقائق</span>
                    </div>
                    <div className="flex justify-between">
                      <span>• مفردات وعبارات السفر</span>
                      <span className="font-mono text-cyan-400">3 دقائق</span>
                    </div>
                    <div className="flex justify-between">
                      <span>• قواعد داخل سياق</span>
                      <span className="font-mono text-indigo-400">3 دقائق</span>
                    </div>
                    <div className="flex justify-between">
                      <span>• استماع لمحادثات المطار</span>
                      <span className="font-mono text-purple-400">2 دقيقة</span>
                    </div>
                    <div className="flex justify-between">
                      <span>• قراءة نصوص وتطبيق</span>
                      <span className="font-mono text-pink-400">4 دقائق</span>
                    </div>
                  </div>
                </div>
              </div>
            )}

            {/* ===================== TAB 3: REVIEW (LEITNER BOXES) ===================== */}
            {activeNavTab === 'review' && (
              <div className="space-y-3.5 pb-2">
                <div className="flex items-center justify-between">
                  <span className="text-xs font-bold text-white">صناديق لايتنر للمراجعة المتباعدة:</span>
                  <span className="text-xs text-[#00e5b0] font-mono font-bold">Box {leitnerBox}/5</span>
                </div>

                {/* Leitner Card */}
                <div
                  onClick={() => setIsFlipped(!isFlipped)}
                  className="bg-[#141c2b] border border-[#00e5b0]/30 hover:border-[#00e5b0] rounded-3xl p-6 min-h-[220px] flex flex-col justify-between items-center text-center cursor-pointer transition shadow-xl"
                >
                  <div className="w-full flex items-center justify-between text-[10px] text-[#8b9bb4]">
                    <span className="bg-[#0b0f19] px-2 py-0.5 rounded-md border border-[#192337]">
                      {isFlipped ? 'المعنى بالعربية' : 'المصطلح بالإنجليزية'}
                    </span>
                    <button
                      onClick={(e) => {
                        e.stopPropagation();
                        speak('Boarding Pass', 'card_audio');
                      }}
                      className="p-1 text-[#00e5b0] hover:scale-110 transition"
                    >
                      <Volume2 className="w-4 h-4" />
                    </button>
                  </div>

                  {!isFlipped ? (
                    <div className="space-y-1">
                      <div className="text-2xl font-black text-white font-sans" dir="ltr">
                        Boarding Pass
                      </div>
                      <div className="text-xs text-[#8b9bb4] font-mono">/ˈbɔː.dɪŋ ˌpɑːs/</div>
                      <div className="text-[10px] text-[#00e5b0] pt-2">اضغط على البطاقة لقلبها لرؤية المعنى 🔄</div>
                    </div>
                  ) : (
                    <div className="space-y-2">
                      <div className="text-xl font-black text-[#00e5b0]">
                        بطاقة صعود الطائرة
                      </div>
                      <div className="text-xs text-slate-300 leading-relaxed font-sans" dir="ltr">
                        "Please show your boarding pass at gate 14."
                      </div>
                      <div className="text-[11px] text-[#8b9bb4]">
                        يرجى إبراز بطاقة الصعود عند البوابة 14.
                      </div>
                    </div>
                  )}

                  <div className="text-[10px] text-[#5a6b85]">
                    مجدولة للمراجعة بعد 3 أيام
                  </div>
                </div>

                {/* Pass / Fail Buttons */}
                <div className="grid grid-cols-2 gap-3 pt-1">
                  <button
                    onClick={() => {
                      setLeitnerBox(1);
                      setIsFlipped(false);
                    }}
                    className="py-2.5 rounded-xl bg-rose-500/15 border border-rose-500/30 text-rose-300 font-bold text-xs hover:bg-rose-500/25 transition cursor-pointer"
                  >
                    لم أتذكرها (العودة لـ Box 1)
                  </button>

                  <button
                    onClick={() => {
                      setLeitnerBox(Math.min(5, leitnerBox + 1));
                      setIsFlipped(false);
                    }}
                    className="py-2.5 rounded-xl bg-[#00e5b0] text-[#0b0f19] font-black text-xs hover:bg-[#00c99a] transition cursor-pointer shadow-md shadow-[#00e5b0]/20"
                  >
                    تذكرتها بنجاح (+1 Box)
                  </button>
                </div>
              </div>
            )}

            {/* ===================== TAB 4: TUTOR (OFFLINE RULE-BASED NLP) ===================== */}
            {activeNavTab === 'tutor' && (
              <div className="space-y-3 pb-2">
                {/* Scenario Selector Chips */}
                <div className="space-y-1.5">
                  <div className="flex items-center justify-between text-[11px]">
                    <span className="font-bold text-white flex items-center gap-1.5">
                      <Sparkles className="w-3.5 h-3.5 text-[#00e5b0]" />
                      <span>المساعد الذكي أوفلاين (المرحلة 11)</span>
                    </span>
                    <span className="text-[10px] text-[#00e5b0] font-mono">100% Offline</span>
                  </div>

                  <div className="flex gap-1.5 overflow-x-auto pb-1 scrollbar-none">
                    {[
                      { id: 'airport', label: 'المطار', level: 'A1-A2' },
                      { id: 'hotel', label: 'الفندق', level: 'A2-B1' },
                      { id: 'tech_review', label: 'الكود', level: 'B1-B2' },
                      { id: 'football_tactics', label: 'التكتيك', level: 'A2-B1' },
                      { id: 'general_coach', label: 'مدرب عام', level: 'All' },
                    ].map((sc) => {
                      const isAct = tutorScenarioId === sc.id;
                      return (
                        <button
                          key={sc.id}
                          onClick={() => {
                            setTutorScenarioId(sc.id);
                            setTutorTurn(0);
                            const scenObj = availableScenarios.find((s) => s.id === sc.id) || availableScenarios[0];
                            let initSugs = ['Good morning!', 'How does this work?', 'Can you help me?'];
                            if (sc.id === 'airport') {
                              initSugs = ['Here is my passport.', 'Can I get a window seat?', 'Where is gate 14?'];
                            } else if (sc.id === 'hotel') {
                              initSugs = ['I have a reservation under Tariq.', 'Is breakfast included?', 'What time is check-out?'];
                            } else if (sc.id === 'tech_review') {
                              initSugs = ['I fixed the null safety bug.', 'Did you check the PR?', 'Added unit test with 100% coverage.'];
                            } else if (sc.id === 'football_tactics') {
                              initSugs = ['Let us apply high counter-pressing.', 'We scored a screamer!', 'Keep a clean sheet.'];
                            }
                            setTutorMessages([
                              {
                                id: `mobile_${Date.now()}`,
                                sender: 'tutor',
                                textEn: scenObj.initialPromptEn,
                                textAr: scenObj.initialPromptAr,
                                suggestionsEn: initSugs,
                                encouragementAr: `بدء محاكاة سيناريو: ${scenObj.titleAr}`,
                              },
                            ]);
                          }}
                          className={`px-2.5 py-1 rounded-xl text-[10px] whitespace-nowrap transition cursor-pointer border ${
                            isAct
                              ? 'bg-[#00e5b0] text-[#0b0f19] font-bold border-[#00e5b0]'
                              : 'bg-[#141c2b] text-[#8b9bb4] hover:text-white border-[#1e2a3f]'
                          }`}
                        >
                          {sc.label}
                        </button>
                      );
                    })}
                  </div>
                </div>

                {/* Mobile Chat Thread */}
                <div className="space-y-2.5 max-h-[290px] overflow-y-auto pr-0.5">
                  {tutorMessages.map((msg) => {
                    const isTutor = msg.sender === 'tutor';
                    return (
                      <div
                        key={msg.id}
                        className={`space-y-1 ${isTutor ? 'mr-3' : 'ml-3'}`}
                      >
                        <div
                          className={`p-3 rounded-2xl text-xs space-y-1.5 transition ${
                            isTutor
                              ? 'bg-[#141c2b] border border-[#1f2b42] text-white'
                              : 'bg-[#00e5b0]/15 border border-[#00e5b0]/30 text-white'
                          }`}
                        >
                          <div className="flex items-center justify-between text-[10px]">
                            <span className={`font-bold ${isTutor ? 'text-[#00e5b0]' : 'text-slate-300'}`}>
                              {isTutor ? 'المساعد الذكي:' : 'أنت:'}
                            </span>
                            <button
                              onClick={() => speak(msg.textEn, msg.id)}
                              className="p-1 text-[#00e5b0] hover:scale-110 transition"
                            >
                              <Volume2 className="w-3.5 h-3.5" />
                            </button>
                          </div>

                          <div className="font-sans text-left text-xs leading-relaxed" dir="ltr">
                            {msg.textEn}
                          </div>

                          {msg.textAr && (
                            <div className="text-[10px] text-[#8b9bb4] pt-1 border-t border-[#1e2a3f]">
                              {msg.textAr}
                            </div>
                          )}

                          {/* Live Grammar Error Detected */}
                          {msg.grammarCorrection && (
                            <div className="p-2 rounded-xl bg-amber-500/15 border border-amber-500/30 text-[10px] text-amber-200 space-y-1">
                              <div className="flex items-center gap-1 font-bold text-amber-300">
                                <AlertCircle className="w-3 h-3 text-amber-400" />
                                <span>تصحيح نحوي فوري:</span>
                              </div>
                              <div className="line-through text-slate-400 font-sans" dir="ltr">
                                {msg.grammarCorrection.originalInput}
                              </div>
                              <div className="font-bold text-emerald-400 font-sans" dir="ltr">
                                ✓ {msg.grammarCorrection.correctedSentenceEn}
                              </div>
                              <div className="text-[9px] text-amber-100">
                                {msg.grammarCorrection.explanationAr}
                              </div>
                            </div>
                          )}
                        </div>

                        {/* Quick suggested chips */}
                        {isTutor && msg.suggestionsEn && msg.suggestionsEn.length > 0 && (
                          <div className="flex flex-wrap gap-1 pt-0.5">
                            {msg.suggestionsEn.map((sug, idx) => (
                              <button
                                key={idx}
                                onClick={() => {
                                  const usr: MobileTutorMsg = {
                                    id: `usr_${Date.now()}`,
                                    sender: 'user',
                                    textEn: sug,
                                  };
                                  const nlp = OfflineNlpEngine.processUserInput(sug, tutorScenarioId, tutorTurn + 1);
                                  const tut: MobileTutorMsg = {
                                    id: `tut_${Date.now() + 1}`,
                                    sender: 'tutor',
                                    textEn: nlp.responseTextEn,
                                    textAr: nlp.responseTextAr,
                                    grammarCorrection: nlp.grammarCorrection,
                                    suggestionsEn: nlp.quickSuggestionsEn,
                                    encouragementAr: nlp.encouragementAr,
                                  };
                                  setTutorMessages((prev) => [...prev, usr, tut]);
                                  setTutorTurn((prev) => prev + 1);
                                }}
                                className="text-[10px] font-sans px-2 py-0.5 rounded-lg bg-[#141c2b] border border-[#1e2a3f] text-slate-300 hover:text-white cursor-pointer"
                                dir="ltr"
                              >
                                "{sug}"
                              </button>
                            ))}
                          </div>
                        )}
                      </div>
                    );
                  })}
                </div>

                {/* Mobile Text Input inside Phone Chassis */}
                <form
                  onSubmit={(e) => {
                    e.preventDefault();
                    if (!tutorInput.trim()) return;
                    const text = tutorInput.trim();
                    const usr: MobileTutorMsg = {
                      id: `usr_${Date.now()}`,
                      sender: 'user',
                      textEn: text,
                    };
                    const nlp = OfflineNlpEngine.processUserInput(text, tutorScenarioId, tutorTurn + 1);
                    const tut: MobileTutorMsg = {
                      id: `tut_${Date.now() + 1}`,
                      sender: 'tutor',
                      textEn: nlp.responseTextEn,
                      textAr: nlp.responseTextAr,
                      grammarCorrection: nlp.grammarCorrection,
                      suggestionsEn: nlp.quickSuggestionsEn,
                      encouragementAr: nlp.encouragementAr,
                    };
                    setTutorMessages((prev) => [...prev, usr, tut]);
                    setTutorTurn((prev) => prev + 1);
                    setTutorInput('');
                  }}
                  className="flex items-center gap-1.5 pt-1"
                >
                  <input
                    type="text"
                    value={tutorInput}
                    onChange={(e) => setTutorInput(e.target.value)}
                    placeholder="اكتب ردك بالإنجليزية (أو جرب: I have 25 years)..."
                    className="flex-1 bg-[#141c2b] border border-[#1e2a3f] rounded-xl px-3 py-2 text-[11px] text-white placeholder-[#5a6b85] focus:outline-none focus:border-[#00e5b0] font-sans text-left"
                    dir="ltr"
                  />
                  <button
                    type="submit"
                    disabled={!tutorInput.trim()}
                    className="p-2 bg-[#00e5b0] disabled:bg-[#192337] text-[#0b0f19] disabled:text-[#5a6b85] rounded-xl font-bold cursor-pointer shrink-0 transition"
                  >
                    <Send className="w-3.5 h-3.5 rotate-180" />
                  </button>
                </form>
              </div>
            )}

            {/* ===================== TAB 5: STATS ===================== */}
            {activeNavTab === 'stats' && (
              <div className="space-y-3 pb-2">
                <div className="bg-[#141c2b] border border-[#1e2a3f] rounded-2xl p-3.5 space-y-2.5">
                  <span className="text-xs font-bold text-white">المهارات الست المنفصلة (CEFR):</span>
                  <div className="space-y-2 text-xs">
                    {[
                      { name: 'المفردات (Vocabulary)', score: 78, color: 'bg-emerald-400' },
                      { name: 'القواعد (Grammar)', score: 65, color: 'bg-cyan-400' },
                      { name: 'الاستماع (Listening)', score: 72, color: 'bg-purple-400' },
                      { name: 'القراءة (Reading)', score: 80, color: 'bg-pink-400' },
                      { name: 'الكتابة (Writing)', score: 'غير مقاس أوفلاين', color: 'bg-slate-600' },
                      { name: 'التحدث (Speaking)', score: 'غير مقاس أوفلاين', color: 'bg-slate-600' },
                    ].map((skill, i) => (
                      <div key={i} className="space-y-0.5">
                        <div className="flex justify-between text-[11px]">
                          <span className="text-[#8b9bb4]">{skill.name}</span>
                          <span className="font-mono text-white font-bold">{skill.score}{typeof skill.score === 'number' ? '%' : ''}</span>
                        </div>
                        {typeof skill.score === 'number' && (
                          <div className="w-full bg-[#0b0f19] h-1.5 rounded-full overflow-hidden">
                            <div className={`${skill.color} h-full rounded-full`} style={{ width: `${skill.score}%` }}></div>
                          </div>
                        )}
                      </div>
                    ))}
                  </div>
                </div>
              </div>
            )}
          </div>

          {/* 4. Android Bottom Navigation Bar (5 Primary Learning Tabs) */}
          <div className="h-16 px-2 bg-[#0b0f19] border-t border-[#141c2b] flex items-center justify-around shrink-0 z-40">
            {[
              { id: 'plan', label: 'الخطة', icon: Calendar },
              { id: 'lessons', label: 'الدروس', icon: BookOpen },
              { id: 'review', label: 'المراجعة', icon: RotateCcw },
              { id: 'tutor', label: 'المساعد', icon: MessageSquare },
              { id: 'stats', label: 'الإحصائيات', icon: TrendingUp },
            ].map((tab) => {
              const Icon = tab.icon;
              const isActive = activeNavTab === tab.id;
              return (
                <button
                  key={tab.id}
                  onClick={() => setActiveNavTab(tab.id as any)}
                  className={`flex flex-col items-center justify-center gap-0.5 w-14 py-1 rounded-xl transition cursor-pointer ${
                    isActive
                      ? 'text-[#00e5b0]'
                      : 'text-[#5a6b85] hover:text-[#8b9bb4]'
                  }`}
                >
                  <Icon className={`w-5 h-5 ${isActive ? 'text-[#00e5b0]' : 'text-[#5a6b85]'}`} />
                  <span className={`text-[10px] ${isActive ? 'font-black text-[#00e5b0]' : 'font-medium'}`}>
                    {tab.label}
                  </span>
                  {isActive && <div className="w-1 h-1 rounded-full bg-[#00e5b0] mt-0.5"></div>}
                </button>
              );
            })}
          </div>

          {/* 5. Android Gesture Navigation Pill */}
          <div className="h-4 w-full flex items-center justify-center bg-[#0b0f19] pb-1">
            <div className="w-32 h-1 bg-slate-600 rounded-full"></div>
          </div>
        </div>

        {/* Slide-in Mobile Drawer (Menu) */}
        {showDrawer && (
          <div className="absolute inset-0 bg-black/80 z-50 rounded-[42px] p-6 flex flex-col justify-between text-right animate-in fade-in">
            <div className="space-y-4">
              <div className="flex items-center justify-between border-b border-[#1e2a3f] pb-3">
                <span className="text-sm font-bold text-white">إعدادات التطبيق المحلية</span>
                <button
                  onClick={() => setShowDrawer(false)}
                  className="p-1.5 text-[#8b9bb4] hover:text-white rounded-xl bg-[#141c2b] cursor-pointer"
                >
                  <X className="w-4 h-4" />
                </button>
              </div>

              <div className="space-y-2 text-xs">
                <div className="p-3 rounded-xl bg-[#141c2b] text-white">
                  <div className="font-bold text-[#00e5b0]">المطور:</div>
                  <div className="text-[11px] text-slate-300 font-mono mt-0.5">mouh ait mbark</div>
                </div>

                <div className="p-3 rounded-xl bg-[#141c2b] text-white">
                  <div className="font-bold">التطبيق:</div>
                  <div className="text-[11px] text-[#8b9bb4] mt-0.5">English Journey 60 • تعلم الإنجليزية بالهوايات</div>
                </div>
              </div>
            </div>

            <button
              onClick={() => setShowDrawer(false)}
              className="w-full py-2.5 rounded-xl bg-[#00e5b0] text-[#0b0f19] font-black text-xs cursor-pointer"
            >
              إغلاق القائمة
            </button>
          </div>
        )}
      </div>

      {/* Signature & Note below mobile chassis */}
      <div className="text-center text-xs text-[#5a6b85] space-y-1">
        <div>
          تطبيق English Journey 60 • مصمم ومطور بالكامل بواسطة{' '}
          <strong className="text-[#00e5b0]">mouh ait mbark</strong>
        </div>
        <div>
          جميع الدروس، المحادثات، ونطق الكلمات الصوتي تعمل محلياً على هاتف الأندرويد دون الحاجة للإنترنت
        </div>
      </div>
    </div>
  );
}
