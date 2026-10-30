import { useState, useMemo } from 'react';
import { Calculator, AlertTriangle, CheckCircle, Clock, Calendar, Target, Award, Sparkles, PieChart } from 'lucide-react';
import { calculateCefrProjection, CEFR_LEVELS } from '../data/mockData';

export function CefrSimulatorTab() {
  const [days, setDays] = useState<number>(60);
  const [dailyMinutes, setDailyMinutes] = useState<number>(15);
  const [currentLevel, setCurrentLevel] = useState<string>('Pre-A1');
  const [targetLevel, setTargetLevel] = useState<string>('B2');

  const projection = useMemo(() => {
    return calculateCefrProjection(currentLevel, targetLevel, days, dailyMinutes);
  }, [currentLevel, targetLevel, days, dailyMinutes]);

  const daysOptions = [14, 30, 60, 90];
  const minutesOptions = [5, 10, 15, 20, 30, 45, 60];

  return (
    <div className="space-y-6">
      {/* Intro Header */}
      <div className="bg-slate-900 border border-slate-800 rounded-3xl p-6 sm:p-8">
        <div className="flex items-center gap-2 text-xs font-semibold text-amber-400 mb-1">
          <Sparkles className="w-4 h-4" />
          <span>Interactive Algorithm Workbench</span>
        </div>
        <h2 className="text-xl sm:text-2xl font-bold text-white">
          محاكي خوارزمية التوقع الواقعي لمستوى CEFR وتوزيع وقت الدرس
        </h2>
        <p className="text-xs sm:text-sm text-slate-400 mt-1 max-w-3xl leading-relaxed">
          تطبيق مباشر لقواعد الخوارزمية الصارمة: <strong>لا وعود وهمية بالوصول لـ B2 خلال 60 يوماً لمبتدئ يدرس وقتاً قليلاً</strong>. يعرض المحاكي المستويات الثلاثة والتنبيه اللطيف والهدف المرحلي البديل.
        </p>
      </div>

      {/* Simulator Controls & Output Grid */}
      <div className="grid grid-cols-1 lg:grid-cols-12 gap-6">
        {/* Controls Column */}
        <div className="lg:col-span-5 space-y-5 bg-slate-900 border border-slate-800 rounded-3xl p-6">
          <h3 className="text-sm font-bold text-slate-300 pb-3 border-b border-slate-800 flex items-center gap-2">
            <Target className="w-4 h-4 text-amber-400" />
            <span>مدخلات المتعلم (Onboarding Inputs)</span>
          </h3>

          {/* Current Level */}
          <div>
            <label className="text-xs font-semibold text-slate-400 block mb-2">
              1. المستوى الحالي (نتيجة اختبار البداية):
            </label>
            <div className="grid grid-cols-3 gap-2">
              {CEFR_LEVELS.slice(0, 5).map((lvl) => (
                <button
                  key={lvl.code}
                  onClick={() => setCurrentLevel(lvl.code)}
                  className={`p-2 rounded-xl text-center border transition cursor-pointer ${
                    currentLevel === lvl.code
                      ? 'bg-amber-500 text-slate-950 font-bold border-amber-400 shadow'
                      : 'bg-slate-950 border-slate-800 text-slate-300 hover:border-slate-700'
                  }`}
                >
                  <div className="text-xs">{lvl.code}</div>
                  <div className="text-[10px] opacity-75">{lvl.titleAr}</div>
                </button>
              ))}
            </div>
          </div>

          {/* Target Level */}
          <div>
            <label className="text-xs font-semibold text-slate-400 block mb-2">
              2. المستوى المستهدف الذي يطلبه المستخدم:
            </label>
            <div className="grid grid-cols-3 gap-2">
              {CEFR_LEVELS.slice(1).map((lvl) => (
                <button
                  key={lvl.code}
                  onClick={() => setTargetLevel(lvl.code)}
                  className={`p-2 rounded-xl text-center border transition cursor-pointer ${
                    targetLevel === lvl.code
                      ? 'bg-emerald-500 text-slate-950 font-bold border-emerald-400 shadow'
                      : 'bg-slate-950 border-slate-800 text-slate-300 hover:border-slate-700'
                  }`}
                >
                  <div className="text-xs">{lvl.code}</div>
                  <div className="text-[10px] opacity-75">{lvl.titleAr}</div>
                </button>
              ))}
            </div>
          </div>

          {/* Days */}
          <div>
            <label className="text-xs font-semibold text-slate-400 block mb-2 flex items-center gap-1.5">
              <Calendar className="w-3.5 h-3.5 text-cyan-400" />
              <span>3. مدة الخطة المحددة:</span>
            </label>
            <div className="grid grid-cols-4 gap-2">
              {daysOptions.map((d) => (
                <button
                  key={d}
                  onClick={() => setDays(d)}
                  className={`py-2 rounded-xl text-center border transition cursor-pointer font-bold text-xs ${
                    days === d
                      ? 'bg-cyan-500 text-slate-950 border-cyan-400'
                      : 'bg-slate-950 border-slate-800 text-slate-300 hover:border-slate-700'
                  }`}
                >
                  {d} يوماً
                </button>
              ))}
            </div>
          </div>

          {/* Daily Minutes */}
          <div>
            <label className="text-xs font-semibold text-slate-400 block mb-2 flex items-center gap-1.5">
              <Clock className="w-3.5 h-3.5 text-amber-400" />
              <span>4. الدقائق اليومية المتاحة:</span>
            </label>
            <div className="grid grid-cols-4 gap-2">
              {minutesOptions.map((m) => (
                <button
                  key={m}
                  onClick={() => setDailyMinutes(m)}
                  className={`py-2 rounded-xl text-center border transition cursor-pointer font-bold text-xs ${
                    dailyMinutes === m
                      ? 'bg-amber-500 text-slate-950 border-amber-400'
                      : 'bg-slate-950 border-slate-800 text-slate-300 hover:border-slate-700'
                  }`}
                >
                  {m} دقيقة
                </button>
              ))}
            </div>
            {dailyMinutes < 10 && (
              <p className="text-[11px] text-amber-400/90 mt-2 bg-amber-500/10 p-2 rounded-xl border border-amber-500/20">
                ⚠️ الوقت أقل من 10 دقائق: سيتم تقليص القواعد والأنشطة الإضافية مع صيانة المراجعة والاستماع.
              </p>
            )}
          </div>
        </div>

        {/* Results Column */}
        <div className="lg:col-span-7 space-y-5">
          {/* Three Tier Prediction Display */}
          <div className="bg-slate-900 border border-slate-800 rounded-3xl p-6">
            <h3 className="text-sm font-bold text-slate-300 mb-4 flex items-center gap-2">
              <Award className="w-4 h-4 text-emerald-400" />
              <span>المستويات الثلاثة الإلزامية المحسوبة:</span>
            </h3>

            <div className="grid grid-cols-1 sm:grid-cols-3 gap-3">
              {/* Conservative */}
              <div className="bg-slate-950 border border-slate-800 rounded-2xl p-4 text-center">
                <div className="text-[11px] font-medium text-slate-400">1. المتوقع المحافظ</div>
                <div className="text-2xl font-black text-amber-400 mt-1">
                  {projection.conservative.code}
                </div>
                <div className="text-[11px] text-slate-300 mt-0.5">
                  {projection.conservative.titleAr}
                </div>
                <div className="text-[10px] text-slate-500 mt-1">بوتيرة تعلم اعتيادية</div>
              </div>

              {/* Optimistic */}
              <div className="bg-slate-950 border border-emerald-500/30 rounded-2xl p-4 text-center shadow-lg shadow-emerald-500/5">
                <div className="text-[11px] font-medium text-emerald-400">2. عند الالتزام العالي</div>
                <div className="text-2xl font-black text-emerald-400 mt-1">
                  {projection.optimistic.code}
                </div>
                <div className="text-[11px] text-slate-300 mt-0.5">
                  {projection.optimistic.titleAr}
                </div>
                <div className="text-[10px] text-emerald-400/70 mt-1">بأقصى ممارسة يومية</div>
              </div>

              {/* Target */}
              <div className="bg-slate-950 border border-slate-800 rounded-2xl p-4 text-center">
                <div className="text-[11px] font-medium text-slate-400">3. المستهدف المطلوب</div>
                <div className="text-2xl font-black text-cyan-400 mt-1">
                  {projection.target.code}
                </div>
                <div className="text-[11px] text-slate-300 mt-0.5">
                  {projection.target.titleAr}
                </div>
                <div className="text-[10px] text-slate-500 mt-1">اختيار المستخدم</div>
              </div>
            </div>

            {/* Total Hours Badge */}
            <div className="mt-4 p-3 rounded-2xl bg-slate-950/70 border border-slate-800 flex items-center justify-between text-xs text-slate-300">
              <span className="flex items-center gap-1.5">
                <Clock className="w-4 h-4 text-amber-400" />
                <span>إجمالي وقت الدراسة بالخطة:</span>
              </span>
              <span className="font-bold text-white font-mono">
                {days} يوماً × {dailyMinutes} دقيقة = {projection.totalMinutes} دقيقة ({projection.totalHours.toFixed(1)} ساعة إجمالية)
              </span>
            </div>
          </div>

          {/* Gentle Realistic Explanation Card */}
          <div
            className={`rounded-3xl p-6 border ${
              projection.isTargetRealistic
                ? 'bg-emerald-950/20 border-emerald-500/30 text-emerald-200'
                : 'bg-amber-950/20 border-amber-500/30 text-amber-200'
            }`}
          >
            <div className="flex items-start gap-3">
              {projection.isTargetRealistic ? (
                <CheckCircle className="w-5 h-5 text-emerald-400 shrink-0 mt-0.5" />
              ) : (
                <AlertTriangle className="w-5 h-5 text-amber-400 shrink-0 mt-0.5" />
              )}
              <div>
                <h4 className="text-sm font-bold text-white mb-1.5">
                  {projection.isTargetRealistic
                    ? 'هدف واقعي ومتوافق مع وتيرة الدراسة'
                    : 'رسالة إرشادية وتحديد هدف مرحلي واقعي'}
                </h4>
                <p className="text-xs sm:text-sm leading-relaxed text-slate-300">
                  {projection.explanationAr}
                </p>
                {!projection.isTargetRealistic && (
                  <div className="mt-3 inline-flex items-center gap-2 px-3 py-1.5 rounded-xl bg-amber-500/20 border border-amber-500/40 text-amber-300 text-xs font-semibold">
                    <span>الهدف المرحلي الموصى به أولاً:</span>
                    <span className="font-bold text-white">
                      {projection.suggestedMilestone.code} ({projection.suggestedMilestone.titleAr})
                    </span>
                  </div>
                )}
              </div>
            </div>
          </div>

          {/* Lesson Time Distribution Card */}
          <div className="bg-slate-900 border border-slate-800 rounded-3xl p-6">
            <div className="flex items-center justify-between mb-4">
              <div className="flex items-center gap-2">
                <PieChart className="w-4 h-4 text-cyan-400" />
                <h3 className="text-sm font-bold text-slate-200">
                  توزيع وقت الدرس اليومي ({dailyMinutes} دقيقة)
                </h3>
              </div>
              <span className="text-xs text-slate-400">
                {dailyMinutes < 10 ? 'وضع مصغر (حماية المراجعة)' : 'توزيع قياسي متوازن'}
              </span>
            </div>

            <div className="grid grid-cols-2 sm:grid-cols-3 gap-2.5">
              <div className="bg-slate-950 p-3 rounded-2xl border border-slate-800 text-center">
                <span className="text-[10px] text-slate-400 block">مراجعة متباعدة</span>
                <span className="text-lg font-bold text-amber-400">
                  {projection.distribution.spaced_review} د
                </span>
              </div>
              <div className="bg-slate-950 p-3 rounded-2xl border border-slate-800 text-center">
                <span className="text-[10px] text-slate-400 block">استماع وفهم</span>
                <span className="text-lg font-bold text-emerald-400">
                  {projection.distribution.listening} د
                </span>
              </div>
              <div className="bg-slate-950 p-3 rounded-2xl border border-slate-800 text-center">
                <span className="text-[10px] text-slate-400 block">مفردات بسياق الهواية</span>
                <span className="text-lg font-bold text-cyan-400">
                  {projection.distribution.vocabulary} د
                </span>
              </div>
              <div className="bg-slate-950 p-3 rounded-2xl border border-slate-800 text-center">
                <span className="text-[10px] text-slate-400 block">قواعد داخل جمل</span>
                <span className="text-lg font-bold text-slate-300">
                  {projection.distribution.grammar} د
                </span>
              </div>
              <div className="bg-slate-950 p-3 rounded-2xl border border-slate-800 text-center">
                <span className="text-[10px] text-slate-400 block">قراءة واستيعاب</span>
                <span className="text-lg font-bold text-indigo-400">
                  {projection.distribution.reading} د
                </span>
              </div>
              <div className="bg-slate-950 p-3 rounded-2xl border border-slate-800 text-center">
                <span className="text-[10px] text-slate-400 block">تحدث أو كتابة</span>
                <span className="text-lg font-bold text-rose-400">
                  {projection.distribution.writing_speaking} د
                </span>
              </div>
            </div>
          </div>
        </div>
      </div>
    </div>
  );
}
