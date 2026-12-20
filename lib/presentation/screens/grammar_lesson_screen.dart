import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../core/services/grammar_progress_service.dart';
import '../../core/services/offline_tts_service.dart';
import '../../core/theme/app_theme.dart';
import '../../data/datasources/local/content/grammar_data.dart';
import '../../domain/models/grammar_models.dart';
import '../widgets/custom_top_bar.dart';

/// درس قواعد واحد: الشرح، الأمثلة بصوت، والتمرين.
///
/// الأمثلة كتنطق بصوت الهاتف (نفس الصوت ديال الدروس) وكلشي كيخدم أوفلاين.
class GrammarLessonScreen extends StatefulWidget {
  const GrammarLessonScreen({super.key, required this.lessonId});

  final String lessonId;

  @override
  State<GrammarLessonScreen> createState() => _GrammarLessonScreenState();
}

class _GrammarLessonScreenState extends State<GrammarLessonScreen> {
  final OfflineTtsService _tts = OfflineTtsService();
  final GrammarProgressService _progress = const GrammarProgressService();

  GrammarLesson? _lesson;
  final Map<int, int> _answers = {};
  int? _best;
  bool _saved = false;

  @override
  void initState() {
    super.initState();
    _lesson = GrammarData.findById(widget.lessonId);
    _loadBest();
  }

  Future<void> _loadBest() async {
    final best = await _progress.bestScore(widget.lessonId);
    if (!mounted) return;
    setState(() => _best = best);
  }

  int get _correctCount {
    final lesson = _lesson;
    if (lesson == null) return 0;
    var correct = 0;
    for (var i = 0; i < lesson.exercises.length; i++) {
      final answer = _answers[i];
      if (answer != null && answer == lesson.exercises[i].correctIndex) correct++;
    }
    return correct;
  }

  bool get _allAnswered {
    final lesson = _lesson;
    if (lesson == null) return false;
    return _answers.length == lesson.exercises.length;
  }

  Future<void> _answer(int exerciseIndex, int optionIndex) async {
    final lesson = _lesson;
    if (lesson == null) return;
    if (_answers.containsKey(exerciseIndex)) return;
    setState(() => _answers[exerciseIndex] = optionIndex);
    if (!_allAnswered) return;
    final correct = _correctCount;
    final best = await _progress.saveScore(widget.lessonId, correct);
    if (!mounted) return;
    setState(() {
      _best = best;
      _saved = true;
    });
  }

  void _retry() {
    setState(() {
      _answers.clear();
      _saved = false;
    });
  }

  Future<void> _say(String text) async {
    await _tts.speak(text);
  }

