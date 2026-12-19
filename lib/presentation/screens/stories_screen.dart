import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/theme/app_theme.dart';
import '../../data/datasources/local/content/stories_data.dart';
import '../../data/repositories/story_progress_repository.dart';
import '../../domain/models/story_models.dart';
import '../widgets/custom_top_bar.dart';

/// شاشة القصص القصيرة المتدرجة: قصة دقيقة لكل مستوى + التقدم.
class StoriesScreen extends ConsumerStatefulWidget {
  const StoriesScreen({super.key});

  @override
  ConsumerState<StoriesScreen> createState() => _StoriesScreenState();
}

class _StoriesScreenState extends ConsumerState<StoriesScreen> {
  final StoryProgressRepository _repo = StoryProgressRepository();
  Set<String> _read = const {};
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final read = await _repo.readStoryIds();
    if (!mounted) return;
    setState(() {
      _read = read;
      _loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final stories = StoriesData.stories;
    final total = stories.length;
    final readCount = stories.where((s) => _read.contains(s.id)).length;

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
        onRefreshPressed: _load,
      ),
      body: SafeArea(
        child: _loading
            ? const Center(child: CircularProgressIndicator(color: AppColors.primary))
            : ListView(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
                children: [
                  const Text(
                    'قصص قصيرة',
                    style: TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 21,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'قصة دقيقة لكل مستوى، بالكلمات اللي تعلمتي. دوس على أي كلمة باش تشوف ترجمتها.',
                    style: TextStyle(color: AppColors.textSecondary, fontSize: 12, height: 1.5),
                  ),
                  const SizedBox(height: 14),
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(22),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              width: 30,
                              height: 30,
                              decoration: BoxDecoration(
                                color: AppColors.primaryTurquoiseGlow,
                                borderRadius: BorderRadius.circular(9),
                                border: Border.all(color: AppColors.borderTurquoise),
                              ),
                              child: const Icon(Icons.menu_book_rounded,
                                  color: AppColors.primary, size: 16),
                            ),
                            const SizedBox(width: 10),
                            const Expanded(
                              child: Text(
                                'تقدمك فالقراءة',
                                style: TextStyle(
                                  color: AppColors.textPrimary,
                                  fontSize: 13.5,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                            Text(
                              '$readCount / $total',
                              style: const TextStyle(
                                color: AppColors.primary,
                                fontSize: 13,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(999),
                          child: LinearProgressIndicator(
                            value: total == 0 ? 0 : readCount / total,
                            minHeight: 8,
                            backgroundColor: AppColors.surfaceLight,
                            valueColor:
                                const AlwaysStoppedAnimation<Color>(AppColors.primary),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                  ...StoriesData.levels.expand((level) {
                    final list = StoriesData.byLevel(level);
                    return [
                      Padding(
                        padding: const EdgeInsets.only(bottom: 8, top: 4),
                        child: Text(
                          'المستوى $level',
                          style: const TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: 11.5,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      ...list.map((story) => Padding(
                            padding: const EdgeInsets.only(bottom: 12),
                            child: _StoryCard(
                              story: story,
                              read: _read.contains(story.id),
                              onTap: () async {
                                await context.push('/story/${story.id}');
                                _load();
                              },
                            ),
                          )),
                    ];
                  }),
                ],
              ),
      ),
    );
  }
}

class _StoryCard extends StatelessWidget {
  const _StoryCard({required this.story, required this.read, required this.onTap});

  final Story story;
  final bool read;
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
          border: Border.all(color: read ? AppColors.borderTurquoise : AppColors.border),
        ),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: AppColors.primaryTurquoiseGlow,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.borderTurquoise),
              ),
              child: Icon(
                read ? Icons.check_rounded : Icons.auto_stories_rounded,
                color: AppColors.primary,
                size: 20,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    story.titleAr,
                    style: const TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 13.5,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${story.level} • ${story.wordCount} كلمة • ~${story.minutes} دقيقة',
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
