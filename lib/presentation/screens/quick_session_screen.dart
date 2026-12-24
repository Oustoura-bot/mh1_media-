import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/services/day_completion_service.dart';
import '../../core/services/lesson_lookup.dart';
import '../../core/services/offline_tts_service.dart';
import '../../core/services/quick_session_builder.dart';
import '../../core/services/sound_effects_service.dart';
import '../../core/services/study_reminder_coordinator.dart';
import '../../core/theme/app_theme.dart';
import '../../data/datasources/local/content/comprehensive_curriculum_data.dart';
import '../../data/repositories/user_session_repository.dart';
import '../providers/leitner_provider.dart';
import '../providers/plan_revision_provider.dart';
import '../providers/selected_lesson_provider.dart';
import '../widgets/custom_top_bar.dart';

/// جلسة «5 دقايق»: نسخة مصغرة من درس اليوم (4 كلمات و3 أسئلة).
///
/// الفكرة: النهار المزدحم ما يخسّرش السلسلة. الجلسة كتستعمل نفس كلمات درس
/// اليوم، وكتسجل اليوم كامل بحال الجلسة العادية (DayCompletionService)،
/// وكتزيد كلمات الدرس لجدول المراجعة.
class QuickSessionScreen extends ConsumerStatefulWidget {
  const QuickSessionScreen({super.key, this.lessonId});

  /// إلا ما تعطاش، كناخدو درس اليوم من `selectedLessonIdProvider`.
  final String? lessonId;

  @override
  ConsumerState<QuickSessionScreen> createState() => _QuickSessionScreenState();
}

enum _QuickPhase { intro, word, question, done }

class _QuickSessionScreenState extends ConsumerState<QuickSessionScreen> {
  final OfflineTtsService _tts = OfflineTtsService();

  QuickSessionPlan? _plan;
  _QuickPhase _phase = _QuickPhase.intro;
  int _wordIndex = 0;
  int _questionIndex = 0;
  int? _selectedOption;
  int _correctAnswers = 0;
  bool _showMeaning = false;
  bool _saving = false;
  bool _saved = false;
  String? _saveError;
  int? _nextActiveDay;

  @override
  void initState() {
    super.initState();
    final id = widget.lessonId ?? ref.read(selectedLessonIdProvider);
    final CurriculumLessonData? lesson = LessonLookup.findById(id);
    if (lesson == null) return;
    _plan = QuickSessionBuilder.build(lesson: lesson);
  }

  @override
  void dispose() {
    _tts.stop();
    super.dispose();
  }

  /// مؤثر صوتي: إلا ما كانش الصوت متاح (اختبارات، هاتف صامت) ما كيوقع والو.
  void _effect(Future<void> Function() run) {
    run().catchError((Object _) {});
  }

  Future<void> _speak(String text) async {
    if (text.trim().isEmpty) return;
    try {
      await _tts.speak(text);
    } catch (_) {
      // بلا محرك نطق (اختبارات، ولا هاتف بلا TTS): ما كاين ما نديرو.
    }
  }

  void _start() {
    setState(() {
      _phase = _QuickPhase.word;
      _wordIndex = 0;
      _showMeaning = false;
    });
  }

  void _nextWord() {
    final plan = _plan;
    if (plan == null) return;
    if (_wordIndex + 1 < plan.words.length) {
      setState(() {
        _wordIndex++;
        _showMeaning = false;
      });
      return;
    }
    setState(() {
      _phase = _QuickPhase.question;
      _questionIndex = 0;
      _selectedOption = null;
    });
  }

  void _answer(int index) {
    if (_selectedOption != null) return;
    final plan = _plan;
    if (plan == null) return;
    final question = plan.questions[_questionIndex];
    final correct = question.isCorrect(index);
    if (correct) {
      _correctAnswers++;
      _effect(() => SoundEffectsService.instance.correct());
    } else {
      _effect(() => SoundEffectsService.instance.wrong());
    }
    setState(() => _selectedOption = index);
  }

