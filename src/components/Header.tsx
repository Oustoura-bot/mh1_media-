import { Sparkles, Layers, Database, Code2, BookOpen, CheckCircle2, Smartphone, Route, BrainCircuit, Clock, Cpu, Trophy, Plane, RotateCcw, MessageSquare, Download } from 'lucide-react';
import { usePWAInstall } from '../hooks/usePWAInstall';

interface HeaderProps {
  activeTab: string;
  setActiveTab: (tab: string) => void;
}

export function Header({ activeTab, setActiveTab }: HeaderProps) {
  const { isInstallable, isInstalled, install } = usePWAInstall();

  const tabs = [
    { id: 'android_apk', label: '📦 بناء وتصدير APK للأندرويد', icon: Smartphone, highlight: true },
    { id: 'simulator', label: '📱 تطبيق أندرويد (Mobile UI)', icon: Smartphone },
    { id: 'offline_tutor', label: 'المساعد الذكي أوفلاين (NLP)', icon: Sparkles },
    { id: 'leitner_engine', label: 'محرك لايتنر (5 Boxes)', icon: RotateCcw },
    { id: 'travel_curriculum', label: 'مناهج السفر (Travel)', icon: Plane },
    { id: 'football_curriculum', label: 'مناهج كرة القدم (Football)', icon: Trophy },
    { id: 'tech_curriculum', label: 'مناهج التقنية (Tech)', icon: Cpu },
    { id: 'planning_algo', label: 'خوارزمية الخطة والتوقع', icon: Clock },
    { id: 'adaptive_quiz', label: 'اختبار المستوى التكيفي', icon: BrainCircuit },
    { id: 'drift_db', label: 'قاعدة بيانات Drift', icon: Database },
    { id: 'phase4_nav', label: 'هيكل التنقل (GoRouter)', icon: Route },
    { id: 'content', label: 'بنك الأسئلة والدروس', icon: BookOpen },
    { id: 'dart_models', label: 'النماذج الـ 19 المستقلة', icon: Code2 },
  ];

  return (
    <header className="border-b border-[#192337] bg-[#0b0f19]/95 backdrop-blur sticky top-0 z-40">
      <div className="max-w-7xl mx-auto px-4 sm:px-6 py-3.5">
        <div className="flex flex-col lg:flex-row lg:items-center lg:justify-between gap-4">
          <div className="flex items-center gap-3">
            <div className="flex flex-col">
              <div className="flex items-center gap-1 bg-[#141c2b] px-3.5 py-1.5 rounded-2xl border border-[#222d42]">
                <span className="text-2xl font-black text-[#00e5b0] tracking-tight">English</span>
                <span className="text-2xl font-black text-white tracking-tight">Journey 60</span>
                <span className="w-2 h-2 rounded-full bg-[#00e5b0] ml-1 animate-pulse"></span>
              </div>
              <div className="text-[11px] font-bold text-[#00e5b0] mr-2 mt-0.5 tracking-wide flex items-center gap-1">
                <span>by mouh ait mbark</span>
                <span className="text-slate-500">•</span>
                <span className="text-slate-400 font-normal">المرحلة الحادية عشرة: معالج لغة طبيعية محلي (Rule-based NLP) ومساعد محادثة أوفلاين</span>
              </div>
            </div>

            <div className="hidden sm:block">
              <span className="text-xs px-2.5 py-1 rounded-full font-bold bg-[#00e5b0]/15 text-[#00e5b0] border border-[#00e5b0]/30 flex items-center gap-1">
                <CheckCircle2 className="w-3 h-3" />
                المرحلة 11 مكتملة
              </span>
            </div>
          </div>

          <div className="flex items-center gap-2">
            <nav className="flex items-center gap-1.5 overflow-x-auto pb-1 lg:pb-0 scrollbar-none">
              {tabs.map((tab) => {
                const Icon = tab.icon;
                const isActive = activeTab === tab.id;
                return (
                  <button
                    key={tab.id}
                    onClick={() => setActiveTab(tab.id)}
                    className={`flex items-center gap-2 px-3.5 py-2 rounded-xl text-xs sm:text-sm font-bold transition-all whitespace-nowrap cursor-pointer ${
                      isActive
                        ? 'bg-[#00e5b0] text-[#0b0f19] shadow-md shadow-[#00e5b0]/20 font-black'
                        : tab.highlight
                        ? 'bg-[#00e5b0]/15 text-[#00e5b0] border border-[#00e5b0]/40 hover:bg-[#00e5b0]/25'
                        : 'text-[#8b9bb4] hover:text-white hover:bg-[#141c2b]'
                    }`}
                  >
                    <Icon className={`w-4 h-4 ${isActive ? 'text-[#0b0f19]' : tab.highlight ? 'text-[#00e5b0]' : 'text-[#8b9bb4]'}`} />
                    <span>{tab.label}</span>
                  </button>
                );
              })}
            </nav>

            {isInstallable && (
              <button
                onClick={install}
                className="hidden xl:flex items-center gap-1.5 px-3 py-1.5 rounded-xl bg-[#00e5b0] text-slate-950 font-bold text-xs shrink-0 hover:bg-[#00c598] transition cursor-pointer"
              >
                <Smartphone className="w-3.5 h-3.5" />
                <span>تثبيت كـ App</span>
              </button>
            )}
          </div>
        </div>
      </div>
    </header>
  );
}
