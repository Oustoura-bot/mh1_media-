import { 
  Sparkles, Database, Code2, BookOpen, CheckCircle2, 
  Smartphone, BrainCircuit, Clock,
  RotateCcw, Download, ShieldCheck, Bot, PhoneCall, TrendingUp
} from 'lucide-react';
import { usePWAInstall } from '../hooks/usePWAInstall';

interface HeaderProps {
  activeTab: string;
  setActiveTab: (tab: string) => void;
}

export function Header({ activeTab, setActiveTab }: HeaderProps) {
  const { isInstallable, install } = usePWAInstall();

  const primaryTabs = [
    { id: 'progress_dashboard', label: '📊 لوحة الإنجاز ومحطات الـ 60 يوماً', icon: TrendingUp, highlight: true },
    { id: 'ai_live_call', label: '📞 مكالمة مباشرة مع AI (اختبار وتدريس)', icon: PhoneCall, highlight: true },
    { id: 'ai_speaking_agent', label: '🎙️ AI Speaking Coach', icon: Bot, highlight: true },
    { id: 'simulator', label: '📱 تطبيق أندرويد (BeOut UI)', icon: Smartphone, highlight: true },
    { id: 'phase2_flutter', label: '⚡ كود Flutter (المرحلة 2)', icon: Code2, highlight: true },
    { id: 'android_apk', label: '📦 بناء وتصدير APK', icon: Download },
    { id: 'architecture', label: '🏛️ المعمارية وشجرة الملفات', icon: ShieldCheck },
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
    <header className="border-b border-[#1B1E2E] bg-[#12141F] sticky top-0 z-40">
      <div className="max-w-7xl mx-auto px-4 sm:px-6 py-3.5 space-y-2.5">
        <div className="flex flex-col lg:flex-row lg:items-center lg:justify-between gap-4">
          <div className="flex items-center gap-3">
            <div className="flex flex-col">
              <div className="flex items-center gap-1.5 bg-[#1B1E2E] px-3.5 py-1.5 rounded-[20px] border border-[#1B1E2E]">
                <span className="text-xl sm:text-2xl font-bold text-[#00E0B0] tracking-tight font-poppins">English</span>
                <span className="text-xl sm:text-2xl font-bold text-[#FFFFFF] tracking-tight flex items-center font-poppins">
                  <span>J</span>
                  <span className="relative inline-flex items-center justify-center">
                    <span>o</span>
                    <span className="w-1.5 h-1.5 bg-[#00E0B0] rounded-full absolute -top-0.5"></span>
                  </span>
                  <span>urney 60</span>
                </span>
                <span className="w-2 h-2 rounded-full bg-[#00E0B0] ml-1"></span>
              </div>
              <div className="text-[12px] font-bold text-[#00E0B0] mr-1 mt-0.5 tracking-wide flex items-center gap-1 font-tajawal">
                <span>by mouh ait mbark</span>
                <span className="text-[#9AA0B4]">•</span>
                <span className="text-[#9AA0B4] font-medium">نظام التصميم الداكن المعتمد (#12141F / #1B1E2E / #00E0B0)</span>
              </div>
            </div>

            <div className="hidden sm:block">
              <span className="text-xs px-2.5 py-1 rounded-full font-bold bg-[#00E0B0]/15 text-[#00E0B0] border border-[#00E0B0]/30 flex items-center gap-1 font-tajawal">
                <CheckCircle2 className="w-3 h-3 text-[#00E0B0]" />
                التصميم معتمد بنسبة 100%
              </span>
            </div>
          </div>

          <div className="flex items-center gap-2">
            {isInstallable && (
              <button
                onClick={install}
                className="flex items-center gap-1.5 px-3.5 py-1.5 rounded-[20px] bg-[#00E0B0] text-[#12141F] font-bold text-xs shrink-0 transition cursor-pointer min-h-[48px]"
              >
                <Smartphone className="w-3.5 h-3.5" />
                <span className="font-tajawal">تثبيت كـ App</span>
              </button>
            )}
          </div>
        </div>

        {/* شريط التبويبات المعتمد */}
        <div className="flex flex-wrap items-center gap-1.5 pt-1 border-t border-[#1B1E2E]">
          <div className="flex items-center gap-1.5 overflow-x-auto pb-1 scrollbar-none w-full">
            <span className="text-[11px] font-bold text-[#00E0B0] bg-[#00E0B0]/10 border border-[#00E0B0]/30 px-2.5 py-1 rounded-[16px] shrink-0 font-tajawal">
              نظام التصميم:
            </span>
            {primaryTabs.map((tab) => {
              const Icon = tab.icon;
              const isActive = activeTab === tab.id;
              return (
                <button
                  key={tab.id}
                  onClick={() => setActiveTab(tab.id)}
                  className={`flex items-center gap-1.5 px-3 py-2 rounded-[20px] text-xs font-bold transition-all whitespace-nowrap cursor-pointer shrink-0 min-h-[40px] font-tajawal ${
                    isActive
                      ? 'bg-[#00E0B0] text-[#12141F] shadow-none font-bold'
                      : 'bg-[#1B1E2E] text-[#9AA0B4] hover:text-[#FFFFFF]'
                  }`}
                >
                  <Icon className={`w-3.5 h-3.5 ${isActive ? 'text-[#12141F]' : 'text-[#00E0B0]'}`} />
                  <span>{tab.label}</span>
                </button>
              );
            })}

            <span className="text-[#9AA0B4] px-1 shrink-0">|</span>

            {secondaryTabs.map((tab) => {
              const Icon = tab.icon;
              const isActive = activeTab === tab.id;
              return (
                <button
                  key={tab.id}
                  onClick={() => setActiveTab(tab.id)}
                  className={`flex items-center gap-1.5 px-2.5 py-2 rounded-[20px] text-xs font-bold transition-all whitespace-nowrap cursor-pointer shrink-0 min-h-[40px] font-tajawal ${
                    isActive
                      ? 'bg-[#00E0B0] text-[#12141F] font-bold'
                      : 'text-[#9AA0B4] hover:text-[#FFFFFF] hover:bg-[#1B1E2E]'
                  }`}
                >
                  <Icon className={`w-3.5 h-3.5 ${isActive ? 'text-[#12141F]' : 'text-[#9AA0B4]'}`} />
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
