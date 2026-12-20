import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../core/theme/app_theme.dart';
import '../../data/datasources/local/content/podcast_data.dart';
import '../../domain/models/podcast_models.dart';
import '../widgets/custom_top_bar.dart';

/// شاشة البودكاست: 20 حلقة صوتية حقيقية، 5 لكل مستوى (A1، A2، B1، B2).
///
/// كل حلقة مرفقة مع التطبيق، كتبدا بلا إنترنت، ومعاها النص الكامل.
class PodcastScreen extends StatefulWidget {
  const PodcastScreen({super.key});

  @override
  State<PodcastScreen> createState() => _PodcastScreenState();
}

class _PodcastScreenState extends State<PodcastScreen> {
  String _level = PodcastData.levels.first;

  @override
  Widget build(BuildContext context) {
    final episodes = PodcastData.byLevel(_level);
    final totalMinutes = (PodcastData.totalSeconds / 60).round();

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
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
          children: [
            const Text(
              'البودكاست',
              style: TextStyle(
                color: AppColors.textPrimary,
                fontSize: 21,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              '${PodcastData.episodes.length} حلقة بصوت حقيقي، $totalMinutes دقيقة تقريباً. '
              'كلشي مرفق مع التطبيق وكيخدم بلا إنترنت.',
              style: const TextStyle(
                color: AppColors.textSecondary,
                fontSize: 12,
                height: 1.5,
              ),
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                for (final level in PodcastData.levels) ...[
                  Expanded(
                    child: _LevelChip(
                      level: level,
                      selected: level == _level,
                      count: PodcastData.countForLevel(level),
                      onTap: () => setState(() => _level = level),
                    ),
                  ),
                  if (level != PodcastData.levels.last) const SizedBox(width: 8),
                ],
              ],
            ),
            const SizedBox(height: 16),
            for (final episode in episodes) ...[
              _EpisodeCard(
                episode: episode,
                onTap: () => context.push('/podcast/${episode.id}'),
              ),
              const SizedBox(height: 10),
            ],
            const SizedBox(height: 6),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.border),
              ),
              child: const Text(
                'الصوت والنص من VOA Learning English (learningenglish.voanews.com)، '
                'وهي مادة فالملك العام (public domain) ومسموح إعادة نشرها مع ذكر المصدر.',
                style: TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 10.5,
                  height: 1.6,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _LevelChip extends StatelessWidget {
  const _LevelChip({
    required this.level,
    required this.selected,
    required this.count,
    required this.onTap,
  });

  final String level;
  final bool selected;
  final int count;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(14),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          color: selected ? AppColors.primaryTurquoiseGlow : AppColors.surface,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: selected ? AppColors.borderTurquoise : AppColors.border,
          ),
        ),
        child: Column(
          children: [
            Text(
              level,
              style: TextStyle(
                color: selected ? AppColors.primary : AppColors.textPrimary,
                fontSize: 14,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              '$count حلقات',
              style: const TextStyle(color: AppColors.textSecondary, fontSize: 9.5),
            ),
          ],
        ),
      ),
    );
  }
}

class _EpisodeCard extends StatelessWidget {
  const _EpisodeCard({required this.episode, required this.onTap});

  final PodcastEpisode episode;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(18),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: AppColors.border),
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
              child: const Icon(Icons.play_arrow_rounded,
                  color: AppColors.primary, size: 22),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    episode.titleAr,
                    style: const TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    episode.titleEn,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 10.5,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${episode.durationLabel} دقيقة · ${episode.transcript.length} سطر نص',
                    style: const TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 9.5,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: AppColors.primaryTurquoiseGlow,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: AppColors.borderTurquoise),
              ),
              child: Text(
                episode.level,
                style: const TextStyle(
                  color: AppColors.primary,
                  fontSize: 9.5,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
