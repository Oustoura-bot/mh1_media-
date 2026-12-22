import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/services/lesson_lookup.dart';

import '../../core/services/production_exercise_service.dart';
import '../../core/theme/app_theme.dart';
import '../../data/datasources/local/content/production_exercise_bank.dart';
import '../providers/selected_lesson_provider.dart';
import '../widgets/custom_top_bar.dart';
import '../widgets/tappable_english_text.dart';

/// تدريب الإنتاج: المتعلم كيكتب جملة من عندو (ماشي كيختار من خيارات)،
/// والتصحيح كيتم محلياً بقواعد ثابتة بلا إنترنت وبلا أي مساعد سحابي.
///
/// التمارين كيجيو من `ProductionExerciseBank`: 56 تمريناً متدرجاً من A1 حتى
/// B2، وكل واحد فيهم كلمتين من درس موجود فالتطبيق. المتعلم كيقدر يختار
/// المستوى (ولا يخلي «الكل»)، والعداد كيبين فين وصل.
class ProductionPracticeScreen extends ConsumerStatefulWidget {
  const ProductionPracticeScreen({super.key});

  @override
  ConsumerState<ProductionPracticeScreen> createState() =>
      _ProductionPracticeScreenState();
}

class _ProductionPracticeScreenState
    extends ConsumerState<ProductionPracticeScreen> {
  final TextEditingController _controller = TextEditingController();

  /// المستوى المختار من الفلاتر: null = كل المستويات.
  String? _level;

  /// التمارين المعروضة دابا (حسب الفلتر).
  List<ProductionPrompt> _prompts = const [];
  int _promptIndex = 0;
  ProductionFeedback? _feedback;

  /// عنوان الدرس اللي جا منو التمرين الحالي (باش يبان بلي التدريب مربوط
  /// بالمحتوى اللي كيقراه المتعلم).
  String _lessonTitleAr = '';

  /// آخر نص تسجل (بعد التنظيف) باش ما نعاودوش نحسبو نفس المحاولة مرتين.
  String? _lastSubmittedText;
  bool _duplicateSubmission = false;

  @override
  void initState() {
    super.initState();
    _applyFilter(startAtSelectedLesson: true);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _applyFilter({bool startAtSelectedLesson = false}) {
    _prompts = _level == null
        ? ProductionExerciseBank.exercises
        : ProductionExerciseBank.byLevel(_level!);
    _promptIndex = 0;
    // إلا كان المتعلم فاتح درس معين، كنبداو من التمرين ديال داك الدرس.
    if (startAtSelectedLesson) {
      final selectedId = ref.read(selectedLessonIdProvider);
      if (selectedId != null) {
        final index = _prompts.indexWhere((p) => p.lessonId == selectedId);
        if (index > 0) {
          _promptIndex = index;
        }
      }
    }
    _refreshLessonTitle();
  }

  void _refreshLessonTitle() {
    if (_prompts.isEmpty) {
      _lessonTitleAr = '';
      return;
    }
    final lesson = LessonLookup.findById(_prompts[_promptIndex].lessonId);
    _lessonTitleAr = lesson?.titleAr ?? '';
  }

  void _selectLevel(String? level) {
    if (_level == level) {
      return;
    }
    setState(() {
      _level = level;
      _feedback = null;
      _duplicateSubmission = false;
      _lastSubmittedText = null;
      _controller.clear();
      _applyFilter();
    });
  }

  Future<void> _submit() async {
    if (_prompts.isEmpty) return;
    final feedback = ProductionExerciseService.evaluate(
      prompt: _prompts[_promptIndex],
      answer: _controller.text,
    );
    // نفس النص بلا تغيير = ما كاينش محاولة جديدة: ما كنعاودوهاش.
    final normalized = _controller.text.trim().replaceAll(RegExp(r'\s+'), ' ');
    final duplicate = normalized.isNotEmpty && normalized == _lastSubmittedText;
    if (!duplicate) {
      _lastSubmittedText = normalized;
    }
    setState(() {
      _feedback = feedback;
      _duplicateSubmission = duplicate;
    });
  }

  void _nextPrompt() {
    if (_prompts.isEmpty) return;
    setState(() {
      _promptIndex = (_promptIndex + 1) % _prompts.length;
      _feedback = null;
      _duplicateSubmission = false;
      _controller.clear();
      _refreshLessonTitle();
    });
  }

  @override
  Widget build(BuildContext context) {
    final prompt = _prompts.isEmpty ? null : _prompts[_promptIndex];

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: CustomTopBar(
        onMenuPressed: () {
          if (Navigator.of(context).canPop()) {
            Navigator.of(context).pop();
          }
        },
        onRefreshPressed: () => setState(() {
          _feedback = null;
          _controller.clear();
        }),
      ),
      body: SafeArea(
        child: prompt == null
            ? const Center(
                child: Text(
                  'ما كاينش تمرين إنتاج فهاد المستوى.',
                  style: TextStyle(color: AppColors.textSecondary),
                ),
              )
            : ListView(
                padding: const EdgeInsets.all(18),
                children: [
                  const Text(
                    'تدريب الإنتاج • Production Practice',
                    style: TextStyle(
                      color: AppColors.textWhite,
                      fontSize: 18,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${ProductionExerciseBank.exercises.length} تمرين من A1 حتى B2. '
                    'كتب جملة من عندك، والتصحيح كيتم فالهاتف بقواعد ثابتة، بلا إنترنت.',
                    style: const TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 12,
                      height: 1.45,
                    ),
                  ),
                  const SizedBox(height: 12),
                  _buildLevelFilters(),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Text(
                        'تمرين ${_promptIndex + 1} من ${_prompts.length}',
                        style: const TextStyle(
                          color: AppColors.primary,
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      if (prompt.level.isNotEmpty) ...[
                        const SizedBox(width: 8),
                        _levelBadge(prompt.level),
                      ],
                    ],
                  ),
                  if (_lessonTitleAr.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Text(
                      'من درس: $_lessonTitleAr',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: AppColors.textMuted,
                        fontSize: 11,
                      ),
                    ),
                  ],
                  const SizedBox(height: 10),
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          prompt.instructionAr,
                          style: const TextStyle(
                            color: AppColors.textWhite,
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            height: 1.5,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          prompt.situationAr,
                          style: const TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: 12,
                            height: 1.45,
                          ),
                        ),
                        if (prompt.checklistAr.isNotEmpty) ...[
                          const SizedBox(height: 10),
                          for (final item in prompt.checklistAr)
                            Padding(
                              padding: const EdgeInsets.only(bottom: 4),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Icon(Icons.check_circle_outline_rounded,
                                      color: AppColors.primary, size: 14),
                                  const SizedBox(width: 6),
                                  Expanded(
                                    child: Text(
                                      item,
                                      style: const TextStyle(
                                        color: AppColors.textSecondary,
                                        fontSize: 11.5,
                                        height: 1.4,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _controller,
                    minLines: 2,
                    maxLines: 4,
                    textDirection: TextDirection.ltr,
                    style: const TextStyle(
                      color: AppColors.textWhite,
                      fontSize: 14,
                      fontFamily: AppTypography.fontLatin,
                    ),
                    decoration: InputDecoration(
                      hintText: 'Write your sentence in English...',
                      hintStyle: const TextStyle(
                        color: AppColors.textMuted,
                        fontSize: 12,
                      ),
                      filled: true,
                      fillColor: AppColors.surface,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide: const BorderSide(color: AppColors.border),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide: const BorderSide(color: AppColors.border),
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: ElevatedButton(
                          onPressed: _submit,
                          child: const Text('صحّح جملتي'),
                        ),
                      ),
                      const SizedBox(width: 8),
                      OutlinedButton(
                        onPressed: _nextPrompt,
                        child: const Text('تمرين آخر'),
                      ),
                    ],
                  ),
                  if (_feedback != null) ...[
                    const SizedBox(height: 14),
                    if (_duplicateSubmission)
                      const Padding(
                        padding: EdgeInsets.only(bottom: 8),
                        child: Text(
                          'نفس النص بالضبط: ما تحسبتش محاولة جديدة. بدّل شي حاجة باش تتحسب.',
                          style: TextStyle(
                            color: AppColors.accentAmber,
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    _buildFeedback(_feedback!),
                  ],
                  const SizedBox(height: 12),
                  const Text(
                    ProductionExerciseService.disclaimerAr,
                    style: TextStyle(
                      color: AppColors.textMuted,
                      fontSize: 11,
                      height: 1.4,
                    ),
                  ),
                ],
              ),
      ),
    );
  }

  /// فلاتر المستوى: «الكل» + A1 → B2.
  Widget _buildLevelFilters() {
    return SizedBox(
      height: 32,
      child: ListView(
        scrollDirection: Axis.horizontal,
        children: [
          _levelChip('الكل', null),
          for (final level in ProductionExerciseBank.levels) ...[
            const SizedBox(width: 6),
            _levelChip(level, level),
          ],
        ],
      ),
    );
  }

  Widget _levelBadge(String level) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: AppColors.primaryTurquoiseGlow,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.borderTurquoise),
      ),
      child: Text(
        level,
        style: const TextStyle(
          color: AppColors.primary,
          fontSize: 10.5,
          fontWeight: FontWeight.bold,
          fontFamily: AppTypography.fontLatin,
        ),
      ),
    );
  }

  Widget _levelChip(String label, String? level) {
    final selected = _level == level;
    return GestureDetector(
      onTap: () => _selectLevel(level),
      child: Container(
        key: Key('production-level-${level ?? 'all'}'),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
        decoration: BoxDecoration(
          color: selected ? AppColors.primary : AppColors.surface,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: selected ? AppColors.primary : AppColors.border,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: selected ? AppColors.background : AppColors.textSecondary,
            fontSize: 12,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }

  Widget _buildFeedback(ProductionFeedback feedback) {
    final percent = (feedback.score * 100).round();
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.primaryTurquoise),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Text(
                'ملاحظات تدريبية تقريبية',
                style: TextStyle(
                  color: AppColors.primaryTurquoise,
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const Spacer(),
              Text(
                '$percent%',
                style: const TextStyle(
                  color: AppColors.primaryTurquoise,
                  fontSize: 14,
                  fontWeight: FontWeight.w800,
                  fontFamily: AppTypography.fontLatin,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            feedback.summaryAr,
            style: const TextStyle(
              color: AppColors.textWhite,
              fontSize: 12,
              fontWeight: FontWeight.bold,
              height: 1.45,
            ),
          ),
          const SizedBox(height: 10),
          for (final check in feedback.checks)
            Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    check.passed
                        ? Icons.check_circle_rounded
                        : Icons.error_outline_rounded,
                    color: check.passed
                        ? AppColors.primaryTurquoise
                        : const Color(0xFFFFB020),
                    size: 16,
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          check.labelAr,
                          style: const TextStyle(
                            color: AppColors.textWhite,
                            fontSize: 12,
                            height: 1.4,
                          ),
                        ),
                        if (check.hintAr != null)
                          Text(
                            check.hintAr!,
                            style: const TextStyle(
                              color: AppColors.textSecondary,
                              fontSize: 11,
                              height: 1.4,
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          if (feedback.correctedSentence.isNotEmpty) ...[
            const SizedBox(height: 8),
            const Text(
              'الجملة بعد التصحيح الميكانيكي:',
              style: TextStyle(color: AppColors.textSecondary, fontSize: 11),
            ),
            const SizedBox(height: 4),
            TappableEnglishText(
              text: feedback.correctedSentence,
              tapKeyPrefix: 'correction-word',
              style: const TextStyle(
                color: AppColors.primaryTurquoise,
                fontSize: 13,
                fontWeight: FontWeight.bold,
                fontFamily: AppTypography.fontLatin,
                height: 1.5,
              ),
            ),
          ],
          if (feedback.sampleAnswers.isNotEmpty) ...[
            const SizedBox(height: 10),
            const Text(
              'جواب نموذجي:',
              style: TextStyle(color: AppColors.textSecondary, fontSize: 11),
            ),
            const SizedBox(height: 4),
            for (final sample in feedback.sampleAnswers)
              Padding(
                padding: const EdgeInsets.only(bottom: 3),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      '• ',
                      style: TextStyle(
                        color: AppColors.textWhite,
                        fontSize: 12,
                        fontFamily: AppTypography.fontLatin,
                        height: 1.4,
                      ),
                    ),
                    Expanded(
                      child: TappableEnglishText(
                        text: sample,
                        tapKeyPrefix: 'sample-word',
                        style: const TextStyle(
                          color: AppColors.textWhite,
                          fontSize: 12,
                          fontFamily: AppTypography.fontLatin,
                          height: 1.4,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ],
      ),
    );
  }
}
