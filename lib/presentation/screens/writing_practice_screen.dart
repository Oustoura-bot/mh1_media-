import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../core/enums/cefr_level.dart';
import '../../core/services/paragraph_evaluator.dart';
import '../../core/theme/app_theme.dart';
import '../../data/datasources/local/content/paragraph_types_data.dart';
import '../../data/datasources/local/content/paragraph_writing_data.dart';
import '../../data/repositories/user_session_repository.dart';
import '../../data/repositories/writing_notebook_repository.dart';
import '../../domain/models/writing_models.dart';
import '../widgets/custom_top_bar.dart';

/// «كتابة فقرة»: المتعلم كيتعلم كيفاش يكتب فقرة من كل نوع (حجاجية، وصفية،
/// سردية، تفسيرية، رأي)، ومن بعد كيكتب فقرة كاملة على تمرين، والتصحيح كيتم
/// محلياً (بلا إنترنت وبلا أي API) وكيتحقق من بنية النوع، وكل فقرة كتتسجل
/// فدفتر.
///
/// الشاشة كتبنى كاملة على التصميم اللي كاين: نفس الألوان (`AppColors`)، نفس
/// البطاقات، نفس الشريط العلوي. ما كتزيدش أي عنصر برا هاد اللغة البصرية.
class WritingPracticeScreen extends StatefulWidget {
  const WritingPracticeScreen({super.key});

  @override
  State<WritingPracticeScreen> createState() => _WritingPracticeScreenState();
}

class _WritingPracticeScreenState extends State<WritingPracticeScreen> {
  final TextEditingController _controller = TextEditingController();
  final WritingNotebookRepository _notebook = WritingNotebookRepository();
  final UserSessionRepository _session = UserSessionRepository();

  CefrLevel _level = CefrLevel.a1;

  /// «أنواع الفقرات» (الافتراضي) ولا «مواضيع بالمستوى».
  bool _typesMode = true;

  /// النوع المختار فهاد اللحظة.
  ParagraphType _type = ParagraphTypesData.defaultType;

  /// التمرين المختار داخل النوع.
  int _exerciseIndex = 0;

