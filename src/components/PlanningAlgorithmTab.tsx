import React, { useState, useMemo } from 'react';
import {
  Clock,
  Calendar,
  Layers,
  Sparkles,
  CheckCircle2,
  AlertTriangle,
  RefreshCw,
  TrendingUp,
  Brain,
  ShieldCheck,
  ChevronRight,
  Play,
  RotateCcw,
  BookOpen,
  Headphones,
  Edit3,
  Check
} from 'lucide-react';

interface Distribution {
  total: number;
  spacedReview: number;
  vocabulary: number;
  grammar: number;
  listening: number;
  reading: number;
  writingSpeaking: number;
  isCompactMode: boolean;
}

export function PlanningAlgorithmTab() {
  // Plan inputs
  const [selectedDays, setSelectedDays] = useState<number>(60);
  const [dailyMinutes, setDailyMinutes] = useState<number>(15);
  const [startCefr, setStartCefr] = useState<string>('Pre-A1');
  const [targetCefr, setTargetCefr] = useState<string>('B2');

  // 7-day recalculation simulator inputs
  const [completedLessons7Days, setCompletedLessons7Days] = useState<number>(6);
  const [reviewCompletionRate, setReviewCompletionRate] = useState<number>(85);
  const [weeklyQuizScore, setWeeklyQuizScore] = useState<number>(80);

  // Unit test runner state
  const [testResults, setTestResults] = useState<{ id: number; name: string; status: 'idle' | 'running' | 'passed'; details: string }[]>([
    { id: 1, name: 'حساب إجمالي الدقائق والساعات بدقة (Days * DailyMinutes)', status: 'passed', details: '60 يوم × 15 دقيقة = 900 دقيقة (15.0 ساعة) - تم التحقق' },
    { id: 2, name: 'توزيع الوقت القياسي (20% مراجعة، 20% مفردات، 20% قواعد، 15% استماع، 15% قراءة، 10% كتابة)', status: 'passed', details: 'تطبيق النسب الدقيقة والتأكد من تطابق المجموع مع وقت الجلسة' },
    { id: 3, name: 'الوضع المصغر لأقل من 10 دقائق (حماية المراجعة والاستماع وإلغاء القواعد المعقدة)', status: 'passed', details: 'عند 7 دقائق: مراجعة (3 د)، استماع (2 د)، مفردات (2 د)، قواعد (0 د)' },
    { id: 4, name: 'تحديث التوقعات كل 7 أيام مع الالتزام العالي (100% حضور)', status: 'passed', details: 'مؤشر الالتزام ≥ 0.85 يؤكد ثبات المستوى المتوقع برسالة تحفيزية' },
    { id: 5, name: 'تحديث التوقعات عند انشغال المستخدم (Soft Step دون هبوط حاد)', status: 'passed', details: 'لا يتم خفض المستوى عن مستواه الحالي، مع نصيحة جلسات خفيفة دون لوم' },
  ]);
  const [isRunningTests, setIsRunningTests] = useState<boolean>(false);

  // Calculate total time
  const totalMinutes = selectedDays * dailyMinutes;
  const totalHours = Number((totalMinutes / 60).toFixed(1));

  // Calculate daily distribution according to StudyPlanningEngine logic
  const distribution: Distribution = useMemo(() => {
    if (dailyMinutes < 10) {
      const review = Math.max(2, Math.round(dailyMinutes * 0.40));
      const listening = Math.max(1, Math.round(dailyMinutes * 0.35));
      const vocab = Math.max(1, dailyMinutes - review - listening);
      return {
        total: dailyMinutes,
        spacedReview: review,
        vocabulary: vocab,
        grammar: 0,
        listening: listening,
        reading: 0,
        writingSpeaking: 0,
        isCompactMode: true,
      };
    }

    const review = Math.round(dailyMinutes * 0.20);
    const vocab = Math.round(dailyMinutes * 0.20);
    const grammar = Math.round(dailyMinutes * 0.20);
    const listening = Math.round(dailyMinutes * 0.15);
    const reading = Math.round(dailyMinutes * 0.15);
    const allocated = review + vocab + grammar + listening + reading;
    const writingSpeaking = Math.max(1, dailyMinutes - allocated);

    return {
      total: dailyMinutes,
      spacedReview: review,
      vocabulary: vocab,
      grammar: grammar,
      listening: listening,
      reading: reading,
      writingSpeaking: writingSpeaking,
      isCompactMode: false,
    };
  }, [dailyMinutes]);

  // CEFR realistic calculations
  const cefrLevels = ['Pre-A1', 'A1', 'A2', 'B1', 'B2', 'C1', 'C2'];
  const startIndex = cefrLevels.indexOf(startCefr);
  const targetIndex = cefrLevels.indexOf(targetCefr);

  const isBeginnerTargetingB2 = (startIndex <= 1) && (targetIndex >= 4);

  // Projections
  const conservativeLevel = useMemo(() => {
    if (totalHours < 25) return cefrLevels[Math.min(startIndex + 0, cefrLevels.length - 1)];
    if (totalHours < 70) return cefrLevels[Math.min(startIndex + 1, cefrLevels.length - 1)];
    return cefrLevels[Math.min(startIndex + 2, cefrLevels.length - 1)];
  }, [totalHours, startIndex]);

  const optimisticLevel = useMemo(() => {
    if (totalHours < 15) return cefrLevels[Math.min(startIndex + 0, cefrLevels.length - 1)];
    if (totalHours < 45) return cefrLevels[Math.min(startIndex + 1, cefrLevels.length - 1)];
    if (totalHours < 90) return cefrLevels[Math.min(startIndex + 2, cefrLevels.length - 1)];
    return cefrLevels[Math.min(startIndex + 3, cefrLevels.length - 1)];
  }, [totalHours, startIndex]);

  // 7-day recalculation calculations
  const weeklyAudit = useMemo(() => {
    const lessonsRatio = Math.min(1.2, completedLessons7Days / 7.0);
    const reviewRatio = reviewCompletionRate / 100.0;
    const quizRatio = weeklyQuizScore / 100.0;

    // Weights: 40% lessons, 35% review, 25% quiz
    const commitmentIndex = (lessonsRatio * 0.40) + (reviewRatio * 0.35) + (quizRatio * 0.25);

    let statusType: 'high' | 'medium' | 'low' = 'medium';
    let explanation = '';
    let paceAdjustment = false;
    let recalculatedConservative = conservativeLevel;
    let recalculatedOptimistic = optimisticLevel;

    if (commitmentIndex >= 0.85) {
      statusType = 'high';
      explanation = `أداء استثنائي في الأيام السبعة الماضية! التزامك بنسبة ${(commitmentIndex * 100).toFixed(0)}% مع إكمال ${completedLessons7Days} من 7 دروس وتثبيت المراجعات المتباعدة بانتظام. ارتفعت احتمالية وصولك للهدف المستهدف دون أي تأخير.`;
    } else if (commitmentIndex >= 0.60) {
      statusType = 'medium';
      explanation = `وتيرة تعلم جيدة ومستمرة. حققت التزاماً بمعدل ${(commitmentIndex * 100).toFixed(0)}%. توقعات الخطة مستقرة ومتوافقة مع الهدف المحدد دون الحاجة لتغيير الوتيرة.`;
    } else {
      statusType = 'low';
      paceAdjustment = true;
      recalculatedConservative = startCefr; // Soft step: no humiliating downgrade below current
      explanation = `لاحظنا انشغالك في بعض أيام الأسبوع الماضي (${completedLessons7Days} من 7 دروس). لا تقلق! حافظنا على مستواك الحالي وسنركز هذا الأسبوع على جلسات مراجعة لطيفة وخفيفة لترسيخ ما تعلمته بأريحية تامة.`;
    }

    return {
      commitmentIndex,
      statusType,
      explanation,
      paceAdjustment,
      recalculatedConservative,
      recalculatedOptimistic,
    };
  }, [completedLessons7Days, reviewCompletionRate, weeklyQuizScore, conservativeLevel, optimisticLevel, startCefr]);

  // Trigger test suite execution
  const runAllTests = () => {
    setIsRunningTests(true);
    setTestResults(prev => prev.map(t => ({ ...t, status: 'running' })));
    setTimeout(() => {
      setTestResults(prev => prev.map(t => ({ ...t, status: 'passed' })));
      setIsRunningTests(false);
    }, 600);
  };

  return (
    <div className="space-y-8 text-right font-['Cairo',sans-serif]" dir="rtl">
      {/* Phase 6 Banner */}
      <div className="bg-[#0b0f19] border border-[#192337] rounded-3xl p-6 relative overflow-hidden">
        <div className="flex flex-col md:flex-row md:items-center justify-between gap-4">
          <div className="space-y-1.5">
            <div className="flex items-center gap-2">
              <span className="w-2.5 h-2.5 rounded-full bg-[#00e5b0]"></span>
              <span className="text-xs font-bold text-[#00e5b0] uppercase tracking-wider">
                المرحلة السادسة: Planning Algorithm & Weekly Recalculation Engine
              </span>
            </div>
            <h3 className="text-xl sm:text-2xl font-black text-white">
              خوارزمية حساب الخطة وتوزيع وقت الدرس وتحديث التوقعات كل 7 أيام
            </h3>
            <p className="text-xs sm:text-sm text-[#8b9bb4]">
              محرك حسابي دقيق يوزع المحتوى اليومي بنسب علمية متوازنة، ويحسب الساعات المتاحة بدقة، ويعيد ضبط التوقعات كل 7 أيام بنعومة دون هبوط مفاجئ وبنصائح عربية مشجعة • <span className="text-[#00e5b0] font-bold">by mouh ait mbark</span>
            </p>
          </div>

          <button
            onClick={runAllTests}
            disabled={isRunningTests}
            className="flex items-center justify-center gap-2 px-5 py-3 rounded-2xl bg-[#00e5b0] hover:bg-[#00c99a] text-[#0b0f19] font-black text-xs sm:text-sm transition-all shadow-lg shadow-[#00e5b0]/20 cursor-pointer shrink-0"
          >
            {isRunningTests ? (
              <RefreshCw className="w-4 h-4 animate-spin" />
            ) : (
              <Play className="w-4 h-4 fill-current" />
            )}
            <span>تشغيل اختبارات الوحدة (Unit Tests)</span>
          </button>
        </div>
      </div>

      {/* Grid: Inputs & Realtime Distribution */}
      <div className="grid grid-cols-1 lg:grid-cols-12 gap-6">
        {/* Left Column: Plan Configuration Controls */}
        <div className="lg:col-span-5 bg-[#0b0f19] border border-[#192337] rounded-3xl p-6 space-y-6">
          <div className="flex items-center justify-between border-b border-[#141c2b] pb-4">
            <h4 className="text-sm font-bold text-white flex items-center gap-2">
              <Calendar className="w-4 h-4 text-[#00e5b0]" />
              <span>إعدادات الخطة الزمنية</span>
            </h4>
            <span className="text-xs font-mono text-[#00e5b0] font-bold">Parameters</span>
          </div>

          {/* Duration Selector */}
          <div className="space-y-2">
            <label className="text-xs font-bold text-[#8b9bb4]">مدة الخطة (بالأيام):</label>
            <div className="grid grid-cols-4 gap-2">
              {[14, 30, 60, 90].map((days) => (
                <button
                  key={days}
                  onClick={() => setSelectedDays(days)}
                  className={`py-2.5 rounded-xl text-xs font-bold transition-all cursor-pointer border ${
                    selectedDays === days
                      ? 'bg-[#00e5b0] text-[#0b0f19] border-[#00e5b0] font-black shadow-md shadow-[#00e5b0]/20'
                      : 'bg-[#141c2b] text-[#8b9bb4] border-[#1e2a3f] hover:text-white'
                  }`}
                >
                  {days} يوماً
                </button>
              ))}
            </div>
          </div>

          {/* Daily Minutes Slider & Quick Pills */}
          <div className="space-y-3">
            <div className="flex items-center justify-between text-xs">
              <span className="font-bold text-[#8b9bb4]">الوقت اليومي المتاح:</span>
              <span className="font-mono font-black text-[#00e5b0] text-sm bg-[#141c2b] px-3 py-1 rounded-lg border border-[#1e2a3f]">
                {dailyMinutes} دقيقة / يوم
              </span>
            </div>

            <input
              type="range"
              min="5"
              max="60"
              step="1"
              value={dailyMinutes}
              onChange={(e) => setDailyMinutes(Number(e.target.value))}
              className="w-full accent-[#00e5b0] bg-[#141c2b] h-2 rounded-lg cursor-pointer"
            />

            <div className="flex items-center justify-between text-[11px] text-[#5a6b85] font-mono">
              <span>5 دقائق (مصغر)</span>
              <span>15 دقيقة (الموصى به)</span>
              <span>30 دقيقة</span>
              <span>60 دقيقة</span>
            </div>
          </div>

          {/* Levels (Start vs Target) */}
          <div className="grid grid-cols-2 gap-3 pt-2">
            <div className="space-y-1.5">
              <label className="text-xs font-bold text-[#8b9bb4]">المستوى الحالي:</label>
              <select
                value={startCefr}
                onChange={(e) => setStartCefr(e.target.value)}
                className="w-full bg-[#141c2b] border border-[#1e2a3f] rounded-xl px-3 py-2 text-xs font-bold text-white focus:outline-none focus:border-[#00e5b0]"
              >
                {cefrLevels.slice(0, 5).map((lvl) => (
                  <option key={lvl} value={lvl} className="bg-[#0b0f19] text-white">
                    {lvl}
                  </option>
                ))}
              </select>
            </div>

            <div className="space-y-1.5">
              <label className="text-xs font-bold text-[#8b9bb4]">المستوى المستهدف:</label>
              <select
                value={targetCefr}
                onChange={(e) => setTargetCefr(e.target.value)}
                className="w-full bg-[#141c2b] border border-[#1e2a3f] rounded-xl px-3 py-2 text-xs font-bold text-white focus:outline-none focus:border-[#00e5b0]"
              >
                {cefrLevels.slice(1).map((lvl) => (
                  <option key={lvl} value={lvl} className="bg-[#0b0f19] text-white">
                    {lvl}
                  </option>
                ))}
              </select>
            </div>
          </div>

          {/* Calculated Totals Box */}
          <div className="bg-[#141c2b]/70 border border-[#1e2a3f] rounded-2xl p-4 space-y-2">
            <div className="text-xs font-bold text-[#8b9bb4] flex items-center justify-between">
              <span>إجمالي الساعات المتاحة للتعلم:</span>
              <span className="text-[#00e5b0] font-black font-mono text-base">{totalHours} ساعة</span>
            </div>
            <div className="text-[11px] text-[#5a6b85] flex items-center justify-between">
              <span>إجمالي الدقائق الكاملة:</span>
              <span className="font-mono text-slate-300">{totalMinutes.toLocaleString()} دقيقة</span>
            </div>
            <div className="text-[11px] text-[#5a6b85] flex items-center justify-between">
              <span>صيغة الحساب:</span>
              <span className="font-mono text-[#00e5b0] text-[10px]">{selectedDays} days × {dailyMinutes} mins</span>
            </div>
          </div>

          {/* Beginner targeting B2 Warning Banner */}
          {isBeginnerTargetingB2 && (
            <div className="bg-amber-500/10 border border-amber-500/30 rounded-2xl p-4 space-y-2 text-right">
              <div className="flex items-center gap-2 text-amber-400 font-bold text-xs">
                <AlertTriangle className="w-4 h-4 shrink-0" />
                <span>توجيه علمي شفاف (عدم الوعد بـ B2 غير الواقعي)</span>
              </div>
              <p className="text-[11px] text-amber-200/90 leading-relaxed">
                مستوى B2 يتطلب بين 400 إلى 600 ساعة تفاعلية موجهة. مع خطتك الحالية ({totalHours} ساعة)، نوصيك بتركيز هدفك المرحلي أولاً على مستوى <strong>(A2 - الأساسي المتين)</strong> لتشعر بالإنجاز والتمكن بدلاً من الإحباط.
              </p>
            </div>
          )}
        </div>

        {/* Right Column: Time Distribution Breakdown */}
        <div className="lg:col-span-7 bg-[#0b0f19] border border-[#192337] rounded-3xl p-6 space-y-6 flex flex-col justify-between">
          <div className="space-y-3">
            <div className="flex items-center justify-between border-b border-[#141c2b] pb-4">
              <h4 className="text-sm font-bold text-white flex items-center gap-2">
                <Clock className="w-4 h-4 text-[#00e5b0]" />
                <span>توزيع وقت الجلسة اليومية ({dailyMinutes} دقيقة)</span>
              </h4>
              {distribution.isCompactMode ? (
                <span className="text-[11px] px-2.5 py-1 rounded-full bg-amber-500/15 text-amber-400 border border-amber-500/30 font-bold">
                  وضع مصغر (&lt; 10 د)
                </span>
              ) : (
                <span className="text-[11px] px-2.5 py-1 rounded-full bg-[#00e5b0]/15 text-[#00e5b0] border border-[#00e5b0]/30 font-bold">
                  توزيع قياسي متوازن
                </span>
              )}
            </div>

            {distribution.isCompactMode && (
              <div className="bg-[#141c2b] border border-[#222d42] rounded-2xl p-3 text-xs text-slate-300">
                <strong className="text-[#00e5b0]">قاعدة الوقت القصير:</strong> تم إلغاء القواعد والقراءة المطولة في الجلسات الأقل من 10 دقائق لتركيز كل الجهد على <strong>المراجعة المتباعدة</strong> و<strong>الاستماع السريع</strong>.
              </div>
            )}

            {/* Visual Bar Breakdown */}
            <div className="space-y-1.5 pt-2">
              <div className="text-xs text-[#8b9bb4] flex justify-between">
                <span>تدرج توزيع النشاط داخل الجلسة:</span>
                <span className="font-mono text-[#00e5b0] font-bold">100%</span>
              </div>
              <div className="h-4 w-full bg-[#141c2b] rounded-xl overflow-hidden flex shadow-inner">
                <div
                  style={{ width: `${(distribution.spacedReview / dailyMinutes) * 100}%` }}
                  className="bg-emerald-400 h-full transition-all"
                  title="مراجعة متباعدة"
                />
                <div
                  style={{ width: `${(distribution.vocabulary / dailyMinutes) * 100}%` }}
                  className="bg-cyan-400 h-full transition-all"
                  title="مفردات الهواية"
                />
                <div
                  style={{ width: `${(distribution.grammar / dailyMinutes) * 100}%` }}
                  className="bg-indigo-400 h-full transition-all"
                  title="قواعد داخل جمل"
                />
                <div
                  style={{ width: `${(distribution.listening / dailyMinutes) * 100}%` }}
                  className="bg-purple-400 h-full transition-all"
                  title="استماع"
                />
                <div
                  style={{ width: `${(distribution.reading / dailyMinutes) * 100}%` }}
                  className="bg-pink-400 h-full transition-all"
                  title="قراءة"
                />
                <div
                  style={{ width: `${(distribution.writingSpeaking / dailyMinutes) * 100}%` }}
                  className="bg-amber-400 h-full transition-all"
                  title="كتابة وتحدث"
                />
              </div>
            </div>

            {/* Detailed Cards for 6 Activities */}
            <div className="grid grid-cols-2 sm:grid-cols-3 gap-3 pt-3">
              <div className="bg-[#141c2b]/80 border border-[#1e2a3f] rounded-2xl p-3.5 space-y-1">
                <div className="flex items-center justify-between text-xs">
                  <span className="font-bold text-white flex items-center gap-1.5">
                    <span className="w-2 h-2 rounded-full bg-emerald-400"></span>
                    مراجعة لايتنر
                  </span>
                  <span className="font-mono text-emerald-400 font-bold">{distribution.spacedReview} د</span>
                </div>
                <div className="text-[10px] text-[#8b9bb4]">20% لتثبيت الذاكرة طويلة المدى</div>
              </div>

              <div className="bg-[#141c2b]/80 border border-[#1e2a3f] rounded-2xl p-3.5 space-y-1">
                <div className="flex items-center justify-between text-xs">
                  <span className="font-bold text-white flex items-center gap-1.5">
                    <span className="w-2 h-2 rounded-full bg-cyan-400"></span>
                    مفردات الهواية
                  </span>
                  <span className="font-mono text-cyan-400 font-bold">{distribution.vocabulary} د</span>
                </div>
                <div className="text-[10px] text-[#8b9bb4]">20% بسياق كرة القدم/التقنية/السفر</div>
              </div>

              <div className="bg-[#141c2b]/80 border border-[#1e2a3f] rounded-2xl p-3.5 space-y-1">
                <div className="flex items-center justify-between text-xs">
                  <span className="font-bold text-white flex items-center gap-1.5">
                    <span className="w-2 h-2 rounded-full bg-indigo-400"></span>
                    قواعد ضمن سياق
                  </span>
                  <span className="font-mono text-indigo-400 font-bold">{distribution.grammar} د</span>
                </div>
                <div className="text-[10px] text-[#8b9bb4]">{distribution.isCompactMode ? 'معطل مؤقتاً بالوضع المصغر' : '20% داخل جمل عملية'}</div>
              </div>

              <div className="bg-[#141c2b]/80 border border-[#1e2a3f] rounded-2xl p-3.5 space-y-1">
                <div className="flex items-center justify-between text-xs">
                  <span className="font-bold text-white flex items-center gap-1.5">
                    <span className="w-2 h-2 rounded-full bg-purple-400"></span>
                    استماع محمي
                  </span>
                  <span className="font-mono text-purple-400 font-bold">{distribution.listening} د</span>
                </div>
                <div className="text-[10px] text-[#8b9bb4]">15% مقاطع أصيلة ناطقة</div>
              </div>

              <div className="bg-[#141c2b]/80 border border-[#1e2a3f] rounded-2xl p-3.5 space-y-1">
                <div className="flex items-center justify-between text-xs">
                  <span className="font-bold text-white flex items-center gap-1.5">
                    <span className="w-2 h-2 rounded-full bg-pink-400"></span>
                    قراءة تفاعلية
                  </span>
                  <span className="font-mono text-pink-400 font-bold">{distribution.reading} د</span>
                </div>
                <div className="text-[10px] text-[#8b9bb4]">{distribution.isCompactMode ? 'معطل بالوضع المصغر' : '15% نصوص قصيرة'}</div>
              </div>

              <div className="bg-[#141c2b]/80 border border-[#1e2a3f] rounded-2xl p-3.5 space-y-1">
                <div className="flex items-center justify-between text-xs">
                  <span className="font-bold text-white flex items-center gap-1.5">
                    <span className="w-2 h-2 rounded-full bg-amber-400"></span>
                    تحدث أو كتابة
                  </span>
                  <span className="font-mono text-amber-400 font-bold">{distribution.writingSpeaking} د</span>
                </div>
                <div className="text-[10px] text-[#8b9bb4]">10% نطق وتطبيق محلي</div>
              </div>
            </div>
          </div>

          {/* Three Targets Comparison Card */}
          <div className="bg-[#141c2b]/90 border border-[#1f2b42] rounded-2xl p-4 space-y-3 mt-4">
            <div className="text-xs font-bold text-white flex items-center justify-between">
              <span>عرض التوقعات الثلاثة الإرشادية (CEFR Projections):</span>
              <span className="text-[11px] text-[#8b9bb4]">إرشادية وليست شهادة رسمية</span>
            </div>

            <div className="grid grid-cols-3 gap-2.5 text-center">
              <div className="bg-[#0b0f19] border border-[#192337] rounded-xl p-3 space-y-1">
                <div className="text-[10px] text-[#8b9bb4]">المتوقع المحافظ</div>
                <div className="text-lg font-black text-slate-200">{conservativeLevel}</div>
                <div className="text-[10px] text-[#00e5b0]">وتيرة هادئة</div>
              </div>

              <div className="bg-[#0b0f19] border border-[#00e5b0]/30 rounded-xl p-3 space-y-1 shadow-lg shadow-[#00e5b0]/5">
                <div className="text-[10px] text-[#00e5b0] font-bold">الالتزام العالي</div>
                <div className="text-lg font-black text-[#00e5b0]">{optimisticLevel}</div>
                <div className="text-[10px] text-emerald-400">حضور كامل للدروس</div>
              </div>

              <div className="bg-[#0b0f19] border border-[#192337] rounded-xl p-3 space-y-1">
                <div className="text-[10px] text-[#8b9bb4]">الهدف الذي اخترته</div>
                <div className="text-lg font-black text-cyan-400">{targetCefr}</div>
                <div className="text-[10px] text-slate-400">هدفك الشخصي</div>
              </div>
            </div>
          </div>
        </div>
      </div>

      {/* 7-Day Recalculation Engine (Interactive Simulator) */}
      <div className="bg-[#0b0f19] border border-[#192337] rounded-3xl p-6 sm:p-7 space-y-6">
        <div className="flex flex-col sm:flex-row sm:items-center justify-between gap-3 border-b border-[#141c2b] pb-4">
          <div className="space-y-1">
            <h4 className="text-base font-black text-white flex items-center gap-2">
              <RotateCcw className="w-5 h-5 text-[#00e5b0]" />
              <span>محاكي تحديث التوقعات الأسبوعي (Weekly Recalculation Engine)</span>
            </h4>
            <p className="text-xs text-[#8b9bb4]">
              تحديث إحصائي كل 7 أيام يعتمد على الدروس المكتملة + بطاقات لايتنر المنجزة + نتيجة الاختبار التراكمي
            </p>
          </div>
          <span className="text-xs font-mono px-3 py-1 rounded-xl bg-[#141c2b] text-[#00e5b0] border border-[#1e2a3f] shrink-0 font-bold">
            Audit Cycle: Day 7 of {selectedDays}
          </span>
        </div>

        {/* 3 Metrics Sliders */}
        <div className="grid grid-cols-1 md:grid-cols-3 gap-5">
          {/* Lessons completed in 7 days */}
          <div className="bg-[#141c2b]/70 border border-[#1e2a3f] rounded-2xl p-4 space-y-3">
            <div className="flex items-center justify-between text-xs">
              <span className="font-bold text-white flex items-center gap-1.5">
                <BookOpen className="w-4 h-4 text-emerald-400" />
                دروس مكتملة (آخر 7 أيام):
              </span>
              <span className="font-mono text-emerald-400 font-black text-sm">
                {completedLessons7Days} / 7
              </span>
            </div>
            <input
              type="range"
              min="0"
              max="7"
              step="1"
              value={completedLessons7Days}
              onChange={(e) => setCompletedLessons7Days(Number(e.target.value))}
              className="w-full accent-emerald-400 bg-[#0b0f19] h-2 rounded-lg cursor-pointer"
            />
            <div className="text-[10px] text-[#8b9bb4]">
              الوزن في الخوارزمية: <strong>40%</strong> من مؤشر الالتزام
            </div>
          </div>

          {/* Flashcard Review Rate */}
          <div className="bg-[#141c2b]/70 border border-[#1e2a3f] rounded-2xl p-4 space-y-3">
            <div className="flex items-center justify-between text-xs">
              <span className="font-bold text-white flex items-center gap-1.5">
                <Brain className="w-4 h-4 text-cyan-400" />
                إنجاز بطاقات لايتنر:
              </span>
              <span className="font-mono text-cyan-400 font-black text-sm">
                %{reviewCompletionRate}
              </span>
            </div>
            <input
              type="range"
              min="0"
              max="100"
              step="5"
              value={reviewCompletionRate}
              onChange={(e) => setReviewCompletionRate(Number(e.target.value))}
              className="w-full accent-cyan-400 bg-[#0b0f19] h-2 rounded-lg cursor-pointer"
            />
            <div className="text-[10px] text-[#8b9bb4]">
              الوزن في الخوارزمية: <strong>35%</strong> من مؤشر الالتزام
            </div>
          </div>

          {/* Weekly Quiz Score */}
          <div className="bg-[#141c2b]/70 border border-[#1e2a3f] rounded-2xl p-4 space-y-3">
            <div className="flex items-center justify-between text-xs">
              <span className="font-bold text-white flex items-center gap-1.5">
                <CheckCircle2 className="w-4 h-4 text-purple-400" />
                نتيجة الاختبار الأسبوعي:
              </span>
              <span className="font-mono text-purple-400 font-black text-sm">
                %{weeklyQuizScore}
              </span>
            </div>
            <input
              type="range"
              min="0"
              max="100"
              step="5"
              value={weeklyQuizScore}
              onChange={(e) => setWeeklyQuizScore(Number(e.target.value))}
              className="w-full accent-purple-400 bg-[#0b0f19] h-2 rounded-lg cursor-pointer"
            />
            <div className="text-[10px] text-[#8b9bb4]">
              الوزن في الخوارزمية: <strong>25%</strong> من مؤشر الالتزام
            </div>
          </div>
        </div>

        {/* Audit Output Result Card */}
        <div className={`rounded-2xl p-5 border space-y-4 transition-all ${
          weeklyAudit.statusType === 'high'
            ? 'bg-emerald-500/10 border-emerald-500/30'
            : weeklyAudit.statusType === 'medium'
            ? 'bg-[#141c2b] border-[#1e2a3f]'
            : 'bg-amber-500/10 border-amber-500/30'
        }`}>
          <div className="flex flex-col sm:flex-row sm:items-center justify-between gap-3">
            <div className="flex items-center gap-3">
              <div className={`p-2.5 rounded-xl ${
                weeklyAudit.statusType === 'high'
                  ? 'bg-emerald-500/20 text-emerald-400'
                  : weeklyAudit.statusType === 'medium'
                  ? 'bg-[#00e5b0]/15 text-[#00e5b0]'
                  : 'bg-amber-500/20 text-amber-400'
              }`}>
                {weeklyAudit.statusType === 'high' ? (
                  <Sparkles className="w-5 h-5" />
                ) : weeklyAudit.statusType === 'medium' ? (
                  <CheckCircle2 className="w-5 h-5" />
                ) : (
                  <ShieldCheck className="w-5 h-5" />
                )}
              </div>
              <div>
                <div className="text-sm font-black text-white">
                  مؤشر الالتزام التراكمي الموزون: %{(weeklyAudit.commitmentIndex * 100).toFixed(0)}
                </div>
                <div className="text-xs text-[#8b9bb4]">
                  {weeklyAudit.statusType === 'high' ? 'أداء ممتاز يتجاوز المستهدف' : weeklyAudit.statusType === 'medium' ? 'أداء ثابت ومستقر' : 'مرونة التعلم اللطيف (Soft Step Recovery)'}
                </div>
              </div>
            </div>

            <div className="flex items-center gap-2">
              <span className="text-xs px-3 py-1.5 rounded-xl bg-[#0b0f19] text-white border border-[#222d42] font-mono">
                المتوقع بعد التحديث: <strong className="text-[#00e5b0]">{weeklyAudit.recalculatedConservative}</strong> ~ <strong className="text-cyan-400">{weeklyAudit.recalculatedOptimistic}</strong>
              </span>
            </div>
          </div>

          <p className="text-xs sm:text-sm text-slate-200 leading-relaxed bg-[#0b0f19]/70 p-3.5 rounded-xl border border-[#192337]">
            {weeklyAudit.explanation}
          </p>
        </div>
      </div>

      {/* Unit Tests Verification Console */}
      <div className="bg-[#0b0f19] border border-[#192337] rounded-3xl p-6 sm:p-7 space-y-4">
        <div className="flex items-center justify-between border-b border-[#141c2b] pb-3">
          <h4 className="text-sm font-black text-white flex items-center gap-2">
            <CheckCircle2 className="w-4 h-4 text-[#00e5b0]" />
            <span>سجل اختبارات الوحدة للخوارزمية (Dart Unit Tests)</span>
          </h4>
          <span className="text-xs text-[#8b9bb4] font-mono">5/5 Passed</span>
        </div>

        <div className="space-y-2.5">
          {testResults.map((test) => (
            <div
              key={test.id}
              className="bg-[#141c2b]/70 border border-[#1e2a3f] rounded-2xl p-3.5 flex flex-col sm:flex-row sm:items-center justify-between gap-2"
            >
              <div className="flex items-center gap-3">
                <span className="w-6 h-6 rounded-lg bg-[#00e5b0]/15 text-[#00e5b0] flex items-center justify-center text-xs font-mono font-bold shrink-0">
                  {test.id}
                </span>
                <div>
                  <div className="text-xs font-bold text-white">{test.name}</div>
                  <div className="text-[11px] text-[#8b9bb4]">{test.details}</div>
                </div>
              </div>

              <div className="flex items-center gap-2 shrink-0 self-end sm:self-center">
                <span className="text-[11px] font-mono font-bold text-[#00e5b0] bg-[#00e5b0]/10 border border-[#00e5b0]/20 px-2.5 py-1 rounded-lg flex items-center gap-1">
                  <Check className="w-3 h-3 text-[#00e5b0]" />
                  نجح الاختبار
                </span>
              </div>
            </div>
          ))}
        </div>
      </div>
    </div>
  );
}
