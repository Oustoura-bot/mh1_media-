import { useState, useMemo } from 'react';
import {
  ResponsiveContainer,
  AreaChart,
  Area,
  LineChart,
  Line,
  BarChart,
  Bar,
  XAxis,
  YAxis,
  Tooltip,
  CartesianGrid,
  ReferenceLine,
  PieChart,
  Pie,
  Cell,
  RadarChart,
  PolarGrid,
  PolarAngleAxis,
  PolarRadiusAxis,
  Radar,
} from 'recharts';
import {
  Flame,
  Award,
  Calendar,
  Clock,
  BookOpen,
  CheckCircle2,
  TrendingUp,
  Target,
  Sparkles,
  Zap,
  PlusCircle,
  Flag,
  RotateCcw,
  Volume2,
  Trophy,
} from 'lucide-react';

// Data model for daily progress
interface DayProgress {
  day: number;
  dateStr: string;
  minutes: number;
  targetMinutes: number;
  wordsLearned: number;
  quizScore: number;
  completed: boolean;
}

// 60-Day Completion Milestones
interface Milestone {
  day: number;
  level: string;
  titleAr: string;
  titleEn: string;
  wordsTarget: number;
  descriptionAr: string;
  badge: string;
}

const MILESTONES: Milestone[] = [
  {
    day: 15,
    level: 'A1 Breakthrough',
    titleAr: 'الانطلاقة الأولى A1',
    titleEn: 'Foundational Travel & Core Basics',
    wordsTarget: 150,
    descriptionAr: 'إتقان 150 كلمة أساسية، الترحيب، السؤال عن الاتجاهات، والتعامل في المطار والفندق.',
    badge: '🥉 محطة 1',
  },
  {
    day: 30,
    level: 'A2 Elementary Fluency',
    titleAr: 'الطلاقة التأسيسية A2',
    titleEn: 'Daily Conversations & Hobbies',
    wordsTarget: 350,
    descriptionAr: 'تراكيب الجمل المركبة، الحديث عن الهوايات (التقنية/الكرة/الطبخ)، وتركيب جمل سياقية تلقائية.',
    badge: '🥈 محطة 2',
  },
  {
    day: 45,
    level: 'B1 Intermediate Bridge',
    titleAr: 'جسر المستوى المتوسط B1',
    titleEn: 'Spontaneous Speaking & Fluency',
    wordsTarget: 600,
    descriptionAr: 'القدرة على التعبير عن الرأي دون ترجمة مسبقة، وفهم مقاطع صوتية بالسرعة الطبيعية 1.0x.',
    badge: '🥇 محطة 3',
  },
  {
    day: 60,
    level: 'B1+ Graduation Fluency',
    titleAr: 'تخرج الطلاقة الاحترافية B1+',
    titleEn: 'Autonomous Speaking Partner Mastery',
    wordsTarget: 800,
    descriptionAr: 'محادثات هاتفية حية مسترسلة مع الذكاء الاصطناعي، واستيعاب 800 كلمة بنظام لايتنر الدائم.',
    badge: '🏆 يوم التخرج',
  },
];