  /// الموضوع المختار داخل المستوى (0 حتى 9) — وضع «مواضيع بالمستوى».
  int _topicIndex = 0;
  ParagraphEvaluation? _evaluation;
  bool _saved = false;
  bool _loading = true;
  String _userId = 'user_guest_01';
  List<WritingNotebookEntry> _entries = const [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  // ------------------------------------------------------------ الاختيارات

  List<ParagraphTask> get _exercises =>
      ParagraphTypesData.exercisesFor(_type);

  ParagraphTask? get _exercise {
    final list = _exercises;
    if (list.isEmpty) return null;
    final index = _exerciseIndex < 0
        ? 0
        : (_exerciseIndex >= list.length ? list.length - 1 : _exerciseIndex);
    return list[index];
  }

  List<ParagraphTask> get _topics =>
      ParagraphWritingData.topicsForLevel(_level);

  ParagraphTask? get _task {
    final topics = _topics;
    if (topics.isEmpty) return null;
    final index = _topicIndex < 0
        ? 0
        : (_topicIndex >= topics.length ? topics.length - 1 : _topicIndex);
    return topics[index];
  }

  /// الموضوع اللي كيتكتب عليه دابا (حسب الوضع).
  ParagraphTask? get _activeTask => _typesMode ? _exercise : _task;

  Future<void> _load() async {
    var userId = 'user_guest_01';
    var level = CefrLevel.a1;
    try {
      final profile = await _session.getUserProfile();
      userId = profile.id;
      level = _levelInRange(profile.currentCefr);
    } catch (_) {
      // بلا بروفايل (ولا تخزين خايب): كنبداو من A1 وكنخليو الدفتر ديال الضيف.
    }
    final entries = await _notebook.entries(userId);
    if (!mounted) return;
    setState(() {
      _userId = userId;
      _level = level;
      _exerciseIndex = _closestExerciseIndex(level);
      _entries = entries;
      _loading = false;
    });
  }

  /// التمرين اللي كيبدا بيه: اللي فمستوى المتعلم، ولا الأول.
  int _closestExerciseIndex(CefrLevel level) {
    final list = ParagraphTypesData.exercisesFor(_type);
    for (var i = 0; i < list.length; i++) {
      if (list[i].level == level) return i;
    }
    return 0;
  }

  /// C2 ما عندوش موضوع دابا، و Pre-A1 كيبدا من A1.
  CefrLevel _levelInRange(CefrLevel level) {
    if (ParagraphWritingData.levels.contains(level)) return level;
    if (level.isHigherOrEqual(CefrLevel.c1)) return CefrLevel.c1;
    return CefrLevel.a1;
  }

  void _selectMode(bool typesMode) {
    if (_typesMode == typesMode) return;
    setState(() {
      _typesMode = typesMode;
      _evaluation = null;
      _saved = false;
    });
  }

  void _selectType(ParagraphType type) {
    if (_type.code == type.code) return;
    setState(() {
      _type = type;
      _exerciseIndex = _closestExerciseIndex(_level);
      _evaluation = null;
      _saved = false;
    });
  }

  void _selectExercise(int index) {
    if (_exerciseIndex == index) return;
    setState(() {
      _exerciseIndex = index;
      _evaluation = null;
      _saved = false;
    });
  }

  void _selectLevel(CefrLevel level) {
    if (_level == level) return;
    setState(() {
      _level = level;
      _topicIndex = 0;
      _evaluation = null;
      _saved = false;
    });
  }

  void _selectTopic(int index) {
    if (_topicIndex == index) return;
    setState(() {
      _topicIndex = index;
      _evaluation = null;
      _saved = false;
    });
  }

  void _insertWord(String word) {
    final current = _controller.text;
    final needsSpace = current.isNotEmpty && !current.endsWith(' ');
    _controller.text = needsSpace ? '$current $word ' : '$current$word ';
    _controller.selection = TextSelection.collapsed(
      offset: _controller.text.length,
    );
    setState(() {});
  }

  void _evaluate() {
    final task = _activeTask;
    if (task == null) return;
    setState(() {
      _evaluation = ParagraphEvaluator.evaluate(
        task: task,
        text: _controller.text,
      );
      _saved = false;
    });
  }

  Future<void> _saveToNotebook() async {
    final task = _activeTask;
    final evaluation = _evaluation;
    if (task == null || evaluation == null || evaluation.isEmpty) return;
    final entry = WritingNotebookEntry(
      id: 'wr_${DateTime.now().microsecondsSinceEpoch}',
      taskId: task.id,
      level: task.levelCode,
      type: task.type?.code ?? '',
      text: _controller.text.trim(),
      wordCount: evaluation.wordCount,
      sentenceCount: evaluation.sentenceCount,
      score: task.type != null
          ? evaluation.structurePercent / 100
          : evaluation.score,
      createdAt: DateTime.now(),
    );
    final updated = await _notebook.add(userId: _userId, entry: entry);
    if (!mounted) return;
    setState(() {
      _entries = updated;
      _saved = true;
    });
  }

  void _startNewParagraph() {
    setState(() {
      _controller.clear();
      _evaluation = null;
      _saved = false;
    });
  }

  // ---------------------------------------------------------------- البناء

  @override
  Widget build(BuildContext context) {
    final task = _activeTask;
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
        child: _loading
            ? const Center(
                child: CircularProgressIndicator(color: AppColors.primary),
              )
            : ListView(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
                children: [
                  Text(
                    'كتابة فقرة',
                    style: AppTypography.title.copyWith(
                      fontSize: 21,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    _typesMode
                        ? 'اختار نوع الفقرة، اقرا البنية والروابط والفقرة '
                            'النموذجية، ومن بعد كتب فقرة من نفس النوع. التصحيح '
                            'كيتحقق من بنية النوع بلا إنترنت.'
                        : 'كتب 4 حتى 6 جمل بالإنجليزية على موضوع ديال مستواك. '
                            'التصحيح كيتدار فالهاتف بلا إنترنت، وكل فقرة '
                            'كتتسجل فدفترك.',
                    style: AppTypography.caption.copyWith(height: 1.5),
                  ),
                  const SizedBox(height: 12),
                  _buildModeSwitch(),
                  const SizedBox(height: 12),
                  if (_typesMode) ...[
                    _buildTypeChips(),
                    const SizedBox(height: 12),
                    _buildTypeCard(_type),
                    const SizedBox(height: 12),
                    _buildExercisePicker(),
                    const SizedBox(height: 12),
                  ] else ...[
                    _buildLevelFilters(),
                    const SizedBox(height: 10),
                    _buildTopicPicker(),
                    const SizedBox(height: 14),
                  ],
                  if (task == null)
                    const AppEmptyState(
                      textArabic: 'ما كاين حتى موضوع لهاد المستوى',
                      textEnglish: 'No writing topic for this level yet',
                    )
                  else ...[
                    _buildTaskCard(task),
                    const SizedBox(height: 12),
                    if (!_typesMode) ...[
                      _buildTemplateCard(task),
                      const SizedBox(height: 12),
                    ],
                    _buildWordsCard(task),
                    const SizedBox(height: 12),
                    _buildEditor(task),
                    const SizedBox(height: 12),
                    if (_evaluation != null) ...[
                      _buildEvaluationCard(task, _evaluation!),
                      const SizedBox(height: 12),
                      if (!_typesMode && task.modelParagraph.isNotEmpty) ...[
                        _buildModelCard(task),
                        const SizedBox(height: 12),
                      ],
                    ],
                  ],
                  _buildNotebookCard(),
                ],
              ),
      ),
    );
  }

