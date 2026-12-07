import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../providers/onboarding_provider.dart';
import '../../../core/theme/app_theme.dart';
import '../../providers/session_provider.dart';

class GuestScreen extends ConsumerStatefulWidget {
  const GuestScreen({super.key});

  @override
  ConsumerState<GuestScreen> createState() => _GuestScreenState();
}

class _GuestScreenState extends ConsumerState<GuestScreen> {
  bool _isLoading = false;

  Future<void> _handleGuestStart() async {
    setState(() => _isLoading = true);
    try {
      await ref.read(sessionProvider.notifier).startGuest();
      ref.read(onboardingProvider.notifier).reset();
      if (!mounted) return;
      context.go('/placement-test');
    } catch (_) {
      if (!mounted) return;
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('دخول سريع كضيف'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded),
          onPressed: () => context.pop(),
        ),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppDimens.spacing24),
          child: Column(
            children: [
              const Spacer(),
              Container(
                width: 100,
                height: 100,
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  shape: BoxShape.circle,
                  border: Border.all(color: AppColors.primaryTurquoise, width: 2),
                ),
                child: const Icon(
                  Icons.person_outline_rounded,
                  color: AppColors.primaryTurquoise,
                  size: 52,
                ),
              ),
              const SizedBox(height: AppDimens.spacing24),
              const Text(
                'التعلم كضيف محلي',
                style: TextStyle(
                  color: AppColors.textWhite,
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: AppDimens.spacing8),
              const Text(
                'Guest Learner Mode • 100% Offline',
                style: TextStyle(
                  color: AppColors.textMuted,
                  fontSize: 14,
                  fontFamily: AppTypography.fontLatin,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: AppDimens.spacing24),
              Container(
                padding: const EdgeInsets.all(AppDimens.spacing16),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(AppDimens.radiusCard),
                ),
                child: const Column(
                  children: [
                    _FeatureItem(
                      icon: Icons.wifi_off_rounded,
                      text: 'يعمل التطبيق بالكامل دون الحاجة لاتصال بالإنترنت',
                    ),
                    SizedBox(height: 12),
                    _FeatureItem(
                      icon: Icons.lock_outline_rounded,
                      text: 'بيانات تقدمك واختباراتك محفوظة محلياً في هاتفك بأمان',
                    ),
                    SizedBox(height: 12),
                    _FeatureItem(
                      icon: Icons.edit_note_rounded,
                      text: 'يمكنك ترقية الحساب إلى ملف شخصي مسمى في أي وقت',
                    ),
                  ],
                ),
              ),
              const Spacer(),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _isLoading ? null : _handleGuestStart,
                  child: _isLoading
                      ? const SizedBox(
                          width: 24,
                          height: 24,
                          child: CircularProgressIndicator(
                            strokeWidth: 2.5,
                            color: AppColors.background,
                          ),
                        )
                      : const Text('ابدأ التعلم الآن كضيف'),
                ),
              ),
              const SizedBox(height: AppDimens.spacing16),
              TextButton(
                onPressed: () => context.push('/register'),
                child: const Text(
                  'أو أنشئ ملفاً شخصياً مسمى',
                  style: TextStyle(
                    color: AppColors.primaryTurquoise,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _FeatureItem extends StatelessWidget {
  final IconData icon;
  final String text;

  const _FeatureItem({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, color: AppColors.primaryTurquoise, size: 20),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            text,
            style: const TextStyle(color: AppColors.textPrimary, fontSize: 13),
          ),
        ),
      ],
    );
  }
}
