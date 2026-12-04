import 'package:flutter/material.dart';
import '../../data/repositories/user_session_repository.dart';
import '../../core/services/local_session_service.dart';
import '../../core/enums/cefr_level.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/theme/app_theme.dart';
import '../providers/navigation_provider.dart';
import '../providers/onboarding_provider.dart';

import '../../core/services/curriculum_service.dart';

/// شاشة اختيار الهوايات: السفر، كرة القدم، التكنولوجيا، الطبخ، السينما، الألعاب، الأعمال، اللياقة، مع كتابة هواية مخصصة
class HobbiesSelectionScreen extends ConsumerStatefulWidget {
  const HobbiesSelectionScreen({super.key});

  @override
  ConsumerState<HobbiesSelectionScreen> createState() => _HobbiesSelectionScreenState();
}

class _HobbiesSelectionScreenState extends ConsumerState<HobbiesSelectionScreen> {
  final TextEditingController _customHobbyController = TextEditingController();

  @override
  void dispose() {
    _customHobbyController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final onboarding = ref.watch(onboardingProvider);
    final notifier = ref.read(onboardingProvider.notifier);

    final hobbies = CurriculumService.allAvailableHobbies;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('هواياتك المفضلة'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_forward_ios_rounded, color: AppColors.textWhite, size: 20),
          onPressed: () {
            ref.read(onboardingStepProvider.notifier).state = OnboardingStep.goal;
            if (context.canPop()) {
              context.pop();
            } else {
              context.go('/goal');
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
                'ما الذي تحب التحدث عنه؟',
                style: TextStyle(
                  color: AppColors.textWhite,
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 6),
              const Text(
                'سنبني أمثلة الدروس وحوارات المعلم الذكي والقصص في سياق ما تهتم به.',
                style: TextStyle(
                  color: AppColors.textMuted,
                  fontSize: 12,
                ),
              ),
              const SizedBox(height: 20),

              Expanded(
                child: ListView(
                  children: [
                    ...hobbies.map((h) {
                      final key = h['key'] as String;
                      final isSelected = onboarding.selectedHobbies.contains(key);

                      return Padding(
                        padding: const EdgeInsets.only(bottom: 12.0),
                        child: GestureDetector(
                          onTap: () => notifier.toggleHobby(key),
                          child: Container(
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: isSelected ? const Color(0xFF142436) : AppColors.surface,
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(
                                color: isSelected ? AppColors.primaryTurquoise : AppColors.border,
                                width: isSelected ? 1.5 : 1,
                              ),
                            ),
                            child: Row(
                              children: [
                                Container(
                                  width: 48,
                                  height: 48,
                                  decoration: BoxDecoration(
                                    color: isSelected
                                        ? AppColors.primaryTurquoise
                                        : const Color(0xFF0F1523),
                                    borderRadius: BorderRadius.circular(14),
                                  ),
                                  child: Icon(
                                    h['icon'] as IconData,
                                    color: isSelected
                                        ? const Color(0xFF0B0F19)
                                        : AppColors.primaryTurquoise,
                                    size: 24,
                                  ),
                                ),
                                const SizedBox(width: 14),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        h['title'] as String,
                                        style: const TextStyle(
                                          color: AppColors.textWhite,
                                          fontSize: 15,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        h['sub'] as String,
                                        style: const TextStyle(
                                          color: AppColors.textSubtle,
                                          fontSize: 11,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                Checkbox(
                                  value: isSelected,
                                  activeColor: AppColors.primaryTurquoise,
                                  checkColor: const Color(0xFF0B0F19),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  onChanged: (_) => notifier.toggleHobby(key),
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    }),

                    const SizedBox(height: 8),
                    // كتابة هواية مخصصة
                    const Text(
                      'أو أضف هواية مخصصة إضافية:',
                      style: TextStyle(
                        color: AppColors.textWhite,
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    TextField(
                      controller: _customHobbyController,
                      style: const TextStyle(color: AppColors.textWhite, fontSize: 13),
                      onChanged: (text) => notifier.setCustomHobby(text),
                      decoration: InputDecoration(
                        hintText: 'مثال: الطبخ، الفلك، ريادة الأعمال...',
                        hintStyle: const TextStyle(color: AppColors.textSubtle, fontSize: 12),
                        filled: true,
                        fillColor: AppColors.surface,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(16),
                          borderSide: const BorderSide(color: AppColors.border),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(16),
                          borderSide: const BorderSide(color: AppColors.primaryTurquoise),
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              Column(
                children: [
                  SizedBox(
                    width: double.infinity,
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
                        ref.read(onboardingStepProvider.notifier).state = OnboardingStep.placementTestIntro;
                        try {
                          context.push('/placement-test');
                        } catch (_) {
                          context.go('/placement-test');
                        }
                      },
                      child: const Text(
                        'بدء الاختبار التكيفي الذكي (12 سؤالاً من بنك 30)',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  TextButton(
                    onPressed: () async {
                      ref.read(onboardingStepProvider.notifier).state = OnboardingStep.mainApp;
                      // احفظ التخطي كإكمال (Pre-A1) حتى لا يُعاد الاختبار والأسئلة عند كل تشغيل
                      try {
                        await UserSessionRepository().recordPlacementCompletion(
                          finalLevel: CefrLevel.preA1,
                          skillScores: const [],
                          scorePercentage: 0,
                        );
                        await LocalSessionService().markPlacementCompleted(CefrLevel.preA1);
                        ref.read(onboardingProvider.notifier).setCurrentLevel(CefrLevel.preA1);
                      } catch (_) {}
                      if (!context.mounted) return;
                      context.go('/home');
                    },
                    child: const Text(
                      'تخطي الاختبار والبدء بالخطة فوراً (مستوى Pre-A1)',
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
}
