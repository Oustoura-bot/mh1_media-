import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/services/day_completion_service.dart';
import '../../core/services/lesson_exercise_builder.dart';
import '../../data/repositories/personal_dictionary_repository.dart';
import '../../core/services/lesson_lookup.dart';
import '../../core/theme/app_theme.dart';
import '../../core/services/study_reminder_coordinator.dart';
import '../../data/repositories/user_session_repository.dart';
import '../providers/leitner_provider.dart';
import '../providers/onboarding_provider.dart';
import '../providers/plan_revision_provider.dart';
import '../providers/session_provider.dart';
import '../providers/selected_lesson_provider.dart';
import '../../core/services/sound_effects_service.dart';
import '../widgets/custom_top_bar.dart';

/// الشاشة 10: شاشة اختبار إتقان الدرس (Lesson Mastery Quiz)
/// تقييم فوري 100% أوفلاين مع قياس الدقة وإضافة الكلمات لنظام لايتنر حسب الهواية المختارة
class LessonMasteryQuizScreen extends ConsumerStatefulWidget {
  const LessonMasteryQuizScreen({super.key});

  @override
  ConsumerState<LessonMasteryQuizScreen> createState() => _LessonMasteryQuizScreenState();
}

class _LessonMasteryQuizScreenState extends ConsumerState<LessonMasteryQuizScreen> {
  int _currentQuestionIndex = 0;
  int? _selectedOptionIndex;
  bool _isAnswerSubmitted = false;
  int _correctAnswersCount = 0;

  /// الكلمات المختارة فتمارين ترتيب الجملة
  final List<String> _orderedSelection = [];

  /// أسئلة المحاولة الحالية: كتبدل فكل مرة يدخل المتعلم للاختبار
  late final List<Map<String, dynamic>> _questions;

  @override
  void initState() {
    super.initState();
    _questions = _buildSessionQuestions();
  }

  /// تمارين متنوعة من الدرس المختار (اختيار، إكمال، ترتيب، ترجمة، حوار)،
  /// وإلا أسئلة وحدة الهواية الافتراضية.
  List<Map<String, dynamic>> _buildSessionQuestions() {
    final id = ref.read(selectedLessonIdProvider);
    if (id != null) {
      // LessonLookup كيبحث بالـid بالضبط (دروس الخطة + دروس تدريب زايد).
      final lesson = LessonLookup.findById(id);
      if (lesson != null) {
        // سمية المتعلم فتمارين الحوار كتجي من الحساب المسجل.
        final selected = LessonExerciseBuilder.selectForAttempt(
          lesson,
          displayName: ref.read(sessionProvider).profile?.displayName,
        );
        if (selected.isNotEmpty) return selected;
        if (lesson.exercises.isNotEmpty) return lesson.exercises;
      }
    }
    return ref.read(onboardingProvider).activeHobbyContent.masteryQuestions;
  }

  bool _isOrderExercise(Map<String, dynamic> question) =>
      (question['type'] ?? '') == 'order';

  bool _canSubmit(Map<String, dynamic> question) => _isOrderExercise(question)
      ? _orderedSelection.isNotEmpty
      : _selectedOptionIndex != null;

  bool _isCurrentAnswerCorrect(Map<String, dynamic> question) =>
      LessonExerciseBuilder.isCorrect(
        question,
        _isOrderExercise(question)
            ? _orderedSelection.join(' ')
            : _selectedOptionIndex,
      );

  final PersonalDictionaryRepository _dictionary = PersonalDictionaryRepository();

  /// كيسجل الجواب فالقاموس الشخصي (غير للتمارين اللي عندها كلمة إنجليزية).
  void _recordAnswer(Map<String, dynamic> question, bool correct) {
    if (correct) {
      SoundEffectsService.instance.correct();
    } else {
      SoundEffectsService.instance.wrong();
    }
    final word = _wordOf(question);
    if (word == null) return;
    if (correct) {
      _dictionary.recordCorrect(word.$1);
    } else {
      _dictionary.recordWrong(en: word.$1, ar: word.$2);
    }
  }

