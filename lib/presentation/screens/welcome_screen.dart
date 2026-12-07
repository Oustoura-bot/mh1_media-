import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/theme/app_theme.dart';
import '../providers/navigation_provider.dart';
import '../providers/session_provider.dart';
import '../widgets/custom_modal_dialog.dart';
import '../widgets/mh1_wordmark.dart';

/// الشاشة الترحيبية للتطبيق - تعمل بالكامل أوفلاين
class WelcomeScreen extends ConsumerWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                flex: 13,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Mh1Wordmark(fontSize: 46),
                    const SizedBox(height: 14),
                    const Text(
                      'رحلتك اليومية لتعلّم الإنجليزية\nتخدم بلا إنترنت',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 15,
                        height: 1.7,
                      ),
                    ),
                  ],
                ),
              ),
              const Spacer(flex: 4),
              SizedBox(
                height: 54,
                child: ElevatedButton(
                  onPressed: () => context.push('/register'),
                  child: const Text(
                    'إنشاء حساب جديد',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
                  ),
                ),
              ),
              const SizedBox(height: 10),
              SizedBox(
                height: 54,
                child: OutlinedButton(
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.textPrimary,
                    side: const BorderSide(color: AppColors.border, width: 1.5),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(AppDimens.radiusButton),
                    ),
                  ),
                  onPressed: () => context.push('/login'),
                  child: const Text(
                    'تسجيل الدخول',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                  ),
                ),
              ),
              const SizedBox(height: 6),
              SizedBox(
                height: 44,
                child: TextButton(
                  style: TextButton.styleFrom(foregroundColor: AppColors.textSecondary),
                  onPressed: () async {
                    await ref.read(sessionProvider.notifier).startGuest();
                    ref.read(onboardingStepProvider.notifier).state =
                        OnboardingStep.placementTestIntro;
                    if (!context.mounted) return;
                    context.go('/placement-test');
                  },
                  child: const Text(
                    'الدخول كضيف (بدء سريع أوفلاين)',
                    style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
                  ),
                ),
              ),
              TextButton(
                onPressed: () => _showOfflineNoticeModal(context),
                child: const Text(
                  'كيف يعمل التطبيق بدون إنترنت؟',
                  style: TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 12,
                    decoration: TextDecoration.underline,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showOfflineNoticeModal(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => CustomModalDialog(
        title: 'التعلّم الكامل دون إنترنت',
        description:
            'جميع الدروس والمفردات وقواعد النحو والتكرار المتباعد ومحرك النطق الصوتي تعمل محلياً على جهازك. تقدمك محفوظ محلياً ولن تغادر بياناتك هاتفك.',
        primaryButtonText: 'حسناً، فهمت',
        onPrimaryPressed: () => Navigator.of(ctx).pop(),
      ),
    );
  }
}