export function ProgressDashboardTab() {
  // Current user progression simulation state (defaulting to Day 28 out of 60)
  const [currentDay, setCurrentDay] = useState<number>(28);
  const [timeframe, setTimeframe] = useState<'7days' | '30days' | '60days'>('30days');
  const [activeMetric, setActiveMetric] = useState<'minutes' | 'words' | 'scores'>('minutes');
  const [currentStreak, setCurrentStreak] = useState<number>(18);
  const [bestStreak] = useState<number>(24);

  // Generate 60 days of authentic daily activity
  const initialDaysData: DayProgress[] = useMemo(() => {
    const list: DayProgress[] = [];
    const baseDate = new Date();
    baseDate.setDate(baseDate.getDate() - currentDay);

    for (let d = 1; d <= 60; d++) {
      const isPast = d <= currentDay;
      const isToday = d === currentDay;

      // Realistic variation in daily minutes: 15 to 45 mins with target 25
      const randomVariance = ((d * 17 + 23) % 20) - 8;
      const minutes = isPast ? Math.max(12, 25 + randomVariance) : 0;
      const wordsLearned = isPast ? Math.max(4, 12 + Math.floor(randomVariance / 2)) : 0;
      const quizScore = isPast ? Math.min(100, Math.max(70, 85 + (d % 15))) : 0;

      const dateObj = new Date(baseDate);
      dateObj.setDate(dateObj.getDate() + d);

      list.push({
        day: d,
        dateStr: `يوم ${d}`,
        minutes: isToday ? 35 : minutes,
        targetMinutes: 25,
        wordsLearned: isToday ? 14 : wordsLearned,
        quizScore,
        completed: isPast,
      });
    }
    return list;
  }, [currentDay]);

  const [daysData, setDaysData] = useState<DayProgress[]>(initialDaysData);

  // Filtered dataset for charts
  const displayedChartData = useMemo(() => {
    if (timeframe === '7days') {
      const start = Math.max(0, currentDay - 7);
      return daysData.slice(start, currentDay);
    }
    if (timeframe === '30days') {
      const start = Math.max(0, currentDay - 30);
      return daysData.slice(start, currentDay);
    }
    return daysData;
  }, [daysData, timeframe, currentDay]);

  // Cumulative calculation for 60-day milestone curve
  const cumulativeMilestoneData = useMemo(() => {
    let accWords = 0;
    return daysData.map((d) => {
      accWords += d.wordsLearned;
      // Ideal expected trajectory to reach 800 words at Day 60 (~13.3 words/day)
      const idealPacing = Math.round((d.day / 60) * 800);
      return {
        day: d.day,
        label: `يوم ${d.day}`,
        actualWords: d.day <= currentDay ? accWords : null,
        idealPacing,
        targetCap: 800,
      };
    });
  }, [daysData, currentDay]);

  // Skills radar distribution
  const skillsRadarData = [
    { skill: 'الاستماع (Listening)', score: 88, fullMark: 100 },
    { skill: 'المفردات (Vocabulary)', score: 92, fullMark: 100 },
    { skill: 'التحدث والنطق (Speaking)', score: 81, fullMark: 100 },
    { skill: 'القواعد (Grammar)', score: 78, fullMark: 100 },
    { skill: 'السرعة والتلقائية (Fluency)', score: 85, fullMark: 100 },
  ];

  // Completion metrics
  const totalMinutesStudied = useMemo(
    () => daysData.filter((d) => d.completed).reduce((acc, curr) => acc + curr.minutes, 0),
    [daysData]
  );
  const totalWordsLearned = useMemo(
    () => daysData.filter((d) => d.completed).reduce((acc, curr) => acc + curr.wordsLearned, 0),
    [daysData]
  );
  const completionPercentage = Math.round((currentDay / 60) * 100);

  // Handler to simulate logging today's extra practice session
  const logExtraSession = () => {
    setDaysData((prev) =>
      prev.map((d) => {
        if (d.day === currentDay) {
          return {
            ...d,
            minutes: d.minutes + 15,
            wordsLearned: d.wordsLearned + 5,
            quizScore: Math.min(100, d.quizScore + 4),
          };
        }
        return d;
      })
    );
  };

  // Handler to advance progress by 1 day
  const advanceOneDay = () => {
    if (currentDay < 60) {
      const nextDay = currentDay + 1;
      setCurrentDay(nextDay);
      setCurrentStreak((s) => s + 1);
      setDaysData((prev) =>
        prev.map((d) => (d.day === nextDay ? { ...d, completed: true, minutes: 28, wordsLearned: 12 } : d))
      );
    }
  };

  // Custom Dark Tooltip matching exact BeOut colors
  const CustomChartTooltip = ({ active, payload, label }: any) => {
    if (active && payload && payload.length) {
      return (
        <div className="bg-[#1B1E2E] border border-[#1B1E2E] rounded-[16px] p-3 shadow-none text-right font-tajawal select-none">
          <div className="text-xs font-bold text-[#FFFFFF] border-b border-[#12141F] pb-1.5 mb-1.5 flex items-center justify-between gap-3">
            <span>{label}</span>
            <span className="text-[10px] text-[#00E0B0] font-poppins">Day Milestone</span>
          </div>
          {payload.map((entry: any, index: number) => (
            <div key={`item-${index}`} className="flex items-center justify-between gap-4 text-xs py-0.5">
              <span className="text-[#9AA0B4]">{entry.name}:</span>
              <span className="font-bold text-[#00E0B0] font-poppins">{entry.value}</span>
            </div>
          ))}
        </div>
      );
    }
    return null;
  };

  return (
    <div className="space-y-6 select-none font-tajawal" dir="rtl">
      {/* 1. Header Banner & Key Metrics Bar */}
      <div className="bg-[#1B1E2E] rounded-[20px] p-6 space-y-4 border border-[#1B1E2E]">
        <div className="flex flex-col lg:flex-row lg:items-center justify-between gap-4">
          <div className="space-y-1">
            <div className="flex items-center gap-2">
              <span className="px-3 py-1 rounded-[16px] bg-[#00E0B0]/15 text-[#00E0B0] text-xs font-bold font-poppins flex items-center gap-1.5">
                <Target className="w-3.5 h-3.5" />
                60-DAY MASTERY ROADMAP
              </span>
              <span className="text-xs text-[#9AA0B4] font-bold">رحلة الإنجليزية 60 • لوحة التقدم اليومي</span>
            </div>
            <h2 className="text-xl sm:text-2xl font-bold text-[#FFFFFF] tracking-tight">
              إحصائيات الإنجاز والالتزام اليومي ومحطات الـ 60 يوماً
            </h2>
            <p className="text-sm font-medium text-[#9AA0B4] max-w-2xl leading-relaxed">
              تتبع دقيق لدقائق الدراسة اليومية، وسلسلة الأيام المتواصلة (Streaks)، ومعدل حفظ الكلمات بنظام لايتنر نحو إتقان B1+.
            </p>
          </div>

          {/* Quick Simulation Buttons */}
          <div className="flex flex-wrap items-center gap-2">
            <button
              onClick={logExtraSession}
              className="min-h-[48px] px-4 py-2.5 rounded-[20px] bg-[#00E0B0] text-[#12141F] font-bold text-xs hover:opacity-90 transition cursor-pointer flex items-center gap-2"
            >
              <PlusCircle className="w-4 h-4" />
              <span>تسجيل جلسة الآن (+15 دقيقة)</span>
            </button>
            <button
              onClick={advanceOneDay}
              className="min-h-[48px] px-4 py-2.5 rounded-[20px] bg-[#12141F] border border-[#00E0B0] text-[#00E0B0] font-bold text-xs hover:bg-[#00E0B0]/10 transition cursor-pointer flex items-center gap-2"
            >
              <Zap className="w-4 h-4" />
              <span>إكمال اليوم التالي (يوم {Math.min(60, currentDay + 1)})</span>
            </button>
          </div>
        </div>

        {/* 4 Summary Stat Cards */}
        <div className="grid grid-cols-2 lg:grid-cols-4 gap-3 pt-2">
          {/* Streak Card */}
          <div className="bg-[#12141F] rounded-[20px] p-4 space-y-1.5 border border-[#12141F]">
            <div className="flex items-center justify-between text-[#9AA0B4] text-xs font-bold">
              <span>سلسلة الالتزام (Streak)</span>
              <Flame className="w-4 h-4 text-[#FF3B3B]" />
            </div>
            <div className="flex items-baseline gap-2">
              <span className="text-2xl sm:text-3xl font-bold text-[#00E0B0] font-poppins">{currentStreak}</span>
              <span className="text-xs font-bold text-[#FFFFFF]">يوماً متواصلاً</span>
            </div>
            <div className="text-[12px] font-medium text-[#9AA0B4]">
              أفضل رقم قياسي: <span className="font-bold text-[#FFFFFF] font-poppins">{bestStreak}</span> يوماً 🔥
            </div>
          </div>

          {/* 60-Day Progress Card */}
          <div className="bg-[#12141F] rounded-[20px] p-4 space-y-1.5 border border-[#12141F]">
            <div className="flex items-center justify-between text-[#9AA0B4] text-xs font-bold">
              <span>التقدم في الخطة الكاملة</span>
              <Flag className="w-4 h-4 text-[#00E0B0]" />
            </div>
            <div className="flex items-baseline gap-2">
              <span className="text-2xl sm:text-3xl font-bold text-[#00E0B0] font-poppins">{currentDay}</span>
              <span className="text-xs font-bold text-[#FFFFFF]">من أصل 60 يوماً</span>
            </div>
            <div className="w-full bg-[#1B1E2E] h-2 rounded-full overflow-hidden mt-1">
              <div
                className="bg-[#00E0B0] h-full rounded-full transition-all duration-500"
                style={{ width: `${completionPercentage}%` }}
              ></div>
            </div>
            <div className="text-[12px] font-medium text-[#9AA0B4] flex justify-between">
              <span>نسبة الإنجاز:</span>
              <span className="font-bold text-[#00E0B0] font-poppins">{completionPercentage}%</span>
            </div>
          </div>

          {/* Total Study Minutes Card */}
          <div className="bg-[#12141F] rounded-[20px] p-4 space-y-1.5 border border-[#12141F]">
            <div className="flex items-center justify-between text-[#9AA0B4] text-xs font-bold">
              <span>إجمالي ساعات الدراسة</span>
              <Clock className="w-4 h-4 text-[#00E0B0]" />
            </div>
            <div className="flex items-baseline gap-2">
              <span className="text-2xl sm:text-3xl font-bold text-[#00E0B0] font-poppins">
                {(totalMinutesStudied / 60).toFixed(1)}
              </span>
              <span className="text-xs font-bold text-[#FFFFFF]">ساعة تدريب</span>
            </div>
            <div className="text-[12px] font-medium text-[#9AA0B4]">
              معدل يومي: <span className="font-bold text-[#FFFFFF] font-poppins">26.5</span> دقيقة
            </div>
          </div>

          {/* Mastered Vocabulary Card */}
          <div className="bg-[#12141F] rounded-[20px] p-4 space-y-1.5 border border-[#12141F]">
            <div className="flex items-center justify-between text-[#9AA0B4] text-xs font-bold">
              <span>المفردات المتقنة (لايتنر)</span>
              <BookOpen className="w-4 h-4 text-[#00E0B0]" />
            </div>
            <div className="flex items-baseline gap-2">
              <span className="text-2xl sm:text-3xl font-bold text-[#00E0B0] font-poppins">{totalWordsLearned}</span>
              <span className="text-xs font-bold text-[#FFFFFF]">من أصل 800 كلمة</span>
            </div>
            <div className="text-[12px] font-medium text-[#9AA0B4]">
              في الصندوق 4 و 5: <span className="font-bold text-[#FFFFFF] font-poppins">82%</span> ثبات دائم
            </div>
          </div>
        </div>
      </div>

      {/* 2. 60-Day Completion Milestones Visual Cards */}
      <div className="space-y-3">
        <div className="flex items-center justify-between">
          <h3 className="text-base font-bold text-[#FFFFFF] flex items-center gap-2">
            <Trophy className="w-4 h-4 text-[#00E0B0]" />
            <span>محطات الإنجاز الأربع الكبرى (60 Days Milestones)</span>
          </h3>
          <span className="text-xs font-bold text-[#9AA0B4]">توقعات واقعية وفق إطار CEFR</span>
        </div>

        <div className="grid grid-cols-1 sm:grid-cols-2 lg:grid-cols-4 gap-3">
          {MILESTONES.map((m) => {
            const isCompleted = currentDay >= m.day;
            const isCurrent = currentDay < m.day && currentDay >= m.day - 15;
            const progressTowardsMilestone = Math.min(
              100,
              Math.max(0, Math.round(((currentDay - (m.day - 15)) / 15) * 100))
            );

            return (
              <div
                key={m.day}
                className={`rounded-[20px] p-4 space-y-3 border transition ${
                  isCompleted
                    ? 'bg-[#1B1E2E] border-[#00E0B0]'
                    : isCurrent
                    ? 'bg-[#1B1E2E] border-[#00E0B0]/50'
                    : 'bg-[#1B1E2E] border-[#1B1E2E] opacity-75'
                }`}
              >
                <div className="flex items-center justify-between">
                  <span className="text-xs font-bold text-[#00E0B0] bg-[#12141F] px-2.5 py-1 rounded-[16px]">
                    {m.badge}
                  </span>
                  <span className="text-xs font-bold text-[#FFFFFF] font-poppins">Day {m.day}</span>
                </div>

                <div className="space-y-1">
                  <div className="text-sm font-bold text-[#FFFFFF]">{m.titleAr}</div>
                  <div className="text-xs font-bold text-[#00E0B0] font-poppins">{m.level}</div>
                  <div className="text-xs font-medium text-[#9AA0B4] line-clamp-2 leading-relaxed">
                    {m.descriptionAr}
                  </div>
                </div>

                {/* Progress bar inside milestone */}
                <div className="space-y-1 pt-1">
                  <div className="flex justify-between text-[11px] font-bold">
                    <span className="text-[#9AA0B4]">الهدف: {m.wordsTarget} كلمة</span>
                    <span className={isCompleted ? 'text-[#00E0B0]' : 'text-[#FFFFFF]'}>
                      {isCompleted ? 'مكتملة ✓' : isCurrent ? `${progressTowardsMilestone}%` : 'قادمة'}
                    </span>
                  </div>
                  <div className="w-full bg-[#12141F] h-1.5 rounded-full overflow-hidden">
                    <div
                      className={`h-full rounded-full transition-all duration-500 ${
                        isCompleted ? 'bg-[#00E0B0]' : isCurrent ? 'bg-[#00E0B0]' : 'bg-[#9AA0B4]/30'
                      }`}
                      style={{ width: isCompleted ? '100%' : `${progressTowardsMilestone}%` }}
                    ></div>
                  </div>
                </div>
              </div>
            );
          })}
        </div>
      </div>

      {/* 3. Primary Recharts Visualization: Daily Activity and Goals */}
      <div className="bg-[#1B1E2E] rounded-[20px] p-6 space-y-5 border border-[#1B1E2E]">
        <div className="flex flex-col sm:flex-row sm:items-center justify-between gap-3 border-b border-[#12141F] pb-4">
          <div className="space-y-0.5">
            <h3 className="text-base font-bold text-[#FFFFFF] flex items-center gap-2">
              <TrendingUp className="w-4 h-4 text-[#00E0B0]" />
              <span>مخطط النشاط اليومي والالتزام بدقائق الهدف (25 دقيقة)</span>
            </h3>
            <p className="text-xs font-medium text-[#9AA0B4]">
              رسم بياني تفاعلي يوضح تباين وقت التدريب اليومي ومعدل المفردات المكتسبة
            </p>
          </div>

          {/* Timeframe & Metric Selectors */}
          <div className="flex flex-wrap items-center gap-2">
            {/* Timeframe buttons */}
            <div className="flex items-center bg-[#12141F] p-1 rounded-[16px] border border-[#12141F]">
              <button
                onClick={() => setTimeframe('7days')}
                className={`px-3 py-1.5 rounded-[12px] text-xs font-bold transition cursor-pointer ${
                  timeframe === '7days' ? 'bg-[#00E0B0] text-[#12141F]' : 'text-[#9AA0B4] hover:text-[#FFFFFF]'
                }`}
              >
                آخر 7 أيام
              </button>
              <button
                onClick={() => setTimeframe('30days')}
                className={`px-3 py-1.5 rounded-[12px] text-xs font-bold transition cursor-pointer ${
                  timeframe === '30days' ? 'bg-[#00E0B0] text-[#12141F]' : 'text-[#9AA0B4] hover:text-[#FFFFFF]'
                }`}
              >
                آخر 30 يوماً
              </button>
              <button
                onClick={() => setTimeframe('60days')}
                className={`px-3 py-1.5 rounded-[12px] text-xs font-bold transition cursor-pointer ${
                  timeframe === '60days' ? 'bg-[#00E0B0] text-[#12141F]' : 'text-[#9AA0B4] hover:text-[#FFFFFF]'
                }`}
              >
                الـ 60 يوماً كاملة
              </button>
            </div>

            {/* Metric switcher */}
            <div className="flex items-center bg-[#12141F] p-1 rounded-[16px] border border-[#12141F]">
              <button
                onClick={() => setActiveMetric('minutes')}
                className={`px-3 py-1.5 rounded-[12px] text-xs font-bold transition cursor-pointer ${
                  activeMetric === 'minutes' ? 'bg-[#00E0B0] text-[#12141F]' : 'text-[#9AA0B4] hover:text-[#FFFFFF]'
                }`}
              >
                دقائق الدراسة
              </button>
              <button
                onClick={() => setActiveMetric('words')}
                className={`px-3 py-1.5 rounded-[12px] text-xs font-bold transition cursor-pointer ${
                  activeMetric === 'words' ? 'bg-[#00E0B0] text-[#12141F]' : 'text-[#9AA0B4] hover:text-[#FFFFFF]'
                }`}
              >
                الكلمات الجديدة
              </button>
              <button
                onClick={() => setActiveMetric('scores')}
                className={`px-3 py-1.5 rounded-[12px] text-xs font-bold transition cursor-pointer ${
                  activeMetric === 'scores' ? 'bg-[#00E0B0] text-[#12141F]' : 'text-[#9AA0B4] hover:text-[#FFFFFF]'
                }`}
              >
                درجات الاختبار
              </button>
            </div>
          </div>
        </div>

        {/* The Recharts Area / Bar Chart */}
        <div className="h-72 w-full">
          <ResponsiveContainer width="100%" height="100%">
            <AreaChart data={displayedChartData} margin={{ top: 10, right: 10, left: -20, bottom: 0 }}>
              <defs>
                <linearGradient id="primaryGradient" x1="0" y1="0" x2="0" y2="1">
                  <stop offset="5%" stopColor="#00E0B0" stopOpacity={0.35} />
                  <stop offset="95%" stopColor="#00E0B0" stopOpacity={0.0} />
                </linearGradient>
              </defs>
              <CartesianGrid strokeDasharray="3 3" stroke="#12141F" vertical={false} />
              <XAxis
                dataKey="dateStr"
                stroke="#9AA0B4"
                fontSize={11}
                tickLine={false}
                axisLine={{ stroke: '#12141F' }}
              />
              <YAxis
                stroke="#9AA0B4"
                fontSize={11}
                tickLine={false}
                axisLine={{ stroke: '#12141F' }}
                domain={[0, 'auto']}
              />
              <Tooltip content={<CustomChartTooltip />} />

              {/* Goal line benchmark (25 minutes or 12 words) */}
              <ReferenceLine
                y={activeMetric === 'minutes' ? 25 : activeMetric === 'words' ? 12 : 80}
                stroke="#FF3B3B"
                strokeDasharray="4 4"
                label={{
                  value: activeMetric === 'minutes' ? 'الهدف: 25 د' : activeMetric === 'words' ? 'الهدف: 12 كلمة' : 'الهدف: 80%',
                  fill: '#FF3B3B',
                  fontSize: 11,
                  position: 'top',
                }}
              />

              <Area
                type="monotone"
                dataKey={
                  activeMetric === 'minutes'
                    ? 'minutes'
                    : activeMetric === 'words'
                    ? 'wordsLearned'
                    : 'quizScore'
                }
                name={
                  activeMetric === 'minutes'
                    ? 'دقائق الدراسة'
                    : activeMetric === 'words'
                    ? 'الكلمات المحفوظة'
                    : 'درجة الاختبار'
                }
                stroke="#00E0B0"
                strokeWidth={2.5}
                fillOpacity={1}
                fill="url(#primaryGradient)"
              />
            </AreaChart>
          </ResponsiveContainer>
        </div>

        {/* Legend notes */}
        <div className="flex flex-wrap items-center justify-between text-xs text-[#9AA0B4] pt-2 border-t border-[#12141F]">
          <div className="flex items-center gap-4">
            <span className="flex items-center gap-1.5">
              <span className="w-3 h-3 rounded-full bg-[#00E0B0]"></span>
              <span className="text-[#FFFFFF]">الأداء الفعلي المسجل</span>
            </span>
            <span className="flex items-center gap-1.5">
              <span className="w-3 h-0.5 bg-[#FF3B3B]"></span>
              <span className="text-[#FF3B3B]">الهدف اليومي الموصى به</span>
            </span>
          </div>
          <span className="text-[#9AA0B4]">
            كل جلسة تدريبية ترفع احتمالية الانتقال للمستوى الأعلى في تقييم CEFR بنسبة 1.8%
          </span>
        </div>
      </div>

      {/* 4. Secondary Recharts Row: 60-Day Cumulative Trajectory & Skills Radar */}
      <div className="grid grid-cols-1 lg:grid-cols-3 gap-6">
        {/* Cumulative 60-Day Curve vs Ideal Pace */}
        <div className="lg:col-span-2 bg-[#1B1E2E] rounded-[20px] p-6 space-y-4 border border-[#1B1E2E]">
          <div className="space-y-1">
            <h3 className="text-base font-bold text-[#FFFFFF] flex items-center gap-2">
              <Award className="w-4 h-4 text-[#00E0B0]" />
              <span>منحنى التراكم الكامل على مدار الـ 60 يوماً نحو 800 كلمة</span>
            </h3>
            <p className="text-xs font-medium text-[#9AA0B4]">
              مقارنة وتيرة الحفظ الفعلية مع المسار المثالي المخطط له (Ideal Pace)
            </p>
          </div>

          <div className="h-64 w-full">
            <ResponsiveContainer width="100%" height="100%">
              <LineChart data={cumulativeMilestoneData} margin={{ top: 10, right: 10, left: -20, bottom: 0 }}>
                <CartesianGrid strokeDasharray="3 3" stroke="#12141F" vertical={false} />
                <XAxis
                  dataKey="label"
                  stroke="#9AA0B4"
                  fontSize={10}
                  tickLine={false}
                  interval={9}
                  axisLine={{ stroke: '#12141F' }}
                />
                <YAxis
                  stroke="#9AA0B4"
                  fontSize={10}
                  tickLine={false}
                  axisLine={{ stroke: '#12141F' }}
                  domain={[0, 850]}
                />
                <Tooltip content={<CustomChartTooltip />} />

                {/* Milestones markers */}
                <ReferenceLine x="يوم 15" stroke="#9AA0B4" strokeDasharray="3 3" />
                <ReferenceLine x="يوم 30" stroke="#9AA0B4" strokeDasharray="3 3" />
                <ReferenceLine x="يوم 45" stroke="#9AA0B4" strokeDasharray="3 3" />
                <ReferenceLine x="يوم 60" stroke="#00E0B0" strokeDasharray="3 3" />

                {/* Ideal Pace line */}
                <Line
                  type="monotone"
                  dataKey="idealPacing"
                  name="المسار المثالي"
                  stroke="#9AA0B4"
                  strokeWidth={1.5}
                  strokeDasharray="4 4"
                  dot={false}
                />
                {/* Actual words learned */}
                <Line
                  type="monotone"
                  dataKey="actualWords"
                  name="الكلمات المتقنة فعلياً"
                  stroke="#00E0B0"
                  strokeWidth={3}
                  dot={{ r: 3, fill: '#00E0B0', strokeWidth: 0 }}
                  activeDot={{ r: 6, fill: '#FFFFFF', stroke: '#00E0B0', strokeWidth: 2 }}
                />
              </LineChart>
            </ResponsiveContainer>
          </div>

          <div className="flex items-center justify-between text-xs text-[#9AA0B4] pt-2 border-t border-[#12141F]">
            <span>يوم 15 (150 كلمة)</span>
            <span>يوم 30 (350 كلمة)</span>
            <span>يوم 45 (600 كلمة)</span>
            <span className="text-[#00E0B0] font-bold">يوم 60 (800 كلمة 🏆)</span>
          </div>
        </div>

        {/* Skills Radar Chart */}
        <div className="bg-[#1B1E2E] rounded-[20px] p-6 space-y-4 border border-[#1B1E2E] flex flex-col justify-between">
          <div className="space-y-1">
            <h3 className="text-base font-bold text-[#FFFFFF] flex items-center gap-2">
              <Sparkles className="w-4 h-4 text-[#00E0B0]" />
              <span>توازن المهارات اللغوية</span>
            </h3>
            <p className="text-xs font-medium text-[#9AA0B4]">
              توزيع إتقان المهارات الخمس الأساسية
            </p>
          </div>

          <div className="h-56 w-full">
            <ResponsiveContainer width="100%" height="100%">
              <RadarChart data={skillsRadarData}>
                <PolarGrid stroke="#12141F" />
                <PolarAngleAxis dataKey="skill" stroke="#9AA0B4" fontSize={9} />
                <PolarRadiusAxis stroke="#12141F" domain={[0, 100]} />
                <Radar
                  name="المستوى الحالي"
                  dataKey="score"
                  stroke="#00E0B0"
                  fill="#00E0B0"
                  fillOpacity={0.35}
                />
              </RadarChart>
            </ResponsiveContainer>
          </div>

          <div className="space-y-1.5 pt-2 border-t border-[#12141F] text-xs">
            <div className="flex justify-between">
              <span className="text-[#9AA0B4]">المهارة الأقوى:</span>
              <span className="font-bold text-[#00E0B0]">المفردات (92%)</span>
            </div>
            <div className="flex justify-between">
              <span className="text-[#9AA0B4]">نقطة التركيز المقترحة:</span>
              <span className="font-bold text-[#FFFFFF]">القواعد السياقية (78%)</span>
            </div>
          </div>
        </div>
      </div>

      {/* 5. 60-Day Visual Streak Matrix (Heatmap Grid) */}
      <div className="bg-[#1B1E2E] rounded-[20px] p-6 space-y-4 border border-[#1B1E2E]">
        <div className="flex flex-col sm:flex-row sm:items-center justify-between gap-2 border-b border-[#12141F] pb-3">
          <div className="space-y-0.5">
            <h3 className="text-base font-bold text-[#FFFFFF] flex items-center gap-2">
              <Calendar className="w-4 h-4 text-[#00E0B0]" />
              <span>مصفوفة الالتزام للـ 60 يوماً كاملة (Consistency Matrix)</span>
            </h3>
            <p className="text-xs font-medium text-[#9AA0B4]">
              كل مربع يمثل يوماً من رحلة الـ 60 يوماً. اللون الفيروزي يشير للأيام المكتملة بنجاح.
            </p>
          </div>

          <div className="flex items-center gap-3 text-xs">
            <div className="flex items-center gap-1.5">
              <span className="w-3.5 h-3.5 rounded-[4px] bg-[#00E0B0]"></span>
              <span className="text-[#FFFFFF]">مكتمل ({currentDay})</span>
            </div>
            <div className="flex items-center gap-1.5">
              <span className="w-3.5 h-3.5 rounded-[4px] bg-[#00E0B0]/40 border border-[#00E0B0]"></span>
              <span className="text-[#00E0B0]">اليوم الحالي</span>
            </div>
            <div className="flex items-center gap-1.5">
              <span className="w-3.5 h-3.5 rounded-[4px] bg-[#12141F]"></span>
              <span className="text-[#9AA0B4]">متبقي ({60 - currentDay})</span>
            </div>
          </div>
        </div>

        {/* 60-Day Grid (6 rows of 10 days) */}
        <div className="grid grid-cols-6 sm:grid-cols-10 md:grid-cols-12 gap-2 pt-2">
          {daysData.map((d) => {
            const isCompleted = d.completed && d.day < currentDay;
            const isToday = d.day === currentDay;
            const isUpcoming = d.day > currentDay;
            const isMilestone = [15, 30, 45, 60].includes(d.day);

            return (
              <div
                key={d.day}
                title={`يوم ${d.day} - ${d.completed ? `${d.minutes} دقيقة` : 'قادم'}`}
                className={`h-11 rounded-[12px] p-1 flex flex-col justify-between items-center transition cursor-pointer text-center relative ${
                  isToday
                    ? 'bg-[#00E0B0]/20 border-2 border-[#00E0B0] text-[#00E0B0]'
                    : isCompleted
                    ? 'bg-[#00E0B0] text-[#12141F]'
                    : 'bg-[#12141F] text-[#9AA0B4] hover:bg-[#12141F]/80'
                }`}
              >
                <div className="flex items-center justify-between w-full px-1">
                  <span className="text-[10px] font-bold font-poppins">{d.day}</span>
                  {isMilestone && (
                    <span className={`text-[8px] font-bold ${isCompleted ? 'text-[#12141F]' : 'text-[#00E0B0]'}`}>
                      ★
                    </span>
                  )}
                </div>
                <div className="text-[9px] font-bold">
                  {isToday ? 'اليوم' : isCompleted ? `${d.minutes}د` : '-'}
                </div>
              </div>
            );
          })}
        </div>
      </div>
    </div>
  );
}
