import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../lib/core/services/connectivity_service.dart';
import '../../lib/core/theme/app_theme.dart';
import '../../lib/data/repositories/user_session_repository.dart';
import '../../lib/presentation/providers/network_status_provider.dart';
import '../../lib/presentation/screens/auth/login_screen.dart';
import '../../lib/presentation/screens/auth/register_screen.dart';
import '../../lib/presentation/screens/main_shell_screen.dart';
import '../../lib/presentation/screens/plan_dashboard_screen.dart';
import '../../lib/presentation/screens/welcome_screen.dart';
import '../../lib/presentation/widgets/connection_status_banner.dart';
import '../../lib/presentation/widgets/custom_bottom_nav.dart';
import '../../lib/presentation/widgets/custom_top_bar.dart';
import '../../lib/presentation/widgets/mh1_wordmark.dart';

Widget _wrapWithApp(Widget child, {ConnectivityService? connectivity}) {
  return ProviderScope(
    overrides: [
      if (connectivity != null)
        connectivityServiceProvider.overrideWithValue(connectivity),
      networkStatusProvider.overrideWith(
        (ref) => NetworkStatusNotifier(
          connectivityService:
              connectivity ?? ConnectivityService.withProbe(({required timeout}) async => false),
          autoCheck: false,
        ),
      ),
    ],
    child: MaterialApp(
      theme: AppTheme.darkTheme,
      home: Directionality(
        textDirection: TextDirection.rtl,
        child: Scaffold(body: child),
      ),
    ),
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('BeFahm Widget Smoke & Navigation Tests', () {
    testWidgets('MainShellScreen renders 5 bottom navigation tabs and BeFahm brand',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            networkStatusProvider.overrideWith(
              (ref) => NetworkStatusNotifier(
                connectivityService: ConnectivityService.withProbe(
                  ({required timeout}) async => false,
                ),
                autoCheck: false,
              ),
            ),
          ],
          child: MaterialApp(
            theme: AppTheme.darkTheme,
            home: const Directionality(
              textDirection: TextDirection.rtl,
              child: MainShellScreen(),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final bottomNav = find.byType(CustomBottomNav);
      expect(find.descendant(of: bottomNav, matching: find.text('الخطة')), findsOneWidget);
      expect(find.descendant(of: bottomNav, matching: find.text('الدروس')), findsOneWidget);
      expect(
        find.descendant(
          of: bottomNav,
          matching: find.text('المراجعة'),
        ),
        findsOneWidget,
      );
      expect(find.descendant(of: bottomNav, matching: find.text('المساعد')), findsOneWidget);
      expect(find.descendant(of: bottomNav, matching: find.text('التقدم')), findsOneWidget);
      final mainShellBrand = find.descendant(
        of: find.byType(CustomTopBar),
        matching: find.byWidgetPredicate((w) => w is Image && w.image is AssetImage && (w.image as AssetImage).assetName.contains('befahm_header_logo')),
      );
      expect(mainShellBrand, findsOneWidget);
    });

    testWidgets('PlanDashboardScreen shows zero after a missed day and keeps quick actions',
        (WidgetTester tester) async {
      final repo = UserSessionRepository();
      final oldLesson = DateTime.now().subtract(const Duration(days: 3));
      final saved = await repo.completeDayActivity(dayNumber: 1, atDate: oldLesson);
      expect(saved.streakDays, 1);

      await tester.pumpWidget(_wrapWithApp(const PlanDashboardScreen()));
      await tester.pumpAndSettle();

      final streak = tester.widget<Text>(find.byKey(const Key('home-current-streak')));
      expect(streak.data, '0');

      expect(find.text('المفردات'), findsOneWidget);
      expect(find.text('الاستماع'), findsOneWidget);
      expect(find.text('المراجعة'), findsOneWidget);
      expect(find.text('التقدم'), findsOneWidget);
      expect(find.text('إجراءات سريعة'), findsOneWidget);
      expect(find.byType(ConnectionStatusBanner), findsOneWidget);
      expect(find.textContaining('المساعد المحلي متاح'), findsOneWidget);
    });

    testWidgets('Auth screens render BeFahm branding cleanly without errors',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            theme: AppTheme.darkTheme,
            home: const Directionality(
              textDirection: TextDirection.rtl,
              child: WelcomeScreen(),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byType(Mh1Wordmark), findsOneWidget);

      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            theme: AppTheme.darkTheme,
            home: const Directionality(
              textDirection: TextDirection.rtl,
              child: LoginScreen(),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('BeFahm'), findsWidgets);
      expect(find.text('تسجيل الدخول'), findsWidgets);

      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            theme: AppTheme.darkTheme,
            home: const Directionality(
              textDirection: TextDirection.rtl,
              child: RegisterScreen(),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('BeFahm'), findsWidgets);
      expect(find.text('إنشاء حساب'), findsWidgets);
      expect(find.text('إنشاء الحساب وبدء الرحلة'), findsOneWidget);
    });

    testWidgets('ConnectionStatusBanner updates visually between offline and online states',
        (WidgetTester tester) async {
      bool simulateOnline = false;
      final probe = ConnectivityService.withProbe(
        ({required timeout}) async => simulateOnline,
      );
      final notifier = NetworkStatusNotifier(
        connectivityService: probe,
        hasCloudEndpoint: true,
        autoCheck: false,
      );
      // الافتراضي دابا مطفي، فكنفعّلوه باش نختبرو حالة "متاح".
      await notifier.setOnlineAiOptIn(true);

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            networkStatusProvider.overrideWith((ref) => notifier),
          ],
          child: MaterialApp(
            theme: AppTheme.darkTheme,
            home: const Directionality(
              textDirection: TextDirection.rtl,
              child: Scaffold(body: ConnectionStatusBanner()),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.textContaining('تعمل دون إنترنت'), findsOneWidget);

      // ملي الإنترنت خدام وكلشي مزيان، الشريط كيتخبى (ما بقاش كيبان ديما).
      simulateOnline = true;
      await notifier.checkConnectivity();
      await tester.pumpAndSettle();
      expect(find.textContaining('متصل بالإنترنت'), findsNothing);
      expect(find.text('فحص'), findsNothing);
    });
  });
}