  /// كيستخرج الكلمة والترجمة من السؤال: (english, arabic).
  (String, String)? _wordOf(Map<String, dynamic> question) {
    final options = question['options'];
    final correctIndex = question['correctIndex'];
    if (options is! List || correctIndex is! int) return null;
    if (correctIndex < 0 || correctIndex >= options.length) return null;
    final answer = options[correctIndex].toString().trim();
    if (answer.isEmpty || RegExp(r'[\u0600-\u06FF]').hasMatch(answer)) return null;

    var arabic = '';
    final questionEn = (question['questionEn'] ?? question['question'] ?? '').toString();
    final quoted = RegExp(r'[«"]([^»"]+)[»"]').firstMatch(questionEn);
    if (quoted != null) {
      arabic = quoted.group(1)?.trim() ?? '';
    }
    if (arabic.isEmpty) {
      final questionAr = (question['questionAr'] ?? '').toString();
      final quotedAr = RegExp(r'[«"]([^»"]+)[»"]').firstMatch(questionAr);
      if (quotedAr != null) {
        arabic = quotedAr.group(1)?.trim() ?? '';
      }
    }
    return (answer, arabic);
  }

  @override
  Widget build(BuildContext context) {
    final questions = _questions;

    final currentQ = questions.isNotEmpty
        ? questions[_currentQuestionIndex.clamp(0, questions.length - 1)]
        : {
            'questionEn': 'Which word belongs to your hobby?',
            'questionAr': 'أي الكلمات تنتمي لمجال اهتمامك؟',
            'options': ['Practice', 'Offside', 'Luggage', 'Delay'],
            'correctIndex': 0,
            'explanation': 'الممارسة المستمرة تثبت الكلمات في الذاكرة.',
          };
    final isLastQuestion = _currentQuestionIndex >= questions.length - 1;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: CustomTopBar(
        onMenuPressed: () => Navigator.of(context).pop(),
        onRefreshPressed: () {},
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // مؤشر التقدم في الاختبار
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'السؤال ${_currentQuestionIndex + 1} من ${questions.length}',
                    style: const TextStyle(
                      color: AppColors.primaryTurquoise,
                      fontWeight: FontWeight.bold,
                      fontSize: 13,
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Text(
                      'الدرجة: $_correctAnswersCount / ${questions.length}',
                      style: const TextStyle(color: AppColors.textWhite, fontSize: 11, fontWeight: FontWeight.bold),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),

              // شريط تقدم بصري
              ClipRRect(
                borderRadius: BorderRadius.circular(6),
                child: LinearProgressIndicator(
                  value: questions.isNotEmpty ? (_currentQuestionIndex + 1) / questions.length : 1.0,
                  backgroundColor: AppColors.surface,
                  valueColor: const AlwaysStoppedAnimation<Color>(AppColors.primaryTurquoise),
                  minHeight: 6,
                ),
              ),
              const SizedBox(height: 24),

              // بطاقة السؤال
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(22),
                  border: Border.all(color: AppColors.border),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      (currentQ['questionEn'] ?? currentQ['question'] ?? '').toString(),
                      style: const TextStyle(
                        color: AppColors.textWhite,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        fontFamily: AppTypography.fontLatin,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      (currentQ['questionAr'] ?? '').toString(),
                      style: const TextStyle(
                        color: AppColors.textMuted,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              // خيارات الإجابة (أو ترتيب الكلمات)
              Expanded(
                child: _isOrderExercise(currentQ)
                    ? _buildOrderExercise(currentQ)
                    : _buildOptionsList(currentQ),
              ),

              // تفسير الإجابة عند التأكيد
              if (_isAnswerSubmitted) ...[
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceLight,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Text(
                    '💡 ${currentQ['explanation']}',
                    style: const TextStyle(color: AppColors.textWhite, fontSize: 12),
                  ),
                ),
                const SizedBox(height: 12),
              ],

              // زر التأكيد أو المتابعة
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primaryTurquoise,
                    foregroundColor: const Color(0xFF090D16),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  ),
                  onPressed: !_canSubmit(currentQ)
                      ? null
                      : () {
                          if (!_isAnswerSubmitted) {
                            final isRight = _isCurrentAnswerCorrect(currentQ);
                            setState(() {
                              _isAnswerSubmitted = true;
                              if (isRight) {
                                _correctAnswersCount++;
                              }
                            });
                            // القاموس الشخصي: كل غلطة كتتسجل، وكل جواب صحيح
                            // كيزيد فالسلسلة ديال الكلمة.
                            _recordAnswer(currentQ, isRight);
                          } else {
                            if (isLastQuestion) {
                              _showCompletionDialog();
                            } else {
                              setState(() {
                                _currentQuestionIndex++;
                                _selectedOptionIndex = null;
                                _orderedSelection.clear();
                                _isAnswerSubmitted = false;
                              });
                            }
                          }
                        },
                  child: Text(
                    !_isAnswerSubmitted
                        ? 'تأكيد الإجابة'
                        : (isLastQuestion ? 'إنهاء الاختبار وعرض النتيجة' : 'السؤال التالي'),
                    style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 14),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }


  Widget _buildOptionsList(Map<String, dynamic> currentQ) {
    return ListView.separated(
          itemCount: List<String>.from(currentQ['options'] as List).length,
          separatorBuilder: (_, __) => const SizedBox(height: 10),
          itemBuilder: (context, index) {
            final optionText = List<String>.from(currentQ['options'] as List)[index];
            final isSelected = _selectedOptionIndex == index;
            final isCorrect = index == currentQ['correctIndex'];

            Color borderColor = AppColors.border;
            Color bgColor = AppColors.surface;
            Color textColor = AppColors.textWhite;

            if (_isAnswerSubmitted) {
              if (isCorrect) {
                borderColor = AppColors.primaryTurquoise;
                bgColor = AppColors.primaryTurquoiseGlow;
                textColor = AppColors.primaryTurquoise;
              } else if (isSelected) {
                borderColor = const Color(0xFFFF4D4D);
                bgColor = const Color(0x33FF4D4D);
                textColor = const Color(0xFFFF4D4D);
              }
            } else if (isSelected) {
              borderColor = AppColors.primaryTurquoise;
              bgColor = const Color(0xFF142436);
            }

            return InkWell(
              borderRadius: BorderRadius.circular(16),
              onTap: _isAnswerSubmitted
                  ? null
                  : () {
                      setState(() {
                        _selectedOptionIndex = index;
                      });
                    },
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                decoration: BoxDecoration(
                  color: bgColor,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: borderColor, width: 1.5),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      optionText,
                      style: TextStyle(
                        color: textColor,
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        fontFamily: AppTypography.fontLatin,
                      ),
                    ),
                    if (_isAnswerSubmitted && isCorrect)
                      const Icon(Icons.check_circle_rounded, color: AppColors.primaryTurquoise, size: 20)
                    else if (_isAnswerSubmitted && isSelected && !isCorrect)
                      const Icon(Icons.cancel_rounded, color: Color(0xFFFF4D4D), size: 20),
                  ],
                ),
              ),
            );
          });
  }

  Widget _buildOrderExercise(Map<String, dynamic> currentQ) {
    final words = List<String>.from((currentQ['words'] as List?) ?? const []);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: _isAnswerSubmitted
                  ? (_isCurrentAnswerCorrect(currentQ)
                      ? AppColors.primaryTurquoise
                      : const Color(0xFFFF4D4D))
                  : AppColors.border,
            ),
          ),
          child: Text(
            _orderedSelection.isEmpty
                ? 'اضغط الكلمات بالترتيب الصحيح'
                : _orderedSelection.join(' '),
            style: TextStyle(
              color: _orderedSelection.isEmpty
                  ? AppColors.textMuted
                  : AppColors.textWhite,
              fontSize: 14,
              height: 1.5,
              fontWeight: FontWeight.bold,
              fontFamily: AppTypography.fontLatin,
            ),
          ),
        ),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final word in words)
              InkWell(
                borderRadius: BorderRadius.circular(12),
                onTap: _isAnswerSubmitted
                    ? null
                    : () {
                        setState(() {
                          final index = _orderedSelection.indexOf(word);
                          if (index >= 0) {
                            _orderedSelection.removeAt(index);
                          } else {
                            _orderedSelection.add(word);
                          }
                        });
                      },
                child: Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 12, vertical: 8),
                  decoration: BoxDecoration(
                    color: _orderedSelection.contains(word)
                        ? AppColors.primaryTurquoiseGlow
                        : AppColors.surface,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: _orderedSelection.contains(word)
                          ? AppColors.primaryTurquoise
                          : AppColors.border,
                    ),
                  ),
                  child: Text(
                    word,
                    style: const TextStyle(
                      color: AppColors.textWhite,
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                      fontFamily: AppTypography.fontLatin,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ],
    );
  }

  Future<void> _showCompletionDialog() async {
    // مؤثر نهاية الدرس (قصير وهادي، كيحترم الصامت).
    SoundEffectsService.instance.complete();
    final repo = UserSessionRepository();
    final userId = await repo.getActiveUserId();
    final state = await repo.getUserLearningState();
    final lessonId = ref.read(selectedLessonIdProvider);

    // تسجيل نهاية اليوم فبلاصة وحدة: تقدم الخطة + الدرس كمكمّل، بلا ما
    // نبلعو الخطأ. قبل هادشي الدرس ما كانش كيتسجل، فالخطة كانت كتعاود
    // نفس الدرس كل نهار.
    final outcome = await DayCompletionService().completeDay(
      userId: userId,
      dayNumber: state.currentActiveDay,
      lessonId: lessonId,
      minutes: 15,
    );

    // تسجيل الوقت فجدول daily_progress وإعادة جدولة إشعارات اليوم.
    await StudyReminderCoordinator.onLessonCompleted(minutes: 15);

    // لوحة الخطة كتعاود تقرا اليوم والدروس المكمّلة دغيا.
    ref.read(planRevisionProvider.notifier).state++;
    await ref.read(leitnerProvider.notifier).loadCardsForActiveUser();

    if (!mounted) return;

    final nextDay = outcome.nextActiveDay ?? outcome.dayNumber;
    final lines = <String>[];
    if (outcome.hasError) {
      lines.add('⚠️ ${outcome.errorMessage}');
    }
    if (outcome.lessonRecorded) {
      lines.add('تسجل درس اليوم كمكتمل، واليوم $nextDay غادي يلقى درس جديد ماشي نفس الدرس.');
    } else if (!outcome.hasError) {
      lines.add('تسجل تقدم اليوم، ولكن درس اليوم ما تسجلش كمكتمل.');
    }
    if (outcome.reviewCardsAdded > 0) {
      lines.add('${outcome.reviewCardsAdded} كلمة من الدرس دخلو لجدول المراجعة (الصندوق 1) — غادي تلقاهم ف«المراجعة».');
    }
    final statusLine = lines.join('\n');

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.surfaceModal,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: const Text('أحسنت! أتممت اختبار الإتقان', textAlign: TextAlign.center, style: TextStyle(color: AppColors.textWhite, fontWeight: FontWeight.bold, fontSize: 16)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.stars_rounded, color: AppColors.primaryTurquoise, size: 54),
            const SizedBox(height: 12),
            Text('حققت $_correctAnswersCount من ${_questions.length} إجابات صحيحة!', style: const TextStyle(color: AppColors.textWhite, fontSize: 14)),
            const SizedBox(height: 6),
            Text(
              statusLine,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: outcome.hasError ? AppColors.accentAmber : AppColors.textMuted,
                fontSize: 11,
              ),
            ),
          ],
        ),
        actions: [
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primaryTurquoise,
              foregroundColor: const Color(0xFF090D16),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
            onPressed: () {
              Navigator.of(ctx).pop();
              Navigator.of(context).pop();
            },
            child: const Text('المتابعة إلى لوحة الخطة', style: TextStyle(fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

}
