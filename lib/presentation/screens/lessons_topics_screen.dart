import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/theme/app_theme.dart';
import '../../data/datasources/local/content/comprehensive_curriculum_data.dart';
import '../providers/selected_lessons_topic_provider.dart';
import '../widgets/custom_top_bar.dart';

/// شاشة المواضيع: بلاصة بوحدها لتصفية دروس «مسار الدروس اليومية».
///
/// كانت شريط شيبات تحت البطاقات فشاشة الدروس وكان كيتقص ويغرق تحت شريط
/// التنقل فالشاشات القصيرة. دابا ولّات شاشة كاملة، والاختيار كيرجع
/// مباشرة لشاشة الدروس.
class LessonsTopicsScreen extends ConsumerWidget {
  const LessonsTopicsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selected = ref.watch(selectedLessonsTopicProvider);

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
      ),
      body: SafeArea(
        top: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
          children: [
            const Text(
              'المواضيع',
              style: TextStyle(
                color: AppColors.textPrimary,
                fontSize: 21,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 6),
            const Text(
              'ختار موضوع باش تصفّي دروس «مسار الدروس اليومية». الاختيار كيبان من بعد فبطاقة المواضيع فوق اللائحة.',
              style: TextStyle(
                  color: AppColors.textSecondary, fontSize: 12, height: 1.5),
            ),
            const SizedBox(height: 14),
            _buildTopicCard(
              context,
              ref,
              key: 'all',
              titleAr: 'الكل',
              subtitleAr: 'كل الدروس بلا تصفية',
              icon: Icons.apps_rounded,
              lessonCount: ComprehensiveCurriculumData.allLessons.length,
              isSelected: selected == 'all',
            ),
            ...ComprehensiveCurriculumData.topics.map(
              (topic) => Padding(
                padding: const EdgeInsets.only(top: 10),
                child: _buildTopicCard(
                  context,
                  ref,
                  key: topic['key']!,
                  titleAr: topic['nameAr']!,
                  subtitleAr: topic['nameEn'] ?? '',
                  icon: _iconForTopic(topic['key']!),
                  lessonCount: ComprehensiveCurriculumData.allLessons
                      .where((lesson) =>
                          lesson.topicKey ==
                          ComprehensiveCurriculumData.normalizeTopicKey(
                              topic['key']!))
                      .length,
                  isSelected: selected == topic['key'],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTopicCard(
    BuildContext context,
    WidgetRef ref, {
    required String key,
    required String titleAr,
    required String subtitleAr,
    required IconData icon,
    required int lessonCount,
    required bool isSelected,
  }) {
    return InkWell(
      borderRadius: BorderRadius.circular(18),
      onTap: () {
        ref.read(selectedLessonsTopicProvider.notifier).state = key;
        // كنرجعو مباشرة لشاشة الدروس بلائحة مصفّاة.
        Navigator.of(context).maybePop();
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: isSelected ? AppColors.primary : AppColors.border,
            width: isSelected ? 1.5 : 1,
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 34,
              height: 34,
              decoration: BoxDecoration(
                color: AppColors.primaryTurquoiseGlow,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: AppColors.borderTurquoise),
              ),
              child: Icon(icon, color: AppColors.primary, size: 18),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    titleAr,
                    style: const TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  if (subtitleAr.isNotEmpty) ...[
                    const SizedBox(height: 3),
                    Text(
                      subtitleAr,
                      style: const TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 10.5,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(width: 8),
            Text(
              '$lessonCount درس',
              style:
                  const TextStyle(color: AppColors.textSecondary, fontSize: 11),
            ),
            if (isSelected) ...[
              const SizedBox(width: 6),
              const Icon(Icons.check_circle_rounded,
                  color: AppColors.primary, size: 20),
            ],
          ],
        ),
      ),
    );
  }

  IconData _iconForTopic(String key) {
    switch (key) {
      case 'travel':
        return Icons.flight_takeoff_rounded;
      case 'football':
        return Icons.sports_soccer_rounded;
      case 'tech':
        return Icons.memory_rounded;
      case 'work':
        return Icons.work_rounded;
      case 'study':
        return Icons.school_rounded;
      case 'restaurant':
        return Icons.restaurant_rounded;
      case 'hotel':
        return Icons.hotel_rounded;
      case 'shopping':
        return Icons.shopping_bag_rounded;
      case 'health':
        return Icons.medical_services_rounded;
      case 'daily_life':
        return Icons.today_rounded;
      case 'basics':
        return Icons.lightbulb_rounded;
      default:
        return Icons.category_rounded;
    }
  }
}
