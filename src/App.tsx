import { useState } from 'react';
import { Header } from './components/Header';
import { ArchitectureTab } from './components/ArchitectureTab';
import { DatabaseSchemaTab } from './components/DatabaseSchemaTab';
import { DartModelsTab } from './components/DartModelsTab';
import { MobileSimulator } from './components/MobileSimulator';
import { AndroidApkTab } from './components/AndroidApkTab';
import { PlanningAlgorithmTab } from './components/PlanningAlgorithmTab';
import { OfflineTutorTab } from './components/OfflineTutorTab';
import { LeitnerEngine } from './components/LeitnerEngine';
import { AdaptiveQuizTab } from './components/AdaptiveQuizTab';
import { DriftDatabaseTab } from './components/DriftDatabaseTab';
import { ContentPreviewTab } from './components/ContentPreviewTab';
import { Phase4NavigationTab } from './components/Phase4NavigationTab';
import { CheckCircle2, ShieldCheck, Sparkles, Cpu, Layers, Database, Code2, ArrowLeft } from 'lucide-react';

export default function App() {
  const [activeTab, setActiveTab] = useState<string>('architecture');

  return (
    <div className="min-h-screen bg-[#070a12] text-[#f1f5f9] flex flex-col font-['Cairo',sans-serif]">
      {/* Top App Header with Turquoise accents and 'by mouh ait mbark' */}
      <Header activeTab={activeTab} setActiveTab={setActiveTab} />

      {/* Main Container */}
      <main className="flex-1 max-w-7xl mx-auto w-full px-4 sm:px-6 py-6 sm:py-8 space-y-8">
        {/* Phase 1 Completion Banner */}
        <div className="bg-gradient-to-r from-[#00e5b0]/15 via-[#0b0f19] to-[#141c2b] border border-[#00e5b0]/30 rounded-3xl p-6 sm:p-7 relative overflow-hidden">
          <div className="flex flex-col lg:flex-row lg:items-center justify-between gap-5 relative z-10">
            <div className="space-y-2">
              <div className="flex items-center gap-2">
                <span className="w-2.5 h-2.5 rounded-full bg-[#00e5b0] animate-pulse"></span>
                <span className="text-xs font-bold uppercase tracking-wider text-[#00e5b0]">
                  المرحلة الأولى مكتملة بنجاح • Clean Architecture & Domain Entities • by mouh ait mbark
                </span>
              </div>
              <h2 className="text-xl sm:text-2xl font-black text-white flex items-center gap-2">
                <ShieldCheck className="w-6 h-6 text-[#00e5b0]" />
                <span>المرحلة الأولى: المعمارية، شجرة الملفات، مخطط قاعدة البيانات، ونماذج Dart</span>
              </h2>
              <p className="text-xs sm:text-sm text-[#8b9bb4] leading-relaxed max-w-3xl">
                تم تنفيذ وهندسة معمارية Clean Architecture مع فصل صارم لطبقات Presentation و Domain و Data، ومخطط قاعدة بيانات SQLite علائقي مكوّن من 21 جدولاً مع مفاتيح أجنبية وفهارس أداء سريعة، وتعريف 19 نموذج Dart مستقل مع دوال التحويل و 5 أنواع معددة، وتوثيق أسباب اختيار Riverpod ومحرك التوقع الواقعي.
              </p>
            </div>

            {/* Quick Action Box */}
            <div className="bg-[#0b0f19]/90 border border-[#1f2b42] rounded-2xl p-4 sm:w-80 shrink-0 space-y-2.5 shadow-xl">
              <div className="text-xs font-bold text-white flex items-center justify-between">
                <span>جاهزية المرحلة الأولى:</span>
                <span className="text-[#00e5b0] font-black font-mono">100% مكتملة</span>
              </div>
              <div className="w-full bg-[#141c2b] h-2 rounded-full overflow-hidden">
                <div className="bg-[#00e5b0] h-full w-full rounded-full shadow-lg shadow-[#00e5b0]/50"></div>
              </div>
              <div className="flex items-center justify-between text-[11px] pt-1">
                <span className="text-[#8b9bb4]">جاهز للمرحلة الثانية:</span>
                <span className="text-[#00e5b0] font-bold">مشروع Flutter قابل للتشغيل</span>
              </div>
            </div>
          </div>

          {/* Quick Sub-navigation for Phase 1 components */}
          <div className="flex flex-wrap items-center gap-2 mt-5 pt-4 border-t border-[#1f2b42]/80">
            <span className="text-xs text-[#8b9bb4] font-bold">تنقل سريع داخل مخرجات المرحلة الأولى:</span>
            <button
              onClick={() => setActiveTab('architecture')}
              className={`px-3 py-1 rounded-xl text-xs font-bold transition flex items-center gap-1.5 cursor-pointer ${
                activeTab === 'architecture'
                  ? 'bg-[#00e5b0] text-[#0b0f19]'
                  : 'bg-[#141c2b] text-[#8b9bb4] hover:text-white border border-[#1f2b42]'
              }`}
            >
              <ShieldCheck className="w-3.5 h-3.5" />
              <span>1. المعمارية وشجرة الملفات</span>
            </button>
            <button
              onClick={() => setActiveTab('database_schema')}
              className={`px-3 py-1 rounded-xl text-xs font-bold transition flex items-center gap-1.5 cursor-pointer ${
                activeTab === 'database_schema'
                  ? 'bg-[#00e5b0] text-[#0b0f19]'
                  : 'bg-[#141c2b] text-[#8b9bb4] hover:text-white border border-[#1f2b42]'
              }`}
            >
              <Database className="w-3.5 h-3.5" />
              <span>2. مخطط قاعدة البيانات (21 جدول)</span>
            </button>
            <button
              onClick={() => setActiveTab('dart_models')}
              className={`px-3 py-1 rounded-xl text-xs font-bold transition flex items-center gap-1.5 cursor-pointer ${
                activeTab === 'dart_models'
                  ? 'bg-[#00e5b0] text-[#0b0f19]'
                  : 'bg-[#141c2b] text-[#8b9bb4] hover:text-white border border-[#1f2b42]'
              }`}
            >
              <Code2 className="w-3.5 h-3.5" />
              <span>3. نماذج Dart الـ 19 المستقلة</span>
            </button>
            <button
              onClick={() => setActiveTab('simulator')}
              className="px-3 py-1 rounded-xl text-xs font-bold transition flex items-center gap-1.5 bg-[#141c2b] text-[#00e5b0] hover:bg-[#00e5b0]/20 border border-[#00e5b0]/30 mr-auto cursor-pointer"
            >
              <span>معاينة واجهة الأندرويد التفاعلية</span>
              <ArrowLeft className="w-3.5 h-3.5" />
            </button>
          </div>
        </div>

        {/* Dynamic Tab Content */}
        <div>
          {activeTab === 'architecture' && <ArchitectureTab />}
          {activeTab === 'database_schema' && <DatabaseSchemaTab />}
          {activeTab === 'dart_models' && <DartModelsTab />}
          {activeTab === 'simulator' && <MobileSimulator />}
          {activeTab === 'android_apk' && <AndroidApkTab />}
          {activeTab === 'planning_algo' && <PlanningAlgorithmTab />}
          {activeTab === 'offline_tutor' && <OfflineTutorTab />}
          {activeTab === 'leitner_engine' && <LeitnerEngine />}
          {activeTab === 'adaptive_quiz' && <AdaptiveQuizTab />}
          {activeTab === 'content' && <ContentPreviewTab />}
          {activeTab === 'drift_db' && <DriftDatabaseTab />}
          {activeTab === 'phase4_nav' && <Phase4NavigationTab />}
        </div>

        {/* Phase Transition Roadmap */}
        <div className="bg-[#0b0f19] border border-[#192337] rounded-3xl p-6 sm:p-7 flex flex-col sm:flex-row sm:items-center justify-between gap-4">
          <div className="space-y-1">
            <h4 className="text-base font-bold text-white flex items-center gap-2">
              <Cpu className="w-5 h-5 text-[#00e5b0]" />
              <span>المرحلة القادمة: المرحلة الثانية (إنشاء وتجهيز مشروع Flutter القابل للتشغيل)</span>
            </h4>
            <p className="text-xs text-[#8b9bb4]">
              وفقاً لتوجيهاتك الصارمة: نعمل خطوة بخطوة؛ المرحلة الأولى مكتملة وموثقة بالكامل، ونحن بانتظار أمرك للانتقال إلى المرحلة التالية.
            </p>
          </div>
          <div className="flex items-center gap-2">
            <span className="text-xs px-3.5 py-1.5 rounded-xl bg-[#141c2b] text-[#00e5b0] border border-[#1f2b42] font-mono font-bold">
              المرحلة 1 من 14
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
          تطبيق جوال تعليمي يعمل دون إنترنت بنسبة 100% • تصميم Clean Architecture مع Riverpod و SQLite
        </div>
      </footer>
    </div>
  );
}
