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
  User,
  Compass,
  ArrowRight,
  Send,
  AlertCircle,
  Settings,
  ShieldCheck,
  CheckSquare,
  Briefcase,
  GraduationCap,
  Film,
  FileText,
  Utensils,
  Gamepad2,
  Dumbbell,
  Mic,
  MicOff,
  Bot,
  PhoneCall,
  Phone
} from 'lucide-react';
import { travelLessons } from '../data/travelCurriculumData';
import { techLessons } from '../data/techCurriculumData';
import { footballLessons } from '../data/footballCurriculumData';
import {
  cookingLessons,
  cinemaLessons,
  gamingLessons,
  businessLessons,
  fitnessLessons,
} from '../data/allHobbiesCurriculumData';
import { OfflineNlpEngine, availableScenarios, GrammarCorrection } from '../data/offlineNlpEngine';

// All 16 screens required by the project brief
export type ScreenId =
  | 'welcome'
  | 'duration'
  | 'daily_time'
  | 'goal'
  | 'hobbies'
  | 'placement'
  | 'quiz_result'
  | 'plan'
  | 'lessons'
  | 'mastery_quiz'
  | 'review'
  | 'listening'
  | 'tutor'
  | 'report'
  | 'stats'
  | 'settings';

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
  // Screen Router State (Supports ALL 16 Screens)
  const [activeScreen, setActiveScreen] = useState<ScreenId>('lessons');

  // Bottom Navigation tab mapping
  const [activeNavTab, setActiveNavTab] = useState<'plan' | 'lessons' | 'review' | 'tutor' | 'stats'>('lessons');

  // User Onboarding Preferences State
  const [selectedDuration, setSelectedDuration] = useState<number>(60);
  const [selectedDailyTime, setSelectedDailyTime] = useState<number>(15);
  const [selectedGoal, setSelectedGoal] = useState<string>('travel');
  const [customGoal, setCustomGoal] = useState<string>('');
  const [activeHobby, setActiveHobby] = useState<
    'travel' | 'tech' | 'football' | 'cooking' | 'cinema' | 'gaming' | 'business' | 'fitness' | 'custom'
  >('travel');
  const [customHobby, setCustomHobby] = useState<string>('');
  const [selectedLevel, setSelectedLevel] = useState<'A1' | 'A2' | 'B1' | 'B2'>('A1');
  const [lessonSubTab, setLessonSubTab] = useState<'vocab' | 'phrases' | 'dialogue'>('vocab');

  // Flashcards (Leitner) review state
  const [leitnerBox, setLeitnerBox] = useState<number>(2);
  const [isFlipped, setIsFlipped] = useState<boolean>(false);
  const [emptyStateVariant, setEmptyStateVariant] = useState<'pitch' | 'cards'>('pitch');
  const [emptyStateTextVariant, setEmptyStateTextVariant] = useState<'matches' | 'reviews'>('matches');

  // Placement Test State (Screen 6)
  const [placementIdx, setPlacementIdx] = useState<number>(0);
  const [placementAnswers, setPlacementAnswers] = useState<Record<number, number>>({});
  const [isPlacementDone, setIsPlacementDone] = useState<boolean>(false);

  // Lesson Mastery Quiz State (Screen 10)
  const [masteryQIdx, setMasteryQIdx] = useState<number>(0);
  const [selectedMasteryOption, setSelectedMasteryOption] = useState<number | null>(null);
  const [isMasterySubmitted, setIsMasterySubmitted] = useState<boolean>(false);
  const [masteryScore, setMasteryScore] = useState<number>(0);

  // Listening Screen State (Screen 12)
  const [listeningSpeed, setListeningSpeed] = useState<number>(1.0);
  const [isListeningPlaying, setIsListeningPlaying] = useState<boolean>(false);
  const [activeListeningSample, setActiveListeningSample] = useState<number>(0);

  // Audio speech synthesis
  const [speakingId, setSpeakingId] = useState<string | null>(null);

  // Mobile Tutor State (Screen 13 - Offline Rule-based NLP + Voice Mic)
  const [tutorScenarioId, setTutorScenarioId] = useState<string>('airport');
  const [tutorInput, setTutorInput] = useState<string>('');
  const [tutorTurn, setTutorTurn] = useState<number>(0);
  const [isPhoneRecording, setIsPhoneRecording] = useState<boolean>(false);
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

  // Settings & Info modal matching Image 2
  const [showDrawer, setShowDrawer] = useState<boolean>(false);
  const [isRefreshing, setIsRefreshing] = useState<boolean>(false);
  const [modalVariant, setModalVariant] = useState<'beout' | 'educational'>('beout');

  // Placement test questions sample
  const placementQuestions = [
    {
      qEn: "At the airport counter: 'Excuse me, could you please show me your ________ and boarding pass?'",
      qAr: "في كاونتر المطار: معذرة، هل يمكن أن تريني جواز سفرك وبطاقة الصعود؟",
      skill: "المفردات (Vocabulary)",
      options: ["passport", "receipt", "remote", "blanket"],
      correct: 0,
      exp: "الكلمة المناسبة لسياق المطار ومكتب الصعود للطائرة هي passport (جواز السفر)."
    },
    {
      qEn: "After the football match: 'Our team worked hard and managed to ________ the opening goal.'",
      qAr: "بعد مباراة كرة القدم: اجتهد فريقنا واستطاع تسجيل الهدف الأول.",
      skill: "المفردات (Vocabulary)",
      options: ["score", "borrow", "download", "repair"],
      correct: 0,
      exp: "في سياق الرياضة نستخدم score goal (يسجل هدفاً)."
    },
    {
      qEn: "She ________ to London every summer for work conferences.",
      qAr: "هي تسافر إلى لندن كل صيف لحضور مؤتمرات العمل.",
      skill: "القواعد (Grammar)",
      options: ["travels", "travel", "travelling", "traveled"],
      correct: 0,
      exp: "مع الفاعل المفرد الغائب (She) في المضارع البسيط نستخدم travels."
    },
    {
      qEn: "If I ________ enough time tonight, I will review all the flashcards in Box 2.",
      qAr: "إذا كان لدي وقت كاف الليلة، سأراجع جميع البطاقات في الصندوق 2.",
      skill: "القواعد (Grammar)",
      options: ["have", "had", "will have", "having"],
      correct: 0,
      exp: "في الجمل الشرطية من النوع الأول First Conditional، نستخدم مضارع بسيط بعد if."
    },
    {
      qEn: "Which of the following phrases is the most polite way to make a request?",
      qAr: "أي من العبارات التالية هي الطريقة الأكثر أدباً لتقديم طلب؟",
      skill: "الاستعمال (Usage)",
      options: ["Could you please direct me to the gate?", "Give me the directions now.", "I want the gate.", "Where gate?"],
      correct: 0,
      exp: "استخدام Could you please هو الأسلوب الأكثر تهذيباً في السياق الرسمي."
    }
  ];

  // Speak text offline using Web Speech API
  const speak = (text: string, id: string) => {
    if ('speechSynthesis' in window) {
      window.speechSynthesis.cancel();
      const u = new SpeechSynthesisUtterance(text);
      u.lang = 'en-US';
      u.rate = listeningSpeed || 0.9;
      setSpeakingId(id);
      u.onend = () => setSpeakingId(null);
      u.onerror = () => setSpeakingId(null);
      window.speechSynthesis.speak(u);
    }
  };

  // Get active lesson based on hobby and level
  const getCurrentLesson = () => {
    switch (activeHobby) {
      case 'tech':
        return techLessons.find((l) => l.cefrLevel === selectedLevel) || techLessons[0];
      case 'football':
        return footballLessons.find((l) => l.cefrLevel === selectedLevel) || footballLessons[0];
      case 'cooking':
        return cookingLessons.find((l) => l.cefrLevel === selectedLevel) || cookingLessons[0];
      case 'cinema':
        return cinemaLessons.find((l) => l.cefrLevel === selectedLevel) || cinemaLessons[0];
      case 'gaming':
        return gamingLessons.find((l) => l.cefrLevel === selectedLevel) || gamingLessons[0];
      case 'business':
        return businessLessons.find((l) => l.cefrLevel === selectedLevel) || businessLessons[0];
      case 'fitness':
        return fitnessLessons.find((l) => l.cefrLevel === selectedLevel) || fitnessLessons[0];
      case 'custom':
      case 'travel':
      default:
        return travelLessons.find((l) => l.cefrLevel === selectedLevel) || travelLessons[0];
    }
  };

  const currentLesson = getCurrentLesson();

  // Screen Names & Meta for the Quick Switcher
  const allScreens: { id: ScreenId; label: string; badge: string }[] = [
    { id: 'welcome', label: '1. شاشة الترحيب (Welcome)', badge: 'Onboarding' },
    { id: 'duration', label: '2. اختيار المدة (14-90 يوم)', badge: 'Onboarding' },
    { id: 'daily_time', label: '3. وقت الدراسة (5-60 دقيقة)', badge: 'Onboarding' },
    { id: 'goal', label: '4. اختيار الهدف (Goal)', badge: 'Onboarding' },
    { id: 'hobbies', label: '5. اختيار الهوايات (Hobbies)', badge: 'Onboarding' },
    { id: 'placement', label: '6. اختبار المستوى (Placement)', badge: 'Test' },
    { id: 'quiz_result', label: '7. نتيجة الاختبار (Results)', badge: 'CEFR' },
    { id: 'plan', label: '8. لوحة الخطة (Plan Dashboard)', badge: 'Core' },
    { id: 'lessons', label: '9. شاشة الدرس (Lesson)', badge: 'Core' },
    { id: 'mastery_quiz', label: '10. اختبار إتقان الدرس (Mastery)', badge: 'Quiz' },
    { id: 'review', label: '11. مراجعة الكلمات المتباعدة (لايتنر)', badge: 'BeOut Pitch' },
    { id: 'listening', label: '12. الاستماع والنطق (Audio)', badge: 'Speech' },
    { id: 'tutor', label: '13. المعلم الذكي أوفلاين (AI Tutor)', badge: 'NLP' },
    { id: 'report', label: '14. تقرير ما بعد الجلسة (Report)', badge: 'Progress' },
    { id: 'stats', label: '15. الإحصائيات والمهارات (Stats)', badge: 'CEFR 6' },
    { id: 'settings', label: '16. الإعدادات والخصوصية (Settings)', badge: 'BeOut Modal' },
  ];

  const navigateTo = (s: ScreenId) => {
    setActiveScreen(s);
    if (['plan', 'lessons', 'review', 'tutor', 'stats'].includes(s)) {
      setActiveNavTab(s as any);
    }
  };

  return (
    <div className="flex flex-col items-center justify-center space-y-6 py-2 font-['Cairo',sans-serif]" dir="rtl">
      {/* Top Mobile Bar Controller with 16 Screens Selector */}
      <div className="w-full max-w-4xl bg-[#0b0f19] border border-[#192337] rounded-3xl p-4 sm:p-5 flex flex-col gap-4 shadow-xl">
        <div className="flex flex-col sm:flex-row sm:items-center justify-between gap-3">
          <div className="space-y-1">
            <div className="flex items-center gap-2">
              <span className="w-2.5 h-2.5 rounded-full bg-[#00e5b0] animate-pulse"></span>
              <span className="text-xs font-bold text-[#00e5b0] uppercase tracking-wider">
                معاينة أندرويد الحقيقية • تصميم BeOut الداكن والفيروزي المعتمد
              </span>
            </div>
            <h3 className="text-lg sm:text-xl font-black text-white flex items-center gap-2">
              <span>English Journey 60</span>
              <span className="text-xs text-[#00e5b0] font-mono bg-[#141c2b] px-2.5 py-0.5 rounded-lg border border-[#222d42]">
                by mouh ait mbark
              </span>
            </h3>
            <p className="text-xs text-[#8b9bb4]">
              ألوان BeOut الداكنة (#0B0F19)، الفيروزي (#00E5B0 / #15E5B4)، خط Cairo وRoboto، و16 شاشة متكاملة
            </p>
          </div>

          {/* Quick Triggers for Screenshots */}
          <div className="flex flex-wrap items-center gap-2">
            <button
              onClick={() => {
                setShowDrawer(true);
                setModalVariant('beout');
              }}
              className="flex items-center gap-1.5 px-3 py-1.5 rounded-xl text-xs font-black bg-[#15E5B4] text-[#090D16] hover:bg-[#00C799] transition shadow-md shadow-[#15E5B4]/20 cursor-pointer"
            >
              <Sparkles className="w-3.5 h-3.5" />
              <span>نافذة كلمة السر (الصورة 2)</span>
            </button>

            <button
              onClick={() => {
                setActiveScreen('review');
                setActiveNavTab('review');
                setEmptyStateVariant('pitch');
              }}
              className="flex items-center gap-1.5 px-3 py-1.5 rounded-xl text-xs font-bold bg-[#142436] text-[#00E5B0] border border-[#00E5B0]/40 hover:bg-[#00E5B0]/20 transition cursor-pointer"
            >
              <Trophy className="w-3.5 h-3.5" />
              <span>الملعب 3D الآيزومتري (الصورة 1)</span>
            </button>
          </div>
        </div>

        {/* 16 Screens Selector Dropdown & Quick Ribbon */}
        <div className="pt-2 border-t border-[#192337] flex flex-col sm:flex-row sm:items-center justify-between gap-3">
          <div className="flex items-center gap-2">
            <span className="text-xs font-bold text-white whitespace-nowrap">انتقل مباشرة لأي شاشة:</span>
            <select
              value={activeScreen}
              onChange={(e) => navigateTo(e.target.value as ScreenId)}
              className="bg-[#141c2b] border border-[#00e5b0]/50 text-[#00e5b0] text-xs font-bold rounded-xl px-3 py-2 cursor-pointer focus:outline-none"
            >
              {allScreens.map((sc) => (
                <option key={sc.id} value={sc.id} className="bg-[#0b0f19] text-white">
                  {sc.label}
                </option>
              ))}
            </select>
          </div>

          {/* Hobby Context Pill Switcher */}
          <div className="flex items-center gap-1.5 bg-[#141c2b] p-1 rounded-2xl border border-[#222d42] shrink-0">
            <span className="text-[10px] text-[#8b9bb4] px-1 font-bold">الهواية:</span>
            <button
              onClick={() => setActiveHobby('travel')}
              className={`flex items-center gap-1 px-2 py-1 rounded-xl text-xs font-bold transition-all cursor-pointer ${
                activeHobby === 'travel'
                  ? 'bg-[#00e5b0] text-[#0b0f19] shadow-sm font-black'
                  : 'text-[#8b9bb4] hover:text-white'
              }`}
            >
              <Plane className="w-3 h-3" />
              <span>سفر</span>
            </button>
            <button
              onClick={() => setActiveHobby('tech')}
              className={`flex items-center gap-1 px-2 py-1 rounded-xl text-xs font-bold transition-all cursor-pointer ${
                activeHobby === 'tech'
                  ? 'bg-[#00e5b0] text-[#0b0f19] shadow-sm font-black'
                  : 'text-[#8b9bb4] hover:text-white'
              }`}
            >
              <Cpu className="w-3 h-3" />
              <span>تقنية</span>
            </button>
            <button
              onClick={() => setActiveHobby('football')}
              className={`flex items-center gap-1 px-2 py-1 rounded-xl text-xs font-bold transition-all cursor-pointer ${
                activeHobby === 'football'
                  ? 'bg-[#00e5b0] text-[#0b0f19] shadow-sm font-black'
                  : 'text-[#8b9bb4] hover:text-white'
              }`}
            >
              <Trophy className="w-3 h-3" />
              <span>كرة قدم</span>
            </button>
          </div>
        </div>
      </div>

      {/* Realistic Android Phone Device Shell matching BeOut Design */}
      <div className="relative w-[370px] sm:w-[395px] h-[790px] bg-[#05070d] rounded-[52px] p-3 shadow-2xl border-[6px] border-[#1e2a3f] flex flex-col justify-between overflow-hidden relative">
        {/* Android Punch Hole Camera */}
        <div className="absolute top-5 left-1/2 -translate-x-1/2 w-4 h-4 bg-black rounded-full z-50 border border-slate-800 flex items-center justify-center">
          <div className="w-1.5 h-1.5 bg-[#0e1626] rounded-full"></div>
        </div>

        {/* Screen Display Container */}
        <div className="relative w-full h-full bg-[#12141F] rounded-[42px] flex flex-col overflow-hidden text-right select-none">
          {/* 1. Android System Status Bar (#12141F) */}
          <div className="h-7 w-full px-7 flex items-center justify-between text-[11px] text-[#9AA0B4] pt-1 z-40 bg-[#12141F]">
            <span className="font-bold text-[#FFFFFF] font-poppins tracking-tight">08:13</span>
            <div className="flex items-center gap-2">
              <span className="text-[10px] font-bold text-[#00E0B0] font-poppins">5G</span>
              <div className="w-5 h-2.5 rounded-sm border border-[#9AA0B4] flex items-center p-0.5">
                <div className="w-full h-full bg-[#00E0B0] rounded-[1px]"></div>
              </div>
            </div>
          </div>

          {/* 2. Mobile App Top Bar - Exact Strict Design System Match */}
          <div className="h-[56px] px-3 flex items-center justify-between bg-[#12141F] shrink-0 z-40 select-none">
            {/* Custom 3-bar green rounded hamburger menu (Start) with >=48dp touch target */}
            <button
              onClick={() => {
                setShowDrawer(true);
                setModalVariant('beout');
              }}
              className="min-w-[48px] min-h-[48px] p-2 hover:bg-[#1B1E2E] rounded-[16px] transition cursor-pointer flex flex-col gap-1 items-start justify-center"
              title="القائمة والنافذة المنبثقة"
            >
              <span className="w-5 h-[3px] bg-[#00E0B0] rounded-full"></span>
              <span className="w-3.5 h-[3px] bg-[#00E0B0] rounded-full"></span>
              <span className="w-5 h-[3px] bg-[#00E0B0] rounded-full"></span>
            </button>

            {/* Central Mobile Title with Logo (Center) */}
            <div className="flex flex-col items-center">
              <div className="flex items-center gap-1 font-poppins">
                <span className="text-[18px] font-bold text-[#00E0B0] tracking-tight">English</span>
                <span className="text-[18px] font-bold text-[#FFFFFF] tracking-tight flex items-center">
                  <span>J</span>
                  <span className="relative flex items-center justify-center">
                    <span>o</span>
                    <span className="w-1.5 h-1.5 bg-[#00E0B0] rounded-full absolute -top-0.5"></span>
                  </span>
                  <span>urney 60</span>
                </span>
                <span className="w-1.5 h-1.5 rounded-full bg-[#00E0B0]"></span>
              </div>
              <span className="text-[11px] font-bold text-[#00E0B0] tracking-wider -mt-0.5 font-tajawal">
                by mouh ait mbark
              </span>
            </div>

            {/* End Icons: Live Voice AI Call + White Refresh Icon (End) with >=48dp touch target */}
            <div className="flex items-center gap-1">
              <button
                onClick={() => navigateTo('tutor')}
                className="min-h-[48px] px-2.5 py-1 rounded-[20px] bg-[#00E0B0]/20 text-[#00E0B0] hover:bg-[#00E0B0] hover:text-[#12141F] transition cursor-pointer flex items-center gap-1 text-[12px] font-bold"
                title="مكالمة صوتية مباشرة مع المعلم الذكي"
              >
                <PhoneCall className="w-4 h-4" />
                <span className="font-tajawal">اتصال AI</span>
              </button>

              {/* Circular refresh button in pure white #FFFFFF matching specification */}
              <button
                onClick={() => {
                  setIsRefreshing(true);
                  setTimeout(() => setIsRefreshing(false), 600);
                }}
                className="min-w-[48px] min-h-[48px] p-2 text-[#FFFFFF] hover:text-[#00E0B0] hover:bg-[#1B1E2E] rounded-[16px] transition cursor-pointer flex items-center justify-center"
                title="تحديث البيانات المحلية"
              >
                <RotateCw className={`w-[24px] h-[24px] text-[#FFFFFF] ${isRefreshing ? 'animate-spin text-[#00E0B0]' : ''}`} />
              </button>
            </div>
          </div>

          {/* 3. Mobile Dynamic Body Content - Supports ALL 16 Screens */}
          <div className="flex-1 overflow-y-auto px-3.5 py-3 space-y-3.5 scrollbar-none">
            {/* ===================== SCREEN 1: WELCOME SCREEN ===================== */}
            {activeScreen === 'welcome' && (
              <div className="space-y-4 text-center py-4">
                <div className="w-24 h-24 mx-auto rounded-full bg-[#141c2b] border-2 border-[#00e5b0]/40 flex items-center justify-center shadow-lg shadow-[#00e5b0]/20">
                  <Compass className="w-12 h-12 text-[#00e5b0]" />
                </div>
                <div className="space-y-1.5">
                  <h3 className="text-xl font-black text-white font-['Cairo']">
                    تعلم الإنجليزية دون إنترنت
                  </h3>
                  <div className="text-xs text-[#00e5b0] font-mono" dir="ltr">
                    100% Offline • Free Forever • No Sign-in
                  </div>
                  <p className="text-xs text-[#8b9bb4] leading-relaxed px-4 pt-1">
                    رحلة تعليمية مخصصة تمتد من 14 إلى 90 يوماً تركز على اهتماماتك الشخصية وتوقعات واقعية لمستواك في CEFR دون وعود مضللة.
                  </p>
                </div>

                <div className="bg-[#141c2b] border border-[#1e2a3f] rounded-2xl p-3.5 space-y-2 text-right text-xs">
                  <div className="flex items-center gap-2 text-white font-bold">
                    <ShieldCheck className="w-4 h-4 text-[#00e5b0]" />
                    <span>الخصوصية والأمان المحلي:</span>
                  </div>
                  <div className="text-[11px] text-[#8b9bb4] space-y-1">
                    <div>• لا نطلب تسجيل دخول أو رقم هاتف إطلاقاً.</div>
                    <div>• جميع المفردات والدروس والصوتيات تعمل أوفلاين.</div>
                    <div>• بياناتك وتقدمك مخزنة محلياً في جهازك.</div>
                  </div>
                </div>

                <button
                  onClick={() => navigateTo('duration')}
                  className="w-full py-3.5 rounded-2xl bg-[#15E5B4] text-[#090D16] font-black text-sm hover:bg-[#00C799] transition shadow-lg shadow-[#15E5B4]/25 cursor-pointer"
                >
                  ابدأ تخصيص خطتك
                </button>
              </div>
            )}

            {/* ===================== SCREEN 2: DURATION SELECTION ===================== */}
            {activeScreen === 'duration' && (
              <div className="space-y-3.5 py-1">
                <div className="space-y-1 text-center">
                  <span className="text-[10px] font-mono text-[#00e5b0] font-bold">الخطوة 1 من 5</span>
                  <h3 className="text-base font-black text-white">كم يوماً تريد أن تكون رحلتك؟</h3>
                  <p className="text-xs text-[#8b9bb4]">اختر المدة الزمنية الأنسب لجدولك اليومي</p>
                </div>

                <div className="grid grid-cols-2 gap-2.5">
                  {[
                    { days: 14, label: '14 يوماً', sub: 'معسكر مكثف وسريع', desc: 'مناسب للسفر القريب أو المراجعة' },
                    { days: 30, label: '30 يوماً', sub: 'شهر تأسيسي متزن', desc: 'بناء عادة يومية متينة' },
                    { days: 60, label: '60 يوماً', sub: 'الرحلة الأساسية الموصى بها', desc: 'أفضل توازن وتثبيت لغوي' },
                    { days: 90, label: '90 يوماً', sub: 'برنامج معمق وشامل', desc: 'انتقال تدريجي راسخ بين المستويات' },
                  ].map((d) => {
                    const isSel = selectedDuration === d.days;
                    return (
                      <button
                        key={d.days}
                        onClick={() => setSelectedDuration(d.days)}
                        className={`p-3.5 rounded-2xl border text-right transition cursor-pointer flex flex-col justify-between ${
                          isSel
                            ? 'bg-[#142436] border-[#00e5b0] shadow-md shadow-[#00e5b0]/20'
                            : 'bg-[#141c2b] border-[#1e2a3f] text-[#8b9bb4] hover:text-white'
                        }`}
                      >
                        <div className="flex items-center justify-between">
                          <span className={`text-base font-black ${isSel ? 'text-[#00e5b0]' : 'text-white'}`}>{d.label}</span>
                          {isSel && <CheckCircle2 className="w-4 h-4 text-[#00e5b0]" />}
                        </div>
                        <div className="text-[11px] font-bold text-white mt-1">{d.sub}</div>
                        <div className="text-[9px] text-[#8b9bb4] mt-1">{d.desc}</div>
                      </button>
                    );
                  })}
                </div>

                <div className="pt-2">
                  <button
                    onClick={() => navigateTo('daily_time')}
                    className="w-full py-3 rounded-2xl bg-[#15E5B4] text-[#090D16] font-black text-xs hover:bg-[#00C799] transition cursor-pointer"
                  >
                    التالي: اختيار الوقت اليومي
                  </button>
                </div>
              </div>
            )}

            {/* ===================== SCREEN 3: DAILY TIME SELECTION ===================== */}
            {activeScreen === 'daily_time' && (
              <div className="space-y-3.5 py-1">
                <div className="space-y-1 text-center">
                  <span className="text-[10px] font-mono text-[#00e5b0] font-bold">الخطوة 2 من 5</span>
                  <h3 className="text-base font-black text-white">كم دقيقة تستطيع تخصيصها يومياً؟</h3>
                  <p className="text-xs text-[#8b9bb4]">الالتزام اليومي القصير أفضل بكثير من الجلسات المتقطعة الطويلة</p>
                </div>

                <div className="grid grid-cols-2 gap-2">
                  {[5, 10, 15, 20, 30, 45, 60].map((mins) => {
                    const isSel = selectedDailyTime === mins;
                    return (
                      <button
                        key={mins}
                        onClick={() => setSelectedDailyTime(mins)}
                        className={`p-3 rounded-2xl border text-right transition cursor-pointer flex items-center justify-between ${
                          isSel
                            ? 'bg-[#142436] border-[#00e5b0] shadow-sm'
                            : 'bg-[#141c2b] border-[#1e2a3f] text-[#8b9bb4]'
                        }`}
                      >
                        <div>
                          <div className={`text-sm font-black ${isSel ? 'text-[#00e5b0]' : 'text-white'}`}>
                            {mins} دقيقة
                          </div>
                          <div className="text-[10px] text-[#8b9bb4]">
                            {mins === 5 ? 'خفيف وسريع' : mins === 15 ? 'المعدل الذهبي 🎯' : mins === 60 ? 'مكثف جداً' : 'متوازن'}
                          </div>
                        </div>
                        {isSel && <Check className="w-4 h-4 text-[#00e5b0]" />}
                      </button>
                    );
                  })}
                </div>

                <div className="pt-2 flex gap-2">
                  <button
                    onClick={() => navigateTo('duration')}
                    className="py-3 px-4 rounded-2xl bg-[#141c2b] text-[#8b9bb4] text-xs font-bold border border-[#1e2a3f] cursor-pointer"
                  >
                    السابق
                  </button>
                  <button
                    onClick={() => navigateTo('goal')}
                    className="flex-1 py-3 rounded-2xl bg-[#15E5B4] text-[#090D16] font-black text-xs hover:bg-[#00C799] transition cursor-pointer"
                  >
                    التالي: اختيار الهدف
                  </button>
                </div>
              </div>
            )}

            {/* ===================== SCREEN 4: GOAL SELECTION ===================== */}
            {activeScreen === 'goal' && (
              <div className="space-y-3 py-1">
                <div className="space-y-1 text-center">
                  <span className="text-[10px] font-mono text-[#00e5b0] font-bold">الخطوة 3 من 5</span>
                  <h3 className="text-base font-black text-white">ما هو هدفك الأساسي من التعلم؟</h3>
                </div>

                <div className="space-y-1.5 max-h-[360px] overflow-y-auto pr-0.5">
                  {[
                    { id: 'travel', label: 'السياحة والسفر في الخارج', icon: Plane },
                    { id: 'job', label: 'الحصول على وظيفة أو ترقية عمل', icon: Briefcase },
                    { id: 'study', label: 'الدراسة الجامعية والابتعاث', icon: GraduationCap },
                    { id: 'conversation', label: 'المحادثة اليومية وتكوين صداقات', icon: MessageSquare },
                    { id: 'movies', label: 'فهم الأفلام والمسلسلات دون ترجمة', icon: Film },
                    { id: 'books', label: 'قراءة الكتب والمقالات التقنية', icon: BookOpen },
                    { id: 'custom', label: 'هدف مخصص آخر...', icon: Sparkles },
                  ].map((g) => {
                    const isSel = selectedGoal === g.id;
                    const Icon = g.icon;
                    return (
                      <button
                        key={g.id}
                        onClick={() => setSelectedGoal(g.id)}
                        className={`w-full p-2.5 rounded-xl border text-right transition cursor-pointer flex items-center justify-between ${
                          isSel ? 'bg-[#142436] border-[#00e5b0]' : 'bg-[#141c2b] border-[#1e2a3f] text-[#8b9bb4]'
                        }`}
                      >
                        <div className="flex items-center gap-2">
                          <Icon className={`w-4 h-4 ${isSel ? 'text-[#00e5b0]' : 'text-[#8b9bb4]'}`} />
                          <span className={`text-xs font-bold ${isSel ? 'text-white' : 'text-[#8b9bb4]'}`}>{g.label}</span>
                        </div>
                        {isSel && <Check className="w-3.5 h-3.5 text-[#00e5b0]" />}
                      </button>
                    );
                  })}
                </div>

                {selectedGoal === 'custom' && (
                  <input
                    type="text"
                    value={customGoal}
                    onChange={(e) => setCustomGoal(e.target.value)}
                    placeholder="اكتب هدفك المخصص هنا..."
                    className="w-full bg-[#141c2b] border border-[#00e5b0] rounded-xl px-3 py-2 text-xs text-white placeholder-[#5a6b85] focus:outline-none"
                  />
                )}

                <div className="pt-2 flex gap-2">
                  <button
                    onClick={() => navigateTo('daily_time')}
                    className="py-3 px-4 rounded-2xl bg-[#141c2b] text-[#8b9bb4] text-xs font-bold border border-[#1e2a3f] cursor-pointer"
                  >
                    السابق
                  </button>
                  <button
                    onClick={() => navigateTo('hobbies')}
                    className="flex-1 py-3 rounded-2xl bg-[#15E5B4] text-[#090D16] font-black text-xs hover:bg-[#00C799] transition cursor-pointer"
                  >
                    التالي: اختيار الهوايات
                  </button>
                </div>
              </div>
            )}

            {/* ===================== SCREEN 5: HOBBIES SELECTION ===================== */}
            {activeScreen === 'hobbies' && (
              <div className="space-y-3.5 py-1">
                <div className="space-y-1 text-center">
                  <span className="text-[10px] font-mono text-[#00e5b0] font-bold">الخطوة 4 من 5</span>
                  <h3 className="text-base font-black text-white">اختر هواياتك واهتماماتك المفضلة</h3>
                  <p className="text-xs text-[#8b9bb4]">يتم توليد جميع مفرداتك وسيناريوهاتك في هذا السياق</p>
                </div>

                <div className="space-y-2 max-h-[340px] overflow-y-auto pr-1">
                  {[
                    { id: 'travel', label: 'السفر والمطارات والفنادق (Travel)', icon: Plane, desc: 'حجز التذاكر، الجمارك، الإقامة، والتعامل مع الطوارئ' },
                    { id: 'football', label: 'كرة القدم والرياضة (Football)', icon: Trophy, desc: 'تكتيكات المباريات، التعليق الرياضي، وإحصائيات الفرق' },
                    { id: 'tech', label: 'التقنية والبرمجة والذكاء الاصطناعي (Tech)', icon: Cpu, desc: 'مصطلحات الكود، هندسة البرمجيات، والاجتماعات التقنية' },
                    { id: 'cooking', label: 'الطبخ وفنون الطهي والمطاعم (Cooking)', icon: Utensils, desc: 'الوصفات، مقادير الأطباق، النكهات، ومصطلحات المطابخ' },
                    { id: 'cinema', label: 'السينما والأفلام والإخراج (Cinema)', icon: Film, desc: 'حبكة الفيلم، الإخراج، التصوير، وأداء الممثلين' },
                    { id: 'gaming', label: 'ألعاب الفيديو والرياضات الإلكترونية (Gaming)', icon: Gamepad2, desc: 'أسلوب اللعب، التكتيكات التعاونية، وبطولات الجيمينج' },
                    { id: 'business', label: 'ريادة الأعمال والعمل الحر (Business)', icon: Briefcase, desc: 'عروض الاستثمار، التفاوض، عقود الصفقات، والمقابلات' },
                    { id: 'fitness', label: 'اللياقة البدنية والجيم (Fitness)', icon: Dumbbell, desc: 'تمارين القوة، التكرارات، التغذية، والتحمل البدني' },
                  ].map((h) => {
                    const isSel = activeHobby === h.id;
                    const Icon = h.icon;
                    return (
                      <button
                        key={h.id}
                        onClick={() => setActiveHobby(h.id as any)}
                        className={`w-full p-2.5 rounded-2xl border text-right transition cursor-pointer flex items-center justify-between ${
                          isSel ? 'bg-[#142436] border-[#00e5b0] shadow-sm' : 'bg-[#141c2b] border-[#1e2a3f] text-[#8b9bb4]'
                        }`}
                      >
                        <div className="flex items-center gap-2.5">
                          <div className={`p-2 rounded-xl ${isSel ? 'bg-[#00e5b0] text-[#0b0f19]' : 'bg-[#0b0f19] text-[#8b9bb4]'}`}>
                            <Icon className="w-4 h-4" />
                          </div>
                          <div>
                            <div className={`text-xs font-black ${isSel ? 'text-white' : 'text-[#8b9bb4]'}`}>{h.label}</div>
                            <div className="text-[10px] text-[#5a6b85] mt-0.5">{h.desc}</div>
                          </div>
                        </div>
                        {isSel && <CheckCircle2 className="w-4 h-4 text-[#00e5b0] shrink-0" />}
                      </button>
                    );
                  })}
                </div>

                <div className="space-y-1.5 pt-1">
                  <span className="text-[11px] text-[#8b9bb4] font-bold">أو اكتب هوايتك الخاصة:</span>
                  <input
                    type="text"
                    value={customHobby}
                    onChange={(e) => {
                      setCustomHobby(e.target.value);
                      if (e.target.value.trim().length > 0) setActiveHobby('custom');
                    }}
                    placeholder="مثال: التصوير، الفلك، الفلسفة، الموسيقى..."
                    className="w-full bg-[#141c2b] border border-[#1e2a3f] focus:border-[#00e5b0] rounded-xl px-3 py-2 text-xs text-white placeholder-[#5a6b85] focus:outline-none"
                  />
                </div>

                <div className="pt-2 flex gap-2">
                  <button
                    onClick={() => navigateTo('goal')}
                    className="py-3 px-4 rounded-2xl bg-[#141c2b] text-[#8b9bb4] text-xs font-bold border border-[#1e2a3f] cursor-pointer"
                  >
                    السابق
                  </button>
                  <button
                    onClick={() => navigateTo('placement')}
                    className="flex-1 py-3 rounded-2xl bg-[#15E5B4] text-[#090D16] font-black text-xs hover:bg-[#00C799] transition cursor-pointer"
                  >
                    بدء اختبار تحديد المستوى (30 سؤال)
                  </button>
                </div>
              </div>
            )}

            {/* ===================== SCREEN 6: PLACEMENT TEST ===================== */}
            {activeScreen === 'placement' && (
              <div className="space-y-3.5 py-1">
                <div className="flex items-center justify-between text-xs">
                  <span className="text-[#00e5b0] font-black font-mono">
                    السؤال {placementIdx + 1} من {placementQuestions.length}
                  </span>
                  <span className="text-[#8b9bb4] text-[11px] bg-[#141c2b] px-2 py-0.5 rounded-lg border border-[#1e2a3f]">
                    {placementQuestions[placementIdx].skill}
                  </span>
                </div>

                <div className="w-full bg-[#141c2b] h-1.5 rounded-full overflow-hidden">
                  <div
                    className="bg-[#00e5b0] h-full rounded-full transition-all duration-300"
                    style={{ width: `${((placementIdx + 1) / placementQuestions.length) * 100}%` }}
                  ></div>
                </div>

                <div className="bg-[#141c2b] border border-[#1e2a3f] rounded-2xl p-4 space-y-2">
                  <div className="flex items-start justify-between gap-2">
                    <div className="text-xs font-bold text-white font-sans text-left flex-1" dir="ltr">
                      {placementQuestions[placementIdx].qEn}
                    </div>
                    <button
                      onClick={() => speak(placementQuestions[placementIdx].qEn, `placement_${placementIdx}`)}
                      className={`p-1.5 rounded-lg bg-[#090D16] transition cursor-pointer shrink-0 ${
                        speakingId === `placement_${placementIdx}` ? 'text-white bg-[#15E5B4]' : 'text-[#15E5B4] hover:bg-[#15E5B4]/20'
                      }`}
                      title="استماع للنطق الصوتي أوفلاين"
                    >
                      <Volume2 className="w-4 h-4" />
                    </button>
                  </div>
                  <div className="text-[11px] text-[#8b9bb4]">
                    {placementQuestions[placementIdx].qAr}
                  </div>
                </div>

                <div className="space-y-1.5">
                  {placementQuestions[placementIdx].options.map((opt, i) => {
                    const isSelected = placementAnswers[placementIdx] === i;
                    return (
                      <button
                        key={i}
                        onClick={() => {
                          setPlacementAnswers((prev) => ({ ...prev, [placementIdx]: i }));
                        }}
                        className={`w-full p-2.5 rounded-xl border text-right text-xs transition cursor-pointer flex items-center justify-between ${
                          isSelected
                            ? 'bg-[#00e5b0] text-[#0b0f19] font-black border-[#00e5b0]'
                            : 'bg-[#141c2b] text-white border-[#1e2a3f] hover:border-[#00e5b0]/40'
                        }`}
                      >
                        <span className="font-sans" dir="ltr">{opt}</span>
                        {isSelected && <Check className="w-3.5 h-3.5 text-[#0b0f19]" />}
                      </button>
                    );
                  })}
                </div>

                <div className="pt-2 flex gap-2">
                  {placementIdx > 0 && (
                    <button
                      onClick={() => setPlacementIdx((p) => p - 1)}
                      className="py-2.5 px-4 rounded-xl bg-[#141c2b] text-[#8b9bb4] text-xs font-bold border border-[#1e2a3f] cursor-pointer"
                    >
                      السابق
                    </button>
                  )}
                  {placementIdx < placementQuestions.length - 1 ? (
                    <button
                      disabled={placementAnswers[placementIdx] === undefined}
                      onClick={() => setPlacementIdx((p) => p + 1)}
                      className="flex-1 py-2.5 rounded-xl bg-[#15E5B4] disabled:opacity-40 text-[#090D16] font-black text-xs hover:bg-[#00C799] transition cursor-pointer"
                    >
                      السؤال التالي
                    </button>
                  ) : (
                    <button
                      disabled={placementAnswers[placementIdx] === undefined}
                      onClick={() => {
                        setIsPlacementDone(true);
                        navigateTo('quiz_result');
                      }}
                      className="flex-1 py-2.5 rounded-xl bg-[#00e5b0] text-[#0b0f19] font-black text-xs shadow-md shadow-[#00e5b0]/25 cursor-pointer"
                    >
                      عرض النتيجة وتوليد الخطة
                    </button>
                  )}
                </div>
              </div>
            )}

            {/* ===================== SCREEN 7: PLACEMENT RESULT (CEFR REALITY) ===================== */}
            {activeScreen === 'quiz_result' && (
              <div className="space-y-3.5 py-1 text-center">
                <div className="w-16 h-16 mx-auto rounded-full bg-[#00e5b0]/15 border-2 border-[#00e5b0] flex items-center justify-center">
                  <Award className="w-8 h-8 text-[#00e5b0]" />
                </div>
                <div>
                  <h3 className="text-base font-black text-white">نتيجتك في اختبار تحديد المستوى</h3>
                  <div className="text-xs text-[#00e5b0] font-mono mt-0.5">CEFR Diagnostic Result</div>
                </div>

                {/* 3 CEFR Projections: Conservative, High-Commitment, Target */}
                <div className="bg-[#141c2b] border border-[#1e2a3f] rounded-2xl p-3.5 space-y-2.5 text-right">
                  <div className="text-xs font-bold text-white">توقعات مستواك بعد {selectedDuration} يوماً:</div>
                  <div className="grid grid-cols-3 gap-1.5 text-center">
                    <div className="bg-[#0b0f19] p-2 rounded-xl border border-[#192337]">
                      <div className="text-[9px] text-[#8b9bb4]">المحافظ</div>
                      <div className="text-sm font-black text-white font-mono">A2</div>
                      <div className="text-[8px] text-[#5a6b85]">التزام 70%</div>
                    </div>
                    <div className="bg-[#142436] p-2 rounded-xl border border-[#00e5b0]">
                      <div className="text-[9px] text-[#00e5b0] font-bold">التزام عالٍ</div>
                      <div className="text-sm font-black text-[#00e5b0] font-mono">B1</div>
                      <div className="text-[8px] text-[#00e5b0]/70">التزام 95%</div>
                    </div>
                    <div className="bg-[#0b0f19] p-2 rounded-xl border border-[#192337]">
                      <div className="text-[9px] text-amber-400">مستهدفك</div>
                      <div className="text-sm font-black text-amber-400 font-mono">B2</div>
                      <div className="text-[8px] text-[#5a6b85]">هدف مشروط</div>
                    </div>
                  </div>
                  <p className="text-[10px] text-[#8b9bb4] leading-relaxed pt-1">
                    💡 <strong>تنبيه واقعي:</strong> الوصول إلى B2 الحقيقي يتطلب 500-600 ساعة تعلم موجهة. خطتك توفر تقدماً آمناً نحو B1 مع إمكانية الوصول إلى B2 بالاستمرار بعد الـ 60 يوماً.
                  </p>
                </div>

                <button
                  onClick={() => navigateTo('plan')}
                  className="w-full py-3.5 rounded-2xl bg-[#15E5B4] text-[#090D16] font-black text-xs hover:bg-[#00C799] transition shadow-lg shadow-[#15E5B4]/25 cursor-pointer"
                >
                  الدخول إلى لوحة الخطة اليومية
                </button>
              </div>
            )}

            {/* ===================== SCREEN 8: PLAN DASHBOARD ===================== */}
            {activeScreen === 'plan' && (
              <div className="space-y-3.5 pb-2">
                <div className="bg-[#141c2b] border border-[#1e2a3f] rounded-2xl p-4 space-y-3">
                  <div className="flex items-center justify-between">
                    <span className="text-xs font-bold text-white">خطة الـ {selectedDuration} يوماً</span>
                    <span className="text-xs font-mono text-[#00e5b0] font-bold">اليوم 7 من {selectedDuration}</span>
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
                  <div className="text-xs font-bold text-white">توزيع وقت جلسة اليوم ({selectedDailyTime} دقيقة):</div>
                  <div className="space-y-1.5 text-[11px] text-[#8b9bb4]">
                    <div className="flex justify-between">
                      <span>• مراجعة لايتنر متباعدة</span>
                      <span className="font-mono text-[#00e5b0]">3 دقائق</span>
                    </div>
                    <div className="flex justify-between">
                      <span>• مفردات وعبارات {activeHobby === 'travel' ? 'السفر' : activeHobby === 'tech' ? 'التقنية' : 'كرة القدم'}</span>
                      <span className="font-mono text-cyan-400">4 دقائق</span>
                    </div>
                    <div className="flex justify-between">
                      <span>• قواعد داخل سياق</span>
                      <span className="font-mono text-indigo-400">3 دقائق</span>
                    </div>
                    <div className="flex justify-between">
                      <span>• استماع وحوار صوتي</span>
                      <span className="font-mono text-purple-400">3 دقائق</span>
                    </div>
                    <div className="flex justify-between">
                      <span>• اختبار إتقان الدرس</span>
                      <span className="font-mono text-pink-400">2 دقيقة</span>
                    </div>
                  </div>
                </div>

                <button
                  onClick={() => navigateTo('lessons')}
                  className="w-full py-3 rounded-2xl bg-[#00e5b0] text-[#0b0f19] font-black text-xs hover:bg-[#00c99a] transition cursor-pointer shadow-md shadow-[#00e5b0]/20"
                >
                  بدء درس اليوم (الوحدة 1) 🚀
                </button>
              </div>
            )}

            {/* ===================== SCREEN 9: LESSON SCREEN ===================== */}
            {activeScreen === 'lessons' && (
              <div className="space-y-3.5 pb-2">
                {/* Active Hobby Card Header */}
                <div className="bg-gradient-to-r from-[#141c2b] to-[#0e1626] border border-[#1e2a3f] rounded-2xl p-3.5 space-y-2">
                  <div className="flex items-center justify-between">
                    <span className="text-[10px] font-mono px-2 py-0.5 rounded-md bg-[#00e5b0]/15 text-[#00e5b0] font-bold border border-[#00e5b0]/30">
                      {activeHobby === 'travel' ? 'سفر وسياحة' : activeHobby === 'tech' ? 'تقنية وبرمجة' : 'كرة قدم'}
                    </span>
                    <span className="text-[11px] text-[#8b9bb4] font-mono">{selectedDailyTime} دقيقة اليوم</span>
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
                        onClick={() => setSelectedLevel(lvl)}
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

                {/* Sub-Tab 3: Mobile Dialogue */}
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
                      {currentLesson.dialogue.lines.map((line, idx) => (
                        <div
                          key={idx}
                          className="p-2.5 rounded-xl border border-[#1f2b42] bg-[#141c2b] text-xs space-y-1"
                        >
                          <div className="flex items-center justify-between text-[10px] font-mono text-[#00e5b0]">
                            <span>{line.speaker}</span>
                            <button onClick={() => speak(line.textEn, `dlg_${idx}`)} className="text-[#8b9bb4] hover:text-[#00e5b0]">
                              <Volume2 className="w-3 h-3" />
                            </button>
                          </div>
                          <div className="text-white font-sans text-left font-medium" dir="ltr">
                            {line.textEn}
                          </div>
                          <div className="text-[10px] text-[#8b9bb4]">{line.textAr}</div>
                        </div>
                      ))}
                    </div>
                  </div>
                )}

                {/* Button to go to Mastery Quiz (Screen 10) */}
                <button
                  onClick={() => navigateTo('mastery_quiz')}
                  className="w-full py-3 rounded-2xl bg-[#15E5B4] text-[#090D16] font-black text-xs hover:bg-[#00C799] transition shadow-md shadow-[#15E5B4]/20 cursor-pointer"
                >
                  الانتقال لاختبار إتقان الدرس (Screen 10) 📝
                </button>
              </div>
            )}

            {/* ===================== SCREEN 10: LESSON MASTERY QUIZ ===================== */}
            {activeScreen === 'mastery_quiz' && (
              <div className="space-y-3.5 pb-2">
                <div className="bg-[#141c2b] border border-[#1e2a3f] rounded-2xl p-4 space-y-3">
                  <div className="flex items-center justify-between text-xs">
                    <span className="text-[#00e5b0] font-black font-mono">اختبار إتقان الدرس</span>
                    <span className="text-white font-bold">الدرجة: {masteryScore} / 3</span>
                  </div>

                  <div className="text-xs font-bold text-white pt-1">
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
                      const isSelected = selectedMasteryOption === i;
                      const isCorrect = i === 0;

                      let style = 'bg-[#0b0f19] text-white border-[#1e2a3f]';
                      if (isMasterySubmitted) {
                        if (isCorrect) style = 'bg-emerald-500/20 text-emerald-300 border-emerald-500 font-bold';
                        else if (isSelected) style = 'bg-rose-500/20 text-rose-300 border-rose-500';
                      } else if (isSelected) {
                        style = 'bg-[#00e5b0] text-[#0b0f19] border-[#00e5b0] font-black';
                      }

                      return (
                        <button
                          key={i}
                          disabled={isMasterySubmitted}
                          onClick={() => setSelectedMasteryOption(i)}
                          className={`w-full p-2.5 rounded-xl border text-right text-xs transition cursor-pointer flex items-center justify-between ${style}`}
                        >
                          <span className="font-sans" dir="ltr">{opt}</span>
                          {isMasterySubmitted && isCorrect && <Check className="w-3.5 h-3.5 text-emerald-400" />}
                        </button>
                      );
                    })}
                  </div>

                  {!isMasterySubmitted ? (
                    <button
                      disabled={selectedMasteryOption === null}
                      onClick={() => {
                        setIsMasterySubmitted(true);
                        if (selectedMasteryOption === 0) setMasteryScore((s) => s + 1);
                      }}
                      className="w-full py-2.5 rounded-xl bg-[#00e5b0] disabled:opacity-40 text-[#0b0f19] font-black text-xs cursor-pointer shadow-md shadow-[#00e5b0]/20"
                    >
                      تأكيد الإجابة
                    </button>
                  ) : (
                    <div className="space-y-2">
                      <div className="p-2.5 rounded-xl bg-[#0b0f19] border border-[#1e2a3f] text-[11px] text-[#00e5b0] text-center font-bold">
                        {selectedMasteryOption === 0 ? 'أحسنت! إجابة صحيحة تماماً 🎯' : 'إجابة غير صحيحة، تم تسجيل الكلمة لمراجعة لايتنر!'}
                      </div>
                      <button
                        onClick={() => navigateTo('report')}
                        className="w-full py-2.5 rounded-xl bg-[#15E5B4] text-[#090D16] font-black text-xs cursor-pointer"
                      >
                        عرض تقرير الجلسة (Screen 14) 📊
                      </button>
                    </div>
                  )}
                </div>
              </div>
            )}

            {/* ===================== SCREEN 11: SPACED REPETITION (LEITNER + 3D PITCH) ===================== */}
            {activeScreen === 'review' && (
              <div className="space-y-4 pb-2">
                {/* View Mode Toggle: 3D Pitch vs Leitner Cards */}
                <div className="flex items-center justify-between bg-[#141c2b] p-1 rounded-xl border border-[#1e2a3f]">
                  <button
                    onClick={() => setEmptyStateVariant('pitch')}
                    className={`flex-1 py-1 px-2 rounded-lg text-xs font-bold transition cursor-pointer ${
                      emptyStateVariant === 'pitch'
                        ? 'bg-[#00e5b0] text-[#0b0f19] font-black'
                        : 'text-[#8b9bb4] hover:text-white'
                    }`}
                  >
                    رسم 3D الآيزومتري (الصورة 1)
                  </button>
                  <button
                    onClick={() => setEmptyStateVariant('cards')}
                    className={`flex-1 py-1 px-2 rounded-lg text-xs font-bold transition cursor-pointer ${
                      emptyStateVariant === 'cards'
                        ? 'bg-[#00e5b0] text-[#0b0f19] font-black'
                        : 'text-[#8b9bb4] hover:text-white'
                    }`}
                  >
                    بطاقات لايتنر (Box {leitnerBox}/5)
                  </button>
                </div>

                {emptyStateVariant === 'pitch' ? (
                  /* 3D Isometric Pitch & Flame Ball View - Exact Match to Image 1 */
                  <div className="py-6 flex flex-col items-center justify-center space-y-4 min-h-[380px]">
                    <div className="relative w-56 h-48 flex items-center justify-center">
                      <svg viewBox="0 0 200 180" className="w-full h-full drop-shadow-[0_20px_35px_rgba(0,229,176,0.3)]">
                        <defs>
                          <linearGradient id="grassGrad" x1="0%" y1="0%" x2="0%" y2="100%">
                            <stop offset="0%" stopColor="#8BE03E" />
                            <stop offset="100%" stopColor="#55A522" />
                          </linearGradient>
                          <linearGradient id="flameGrad" x1="0%" y1="100%" x2="0%" y2="0%">
                            <stop offset="0%" stopColor="#00E5B0" />
                            <stop offset="50%" stopColor="#15E5B4" />
                            <stop offset="85%" stopColor="#00E5B0" />
                            <stop offset="100%" stopColor="#FF4D4D" />
                          </linearGradient>
                        </defs>

                        {/* 3D Pitch Base & Depth */}
                        <g transform="translate(100, 118)">
                          <polygon points="0,35 80,0 80,10 0,45 -80,10 -80,0" fill="#3D7D18" />
                          <polygon points="0,45 80,10 80,18 0,53 -80,18 -80,10" fill="#26500F" />
                          <polygon points="0,-35 80,0 0,35 -80,0" fill="url(#grassGrad)" />
                          <polygon points="0,-30 70,0 0,30 -70,0" fill="none" stroke="#FFFFFF" strokeWidth="1.6" strokeOpacity="0.85" />
                          <line x1="-35" y1="-15" x2="35" y2="15" stroke="#FFFFFF" strokeWidth="1.6" strokeOpacity="0.85" />
                          <ellipse cx="0" cy="0" rx="16" ry="8" fill="none" stroke="#FFFFFF" strokeWidth="1.6" strokeOpacity="0.85" />
                          <circle cx="0" cy="0" r="1.8" fill="#FFFFFF" />
                          <polygon points="-55,-8 -38,-15 -27,-10 -44,-3" fill="none" stroke="#FFFFFF" strokeWidth="1.3" strokeOpacity="0.75" />
                          <polygon points="44,3 27,10 38,15 55,8" fill="none" stroke="#FFFFFF" strokeWidth="1.3" strokeOpacity="0.75" />
                        </g>

                        {/* Rising Turquoise & Red Flame Trails */}
                        <g>
                          <path 
                            d="M80,105 C62,75 66,48 90,22 C98,46 116,56 108,78 C120,52 126,68 116,98 Z" 
                            fill="url(#flameGrad)"
                            className="animate-pulse"
                          />
                          <path 
                            d="M94,98 C88,78 86,62 100,42 C106,62 113,72 103,94 Z" 
                            fill="#00E5B0"
                            opacity="0.9"
                          />
                        </g>

                        {/* 3D Soccer Ball floating on top */}
                        <g transform="translate(112, 40)">
                          <circle cx="0" cy="0" r="19" fill="#FFFFFF" stroke="#0F172A" strokeWidth="0.8" />
                          <polygon points="0,-3 4,-6 8,-3 6,2 0,2" fill="#1E293B" />
                          <polygon points="-11,-4 -8,-8 -5,-5 -8,-1 -11,-1" fill="#1E293B" />
                          <polygon points="11,-4 8,-8 5,-5 8,-1 11,-1" fill="#1E293B" />
                          <polygon points="-6,10 -3,6 1,8 -1,13 -5,13" fill="#1E293B" />
                          <polygon points="6,10 3,6 -1,8 1,13 5,13" fill="#1E293B" />
                          <ellipse cx="-5" cy="-6" rx="4.5" ry="3" fill="#FFFFFF" opacity="0.65" />
                        </g>
                      </svg>
                    </div>

                    {/* Dual Typography matching exact rule: سطر عربي ثم سطر إنجليزي تحته بنفس الوزن والحجم */}
                    <div className="text-center space-y-2 px-4">
                      <h3 className="text-base font-bold text-[#FFFFFF] font-tajawal tracking-tight">
                        {emptyStateTextVariant === 'matches' 
                          ? 'ليس هناك أي مباريات متوفرة الأن' 
                          : 'ليس هناك أي مراجعات متراكمة الآن'}
                      </h3>
                      <p className="text-base font-bold text-[#9AA0B4] font-poppins tracking-tight" dir="ltr">
                        {emptyStateTextVariant === 'matches' 
                          ? 'No matches are available right now' 
                          : 'No pending reviews right now'}
                      </p>
                    </div>

                    <button
                      onClick={() => setEmptyStateTextVariant(emptyStateTextVariant === 'matches' ? 'reviews' : 'matches')}
                      className="px-3.5 py-1.5 rounded-xl bg-[#141c2b] border border-[#1e2a3f] text-[#00e5b0] hover:text-white text-xs font-bold transition cursor-pointer"
                    >
                      {emptyStateTextVariant === 'matches'
                        ? '🔄 تبديل للنص التعليمي (المراجعات)'
                        : '🔄 تبديل لنص BeOut الأصلي (المباريات)'}
                    </button>
                  </div>
                ) : (
                  /* Leitner Flashcard View */
                  <>
                    <div className="flex items-center justify-between">
                      <span className="text-xs font-bold text-white">صناديق لايتنر للمراجعة المتباعدة:</span>
                      <span className="text-xs text-[#00e5b0] font-mono font-bold">Box {leitnerBox}/5</span>
                    </div>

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
                  </>
                )}
              </div>
            )}

            {/* ===================== SCREEN 12: LISTENING & PRONUNCIATION ===================== */}
            {activeScreen === 'listening' && (
              <div className="space-y-3.5 pb-2">
                <div className="bg-[#141c2b] border border-[#1e2a3f] rounded-2xl p-4 space-y-3 text-center">
                  <span className="text-[10px] font-mono text-[#00e5b0] font-bold">النطق الصوتي التفاعلي</span>
                  <div className="text-sm font-black text-white font-sans" dir="ltr">
                    "Could you please show me your passport and boarding pass?"
                  </div>
                  <div className="text-xs text-[#8b9bb4] font-mono">
                    /kʊd juː pliːz ʃoʊ miː jʊər ˈpæsˌpɔːrt/
                  </div>
                  <div className="text-xs text-[#00e5b0] font-bold">
                    هل يمكنك من فضلك إبراز جواز سفرك وبطاقة الصعود؟
                  </div>

                  <div className="flex items-center justify-center gap-3 pt-2">
                    <button
                      onClick={() => setListeningSpeed(listeningSpeed === 1.0 ? 0.8 : 1.0)}
                      className="px-2.5 py-1 rounded-xl bg-[#0b0f19] text-[#8b9bb4] text-xs font-mono border border-[#1e2a3f]"
                    >
                      {listeningSpeed}x
                    </button>
                    <button
                      onClick={() => speak('Could you please show me your passport and boarding pass?', 'listening_prompt')}
                      className="w-12 h-12 rounded-full bg-[#00e5b0] text-[#0b0f19] flex items-center justify-center shadow-lg shadow-[#00e5b0]/30 hover:scale-105 transition cursor-pointer"
                    >
                      <Play className="w-5 h-5 fill-current" />
                    </button>
                    <button
                      onClick={() => alert('ميكروفون محلي جاهز لمطابقة مخارج الحروف أوفلاين')}
                      className="w-10 h-10 rounded-full bg-[#142436] text-[#00e5b0] border border-[#00e5b0]/40 flex items-center justify-center"
                    >
                      <Headphones className="w-4 h-4" />
                    </button>
                  </div>
                </div>

                <div className="bg-[#141c2b] border border-[#1e2a3f] rounded-2xl p-3 space-y-2">
                  <div className="text-xs font-bold text-white">نصائح النطق السليم (Phonetics):</div>
                  <div className="text-[11px] text-[#8b9bb4] space-y-1">
                    <div>• كلمة <strong>could</strong> لا يُنطق فيها حرف L مطلقاً (صامت).</div>
                    <div>• ركّز على نطق صوت <strong>/p/</strong> بهواء قوي يختلف عن /b/.</div>
                  </div>
                </div>
              </div>
            )}

            {/* ===================== SCREEN 13: OFFLINE AI TUTOR ===================== */}
            {activeScreen === 'tutor' && (
              <div className="space-y-3 pb-2">
                <div className="space-y-1.5">
                  <div className="flex items-center justify-between text-[11px]">
                    <span className="font-bold text-white flex items-center gap-1.5">
                      <Sparkles className="w-3.5 h-3.5 text-[#00e5b0]" />
                      <span>المعلم الذكي أوفلاين 100%</span>
                    </span>
                    <span className="text-[10px] text-[#00e5b0] font-mono">Offline NLP</span>
                  </div>

                  <div className="flex gap-1.5 overflow-x-auto pb-1 scrollbar-none">
                    {[
                      { id: 'airport', label: 'المطار', level: 'A1-A2' },
                      { id: 'hotel', label: 'الفندق', level: 'A2-B1' },
                      { id: 'tech_review', label: 'الكود', level: 'B1-B2' },
                      { id: 'football_tactics', label: 'التكتيك', level: 'A2-B1' },
                    ].map((sc) => {
                      const isAct = tutorScenarioId === sc.id;
                      return (
                        <button
                          key={sc.id}
                          onClick={() => {
                            setTutorScenarioId(sc.id);
                            setTutorTurn(0);
                            const scenObj = availableScenarios.find((s) => s.id === sc.id) || availableScenarios[0];
                            setTutorMessages([
                              {
                                id: `mobile_${Date.now()}`,
                                sender: 'tutor',
                                textEn: scenObj.initialPromptEn,
                                textAr: scenObj.initialPromptAr,
                                suggestionsEn: ['Good morning!', 'Here is my reservation.', 'Can you help me?'],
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
                <div className="space-y-2.5 max-h-[280px] overflow-y-auto pr-0.5">
                  {tutorMessages.map((msg) => {
                    const isTutor = msg.sender === 'tutor';
                    return (
                      <div key={msg.id} className={`space-y-1 ${isTutor ? 'mr-3' : 'ml-3'}`}>
                        <div
                          className={`p-3 rounded-2xl text-xs space-y-1.5 transition ${
                            isTutor
                              ? 'bg-[#141c2b] border border-[#1f2b42] text-white'
                              : 'bg-[#00e5b0]/15 border border-[#00e5b0]/30 text-white'
                          }`}
                        >
                          <div className="flex items-center justify-between text-[10px]">
                            <span className={`font-bold ${isTutor ? 'text-[#00e5b0]' : 'text-slate-300'}`}>
                              {isTutor ? 'المعلم الذكي:' : 'أنت:'}
                            </span>
                            <button onClick={() => speak(msg.textEn, msg.id)} className="p-1 text-[#00e5b0]">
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
                      </div>
                    );
                  })}
                </div>

                {/* Input form */}
                {/* Input form with Microphone Button */}
                <form
                  onSubmit={(e) => {
                    e.preventDefault();
                    if (!tutorInput.trim()) return;
                    const text = tutorInput.trim();
                    const usr: MobileTutorMsg = { id: `usr_${Date.now()}`, sender: 'user', textEn: text };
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
                    speak(nlp.responseTextEn, tut.id);
                  }}
                  className="flex items-center gap-1.5 pt-1"
                >
                  <button
                    type="button"
                    onClick={() => {
                      const SpeechRec = (window as any).SpeechRecognition || (window as any).webkitSpeechRecognition;
                      if (!SpeechRec) {
                        alert('ميزة الميكروفون غير مدعومة في هذا المتصفح.');
                        return;
                      }
                      if (isPhoneRecording) {
                        setIsPhoneRecording(false);
                        return;
                      }
                      const rec = new SpeechRec();
                      rec.lang = 'en-US';
                      rec.onstart = () => setIsPhoneRecording(true);
                      rec.onend = () => setIsPhoneRecording(false);
                      rec.onerror = () => setIsPhoneRecording(false);
                      rec.onresult = (ev: any) => {
                        const transcript = ev.results[0][0].transcript;
                        if (transcript) {
                          setTutorInput(transcript);
                        }
                      };
                      rec.start();
                    }}
                    className={`p-2 rounded-xl border transition cursor-pointer shrink-0 ${
                      isPhoneRecording
                        ? 'bg-rose-500 text-white border-rose-400 animate-pulse'
                        : 'bg-[#141c2b] border-[#1e2a3f] text-[#00e5b0] hover:text-white'
                    }`}
                    title="تحدث بالميكروفون بالإنجليزية"
                  >
                    {isPhoneRecording ? <MicOff className="w-3.5 h-3.5" /> : <Mic className="w-3.5 h-3.5" />}
                  </button>
                  <input
                    type="text"
                    value={tutorInput}
                    onChange={(e) => setTutorInput(e.target.value)}
                    placeholder={isPhoneRecording ? 'جاري الاستماع...' : 'اكتب أو تحدث بالإنجليزية...'}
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

            {/* ===================== SCREEN 14: POST-SESSION REPORT ===================== */}
            {activeScreen === 'report' && (
              <div className="space-y-3.5 pb-2 text-center">
                <div className="w-16 h-16 mx-auto rounded-full bg-[#00e5b0]/20 border-2 border-[#00e5b0] flex items-center justify-center">
                  <CheckCircle2 className="w-9 h-9 text-[#00e5b0]" />
                </div>
                <div>
                  <h3 className="text-base font-black text-white">تقرير الجلسة اليومية</h3>
                  <div className="text-xs text-[#00e5b0] font-mono mt-0.5">Session Completed!</div>
                </div>

                <div className="grid grid-cols-2 gap-2 text-right">
                  <div className="bg-[#141c2b] p-3 rounded-2xl border border-[#1e2a3f]">
                    <div className="text-[10px] text-[#8b9bb4]">الوقت المستغرق</div>
                    <div className="text-base font-black text-white font-mono mt-1">{selectedDailyTime} دقيقة</div>
                  </div>
                  <div className="bg-[#141c2b] p-3 rounded-2xl border border-[#1e2a3f]">
                    <div className="text-[10px] text-[#8b9bb4]">الكلمات الجديدة</div>
                    <div className="text-base font-black text-[#00e5b0] font-mono mt-1">4 كلمات</div>
                  </div>
                  <div className="bg-[#141c2b] p-3 rounded-2xl border border-[#1e2a3f]">
                    <div className="text-[10px] text-[#8b9bb4]">دقة الاختبار</div>
                    <div className="text-base font-black text-emerald-400 font-mono mt-1">100%</div>
                  </div>
                  <div className="bg-[#141c2b] p-3 rounded-2xl border border-[#1e2a3f]">
                    <div className="text-[10px] text-[#8b9bb4]">سلسلة الأيام</div>
                    <div className="text-base font-black text-amber-400 font-mono mt-1">7 أيام 🔥</div>
                  </div>
                </div>

                <button
                  onClick={() => navigateTo('plan')}
                  className="w-full py-3 rounded-2xl bg-[#15E5B4] text-[#090D16] font-black text-xs hover:bg-[#00C799] transition cursor-pointer"
                >
                  العودة للوحة الخطة اليومية
                </button>
              </div>
            )}

            {/* ===================== SCREEN 15: STATS & PROGRESS ===================== */}
            {activeScreen === 'stats' && (
              <div className="space-y-3 pb-2">
                <div className="bg-[#141c2b] border border-[#1e2a3f] rounded-2xl p-3.5 space-y-2.5">
                  <span className="text-xs font-bold text-white">المهارات الست المنفصلة (CEFR Framework):</span>
                  <div className="space-y-2 text-xs">
                    {[
                      { name: 'المفردات السياقية (Vocabulary)', score: 78, color: 'bg-emerald-400' },
                      { name: 'القواعد والاستعمال (Grammar)', score: 65, color: 'bg-cyan-400' },
                      { name: 'الاستماع والتمييز (Listening)', score: 72, color: 'bg-purple-400' },
                      { name: 'القراءة والفهم (Reading)', score: 80, color: 'bg-pink-400' },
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

                <div className="bg-[#142436] border border-[#00e5b0]/30 rounded-2xl p-3 space-y-1 text-right text-xs">
                  <div className="font-bold text-[#00e5b0]">ساعات التعلم المعتمدة لـ B2:</div>
                  <p className="text-[10px] text-[#8b9bb4]">
                    معايير كامبردج تحدد 500-600 ساعة للوصول إلى B2. خطتك الحالية تمنحك أساساً صلباً واقعياً وموثوقاً.
                  </p>
                </div>
              </div>
            )}

            {/* ===================== SCREEN 16: SETTINGS & PRIVACY ===================== */}
            {activeScreen === 'settings' && (
              <div className="space-y-3 pb-2">
                <div className="bg-[#141c2b] border border-[#1e2a3f] rounded-2xl p-3.5 space-y-3 text-right">
                  <div className="text-xs font-bold text-white">تعديل الخطة والاهتمامات:</div>
                  <div className="space-y-2 text-xs">
                    <div className="flex items-center justify-between">
                      <span className="text-[#8b9bb4]">مدة الخطة:</span>
                      <span className="font-bold text-[#00e5b0]">{selectedDuration} يوماً</span>
                    </div>
                    <div className="flex items-center justify-between">
                      <span className="text-[#8b9bb4]">الوقت اليومي:</span>
                      <span className="font-bold text-[#00e5b0]">{selectedDailyTime} دقيقة</span>
                    </div>
                    <div className="flex items-center justify-between">
                      <span className="text-[#8b9bb4]">سياق الهواية:</span>
                      <span className="font-bold text-[#00e5b0]">
                        {activeHobby === 'travel' ? 'سفر وسياحة' : activeHobby === 'tech' ? 'تقنية وبرمجة' : 'كرة قدم'}
                      </span>
                    </div>
                  </div>
                </div>

                <div className="bg-[#141c2b] border border-[#1e2a3f] rounded-2xl p-3.5 space-y-2 text-right">
                  <div className="text-xs font-bold text-white">النافذة المنبثقة المعتمدة (الصورة 2):</div>
                  <button
                    onClick={() => {
                      setShowDrawer(true);
                      setModalVariant('beout');
                    }}
                    className="w-full py-2.5 rounded-xl bg-[#15E5B4] text-[#090D16] font-black text-xs cursor-pointer"
                  >
                    فتح نافذة التحقق وكلمة السر (BeOut)
                  </button>
                </div>

                <div className="bg-[#141c2b] border border-[#1e2a3f] rounded-2xl p-3.5 space-y-1 text-right">
                  <div className="text-xs font-bold text-white">قاعدة البيانات المحلية:</div>
                  <p className="text-[10px] text-[#8b9bb4]">
                    جميع البيانات مخزنة محلياً في جدول Drift SQLite. يمكنك إعادة تعيين التقدم في أي وقت.
                  </p>
                </div>
              </div>
            )}
          </div>

          {/* 4. Android Bottom Navigation Bar (72dp height, transparent indicator, 28dp icons, #00E0B0 active, #FFFFFF inactive) */}
          <div className="h-[72px] px-2 bg-[#12141F] border-t border-[#1B1E2E] flex items-center justify-around shrink-0 z-40 select-none">
            {[
              { id: 'plan', label: 'الخطة', icon: Calendar },
              { id: 'lessons', label: 'الدروس', icon: BookOpen },
              { id: 'review', label: 'المراجعة', icon: RotateCcw },
              { id: 'tutor', label: 'المساعد', icon: MessageSquare },
              { id: 'stats', label: 'الإحصائيات', icon: TrendingUp },
            ].map((tab) => {
              const Icon = tab.icon;
              const isActive = activeScreen === tab.id;
              return (
                <button
                  key={tab.id}
                  onClick={() => navigateTo(tab.id as ScreenId)}
                  className={`flex flex-col items-center justify-center gap-1 min-w-[56px] min-h-[48px] py-1 transition cursor-pointer bg-transparent border-none ${
                    isActive
                      ? 'text-[#00E0B0]'
                      : 'text-[#FFFFFF] hover:text-[#00E0B0]'
                  }`}
                  style={{ background: 'transparent' }}
                >
                  {/* Icons are exactly 28dp with transparent activeIndicator pill */}
                  <Icon className={`w-[28px] h-[28px] shrink-0 transition-colors ${isActive ? 'text-[#00E0B0]' : 'text-[#FFFFFF]'}`} />
                  <span className={`text-[12px] font-bold leading-none font-tajawal ${isActive ? 'text-[#00E0B0]' : 'text-[#FFFFFF]'}`}>
                    {tab.label}
                  </span>
                </button>
              );
            })}
          </div>

          {/* 5. Android Gesture Navigation Bar (#12141F) */}
          <div className="h-4 w-full flex items-center justify-center bg-[#12141F] pb-1">
            <div className="w-32 h-1 bg-[#1B1E2E] rounded-full"></div>
          </div>
        </div>

        {/* Custom Modal Dialog - Exact Match to Design Specifications */}
        {showDrawer && (
          <div className="absolute inset-0 bg-black/85 z-50 rounded-[42px] p-4 sm:p-5 flex items-center justify-center animate-in fade-in backdrop-blur-sm select-none">
            <div className="w-full bg-[#1B1E2E] border border-[#1B1E2E] rounded-[20px] p-6 shadow-none relative text-center space-y-3.5">
              {/* Close Button with >=48dp touch target */}
              <button
                onClick={() => setShowDrawer(false)}
                className="absolute top-3 left-3 min-w-[48px] min-h-[48px] flex items-center justify-center text-[#9AA0B4] hover:text-[#FFFFFF] rounded-[16px] bg-[#12141F] transition cursor-pointer"
                title="إغلاق النافذة"
              >
                <X className="w-5 h-5" />
              </button>

              {/* Title: Bold 20sp/18sp */}
              <h3 className="text-lg font-bold text-[#FFFFFF] font-tajawal tracking-tight pt-1">
                {modalVariant === 'beout'
                  ? 'أكتب كلمة السر الجديدة للدخول !!'
                  : 'التحقق من وضع عدم الاتصال والخصوصية !!'}
              </h3>

              {/* Description Body: Medium 14sp in #9AA0B4 */}
              <p className="text-sm font-medium text-[#9AA0B4] leading-relaxed font-tajawal px-1">
                {modalVariant === 'beout'
                  ? 'لقد قمنا بتغيير كلمة السر الخاصة بـ التطبيق المرجوا إدخال كلمة السر الجديدة أو الضغط على "الحصول على كلمة السر" للإنتقال الى المكان الذي يوجد فيه كلمة السر'
                  : 'جميع الدروس والمفردات والتمارين الصوتية مخزنة محلياً في قاعدة بيانات SQLite داخل جهازك. لا تحتاج لإنترنت للتعلم، وبياناتك لا تغادر هاتفك مطلقاً.'}
              </p>

              {/* Code Box × × × × (16dp radius for input field) */}
              <div className="w-full min-h-[48px] py-3 bg-[#12141F] rounded-[16px] border border-[#1B1E2E] flex items-center justify-center tracking-[12px] text-[#FFFFFF] font-bold text-lg select-none">
                ×  ×  ×  ×
              </div>

              {/* Action Buttons: 20dp radius, min-h 48dp */}
              <div className="flex items-center gap-2 pt-1">
                {/* Secondary Button */}
                <button
                  onClick={() => setShowDrawer(false)}
                  className="flex-1 min-h-[48px] py-3 rounded-[20px] bg-[#1B1E2E] border border-[#00E0B0] text-[#00E0B0] font-bold text-sm transition cursor-pointer font-tajawal"
                >
                  دخول
                </button>

                {/* Primary Button */}
                <button
                  onClick={() => {
                    setModalVariant(modalVariant === 'beout' ? 'educational' : 'beout');
                  }}
                  className="flex-[1.4] min-h-[48px] py-3 rounded-[20px] bg-[#00E0B0] text-[#12141F] font-bold text-sm transition cursor-pointer font-tajawal"
                >
                  {modalVariant === 'beout' ? 'الحصول على كلمة السر' : 'تبديل لنص BeOut الأصلي'}
                </button>
              </div>

              {/* Stacked Credits + Equalizer Bars */}
              <div className="pt-3 border-t border-[#12141F] flex flex-col items-center">
                <div className="text-[12px] leading-tight font-bold font-tajawal text-center">
                  <span className="text-[#00E0B0]">Medx </span>
                  <span className="text-[#9AA0B4]">Dev</span>
                  <br />
                  <span className="text-[#00E0B0]">Mouh </span>
                  <span className="text-[#9AA0B4]">Tecno</span>
                  <br />
                  <span className="text-[#00E0B0]">Med </span>
                  <span className="text-[#9AA0B4]">Amine</span>
                  <br />
                  <span className="text-[#00E0B0]">Abdennacer </span>
                  <span className="text-[#9AA0B4]">Chakir</span>
                </div>

                {/* 5 Vertical Equalizer Bars matching BeOut green */}
                <div className="flex items-end justify-center gap-1 mt-2.5">
                  <span className="w-1 h-2.5 bg-[#00E0B0] rounded-full"></span>
                  <span className="w-1 h-4 bg-[#00E0B0] rounded-full"></span>
                  <span className="w-1 h-5.5 bg-[#00E0B0] rounded-full"></span>
                  <span className="w-1 h-3.5 bg-[#00E0B0] rounded-full"></span>
                  <span className="w-1 h-2 bg-[#00E0B0] rounded-full"></span>
                </div>
              </div>
            </div>
          </div>
        )}
      </div>

      {/* Signature & Note below mobile chassis */}
      <div className="text-center text-xs text-[#5a6b85] space-y-1">
        <div>
          تطبيق English Journey 60 • مصمم ومطور بالكامل بنمط BeOut الداكن بواسطة{' '}
          <strong className="text-[#00e5b0]">mouh ait mbark</strong>
        </div>
        <div>
          جميع الدروس، المحادثات، ونطق الكلمات الصوتي تعمل محلياً على هاتف الأندرويد دون الحاجة للإنترنت
        </div>
      </div>
    </div>
  );
}
