import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../core/enums/placement_status.dart';
import '../../core/services/local_session_service.dart';
import '../../data/repositories/user_session_repository.dart';
import '../../domain/models/session_models.dart';
import '../screens/about_screen.dart';
import '../screens/achievements_screen.dart';
import '../screens/auth/guest_screen.dart';
import '../screens/auth/login_screen.dart';
import '../screens/auth/confirm_email_screen.dart';
import '../screens/auth/forgot_password_screen.dart';
import '../screens/auth/reset_password_screen.dart';
import '../screens/splash_screen.dart';
import '../screens/auth/register_screen.dart';
import '../screens/daily_time_selection_screen.dart';
import '../screens/duration_selection_screen.dart';
import '../screens/goal_selection_screen.dart';
import '../screens/grammar_lesson_screen.dart';
import '../screens/grammar_screen.dart';
import '../screens/hobbies_selection_screen.dart';
import '../screens/lesson_mastery_quiz_screen.dart';
import '../screens/extra_practice_screen.dart';
import '../screens/listening_screen.dart';
import '../screens/personal_dictionary_screen.dart';
import '../screens/stories_screen.dart';
import '../screens/writing_practice_screen.dart';
import '../screens/story_reading_screen.dart';
import '../screens/podcast_screen.dart';
import '../screens/podcast_episode_screen.dart';
import '../screens/reading_practice_screen.dart';
import '../screens/before_after_screen.dart';
import '../screens/certificate_screen.dart';
import '../screens/lesson_screen.dart';
import '../screens/mistakes_screen.dart';
import '../screens/lessons_topics_screen.dart';
import '../screens/listening_pronunciation_screen.dart';
import '../screens/main_shell_screen.dart';
import '../screens/offline_tutor_screen.dart';
import '../screens/phonics_screen.dart';
import '../screens/placement_test_screen.dart';
import '../screens/plan_dashboard_screen.dart';
import '../screens/post_session_report_screen.dart';
import '../screens/profile_screen.dart';
import '../screens/production_practice_screen.dart';
import '../screens/pronunciation_practice_screen.dart';
import '../screens/quiz_result_screen.dart';
import '../screens/legal_text_screen.dart';
import '../screens/settings_privacy_screen.dart';
import '../screens/say_it_screen.dart';
import '../screens/shadowing_screen.dart';
import '../screens/weekly_goal_screen.dart';
import '../screens/spaced_repetition_screen.dart';
import '../screens/stats_progress_screen.dart';
import '../screens/quick_session_screen.dart';
import '../screens/study_time_screen.dart';
import '../screens/vocabulary_screen.dart';
import '../screens/voice_tutor_screen.dart';
import '../screens/weekly_review_quiz_screen.dart';
import '../screens/welcome_screen.dart';

/// مسارات GoRouter لجميع شاشات تطبيق BeFahm
class AppRouter {
  static final GlobalKey<NavigatorState> rootNavigatorKey =
      GlobalKey<NavigatorState>();

