import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../providers/onboarding_provider.dart';
import '../../core/theme/app_theme.dart';
import '../widgets/mh1_wordmark.dart';

/// شاشة البداية: شعار في المنتصف ثم الانتقال إلى '/' (الذي يطبق قواعد التوجيه).
class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen> {
  @override
  void initState() {
    super.initState();
    // تحميل اختيارات المستخدم المحفوظة قبل الانتقال حتى لا يبدأ من الصفر
    final loaded = ref.read(onboardingProvider.notifier).load();
    final minWait = Future<void>.delayed(const Duration(milliseconds: 1400));
    Future.wait([loaded, minWait]).then((_) {
      if (mounted) context.go('/');
    });
  }

  @override
  void dispose() {
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            const Expanded(child: Center(child: Mh1Wordmark(fontSize: 54))),
            const Text(
              'ENGLISH JOURNEY 60',
              style: TextStyle(
                color: AppColors.primary,
                fontFamily: AppTypography.fontLatin,
                fontWeight: FontWeight.w700,
                fontSize: 15,
                letterSpacing: 0.5,
              ),
            ),
            const SizedBox(height: 10),
            const _BarsMark(),
            const SizedBox(height: 34),
          ],
        ),
      ),
    );
  }
}

class _BarsMark extends StatelessWidget {
  const _BarsMark();

  @override
  Widget build(BuildContext context) {
    Widget bar(double h) => Container(
          width: 5,
          height: h,
          margin: const EdgeInsets.symmetric(horizontal: 2),
          decoration: BoxDecoration(
            color: AppColors.primary,
            borderRadius: BorderRadius.circular(2),
          ),
        );
    return SizedBox(
      height: 26,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [bar(14), bar(24), bar(18), bar(26)],
      ),
    );
  }
}