  Future<void> _nextQuestion() async {
    final plan = _plan;
    if (plan == null) return;
    if (_questionIndex + 1 < plan.questions.length) {
      setState(() {
        _questionIndex++;
        _selectedOption = null;
      });
      return;
    }
    setState(() {
      _phase = _QuickPhase.done;
      _saving = true;
    });
    await _finish();
  }

  /// تسجيل اليوم كامل: نفس الخدمة اللي كتستعملها الجلسة العادية، غير بـ5 دقايق.
  Future<void> _finish() async {
    final plan = _plan;
    if (plan == null) return;
    String? error;
    int? nextDay;
    try {
      final repo = UserSessionRepository();
      final userId = await repo.getActiveUserId();
      final state = await repo.getUserLearningState();
      final outcome = await DayCompletionService().completeDay(
        userId: userId,
        dayNumber: state.currentActiveDay,
        lessonId: plan.lessonId,
        minutes: QuickSessionPlan.minutes,
      );
      error = outcome.errorMessage;
      nextDay = outcome.nextActiveDay ?? outcome.dayNumber;
      await StudyReminderCoordinator.onLessonCompleted(
        minutes: QuickSessionPlan.minutes,
      );
      ref.read(planRevisionProvider.notifier).state++;
      await ref.read(leitnerProvider.notifier).loadCardsForActiveUser();
    } catch (e) {
      error = 'تعذّر تسجيل اليوم فالتطبيق.';
    }
    if (!mounted) return;
    setState(() {
      _saving = false;
      _saved = error == null;
      _saveError = error;
      _nextActiveDay = nextDay;
    });
    // نهاية الجلسة بنجاح: مؤثر «سالا» (كيحترم سويتش المؤثرات والصامت).
    if (error == null) {
      _effect(() => SoundEffectsService.instance.complete());
    }
  }

