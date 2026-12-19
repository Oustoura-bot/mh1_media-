import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/services/offline_tts_service.dart';
import '../../core/theme/app_theme.dart';
import '../../data/datasources/local/content/stories_data.dart';
import '../../data/repositories/story_progress_repository.dart';
import '../../domain/models/story_models.dart';
import '../widgets/custom_top_bar.dart';

/// شاشة قراءة قصة: النص، الضغط على الكلمة باش تشوف ترجمتها، والاستماع.
class StoryReadingScreen extends ConsumerStatefulWidget {
  const StoryReadingScreen({super.key, required this.storyId});

  final String storyId;

  @override
  ConsumerState<StoryReadingScreen> createState() => _StoryReadingScreenState();
}

class _StoryReadingScreenState extends ConsumerState<StoryReadingScreen> {
  final StoryProgressRepository _repo = StoryProgressRepository();
  final OfflineTtsService _tts = OfflineTtsService();
  bool _isPlaying = false;
  String? _selectedWord;
  bool _read = false;

  @override
  void initState() {
    super.initState();
    _loadProgress();
  }

  Future<void> _loadProgress() async {
    final ids = await _repo.readStoryIds();
    if (!mounted) return;
    setState(() => _read = ids.contains(widget.storyId));
  }

  Future<void> _toggleAudio(Story story) async {
    if (_isPlaying) {
      await _tts.stop();
      if (mounted) setState(() => _isPlaying = false);
      return;
    }
    setState(() => _isPlaying = true);
    for (final sentence in story.sentences) {
      if (!mounted || !_isPlaying) break;
      await _tts.speak(sentence.en);
      await Future<void>.delayed(const Duration(milliseconds: 1800));
    }
    if (mounted) setState(() => _isPlaying = false);
  }

  Future<void> _markRead() async {
    await _repo.markAsRead(widget.storyId);
    if (!mounted) return;
    setState(() => _read = true);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('تسجلت القراءة ديال هاد القصة.'),
        backgroundColor: AppColors.surface,
      ),
    );
  }

  void _onWordTap(String rawWord, Story story) {
    final cleaned = rawWord
        .replaceAll(RegExp(r"[^A-Za-z'\- ]"), '')
        .trim()
        .toLowerCase();
    if (cleaned.isEmpty) return;
    final translation = story.glossary[cleaned];
    setState(() => _selectedWord = cleaned);
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      builder: (context) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 18, 20, 26),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    cleaned,
                    style: const TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.volume_up_rounded, color: AppColors.primary),
                  onPressed: () => _tts.speak(cleaned),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              translation ?? 'ما كايناش فالترجمة ديال هاد القصة.',
              style: const TextStyle(color: AppColors.textSecondary, fontSize: 13, height: 1.5),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final story = StoriesData.findById(widget.storyId);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: CustomTopBar(
        onMenuPressed: () {
          if (Navigator.of(context).canPop()) {
            Navigator.of(context).pop();
          } else {
            context.go('/stories');
          }
        },
        onRefreshPressed: _loadProgress,
      ),
      body: SafeArea(
        child: story == null
            ? const Center(
                child: Text('القصة ما كايناش.',
                    style: TextStyle(color: AppColors.textSecondary)),
              )
            : ListView(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
                        decoration: BoxDecoration(
                          color: AppColors.primaryTurquoiseGlow,
                          borderRadius: BorderRadius.circular(9),
                          border: Border.all(color: AppColors.borderTurquoise),
                        ),
                        child: Text(
                          story.level,
                          style: const TextStyle(
                            color: AppColors.primary,
                            fontSize: 10.5,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        '${story.minutes} دقيقة • ${story.wordCount} كلمة',
                        style: const TextStyle(color: AppColors.textSecondary, fontSize: 11),
                      ),
                      const Spacer(),
                      if (_read)
                        const Icon(Icons.check_circle_rounded,
                            color: AppColors.primary, size: 18),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Text(
                    story.titleAr,
                    style: const TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 21,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    story.titleEn,
                    style: const TextStyle(color: AppColors.textSecondary, fontSize: 12),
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
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        for (final sentence in story.sentences) ...[
                          _TappableSentence(
                            sentence: sentence,
                            onWordTap: (word) => _onWordTap(word, story),
                          ),
                          const SizedBox(height: 12),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      Expanded(
                        child: SizedBox(
                          height: 46,
                          child: OutlinedButton.icon(
                            onPressed: () => _toggleAudio(story),
                            icon: Icon(
                              _isPlaying ? Icons.stop_rounded : Icons.volume_up_rounded,
                              size: 18,
                              color: AppColors.primary,
                            ),
                            label: Text(
                              _isPlaying ? 'وقف الاستماع' : 'سمع القصة',
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                                color: AppColors.primary,
                              ),
                            ),
                            style: OutlinedButton.styleFrom(
                              backgroundColor: const Color(0xFF1B1E2B),
                              side: const BorderSide(color: AppColors.borderTurquoise),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14),
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: SizedBox(
                          height: 46,
                          child: ElevatedButton.icon(
                            onPressed: _read ? null : _markRead,
                            icon: const Icon(Icons.check_rounded, size: 18),
                            label: Text(
                              _read ? 'مقروءة' : 'سجلتها كمقروءة',
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.primary,
                              foregroundColor: AppColors.background,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Text(
                    _selectedWord == null
                        ? 'دوس على أي كلمة صعيبة باش تشوف ترجمتها.'
                        : 'آخر كلمة: $_selectedWord',
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: AppColors.textSecondary, fontSize: 10.5),
                  ),
                ],
              ),
      ),
    );
  }
}

/// جملة قابلة للضغط كلمة بكلمة: الضغط على كلمة كيعرض ترجمتها.
class _TappableSentence extends StatelessWidget {
  const _TappableSentence({required this.sentence, required this.onWordTap});

  final StorySentence sentence;
  final ValueChanged<String> onWordTap;

  @override
  Widget build(BuildContext context) {
    final words = sentence.en.split(' ');
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: 0,
          runSpacing: 2,
          // النص الإنجليزي كيتقرا من اليسار لليمين واخا الصفحة RTL.
          textDirection: TextDirection.ltr,
          alignment: WrapAlignment.start,
          children: [
            for (final word in words)
              InkWell(
                onTap: () => onWordTap(word),
                child: Text(
                  '$word ',
                  textDirection: TextDirection.ltr,
                  style: const TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 14.5,
                    height: 1.5,
                    fontFamily: AppTypography.fontLatin,
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 4),
        Text(
          sentence.ar,
          style: const TextStyle(color: AppColors.textSecondary, fontSize: 11.5, height: 1.5),
        ),
      ],
    );
  }
}
