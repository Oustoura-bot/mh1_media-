import { 
  Sparkles, Layers, Database, Code2, BookOpen, CheckCircle2, 
  Smartphone, Route, BrainCircuit, Clock, Cpu, Trophy, Plane, 
  RotateCcw, MessageSquare, Download, ShieldCheck, FolderGit2, Bot, Mic, PhoneCall
} from 'lucide-react';
import { usePWAInstall } from '../hooks/usePWAInstall';

interface HeaderProps {
  activeTab: string;
  setActiveTab: (tab: string) => void;
}

export function Header({ activeTab, setActiveTab }: HeaderProps) {
  const { isInstallable, install } = usePWAInstall();

  const primaryTabs = [
    { id: 'ai_live_call', label: '📞 مكالمة مباشرة مع AI (اختبار وتدريس)', icon: PhoneCall, highlight: true },
    { id: 'ai_speaking_agent', label: '🎙️ AI Speaking Coach', icon: Bot, highlight: true },
    { id: 'simulator', label: '📱 تطبيق أندرويد (BeOut UI)', icon: Smartphone, highlight: true },
    { id: 'phase2_flutter', label: '⚡ كود Flutter (المرحلة 2)', icon: Code2, highlight: true },
    { id: 'android_apk', label: '📦 بناء وتصدير APK', icon: Download },
    { id: 'architecture', label: '🏛️ المعمارية وشجرة الملفات', icon: ShieldCheck },
    { id: 'database_schema', label: '🗄️ مخطط قاعدة البيانات', icon: Database },
  ];

  const secondaryTabs = [
    { id: 'planning_algo', label: 'خوارزمية الخطة والتوقع', icon: Clock },
    { id: 'offline_tutor', label: 'المساعد الذكي أوفلاين (NLP)', icon: Sparkles },
    { id: 'leitner_engine', label: 'محرك لايتنر (5 Boxes)', icon: RotateCcw },
    { id: 'adaptive_quiz', label: 'اختبار المستوى التكيفي', icon: BrainCircuit },
    { id: 'content', label: 'مناهج الهوايات الثلاث', icon: BookOpen },
    { id: 'drift_db', label: 'قاعدة بيانات Drift', icon: Database },
  ];

  return (
    <header className="border-b border-[#192337] bg-[#0b0f19]/95 backdrop-blur sticky top-0 z-40">
      <div className="max-w-7xl mx-auto px-4 sm:px-6 py-3.5 space-y-2.5">
        <div className="flex flex-col lg:flex-row lg:items-center lg:justify-between gap-4">
          <div className="flex items-center gap-3">
            <div className="flex flex-col">
              <div className="flex items-center gap-1.5 bg-[#141c2b] px-3.5 py-1.5 rounded-2xl border border-[#222d42]">
                <span className="text-xl sm:text-2xl font-black text-[#00e5b0] tracking-tight">English</span>
                <span className="text-xl sm:text-2xl font-black text-white tracking-tight flex items-center">
                  <span>J</span>
                  <span className="relative inline-flex items-center justify-center">
                    <span>o</span>
                    <span className="w-1.5 h-1.5 bg-[#00e5b0] rounded-full absolute -top-0.5"></span>
                  </span>
                  <span>urney 60</span>
                </span>
                <span className="w-2 h-2 rounded-full bg-[#00e5b0] ml-1 animate-pulse"></span>
              </div>
              <div className="text-[11px] font-bold text-[#00e5b0] mr-1 mt-0.5 tracking-wide flex items-center gap-1">
                <span>by mouh ait mbark</span>
                <span className="text-slate-500">•</span>
                <span className="text-slate-300 font-medium">المرحلة الثانية: مشروع Flutter القابل للتشغيل بتصميم BeOut الداكن والفيروزي</span>
              </div>
            </div>

            <div className="hidden sm:block">
              <span className="text-xs px-2.5 py-1 rounded-full font-bold bg-[#00e5b0]/15 text-[#00e5b0] border border-[#00e5b0]/30 flex items-center gap-1">
                <CheckCircle2 className="w-3 h-3" />
                المرحلة 2: التصميم والمشروع جاهزان
              </span>
            </div>
          </div>

          <div className="flex items-center gap-2">
            {isInstallable && (
              <button
                onClick={install}
                className="flex items-center gap-1.5 px-3.5 py-1.5 rounded-xl bg-[#00e5b0] text-[#0b0f19] font-black text-xs shrink-0 hover:bg-[#00c598] transition cursor-pointer"
              >
                <Smartphone className="w-3.5 h-3.5" />
                <span>تثبيت كـ App</span>
              </button>
            )}
          </div>
        </div>

        {/* Tab Navigation Bars */}
        <div className="flex flex-wrap items-center gap-1.5 pt-1 border-t border-[#192337]/60">
          <div className="flex items-center gap-1.5 overflow-x-auto pb-1 scrollbar-none w-full">
            <span className="text-[11px] font-black text-[#00e5b0] bg-[#00e5b0]/10 border border-[#00e5b0]/30 px-2.5 py-1 rounded-lg shrink-0">
              المرحلة 2:
            </span>
            {primaryTabs.map((tab) => {
              const Icon = tab.icon;
              const isActive = activeTab === tab.id;
              return (
                <button
                  key={tab.id}
                  onClick={() => setActiveTab(tab.id)}
                  className={`flex items-center gap-1.5 px-3 py-1.5 rounded-xl text-xs font-bold transition-all whitespace-nowrap cursor-pointer shrink-0 ${
                    isActive
                      ? 'bg-[#00e5b0] text-[#0b0f19] shadow-md shadow-[#00e5b0]/20 font-black'
                      : 'bg-[#141c2b] text-[#8b9bb4] hover:text-white border border-[#1f2b42]'
                  }`}
                >
                  <Icon className={`w-3.5 h-3.5 ${isActive ? 'text-[#0b0f19]' : 'text-[#00e5b0]'}`} />
                  <span>{tab.label}</span>
                </button>
              );
            })}

            <span className="text-slate-600 px-1 shrink-0">|</span>

            {secondaryTabs.map((tab) => {
              const Icon = tab.icon;
              const isActive = activeTab === tab.id;
              return (
                <button
                  key={tab.id}
                  onClick={() => setActiveTab(tab.id)}
                  className={`flex items-center gap-1.5 px-2.5 py-1.5 rounded-xl text-xs font-bold transition-all whitespace-nowrap cursor-pointer shrink-0 ${
                    isActive
                      ? 'bg-[#00e5b0] text-[#0b0f19] font-black shadow-sm'
                      : 'text-[#8b9bb4] hover:text-white hover:bg-[#141c2b]'
                  }`}
                >
                  <Icon className={`w-3.5 h-3.5 ${isActive ? 'text-[#0b0f19]' : 'text-[#8b9bb4]'}`} />
                  <span>{tab.label}</span>
                </button>
              );
            })}
          </div>
        </div>
      </div>
    </header>
  );
}