  @override
  Widget build(BuildContext context) {
    final plan = _plan;
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: CustomTopBar(
        title: 'جلسة 5 دقايق',
        onMenuPressed: () {
          if (Navigator.of(context).canPop()) {
            Navigator.of(context).pop();
          } else {
            context.go('/plan-dashboard');
          }
        },
      ),
      body: SafeArea(
        child: plan == null
            ? const Center(
                child: Text(
                  'ما لقيناش درس اليوم. رجع للخطة وعاود.',
                  style: TextStyle(color: AppColors.textSecondary),
                ),
              )
            : plan.isEmpty
                ? const Center(
                    child: Text(
                      'هاد الدرس ما عندو شي كلمات كافيين لجلسة 5 دقايق.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: AppColors.textSecondary),
                    ),
                  )
                : _buildPhase(plan),
      ),
    );
  }

  Widget _buildPhase(QuickSessionPlan plan) {
    switch (_phase) {
      case _QuickPhase.intro:
        return _buildIntro(plan);
      case _QuickPhase.word:
        return _buildWord(plan);
      case _QuickPhase.question:
        return _buildQuestion(plan);
      case _QuickPhase.done:
        return _buildDone(plan);
    }
  }

  Widget _buildIntro(QuickSessionPlan plan) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _card(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(Icons.bolt_rounded, color: AppColors.primary, size: 22),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'نهار مزدحم؟ 5 دقايق وكافي',
                        style: AppTypography.subtitle.copyWith(
                          color: AppColors.textPrimary,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Text(
                  'نسخة مصغرة من درس اليوم «${plan.titleAr}»: '
                  '${plan.words.length} كلمات و${plan.questions.length} أسئلة قصيرة. '
                  'إلا كمّلتيها، اليوم كيتحسب كامل فخطتك والسلسلة كتبقى.',
                  style: AppTypography.body.copyWith(
                    color: AppColors.textSecondary,
                    height: 1.55,
                  ),
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    _miniStat(Icons.schedule_rounded, '5 دقايق'),
                    const SizedBox(width: 8),
                    _miniStat(Icons.translate_rounded, '${plan.words.length} كلمات'),
                    const SizedBox(width: 8),
                    _miniStat(Icons.quiz_rounded, '${plan.questions.length} أسئلة'),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          SizedBox(
            height: 48,
            child: ElevatedButton.icon(
              onPressed: _start,
              icon: const Icon(Icons.play_arrow_rounded, size: 20),
              label: const Text('يلا نبداو'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildWord(QuickSessionPlan plan) {
    final word = plan.words[_wordIndex];
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _progressLine(
            label: 'كلمة ${_wordIndex + 1} من ${plan.words.length}',
            value: (_wordIndex + 1) / (plan.words.length + plan.questions.length),
          ),
          const SizedBox(height: 12),
          _card(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        word.en,
                        textDirection: TextDirection.ltr,
                        style: AppTypography.title.copyWith(
                          fontFamily: AppTypography.fontLatin,
                          color: AppColors.textPrimary,
                          fontSize: 26,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    IconButton(
                      onPressed: () => _speak(word.en),
                      icon: const Icon(Icons.volume_up_rounded, color: AppColors.primary),
                      tooltip: 'سمع الكلمة',
                    ),
                  ],
                ),
                if (word.phonetic.isNotEmpty)
                  Text(
                    word.phonetic,
                    textDirection: TextDirection.ltr,
                    style: AppTypography.pronunciation.copyWith(
                      color: AppColors.textSecondary,
                      fontSize: 13,
                    ),
                  ),
                const SizedBox(height: 14),
                if (!_showMeaning)
                  OutlinedButton(
                    onPressed: () => setState(() => _showMeaning = true),
                    style: OutlinedButton.styleFrom(
                      side: const BorderSide(color: AppColors.borderTurquoise),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(AppDimens.radiusButton),
                      ),
                    ),
                    child: const Text(
                      'بيّن المعنى',
                      style: TextStyle(color: AppColors.primary, fontWeight: FontWeight.bold),
                    ),
                  )
                else ...[
                  Text(
                    word.ar,
                    style: AppTypography.subtitle.copyWith(
                      color: AppColors.primary,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  if (word.hasExample) ...[
                    const SizedBox(height: 8),
                    Text(
                      word.example,
                      textDirection: TextDirection.ltr,
                      style: AppTypography.body.copyWith(
                        fontFamily: AppTypography.fontLatin,
                        color: AppColors.textSecondary,
                        height: 1.5,
                      ),
                    ),
                  ],
                ],
              ],
            ),
          ),
          const SizedBox(height: 16),
          SizedBox(
            height: 48,
            child: ElevatedButton(
              onPressed: _nextWord,
              child: Text(
                _wordIndex + 1 < plan.words.length ? 'الكلمة اللي بعدها' : 'دوز للأسئلة',
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQuestion(QuickSessionPlan plan) {
    final question = plan.questions[_questionIndex];
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _progressLine(
            label: 'سؤال ${_questionIndex + 1} من ${plan.questions.length}',
            value: (plan.words.length + _questionIndex + 1) /
                (plan.words.length + plan.questions.length),
          ),
          const SizedBox(height: 12),
          _card(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        'شنو معنى «${question.wordEn}»؟',
                        style: AppTypography.subtitle.copyWith(
                          color: AppColors.textPrimary,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    IconButton(
                      onPressed: () => _speak(question.wordEn),
                      icon: const Icon(Icons.volume_up_rounded, color: AppColors.primary),
                      tooltip: 'سمع الكلمة',
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                for (var index = 0; index < question.optionsAr.length; index++)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: _optionTile(question, index),
                  ),
                if (_selectedOption != null && question.exampleEn.isNotEmpty) ...[
                  const SizedBox(height: 6),
                  Text(
                    question.exampleEn,
                    textDirection: TextDirection.ltr,
                    style: AppTypography.body.copyWith(
                      fontFamily: AppTypography.fontLatin,
                      color: AppColors.textSecondary,
                      height: 1.5,
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 16),
          SizedBox(
            height: 48,
            child: ElevatedButton(
              onPressed: _selectedOption == null ? null : _nextQuestion,
              child: Text(
                _questionIndex + 1 < plan.questions.length ? 'السؤال اللي بعدو' : 'سالي الجلسة',
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _optionTile(QuickQuestion question, int index) {
    final chosen = _selectedOption;
    final isCorrect = question.isCorrect(index);
    Color border = AppColors.border;
    Color text = AppColors.textPrimary;
    IconData? icon;
    if (chosen != null) {
      if (isCorrect) {
        border = AppColors.primary;
        text = AppColors.primary;
        icon = Icons.check_circle_rounded;
      } else if (chosen == index) {
        border = AppColors.error;
        text = AppColors.error;
        icon = Icons.cancel_rounded;
      }
    }
    return InkWell(
      key: Key('quick-option-$index'),
      onTap: () => _answer(index),
      borderRadius: BorderRadius.circular(AppDimens.radiusInput),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: AppColors.background,
          borderRadius: BorderRadius.circular(AppDimens.radiusInput),
          border: Border.all(color: border),
        ),
        child: Row(
          children: [
            Expanded(
              child: Text(
                question.optionsAr[index],
                style: AppTypography.body.copyWith(color: text),
              ),
            ),
            if (icon != null) Icon(icon, color: text, size: 18),
          ],
        ),
      ),
    );
  }

  Widget _buildDone(QuickSessionPlan plan) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _card(
            child: Column(
              children: [
                Icon(
                  _saving
                      ? Icons.hourglass_top_rounded
                      : (_saved ? Icons.check_circle_rounded : Icons.error_outline_rounded),
                  color: _saving
                      ? AppColors.textSecondary
                      : (_saved ? AppColors.primary : AppColors.error),
                  size: 46,
                ),
                const SizedBox(height: 10),
                Text(
                  _saving
                      ? 'كنسجلو اليوم...'
                      : (_saved ? 'اليوم تحسب ليك كامل' : 'اليوم ما تسجلش'),
                  textAlign: TextAlign.center,
                  style: AppTypography.subtitle.copyWith(
                    color: AppColors.textPrimary,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  _saving
                      ? 'ثانية وحدة.'
                      : (_saved
                          ? 'كمّلتي جلسة 5 دقايق: $_correctAnswers من ${plan.questions.length} '
                              'إجابات صحيحة، والسلسلة محفوظة.'
                          : (_saveError ?? 'عاود جرّب من الشاشة الرئيسية.')),
                  textAlign: TextAlign.center,
                  style: AppTypography.body.copyWith(
                    color: _saved ? AppColors.textSecondary : AppColors.accentAmber,
                    height: 1.5,
                  ),
                ),
                if (_saved && _nextActiveDay != null) ...[
                  const SizedBox(height: 8),
                  Text(
                    'غدا: اليوم $_nextActiveDay بدرس جديد.',
                    textAlign: TextAlign.center,
                    style: AppTypography.caption.copyWith(color: AppColors.textSecondary),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 16),
          SizedBox(
            height: 48,
            child: ElevatedButton.icon(
              onPressed: _saving
                  ? null
                  : () {
                      if (Navigator.of(context).canPop()) {
                        Navigator.of(context).pop();
                      } else {
                        context.go('/plan-dashboard');
                      }
                    },
              icon: const Icon(Icons.home_rounded, size: 20),
              label: const Text('رجع للخطة'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _card({required Widget child}) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppDimens.radiusCard),
        border: Border.all(color: AppColors.border),
      ),
      child: child,
    );
  }

  Widget _miniStat(IconData icon, String label) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 9, horizontal: 6),
        decoration: BoxDecoration(
          color: AppColors.background,
          borderRadius: BorderRadius.circular(AppDimens.radiusInput),
          border: Border.all(color: AppColors.border),
        ),
        child: Column(
          children: [
            Icon(icon, color: AppColors.primary, size: 16),
            const SizedBox(height: 4),
            Text(
              label,
              style: AppTypography.caption.copyWith(color: AppColors.textSecondary),
            ),
          ],
        ),
      ),
    );
  }

  Widget _progressLine({required String label, required double value}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: AppTypography.caption.copyWith(color: AppColors.textSecondary),
        ),
        const SizedBox(height: 6),
        ClipRRect(
          borderRadius: BorderRadius.circular(6),
          child: LinearProgressIndicator(
            value: value.clamp(0.0, 1.0).toDouble(),
            minHeight: 6,
            backgroundColor: AppColors.surface,
            valueColor: const AlwaysStoppedAnimation<Color>(AppColors.primary),
          ),
        ),
      ],
    );
  }
}
