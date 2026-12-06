import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/theme/app_theme.dart';
import '../../data/repositories/user_session_repository.dart';
import '../../data/datasources/local/content/comprehensive_curriculum_data.dart';
import '../providers/onboarding_provider.dart';
import '../providers/selected_lesson_provider.dart';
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

  /// أسئلة الدرس المختار من قائمة الدروس، وإلا أسئلة وحدة الهواية الافتراضية
  List<Map<String, dynamic>> _questions() {
    final id = ref.read(selectedLessonIdProvider);
    if (id != null) {
      final lesson = ComprehensiveCurriculumData.getLessonById(id);
      if (lesson != null && lesson.exercises.isNotEmpty) {
        return lesson.exercises;
      }
    }
    return ref.read(onboardingProvider).activeHobbyContent.masteryQuestions;
  }

  @override
  Widget build(BuildContext context) {
    final questions = _questions();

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

              // خيارات الإجابة
              Expanded(
                child: ListView.separated(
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
                  },
                ),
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
                  onPressed: _selectedOptionIndex == null
                      ? null
                      : () {
                          if (!_isAnswerSubmitted) {
                            setState(() {
                              _isAnswerSubmitted = true;
                              if (_selectedOptionIndex == currentQ['correctIndex']) {
                                _correctAnswersCount++;
                              }
                            });
                          } else {
                            if (isLastQuestion) {
                              _showCompletionDialog();
                            } else {
                              setState(() {
                                _currentQuestionIndex++;
                                _selectedOptionIndex = null;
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

  void _showCompletionDialog() async {
    // تسجيل إكمال نشاط اليوم وحساب تقدم السلسلة محلياً
    try {
      final repo = UserSessionRepository();
      final state = await repo.getUserLearningState();
      await repo.completeDayActivity(dayNumber: state.currentActiveDay, minutesLearned: 15);
    } catch (_) {}

    if (!mounted) return;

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
            Text('حققت $_correctAnswersCount من ${_questions().length} إجابات صحيحة!', style: const TextStyle(color: AppColors.textWhite, fontSize: 14)),
            const SizedBox(height: 6),
            const Text('تم ترحيل الكلمات الجديدة تلقائياً إلى الصندوق 1 في نظام لايتنر للمراجعة المتباعدة، وتحديث تقدم يومك الدراسي.', textAlign: TextAlign.center, style: TextStyle(color: AppColors.textMuted, fontSize: 11)),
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
