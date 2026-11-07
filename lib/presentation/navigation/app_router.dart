import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../screens/welcome_screen.dart';
import '../screens/duration_selection_screen.dart';
import '../screens/daily_time_selection_screen.dart';
import '../screens/goal_selection_screen.dart';
import '../screens/hobbies_selection_screen.dart';
import '../screens/placement_test_screen.dart';
import '../screens/quiz_result_screen.dart';
import '../screens/plan_dashboard_screen.dart';
import '../screens/lesson_screen.dart';
import '../screens/lesson_mastery_quiz_screen.dart';
import '../screens/spaced_repetition_screen.dart';
import '../screens/listening_pronunciation_screen.dart';
import '../screens/offline_tutor_screen.dart';
import '../screens/post_session_report_screen.dart';
import '../screens/stats_progress_screen.dart';
import '../screens/settings_privacy_screen.dart';
import '../screens/main_shell_screen.dart';
import '../screens/login_screen.dart';
import '../screens/register_screen.dart';

/// مسارات GoRouter لجميع الشاشات الـ 16 المطلوبة لتطبيق English Journey 60
class AppRouter {
  static final GlobalKey<NavigatorState> rootNavigatorKey = GlobalKey<NavigatorState>();

  static final GoRouter router = GoRouter(
    navigatorKey: rootNavigatorKey,
    initialLocation: '/',
    routes: [
      // 1. شاشة الترحيب
      GoRoute(
        path: '/',
        name: 'welcome',
        builder: (context, state) => const WelcomeScreen(),
      ),

      GoRoute(
        path: '/login',
        name: 'login',
        builder: (context, state) => const LoginScreen(),
      ),

      GoRoute(
        path: '/register',
        name: 'register',
        builder: (context, state) => const RegisterScreen(),
      ),

      // 2. مدة الخطة (14، 30، 60، 90 يوماً)
      GoRoute(
        path: '/duration',
        name: 'duration',
        builder: (context, state) => const DurationSelectionScreen(),
      ),

      // 3. وقت الدراسة اليومي (5 إلى 60 دقيقة)
      GoRoute(
        path: '/daily-time',
        name: 'daily-time',
        builder: (context, state) => const DailyTimeSelectionScreen(),
      ),

      // 4. هدف التعلم
      GoRoute(
        path: '/goal',
        name: 'goal',
        builder: (context, state) => const GoalSelectionScreen(),
      ),

      // 5. الهوايات والاهتمامات
      GoRoute(
        path: '/hobbies',
        name: 'hobbies',
        builder: (context, state) => const HobbiesSelectionScreen(),
      ),

      // 6. اختبار تحديد المستوى التكيفي (30 سؤال)
      GoRoute(
        path: '/placement-test',
        name: 'placement-test',
        builder: (context, state) => const PlacementTestScreen(),
      ),

      // 7. نتيجة الاختبار وتوزيع مهارات CEFR
      GoRoute(
        path: '/quiz-result',
        name: 'quiz-result',
        builder: (context, state) => const QuizResultScreen(),
      ),

      // 8. شاشة خطة الأيام
      GoRoute(
        path: '/plan-dashboard',
        name: 'plan-dashboard',
        builder: (context, state) => const PlanDashboardScreen(),
      ),

      // 9. شاشة الدرس
      GoRoute(
        path: '/lesson',
        name: 'lesson',
        builder: (context, state) => const LessonScreen(),
      ),

      // 10. شاشة اختبار إتقان الدرس
      GoRoute(
        path: '/mastery-quiz',
        name: 'mastery-quiz',
        builder: (context, state) => const LessonMasteryQuizScreen(),
      ),

      // 11. شاشة مراجعة الكلمات المتباعدة (نظام لايتنر)
      GoRoute(
        path: '/spaced-repetition',
        name: 'spaced-repetition',
        builder: (context, state) => const SpacedRepetitionScreen(),
      ),

      // 12. شاشة الاستماع والنطق
      GoRoute(
        path: '/listening',
        name: 'listening',
        builder: (context, state) => const ListeningPronunciationScreen(),
      ),

      // 13. شاشة AI English Tutor (المعلم الذكي أوفلاين)
      GoRoute(
        path: '/tutor',
        name: 'tutor',
        builder: (context, state) => const OfflineTutorScreen(),
      ),

      // 14. شاشة التقرير بعد المحادثة أو الاختبار
      GoRoute(
        path: '/report',
        name: 'report',
        builder: (context, state) => const PostSessionReportScreen(),
      ),

      // 15. شاشة الإحصائيات والتقدم
      GoRoute(
        path: '/stats',
        name: 'stats',
        builder: (context, state) => const StatsProgressScreen(),
      ),

      // 16. شاشة الإعدادات والخصوصية
      GoRoute(
        path: '/settings',
        name: 'settings',
        builder: (context, state) => const SettingsPrivacyScreen(),
      ),

      // الشاشة الرئيسية الجامعة للتبويبات
      GoRoute(
        path: '/home',
        name: 'home',
        builder: (context, state) => const MainShellScreen(),
      ),
    ],
  );
}
