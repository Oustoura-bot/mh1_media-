import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/theme/app_theme.dart';
import '../providers/navigation_provider.dart';
import '../providers/onboarding_provider.dart';

/// شاشة اختيار مدة التعلم: 14 أو 30 أو 60 أو 90 يوماً
class DurationSelectionScreen extends ConsumerWidget {
  const DurationSelectionScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final onboarding = ref.watch(onboardingProvider);
    final notifier = ref.read(onboardingProvider.notifier);

    final options = [
      {'days': 14, 'title': '14 يوماً', 'sub': 'أسبوعان مكثفان للمراجعة السريعة', 'badge': 'مكثف'},
      {'days': 30, 'title': '30 يوماً', 'sub': 'شهر متوازن لاكتساب عادة يومية', 'badge': 'متوازن'},
      {'days': 60, 'title': '60 يوماً', 'sub': 'المدة المثالية لترسيخ مستوى كامل', 'badge': 'موصى به'},
      {'days': 90, 'title': '90 يوماً', 'sub': 'فترة عميقة للانتقال الواثق بين المستويات', 'badge': 'شامل'},
    ];

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: BeOutSubPageAppBar(
        title: const Text('مدة الرحلة'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_forward_ios_rounded, color: AppColors.textWhite, size: 20),
          onPressed: () {
            ref.read(onboardingStepProvider.notifier).state = OnboardingStep.welcome;
            if (context.canPop()) {
              context.pop();
            } else {
              context.go('/');
            }
          },
        ),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                'كم يوماً تريد أن تستمر رحلتك؟',
                style: TextStyle(
                  color: AppColors.textWhite,
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 6),
              const Text(
                'اختر المدة التي تناسب التزامك، وسنقوم بحساب خطتك اليومية وتوزيع الدروس والمراجعة بناءً عليها.',
                style: TextStyle(
                  color: AppColors.textMuted,
                  fontSize: 12,
                  height: 1.5,
                ),
              ),
              const SizedBox(height: 24),

              Expanded(
                child: ListView.separated(
                  itemCount: options.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 12),
                  itemBuilder: (context, index) {
                    final item = options[index];
                    final days = item['days'] as int;
                    final isSelected = onboarding.selectedDays == days;

                    return GestureDetector(
                      onTap: () => notifier.setDays(days),
                      child: Container(
                        padding: const EdgeInsets.all(18),
                        decoration: BoxDecoration(
                          color: isSelected ? const Color(0xFF142436) : AppColors.surface,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: isSelected ? AppColors.primaryTurquoise : AppColors.border,
                            width: isSelected ? 1.5 : 1,
                          ),
                          boxShadow: isSelected
                              ? [
                                  BoxShadow(
                                    color: AppColors.primaryTurquoise.withOpacity(0.12),
                                    blurRadius: 20,
                                  ),
                                ]
                              : null,
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 52,
                              height: 52,
                              decoration: BoxDecoration(
                                color: isSelected
                                    ? AppColors.primaryTurquoise
                                    : const Color(0xFF0F1523),
                                borderRadius: BorderRadius.circular(16),
                              ),
                              child: Center(
                                child: Text(
                                  '$days',
                                  style: TextStyle(
                                    color: isSelected
                                        ? const Color(0xFF0B0F19)
                                        : AppColors.textWhite,
                                    fontSize: 18,
                                    fontWeight: FontWeight.w900,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Text(
                                        item['title'] as String,
                                        style: const TextStyle(
                                          color: AppColors.textWhite,
                                          fontSize: 15,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                        decoration: BoxDecoration(
                                          color: isSelected
                                              ? AppColors.primaryTurquoiseGlow
                                              : const Color(0xFF1C273C),
                                          borderRadius: BorderRadius.circular(8),
                                        ),
                                        child: Text(
                                          item['badge'] as String,
                                          style: TextStyle(
                                            color: isSelected
                                                ? AppColors.primaryTurquoise
                                                : AppColors.textMuted,
                                            fontSize: 10,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    item['sub'] as String,
                                    style: const TextStyle(
                                      color: AppColors.textSubtle,
                                      fontSize: 11,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            if (isSelected)
                              const Icon(
                                Icons.check_circle_rounded,
                                color: AppColors.primaryTurquoise,
                                size: 24,
                              ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),

              SizedBox(
                height: 50,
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
                    ref.read(onboardingStepProvider.notifier).state = OnboardingStep.dailyTime;
                    try {
                      context.push('/daily-time');
                    } catch (_) {
                      context.go('/daily-time');
                    }
                  },
                  child: const Text(
                    'التالي: وقت الدراسة اليومي',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w900,
                    ),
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
