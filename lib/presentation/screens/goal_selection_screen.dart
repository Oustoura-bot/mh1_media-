import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/theme/app_theme.dart';
import '../../core/enums/learning_goal_type.dart';
import '../providers/navigation_provider.dart';
import '../providers/onboarding_provider.dart';

/// شاشة اختيار هدف التعلم: سفر، وظيفة، دراسة، محادثة، أفلام، كتب، هجرة، أو مخصص
class GoalSelectionScreen extends ConsumerStatefulWidget {
  const GoalSelectionScreen({super.key});

  @override
  ConsumerState<GoalSelectionScreen> createState() => _GoalSelectionScreenState();
}

class _GoalSelectionScreenState extends ConsumerState<GoalSelectionScreen> {
  final TextEditingController _customGoalController = TextEditingController();

  @override
  void dispose() {
    _customGoalController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final onboarding = ref.watch(onboardingProvider);
    final notifier = ref.read(onboardingProvider.notifier);

    final goals = [
      {'type': LearningGoalType.travel, 'title': 'السفر والسياحة', 'icon': Icons.flight_takeoff_rounded},
      {'type': LearningGoalType.job, 'title': 'العمل والوظيفة', 'icon': Icons.work_outline_rounded},
      {'type': LearningGoalType.study, 'title': 'الدراسة والجامعة', 'icon': Icons.school_outlined},
      {'type': LearningGoalType.conversation, 'title': 'المحادثة والطلاقة اليومية', 'icon': Icons.forum_outlined},
      {'type': LearningGoalType.movies, 'title': 'فهم الأفلام والمحتوى المرئي', 'icon': Icons.movie_outlined},
      {'type': LearningGoalType.books, 'title': 'قراءة الكتب والمقالات', 'icon': Icons.menu_book_rounded},
      {'type': LearningGoalType.immigration, 'title': 'الهجرة والاستقرار بالخارج', 'icon': Icons.public_rounded},
      {'type': LearningGoalType.custom, 'title': 'هدف مخصص...', 'icon': Icons.edit_note_rounded},
    ];

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: BeOutSubPageAppBar(
        title: const Text('هدفك من التعلم'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_forward_ios_rounded, color: AppColors.textWhite, size: 20),
          onPressed: () {
            ref.read(onboardingStepProvider.notifier).state = OnboardingStep.dailyTime;
            if (context.canPop()) {
              context.pop();
            } else {
              context.go('/daily-time');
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
                'ما هو دافعك الأساسي لتعلم الإنجليزية؟',
                style: TextStyle(
                  color: AppColors.textWhite,
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 6),
              const Text(
                'سنركز على العبارات والتمارين التي تخدم هدفك بشكل مباشر.',
                style: TextStyle(
                  color: AppColors.textMuted,
                  fontSize: 12,
                ),
              ),
              const SizedBox(height: 20),

              Expanded(
                child: ListView.separated(
                  itemCount: goals.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 10),
                  itemBuilder: (context, index) {
                    final item = goals[index];
                    final type = item['type'] as LearningGoalType;
                    final isSelected = onboarding.selectedGoal == type;

                    return Column(
                      children: [
                        GestureDetector(
                          onTap: () => notifier.setGoal(type),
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
                                  width: 40,
                                  height: 40,
                                  decoration: BoxDecoration(
                                    color: isSelected
                                        ? AppColors.primaryTurquoise
                                        : const Color(0xFF0F1523),
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Icon(
                                    item['icon'] as IconData,
                                    color: isSelected
                                        ? const Color(0xFF0B0F19)
                                        : AppColors.primaryTurquoise,
                                    size: 20,
                                  ),
                                ),
                                const SizedBox(width: 14),
                                Expanded(
                                  child: Text(
                                    item['title'] as String,
                                    style: const TextStyle(
                                      color: AppColors.textWhite,
                                      fontSize: 14,
                                      fontWeight: FontWeight.bold,
                                    ),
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
                        ),
                        if (isSelected && type == LearningGoalType.custom) ...[
                          const SizedBox(height: 8),
                          TextField(
                            controller: _customGoalController,
                            style: const TextStyle(color: AppColors.textWhite, fontSize: 13),
                            onChanged: (text) => notifier.setGoal(type, customText: text),
                            decoration: InputDecoration(
                              hintText: 'اكتب هدفك الخاص هنا (مثال: اجتياز مقابلة عمل قادمة)...',
                              hintStyle: const TextStyle(color: AppColors.textSubtle, fontSize: 12),
                              filled: true,
                              fillColor: AppColors.surface,
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(14),
                                borderSide: const BorderSide(color: AppColors.borderTurquoise),
                              ),
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(14),
                                borderSide: const BorderSide(color: AppColors.border),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(14),
                                borderSide: const BorderSide(color: AppColors.primaryTurquoise),
                              ),
                            ),
                          ),
                        ],
                      ],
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
                    if (onboarding.selectedGoal == LearningGoalType.custom &&
                        onboarding.customGoalText.trim().isEmpty) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('يرجى كتابة هدفك المخصص في الحقل المخصص أولاً.'),
                          backgroundColor: Color(0xFF1B1E2E),
                        ),
                      );
                      return;
                    }
                    ref.read(onboardingStepProvider.notifier).state = OnboardingStep.hobbies;
                    try {
                      context.push('/hobbies');
                    } catch (_) {
                      context.go('/hobbies');
                    }
                  },
                  child: const Text(
                    'التالي: اختيار الهوايات والاهتمامات',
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
