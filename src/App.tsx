import { Suspense, lazy, useState } from 'react';
import { Header } from './components/Header';

/**
 * كل تبويبات اللوحة تُحمَّل عند الطلب (lazy) بدل تحميلها كلها مع الصفحة الأولى.
 * هذا يفصل الحزم الثقيلة (MobileSimulator، Recharts، محركات AI) عن الحزمة الأساسية،
 * فلا يدفعها من لا يفتح تلك التبويبات.
 */
const TAB_LOADERS = {
  progress_dashboard: () =>
    import('./components/ProgressDashboardTab').then((m) => ({ default: m.ProgressDashboardTab })),
  ai_live_call: () =>
    import('./components/AiLiveCallTab').then((m) => ({ default: m.AiLiveCallTab })),
  ai_speaking_agent: () =>
    import('./components/AiSpeakingAgentTab').then((m) => ({ default: m.AiSpeakingAgentTab })),
  simulator: () => import('./components/MobileSimulator').then((m) => ({ default: m.MobileSimulator })),
  phase2_flutter: () =>
    import('./components/Phase2FlutterCodeTab').then((m) => ({ default: m.Phase2FlutterCodeTab })),
  android_apk: () =>
    import('./components/AndroidApkTab').then((m) => ({ default: m.AndroidApkTab })),
  architecture: () =>
    import('./components/ArchitectureTab').then((m) => ({ default: m.ArchitectureTab })),
  database_schema: () =>
    import('./components/DatabaseSchemaTab').then((m) => ({ default: m.DatabaseSchemaTab })),
  dart_models: () => import('./components/DartModelsTab').then((m) => ({ default: m.DartModelsTab })),
  planning_algo: () =>
    import('./components/PlanningAlgorithmTab').then((m) => ({ default: m.PlanningAlgorithmTab })),
  offline_tutor: () =>
    import('./components/OfflineTutorTab').then((m) => ({ default: m.OfflineTutorTab })),
  leitner_engine: () => import('./components/LeitnerEngine').then((m) => ({ default: m.LeitnerEngine })),
  adaptive_quiz: () =>
    import('./components/AdaptiveQuizTab').then((m) => ({ default: m.AdaptiveQuizTab })),
  content: () => import('./components/ContentPreviewTab').then((m) => ({ default: m.ContentPreviewTab })),
  drift_db: () => import('./components/DriftDatabaseTab').then((m) => ({ default: m.DriftDatabaseTab })),
  phase4_nav: () =>
    import('./components/Phase4NavigationTab').then((m) => ({ default: m.Phase4NavigationTab })),
};

type TabKey = keyof typeof TAB_LOADERS;

const TAB_COMPONENTS = Object.fromEntries(
  Object.entries(TAB_LOADERS).map(([key, loader]) => [key, lazy(loader as () => Promise<{ default: React.ComponentType }>)]),
) as Record<TabKey, React.LazyExoticComponent<React.ComponentType>>;

function TabFallback() {
  return (
    <div className="bg-[#0b101d] border border-[#1f2b42] rounded-3xl p-10 flex flex-col items-center justify-center gap-3 min-h-[240px]">
      <div className="w-9 h-9 rounded-full border-2 border-[#00e5b0]/30 border-t-[#00e5b0] animate-spin" />
      <p className="text-xs font-bold text-[#8b9bb4]">جارٍ تحميل هذا التبويب…</p>
    </div>
  );
}
import {
  CheckCircle2,
  ShieldCheck,
  Sparkles,
  Cpu,
  Layers,
  Database,
  Code2,
  ArrowLeft,
  Smartphone,
  Mic,
  Bot,
  Flame,
  Zap,
  Download,
  PhoneCall,
  TrendingUp
} from 'lucide-react';

