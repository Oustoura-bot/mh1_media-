import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/theme/app_theme.dart';
import '../providers/onboarding_provider.dart';

/// شاشة لوحة الخطة اليومية (Plan Dashboard)
class PlanDashboardScreen extends ConsumerWidget {
  const PlanDashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final onboarding = ref.watch(onboardingProvider);
    final prediction = onboarding.prediction;
    final hobbyContent = onboarding.activeHobbyContent;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // بطاقة اليوم الحالي والهدف
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: AppColors.border),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                      decoration: BoxDecoration(
                        color: AppColors.primaryTurquoiseGlow,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: AppColors.borderTurquoise),
                      ),
                      child: Text(
                        'اليوم 1 من أصل ${onboarding.selectedDays} يوماً',
                        style: const TextStyle(
                          color: AppColors.primaryTurquoise,
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    Row(
                      children: [
                        Icon(hobbyContent.hobbyIcon, color: AppColors.primaryTurquoise, size: 16),
                        const SizedBox(width: 4),
                        Text(
                          hobbyContent.hobbyTitleAr,
                          style: const TextStyle(
                            color: AppColors.textWhite,
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Text(
                  hobbyContent.unitTitleAr,
                  style: const TextStyle(
                    color: AppColors.textWhite,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  hobbyContent.unitTitleEn,
                  style: const TextStyle(
                    color: AppColors.textMuted,
                    fontSize: 13,
                    fontFamily: 'Roboto',
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  hobbyContent.summaryAr,
                  style: const TextStyle(
                    color: AppColors.textSubtle,
                    fontSize: 11,
                  ),
                ),
                const SizedBox(height: 16),

                // شريط إنجاز اليوم
                Row(
                  children: [
                    Expanded(
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: const LinearProgressIndicator(
                          value: 0.25,
                          minHeight: 8,
                          backgroundColor: Color(0xFF0F1523),
                          valueColor: AlwaysStoppedAnimation<Color>(AppColors.primaryTurquoise),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    const Text(
                      '25%',
                      style: TextStyle(
                        color: AppColors.primaryTurquoise,
                        fontWeight: FontWeight.bold,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          const SizedBox(height: 20),

          // بطاقة التوقع الثلاثي لمستوى CEFR (المحافظ، الالتزام العالي، والمستهدف)
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: AppColors.border),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Row(
                  children: [
                    Icon(Icons.insights_rounded, color: AppColors.primaryTurquoise, size: 20),
                    SizedBox(width: 8),
                    Text(
                      'توقع المستوى في نهاية الخطة (إرشادي)',
                      style: TextStyle(
                        color: AppColors.textWhite,
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    // المحافظ
                    Expanded(
                      child: _buildPredictionBox(
                        title: 'المتوقع المحافظ',
                        level: prediction.conservativeLevel.code,
                        subtitle: prediction.conservativeLevel.titleAr,
                        color: AppColors.accentAmber,
                      ),
                    ),
                    const SizedBox(width: 8),
                    // الالتزام العالي
                    Expanded(
                      child: _buildPredictionBox(
                        title: 'التزام عالي',
                        level: prediction.optimisticLevel.code,
                        subtitle: prediction.optimisticLevel.titleAr,
                        color: AppColors.primaryTurquoise,
                        isHighlighted: true,
                      ),
                    ),
                    const SizedBox(width: 8),
                    // المستهدف
                    Expanded(
                      child: _buildPredictionBox(
                        title: 'المستهدف',
                        level: prediction.targetLevel.code,
                        subtitle: prediction.targetLevel.titleAr,
                        color: AppColors.accentBlue,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Text(
                  prediction.gentleExplanationAr,
                  style: const TextStyle(
                    color: AppColors.textMuted,
                    fontSize: 11,
                    height: 1.5,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 20),

          // بطاقة البدء في الدرس الحالي
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF142436), Color(0xFF101C2B)],
                begin: Alignment.topRight,
                end: Alignment.bottomLeft,
              ),
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: AppColors.borderTurquoise),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'محتوى درس اليوم',
                      style: TextStyle(
                        color: AppColors.primaryTurquoise,
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Icon(Icons.volume_up_rounded, color: AppColors.primaryTurquoise, size: 20),
                  ],
                ),
                const SizedBox(height: 10),
                const Text(
                  '8 كلمات • 5 عبارات • حوار واقعي من 6 أسطر',
                  style: TextStyle(
                    color: AppColors.textWhite,
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                const Text(
                  'مع مراجعة سريعة لنظام التكرار المتباعد بدون استهلاك للإنترنت',
                  style: TextStyle(
                    color: AppColors.textMuted,
                    fontSize: 12,
                  ),
                ),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primaryTurquoise,
                      foregroundColor: const Color(0xFF0B0F19),
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    onPressed: () {
                      context.push('/lesson');
                    },
                    child: const Text(
                      'ابدأ درس اليوم (15 دقيقة)',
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
        ],
      ),
    );
  }

  Widget _buildPredictionBox({
    required String title,
    required String level,
    required String subtitle,
    required Color color,
    bool isHighlighted = false,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
      decoration: BoxDecoration(
        color: isHighlighted ? const Color(0xFF132230) : const Color(0xFF0F1523),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isHighlighted ? AppColors.borderTurquoise : AppColors.border,
        ),
      ),
      child: Column(
        children: [
          Text(
            title,
            style: const TextStyle(
              color: AppColors.textMuted,
              fontSize: 10,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            level,
            style: TextStyle(
              color: color,
              fontSize: 20,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            subtitle,
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: AppColors.textSubtle,
              fontSize: 9,
            ),
          ),
        ],
      ),
    );
  }
}
