import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/algorithms/adaptive_quiz_engine.dart';
import '../../core/enums/cefr_level.dart';
import '../../core/enums/skill_type.dart';
import '../../core/theme/app_theme.dart';
import '../../domain/models/assessment_models.dart';
import '../providers/adaptive_quiz_provider.dart';
import '../providers/onboarding_provider.dart';
import '../providers/session_provider.dart';

/// شاشة نتيجة اختبار تحديد المستوى التكيفي
class QuizResultScreen extends ConsumerWidget {
  const QuizResultScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return QuizResultView(session: ref.watch(adaptiveQuizProvider));
  }
}

/// جسم شاشة النتيجة: منفصل على المعطيات باش يتصور فاختبار بلا مزودات.
class QuizResultView extends ConsumerWidget {
  const QuizResultView({super.key, required this.session});

  final AdaptiveQuizSessionState session;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final answered = session.answeredQuestions.length;
    final correct = session.answeredQuestions
        .where((q) => session.userAnswers[q.id] == q.correctOptionIndex)
        .length;
    final percentage = answered == 0 ? 0.0 : (correct / answered) * 100.0;
    final confidence = AdaptiveQuizEngine.confidenceBand(
      percentage: percentage,
      answeredQuestions: answered,
    );
    final measured = session.finalSkillScores.where((s) => s.isMeasured).toList();
    final strengths = measured.where((s) => s.scorePercentage >= 70).toList();
    final needsImprovement = measured.where((s) => s.scorePercentage < 70).toList();

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Center(
                child: Text(
                  'نتيجة اختبار تحديد المستوى',
                  style: TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              const SizedBox(height: 6),
              const Center(
                child: Text(
                  'تقييم تشخيصي مبدئي لبناء خطتك اليومية بدقة',
                  style: TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 12,
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // بطاقة المستوى العام والشرح المختصر
              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(AppDimens.radiusCard),
                  border: Border.all(color: AppColors.borderTurquoise),
                ),
                child: Column(
                  children: [
                    const Text(
                      'مستواك الحالي المقدر',
                      style: TextStyle(color: AppColors.textSecondary, fontSize: 12),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      session.finalOverallLevel.code,
                      style: const TextStyle(
                        color: AppColors.primary,
                        fontSize: 36,
                        fontWeight: FontWeight.w900,
                        fontFamily: AppTypography.fontLatin,
                      ),
                    ),
                    Text(
                      session.finalOverallLevel.titleAr,
                      style: const TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 10),
                    _PlacementConfidenceNote(
                      confidence: confidence,
                      answeredQuestions: answered,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      session.finalOverallLevel.descriptionAr,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 12,
                        height: 1.45,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),

              // نقاط القوة والمهارات التي تحتاج تحسيناً
              Row(
                children: [
                  Expanded(
                    child: _HighlightSummaryCard(
                      title: 'نقاط القوة',
                      icon: Icons.verified_rounded,
                      accent: AppColors.primary,
                      items: strengths.isNotEmpty
                          ? strengths.map((s) => s.skillType.titleAr).toList()
                          : ['الاستعداد للتعلم'],
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _HighlightSummaryCard(
                      title: 'بحاجة لتحسين',
                      icon: Icons.trending_up_rounded,
                      accent: AppColors.accentAmber,
                      items: needsImprovement.isNotEmpty
                          ? needsImprovement.map((s) => s.skillType.titleAr).toList()
                          : ['المحادثة والكتابة'],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),

              const Text(
                'تفصيل المهارات:',
                style: TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),

              Expanded(
                child: ListView.separated(
                  itemCount: session.finalSkillScores.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 8),
                  itemBuilder: (context, index) {
                    final SkillScore item = session.finalSkillScores[index];
                    final isMeasured = item.isMeasured;

                    return Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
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
                                color: isMeasured ? AppColors.primary : AppColors.textSecondary,
                                size: 18,
                              ),
                              const SizedBox(width: 10),
                              Text(
                                item.skillType.titleAr,
                                style: const TextStyle(
                                  color: AppColors.textPrimary,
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
                                    color: AppColors.textSecondary,
                                    fontSize: 12,
                                    fontFamily: AppTypography.fontLatin,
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
                                      color: AppColors.primary,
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
                                color: AppColors.background,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: const Text(
                                'تُقاس في الدروس',
                                style: TextStyle(
                                  color: AppColors.textSecondary,
                                  fontSize: 10,
                                ),
                              ),
                            ),
                        ],
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 12),

              SizedBox(
                height: 50,
                child: ElevatedButton(
                  onPressed: () async {
                    ref
                        .read(onboardingProvider.notifier)
                        .setCurrentLevel(session.finalOverallLevel);
                    await ref
                        .read(sessionProvider.notifier)
                        .markPlacementCompleted(session.finalOverallLevel);
                    if (!context.mounted) return;
                    context.go('/home');
                  },
                  child: const Text(
                    'بدء الخطة اليومية',
                    style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800),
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

/// المدى ديال المستوى: ماشي رقم واحد، حيت الاختبار قصير.
class _PlacementConfidenceNote extends StatelessWidget {
  const _PlacementConfidenceNote({
    required this.confidence,
    required this.answeredQuestions,
  });

  final ({CefrLevel level, CefrLevel low, CefrLevel high, bool oneAnswerFlips}) confidence;
  final int answeredQuestions;

  @override
  Widget build(BuildContext context) {
    final range = confidence.low.code == confidence.high.code
        ? confidence.level.code
        : '${confidence.low.code} — ${confidence.high.code}';
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                confidence.oneAnswerFlips
                    ? Icons.info_outline_rounded
                    : Icons.check_circle_outline_rounded,
                size: 15,
                color: confidence.oneAnswerFlips
                    ? AppColors.accentAmber
                    : AppColors.primary,
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  confidence.oneAnswerFlips
                      ? 'المستوى تقديري: ممكن يكون $range'
                      : 'النتيجة ثابتة فهاد الاختبار: $range',
                  style: const TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            confidence.oneAnswerFlips
                ? 'جواب واحد كيقدر يبدل المستوى، والاختبار مبني على $answeredQuestions سؤال. '
                    'المستوى كيتأكد أكثر من بعد الدروس الأولى.'
                : 'جواب واحد ما كيبدلش المستوى، والاختبار مبني على $answeredQuestions سؤال.',
            style: const TextStyle(
              color: AppColors.textSecondary,
              fontSize: 10.5,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }
}

class _HighlightSummaryCard extends StatelessWidget {
  final String title;
  final IconData icon;
  final Color accent;
  final List<String> items;

  const _HighlightSummaryCard({
    required this.title,
    required this.icon,
    required this.accent,
    required this.items,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: accent, size: 16),
              const SizedBox(width: 6),
              Text(
                title,
                style: TextStyle(
                  color: accent,
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            items.join(' • '),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: AppColors.textPrimary,
              fontSize: 11.5,
            ),
          ),
        ],
      ),
    );
  }
}