  @override
  Widget build(BuildContext context) {
    final lesson = _lesson;
    if (lesson == null) {
      return Scaffold(
        backgroundColor: AppColors.background,
        appBar: CustomTopBar(onMenuPressed: () => context.pop()),
        body: const Center(
          child: Text(
            'ما لقيناش هاد الدرس.',
            style: TextStyle(color: AppColors.textSecondary),
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: CustomTopBar(onMenuPressed: () => context.pop()),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
          children: [
            Text(
              'الدرس ${GrammarData.indexOf(lesson.id)} من ${GrammarData.lessons.length}',
              style: const TextStyle(color: AppColors.textSecondary, fontSize: 10.5),
            ),
            const SizedBox(height: 6),
            Text(
              lesson.titleAr,
              style: const TextStyle(
                color: AppColors.textPrimary,
                fontSize: 20,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 3),
            Text(
              lesson.titleEn,
              style: const TextStyle(color: AppColors.textSecondary, fontSize: 11.5),
            ),
            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: AppColors.border),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (var i = 0; i < lesson.explanationAr.length; i++) ...[
                    Text(
                      lesson.explanationAr[i],
                      style: const TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: 12.5,
                        height: 1.75,
                      ),
                    ),
                    if (i != lesson.explanationAr.length - 1) const SizedBox(height: 10),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 18),
            const Text(
              'أمثلة',
              style: TextStyle(
                color: AppColors.textPrimary,
                fontSize: 14,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            for (final example in lesson.examples) ...[
              _ExampleRow(example: example, onSpeak: () => _say(example.en)),
              const SizedBox(height: 8),
            ],
            const SizedBox(height: 10),
            Row(
              children: [
                const Expanded(
                  child: Text(
                    'تمرين',
                    style: TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                if (_best != null)
                  Text(
                    'أحسن نتيجة: $_best/${lesson.exercises.length}',
                    style: const TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 10.5,
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 8),
            for (var i = 0; i < lesson.exercises.length; i++) ...[
              _ExerciseCard(
                index: i + 1,
                exercise: lesson.exercises[i],
                selected: _answers[i],
                onSelect: (option) => _answer(i, option),
              ),
              const SizedBox(height: 10),
            ],
            if (_allAnswered)
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: AppColors.borderTurquoise),
                ),
                child: Column(
                  children: [
                    Text(
                      'جبت $_correctCount من ${lesson.exercises.length}',
                      style: const TextStyle(
                        color: AppColors.primary,
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      _correctCount == lesson.exercises.length
                          ? 'مبروك، كلشي صحيح. هاد القاعدة ولّات عندك.'
                          : 'شوف الشرح والأمثلة مرة أخرى، ومن بعد عاود التمرين.',
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 11.5,
                        height: 1.6,
                      ),
                    ),
                    if (_saved && _best != null) ...[
                      const SizedBox(height: 6),
                      Text(
                        'أحسن نتيجة محفوظة: $_best/${lesson.exercises.length}',
                        style: const TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 10.5,
                        ),
                      ),
                    ],
                    const SizedBox(height: 10),
                    OutlinedButton.icon(
                      onPressed: _retry,
                      icon: const Icon(Icons.replay_rounded, size: 18, color: AppColors.primary),
                      label: const Text(
                        'عاود التمرين',
                        style: TextStyle(color: AppColors.primary, fontSize: 12),
                      ),
                      style: OutlinedButton.styleFrom(
                        side: const BorderSide(color: AppColors.borderTurquoise),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _ExampleRow extends StatelessWidget {
  const _ExampleRow({required this.example, required this.onSpeak});

  final GrammarExample example;
  final VoidCallback onSpeak;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 10, 6, 10),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  example.en,
                  textDirection: TextDirection.ltr,
                  textAlign: TextAlign.left,
                  style: const TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 12.5,
                    height: 1.5,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  example.ar,
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 11,
                    height: 1.5,
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            onPressed: onSpeak,
            icon: const Icon(Icons.volume_up_rounded, color: AppColors.primary, size: 20),
            tooltip: 'سمع',
          ),
        ],
      ),
    );
  }
}

class _ExerciseCard extends StatelessWidget {
  const _ExerciseCard({
    required this.index,
    required this.exercise,
    required this.selected,
    required this.onSelect,
  });

  final int index;
  final GrammarExercise exercise;
  final int? selected;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) {
    final answered = selected != null;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '$index. ${exercise.promptAr}',
            style: const TextStyle(
              color: AppColors.textPrimary,
              fontSize: 12.5,
              fontWeight: FontWeight.bold,
              height: 1.6,
            ),
          ),
          const SizedBox(height: 8),
          for (var i = 0; i < exercise.options.length; i++)
            Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: InkWell(
                key: Key('grammar-option-$index-$i'),
                borderRadius: BorderRadius.circular(12),
                onTap: answered ? null : () => onSelect(i),
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                  decoration: BoxDecoration(
                    color: AppColors.background,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: !answered
                          ? AppColors.border
                          : i == exercise.correctIndex
                              ? AppColors.primary
                              : i == selected
                                  ? AppColors.alert
                                  : AppColors.border,
                    ),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          exercise.options[i],
                          textDirection: TextDirection.ltr,
                          textAlign: TextAlign.left,
                          style: TextStyle(
                            color: !answered
                                ? AppColors.textPrimary
                                : i == exercise.correctIndex
                                    ? AppColors.primary
                                    : AppColors.textSecondary,
                            fontSize: 12,
                          ),
                        ),
                      ),
                      if (answered && i == exercise.correctIndex)
                        const Icon(Icons.check_rounded, color: AppColors.primary, size: 16),
                      if (answered && i == selected && i != exercise.correctIndex)
                        const Icon(Icons.close_rounded, color: AppColors.alert, size: 16),
                    ],
                  ),
                ),
              ),
            ),
          if (answered) ...[
            const SizedBox(height: 4),
            Text(
              exercise.explanationAr,
              style: const TextStyle(
                color: AppColors.textSecondary,
                fontSize: 11,
                height: 1.6,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
