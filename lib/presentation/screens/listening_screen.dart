import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/services/dialogue_personalizer.dart';
import '../../core/services/lesson_lookup.dart';
import '../../core/services/listening_comprehension_service.dart';
import '../../core/services/listening_mode_service.dart';
import '../../core/theme/app_theme.dart';
import '../providers/session_provider.dart';
import '../widgets/custom_top_bar.dart';

/// وضع الاستماع: كتسمع الحوار بلا ما تبقى فاتح الشاشة.
///
/// النص كيكون مخفي فالمرة الأولى، وبعد الاستماع كيتفتح مع أسئلة فهم
/// من الحوار نفسه (تفصيل، معنى كلمة فالسياق) بتصحيح فوري.
class ListeningScreen extends ConsumerStatefulWidget {
  const ListeningScreen({super.key, required this.lessonId});

  final String lessonId;

  @override
  ConsumerState<ListeningScreen> createState() => _ListeningScreenState();
}

class _ListeningScreenState extends ConsumerState<ListeningScreen> {
  final ListeningModeService _service = ListeningModeService();
  List<String> _sentences = const [];
  List<ListeningQuestion> _questions = const [];
  String _title = '';
  int _current = -1;
  bool _playing = false;
  bool _hasListened = false;
  bool _showTranscript = false;

  @override
  void initState() {
    super.initState();
    _prepare();
  }

  @override
  void dispose() {
    _service.stop();
    super.dispose();
  }

  void _prepare() {
    final lesson = LessonLookup.findById(widget.lessonId);
    if (lesson == null) return;
    final displayName = ref.read(sessionProvider).profile?.displayName;
    final lines = DialoguePersonalizer.personalize(lesson.dialogue, displayName: displayName);
    _title = lesson.titleAr;
    _sentences = [
      for (final line in lines)
        if ((line['en'] ?? '').trim().isNotEmpty)
          '${line['speaker'] ?? ''}: ${line['en']}'.trim(),
    ];
    _questions = ListeningComprehensionService.build(lesson);
    setState(() {});
  }

  Future<void> _toggle() async {
    if (_playing) {
      await _service.stop();
      if (mounted) setState(() => _playing = false);
      return;
    }
    if (_sentences.isEmpty) return;
    setState(() => _playing = true);
    await _service.play(
      title: _title,
      sentences: _sentences,
      onSentence: (index) {
        if (mounted) setState(() => _current = index);
      },
    );
    if (mounted) {
      setState(() {
        _playing = false;
        _hasListened = true;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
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
        onRefreshPressed: _prepare,
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
          children: [
            const Text(
              'وضع الاستماع',
              style: TextStyle(
                color: AppColors.textPrimary,
                fontSize: 21,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 6),
            const Text(
              'سمع الحوار بلا ما تبقى فاتح الشاشة: الصوت كيكمل والصورة مطفية. تقدر توقف من الزر لتحت.',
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
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    _title,
                    style: const TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    _sentences.isEmpty
                        ? 'ما كايناش جمل فهاد الدرس.'
                        : '${_sentences.length} جملة',
                    style: const TextStyle(color: AppColors.textSecondary, fontSize: 11),
                  ),
                  const SizedBox(height: 14),
                  SizedBox(
                    height: 46,
                    child: ElevatedButton.icon(
                      onPressed: _sentences.isEmpty ? null : _toggle,
                      icon: Icon(_playing ? Icons.stop_rounded : Icons.play_arrow_rounded,
                          size: 20),
                      label: Text(
                        _playing ? 'وقف الاستماع' : 'بدا الاستماع',
                        style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold),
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
                ],
              ),
            ),
            const SizedBox(height: 14),
            if (!_showTranscript)
              _LockedTranscript(
                canReveal: _hasListened,
                onReveal: () => setState(() => _showTranscript = true),
              )
            else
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
                    for (var i = 0; i < _sentences.length; i++) ...[
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Icon(
                            i == _current ? Icons.graphic_eq_rounded : Icons.circle,
                            size: i == _current ? 16 : 6,
                            color: i == _current ? AppColors.primary : AppColors.textSecondary,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              _sentences[i],
                              style: TextStyle(
                                color: i == _current
                                    ? AppColors.textPrimary
                                    : AppColors.textSecondary,
                                fontSize: 12.5,
                                height: 1.5,
                                fontFamily: AppTypography.fontLatin,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                    ],
                  ],
                ),
              ),
            if (_hasListened && _questions.isNotEmpty) ...[
              const SizedBox(height: 14),
              _ListeningQuiz(questions: _questions, lessonId: widget.lessonId),
            ],
          ],
        ),
      ),
    );
  }
}

