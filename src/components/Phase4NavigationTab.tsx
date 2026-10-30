import { useState } from 'react';
import { Route, Code2, Copy, Check, Sparkles, Navigation, Layers, ShieldCheck } from 'lucide-react';

export function Phase4NavigationTab() {
  const [copied, setCopied] = useState<boolean>(false);

  const routerCode = `import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../screens/welcome_screen.dart';
import '../screens/duration_selection_screen.dart';
import '../screens/daily_time_selection_screen.dart';
import '../screens/goal_selection_screen.dart';
import '../screens/hobbies_selection_screen.dart';
import '../screens/main_shell_screen.dart';

/// هيكل التنقل المعرف بـ GoRouter لتطبيق English Journey 60
/// يربط شاشات الإعداد والشاشة الهيكلية مع تبويبات التعلم الخمسة
class AppRouter {
  static final GlobalKey<NavigatorState> rootNavigatorKey = GlobalKey<NavigatorState>();

  static final GoRouter router = GoRouter(
    navigatorKey: rootNavigatorKey,
    initialLocation: '/',
    routes: [
      // شاشة الترحيب وتوضيح العمل دون اتصال
      GoRoute(
        path: '/',
        name: 'welcome',
        builder: (context, state) => const WelcomeScreen(),
      ),

      // شاشة اختيار المدة (14، 30، 60، 90 يوماً)
      GoRoute(
        path: '/duration',
        name: 'duration',
        builder: (context, state) => const DurationSelectionScreen(),
      ),

      // شاشة وقت الدراسة اليومي (5 إلى 60 دقيقة)
      GoRoute(
        path: '/daily-time',
        name: 'daily-time',
        builder: (context, state) => const DailyTimeSelectionScreen(),
      ),

      // شاشة الهدف (سفر، وظيفة، دراسة، محادثة)
      GoRoute(
        path: '/goal',
        name: 'goal',
        builder: (context, state) => const GoalSelectionScreen(),
      ),

      // شاشة الهوايات (السفر، كرة القدم، التكنولوجيا)
      GoRoute(
        path: '/hobbies',
        name: 'hobbies',
        builder: (context, state) => const HobbiesSelectionScreen(),
      ),

      // الشاشة الرئيسية للتطبيق التعليمي مع شريط التنقل السفلي الخماسي:
      // 1. الخطة اليومية  2. الدروس  3. المراجعة (Leitner)  4. المعلم الذكي  5. التقدم
      GoRoute(
        path: '/home',
        name: 'home',
        builder: (context, state) => const MainShellScreen(),
      ),
    ],
  );
}`;

  const handleCopy = () => {
    navigator.clipboard.writeText(routerCode);
    setCopied(true);
    setTimeout(() => setCopied(false), 2000);
  };

  return (
    <div className="space-y-6">
      {/* Header */}
      <div className="bg-[#0b0f19] border border-[#192337] rounded-3xl p-6 sm:p-8 flex flex-col md:flex-row md:items-center justify-between gap-4">
        <div>
          <div className="flex items-center gap-2 text-xs font-bold text-[#00e5b0] mb-1">
            <Sparkles className="w-4 h-4" />
            <span>GoRouter Declarative Navigation</span>
          </div>
          <div className="flex items-baseline gap-2">
            <h2 className="text-xl sm:text-2xl font-bold text-white">
              هيكل التنقل والمسارات البرمجية (AppRouter)
            </h2>
            <span className="text-xs font-bold text-[#00e5b0]">by mouh ait mbark</span>
          </div>
          <p className="text-xs sm:text-sm text-[#8b9bb4] mt-1 max-w-2xl leading-relaxed">
            تم ضبط المسارات باستخدام <code>go_router</code> لربط كافة شاشات الترحيب والإعداد والشاشة الهيكلية مع تبويبات تعلم الإنجليزية الخمسة.
          </p>
        </div>
        <button
          onClick={handleCopy}
          className="flex items-center gap-2 px-4 py-2.5 rounded-xl bg-[#00e5b0] hover:bg-[#00c799] text-[#0b0f19] font-black text-xs sm:text-sm transition cursor-pointer shadow-lg shadow-[#00e5b0]/20 self-start md:self-auto"
        >
          {copied ? <Check className="w-4 h-4" /> : <Copy className="w-4 h-4" />}
          <span>نسخ ملف app_router.dart</span>
        </button>
      </div>

      {/* Route Map Visualizer */}
      <div className="grid grid-cols-1 md:grid-cols-3 gap-4">
        <div className="p-4 rounded-2xl bg-[#141c2b] border border-[#1f2b42] space-y-2">
          <div className="text-xs font-bold text-[#00e5b0] flex items-center gap-1.5">
            <Navigation className="w-3.5 h-3.5" />
            <span>1. مسار الإعداد (Onboarding Flow)</span>
          </div>
          <div className="space-y-1 font-mono text-xs text-white">
            <div className="p-2 bg-[#0b0f19] rounded-lg border border-[#192337]">/ (WelcomeScreen)</div>
            <div className="p-2 bg-[#0b0f19] rounded-lg border border-[#192337]">/duration (Plan Selection)</div>
            <div className="p-2 bg-[#0b0f19] rounded-lg border border-[#192337]">/daily-time (Daily Minutes)</div>
            <div className="p-2 bg-[#0b0f19] rounded-lg border border-[#192337]">/goal (Learning Goals)</div>
            <div className="p-2 bg-[#0b0f19] rounded-lg border border-[#192337]">/hobbies (Hobbies & Custom)</div>
          </div>
        </div>

        <div className="p-4 rounded-2xl bg-[#141c2b] border border-[#1f2b42] space-y-2">
          <div className="text-xs font-bold text-[#00e5b0] flex items-center gap-1.5">
            <Layers className="w-3.5 h-3.5" />
            <span>2. التبويبات التعليمية الخمسة (/home)</span>
          </div>
          <div className="space-y-1 font-mono text-xs text-white">
            <div className="p-2 bg-[#0b0f19] rounded-lg border border-[#192337]">Tab 1: الخطة والهدف و CEFR</div>
            <div className="p-2 bg-[#0b0f19] rounded-lg border border-[#192337]">Tab 2: مسار الدروس والوحدات</div>
            <div className="p-2 bg-[#0b0f19] rounded-lg border border-[#192337]">Tab 3: مراجعة لايتنر المتباعدة</div>
            <div className="p-2 bg-[#0b0f19] rounded-lg border border-[#192337]">Tab 4: المعلم الإنجليزي الذكي</div>
            <div className="p-2 bg-[#0b0f19] rounded-lg border border-[#192337]">Tab 5: سجل التقدم والإحصائيات</div>
          </div>
        </div>

        <div className="p-4 rounded-2xl bg-[#141c2b] border border-[#1f2b42] space-y-2">
          <div className="text-xs font-bold text-[#00e5b0] flex items-center gap-1.5">
            <ShieldCheck className="w-3.5 h-3.5" />
            <span>3. مميزات معمارية التنقل</span>
          </div>
          <div className="text-xs text-[#8b9bb4] space-y-2 leading-relaxed">
            <p>• <strong>توجيه تصريحي (Declarative):</strong> لا يعتمد على سياقات عشوائية، ومتوافق تماماً مع Riverpod.</p>
            <p>• <strong>تشغيل فوري دون إنترنت:</strong> كل المسارات محلية 100% بدون أي حاجة للاتصال بالشبكة.</p>
            <p>• <strong>تطبيق تعليمي نقي:</strong> خالٍ تماماً من أي وسائط غير تعليمية.</p>
          </div>
        </div>
      </div>

      {/* Code Display */}
      <div className="bg-[#070a12] border border-[#1f2b42] rounded-3xl overflow-hidden shadow-2xl">
        <div className="bg-[#0f1523] px-6 py-3 border-b border-[#1f2b42] flex items-center justify-between">
          <div className="flex items-center gap-2 font-mono text-xs text-[#00e5b0]">
            <Code2 className="w-4 h-4" />
            <span>lib/presentation/navigation/app_router.dart</span>
          </div>
          <span className="text-[11px] text-[#8b9bb4]">GoRouter Config</span>
        </div>

        <div className="p-6 overflow-x-auto text-left font-mono text-xs leading-relaxed text-[#00e5b0]/90" dir="ltr">
          <pre>{routerCode}</pre>
        </div>
      </div>
    </div>
  );
}
