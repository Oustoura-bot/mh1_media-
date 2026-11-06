import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/theme/app_theme.dart';
import '../providers/onboarding_provider.dart';

/// الصفحة الرئيسية بأسلوب BeOut: واجهة محتوى داكنة، أقسام واضحة، وبطاقات قابلة للتمرير.
class PlanDashboardScreen extends ConsumerWidget {
  const PlanDashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final onboarding = ref.watch(onboardingProvider);
    final prediction = onboarding.prediction;
    final hobby = onboarding.activeHobbyContent;

    return Directionality(
      textDirection: TextDirection.rtl,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(12, 8, 12, 20),
        children: [
          _buildHero(onboarding, hobby),
          const SizedBox(height: 14),
          _buildSectionHeader('متابعة التعلم', 'Continue learning'),
          const SizedBox(height: 8),
          _buildContinueCard(context, onboarding, hobby),
          const SizedBox(height: 18),
          _buildSectionHeader('اختر مسارك', 'Explore your learning path'),
          const SizedBox(height: 8),
          _buildCategoryRail(context),
          const SizedBox(height: 18),
          _buildSectionHeader('مستواي المتوقع', 'Your CEFR outlook'),
          const SizedBox(height: 8),
          _buildPredictionCard(prediction),
          const SizedBox(height: 18),
          _buildSectionHeader('إحصائيات اليوم', 'Today at a glance'),
          const SizedBox(height: 8),
          _buildStatsRail(onboarding),
        ],
      ),
    );
  }

  Widget _buildHero(OnboardingState onboarding, dynamic hobby) {
    return Container(
      height: 176,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.border),
        gradient: const LinearGradient(
          colors: [Color(0xFF1B1E2E), Color(0xFF202A38)],
          begin: Alignment.topRight,
          end: Alignment.bottomLeft,
        ),
      ),
      child: Stack(
        children: [
          Positioned(
            left: -12,
            bottom: -28,
            child: Icon(Icons.auto_stories_rounded, size: 150, color: AppColors.primary.withOpacity(.07)),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _badge('DAY 01 / ${onboarding.selectedDays}', Icons.calendar_today_rounded),
                  _badge(hobby.hobbyTitleAr, hobby.hobbyIcon),
                ],
              ),
              const Spacer(),
              const Text('رحلتك الإنجليزية تبدأ اليوم', style: AppTypography.title),
              const SizedBox(height: 3),
              const Text('Your English journey starts here', style: TextStyle(color: AppColors.textSecondary, fontSize: 12, fontFamily: AppTypography.fontLatin)),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(child: ClipRRect(borderRadius: BorderRadius.circular(5), child: const LinearProgressIndicator(value: .25, minHeight: 6, backgroundColor: AppColors.background, valueColor: AlwaysStoppedAnimation(AppColors.primary)))),
                  const SizedBox(width: 10),
                  const Text('25%', style: TextStyle(color: AppColors.primary, fontWeight: FontWeight.bold)),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _badge(String text, IconData icon) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 6),
      decoration: BoxDecoration(color: AppColors.primary.withOpacity(.12), borderRadius: BorderRadius.circular(10)),
      child: Row(mainAxisSize: MainAxisSize.min, children: [Icon(icon, size: 13, color: AppColors.primary), const SizedBox(width: 5), Text(text, style: const TextStyle(color: AppColors.primary, fontSize: 10, fontWeight: FontWeight.bold))]),
    );
  }

  Widget _buildContinueCard(BuildContext context, OnboardingState onboarding, dynamic hobby) {
    return InkWell(
      onTap: () => context.push('/lesson'),
      borderRadius: BorderRadius.circular(18),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(18), border: Border.all(color: AppColors.primary.withOpacity(.55))),
        child: Row(
          children: [
            Container(width: 70, height: 70, decoration: BoxDecoration(color: AppColors.primary.withOpacity(.14), borderRadius: BorderRadius.circular(16)), child: Icon(hobby.hobbyIcon, size: 34, color: AppColors.primary)),
            const SizedBox(width: 12),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [const Text('درس اليوم', style: TextStyle(color: AppColors.primary, fontSize: 11, fontWeight: FontWeight.bold)), const SizedBox(height: 5), Text(hobby.unitTitleAr, maxLines: 1, overflow: TextOverflow.ellipsis, style: AppTypography.subtitle), const SizedBox(height: 3), Text(hobby.unitTitleEn, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: AppColors.textSecondary, fontSize: 11, fontFamily: AppTypography.fontLatin)), const SizedBox(height: 7), Text('${onboarding.selectedDailyMinutes} دقيقة  •  8 كلمات  •  حوار', style: const TextStyle(color: AppColors.textSecondary, fontSize: 10))])),
            const SizedBox(width: 8),
            Container(width: 42, height: 42, decoration: BoxDecoration(color: AppColors.primary, borderRadius: BorderRadius.circular(14)), child: const Icon(Icons.play_arrow_rounded, color: AppColors.background, size: 27)),
          ],
        ),
      ),
    );
  }

  Widget _buildCategoryRail(BuildContext context) {
    final categories = <Map<String, dynamic>>[
      {'ar': 'المفردات', 'en': 'Vocabulary', 'icon': Icons.translate_rounded},
      {'ar': 'الاستماع', 'en': 'Listening', 'icon': Icons.headphones_rounded},
      {'ar': 'المحادثة', 'en': 'Speaking', 'icon': Icons.mic_rounded},
      {'ar': 'القواعد', 'en': 'Grammar', 'icon': Icons.edit_note_rounded},
    ];
    return SizedBox(
      height: 108,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: categories.length,
        separatorBuilder: (_, __) => const SizedBox(width: 9),
        itemBuilder: (context, index) {
          final item = categories[index];
          return InkWell(
            onTap: () => ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('${item['ar']} متاح ضمن مسارك دون إنترنت'))),
            borderRadius: BorderRadius.circular(16),
            child: Container(
              width: 112,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(16), border: Border.all(color: AppColors.border)),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [Container(width: 34, height: 34, decoration: BoxDecoration(color: AppColors.primary.withOpacity(.13), borderRadius: BorderRadius.circular(10)), child: Icon(item['icon'] as IconData, color: AppColors.primary, size: 19)), Text(item['ar'] as String, style: const TextStyle(color: AppColors.textPrimary, fontSize: 12, fontWeight: FontWeight.bold)), Text(item['en'] as String, style: const TextStyle(color: AppColors.textSecondary, fontSize: 9, fontFamily: AppTypography.fontLatin))]),
            ),
          );
        },
      ),
    );
  }

  Widget _buildPredictionCard(dynamic prediction) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(18), border: Border.all(color: AppColors.border)),
      child: Row(children: [_levelBox('المحافظ', prediction.conservativeLevel.code), _levelBox('التزام عالٍ', prediction.optimisticLevel.code, active: true), _levelBox('المستهدف', prediction.targetLevel.code)]),
    );
  }

  Widget _levelBox(String label, String level, {bool active = false}) {
    return Expanded(child: Container(margin: const EdgeInsets.symmetric(horizontal: 3), padding: const EdgeInsets.symmetric(vertical: 10), decoration: BoxDecoration(color: active ? AppColors.primary.withOpacity(.12) : AppColors.background, borderRadius: BorderRadius.circular(13), border: Border.all(color: active ? AppColors.primary : AppColors.border)), child: Column(children: [Text(label, style: const TextStyle(color: AppColors.textSecondary, fontSize: 9)), const SizedBox(height: 4), Text(level, style: TextStyle(color: active ? AppColors.primary : AppColors.textPrimary, fontSize: 20, fontWeight: FontWeight.w900))])));
  }

  Widget _buildStatsRail(OnboardingState onboarding) {
    return Row(children: [_statCard(Icons.timer_outlined, '${onboarding.selectedDailyMinutes}', 'دقيقة اليوم'), _statCard(Icons.local_fire_department_outlined, '1', 'أيام متتالية'), _statCard(Icons.stars_rounded, '0', 'نقاط الخبرة')]);
  }

  Widget _statCard(IconData icon, String value, String label) {
    return Expanded(child: Container(margin: const EdgeInsets.symmetric(horizontal: 3), padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 5), decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(15)), child: Column(children: [Icon(icon, color: AppColors.primary, size: 21), const SizedBox(height: 5), Text(value, style: const TextStyle(color: AppColors.textPrimary, fontSize: 17, fontWeight: FontWeight.w900)), Text(label, textAlign: TextAlign.center, style: const TextStyle(color: AppColors.textSecondary, fontSize: 9))])));
  }

  Widget _buildSectionHeader(String arabic, String english) {
    return Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(arabic, style: AppTypography.subtitle), Text(english, style: const TextStyle(color: AppColors.textSecondary, fontSize: 10, fontFamily: AppTypography.fontLatin))]), const Icon(Icons.arrow_back_ios_rounded, color: AppColors.primary, size: 15)]);
  }
}
