import { useState } from 'react';
import { Folder, FileCode, Check, ShieldCheck, Zap, ServerOff, Cpu, RefreshCw, Copy } from 'lucide-react';

export function ArchitectureTab() {
  const [copiedFile, setCopiedFile] = useState<string | null>(null);

  const handleCopy = (path: string) => {
    navigator.clipboard.writeText(path);
    setCopiedFile(path);
    setTimeout(() => setCopiedFile(null), 2000);
  };

  const fileTree = [
    {
      category: 'ملفات الإعداد والتوثيق الأساسية',
      items: [
        { path: 'pubspec.yaml', desc: 'تعريف حزم Flutter (Riverpod, SQLite sqflite, path, shared_preferences, audioplayers)' },
        { path: 'ARCHITECTURE.md', desc: 'التوثيق الشامل لمعمارية التطبيق وقرارات التصميم ونظام التوقع الزمني' },
        { path: 'metadata.json', desc: 'بيانات التطبيق وصلاحيات البيئة' },
      ],
    },
    {
      category: 'النواة والخوارزميات (lib/core/)',
      items: [
        { path: 'lib/core/enums/cefr_level.dart', desc: 'مستويات CEFR السبعة (Pre-A1 إلى C2) مع ساعات الدراسة التقديرية' },
        { path: 'lib/core/enums/skill_type.dart', desc: 'المهارات الست المنفصلة (مفردات، قواعد، قراءة، استماع، كتابة، تحدث)' },
        { path: 'lib/core/enums/mastery_status.dart', desc: 'حالات الإتقان الست وشرط تعدد الأيام والسياقات للإتقان النهائي' },
        { path: 'lib/core/enums/learning_goal_type.dart', desc: 'أنواع الأهداف (سفر، عمل، محادثة، إلخ) وأنواع التمارين' },
        { path: 'lib/core/algorithms/cefr_prediction_engine.dart', desc: 'محرك التوقع الواقعي (محافظ، التزام عالي، هدف) وتوزيع وقت الدرس' },
        { path: 'lib/core/algorithms/leitner_spaced_repetition.dart', desc: 'خوارزمية Leitner / SM-2 وإعادة الكلمات الصعبة في سياق مختلف' },
      ],
    },
    {
      category: 'طبقة النطاق والنماذج (lib/domain/)',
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
      category: 'طبقة البيانات والمحليات (lib/data/ & assets/)',
      items: [
        { path: 'lib/data/datasources/local/database_schema.dart', desc: 'مخطط SQLite DDL الكامل لـ 21 جدولاً مع فهارس الأداء السريعة' },
        { path: 'assets/data/placement_quiz_30.json', desc: 'بنك أسئلة تحديد المستوى الأصلي (10 مفردات، 10 قواعد، 5 قراءة، 5 استماع)' },
        { path: 'assets/data/hobbies_seed.json', desc: 'بيانات الهوايات الثلاث (السفر، كرة القدم، التكنولوجيا) بمستوى A1' },
      ],
    },
    {
      category: 'اختبارات الوحدة البرمجية (test/unit/)',
      items: [
        { path: 'test/unit/cefr_prediction_test.dart', desc: 'اختبار خوارزمية التوقع الواقعي وعدم إعطاء وعد B2 لمبتدئ' },
        { path: 'test/unit/leitner_spaced_repetition_test.dart', desc: 'اختبار عودة الكلمة الصعبة وتغير معامل السهولة واشتراط تعدد الأيام' },
      ],
    },
  ];

  return (
    <div className="space-y-8">
      {/* Clean Architecture Diagram Banner */}
      <div className="bg-slate-900 border border-slate-800 rounded-3xl p-6 sm:p-8">
        <div className="flex flex-col md:flex-row md:items-center justify-between gap-4 mb-6">
          <div>
            <h2 className="text-xl font-bold text-white flex items-center gap-2">
              <ShieldCheck className="w-6 h-6 text-emerald-400" />
              معمارية Clean Architecture وتصميم Offline-First
            </h2>
            <p className="text-sm text-slate-400 mt-1">
              فصل صارم بين Presentation و Domain و Data لضمان عمل كافة الدروس والاختبارات والمراجعات دون اتصال بالإنترنت بنسبة 100%.
            </p>
          </div>
          <div className="flex items-center gap-2 bg-emerald-950/60 border border-emerald-500/30 px-3.5 py-1.5 rounded-full text-xs text-emerald-300 font-medium">
            <ServerOff className="w-4 h-4" />
            لا يتطلب تسجيل دخول • بدون خوادم خارجية
          </div>
        </div>

        {/* 3 Layer Cards */}
        <div className="grid grid-cols-1 md:grid-cols-3 gap-4">
          <div className="bg-slate-950/80 border border-slate-800 rounded-2xl p-5 relative overflow-hidden group hover:border-amber-500/40 transition">
            <div className="w-10 h-10 rounded-xl bg-amber-500/10 text-amber-400 flex items-center justify-center font-bold mb-3">
              1
            </div>
            <h3 className="font-bold text-white text-base">Presentation Layer</h3>
            <p className="text-xs text-amber-400 font-medium mt-0.5">Flutter Widgets + Riverpod</p>
            <p className="text-xs text-slate-400 mt-2 leading-relaxed">
              تحتوي على واجهات الشاشات الـ 16 والـ Widgets باللغة العربية (RTL). تستهلك البيانات عبر <code>Riverpod Notifier</code> ولا تعتمد على أي منطق تخزين مباشر.
            </p>
            <div className="mt-4 pt-3 border-t border-slate-800/80 text-[11px] text-slate-500">
              مكونات: Screens, Widgets, Providers
            </div>
          </div>

          <div className="bg-slate-950/80 border border-slate-800 rounded-2xl p-5 relative overflow-hidden group hover:border-emerald-500/40 transition">
            <div className="w-10 h-10 rounded-xl bg-emerald-500/10 text-emerald-400 flex items-center justify-center font-bold mb-3">
              2
            </div>
            <h3 className="font-bold text-white text-base">Domain Layer (Core)</h3>
            <p className="text-xs text-emerald-400 font-medium mt-0.5">Entities, Enums & Algorithms</p>
            <p className="text-xs text-slate-400 mt-2 leading-relaxed">
              قلب التطبيق النقي الخالي من أي تبعيات خارجية أو Flutter Framework. يضم كائنات الـ Dart والخوارزميات (حساب CEFR، تكرار Leitner) وواجهات المستودعات (Abstract Repositories).
            </p>
            <div className="mt-4 pt-3 border-t border-slate-800/80 text-[11px] text-slate-500">
              مكونات: Models, Enums, Algorithms, Repo Contracts
            </div>
          </div>

          <div className="bg-slate-950/80 border border-slate-800 rounded-2xl p-5 relative overflow-hidden group hover:border-cyan-500/40 transition">
            <div className="w-10 h-10 rounded-xl bg-cyan-500/10 text-cyan-400 flex items-center justify-center font-bold mb-3">
              3
            </div>
            <h3 className="font-bold text-white text-base">Data Layer</h3>
            <p className="text-xs text-cyan-400 font-medium mt-0.5">SQLite / Drift + Local Assets</p>
            <p className="text-xs text-slate-400 mt-2 leading-relaxed">
              تنفيذ المستودعات للتعامل مع قاعدة بيانات SQLite المحلية ومحرك Audio المحلي. مصممة عبر واجهات مجردة تسمح بمزامنة مستقبلية دون لمس الواجهات إطلاقاً.
            </p>
            <div className="mt-4 pt-3 border-t border-slate-800/80 text-[11px] text-slate-500">
              مكونات: SQLite Schema, DAOs, Seed JSON, Local Repo
            </div>
          </div>
        </div>
      </div>

      {/* Riverpod vs BLoC Justification Section */}
      <div className="bg-slate-900 border border-slate-800 rounded-3xl p-6 sm:p-8">
        <div className="flex items-center gap-3 mb-4">
          <div className="w-10 h-10 rounded-xl bg-indigo-500/10 text-indigo-400 flex items-center justify-center">
            <Zap className="w-5 h-5" />
          </div>
          <div>
            <h2 className="text-xl font-bold text-white">
              لماذا اخترنا Riverpod بدلاً من BLoC؟ (مقارنة معمارية معللة)
            </h2>
            <p className="text-xs text-slate-400 mt-0.5">
              استجابة للمتطلب التقني الثالث: اختيار إدارة الحالة وتوضيح السبب البرمجي الصارم.
            </p>
          </div>
        </div>

        <div className="overflow-x-auto">
          <table className="w-full text-right text-xs sm:text-sm border-collapse">
            <thead>
              <tr className="border-b border-slate-800 text-slate-400 bg-slate-950/50">
                <th className="p-3 font-semibold text-slate-300">وجه المقارنة</th>
                <th className="p-3 font-semibold text-amber-400 bg-amber-500/5">Riverpod 2.x (الخيار المعتمد للمشروع)</th>
                <th className="p-3 font-semibold text-slate-400">BLoC / Cubit التقليدي</th>
              </tr>
            </thead>
            <tbody className="divide-y divide-slate-800/60">
              <tr>
                <td className="p-3 font-medium text-slate-200">الاستقلال عن BuildContext</td>
                <td className="p-3 text-emerald-300 bg-amber-500/5 font-medium">
                  مستقل تماماً: يمكن قراءة وتحديث الحالات داخل محرك التكرار المتباعد وقواعد البيانات دون الحاجة لتمرير context.
                </td>
                <td className="p-3 text-slate-400">
                  مرتبط ارتباطاً وثيقاً بشجرة الـ Widget وعبر `BlocProvider.of(context)` مما يعقد العمليات الخلفية المستقلة.
                </td>
              </tr>
              <tr>
                <td className="p-3 font-medium text-slate-200">الأمان أثناء الترجمة (Compile Safety)</td>
                <td className="p-3 text-emerald-300 bg-amber-500/5 font-medium">
                  آمن وقت الـ Compilation بنسبة 100%؛ يستحيل وقوع خطأ `ProviderNotFoundException` في وقت التشغيل.
                </td>
                <td className="p-3 text-slate-400">
                  قد يتعرض لتوقف التطبيق (Runtime Exception) إذا تم استدعاء الـ Bloc من شاشة لم يتوفر فيها Provider بالأعلى.
                </td>
              </tr>
              <tr>
                <td className="p-3 font-medium text-slate-200">التعامل مع عمليات SQLite غير المتزامنة</td>
                <td className="p-3 text-emerald-300 bg-amber-500/5 font-medium">
                  دعم مدمج عبر `AsyncValue` للتحكم التلقائي بحالات Loading و Error و Data مع ميزة `autoDispose` لتوفير الذاكرة.
                </td>
                <td className="p-3 text-slate-400">
                  يتطلب إنشاء صفي كود لكل عملية غير متزامنة (LoadingState, ErrorState, LoadedState) وتتبعها يدوياً.
                </td>
              </tr>
              <tr>
                <td className="p-3 font-medium text-slate-200">الأداء وحجم الحزمة على الأجهزة الضعيفة</td>
                <td className="p-3 text-emerald-300 bg-amber-500/5 font-medium">
                  كود فائق الخفة (Zero Boilerplate) بدون إنشاء مئات أصناف الأحداث (Events)، مما يقلل استهلاك الذاكرة RAM.
                </td>
                <td className="p-3 text-slate-400">
                  يولد مئات الأصناف والأحداث المتتالية مما يرفع حجم حزمة التطبيق ويستهلك ذاكرة إضافية في أجهزة Android القديمة.
                </td>
              </tr>
              <tr>
                <td className="p-3 font-medium text-slate-200">سهولة اختبارات الوحدة (Unit Testing)</td>
                <td className="p-3 text-emerald-300 bg-amber-500/5 font-medium">
                  تجاوز أي مستودع بكلمة واحدة عبر `ProviderContainer(overrides: [...])` دون الحاجة لأي إعدادات مساعدة معقدة.
                </td>
                <td className="p-3 text-slate-400">
                  يحتاج مكتبة `bloc_test` ومراقبة تسلسل تدفق الأحداث بدقة وتتبع حالة الـ Stream.
                </td>
              </tr>
            </tbody>
          </table>
        </div>
      </div>

      {/* Actual Created Workspace File Tree */}
      <div className="bg-slate-900 border border-slate-800 rounded-3xl p-6 sm:p-8">
        <div className="flex items-center justify-between mb-6">
          <div className="flex items-center gap-3">
            <div className="w-10 h-10 rounded-xl bg-amber-500/10 text-amber-400 flex items-center justify-center">
              <Folder className="w-5 h-5" />
            </div>
            <div>
              <h2 className="text-xl font-bold text-white">
                شجرة الملفات المنشأة فعلياً داخل مساحة العمل
              </h2>
              <p className="text-xs text-slate-400 mt-0.5">
                جميع الملفات التالية تم إنشاؤها وكتابتها بالكامل في مسار المشروع وجاهزة للبناء والتنفيذ
              </p>
            </div>
          </div>
          <span className="text-xs bg-slate-800 text-slate-300 px-3 py-1 rounded-full border border-slate-700">
            20+ ملفاً منشأً
          </span>
        </div>

        <div className="space-y-6">
          {fileTree.map((group, idx) => (
            <div key={idx} className="bg-slate-950/70 border border-slate-800/80 rounded-2xl p-4">
              <h3 className="text-xs font-bold text-amber-400 mb-3 flex items-center gap-2">
                <Folder className="w-4 h-4" />
                {group.category}
              </h3>
              <div className="space-y-2">
                {group.items.map((file, fIdx) => (
                  <div
                    key={fIdx}
                    className="flex flex-col sm:flex-row sm:items-center justify-between gap-2 p-2.5 rounded-xl bg-slate-900/60 hover:bg-slate-800/60 border border-slate-800/40 transition group"
                  >
                    <div className="flex items-center gap-2.5 overflow-hidden">
                      <FileCode className="w-4 h-4 text-emerald-400 shrink-0" />
                      <span className="font-mono text-xs text-slate-200 group-hover:text-amber-300 transition truncate">
                        {file.path}
                      </span>
                    </div>
                    <div className="flex items-center gap-3 justify-between sm:justify-end">
                      <span className="text-[11px] text-slate-400 text-right">
                        {file.desc}
                      </span>
                      <button
                        onClick={() => handleCopy(file.path)}
                        title="نسخ المسار"
                        className="p-1 rounded bg-slate-800 hover:bg-slate-700 text-slate-400 hover:text-white transition shrink-0"
                      >
                        {copiedFile === file.path ? (
                          <Check className="w-3.5 h-3.5 text-emerald-400" />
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
