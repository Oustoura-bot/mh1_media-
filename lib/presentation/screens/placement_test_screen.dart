import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/theme/app_theme.dart';
import '../../core/enums/skill_type.dart';
import '../../domain/models/assessment_models.dart';
import '../../core/services/placement_audio_assets.dart';
import '../../core/services/speech_service.dart';
import '../providers/adaptive_quiz_provider.dart';
import 'quiz_result_screen.dart';

/// شاشة اختبار تحديد المستوى التكيفي (Adaptive Placement Quiz)
class PlacementTestScreen extends ConsumerWidget {
  const PlacementTestScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final session = ref.watch(adaptiveQuizProvider);
    final notifier = ref.read(adaptiveQuizProvider.notifier);

    // إذا اكتمل الاختبار، نعرض شاشة النتائج
    if (session.isCompleted) {
      return const QuizResultScreen();
    }

    final question = session.currentQuestion;
    if (question == null) {
      return const Scaffold(
        backgroundColor: AppColors.background,
        body: Center(
          child: CircularProgressIndicator(color: AppColors.primaryTurquoise),
        ),
      );
    }

    final currentNumber = session.answeredQuestions.length + 1;
    final totalQuestionsEstimate = 12;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const FittedBox(
          fit: BoxFit.scaleDown,
          alignment: AlignmentDirectional.centerStart,
          child: Text(
            'اختبار تحديد المستوى التكيفي',
            maxLines: 1,
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
        ),
        leading: IconButton(
          icon: const Icon(Icons.close_rounded, color: AppColors.textWhite),
          onPressed: () {
            _showCancelDialog(context, ref);
          },
        ),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // شريط التقدم ومؤشر الصعوبة التكيفية
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'السؤال $currentNumber من 12 (جلسة تكيفية من بنك 30 سؤالاً)',
                    style: const TextStyle(
                      color: AppColors.textWhite,
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: AppColors.primaryTurquoiseGlow,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: AppColors.borderTurquoise),
                    ),
                    child: Text(
                      'مستوى السؤال: ${question.cefrLevel.code}',
                      style: const TextStyle(
                        color: AppColors.primaryTurquoise,
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),

              // شريط الإنجاز الملون
              ClipRRect(
                borderRadius: BorderRadius.circular(6),
                child: LinearProgressIndicator(
                  value: currentNumber / totalQuestionsEstimate,
                  minHeight: 6,
                  backgroundColor: AppColors.surface,
                  valueColor: const AlwaysStoppedAnimation<Color>(AppColors.primaryTurquoise),
                ),
              ),
              const SizedBox(height: 12),

              // توضيح: النتيجة مؤشر مبدئي ماشي حكم نهائي.
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.border),
                ),
                child: const Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(Icons.info_outline_rounded, color: AppColors.accentAmber, size: 14),
                    SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        'النتيجة مؤشر مبدئي ماشي حكم نهائي: بنك الأسئلة كيغطي A1–B2، وما كيقيسش C1 ولا الإنتاج الكتابي ولا الهدرة. المستوى كيتبدل مع تقدمك فالدرس.',
                        style: TextStyle(color: AppColors.textSecondary, fontSize: 10.5, height: 1.5),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),

              // بانر استئناف التقدم المحفوظ إذا وجد
              if (session.hasSavedProgress) ...[
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppColors.primaryTurquoise.withValues(alpha: 0.5)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const Row(
                        children: [
                          Icon(Icons.history_rounded, color: AppColors.primaryTurquoise, size: 20),
                          SizedBox(width: 8),
                          Text(
                            'لديك تقدم سابق محفوظ في هذا الاختبار',
                            style: TextStyle(
                              color: AppColors.textWhite,
                              fontSize: 13,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      const Text(
                        'تم حفظ إجاباتك السابقة تلقائياً في ذاكرة هاتفك. هل تود المتابعة من حيث توقفت؟',
                        style: TextStyle(color: AppColors.textMuted, fontSize: 11),
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          Expanded(
                            child: ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppColors.primaryTurquoise,
                                foregroundColor: const Color(0xFF0B0F19),
                                elevation: 0,
                                padding: const EdgeInsets.symmetric(vertical: 10),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                              ),
                              onPressed: () => notifier.resumeSavedQuiz(),
                              child: const Text(
                                'استئناف الاختبار',
                                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: OutlinedButton(
                              style: OutlinedButton.styleFrom(
                                side: const BorderSide(color: AppColors.border),
                                foregroundColor: AppColors.textMuted,
                                padding: const EdgeInsets.symmetric(vertical: 10),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                              ),
                              onPressed: () => notifier.resetQuiz(),
                              child: const Text(
                                'البدء من جديد',
                                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
              ],

              // كارت السؤال التكيفي
              Expanded(
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // شارة نوع المهارة (مفردات، قواعد، قراءة، استماع)
                      Row(
                        children: [
                          Icon(
                            _getSkillIcon(question.skillType),
                            color: AppColors.primaryTurquoise,
                            size: 18,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            question.skillType.titleAr,
                            style: const TextStyle(
                              color: AppColors.textMuted,
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          if (question.skillType == SkillType.listening) ...[
                            const Spacer(),
                            IconButton(
                              style: IconButton.styleFrom(
                                backgroundColor: AppColors.surface,
                                foregroundColor: AppColors.primaryTurquoise,
                              ),
                              icon: const Icon(Icons.volume_up_rounded, size: 22),
                              onPressed: () async {
                                final textToSpeak = question.contextParagraphEn ?? question.questionTextEn;
                                // 1. تسجيل مرفق مع التطبيق (نفس الصوت الموحد)،
                                // 2. وإلا محرك النطق المدمج فالهاتف كـfallback.
                                final asset = await PlacementAudioAssets.resolve(question.id);
                                final ok = await SpeechService().playOrSpeak(
                                  textToSpeak,
                                  audioAssetPath: asset,
                                );
                                if (!context.mounted) return;
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text(
                                      ok
                                          ? 'تشغيل سؤال الاستماع...'
                                          : SpeechService.getOfflineTtsGuidanceAr(),
                                    ),
                                    duration: const Duration(milliseconds: 2000),
                                  ),
                                );
                              },
                            ),
                          ],
                        ],
                      ),
                      const SizedBox(height: 12),

                      // فقرة القراءة أو سياق الاستماع إن وجد.
                      // فالاستماع النص كايتخبى حتى يجاوب: إلا بان النص ما بقاش استماع.
                      if (question.contextParagraphEn != null &&
                          question.contextParagraphEn!.isNotEmpty &&
                          !_hideListeningText(question, session)) ...[
                        Container(
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: AppColors.surface,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: AppColors.border),
                          ),
                          child: Text(
                            '"${question.contextParagraphEn}"',
                            style: const TextStyle(
                              color: AppColors.textWhite,
                              fontSize: 13,
                              fontStyle: FontStyle.italic,
                              height: 1.6,
                            ),
                            textDirection: TextDirection.ltr,
                          ),
                        ),
                        const SizedBox(height: 16),
                      ],

                      // نص السؤال بالإنجليزية (فالاستماع كايبان غير من بعد الجواب)
                      if (_hideListeningText(question, session))
                        Container(
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: AppColors.surface,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: AppColors.border),
                          ),
                          child: const Text(
                            'سؤال استماع: ضغط على زر الصوت وسمع، ومن بعد جاوب. '
                            'النص الإنجليزي كايظهر من بعد ما تجاوب.',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: AppColors.textSecondary,
                              fontSize: 12,
                              height: 1.6,
                            ),
                          ),
                        )
                      else
                        Text(
                          question.questionTextEn,
                          style: const TextStyle(
                            color: AppColors.textWhite,
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            height: 1.5,
                          ),
                          textDirection: TextDirection.ltr,
                        ),
                      const SizedBox(height: 20),

                      // الخيارات الأربعة
                      ...List.generate(question.optionsEn.length, (idx) {
                        final optionText = question.optionsEn[idx];
                        final isSelected = session.selectedOptionIndex == idx;
                        final isSubmitted = session.showFeedback;
                        final isCorrect = idx == question.correctOptionIndex;

                        Color cardBg = AppColors.surface;
                        Color borderCol = AppColors.border;
                        Color textCol = AppColors.textWhite;

                        if (isSubmitted) {
                          if (isCorrect) {
                            cardBg = const Color(0xFF0F2E24);
                            borderCol = AppColors.primaryTurquoise;
                            textCol = AppColors.primaryTurquoise;
                          } else if (isSelected && !isCorrect) {
                            cardBg = const Color(0xFF2E1313);
                            borderCol = const Color(0xFFEF4444);
                            textCol = const Color(0xFFEF4444);
                          }
                        } else if (isSelected) {
                          cardBg = const Color(0xFF142436);
                          borderCol = AppColors.primaryTurquoise;
                          textCol = AppColors.primaryTurquoise;
                        }

                        return Padding(
                          padding: const EdgeInsets.only(bottom: 10.0),
                          child: GestureDetector(
                            onTap: () => notifier.selectOption(idx),
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                              decoration: BoxDecoration(
                                color: cardBg,
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(color: borderCol, width: 1.2),
                              ),
                              child: Row(
                                children: [
                                  Container(
                                    width: 26,
                                    height: 26,
                                    decoration: BoxDecoration(
                                      color: isSelected
                                          ? AppColors.primaryTurquoise
                                          : const Color(0xFF0B0F19),
                                      shape: BoxShape.circle,
                                    ),
                                    child: Center(
                                      child: Text(
                                        String.fromCharCode(65 + idx),
                                        style: TextStyle(
                                          color: isSelected
                                              ? const Color(0xFF0B0F19)
                                              : AppColors.textMuted,
                                          fontSize: 12,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 14),
                                  Expanded(
                                    child: Text(
                                      optionText,
                                      style: TextStyle(
                                        color: textCol,
                                        fontSize: 14,
                                        fontWeight: FontWeight.w600,
                                      ),
                                      textDirection: TextDirection.ltr,
                                    ),
                                  ),
                                  if (isSubmitted && isCorrect)
                                    const Icon(Icons.check_circle_rounded, color: AppColors.primaryTurquoise, size: 20),
                                  if (isSubmitted && isSelected && !isCorrect)
                                    const Icon(Icons.cancel_rounded, color: Color(0xFFEF4444), size: 20),
                                ],
                              ),
                            ),
                          ),
                        );
                      }),

                      // التفسير التعليمي عند إرسال الإجابة
                      if (session.showFeedback) ...[
                        const SizedBox(height: 12),
                        Container(
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: const Color(0xFF131F2E),
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: AppColors.borderTurquoise),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                '💡 التفسير التعليمي:',
                                style: TextStyle(
                                  color: AppColors.primaryTurquoise,
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                question.explanationAr,
                                style: const TextStyle(
                                  color: AppColors.textWhite,
                                  fontSize: 12,
                                  height: 1.5,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),

              // زر التأكيد أو الانتقال للسؤال التكيفي التالي
              SizedBox(
                height: 50,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: (!session.showFeedback && session.selectedOptionIndex == null)
                        ? AppColors.surface
                        : AppColors.primaryTurquoise,
                    foregroundColor: (!session.showFeedback && session.selectedOptionIndex == null)
                        ? AppColors.textMuted
                        : const Color(0xFF0B0F19),
                    elevation: 0,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  ),
                  onPressed: (!session.showFeedback && session.selectedOptionIndex == null)
                      ? null
                      : () {
                          if (!session.showFeedback) {
                            notifier.submitAnswer();
                          } else {
                            notifier.nextQuestion();
                          }
                        },
                  child: Text(
                    !session.showFeedback ? 'تأكيد الإجابة' : 'السؤال التالي (تكيفي)  - ',
                    style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w900),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// فالاستماع النص الإنجليزي كايتخبى حتى يجاوب المتعلم،
  /// وإلا ما بقاش الاختبار كيقيس الاستماع.
  bool _hideListeningText(QuizQuestion question, AdaptiveQuizSessionState session) {
    return question.skillType == SkillType.listening && !session.showFeedback;
  }

  IconData _getSkillIcon(SkillType skill) {
    switch (skill) {
      case SkillType.vocabulary:
        return Icons.translate_rounded;
      case SkillType.grammar:
        return Icons.rule_rounded;
      case SkillType.reading:
        return Icons.menu_book_rounded;
      case SkillType.listening:
        return Icons.headphones_rounded;
      case SkillType.writing:
        return Icons.edit_note_rounded;
      case SkillType.speaking:
        return Icons.mic_none_rounded;
    }
  }

  void _showCancelDialog(BuildContext context, WidgetRef ref) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.surfaceModal,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('هل تريد الخروج من الاختبار؟', style: TextStyle(color: AppColors.textWhite, fontSize: 16, fontWeight: FontWeight.bold)),
        content: const Text(
          'يمكنك العودة وإكمال الاختبار في أي وقت دون أن تفقد خطتك الدراسية.',
          style: TextStyle(color: AppColors.textMuted, fontSize: 12),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('متابعة الاختبار', style: TextStyle(color: AppColors.primaryTurquoise)),
          ),
          TextButton(
            onPressed: () {
              Navigator.of(ctx).pop();
              context.go('/home');
            },
            child: const Text('خروج', style: TextStyle(color: Color(0xFFEF4444))),
          ),
        ],
      ),
    );
  }
}