export default function App() {
  const [activeTab, setActiveTab] = useState<string>('ai_live_call');

  const ActiveTab = TAB_COMPONENTS[activeTab as TabKey] ?? TAB_COMPONENTS.ai_live_call;

  return (
    <div className="min-h-screen bg-[#070a12] text-[#f1f5f9] flex flex-col font-['Cairo',sans-serif]">
      {/* Top App Header with Turquoise accents and 'by mouh ait mbark' */}
      <Header activeTab={activeTab} setActiveTab={setActiveTab} />

      {/* Main Container */}
      <main className="flex-1 max-w-7xl mx-auto w-full px-4 sm:px-6 py-6 sm:py-8 space-y-8">
        {/* Top Hero & Project Status Banner */}
        <div className="bg-gradient-to-r from-[#00e5b0]/15 via-[#0b101d] to-[#121c2e] border border-[#00e5b0]/30 rounded-3xl p-6 sm:p-8 relative overflow-hidden shadow-2xl">
          {/* Subtle Ambient Background Gradients */}
          <div className="absolute top-0 right-0 w-96 h-96 bg-[#00e5b0]/10 rounded-full blur-3xl pointer-events-none"></div>
          <div className="absolute bottom-0 left-0 w-96 h-96 bg-[#38bdf8]/10 rounded-full blur-3xl pointer-events-none"></div>

          <div className="flex flex-col lg:flex-row lg:items-center justify-between gap-6 relative z-10">
            <div className="space-y-3">
              <div className="flex flex-wrap items-center gap-2">
                <span className="w-2.5 h-2.5 rounded-full bg-[#00e5b0] animate-pulse"></span>
                <span className="text-xs font-black uppercase tracking-wider text-[#00e5b0] bg-[#00e5b0]/15 border border-[#00e5b0]/30 px-3 py-0.5 rounded-full">
                  BeFahm • by mouh ait mbark
                </span>
                <span className="text-[11px] font-bold text-slate-400 bg-[#141f33] px-2.5 py-0.5 rounded-full border border-[#22334f]">
                  Flutter 3.27.1 • Dart 3 • Gemini 3.8 Flash AI Speaking Agent
                </span>
              </div>

              <h2 className="text-2xl sm:text-3xl font-black text-white flex items-center gap-2 tracking-tight">
                <Sparkles className="w-7 h-7 text-[#00e5b0]" />
                <span>رحلة الإنجليزية 60: المساعد الصوتي وتطبيق أندرويد المتكامل</span>
              </h2>

              <p className="text-xs sm:text-sm text-[#8b9bb4] leading-relaxed max-w-3xl">
                تطبيق تعليمي مصمم وفق نظام ألوان BeOut الداكن والفيروزي (#0B0F19 و #00E5B0)، يدمج ممارس محادثة صوتي تفاعلي مدعوم بنموذج Gemini 3.8 Flash ومحرك محلي 100% دون إنترنت مع تصحيح فوري للأخطاء، وقاعدة بيانات علائقية SQLite بـ 21 جدولاً، ونظام التكرار المتباعد لايتنر.
              </p>
            </div>

            {/* Quick Metrics Cards */}
            <div className="grid grid-cols-2 gap-3 sm:w-84 shrink-0">
              <div className="bg-[#0b101d]/90 border border-[#1f2b42] rounded-2xl p-3.5 space-y-1 shadow-lg backdrop-blur">
                <div className="flex items-center justify-between text-[11px] font-bold text-[#8b9bb4]">
                  <span>الشاشات المكتملة</span>
                  <Smartphone className="w-4 h-4 text-[#00e5b0]" />
                </div>
                <div className="text-xl font-black text-white font-mono">16 / 16</div>
                <div className="text-[10px] text-[#00e5b0] font-bold">100% جاهزة بالكامل</div>
              </div>

              <div className="bg-[#0b101d]/90 border border-[#1f2b42] rounded-2xl p-3.5 space-y-1 shadow-lg backdrop-blur">
                <div className="flex items-center justify-between text-[11px] font-bold text-[#8b9bb4]">
                  <span>المساعد الصوتي AI</span>
                  <Mic className="w-4 h-4 text-[#00e5b0]" />
                </div>
                <div className="text-xl font-black text-[#00e5b0] font-mono">Gemini 3.8</div>
                <div className="text-[10px] text-slate-400">تحدث صوتي + تحليل قواعد</div>
              </div>

              <div className="bg-[#0b101d]/90 border border-[#1f2b42] rounded-2xl p-3.5 space-y-1 shadow-lg backdrop-blur">
                <div className="flex items-center justify-between text-[11px] font-bold text-[#8b9bb4]">
                  <span>قاعدة البيانات</span>
                  <Database className="w-4 h-4 text-[#00e5b0]" />
                </div>
                <div className="text-xl font-black text-white font-mono">21 جدولاً</div>
                <div className="text-[10px] text-[#00e5b0] font-bold">100% أوفلاين SQLite</div>
              </div>

              <div className="bg-[#0b101d]/90 border border-[#1f2b42] rounded-2xl p-3.5 space-y-1 shadow-lg backdrop-blur">
                <div className="flex items-center justify-between text-[11px] font-bold text-[#8b9bb4]">
                  <span>حزمة الـ APK</span>
                  <Download className="w-4 h-4 text-[#00e5b0]" />
                </div>
                <div className="text-xl font-black text-[#00e5b0] font-mono">64 MB</div>
                <div className="text-[10px] text-emerald-400 font-bold">بناء ناجح في CI ✓</div>
              </div>
            </div>
          </div>

          {/* Quick Sub-navigation Bar */}
          <div className="flex flex-wrap items-center gap-2 mt-6 pt-5 border-t border-[#1f2b42]/80">
            <span className="text-xs text-[#8b9bb4] font-bold">انتقال سريع:</span>
            <button
              onClick={() => setActiveTab('progress_dashboard')}
              className={`px-3.5 py-1.5 rounded-xl text-xs font-bold transition flex items-center gap-1.5 cursor-pointer ${
                activeTab === 'progress_dashboard'
                  ? 'bg-gradient-to-r from-[#00e5b0] to-emerald-400 text-slate-950 font-black shadow-lg shadow-[#00e5b0]/30'
                  : 'bg-[#141f33] text-[#8b9bb4] hover:text-white border border-[#1f2b42]'
              }`}
            >
              <TrendingUp className="w-3.5 h-3.5" />
              <span>📊 لوحة الإنجاز ومحطات الـ 60 يوماً</span>
            </button>
            <button
              onClick={() => setActiveTab('ai_live_call')}
              className={`px-3.5 py-1.5 rounded-xl text-xs font-bold transition flex items-center gap-1.5 cursor-pointer ${
                activeTab === 'ai_live_call'
                  ? 'bg-gradient-to-r from-[#00e5b0] to-emerald-400 text-slate-950 font-black shadow-lg shadow-[#00e5b0]/30'
                  : 'bg-[#141f33] text-[#8b9bb4] hover:text-white border border-[#1f2b42]'
              }`}
            >
              <PhoneCall className="w-3.5 h-3.5" />
              <span>📞 مكالمة مباشرة مع AI</span>
            </button>
            <button
              onClick={() => setActiveTab('ai_speaking_agent')}
              className={`px-3.5 py-1.5 rounded-xl text-xs font-bold transition flex items-center gap-1.5 cursor-pointer ${
                activeTab === 'ai_speaking_agent'
                  ? 'bg-[#00e5b0] text-[#070b14] font-black shadow-lg shadow-[#00e5b0]/20'
                  : 'bg-[#141f33] text-[#8b9bb4] hover:text-white border border-[#1f2b42]'
              }`}
            >
              <Bot className="w-3.5 h-3.5" />
              <span>🎙️ المساعد الصوتي (Aero)</span>
            </button>
            <button
              onClick={() => setActiveTab('simulator')}
              className={`px-3.5 py-1.5 rounded-xl text-xs font-bold transition flex items-center gap-1.5 cursor-pointer ${
                activeTab === 'simulator'
                  ? 'bg-[#00e5b0] text-[#070b14] font-black shadow-lg shadow-[#00e5b0]/20'
                  : 'bg-[#141f33] text-[#8b9bb4] hover:text-white border border-[#1f2b42]'
              }`}
            >
              <Smartphone className="w-3.5 h-3.5" />
              <span>📱 معاينة هاتف أندرويد التفاعلي (16 شاشة)</span>
            </button>
            <button
              onClick={() => setActiveTab('android_apk')}
              className={`px-3.5 py-1.5 rounded-xl text-xs font-bold transition flex items-center gap-1.5 cursor-pointer ${
                activeTab === 'android_apk'
                  ? 'bg-[#00e5b0] text-[#070b14] font-black shadow-lg shadow-[#00e5b0]/20'
                  : 'bg-[#141f33] text-[#8b9bb4] hover:text-white border border-[#1f2b42]'
              }`}
            >
              <Download className="w-3.5 h-3.5" />
              <span>📦 تحميل حزمة APK</span>
            </button>
            <button
              onClick={() => setActiveTab('phase2_flutter')}
              className={`px-3.5 py-1.5 rounded-xl text-xs font-bold transition flex items-center gap-1.5 cursor-pointer ${
                activeTab === 'phase2_flutter'
                  ? 'bg-[#00e5b0] text-[#070b14] font-black shadow-lg shadow-[#00e5b0]/20'
                  : 'bg-[#141f33] text-[#8b9bb4] hover:text-white border border-[#1f2b42]'
              }`}
            >
              <Code2 className="w-3.5 h-3.5" />
              <span>⚡ كود Flutter</span>
            </button>
          </div>
        </div>

        {/* Dynamic Tab Content */}
        <div>
          <Suspense fallback={<TabFallback />}>
            <ActiveTab />
          </Suspense>
        </div>

        {/* Bottom Feature Highlights Bar */}
        <div className="bg-[#0b101d] border border-[#192337] rounded-3xl p-6 sm:p-7 flex flex-col sm:flex-row sm:items-center justify-between gap-4 shadow-xl">
          <div className="space-y-1">
            <h4 className="text-base font-bold text-white flex items-center gap-2">
              <Zap className="w-5 h-5 text-[#00e5b0]" />
              <span>BeFahm • نظام تعليمي ثوري مدعوم بالذكاء الاصطناعي وهوايات المستخدم</span>
            </h4>
            <p className="text-xs text-[#8b9bb4]">
              تعمل جميع أجزاء التطبيق أوفلاين 100% دون إنترنت، مع إمكانية التبديل إلى وضع Gemini AI Agent لمحادثات صوتية غير محدودة عند الاتصال بالشبكة.
            </p>
          </div>
          <div className="flex items-center gap-2">
            <span className="text-xs px-3.5 py-1.5 rounded-xl bg-[#141f33] text-[#00e5b0] border border-[#1f2b42] font-mono font-bold">
              Clean Architecture • Riverpod • SQLite
            </span>
          </div>
        </div>
      </main>

      {/* Footer with credit by mouh ait mbark */}
      <footer className="border-t border-[#192337] bg-[#070a12] py-6 text-center text-xs text-[#5a6b85] space-y-1">
        <div className="text-[#00e5b0] font-bold text-sm tracking-wide">
          BeFahm • by mouh ait mbark
        </div>
        <div className="text-slate-400">
          تطبيق جوال تعليمي يعمل دون إنترنت بنسبة 100% • محادثات صوتية ذكية مع Gemini 3.8 Flash • تصميم BeOut الرياضي الفاخر
        </div>
      </footer>
    </div>
  );
}
