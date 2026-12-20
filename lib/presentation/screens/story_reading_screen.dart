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
  final Map<int, int> _answers = <int, int>{};
  bool _checked = false;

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

  bool _quizReady(Story story) =>
      story.questions.isEmpty || _answers.length >= story.questions.length;

  int _score(Story story) {
    var score = 0;
    for (var i = 0; i < story.questions.length; i++) {
      if (_answers[i] == story.questions[i].correctIndex) score++;
    }
    return score;
  }

  void _answerQuestion(int index, int option) {
    if (_checked) return;
    setState(() => _answers[index] = option);
  }

  void _checkAnswers(Story story) {
    if (!_quizReady(story)) return;
    setState(() => _checked = true);
  }

  void _retryQuiz() {
    setState(() {
      _answers.clear();
      _checked = false;
    });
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
                  _StoryQuiz(
                    story: story,
                    answers: _answers,
                    checked: _checked,
                    score: _score(story),
                    onAnswer: _answerQuestion,
                    onCheck: () => _checkAnswers(story),
                    onRetry: _retryQuiz,
                  ),
                  const SizedBox(height: 14),
                  SizedBox(
                    height: 46,
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      onPressed: () => context.push('/story/${story.id}/read'),
                      icon: const Icon(
                        Icons.record_voice_over_rounded,
                        size: 18,
                        color: AppColors.primary,
                      ),
                      label: const Text(
                        'اقرا بصوت عال وتلوّن الكلمات',
                        style: TextStyle(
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
                  const SizedBox(height: 10),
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
                            onPressed: (_read || !_quizReady(story)) ? null : _markRead,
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

/// أسئلة الفهم بعد القصة: تفصيل، استنتاج، ومعنى كلمة فالسياق.
///
/// القصة ما كتتسجلش مقروءة حتى يجاوب المتعلم على الأسئلة، باش يبان واش
/// فهم القصة ماشي غير قراها.
class _StoryQuiz extends StatelessWidget {
  const _StoryQuiz({
    required this.story,
    required this.answers,
    required this.checked,
    required this.score,
    required this.onAnswer,
    required this.onCheck,
    required this.onRetry,
  });

  final Story story;
  final Map<int, int> answers;
  final bool checked;
  final int score;
  final void Function(int index, int option) onAnswer;
  final VoidCallback onCheck;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    if (story.questions.isEmpty) return const SizedBox.shrink();
    final total = story.questions.length;
    final answered = answers.length;
    final ready = answered >= total;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: checked ? AppColors.borderTurquoise : AppColors.border,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const Icon(Icons.quiz_rounded, color: AppColors.primary, size: 18),
              const SizedBox(width: 8),
              const Expanded(
                child: Text(
                  'أسئلة الفهم',
                  style: TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 13.5,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              Text(
                checked ? '$score / $total' : '$answered / $total',
                style: const TextStyle(
                  color: AppColors.primary,
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            checked
                ? (score * 2 >= total
                    ? 'فهمت القصة. تقدر تسجلها مقروءة.'
                    : 'جاوبت أقل من النص. عاود قرا القصة وجرب من جديد.')
                : 'جاوب على الأسئلة باش تسجل القصة مقروءة.',
            style: const TextStyle(
              color: AppColors.textSecondary,
              fontSize: 11,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 12),
          for (var i = 0; i < story.questions.length; i++) ...[
            _QuestionBlock(
              index: i,
              question: story.questions[i],
              selected: answers[i],
              checked: checked,
              onAnswer: onAnswer,
            ),
            const SizedBox(height: 12),
          ],
          Row(
            children: [
              Expanded(
                child: SizedBox(
                  height: 42,
                  child: ElevatedButton(
                    onPressed: checked || !ready ? null : onCheck,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: AppColors.background,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: Text(
                      checked ? 'مصححة' : 'صحّح الأجوبة',
                      style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
              ),
              if (checked) ...[
                const SizedBox(width: 8),
                SizedBox(
                  height: 42,
                  child: OutlinedButton(
                    onPressed: onRetry,
                    style: OutlinedButton.styleFrom(
                      side: const BorderSide(color: AppColors.borderTurquoise),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: const Text(
                      'عاود',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: AppColors.primary,
                      ),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}

class _QuestionBlock extends StatelessWidget {
  const _QuestionBlock({
    required this.index,
    required this.question,
    required this.selected,
    required this.checked,
    required this.onAnswer,
  });

  final int index;
  final StoryQuestion question;
  final int? selected;
  final bool checked;
  final void Function(int index, int option) onAnswer;

  @override
  Widget build(BuildContext context) {
    final isRight = checked && selected == question.correctIndex;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
              decoration: BoxDecoration(
                color: AppColors.primaryTurquoiseGlow,
                borderRadius: BorderRadius.circular(7),
                border: Border.all(color: AppColors.borderTurquoise),
              ),
              child: Text(
                question.kindLabelAr,
                style: const TextStyle(
                  color: AppColors.primary,
                  fontSize: 9,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                '${index + 1}. ${question.questionAr}',
                style: const TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 12,
                  height: 1.5,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        for (var i = 0; i < question.options.length; i++)
          Padding(
            padding: const EdgeInsets.only(bottom: 6),
            child: InkWell(
              borderRadius: BorderRadius.circular(10),
              onTap: checked ? null : () => onAnswer(index, i),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                decoration: BoxDecoration(
                  color: _optionColor(i),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: _optionBorder(i)),
                ),
                child: Row(
                  children: [
                    Icon(_optionIcon(i), size: 14, color: _optionIconColor(i)),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        question.options[i],
                        style: const TextStyle(
                          color: AppColors.textPrimary,
                          fontSize: 11.5,
                          height: 1.4,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        if (checked)
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(
                isRight ? Icons.check_circle_rounded : Icons.info_outline_rounded,
                size: 13,
                color: isRight ? AppColors.primary : AppColors.error,
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  question.explanationAr,
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 10.5,
                    height: 1.5,
                  ),
                ),
              ),
            ],
          ),
      ],
    );
  }

  Color _optionColor(int option) {
    if (!checked) {
      return selected == option ? AppColors.primaryTurquoiseGlow : AppColors.surfaceLight;
    }
    if (option == question.correctIndex) return AppColors.primaryTurquoiseGlow;
    if (option == selected) return const Color(0x22FF3B3B);
    return AppColors.surfaceLight;
  }

  Color _optionBorder(int option) {
    if (!checked) {
      return selected == option ? AppColors.primary : AppColors.border;
    }
    if (option == question.correctIndex) return AppColors.primary;
    if (option == selected) return AppColors.error;
    return AppColors.border;
  }

  IconData _optionIcon(int option) {
    if (checked && option == question.correctIndex) {
      return Icons.check_circle_rounded;
    }
    if (checked && option == selected) {
      return Icons.cancel_rounded;
    }
    return selected == option ? Icons.radio_button_checked : Icons.radio_button_unchecked;
  }

  Color _optionIconColor(int option) {
    if (checked && option == question.correctIndex) return AppColors.primary;
    if (checked && option == selected) return AppColors.error;
    return selected == option ? AppColors.primary : AppColors.textSecondary;
  }
}
