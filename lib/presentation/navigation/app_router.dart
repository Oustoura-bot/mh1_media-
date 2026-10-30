import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../screens/welcome_screen.dart';
import '../screens/duration_selection_screen.dart';
import '../screens/daily_time_selection_screen.dart';
import '../screens/goal_selection_screen.dart';
import '../screens/hobbies_selection_screen.dart';
import '../screens/placement_test_screen.dart';
import '../screens/quiz_result_screen.dart';
import '../screens/main_shell_screen.dart';

/// هيكل التنقل المعرف بـ GoRouter لتطبيق English Journey 60
class AppRouter {
  static final GlobalKey<NavigatorState> rootNavigatorKey = GlobalKey<NavigatorState>();

  static final GoRouter router = GoRouter(
    navigatorKey: rootNavigatorKey,
    initialLocation: '/',
    routes: [
      // 1. شاشة الترحيب والخصوصية
      GoRoute(
        path: '/',
        name: 'welcome',
        builder: (context, state) => const WelcomeScreen(),
      ),

      // 2. مدة الخطة
      GoRoute(
        path: '/duration',
        name: 'duration',
        builder: (context, state) => const DurationSelectionScreen(),
      ),

      // 3. وقت الدراسة اليومي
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

      // 6. اختبار تحديد المستوى التكيفي (Phase 5)
      GoRoute(
        path: '/placement-test',
        name: 'placement-test',
        builder: (context, state) => const PlacementTestScreen(),
      ),

      // 7. نتيجة الاختبار وتوزيع المهارات
      GoRoute(
        path: '/quiz-result',
        name: 'quiz-result',
        builder: (context, state) => const QuizResultScreen(),
      ),

      // 8. الشاشة الرئيسية للتطبيق التعليمي
      GoRoute(
        path: '/home',
        name: 'home',
        builder: (context, state) => const MainShellScreen(),
      ),
    ],
  );
}