  static final GoRouter router = GoRouter(
    navigatorKey: rootNavigatorKey,
    initialLocation: '/splash',
    redirect: (BuildContext context, GoRouterState state) async {
      final loc = state.matchedLocation;
      final sessionRepo = UserSessionRepository();
      final placementStatus = await sessionRepo.getPlacementStatus();
      final session = await LocalSessionService().restoreSession();

      // 1. إذا كان المستخدم قد أنهى اختبار تحديد المستوى، نمنع عودته لشاشة الترحيب أو التمهيد ونوجهه للرئيسية
      if ((loc == '/' || loc == '/welcome') &&
          (placementStatus == PlacementStatus.completed ||
              session.profile?.placementCompleted == true)) {
        return '/home';
      }

      // 1.5 مستخدم مسجّل لم يُكمل التهيئة: احفظ آخر خطوة وأعده إليها عند فتح التطبيق
      const onboardingSteps = {'/placement-test'};
      final signedIn = session.status == LocalSessionStatus.localUser ||
          session.status == LocalSessionStatus.guest;
      final placementDone = placementStatus == PlacementStatus.completed ||
          session.profile?.placementCompleted == true;
      if (signedIn && !placementDone) {
        final prefs = await SharedPreferences.getInstance();
        final stepKey = 'ej60_onboarding_step_${session.profile?.userId ?? ''}';
        if (onboardingSteps.contains(loc)) {
          await prefs.setString(stepKey, loc);
        } else if (loc == '/') {
          final step = prefs.getString(stepKey);
          // لا نعيد شاشة الترحيب لمستخدم مسجّل: نكمل من آخر خطوة أو من البداية
          return (step != null && onboardingSteps.contains(step))
              ? step
              : '/placement-test';
        }
      }

      // 2. إذا سجّل الخروج وحاول فتح الجذر /، نوجهه لصفحة تسجيل الدخول
      if (loc == '/' && session.status == LocalSessionStatus.signedOut) {
        return '/login';
      }

      // 3. منع إعادة فتح اختبار تحديد المستوى بعد إنهائه إلا عبر إذن صريح من الإعدادات (?retake=true)
      if (loc == '/placement-test' &&
          placementStatus == PlacementStatus.completed) {
        final isRetake = state.uri.queryParameters['retake'] == 'true';
        if (!isRetake) {
          return '/home';
        }
      }

      return null;
    },
    routes: [
      GoRoute(
        path: '/splash',
        name: 'splash',
        builder: (context, state) => const SplashScreen(),
      ),
      GoRoute(
        path: '/',
        name: 'welcome',
        builder: (context, state) => const WelcomeScreen(),
      ),
      GoRoute(
        path: '/welcome',
        name: 'welcome-alias',
        builder: (context, state) => const WelcomeScreen(),
      ),
      GoRoute(
        path: '/duration',
        name: 'duration',
        builder: (context, state) => const DurationSelectionScreen(),
      ),
      GoRoute(
        path: '/daily-time',
        name: 'daily-time',
        builder: (context, state) => const DailyTimeSelectionScreen(),
      ),
      GoRoute(
        path: '/goal',
        name: 'goal',
        builder: (context, state) => const GoalSelectionScreen(),
      ),
      GoRoute(
        path: '/hobbies',
        name: 'hobbies',
        builder: (context, state) => const HobbiesSelectionScreen(),
      ),
      GoRoute(
        path: '/placement-test',
        name: 'placement-test',
        builder: (context, state) => const PlacementTestScreen(),
      ),
      GoRoute(
        path: '/quiz-result',
        name: 'quiz-result',
        builder: (context, state) => const QuizResultScreen(),
      ),
      GoRoute(
        path: '/plan-dashboard',
        name: 'plan-dashboard',
        builder: (context, state) => const PlanDashboardScreen(),
      ),
      GoRoute(
        path: '/lesson',
        name: 'lesson',
        builder: (context, state) => const LessonScreen(),
      ),
      GoRoute(
        path: '/quick-session',
        name: 'quick-session',
        builder: (context, state) => QuickSessionScreen(
          lessonId: state.uri.queryParameters['lesson'],
        ),
      ),
      GoRoute(
        path: '/mistakes',
        name: 'mistakes',
        builder: (context, state) => const MistakesScreen(),
      ),
      GoRoute(
        path: '/before-after',
        name: 'before-after',
        builder: (context, state) => const BeforeAfterScreen(),
      ),
      GoRoute(
        path: '/certificate',
        name: 'certificate',
        builder: (context, state) => const CertificateScreen(),
      ),
      GoRoute(
        path: '/extra-practice',
        name: 'extra-practice',
        builder: (context, state) => const ExtraPracticeScreen(),
      ),
      GoRoute(
        path: '/listen/:id',
        name: 'listen',
        builder: (context, state) =>
            ListeningScreen(lessonId: state.pathParameters['id'] ?? ''),
      ),
      GoRoute(
        path: '/dictionary',
        name: 'dictionary',
        builder: (context, state) => const PersonalDictionaryScreen(),
      ),
      GoRoute(
        path: '/weak-review',
        name: 'weak-review',
        builder: (context, state) => const WeakReviewScreen(),
      ),
      GoRoute(
        path: '/stories',
        name: 'stories',
        builder: (context, state) => const StoriesScreen(),
      ),
      GoRoute(
        path: '/story/:id',
        name: 'story',
        builder: (context, state) =>
            StoryReadingScreen(storyId: state.pathParameters['id'] ?? ''),
      ),
      GoRoute(
        path: '/story/:id/read',
        name: 'story-read',
        builder: (context, state) =>
            ReadingPracticeScreen(storyId: state.pathParameters['id'] ?? ''),
      ),
      GoRoute(
        path: '/podcast',
        name: 'podcast',
        builder: (context, state) => const PodcastScreen(),
      ),
      GoRoute(
        path: '/podcast/:id',
        name: 'podcast-episode',
        builder: (context, state) =>
            PodcastEpisodeScreen(episodeId: state.pathParameters['id'] ?? ''),
      ),
      GoRoute(
        path: '/writing',
        name: 'writing',
        builder: (context, state) => const WritingPracticeScreen(),
      ),
      GoRoute(
        path: '/grammar',
        name: 'grammar',
        builder: (context, state) => const GrammarScreen(),
      ),
      GoRoute(
        path: '/grammar/:id',
        name: 'grammar-lesson',
        builder: (context, state) =>
            GrammarLessonScreen(lessonId: state.pathParameters['id'] ?? ''),
      ),
      GoRoute(
        path: '/vocabulary',
        name: 'vocabulary',
        builder: (context, state) => const VocabularyScreen(),
      ),
      GoRoute(
        path: '/lessons-topics',
        name: 'lessons-topics',
        builder: (context, state) => const LessonsTopicsScreen(),
      ),
      GoRoute(
        path: '/mastery-quiz',
        name: 'mastery-quiz',
        builder: (context, state) => const LessonMasteryQuizScreen(),
      ),
      GoRoute(
        path: '/spaced-repetition',
        name: 'spaced-repetition',
        builder: (context, state) => const SpacedRepetitionScreen(),
      ),
      GoRoute(
        path: '/weekly-review',
        name: 'weekly-review',
        builder: (context, state) => const WeeklyReviewQuizScreen(),
      ),
      GoRoute(
        path: '/listening',
        name: 'listening',
        builder: (context, state) => const ListeningPronunciationScreen(),
      ),
      GoRoute(
        path: '/tutor',
        name: 'tutor',
        builder: (context, state) => OfflineTutorScreen(
          initialScenario: state.uri.queryParameters['scenario'],
        ),
      ),
      GoRoute(
        path: '/voice-tutor',
        name: 'voice-tutor',
        builder: (context, state) => VoiceTutorScreen(
          initialScenario: state.uri.queryParameters['scenario'],
        ),
      ),
      GoRoute(
        path: '/pronunciation-practice',
        name: 'pronunciation-practice',
        builder: (context, state) => const PronunciationPracticeScreen(),
      ),
      GoRoute(
        path: '/report',
        name: 'report',
        builder: (context, state) => const PostSessionReportScreen(),
      ),
      GoRoute(
        path: '/stats',
        name: 'stats',
        builder: (context, state) => const StatsProgressScreen(),
      ),
      GoRoute(
        path: '/weekly-goal',
        name: 'weekly-goal',
        builder: (context, state) => const WeeklyGoalScreen(),
      ),
      GoRoute(
        path: '/achievements',
        name: 'achievements',
        builder: (context, state) => const AchievementsScreen(),
      ),
      GoRoute(
        path: '/study-time',
        name: 'study-time',
        builder: (context, state) => StudyTimeScreen(
          fromOnboarding: state.uri.queryParameters['from'] == 'onboarding',
        ),
      ),
      GoRoute(
        path: '/about',
        name: 'about',
        builder: (context, state) => const AboutScreen(),
      ),
      GoRoute(
        path: '/production-practice',
        name: 'production-practice',
        builder: (context, state) => const ProductionPracticeScreen(),
      ),
      GoRoute(
        path: '/phonics',
        name: 'phonics',
        builder: (context, state) => const PhonicsScreen(),
      ),
      GoRoute(
        path: '/shadowing',
        name: 'shadowing',
        builder: (context, state) => const ShadowingScreen(),
      ),
      GoRoute(
        path: '/say-it',
        name: 'say-it',
        builder: (context, state) => const SayItScreen(),
      ),
      GoRoute(
        path: '/privacy',
        name: 'privacy',
        builder: (context, state) => LegalTextScreen.privacy(),
      ),
      GoRoute(
        path: '/terms',
        name: 'terms',
        builder: (context, state) => LegalTextScreen.terms(),
      ),
      GoRoute(
        path: '/settings',
        name: 'settings',
        builder: (context, state) => const SettingsPrivacyScreen(),
      ),
      GoRoute(
        path: '/home',
        name: 'home',
        builder: (context, state) => const MainShellScreen(),
      ),
      GoRoute(
        path: '/profile',
        name: 'profile',
        builder: (context, state) => const ProfileScreen(),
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
      GoRoute(
        path: '/guest',
        name: 'guest',
        builder: (context, state) => const GuestScreen(),
      ),
      GoRoute(
        path: '/confirm-email',
        name: 'confirm-email',
        builder: (context, state) => ConfirmEmailScreen(
          email: state.uri.queryParameters['email'] ?? '',
          state: state.uri.queryParameters['state'] ?? '',
        ),
      ),
      GoRoute(
        path: '/forgot-password',
        name: 'forgot-password',
        builder: (context, state) => const ForgotPasswordScreen(),
      ),
      GoRoute(
        path: '/reset-password',
        name: 'reset-password',
        builder: (context, state) => ResetPasswordScreen(
          state: state.uri.queryParameters['state'] ?? '',
        ),
      ),
    ],
  );
}
