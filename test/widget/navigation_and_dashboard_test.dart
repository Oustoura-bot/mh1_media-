import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../lib/core/theme/app_theme.dart';
import '../../lib/presentation/screens/auth/login_screen.dart';
import '../../lib/presentation/screens/auth/register_screen.dart';
import '../../lib/presentation/screens/main_shell_screen.dart';
import '../../lib/presentation/screens/plan_dashboard_screen.dart';
import '../../lib/presentation/screens/welcome_screen.dart';

Widget _wrapWithApp(Widget child) {
  return ProviderScope(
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

  group('Widget Smoke & Navigation Tests', () {
    testWidgets('MainShellScreen renders 5 bottom navigation tabs cleanly',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        ProviderScope(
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

      expect(find.text('الخطة'), findsOneWidget);
      expect(find.text('الدروس'), findsOneWidget);
      expect(find.text('المراجعة'), findsOneWidget);
      expect(find.text('المساعد'), findsOneWidget);
      expect(find.text('التقدم'), findsOneWidget);
      expect(find.text('English Journey 60'), findsWidgets);
    });

    testWidgets('PlanDashboardScreen displays quick actions cleanly',
        (WidgetTester tester) async {
      await tester.pumpWidget(_wrapWithApp(const PlanDashboardScreen()));
      await tester.pumpAndSettle();

      expect(find.text('المفردات'), findsOneWidget);
      expect(find.text('الاستماع'), findsOneWidget);
      expect(find.text('المراجعة'), findsOneWidget);
      expect(find.text('التقدم'), findsOneWidget);
      expect(find.text('إجراءات سريعة'), findsOneWidget);
    });

    testWidgets('Auth screens render cleanly without errors',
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
      expect(find.text('English Journey 60'), findsWidgets);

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
      expect(find.text('إنشاء حساب جديد'), findsWidgets);
    });
  });
}
