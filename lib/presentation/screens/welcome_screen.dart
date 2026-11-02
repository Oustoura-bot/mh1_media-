import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/theme/app_theme.dart';
import '../providers/navigation_provider.dart';
import '../widgets/custom_modal_dialog.dart';

/// الشاشة الترحيبية - توضح عمل التطبيق دون إنترنت والخصوصية الكاملة
class WelcomeScreen extends ConsumerWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 20.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              // الشعار العلوي
              Padding(
                padding: const EdgeInsets.only(top: 20.0),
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
                        Icons.auto_awesome,
                        color: AppColors.primaryTurquoise,
                        size: 26,
                      ),
                    ),
                    const SizedBox(width: 12),
                    RichText(
                      text: const TextSpan(
                        style: TextStyle(
                          fontFamily: 'Cairo',
                          fontSize: 24,
                          fontWeight: FontWeight.w900,
                        ),
                        children: [
                          TextSpan(
                            text: 'English ',
                            style: TextStyle(color: AppColors.primaryTurquoise),
                          ),
                          TextSpan(
                            text: 'Journey 60',
                            style: TextStyle(color: AppColors.textWhite),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              // المحتوى المركزي والأيقونة البارزة المستوحاة من التصميم المرفق
              Column(
                children: [
                  // رسم توضيحي بارز
                  Container(
                    width: 140,
                    height: 140,
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: AppColors.primaryTurquoise.withOpacity(0.3),
                        width: 2,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.primaryTurquoise.withOpacity(0.15),
                          blurRadius: 40,
                          spreadRadius: 5,
                        ),
                      ],
                    ),
                    child: const Center(
                      child: Icon(
                        Icons.travel_explore_rounded,
                        color: AppColors.primaryTurquoise,
                        size: 70,
                      ),
                    ),
                  ),
                  const SizedBox(height: 32),

                  // نصوص واضحة بالعربية والإنجليزية (Dual typography كما في الصورة)
                  const Text(
                    'تعلم الإنجليزية دون إنترنت',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: AppColors.textWhite,
                      fontSize: 22,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'Learn English 100% Offline with Your Hobbies',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: AppColors.textMuted,
                      fontSize: 13,
                      fontFamily: 'Roboto',
                    ),
                  ),
                  const SizedBox(height: 20),

                  // شارة الخصوصية وعدم طلب تسجيل الدخول
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.verified_user_rounded,
                          color: AppColors.primaryTurquoise,
                          size: 16,
                        ),
                        SizedBox(width: 8),
                        Text(
                          'مجاني بالكامل • لا تسجيل دخول • لا إعلانات',
                          style: TextStyle(
                            color: AppColors.primaryTurquoise,
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),

              // زر المتابعة الرئيسي المطابق للتصميم المرفق
              Column(
                children: [
                  SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primaryTurquoise,
                        foregroundColor: const Color(0xFF0B0F19),
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                      onPressed: () {
                        ref.read(onboardingStepProvider.notifier).state = OnboardingStep.duration;
                        try {
                          context.push('/duration');
                        } catch (_) {
                          context.go('/duration');
                        }
                      },
                      child: const Text(
                        'ابدأ تخصيص خطتك',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextButton(
                    onPressed: () {
                      _showOfflineNoticeModal(context);
                    },
                    child: const Text(
                      'كيف يعمل التطبيق بدون إنترنت؟',
                      style: TextStyle(
                        color: AppColors.textMuted,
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
    );
  }

  void _showOfflineNoticeModal(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => CustomModalDialog(
        title: 'طريقة العمل دون إنترنت !!',
        description:
            'جميع الدروس والمفردات والتمارين الصوتية مخزنة محلياً في قاعدة بيانات SQLite داخل جهازك. لا تحتاج لإنترنت للتعلم، وبياناتك لا تغادر هاتفك مطلقاً.',
        primaryButtonText: 'حسناً، فهمت',
        onPrimaryPressed: () => Navigator.of(ctx).pop(),
      ),
    );
  }
}
