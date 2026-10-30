import { useState } from 'react';
import { Header } from './components/Header';
import { MobileSimulator } from './components/MobileSimulator';
import { AndroidApkTab } from './components/AndroidApkTab';
import { OfflineTutorTab } from './components/OfflineTutorTab';
import { LeitnerEngine } from './components/LeitnerEngine';
import { TravelCurriculumTab } from './components/TravelCurriculumTab';
import { FootballCurriculumTab } from './components/FootballCurriculumTab';
import { TechCurriculumTab } from './components/TechCurriculumTab';
import { PlanningAlgorithmTab } from './components/PlanningAlgorithmTab';
import { AdaptiveQuizTab } from './components/AdaptiveQuizTab';
import { Phase4NavigationTab } from './components/Phase4NavigationTab';
import { DriftDatabaseTab } from './components/DriftDatabaseTab';
import { DartModelsTab } from './components/DartModelsTab';
import { ContentPreviewTab } from './components/ContentPreviewTab';
import { CheckCircle2, ShieldCheck, Sparkles, Cpu, BrainCircuit, Clock, Code2, Trophy, Plane, Smartphone, RotateCcw, MessageSquare, Download } from 'lucide-react';

export default function App() {
  const [activeTab, setActiveTab] = useState<string>('android_apk');

  return (
    <div className="min-h-screen bg-[#070a12] text-[#f1f5f9] flex flex-col font-['Cairo',sans-serif]">
      {/* Top App Header with Turquoise accents and 'by mouh ait mbark' */}
      <Header activeTab={activeTab} setActiveTab={setActiveTab} />

      {/* Main Container */}
      <main className="flex-1 max-w-7xl mx-auto w-full px-4 sm:px-6 py-6 sm:py-8 space-y-8">
        {/* Phase 11 Completion Banner */}
        <div className="bg-gradient-to-r from-[#00e5b0]/15 via-[#0b0f19] to-[#141c2b] border border-[#00e5b0]/30 rounded-3xl p-6 sm:p-7 relative overflow-hidden">
          <div className="flex flex-col lg:flex-row lg:items-center justify-between gap-5 relative z-10">
            <div className="space-y-2">
              <div className="flex items-center gap-2">
                <span className="w-2.5 h-2.5 rounded-full bg-[#00e5b0] animate-pulse"></span>
                <span className="text-xs font-bold uppercase tracking-wider text-[#00e5b0]">
                  المرحلة الحادية عشرة مكتملة بنجاح • المساعد الذكي أوفلاين (Rule-Based NLP) • by mouh ait mbark
                </span>
              </div>
              <h2 className="text-xl sm:text-2xl font-black text-white flex items-center gap-2">
                <Sparkles className="w-6 h-6 text-[#00e5b0]" />
                <span>المساعد الذكي أوفلاين: معالج لغة طبيعية محلي وتصحيح نحوي فوري</span>
              </h2>
              <p className="text-xs sm:text-sm text-[#8b9bb4] leading-relaxed max-w-3xl">
                تم تنفيذ محرك معالجة اللغة الطبيعية القائم على القواعد (Rule-Based NLP) ليعمل محلياً 100% دون إنترنت؛ متضمناً كاشف أخطاء التداخل اللغوي (مثل "I have 25 years" و "he don't") مع تصحيح فوري وشرح عربي، بالإضافة إلى 5 سيناريوهات محادثة سياقية لهوايات التطبيق مدمجة بالكامل في واجهة هاتف أندرويد.
              </p>
            </div>

            {/* Stage Status Box */}
            <div className="bg-[#0b0f19]/90 border border-[#1f2b42] rounded-2xl p-4 sm:w-80 shrink-0 space-y-2.5 shadow-xl">
              <div className="text-xs font-bold text-white flex items-center justify-between">
                <span>جاهزية المرحلة الحادية عشرة:</span>
                <span className="text-[#00e5b0] font-black font-mono">100% مكتملة</span>
              </div>
              <div className="w-full bg-[#141c2b] h-2 rounded-full overflow-hidden">
                <div className="bg-[#00e5b0] h-full w-full rounded-full shadow-lg shadow-[#00e5b0]/50"></div>
              </div>
              <div className="flex items-center gap-1.5 text-[11px] text-[#00e5b0] font-bold pt-1">
                <CheckCircle2 className="w-3.5 h-3.5 text-[#00e5b0] shrink-0" />
                <span>جاهز للمرحلة الثانية عشرة فور طلبك</span>
              </div>
            </div>
          </div>
        </div>

        {/* Dynamic Tab Content */}
        <div>
          {activeTab === 'android_apk' && <AndroidApkTab />}
          {activeTab === 'simulator' && <MobileSimulator />}
          {activeTab === 'offline_tutor' && <OfflineTutorTab />}
          {activeTab === 'leitner_engine' && <LeitnerEngine />}
          {activeTab === 'travel_curriculum' && <TravelCurriculumTab />}
          {activeTab === 'football_curriculum' && <FootballCurriculumTab />}
          {activeTab === 'tech_curriculum' && <TechCurriculumTab />}
          {activeTab === 'planning_algo' && <PlanningAlgorithmTab />}
          {activeTab === 'adaptive_quiz' && <AdaptiveQuizTab />}
          {activeTab === 'drift_db' && <DriftDatabaseTab />}
          {activeTab === 'phase4_nav' && <Phase4NavigationTab />}
          {activeTab === 'content' && <ContentPreviewTab />}
          {activeTab === 'dart_models' && <DartModelsTab />}
        </div>

        {/* Phase Transition Roadmap */}
        <div className="bg-[#0b0f19] border border-[#192337] rounded-3xl p-6 sm:p-7 flex flex-col sm:flex-row sm:items-center justify-between gap-4">
          <div className="space-y-1">
            <h4 className="text-base font-bold text-white flex items-center gap-2">
              <Cpu className="w-5 h-5 text-[#00e5b0]" />
              <span>المرحلة القادمة: المرحلة الثانية عشرة</span>
            </h4>
            <p className="text-xs text-[#8b9bb4]">
              وفقاً لتوجيهاتك الصارمة: نعمل خطوة بخطوة وبانتظار أمرك للانتقال إلى المرحلة التالية.
            </p>
          </div>
          <div className="flex items-center gap-2">
            <span className="text-xs px-3.5 py-1.5 rounded-xl bg-[#141c2b] text-[#00e5b0] border border-[#1f2b42] font-mono font-bold">
              المرحلة 11 من 14
            </span>
          </div>
        </div>
      </main>

      {/* Footer with credit by mouh ait mbark */}
      <footer className="border-t border-[#192337] bg-[#070a12] py-6 text-center text-xs text-[#5a6b85] space-y-1">
        <div className="text-[#00e5b0] font-bold">
          English Journey 60 • by mouh ait mbark
        </div>
        <div>
          تطبيق جوال تعليمي يعمل دون إنترنت بنسبة 100% • اختبار تكيفي ذكي وفق إطار CEFR
        </div>
      </footer>
    </div>
  );
}
