import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/services/lesson_lookup.dart';
import '../../core/theme/app_theme.dart';
import '../../data/datasources/local/content/comprehensive_curriculum_data.dart';
import '../providers/selected_lesson_provider.dart';
import '../widgets/custom_top_bar.dart';

/// شاشة «تدريب زايد»: دروس اختيارية برا خطة 60 يوم.
///
/// هاد الدروس ما كيدخلوش فمسار الأيام ولا فعدد دروس الخطة؛ غير تدريب إضافي
/// بنفس شاشة الدرس ونفس الاختبار.
class ExtraPracticeScreen extends ConsumerWidget {
  const ExtraPracticeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final lessons = LessonLookup.extraLessons;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: CustomTopBar(
        onMenuPressed: () {
          if (Navigator.of(context).canPop()) {
            Navigator.of(context).pop();
          } else {
            context.go('/home');
          }
        },
        onRefreshPressed: () {},
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
          children: [
            const Text(
              'تدريب زايد',
              style: TextStyle(
                color: AppColors.textPrimary,
                fontSize: 21,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 6),
            const Text(
              'دروس اختيارية برا خطة 60 يوم: كتقدر تدوزها فأي وقت بلا ما تبدل مسارك.',
              style: TextStyle(color: AppColors.textSecondary, fontSize: 12, height: 1.5),
            ),
            const SizedBox(height: 16),
            ...lessons.map((lesson) => Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: _ExtraLessonCard(
                    lesson: lesson,
                    onTap: () {
                      ref.read(selectedLessonIdProvider.notifier).state = lesson.id;
                      context.push('/lesson');
                    },
                  ),
                )),
          ],
        ),
      ),
    );
  }
}

class _ExtraLessonCard extends StatelessWidget {
  const _ExtraLessonCard({required this.lesson, required this.onTap});

  final CurriculumLessonData lesson;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(22),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: AppColors.border),
        ),
        child: Row(
          children: [
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: AppColors.primaryTurquoiseGlow,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.borderTurquoise),
              ),
              child: const Icon(Icons.school_rounded, color: AppColors.primary, size: 20),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    lesson.titleAr,
                    style: const TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 13.5,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${lesson.topicNameAr} • ${lesson.cefrLevel} • ${lesson.dialogue.length} سطور حوار',
                    style: const TextStyle(color: AppColors.textSecondary, fontSize: 10.5),
                  ),
                ],
              ),
            ),
            const Icon(Icons.chevron_left_rounded, color: AppColors.primary, size: 20),
          ],
        ),
      ),
    );
  }
}
