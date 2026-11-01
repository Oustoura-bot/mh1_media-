import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/theme/app_theme.dart';
import '../../core/enums/skill_type.dart';
import '../providers/adaptive_quiz_provider.dart';

/// شاشة نتيجة اختبار تحديد المستوى التكيفي
class QuizResultScreen extends ConsumerWidget {
  const QuizResultScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final session = ref.watch(adaptiveQuizProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // العنوان العلوي
              const Center(
                child: Text(
                  'نتيجة اختبار تحديد المستوى',
                  style: TextStyle(
                    color: AppColors.textWhite,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const SizedBox(height: 6),
              const Center(
                child: Text(
                  'تقييم إرشادي لتخصيص محتوى خطتك الدراسية',
                  style: TextStyle(
                    color: AppColors.textMuted,
                    fontSize: 12,
                  ),
                ),
              ),
              const SizedBox(height: 20),

              // بطاقة المستوى التقديري العام
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF142436), Color(0xFF101C2B)],
                    begin: Alignment.topRight,
                    end: Alignment.bottomLeft,
                  ),
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: AppColors.borderTurquoise),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.primaryTurquoise.withOpacity(0.1),
                      blurRadius: 30,
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    const Text(
                      'المستوى التقديري المبدئي',
                      style: TextStyle(color: AppColors.textMuted, fontSize: 12),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      session.finalOverallLevel.code,
                      style: const TextStyle(
                        color: AppColors.primaryTurquoise,
                        fontSize: 36,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    Text(
                      session.finalOverallLevel.titleAr,
                      style: const TextStyle(
                        color: AppColors.textWhite,
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // قائمة نتائج المهارات الست المنفصلة
              const Text(
                'تقييم المهارات الست المنفصلة:',
                style: TextStyle(
                  color: AppColors.textWhite,
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 10),

              Expanded(
                child: ListView.separated(
                  itemCount: session.finalSkillScores.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 8),
                  itemBuilder: (context, index) {
                    final item = session.finalSkillScores[index];
                    final isMeasured = item.isMeasured;

                    return Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            children: [
                              Icon(
                                _getSkillIcon(item.skillType),
                                color: isMeasured ? AppColors.primaryTurquoise : AppColors.textSubtle,
                                size: 18,
                              ),
                              const SizedBox(width: 10),
                              Text(
                                item.skillType.titleAr,
                                style: const TextStyle(
                                  color: AppColors.textWhite,
                                  fontSize: 13,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                          if (isMeasured)
                            Row(
                              children: [
                                Text(
                                  '${item.scorePercentage.toStringAsFixed(0)}%',
                                  style: const TextStyle(
                                    color: AppColors.textMuted,
                                    fontSize: 12,
                                    fontFamily: 'Roboto',
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                  decoration: BoxDecoration(
                                    color: AppColors.primaryTurquoiseGlow,
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Text(
                                    item.cefrEstimate?.code ?? 'A1',
                                    style: const TextStyle(
                                      color: AppColors.primaryTurquoise,
                                      fontSize: 11,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                              ],
                            )
                          else
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                              decoration: BoxDecoration(
                                color: const Color(0xFF1F2B42),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: const Text(
                                'غير مقاس',
                                style: TextStyle(
                                  color: AppColors.textSubtle,
                                  fontSize: 11,
                                ),
                              ),
                            ),
                        ],
                      ),
                    );
                  },
                ),
              ),

              // التنبيه الإرشادي وإمكانية إعادة الاختبار بعد 30 يوماً
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFF111E2E),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: const Color(0xFF1B324D)),
                ),
                child: const Row(
                  children: [
                    Icon(Icons.info_outline_rounded, color: AppColors.primaryTurquoise, size: 20),
                    SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'هذه النتيجة إرشادية لتخصيص الخطة وليست شهادة رسمية. يمكنك إعادة الاختبار بعد مرور 30 يوماً.',
                        style: TextStyle(
                          color: AppColors.textMuted,
                          fontSize: 11,
                          height: 1.4,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // زر الاعتماد والذهاب للخطة
              SizedBox(
                height: 50,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primaryTurquoise,
                    foregroundColor: const Color(0xFF0B0F19),
                    elevation: 0,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  ),
                  onPressed: () {
                    context.go('/home');
                  },
                  child: const Text(
                    'اعتماد الخطة وبدء الدروس',
                    style: TextStyle(fontSize: 14, fontWeight: FontWeight.w900),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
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
}
