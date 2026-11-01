import { useState } from 'react';
import { Smartphone, ChevronLeft, ChevronRight, Volume2, CheckCircle2, Award, BookOpen, ShieldCheck, Zap } from 'lucide-react';

export function MobilePreviewModal() {
  const [currentScreen, setCurrentScreen] = useState<number>(0);

  const screens = [
    {
      id: 'welcome',
      title: 'شاشة الترحيب (Welcome)',
      render: () => (
        <div className="flex flex-col h-full justify-between p-6 text-center">
          <div className="mt-8 space-y-4">
            <div className="w-20 h-20 mx-auto rounded-3xl bg-gradient-to-tr from-amber-500 to-emerald-500 flex items-center justify-center shadow-xl shadow-amber-500/20">
              <BookOpen className="w-10 h-10 text-slate-950 font-bold" />
            </div>
            <h2 className="text-2xl font-black text-white">English Journey 60</h2>
            <p className="text-sm text-amber-400 font-semibold">رحلتك المتقنة لتعلم الإنجليزية</p>
            <div className="inline-flex items-center gap-1.5 px-3 py-1 rounded-full bg-emerald-500/10 border border-emerald-500/30 text-emerald-400 text-xs font-medium">
              <ShieldCheck className="w-3.5 h-3.5" />
              يعمل دون اتصال بالإنترنت بنسبة 100%
            </div>
            <p className="text-xs text-slate-400 max-w-xs mx-auto leading-relaxed pt-2">
              تطبيق مجاني بالكامل بدون تسجيل دخول أو إعلانات، مصمم ليتناسب مع وقتك وهواياتك المفضلة.
            </p>
          </div>
          <button
            onClick={() => setCurrentScreen(1)}
            className="w-full py-3.5 rounded-2xl bg-amber-500 hover:bg-amber-400 text-slate-950 font-bold text-sm shadow-lg shadow-amber-500/20 transition cursor-pointer"
          >
            ابدأ رحلتك الآن
          </button>
        </div>
      ),
    },
    {
      id: 'duration',
      title: 'اختيار مدة الخطة (Duration)',
      render: () => (
        <div className="flex flex-col h-full justify-between p-6">
          <div className="space-y-4">
            <div className="text-xs text-amber-400 font-semibold">الخطوة 1 من 4</div>
            <h3 className="text-lg font-bold text-white">كم يوماً تريد أن تكون مدة رحلتك؟</h3>
            <p className="text-xs text-slate-400">سنبني خطتك اليومية بناءً على الأيام المتاحة.</p>
            <div className="grid grid-cols-2 gap-3 pt-2">
              {[
                { days: 14, label: 'أسبوعان مكثفان' },
                { days: 30, label: 'شهر متوازن' },
                { days: 60, label: '60 يوماً (موصى به)', popular: true },
                { days: 90, label: '3 أشهر عميقة' },
              ].map((d) => (
                <div
                  key={d.days}
                  className={`p-4 rounded-2xl border text-center cursor-pointer transition ${
                    d.days === 60
                      ? 'bg-amber-500/20 border-amber-500 text-white'
                      : 'bg-slate-900 border-slate-800 text-slate-300'
                  }`}
                >
                  <div className="text-2xl font-black text-amber-400">{d.days}</div>
                  <div className="text-xs mt-1 font-medium">{d.label}</div>
                </div>
              ))}
            </div>
          </div>
          <button
            onClick={() => setCurrentScreen(2)}
            className="w-full py-3.5 rounded-2xl bg-amber-500 text-slate-950 font-bold text-sm cursor-pointer"
          >
            متابعة إلى الوقت اليومي
          </button>
        </div>
      ),
    },
    {
      id: 'hobbies',
      title: 'تخصيص الهواية (Hobbies)',
      render: () => (
        <div className="flex flex-col h-full justify-between p-6">
          <div className="space-y-4">
            <div className="text-xs text-amber-400 font-semibold">الخطوة 2 من 4</div>
            <h3 className="text-lg font-bold text-white">ما هي هواياتك واهتماماتك؟</h3>
            <p className="text-xs text-slate-400">سيتحدث كل درس ومثال ومحادثة في سياق ما تحب.</p>
            <div className="space-y-2.5 pt-2">
              {[
                { name: 'السفر والسياحة', desc: 'المطار، الفندق، التذاكر والمدن', active: true },
                { name: 'كرة القدم والرياضة', desc: 'الملعب، الفرق، المباريات والنتائج' },
                { name: 'التكنولوجيا والبرمجة', desc: 'الحاسوب، الإنترنت، والتطبيقات' },
              ].map((h, i) => (
                <div
                  key={i}
                  className={`p-3.5 rounded-2xl border flex items-center justify-between cursor-pointer ${
                    h.active
                      ? 'bg-amber-500/15 border-amber-500 text-white'
                      : 'bg-slate-900 border-slate-800 text-slate-400'
                  }`}
                >
                  <div>
                    <div className="text-sm font-bold text-white">{h.name}</div>
                    <div className="text-[11px] text-slate-400 mt-0.5">{h.desc}</div>
                  </div>
                  {h.active && <CheckCircle2 className="w-5 h-5 text-amber-400" />}
                </div>
              ))}
            </div>
          </div>
          <button
            onClick={() => setCurrentScreen(3)}
            className="w-full py-3.5 rounded-2xl bg-amber-500 text-slate-950 font-bold text-sm cursor-pointer"
          >
            متابعة إلى اختبار المستوى
          </button>
        </div>
      ),
    },
    {
      id: 'plan_dashboard',
      title: 'لوحة الخطة اليومية (Plan Dashboard)',
      render: () => (
        <div className="flex flex-col h-full justify-between p-5 space-y-4">
          <div>
            <div className="flex items-center justify-between">
              <div>
                <span className="text-[10px] text-amber-400 font-semibold">رحلة الـ 60 يوماً</span>
                <h3 className="text-base font-bold text-white">اليوم 1 • أساسيات المطار</h3>
              </div>
              <span className="text-xs px-2.5 py-1 rounded-full bg-slate-800 text-emerald-400 font-mono">
                15 دقيقة
              </span>
            </div>

            {/* Prediction Card */}
            <div className="mt-3 p-3.5 rounded-2xl bg-slate-900 border border-slate-800 space-y-2">
              <div className="text-[11px] font-semibold text-slate-400 flex items-center justify-between">
                <span>توقع المستوى لنهاية الرحلة:</span>
                <span className="text-amber-400 font-bold">A2 (محافظ) / B1 (التزام عالي)</span>
              </div>
              <div className="w-full bg-slate-950 h-2 rounded-full overflow-hidden">
                <div className="bg-amber-500 h-full w-[12%]"></div>
              </div>
              <div className="text-[10px] text-slate-500">
                المستهدف: B1 • لا وعود وهمية بـ B2 دون ساعات كافية
              </div>
            </div>

            {/* Daily Lesson Card */}
            <div className="mt-3 p-4 rounded-2xl bg-gradient-to-br from-amber-500/20 to-emerald-500/10 border border-amber-500/40 space-y-2">
              <div className="flex items-center justify-between">
                <span className="text-[10px] font-bold text-amber-300">درس اليوم التفاعلي</span>
                <Volume2 className="w-4 h-4 text-amber-400" />
              </div>
              <div className="text-sm font-bold text-white">في المطار: إنهاء إجراءات السفر</div>
              <div className="text-xs text-slate-300">8 مفردات جديدة • 5 عبارات • حوار واقعي من 6 أسطر</div>
            </div>
          </div>

          <button
            onClick={() => setCurrentScreen(0)}
            className="w-full py-3 rounded-2xl bg-emerald-500 text-slate-950 font-bold text-xs cursor-pointer"
          >
            العودة للبداية
          </button>
        </div>
      ),
    },
  ];

  return (
    <div className="bg-slate-900 border border-slate-800 rounded-3xl p-6 sm:p-8">
      <div className="flex flex-col sm:flex-row sm:items-center justify-between gap-3 mb-6">
        <div>
          <h3 className="text-xl font-bold text-white flex items-center gap-2">
            <Smartphone className="w-5 h-5 text-amber-400" />
            <span>معاينة واجهات تطبيق Android المتوقعة (Mobile Screen Simulator)</span>
          </h3>
          <p className="text-xs text-slate-400 mt-1">
            شاشات التطبيق العربية (RTL) المصممة للعمل دون إنترنت، مع خط Cairo الواضح والأزرار الكبيرة المناسبة للهاتف.
          </p>
        </div>
        <div className="flex items-center gap-2">
          <button
            onClick={() => setCurrentScreen((prev) => (prev > 0 ? prev - 1 : screens.length - 1))}
            className="p-2 rounded-xl bg-slate-800 hover:bg-slate-700 text-slate-300 transition cursor-pointer"
          >
            <ChevronRight className="w-4 h-4" />
          </button>
          <span className="text-xs font-mono text-slate-400 px-2">
            {currentScreen + 1} / {screens.length}
          </span>
          <button
            onClick={() => setCurrentScreen((prev) => (prev < screens.length - 1 ? prev + 1 : 0))}
            className="p-2 rounded-xl bg-slate-800 hover:bg-slate-700 text-slate-300 transition cursor-pointer"
          >
            <ChevronLeft className="w-4 h-4" />
          </button>
        </div>
      </div>

      <div className="flex justify-center py-4">
        {/* Mock Android Frame */}
        <div className="w-[320px] h-[580px] bg-slate-950 rounded-[40px] border-4 border-slate-700 shadow-2xl relative overflow-hidden flex flex-col">
          {/* Top Notch / Speaker Bar */}
          <div className="w-28 h-4 bg-slate-800 mx-auto rounded-b-xl flex items-center justify-center">
            <div className="w-8 h-1 bg-slate-700 rounded-full"></div>
          </div>

          {/* Active Screen Content */}
          <div className="flex-1 overflow-y-auto">
            {screens[currentScreen].render()}
          </div>

          {/* Bottom Home Indicator */}
          <div className="w-28 h-1 bg-slate-700 mx-auto rounded-full mb-2"></div>
        </div>
      </div>
    </div>
  );
}