/// النص مخفي فالمرة الأولى: كيتفتح غير من بعد ما يسمع المتعلم الحوار.
class _LockedTranscript extends StatelessWidget {
  const _LockedTranscript({required this.canReveal, required this.onReveal});

  final bool canReveal;
  final VoidCallback onReveal;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Icon(
                canReveal ? Icons.visibility_rounded : Icons.visibility_off_rounded,
                color: AppColors.primary,
                size: 18,
              ),
              const SizedBox(width: 8),
              const Expanded(
                child: Text(
                  'النص مخفي',
                  style: TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            canReveal
                ? 'سمعت الحوار. دابا تقدر تشوف النص، ولكن جرب تجاوب على الأسئلة الأول.'
                : 'سمع الحوار الأول بلا نص. من بعد الاستماع كيتفتح النص وأسئلة الفهم.',
            style: const TextStyle(color: AppColors.textSecondary, fontSize: 11, height: 1.5),
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: 40,
            child: OutlinedButton.icon(
              onPressed: canReveal ? onReveal : null,
              icon: const Icon(Icons.subject_rounded, size: 16, color: AppColors.primary),
              label: const Text(
                'وريني النص',
                style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: AppColors.primary),
              ),
              style: OutlinedButton.styleFrom(
                side: const BorderSide(color: AppColors.borderTurquoise),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// أسئلة فهم بعد الاستماع، بتصحيح فوري وشرح.
class _ListeningQuiz extends StatefulWidget {
  const _ListeningQuiz({required this.questions, required this.lessonId});

  final List<ListeningQuestion> questions;
  final String lessonId;

  @override
  State<_ListeningQuiz> createState() => _ListeningQuizState();
}

class _ListeningQuizState extends State<_ListeningQuiz> {
  final Map<int, int> _answers = <int, int>{};
  bool _checked = false;

  int get _score {
    var score = 0;
    for (var i = 0; i < widget.questions.length; i++) {
      if (_answers[i] == widget.questions[i].correctIndex) score++;
    }
    return score;
  }

  @override
  Widget build(BuildContext context) {
    final total = widget.questions.length;
    final ready = _answers.length >= total;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: _checked ? AppColors.borderTurquoise : AppColors.border,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const Icon(Icons.headphones_rounded, color: AppColors.primary, size: 18),
              const SizedBox(width: 8),
              const Expanded(
                child: Text(
                  'أسئلة الفهم بعد الاستماع',
                  style: TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 13.5,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              Text(
                _checked ? '$_score / $total' : '${_answers.length} / $total',
                style: const TextStyle(
                  color: AppColors.primary,
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          for (var i = 0; i < widget.questions.length; i++) ...[
            _ListeningQuestionBlock(
              index: i,
              question: widget.questions[i],
              selected: _answers[i],
              checked: _checked,
              onAnswer: (index, option) {
                if (_checked) return;
                setState(() => _answers[index] = option);
              },
            ),
            const SizedBox(height: 12),
          ],
          Row(
            children: [
              Expanded(
                child: SizedBox(
                  height: 42,
                  child: ElevatedButton(
                    onPressed: _checked || !ready
                        ? null
                        : () => setState(() => _checked = true),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: AppColors.background,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: Text(
                      _checked ? 'مصححة' : 'صحّح الأجوبة',
                      style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
              ),
              if (_checked) ...[
                const SizedBox(width: 8),
                SizedBox(
                  height: 42,
                  child: OutlinedButton(
                    onPressed: () => setState(() {
                      _answers.clear();
                      _checked = false;
                    }),
                    style: OutlinedButton.styleFrom(
                      side: const BorderSide(color: AppColors.borderTurquoise),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: const Text(
                      'عاود سمع',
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

class _ListeningQuestionBlock extends StatelessWidget {
  const _ListeningQuestionBlock({
    required this.index,
    required this.question,
    required this.selected,
    required this.checked,
    required this.onAnswer,
  });

  final int index;
  final ListeningQuestion question;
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
