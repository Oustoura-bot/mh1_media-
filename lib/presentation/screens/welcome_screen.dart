import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/theme/app_theme.dart';
import '../providers/navigation_provider.dart';
import '../providers/session_provider.dart';
import '../widgets/custom_modal_dialog.dart';

/// الشاشة الترحيبية للتطبيق - تعمل بالكامل أوفلاين
class WelcomeScreen extends ConsumerWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 20.0),
          child: ConstrainedBox(
            constraints: BoxConstraints(
              minHeight: MediaQuery.of(context).size.height - 70,
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                // الشعار العلوي
                Padding(
                  padding: const EdgeInsets.only(top: 16.0),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: AppColors.primaryTurquoiseGlow,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: AppColors.borderTurquoise),
                        ),
                        child: const Icon(
                          Icons.school_rounded,
                          color: AppColors.primary,
                          size: 26,
                        ),
                      ),
                      const SizedBox(width: 12),
                      RichText(
                        text: const TextSpan(
                          style: TextStyle(
                            fontFamily: AppTypography.fontLatin,
                            fontSize: 24,
                            fontWeight: FontWeight.w800,
                          ),
                          children: [
                            TextSpan(
                              text: 'English ',
                              style: TextStyle(color: AppColors.primary),
                            ),
                            TextSpan(
                              text: 'Journey 60',
                              style: TextStyle(color: AppColors.textPrimary),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 28),

                // المحتوى المركزي
                Column(
                  children: [
                    Container(
                      width: 132,
                      height: 132,
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: AppColors.borderTurquoise,
                          width: 2,
                        ),
                      ),
                      child: const Center(
                        child: Icon(
                          Icons.travel_explore_rounded,
                          color: AppColors.primary,
                          size: 64,
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),
                    const Text(
                      'رحلتك اليومية لتعلّم الإنجليزية',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'خطة ذكية مخصصة لمستواك وهواياتك خلال 30 إلى 60 يوماً — تعمل 100% دون إنترنت',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 13,
                        height: 1.5,
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Daily Offline English Mastery • Tailored to Your Pace',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 12,
                        fontFamily: AppTypography.fontLatin,
                      ),
                    ),
                    const SizedBox(height: 18),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.offline_bolt_rounded,
                            color: AppColors.primary,
                            size: 16,
                          ),
                          SizedBox(width: 8),
                          Text(
                            'يعمل دون إنترنت • حفظ محلي آمن • بدون إعلانات',
                            style: TextStyle(
                              color: AppColors.primary,
                              fontSize: 11.5,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 28),

                // أزرار الدخول: حساب جديد، تسجيل الدخول، وضع الضيف
                Column(
                  children: [
                    SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: ElevatedButton.icon(
                        onPressed: () => context.push('/register'),
                        icon: const Icon(Icons.person_add_alt_1_rounded, size: 20),
                        label: const Text(
                          'إنشاء حساب جديد',
                          style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800),
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    SizedBox(
                      width: double.infinity,
                      height: 48,
                      child: OutlinedButton.icon(
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppColors.textPrimary,
                          side: const BorderSide(color: AppColors.borderTurquoise),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(AppDimens.radiusButton),
                          ),
                        ),
                        onPressed: () => context.push('/login'),
                        icon: const Icon(Icons.login_rounded, size: 19, color: AppColors.primary),
                        label: const Text(
                          'تسجيل الدخول',
                          style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    SizedBox(
                      width: double.infinity,
                      height: 48,
                      child: TextButton.icon(
                        style: TextButton.styleFrom(
                          backgroundColor: AppColors.surface,
                          foregroundColor: AppColors.textPrimary,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(AppDimens.radiusButton),
                            side: const BorderSide(color: AppColors.border),
                          ),
                        ),
                        onPressed: () async {
                          await ref.read(sessionProvider.notifier).startGuest();
                          ref.read(onboardingStepProvider.notifier).state =
                              OnboardingStep.duration;
                          if (!context.mounted) return;
                          context.go('/duration');
                        },
                        icon: const Icon(Icons.flash_on_rounded, size: 18, color: AppColors.primary),
                        label: const Text(
                          'الدخول كضيف (بدء سريع أوفلاين)',
                          style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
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
              ],
            ),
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
