import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/theme/app_theme.dart';
import '../providers/navigation_provider.dart';
import '../providers/onboarding_provider.dart';

/// شاشة اختيار وقت الدراسة اليومي: 5، 10، 15، 20، 30، 45، 60 دقيقة
class DailyTimeSelectionScreen extends ConsumerWidget {
  const DailyTimeSelectionScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final onboarding = ref.watch(onboardingProvider);
    final notifier = ref.read(onboardingProvider.notifier);

    final minutesOptions = [
      {'minutes': 5, 'desc': 'جلسة سريعة للتركيز على المراجعة والاستماع'},
      {'minutes': 10, 'desc': 'وقت مناسب لبناء العادة دون ضغط'},
      {'minutes': 15, 'desc': 'الوتيرة الذهبية الموصى بها يومياً'},
      {'minutes': 20, 'desc': 'تقدم أسرع مع استيعاب أعمق'},
      {'minutes': 30, 'desc': 'نصف ساعة شاملة لجميع المهارات'},
      {'minutes': 45, 'desc': 'ممارسة مكثفة مع تدريب محادثة واستماع'},
      {'minutes': 60, 'desc': 'ساعة يومية كاملة لانطلاقة قصوى'},
    ];

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: BeOutSubPageAppBar(
        title: const Text('الوقت اليومي المتاح'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_forward_ios_rounded, color: AppColors.textWhite, size: 20),
          onPressed: () {
            ref.read(onboardingStepProvider.notifier).state = OnboardingStep.duration;
            if (context.canPop()) {
              context.pop();
            } else {
              context.go('/duration');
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
                'كم دقيقة يمكنك تخصيصها يومياً؟',
                style: TextStyle(
                  color: AppColors.textWhite,
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 6),
              const Text(
                'الالتزام بوقت قليل يومياً أفضل بكثير من دراسة ساعات متقطعة كل أسبوع.',
                style: TextStyle(
                  color: AppColors.textMuted,
                  fontSize: 12,
                  height: 1.5,
                ),
              ),
              const SizedBox(height: 20),

              Expanded(
                child: ListView.separated(
                  itemCount: minutesOptions.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 10),
                  itemBuilder: (context, index) {
                    final item = minutesOptions[index];
                    final mins = item['minutes'] as int;
                    final isSelected = onboarding.selectedDailyMinutes == mins;

                    return GestureDetector(
                      onTap: () => notifier.setDailyMinutes(mins),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                        decoration: BoxDecoration(
                          color: isSelected ? const Color(0xFF142436) : AppColors.surface,
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(
                            color: isSelected ? AppColors.primaryTurquoise : AppColors.border,
                            width: isSelected ? 1.5 : 1,
                          ),
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 44,
                              height: 44,
                              decoration: BoxDecoration(
                                color: isSelected
                                    ? AppColors.primaryTurquoise
                                    : const Color(0xFF0F1523),
                                borderRadius: BorderRadius.circular(14),
                              ),
                              child: Center(
                                child: Text(
                                  '$mins',
                                  style: TextStyle(
                                    color: isSelected
                                        ? const Color(0xFF0B0F19)
                                        : AppColors.textWhite,
                                    fontSize: 16,
                                    fontWeight: FontWeight.w900,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    '$mins دقيقة يومياً',
                                    style: const TextStyle(
                                      color: AppColors.textWhite,
                                      fontSize: 14,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    item['desc'] as String,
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
                                size: 22,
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
                    ref.read(onboardingStepProvider.notifier).state = OnboardingStep.goal;
                    try {
                      context.push('/goal');
                    } catch (_) {
                      context.go('/goal');
                    }
                  },
                  child: const Text(
                    'التالي: اختيار هدف التعلم',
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