  // ----------------------------------------------------------- وضع الشاشة

  Widget _buildModeSwitch() {
    return Row(
      children: [
        Expanded(
          child: _modeButton(
            key: const Key('writing-mode-types'),
            label: 'أنواع الفقرات',
            selected: _typesMode,
            onTap: () => _selectMode(true),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: _modeButton(
            key: const Key('writing-mode-levels'),
            label: 'مواضيع بالمستوى',
            selected: !_typesMode,
            onTap: () => _selectMode(false),
          ),
        ),
      ],
    );
  }

  Widget _modeButton({
    required Key key,
    required String label,
    required bool selected,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      key: key,
      onTap: onTap,
      child: Container(
        height: 34,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: selected ? AppColors.primaryTurquoiseGlow : AppColors.surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: selected ? AppColors.primary : AppColors.border,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: selected ? AppColors.primary : AppColors.textSecondary,
            fontSize: 11.5,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }

  // -------------------------------------------------------------- الأنواع

  Widget _buildTypeChips() {
    return SizedBox(
      height: 32,
      child: ListView(
        key: const Key('writing-type-chips'),
        scrollDirection: Axis.horizontal,
        children: [
          for (var i = 0; i < ParagraphTypesData.types.length; i++) ...[
            if (i != 0) const SizedBox(width: 6),
            _typeChip(ParagraphTypesData.types[i]),
          ],
        ],
      ),
    );
  }

  Widget _typeChip(ParagraphType type) {
    final selected = _type.code == type.code;
    return GestureDetector(
      onTap: () => _selectType(type),
      child: Container(
        key: Key('writing-type-${type.code}'),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
        decoration: BoxDecoration(
          color: selected ? AppColors.primary : AppColors.surface,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: selected ? AppColors.primary : AppColors.border,
          ),
        ),
        child: Text(
          type.labelAr,
          style: TextStyle(
            color: selected ? AppColors.background : AppColors.textSecondary,
            fontSize: 11.5,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }

  /// درس النوع: البنية، الروابط، الفقرة النموذجية، والأخطاء الشائعة.
  Widget _buildTypeCard(ParagraphType type) {
    return Container(
      key: const Key('writing-type-card'),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: AppColors.borderTurquoise),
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
                child: const Icon(Icons.school_rounded,
                    color: AppColors.primary, size: 16),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  'كيفاش تكتب فقرة ${type.labelAr}',
                  style: const TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              _typeBadge(type),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            type.descAr,
            style: const TextStyle(
              color: AppColors.textSecondary,
              fontSize: 11.5,
              height: 1.6,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            type.whenAr,
            style: const TextStyle(
              color: AppColors.textSecondary,
              fontSize: 10.5,
              height: 1.55,
            ),
          ),
          const SizedBox(height: 12),
          _sectionTitle('البنية', 'كل خطوة = جملة وحدة بالإنجليزية'),
          const SizedBox(height: 8),
          for (var i = 0; i < type.structure.length; i++)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 20,
                    height: 20,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: AppColors.primaryTurquoiseGlow,
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(color: AppColors.borderTurquoise),
                    ),
                    child: Text(
                      '${i + 1}',
                      style: const TextStyle(
                        color: AppColors.primary,
                        fontSize: 10.5,
                        fontWeight: FontWeight.bold,
                        fontFamily: AppTypography.fontLatin,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          type.structure[i].labelAr,
                          style: const TextStyle(
                            color: AppColors.textPrimary,
                            fontSize: 11.5,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          type.structure[i].hintAr,
                          style: const TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: 10.5,
                            height: 1.5,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          const Divider(color: AppColors.border, height: 18),
          _sectionTitle('الروابط', 'دوس على الرابط باش يتزاد فالنص'),
          const SizedBox(height: 8),
          for (final group in type.connectorGroups)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    group.labelAr,
                    style: const TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 1),
                  Text(
                    group.hintAr,
                    style: const TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 10,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: [
                      for (final item in group.items) _linkChip(item),
                    ],
                  ),
                ],
              ),
            ),
          const Divider(color: AppColors.border, height: 18),
          _sectionTitle('فقرة نموذجية', type.modelTitleAr),
          const SizedBox(height: 8),
          for (final sentence in type.modelParagraph)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    sentence.en,
                    textDirection: TextDirection.ltr,
                    textAlign: TextAlign.left,
                    style: const TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 12,
                      height: 1.5,
                      fontFamily: AppTypography.fontLatin,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    sentence.ar,
                    style: const TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 10.5,
                      height: 1.5,
                    ),
                  ),
                ],
              ),
            ),
          if (type.mistakesAr.isNotEmpty) ...[
            const Divider(color: AppColors.border, height: 18),
            _sectionTitle('أخطاء شائعة', 'تجنبهم فهاد النوع'),
            const SizedBox(height: 8),
            for (final mistake in type.mistakesAr)
              Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(Icons.error_outline_rounded,
                        color: AppColors.alert, size: 14),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        mistake,
                        style: const TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 10.5,
                          height: 1.5,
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

  Widget _sectionTitle(String title, String subtitle) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            color: AppColors.textPrimary,
            fontSize: 12.5,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          subtitle,
          style: const TextStyle(
            color: AppColors.textSecondary,
            fontSize: 10,
            height: 1.4,
          ),
        ),
      ],
    );
  }

  Widget _typeBadge(ParagraphType type) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: AppColors.surfaceLight,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.border),
      ),
      child: Text(
        type.labelAr,
        style: const TextStyle(
          color: AppColors.textSecondary,
          fontSize: 10,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  /// تمارين النوع: كل واحد عندو موضوع ومستوى.
  Widget _buildExercisePicker() {
    final exercises = _exercises;
    if (exercises.isEmpty) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'تمارين',
          style: TextStyle(
            color: AppColors.textPrimary,
            fontSize: 12.5,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 6),
        SizedBox(
          height: 32,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: exercises.length,
            separatorBuilder: (_, __) => const SizedBox(width: 6),
            itemBuilder: (context, index) {
              final exercise = exercises[index];
              final selected = index == _exerciseIndex;
              return GestureDetector(
                onTap: () => _selectExercise(index),
                child: Container(
                  key: Key('writing-exercise-$index'),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                  decoration: BoxDecoration(
                    color: selected
                        ? AppColors.primaryTurquoiseGlow
                        : AppColors.surface,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: selected ? AppColors.primary : AppColors.border,
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        exercise.levelCode,
                        style: TextStyle(
                          color: selected
                              ? AppColors.primary
                              : AppColors.textSecondary,
                          fontSize: 9.5,
                          fontWeight: FontWeight.bold,
                          fontFamily: AppTypography.fontLatin,
                        ),
                      ),
                      const SizedBox(width: 6),
                      Text(
                        exercise.titleShortAr,
                        style: TextStyle(
                          color: selected
                              ? AppColors.textPrimary
                              : AppColors.textSecondary,
                          fontSize: 11,
                          fontWeight:
                              selected ? FontWeight.bold : FontWeight.normal,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  // ---------------------------------------------------------------- المستوى

  Widget _buildLevelFilters() {
    return SizedBox(
      height: 32,
      child: ListView(
        scrollDirection: Axis.horizontal,
        children: [
          for (final level in ParagraphWritingData.levels) ...[
            if (level != ParagraphWritingData.levels.first)
              const SizedBox(width: 6),
            _levelChip(level),
          ],
        ],
      ),
    );
  }

  /// ليستة المواضيع ديال المستوى المختار: 10 مواضيع، وكل واحد كيتحفظ بوحدو.
  Widget _buildTopicPicker() {
    final topics = _topics;
    if (topics.isEmpty) return const SizedBox.shrink();
    return SizedBox(
      height: 30,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: topics.length,
        separatorBuilder: (_, __) => const SizedBox(width: 6),
        itemBuilder: (context, index) {
          final task = topics[index];
          final selected = index == _topicIndex;
          return GestureDetector(
            onTap: () => _selectTopic(index),
            child: Container(
              key: Key('writing-topic-$index'),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
              decoration: BoxDecoration(
                color: selected
                    ? AppColors.primaryTurquoiseGlow
                    : AppColors.surface,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: selected ? AppColors.primary : AppColors.border,
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    '${index + 1}',
                    style: TextStyle(
                      color: selected
                          ? AppColors.primary
                          : AppColors.textSecondary,
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                      fontFamily: AppTypography.fontLatin,
                    ),
                  ),
                  const SizedBox(width: 5),
                  Text(
                    task.titleShortAr,
                    style: TextStyle(
                      color: selected
                          ? AppColors.textPrimary
                          : AppColors.textSecondary,
                      fontSize: 11,
                      fontWeight:
                          selected ? FontWeight.bold : FontWeight.normal,
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _levelChip(CefrLevel level) {
    final selected = _level == level;
    return GestureDetector(
      onTap: () => _selectLevel(level),
      child: Container(
        key: Key('writing-level-${level.code}'),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
        decoration: BoxDecoration(
          color: selected ? AppColors.primary : AppColors.surface,
          borderRadius: BorderRadius.circular(AppDimens.radiusDialog),
          border: Border.all(
            color: selected ? AppColors.primary : AppColors.border,
          ),
        ),
        child: Text(
          level.code,
          style: TextStyle(
            color: selected ? AppColors.background : AppColors.textSecondary,
            fontSize: 12,
            fontWeight: FontWeight.bold,
            fontFamily: AppTypography.fontLatin,
          ),
        ),
      ),
    );
  }

  Widget _levelBadge(String code) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: AppColors.primaryTurquoiseGlow,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.borderTurquoise),
      ),
      child: Text(
        code,
        style: const TextStyle(
          color: AppColors.primary,
          fontSize: 10.5,
          fontWeight: FontWeight.bold,
          fontFamily: AppTypography.fontLatin,
        ),
      ),
    );
  }

  // ------------------------------------------------------------- الموضوع

  Widget _buildTaskCard(ParagraphTask task) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: AppColors.borderTurquoise),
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
                child: const Icon(Icons.edit_note_rounded,
                    color: AppColors.primary, size: 17),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  task.topicAr,
                  style: const TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    height: 1.4,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              if (task.type != null) ...[
                _typeBadge(task.type!),
                const SizedBox(width: 4),
              ],
              _levelBadge(task.levelCode),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            task.topicEn,
            textDirection: TextDirection.ltr,
            textAlign: TextAlign.left,
            style: const TextStyle(
              color: AppColors.textSecondary,
              fontSize: 11.5,
              fontFamily: AppTypography.fontLatin,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            task.guideAr,
            style: const TextStyle(
              color: AppColors.textSecondary,
              fontSize: 11.5,
              height: 1.6,
            ),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              _metaChip(Icons.format_list_numbered_rounded, task.sentenceRangeAr),
              _metaChip(Icons.text_fields_rounded, task.wordRangeAr),
              _metaChip(Icons.link_rounded,
                  '${task.minLinkWords} روابط على الأقل'),
            ],
          ),
        ],
      ),
    );
  }

  Widget _metaChip(IconData icon, String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: AppColors.surfaceLight,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: AppColors.textSecondary, size: 12),
          const SizedBox(width: 4),
          Text(
            label,
            style: const TextStyle(
              color: AppColors.textSecondary,
              fontSize: 10.5,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  // -------------------------------------------------------------- القالب

  Widget _buildTemplateCard(ParagraphTask task) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppDimens.radiusCard),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'القالب ديال الفقرة',
            style: TextStyle(
              color: AppColors.textPrimary,
              fontSize: 13,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 4),
          const Text(
            'تبع هاد الترتيب: كل خطوة = جملة وحدة بالإنجليزية.',
            style: TextStyle(color: AppColors.textSecondary, fontSize: 10.5),
          ),
          const SizedBox(height: 10),
          for (var i = 0; i < task.steps.length; i++)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 20,
                    height: 20,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: AppColors.primaryTurquoiseGlow,
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(color: AppColors.borderTurquoise),
                    ),
                    child: Text(
                      '${i + 1}',
                      style: const TextStyle(
                        color: AppColors.primary,
                        fontSize: 10.5,
                        fontWeight: FontWeight.bold,
                        fontFamily: AppTypography.fontLatin,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          task.steps[i].labelAr,
                          style: const TextStyle(
                            color: AppColors.textPrimary,
                            fontSize: 11.5,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          task.steps[i].hintAr,
                          style: const TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: 10.5,
                            height: 1.5,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  // -------------------------------------------------------------- الكلمات

  Widget _buildWordsCard(ParagraphTask task) {
    final showConnectors = task.type == null;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppDimens.radiusCard),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            task.type == null ? 'كلمات المستوى' : 'كلمات مفيدة',
            style: const TextStyle(
              color: AppColors.textPrimary,
              fontSize: 13,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            task.minKeyWords > 0
                ? 'استعمل على الأقل ${task.minKeyWords} من هاد الكلمات (دوس على '
                    'الكلمة باش تزيدها فالنص).'
                : 'كلمات كتعاونك فالموضوع (دوس على الكلمة باش تزيدها فالنص). '
                    'ماشي إجبارية.',
            style: AppTypography.caption.copyWith(
              fontSize: 10.5,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              for (final word in task.keyWords) _wordChip(word),
            ],
          ),
          if (showConnectors) ...[
            const SizedBox(height: 12),
            const Text(
              'روابط الربط',
              style: TextStyle(
                color: AppColors.textPrimary,
                fontSize: 12,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 6),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                for (final link in task.linkWords) _linkChip(link),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _wordChip(String word) {
    return GestureDetector(
      onTap: () => _insertWord(word),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(
          color: AppColors.surfaceLight,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: AppColors.border),
        ),
        child: Text(
          word,
          style: const TextStyle(
            color: AppColors.textPrimary,
            fontSize: 11,
            fontFamily: AppTypography.fontLatin,
          ),
        ),
      ),
    );
  }

  Widget _linkChip(String link) {
    return GestureDetector(
      onTap: () => _insertWord(link),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(
          color: AppColors.primaryTurquoiseGlow,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: AppColors.borderTurquoise),
        ),
        child: Text(
          link,
          textDirection: TextDirection.ltr,
          style: const TextStyle(
            color: AppColors.primary,
            fontSize: 11,
            fontWeight: FontWeight.bold,
            fontFamily: AppTypography.fontLatin,
          ),
        ),
      ),
    );
  }

  // -------------------------------------------------------------- الكتابة

  Widget _buildEditor(ParagraphTask task) {
    final words = ParagraphEvaluator.words(_controller.text).length;
    final sentences = ParagraphEvaluator.sentences(_controller.text).length;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TextField(
          key: const Key('writing-input'),
          controller: _controller,
          maxLines: 9,
          minLines: 7,
          textDirection: TextDirection.ltr,
          textAlign: TextAlign.left,
          keyboardType: TextInputType.multiline,
          onChanged: (_) => setState(() {}),
          style: const TextStyle(
            color: AppColors.textPrimary,
            fontSize: 13,
            height: 1.6,
            fontFamily: AppTypography.fontLatin,
          ),
          decoration: const InputDecoration(
            hintText: 'Write your paragraph here…',
            hintTextDirection: TextDirection.ltr,
            hintStyle: TextStyle(
              color: AppColors.textSecondary,
              fontSize: 12,
              fontFamily: AppTypography.fontLatin,
            ),
          ),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Text(
              ParagraphEvaluator.wordsLabelAr(words),
              style: const TextStyle(
                color: AppColors.textSecondary,
                fontSize: 11,
                fontFamily: AppTypography.fontLatin,
              ),
            ),
            const SizedBox(width: 12),
            Text(
              ParagraphEvaluator.sentencesLabelAr(sentences),
              style: const TextStyle(
                color: AppColors.textSecondary,
                fontSize: 11,
                fontFamily: AppTypography.fontLatin,
              ),
            ),
            const Spacer(),
            Text(
              'الهدف: ${task.sentenceRangeAr}',
              style: const TextStyle(
                color: AppColors.textSecondary,
                fontSize: 10.5,
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            key: const Key('writing-correct'),
            onPressed: _evaluate,
            child: const Text('صحّح الفقرة'),
          ),
        ),
      ],
    );
  }

  // ------------------------------------------------------------ التصحيح

  Widget _buildEvaluationCard(ParagraphTask task, ParagraphEvaluation evaluation) {
    final isTyped = task.type != null;
    final passed = evaluation.checks.length - evaluation.failedChecks.length;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppDimens.radiusCard),
        border: Border.all(
          color: evaluation.failedChecks.isEmpty
              ? AppColors.primaryTurquoise
              : AppColors.border,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  isTyped ? 'ملاحظات على البنية والروابط' : 'التصحيح',
                  style: const TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              if (isTyped)
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    const Text(
                      'بنية النوع',
                      style: TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 9,
                      ),
                    ),
                    Text(
                      '${evaluation.structurePassed}/${evaluation.structureTotal}',
                      style: TextStyle(
                        color: evaluation.structurePassed ==
                                evaluation.structureTotal
                            ? AppColors.primary
                            : AppColors.alert,
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                        fontFamily: AppTypography.fontLatin,
                      ),
                    ),
                  ],
                )
              else
                Text(
                  '${evaluation.percent}٪',
                  style: TextStyle(
                    color: evaluation.percent >= 70
                        ? AppColors.primary
                        : AppColors.alert,
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    fontFamily: AppTypography.fontLatin,
                  ),
                ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            isTyped
                ? '${ParagraphEvaluator.wordsLabelAr(evaluation.wordCount)} · '
                    '${ParagraphEvaluator.sentencesLabelAr(evaluation.sentenceCount)} · '
                    'الشكل: ${evaluation.formPassed}/${evaluation.formTotal} · '
                    'النوع: ${evaluation.structurePassed}/${evaluation.structureTotal}'
                : '${ParagraphEvaluator.wordsLabelAr(evaluation.wordCount)} · '
                    '${ParagraphEvaluator.sentencesLabelAr(evaluation.sentenceCount)} · '
                    '$passed من ${evaluation.checks.length} فحوصات',
            style: const TextStyle(
              color: AppColors.textSecondary,
              fontSize: 10.5,
            ),
          ),
          if (isTyped) ...[
            const SizedBox(height: 6),
            const Text(
              'هادي ملاحظات على البنية والروابط (واش كتبت الخطوات)، ماشي نقطة '
              'على جودة الأفكار — المحتوى كيتقيم من عند الأستاذ.',
              style: TextStyle(
                color: AppColors.textSecondary,
                fontSize: 10,
                height: 1.5,
              ),
            ),
          ],
          const SizedBox(height: 10),
          Text(
            evaluation.summaryAr,
            style: const TextStyle(
              color: AppColors.textPrimary,
              fontSize: 11.5,
              height: 1.6,
            ),
          ),
          const SizedBox(height: 12),
          for (final check in evaluation.checks)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    check.passed
                        ? Icons.check_circle_rounded
                        : Icons.cancel_rounded,
                    size: 16,
                    color: check.passed ? AppColors.primary : AppColors.alert,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          check.labelAr,
                          style: TextStyle(
                            color: check.passed
                                ? AppColors.textPrimary
                                : AppColors.alert,
                            fontSize: 11.5,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          check.detailAr,
                          style: const TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: 10.5,
                            height: 1.5,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          const SizedBox(height: 4),
          Text(
            ParagraphEvaluator.disclaimerAr,
            style: const TextStyle(
              color: AppColors.textSecondary,
              fontSize: 10,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: ElevatedButton(
                  key: const Key('writing-save'),
                  onPressed: evaluation.isEmpty || _saved ? null : _saveToNotebook,
                  child: Text(_saved ? 'تسجلت فالدفتر ✓' : 'زيدها فالدفتر'),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: OutlinedButton(
                  onPressed: _startNewParagraph,
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size.fromHeight(AppDimens.minTouchTarget),
                    side: const BorderSide(color: AppColors.border),
                    shape: RoundedRectangleBorder(
                      borderRadius:
                          BorderRadius.circular(AppDimens.radiusButton),
                    ),
                  ),
                  child: const Text(
                    'فقرة جديدة',
                    style: TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // --------------------------------------------------- الفقرة النموذجية

  Widget _buildModelCard(ParagraphTask task) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppDimens.radiusCard),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'فقرة نموذجية',
            style: TextStyle(
              color: AppColors.textPrimary,
              fontSize: 13,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 4),
          const Text(
            'قارنها بالفقرة ديالك: نفس القالب، نفس الكلمات، وروابط الربط.',
            style: TextStyle(color: AppColors.textSecondary, fontSize: 10.5),
          ),
          const SizedBox(height: 10),
          for (final sentence in task.modelParagraph)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    sentence.en,
                    textDirection: TextDirection.ltr,
                    textAlign: TextAlign.left,
                    style: const TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 12,
                      height: 1.5,
                      fontFamily: AppTypography.fontLatin,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    sentence.ar,
                    style: const TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 10.5,
                      height: 1.5,
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  // -------------------------------------------------------------- الدفتر

  Widget _buildNotebookCard() {
    final byLevel = <String, List<WritingNotebookEntry>>{};
    final byType = <String, List<WritingNotebookEntry>>{};
    for (final entry in _entries) {
      byLevel.putIfAbsent(entry.level, () => []).add(entry);
      if (entry.type.isNotEmpty) {
        byType.putIfAbsent(entry.type, () => []).add(entry);
      }
    }

    return Container(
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
                  'الدفتر',
                  style: TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 13.5,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              Text(
                '${_entries.length} فقرة',
                style: const TextStyle(
                  color: AppColors.primary,
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          if (_entries.isEmpty)
            const Text(
              'مازال ما سجلت حتى فقرة. كتب فقرة، صححها، ومن بعد دوس على '
              '«زيدها فالدفتر» باش تشوف تقدمك من نوع لنوع ومن مستوى لمستوى.',
              style: TextStyle(
                color: AppColors.textSecondary,
                fontSize: 11,
                height: 1.6,
              ),
            )
          else ...[
            for (final level in ParagraphWritingData.levels)
              if (byLevel[level.code] != null)
                Padding(
                  padding: const EdgeInsets.only(bottom: 6),
                  child: Row(
                    children: [
                      _levelBadge(level.code),
                      const SizedBox(width: 8),
                      Text(
                        '${byLevel[level.code]!.length} فقرة',
                        style: const TextStyle(
                          color: AppColors.textPrimary,
                          fontSize: 11,
                        ),
                      ),
                      const Spacer(),
                      Text(
                        'أحسن نتيجة: ${_bestPercent(byLevel[level.code]!)}٪',
                        style: const TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 10.5,
                        ),
                      ),
                    ],
                  ),
                ),
            for (final type in ParagraphTypesData.types)
              if (byType[type.code] != null)
                Padding(
                  padding: const EdgeInsets.only(bottom: 6),
                  child: Row(
                    children: [
                      _typeBadge(type),
                      const SizedBox(width: 8),
                      Text(
                        '${byType[type.code]!.length} فقرة',
                        style: const TextStyle(
                          color: AppColors.textPrimary,
                          fontSize: 11,
                        ),
                      ),
                      const Spacer(),
                      Text(
                        'أحسن نتيجة: ${_bestPercent(byType[type.code]!)}٪',
                        style: const TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 10.5,
                        ),
                      ),
                    ],
                  ),
                ),
            const Divider(color: AppColors.border, height: 18),
            for (final entry in _entries.take(5))
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        _levelBadge(entry.level),
                        if (entry.type.isNotEmpty) ...[
                          const SizedBox(width: 4),
                          _typeBadge(
                            ParagraphTypesData.byCode(entry.type) ??
                                ParagraphTypesData.defaultType,
                          ),
                        ],
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            '${ParagraphEvaluator.wordsLabelAr(entry.wordCount)} · '
                            '${ParagraphEvaluator.sentencesLabelAr(entry.sentenceCount)}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: AppColors.textSecondary,
                              fontSize: 10.5,
                            ),
                          ),
                        ),
                        Text(
                          '${entry.percent}٪',
                          style: const TextStyle(
                            color: AppColors.primary,
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                            fontFamily: AppTypography.fontLatin,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          _formatDate(entry.createdAt),
                          style: const TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: 10,
                            fontFamily: AppTypography.fontLatin,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      entry.text,
                      textDirection: TextDirection.ltr,
                      textAlign: TextAlign.left,
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: 11,
                        height: 1.5,
                        fontFamily: AppTypography.fontLatin,
                      ),
                    ),
                  ],
                ),
              ),
            if (_entries.length > 5)
              Text(
                'و${_entries.length - 5} فقرة أخرى فالدفتر.',
                style: const TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 10.5,
                ),
              ),
          ],
        ],
      ),
    );
  }

  int _bestPercent(List<WritingNotebookEntry> entries) {
    var best = 0;
    for (final entry in entries) {
      if (entry.percent > best) best = entry.percent;
    }
    return best;
  }

  String _formatDate(DateTime date) {
    final day = date.day.toString().padLeft(2, '0');
    final month = date.month.toString().padLeft(2, '0');
    return '$day/$month/${date.year}';
  }
}
