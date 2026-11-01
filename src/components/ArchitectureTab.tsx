import { useState } from 'react';
import { 
  Folder, FileCode, Check, ShieldCheck, Zap, ServerOff, 
  Cpu, Copy, Layers, Database, Calculator, AlertTriangle, 
  CheckCircle2, Compass, ArrowRight, BookOpen, Clock
} from 'lucide-react';

export function ArchitectureTab() {
  const [copiedFile, setCopiedFile] = useState<string | null>(null);
  
  // Interactive CEFR hours test widget state
  const [testDays, setTestDays] = useState<number>(60);
  const [testMinutes, setTestMinutes] = useState<number>(15);
  const [testCurrentLevel, setTestCurrentLevel] = useState<string>('preA1');

  const handleCopy = (path: string) => {
    navigator.clipboard.writeText(path);
    setCopiedFile(path);
    setTimeout(() => setCopiedFile(null), 2000);
  };

  const totalHours = Math.round((testDays * testMinutes) / 60);
  const isB2Realistic = totalHours >= 200 && (testCurrentLevel === 'b1' || testCurrentLevel === 'b2');

  const fileTree = [
    {
      category: '1. ملفات الإعداد والتوثيق الأساسية',
      items: [
        { path: 'pubspec.yaml', desc: 'تعريف حزم Flutter (Riverpod, SQLite sqflite, drift, path, shared_preferences, audioplayers)' },
        { path: 'ARCHITECTURE.md', desc: 'التوثيق الشامل لمعمارية التطبيق، قرارات التصميم، وحسابات ساعات CEFR الواقعية' },
        { path: 'metadata.json', desc: 'بيانات التطبيق وصلاحيات البيئة' },
      ],
    },
    {
      category: '2. النواة والخوارزميات المستقلة (lib/core/)',
      items: [
        { path: 'lib/core/enums/cefr_level.dart', desc: 'مستويات CEFR السبعة (Pre-A1 إلى C2) مع ساعات الدراسة التقديرية الحقيقية' },
        { path: 'lib/core/enums/skill_type.dart', desc: 'المهارات الست المنفصلة (مفردات، قواعد، قراءة، استماع، كتابة، تحدث)' },
        { path: 'lib/core/enums/mastery_status.dart', desc: 'حالات الإتقان الست وشرط تعدد الأيام والسياقات للإتقان النهائي' },
        { path: 'lib/core/enums/learning_goal_type.dart', desc: 'أنواع الأهداف (سفر، وظيفة، محادثة، إلخ)' },
        { path: 'lib/core/enums/exercise_type.dart', desc: 'أنواع التمارين الثمانية (اختيار، ترتيب كلمات، إملاء، ترديد، تمييز أصوات)' },
        { path: 'lib/core/algorithms/cefr_prediction_engine.dart', desc: 'محرك التوقع الواقعي (محافظ، التزام عالي، هدف) وتوزيع وقت الدرس' },
        { path: 'lib/core/algorithms/leitner_spaced_repetition.dart', desc: 'خوارزمية Leitner / SM-2 وإعادة الكلمات الصعبة في سياقات جديدة' },
        { path: 'lib/core/algorithms/offline_nlp_tutor_engine.dart', desc: 'محرك معالجة اللغة الطبيعية المحلي (NLP) وكاشف الأخطاء النحوية' },
      ],
    },
    {
      category: '3. طبقة النطاق والنماذج البرمجية (lib/domain/)',
      items: [
        { path: 'lib/domain/models/user_models.dart', desc: 'نماذج UserProfile, LearningGoal, StudyPlan, AppSettings' },
        { path: 'lib/domain/models/content_models.dart', desc: 'نماذج Hobby, Lesson, VocabularyItem, Phrase, Dialogue, Exercise, AudioAsset' },
        { path: 'lib/domain/models/assessment_models.dart', desc: 'نماذج QuizQuestion, QuizAttempt, SkillScore, MasteryResult' },
        { path: 'lib/domain/models/progress_models.dart', desc: 'نماذج ReviewCard (صناديق لايتنر), DailyProgress (الدقائق والسلسلة)' },
        { path: 'lib/domain/models/tutor_models.dart', desc: 'نماذج ConversationSession, TutorMessage مع التصحيح اللطيف' },
        { path: 'lib/domain/repositories/repository_interfaces.dart', desc: 'عقود المستودعات IUserRepository, ILessonRepository, IReviewRepository, إلخ' },
      ],
    },
    {
      category: '4. طبقة البيانات والتخزين المحلي (lib/data/ & assets/)',
      items: [
        { path: 'lib/data/datasources/local/database_schema.dart', desc: 'مخطط SQLite DDL الكامل لـ 21 جدولاً مع فهارس الأداء السريعة' },
        { path: 'lib/data/datasources/local/drift/app_database.dart', desc: 'تعريف قاعدة بيانات Drift بالأنماط الصارمة' },
        { path: 'assets/data/placement_quiz_30.json', desc: 'بنك أسئلة تحديد المستوى الأصلي (10 مفردات، 10 قواعد، 5 قراءة، 5 استماع)' },
        { path: 'assets/data/hobbies_seed.json', desc: 'بيانات الهوايات الثلاث (السفر، كرة القدم، التكنولوجيا) بمستوى A1' },
      ],
    },
    {
      category: '5. شاشات العرض والتنقل (lib/presentation/)',
      items: [
        { path: 'lib/presentation/navigation/app_router.dart', desc: 'إعداد GoRouter والتنقل بين الشاشات الـ 16' },
        { path: 'lib/presentation/screens/welcome_screen.dart', desc: 'الشاشة الترحيبية وتوضيح الخصوصية والعمل أوفلاين' },
        { path: 'lib/presentation/screens/duration_selection_screen.dart', desc: 'اختيار مدة الخطة (14، 30، 60، 90 يوماً)' },
        { path: 'lib/presentation/screens/daily_time_selection_screen.dart', desc: 'اختيار وقت الممارسة اليومية (5 إلى 60 دقيقة)' },
        { path: 'lib/presentation/screens/placement_test_screen.dart', desc: 'واجهة اختبار تحديد المستوى التكيفي' },
        { path: 'lib/presentation/screens/plan_dashboard_screen.dart', desc: 'لوحة تحكم الخطة وعرض التوقع الثلاثي ومستوى كل مهارة' },
      ],
    },
    {
      category: '6. اختبارات الوحدة البرمجية (test/unit/)',
      items: [
        { path: 'test/unit/cefr_prediction_test.dart', desc: 'اختبار خوارزمية التوقع الواقعي وعدم إعطاء وعد B2 لمبتدئ' },
        { path: 'test/unit/leitner_spaced_repetition_test.dart', desc: 'اختبار عودة الكلمة الصعبة وتغير معامل السهولة واشتراط تعدد الأيام' },
        { path: 'test/unit/planning_algorithm_test.dart', desc: 'اختبار حساب الدقائق وتوزيع أجزاء الدرس حسب الوقت' },
      ],
    },
  ];

  return (
    <div className="space-y-8 text-right font-['Cairo',sans-serif]">
      {/* Clean Architecture Banner */}
      <div className="bg-[#0b0f19] border border-[#192337] rounded-3xl p-6 sm:p-8 relative overflow-hidden">
        <div className="flex flex-col md:flex-row md:items-center justify-between gap-4 mb-6">
          <div>
            <div className="flex items-center gap-2 text-xs font-bold text-[#00e5b0] mb-1">
              <ShieldCheck className="w-4 h-4" />
              <span>المرحلة الأولى: هندسة النظام والمعمارية النظيفة (Clean Architecture)</span>
            </div>
            <h2 className="text-xl sm:text-2xl font-black text-white">
              معمارية Clean Architecture ونهج Offline-First الصارم
            </h2>
            <p className="text-xs sm:text-sm text-[#8b9bb4] mt-1.5 max-w-3xl leading-relaxed">
              فصل هيكلي دقيق ومثبت بين Presentation و Domain و Data لضمان عمل كافة الدروس، الاختبارات التكيفية، والمراجعة المتباعدة دون أي اتصال بالإنترنت بنسبة 100%، وبدون أي اعتماد على تسجيل الدخول.
            </p>
          </div>
          <div className="flex items-center gap-2 bg-[#00e5b0]/10 border border-[#00e5b0]/30 px-3.5 py-2 rounded-2xl text-xs text-[#00e5b0] font-bold shrink-0">
            <ServerOff className="w-4 h-4" />
            <span>بدون خوادم إلزامية • خصوصية مطلقة</span>
          </div>
        </div>

        {/* 3 Layer Cards */}
        <div className="grid grid-cols-1 md:grid-cols-3 gap-4">
          <div className="bg-[#141c2b]/80 border border-[#1f2b42] rounded-2xl p-5 relative overflow-hidden group hover:border-[#00e5b0]/50 transition">
            <div className="w-10 h-10 rounded-xl bg-[#00e5b0]/15 text-[#00e5b0] flex items-center justify-center font-black mb-3">
              1
            </div>
            <h3 className="font-bold text-white text-base">Presentation Layer</h3>
            <p className="text-xs text-[#00e5b0] font-medium mt-0.5">Flutter Widgets + Riverpod 2.x</p>
            <p className="text-xs text-[#8b9bb4] mt-2 leading-relaxed">
              تحتوي على واجهات الشاشات الـ 16 والـ Widgets باللغة العربية (RTL). تستهلك البيانات عبر مزودات <code>Riverpod Notifier</code> ولا تعتمد على أي استعلام SQL مباشر.
            </p>
            <div className="mt-4 pt-3 border-t border-[#1f2b42] text-[11px] text-[#6b7c96]">
              المكونات: Screens, Widgets, Providers, AppRouter
            </div>
          </div>

          <div className="bg-[#141c2b]/80 border border-[#1f2b42] rounded-2xl p-5 relative overflow-hidden group hover:border-emerald-500/50 transition">
            <div className="w-10 h-10 rounded-xl bg-emerald-500/15 text-emerald-400 flex items-center justify-center font-black mb-3">
              2
            </div>
            <h3 className="font-bold text-white text-base">Domain Layer (النواة الخالصة)</h3>
            <p className="text-xs text-emerald-400 font-medium mt-0.5">Pure Dart Entities, Enums & Algorithms</p>
            <p className="text-xs text-[#8b9bb4] mt-2 leading-relaxed">
              قلب التطبيق النقي الخالي من أي تبعيات إطارية أو خارجية. يضم كائنات الـ Dart المستقلة، الخوارزميات (حساب CEFR، تكرار Leitner)، ومستودعات العقود (Abstract Repositories).
            </p>
            <div className="mt-4 pt-3 border-t border-[#1f2b42] text-[11px] text-[#6b7c96]">
              المكونات: Models (19 Entity), Enums (5), Algorithms, Repo API
            </div>
          </div>

          <div className="bg-[#141c2b]/80 border border-[#1f2b42] rounded-2xl p-5 relative overflow-hidden group hover:border-indigo-500/50 transition">
            <div className="w-10 h-10 rounded-xl bg-indigo-500/15 text-indigo-400 flex items-center justify-center font-black mb-3">
              3
            </div>
            <h3 className="font-bold text-white text-base">Data Layer</h3>
            <p className="text-xs text-indigo-400 font-medium mt-0.5">SQLite / Drift Local Storage</p>
            <p className="text-xs text-[#8b9bb4] mt-2 leading-relaxed">
              تنفيذ المستودعات للتعامل مع قاعدة بيانات SQLite المحلية المكونة من 21 جدولاً ومحرك Audio المحلي. مصممة عبر واجهات مجردة تسمح بمزامنة مستقبلية دون لمس الواجهات.
            </p>
            <div className="mt-4 pt-3 border-t border-[#1f2b42] text-[11px] text-[#6b7c96]">
              المكونات: SQLite Schema (21 Tables), Drift, Seed JSON
            </div>
          </div>
        </div>
      </div>

      {/* Riverpod vs BLoC Justification Section */}
      <div className="bg-[#0b0f19] border border-[#192337] rounded-3xl p-6 sm:p-8">
        <div className="flex items-center gap-3 mb-5">
          <div className="w-11 h-11 rounded-2xl bg-[#00e5b0]/10 text-[#00e5b0] flex items-center justify-center">
            <Zap className="w-6 h-6" />
          </div>
          <div>
            <h2 className="text-lg sm:text-xl font-bold text-white">
              لماذا اخترنا Riverpod 2.x بدلاً من BLoC؟ (مقارنة معمارية معللة)
            </h2>
            <p className="text-xs text-[#8b9bb4] mt-0.5">
              استجابة للمتطلب التقني الثالث: اختيار إدارة الحالة وتوضيح السبب البرمجي الصارم.
            </p>
          </div>
        </div>

        <div className="overflow-x-auto rounded-2xl border border-[#1f2b42]">
          <table className="w-full text-right text-xs sm:text-sm border-collapse">
            <thead>
              <tr className="border-b border-[#1f2b42] text-[#8b9bb4] bg-[#141c2b]">
                <th className="p-3.5 font-bold text-slate-200">وجه المقارنة</th>
                <th className="p-3.5 font-black text-[#00e5b0] bg-[#00e5b0]/10">Riverpod 2.x (الخيار المعتمد للمشروع)</th>
                <th className="p-3.5 font-bold text-[#8b9bb4]">BLoC / Cubit التقليدي</th>
              </tr>
            </thead>
            <tbody className="divide-y divide-[#1f2b42]/70 bg-[#0b0f19]">
              <tr className="hover:bg-[#141c2b]/50 transition">
                <td className="p-3.5 font-bold text-slate-200">الاستقلال عن BuildContext</td>
                <td className="p-3.5 text-[#00e5b0] bg-[#00e5b0]/5 font-medium leading-relaxed">
                  <strong>مستقل تماماً:</strong> يمكن قراءة وتحديث الحالات داخل محرك التكرار المتباعد وقواعد البيانات دون الحاجة لتمرير context، مما يجعل الكود نظيفاً وسهل الصيانة.
                </td>
                <td className="p-3.5 text-[#8b9bb4] leading-relaxed">
                  مرتبط ارتباطاً وثيقاً بشجرة الـ Widget وعبر <code>BlocProvider.of(context)</code> مما يعقد العمليات الخلفية المستقلة عن الواجهة.
                </td>
              </tr>
              <tr className="hover:bg-[#141c2b]/50 transition">
                <td className="p-3.5 font-bold text-slate-200">الأمان أثناء الترجمة (Compile Safety)</td>
                <td className="p-3.5 text-[#00e5b0] bg-[#00e5b0]/5 font-medium leading-relaxed">
                  <strong>آمن بنسبة 100% وقت الـ Compilation:</strong> يستحيل وقوع خطأ <code>ProviderNotFoundException</code> في وقت التشغيل نهائياً.
                </td>
                <td className="p-3.5 text-[#8b9bb4] leading-relaxed">
                  قد يتعرض لتوقف التطبيق (Runtime Exception) إذا تم استدعاء الـ Bloc من شاشة لم يتوفر فيها Provider في فرعها الشجري بالأعلى.
                </td>
              </tr>
              <tr className="hover:bg-[#141c2b]/50 transition">
                <td className="p-3.5 font-bold text-slate-200">التعامل مع عمليات SQLite غير المتزامنة</td>
                <td className="p-3.5 text-[#00e5b0] bg-[#00e5b0]/5 font-medium leading-relaxed">
                  دعم مدمج عبر <code>AsyncValue</code> للتحكم التلقائي بحالات Loading و Error و Data مع ميزة <code>autoDispose</code> التلقائية لتفريغ الذاكرة فور الخروج من الشاشة.
                </td>
                <td className="p-3.5 text-[#8b9bb4] leading-relaxed">
                  يتطلب إنشاء أصناف إضافية متكررة لكل عملية غير متزامنة (LoadingState, ErrorState, LoadedState) وتتبعها يدوياً.
                </td>
              </tr>
              <tr className="hover:bg-[#141c2b]/50 transition">
                <td className="p-3.5 font-bold text-slate-200">الأداء وحجم الحزمة على أجهزة Android الضعيفة</td>
                <td className="p-3.5 text-[#00e5b0] bg-[#00e5b0]/5 font-medium leading-relaxed">
                  <strong>كود فائق الخفة (Zero Boilerplate):</strong> بدون إنشاء مئات أصناف الأحداث (Events)، مما يوفر استهلاك ذاكرة الـ RAM ويقلل حجم حزمة APK.
                </td>
                <td className="p-3.5 text-[#8b9bb4] leading-relaxed">
                  يولد مئات الأصناف والأحداث المتتالية مما يرفع حجم حزمة التطبيق ويستهلك ذاكرة إضافية في أجهزة Android القديمة ذات الموارد المحدودة.
                </td>
              </tr>
              <tr className="hover:bg-[#141c2b]/50 transition">
                <td className="p-3.5 font-bold text-slate-200">سهولة اختبارات الوحدة (Unit Testing)</td>
                <td className="p-3.5 text-[#00e5b0] bg-[#00e5b0]/5 font-medium leading-relaxed">
                  تجاوز أي مستودع بسطر واحد عبر <code>ProviderContainer(overrides: [...])</code> دون الحاجة لمحاكاة قنوات Stream معقدة.
                </td>
                <td className="p-3.5 text-[#8b9bb4] leading-relaxed">
                  يحتاج مكتبة <code>bloc_test</code> ومراقبة تسلسل تدفق الأحداث بدقة وتتبع حالة الـ Stream.
                </td>
              </tr>
            </tbody>
          </table>
        </div>
      </div>

      {/* Interactive CEFR Prediction Simulation Tool */}
      <div className="bg-[#0b0f19] border border-[#192337] rounded-3xl p-6 sm:p-8 space-y-5">
        <div className="flex flex-col sm:flex-row sm:items-center justify-between gap-4">
          <div className="flex items-center gap-3">
            <div className="w-11 h-11 rounded-2xl bg-amber-500/15 text-amber-400 flex items-center justify-center">
              <Calculator className="w-6 h-6" />
            </div>
            <div>
              <h2 className="text-lg sm:text-xl font-bold text-white">
                خوارزمية حساب الساعات والتوقع الواقعي (CEFR Reality Engine)
              </h2>
              <p className="text-xs text-[#8b9bb4] mt-0.5">
                تطبيق صارم لمعايير Cambridge/ALTE: منع الوعود الوهمية بـ B2 للمبتدئين وتحديد الأهداف المرحلية الواقعية
              </p>
            </div>
          </div>
          <div className="text-xs px-3 py-1.5 rounded-xl bg-[#141c2b] text-amber-300 border border-amber-500/30 font-bold self-start sm:self-auto">
            مقياس ALTE: 500-600 ساعة لـ B2
          </div>
        </div>

        {/* Interactive Controls */}
        <div className="grid grid-cols-1 sm:grid-cols-3 gap-4 bg-[#141c2b]/60 border border-[#1f2b42] p-5 rounded-2xl">
          <div>
            <label className="text-xs text-[#8b9bb4] block mb-2 font-bold">مدة الخطة (الأيام):</label>
            <div className="flex gap-2">
              {[14, 30, 60, 90].map((d) => (
                <button
                  key={d}
                  onClick={() => setTestDays(d)}
                  className={`flex-1 py-1.5 rounded-xl text-xs font-bold transition cursor-pointer ${
                    testDays === d 
                      ? 'bg-[#00e5b0] text-[#0b0f19]' 
                      : 'bg-[#0b0f19] text-[#8b9bb4] hover:text-white border border-[#1f2b42]'
                  }`}
                >
                  {d} يوم
                </button>
              ))}
            </div>
          </div>

          <div>
            <label className="text-xs text-[#8b9bb4] block mb-2 font-bold">الوقت اليومي (دقائق):</label>
            <div className="flex gap-2">
              {[10, 15, 30, 60].map((m) => (
                <button
                  key={m}
                  onClick={() => setTestMinutes(m)}
                  className={`flex-1 py-1.5 rounded-xl text-xs font-bold transition cursor-pointer ${
                    testMinutes === m 
                      ? 'bg-[#00e5b0] text-[#0b0f19]' 
                      : 'bg-[#0b0f19] text-[#8b9bb4] hover:text-white border border-[#1f2b42]'
                  }`}
                >
                  {m} د
                </button>
              ))}
            </div>
          </div>

          <div>
            <label className="text-xs text-[#8b9bb4] block mb-2 font-bold">مستوى البداية الحالي:</label>
            <div className="flex gap-2">
              {[
                { id: 'preA1', label: 'مبتدئ Pre-A1' },
                { id: 'a1', label: 'أساسي A1' },
                { id: 'b1', label: 'متوسط B1' },
              ].map((lvl) => (
                <button
                  key={lvl.id}
                  onClick={() => setTestCurrentLevel(lvl.id)}
                  className={`flex-1 py-1.5 rounded-xl text-xs font-bold transition cursor-pointer ${
                    testCurrentLevel === lvl.id 
                      ? 'bg-[#00e5b0] text-[#0b0f19]' 
                      : 'bg-[#0b0f19] text-[#8b9bb4] hover:text-white border border-[#1f2b42]'
                  }`}
                >
                  {lvl.label}
                </button>
              ))}
            </div>
          </div>
        </div>

        {/* Calculated Result Display */}
        <div className="grid grid-cols-1 md:grid-cols-3 gap-4">
          <div className="bg-[#141c2b] border border-[#1f2b42] rounded-2xl p-4">
            <span className="text-xs text-[#8b9bb4] block">إجمالي الساعات المتاحة:</span>
            <div className="flex items-baseline gap-2 mt-1">
              <span className="text-3xl font-black text-white">{totalHours}</span>
              <span className="text-xs text-[#8b9bb4]">ساعة تدريبية فعلية</span>
            </div>
            <p className="text-[11px] text-[#6b7c96] mt-2">
              حساب الخوارزمية الصارم: ({testDays} يوم × {testMinutes} دقيقة) ÷ 60 دقيقة
            </p>
          </div>

          <div className="bg-[#141c2b] border border-[#1f2b42] rounded-2xl p-4">
            <span className="text-xs text-[#8b9bb4] block">العرض الثلاثي الإلزامي:</span>
            <div className="space-y-1.5 mt-2 text-xs">
              <div className="flex justify-between items-center">
                <span className="text-slate-400">1. التوقع المحافظ:</span>
                <span className="font-bold text-amber-400 font-mono">
                  {totalHours < 25 ? 'Pre-A1' : totalHours < 60 ? 'A1' : 'A2'}
                </span>
              </div>
              <div className="flex justify-between items-center">
                <span className="text-slate-400">2. التوقع بالالتزام العالي:</span>
                <span className="font-bold text-[#00e5b0] font-mono">
                  {totalHours < 25 ? 'A1' : totalHours < 60 ? 'A2' : 'B1'}
                </span>
              </div>
              <div className="flex justify-between items-center">
                <span className="text-slate-400">3. هدف المستخدم المختار:</span>
                <span className="font-bold text-white font-mono">B2 (مستهدف)</span>
              </div>
            </div>
          </div>

          <div className={`rounded-2xl p-4 border flex flex-col justify-between ${
            isB2Realistic 
              ? 'bg-emerald-950/30 border-emerald-500/40 text-emerald-200' 
              : 'bg-amber-950/30 border-amber-500/40 text-amber-200'
          }`}>
            <div>
              <div className="flex items-center gap-1.5 text-xs font-bold mb-1.5">
                {isB2Realistic ? <CheckCircle2 className="w-4 h-4 text-emerald-400" /> : <AlertTriangle className="w-4 h-4 text-amber-400" />}
                <span>{isB2Realistic ? 'هدف B2 ممكن ومشروط بالالتزام' : 'توجيه ودود: B2 غير واقعي بهذا الوقت'}</span>
              </div>
              <p className="text-[11px] leading-relaxed">
                {isB2Realistic 
                  ? 'بما أن مستواك الحالي B1 ولديك وقت مناسب، فإن الوصول لـ B2 معروض كهدف مشروط بالالتزام وليس كضمان قطعي.' 
                  : `مستوى B2 يتطلب أكثر من 500 ساعة تدريبية. بناءً على خطتك (${totalHours} ساعة)، نقترح أن يكون هدفك المرحلي هو إتقان ${totalHours < 25 ? 'A1' : 'A2'} لتحتفل بإنجاز حقيقي دون إحباط.`}
              </p>
            </div>
            <div className="text-[10px] opacity-75 pt-2 border-t border-white/10 mt-2 font-mono">
              CEFR Algorithm Rule #2 Enforced
            </div>
          </div>
        </div>
      </div>

      {/* Actual Created Workspace File Tree */}
      <div className="bg-[#0b0f19] border border-[#192337] rounded-3xl p-6 sm:p-8">
        <div className="flex flex-col sm:flex-row sm:items-center justify-between gap-4 mb-6">
          <div className="flex items-center gap-3">
            <div className="w-11 h-11 rounded-2xl bg-[#00e5b0]/10 text-[#00e5b0] flex items-center justify-center">
              <Folder className="w-6 h-6" />
            </div>
            <div>
              <h2 className="text-lg sm:text-xl font-bold text-white">
                شجرة ملفات مساحة العمل المنشأة والمكتملة (Workspace Tree)
              </h2>
              <p className="text-xs text-[#8b9bb4] mt-0.5">
                كافة الملفات التالية مكتوبة ونظيفة وجاهزة للبناء والتنفيذ الفوري
              </p>
            </div>
          </div>
          <span className="text-xs bg-[#141c2b] text-[#00e5b0] px-3.5 py-1.5 rounded-xl border border-[#1f2b42] font-mono font-bold self-start sm:self-auto">
            25+ ملفاً برمجياً متخصصاً
          </span>
        </div>

        <div className="space-y-5">
          {fileTree.map((group, idx) => (
            <div key={idx} className="bg-[#141c2b]/50 border border-[#1f2b42] rounded-2xl p-4">
              <h3 className="text-xs font-bold text-[#00e5b0] mb-3 flex items-center gap-2">
                <Folder className="w-4 h-4 text-[#00e5b0]" />
                <span>{group.category}</span>
              </h3>
              <div className="space-y-2">
                {group.items.map((file, fIdx) => (
                  <div
                    key={fIdx}
                    className="flex flex-col sm:flex-row sm:items-center justify-between gap-2 p-3 rounded-xl bg-[#0b0f19] hover:bg-[#192337]/60 border border-[#1f2b42]/70 transition group"
                  >
                    <div className="flex items-center gap-2.5 overflow-hidden">
                      <FileCode className="w-4 h-4 text-[#00e5b0] shrink-0" />
                      <span className="font-mono text-xs text-slate-200 group-hover:text-[#00e5b0] transition truncate" dir="ltr">
                        {file.path}
                      </span>
                    </div>
                    <div className="flex items-center gap-3 justify-between sm:justify-end">
                      <span className="text-[11px] text-[#8b9bb4] text-right">
                        {file.desc}
                      </span>
                      <button
                        onClick={() => handleCopy(file.path)}
                        title="نسخ المسار"
                        className="p-1.5 rounded-lg bg-[#141c2b] hover:bg-[#1f2b42] text-[#8b9bb4] hover:text-white transition shrink-0 cursor-pointer"
                      >
                        {copiedFile === file.path ? (
                          <Check className="w-3.5 h-3.5 text-[#00e5b0]" />
                        ) : (
                          <Copy className="w-3.5 h-3.5" />
                        )}
                      </button>
                    </div>
                  </div>
                ))}
              </div>
            </div>
          ))}
        </div>
      </div>
    </div>
  );
}
