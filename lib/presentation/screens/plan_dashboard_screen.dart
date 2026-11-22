import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/theme/app_theme.dart';
import '../providers/onboarding_provider.dart';

/// Home احترافية: ترحيب، درس اليوم، إجراءات سريعة، وخطة واضحة.
class PlanDashboardScreen extends ConsumerWidget {
  const PlanDashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final plan = ref.watch(onboardingProvider);
    final hobby = plan.activeHobbyContent;
    final prediction = plan.prediction;

    return Directionality(
      textDirection: TextDirection.rtl,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
        children: [
          Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            Column(crossAxisAlignment: CrossAxisAlignment.start, children: [const Text('صباح الخير، متعلم', style: AppTypography.title), const SizedBox(height: 3), Text('جاهز لخطوة جديدة في الإنجليزية؟', style: AppTypography.caption)]),
            Container(width: 44, height: 44, decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(15)), child: const Icon(Icons.person_outline_rounded, color: AppColors.primary)),
          ]),
          const SizedBox(height: 18),
          _hero(context, plan, hobby),
          const SizedBox(height: 22),
          _sectionTitle('درس اليوم', 'Today’s lesson'),
          const SizedBox(height: 9),
          _lessonCard(context, plan, hobby),
          const SizedBox(height: 22),
          _sectionTitle('اختصارات التعلم', 'Quick practice'),
          const SizedBox(height: 9),
          Row(children: [_quickAction(context, Icons.menu_book_rounded, 'المفردات', '/lesson'), _quickAction(context, Icons.headphones_rounded, 'الاستماع', '/listening'), _quickAction(context, Icons.style_rounded, 'المراجعة', '/spaced-repetition'), _quickAction(context, Icons.insights_rounded, 'التقدم', '/stats')]),
          const SizedBox(height: 22),
          _sectionTitle('مسار مستواك', 'Your CEFR path'),
          const SizedBox(height: 9),
          _levelCard(prediction),
          const SizedBox(height: 22),
          _sectionTitle('خطة اليوم', 'Today’s plan'),
          const SizedBox(height: 9),
          _agenda(),
        ],
      ),
    );
  }

  Widget _hero(BuildContext context, OnboardingState plan, dynamic hobby) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(borderRadius: BorderRadius.circular(25), gradient: const LinearGradient(colors: [Color(0xFF203B3D), Color(0xFF1B1E2E)], begin: Alignment.topRight, end: Alignment.bottomLeft), border: Border.all(color: AppColors.primary.withOpacity(.35))),
      child: Stack(children: [
        Positioned(left: -16, bottom: -35, child: Icon(Icons.auto_stories_rounded, size: 160, color: AppColors.primary.withOpacity(.08))),
        Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [_pill(Icons.calendar_today_rounded, 'الخطة ${plan.selectedDays} يوماً'), _pill(hobby.hobbyIcon, hobby.hobbyTitleAr)]),
          const SizedBox(height: 30),
          const Text('خطوة صغيرة كل يوم\nتصنع فرقاً كبيراً', style: TextStyle(color: AppColors.textPrimary, fontSize: 24, fontWeight: FontWeight.w900, height: 1.18)),
          const SizedBox(height: 7),
          const Text('Small steps. Real progress.', style: TextStyle(color: AppColors.textSecondary, fontSize: 12, fontFamily: AppTypography.fontLatin)),
          const SizedBox(height: 18),
          Row(children: [Expanded(child: Text('لم تبدأ جلسة اليوم بعد', style: AppTypography.caption)), const Text('جاهز للبدء', style: TextStyle(color: AppColors.primary, fontWeight: FontWeight.bold, fontSize: 11))]),
          const SizedBox(height: 7),
          ClipRRect(borderRadius: BorderRadius.circular(5), child: const LinearProgressIndicator(value: 0, minHeight: 6, backgroundColor: AppColors.background, valueColor: AlwaysStoppedAnimation(AppColors.primary))),
          const SizedBox(height: 14),
          SizedBox(height: 45, child: ElevatedButton.icon(onPressed: () => context.push('/lesson'), icon: const Icon(Icons.play_arrow_rounded), label: const Text('ابدأ جلسة اليوم'))),
        ]),
      ]),
    );
  }

  Widget _pill(IconData icon, String text) => Container(padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 6), decoration: BoxDecoration(color: AppColors.primary.withOpacity(.13), borderRadius: BorderRadius.circular(10)), child: Row(mainAxisSize: MainAxisSize.min, children: [Icon(icon, color: AppColors.primary, size: 13), const SizedBox(width: 5), Text(text, style: const TextStyle(color: AppColors.primary, fontSize: 10, fontWeight: FontWeight.bold))]));

  Widget _lessonCard(BuildContext context, OnboardingState plan, dynamic hobby) {
    return InkWell(onTap: () => context.push('/lesson'), borderRadius: BorderRadius.circular(20), child: Container(padding: const EdgeInsets.all(15), decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(20)), child: Row(children: [Container(width: 62, height: 62, decoration: BoxDecoration(color: AppColors.primary.withOpacity(.13), borderRadius: BorderRadius.circular(17)), child: Icon(hobby.hobbyIcon, color: AppColors.primary, size: 30)), const SizedBox(width: 12), Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(hobby.unitTitleAr, maxLines: 1, overflow: TextOverflow.ellipsis, style: AppTypography.subtitle), const SizedBox(height: 4), Text(hobby.unitTitleEn, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: AppColors.textSecondary, fontSize: 11, fontFamily: AppTypography.fontLatin)), const SizedBox(height: 7), Text('${plan.selectedDailyMinutes} دقيقة  •  مفردات وعبارات وحوار', style: const TextStyle(color: AppColors.textSecondary, fontSize: 10))])), const Icon(Icons.arrow_back_ios_rounded, color: AppColors.primary, size: 17)])));
  }

  Widget _quickAction(
    BuildContext context,
    IconData icon,
    String label,
    String route,
  ) {
    return Expanded(
      child: InkWell(
        onTap: () => context.push(route),
        borderRadius: BorderRadius.circular(16),
        child: Container(
          margin: const EdgeInsets.symmetric(horizontal: 3),
          padding: const EdgeInsets.symmetric(vertical: 13, horizontal: 3),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Column(
            children: [
              Icon(icon, color: AppColors.primary, size: 22),
              const SizedBox(height: 7),
              Text(
                label,
                style: const TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _levelCard(dynamic prediction) => Container(padding: const EdgeInsets.all(14), decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(19)), child: Row(children: [_level('المستوى الحالي', prediction.conservativeLevel.code), const Icon(Icons.trending_up_rounded, color: AppColors.primary), _level('الهدف', prediction.targetLevel.code, active: true)]));

  Widget _level(String label, String value, {bool active = false}) => Expanded(child: Column(children: [Text(label, style: const TextStyle(color: AppColors.textSecondary, fontSize: 10)), const SizedBox(height: 5), Text(value, style: TextStyle(color: active ? AppColors.primary : AppColors.textPrimary, fontSize: 24, fontWeight: FontWeight.w900))]));

  Widget _agenda() => Container(padding: const EdgeInsets.all(14), decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(19)), child: Column(children: [_agendaRow(Icons.translate_rounded, 'مفردات جديدة', '8 كلمات', true), _agendaRow(Icons.headphones_rounded, 'استماع قصير', '5 دقائق', false), _agendaRow(Icons.check_circle_outline_rounded, 'اختبار الإتقان', 'بعد الدرس', false)]));

  Widget _agendaRow(IconData icon, String title, String meta, bool active) => Padding(padding: const EdgeInsets.symmetric(vertical: 7), child: Row(children: [Icon(icon, color: active ? AppColors.primary : AppColors.textSecondary, size: 21), const SizedBox(width: 11), Expanded(child: Text(title, style: const TextStyle(color: AppColors.textPrimary, fontSize: 12, fontWeight: FontWeight.bold))), Text(meta, style: const TextStyle(color: AppColors.textSecondary, fontSize: 10)), const SizedBox(width: 8), Icon(active ? Icons.radio_button_checked_rounded : Icons.radio_button_unchecked_rounded, color: active ? AppColors.primary : AppColors.textSecondary, size: 18)]));

  Widget _sectionTitle(String ar, String en) => Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(ar, style: AppTypography.subtitle), Text(en, style: const TextStyle(color: AppColors.textSecondary, fontSize: 10, fontFamily: AppTypography.fontLatin))]), const Icon(Icons.arrow_back_ios_rounded, color: AppColors.primary, size: 14)]);
}
