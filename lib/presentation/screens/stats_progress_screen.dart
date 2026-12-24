import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/theme/app_theme.dart';
import '../../data/repositories/user_session_repository.dart';
import '../../domain/models/progress_models.dart';
import '../providers/leitner_provider.dart';
import '../providers/onboarding_provider.dart';
import '../providers/session_provider.dart';
import '../widgets/custom_top_bar.dart';

/// شاشة الإحصائيات والتقدم الحقيقي (Stats & Progress Screen)
/// تعرض بيانات المستخدم الفعلية من UserSessionRepository و leitnerProvider بدون أي أرقام وهمية ثابتة.
class StatsProgressScreen extends ConsumerStatefulWidget {
  const StatsProgressScreen({super.key});

  @override
  ConsumerState<StatsProgressScreen> createState() => _StatsProgressScreenState();
}

class _StatsProgressScreenState extends ConsumerState<StatsProgressScreen> {
  final UserSessionRepository _repo = UserSessionRepository();
  UserLearningState? _learningState;
  Map<String, dynamic>? _lastAttempt;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadRealStats();
  }

  Future<void> _loadRealStats() async {
    setState(() => _isLoading = true);
    final learning = await _repo.getUserLearningState();
    final attempt = await _repo.getLastPlacementAttempt();
    if (!mounted) return;
    setState(() {
      _learningState = learning;
      _lastAttempt = attempt;
      _isLoading = false;
    });
  }

  Widget _weeklyGoalButton(BuildContext context) {
    return SizedBox(
      height: 46,
      child: OutlinedButton.icon(
        onPressed: () => context.push('/weekly-goal'),
        icon: const Icon(Icons.flag_rounded, size: 18, color: AppColors.primary),
        label: const Text(
          'الهدف الأسبوعي: دقائق، دقة، كلمات جديدة',
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.bold,
            color: AppColors.textPrimary,
          ),
        ),
        style: OutlinedButton.styleFrom(
          backgroundColor: AppColors.surface,
          side: const BorderSide(color: AppColors.border),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        ),
      ),
    );
  }

  String _skillLabelAr(String code) {
    switch (code.toLowerCase()) {
      case 'vocabulary':
        return 'المفردات السياقية (Vocabulary)';
      case 'grammar':
        return 'القواعد والاستعمال (Grammar)';
      case 'reading':
        return 'القراءة والفهم (Reading)';
      case 'listening':
        return 'الاستماع (Listening)';
      case 'writing':
        return 'الكتابة الوظيفية (Writing)';
      case 'speaking':
        return 'المحادثة والنطق (Speaking)';
      default:
        return code;
    }
  }

  @override
  Widget build(BuildContext context) {
    final leitnerState = ref.watch(leitnerProvider);
    final session = ref.watch(sessionProvider);
    final onboarding = ref.watch(onboardingProvider);
    final boxCounts = leitnerState.boxCounts;

    final currentLevel = session.profile?.currentCefrLevel ?? onboarding.currentLevel;
    final targetLevel = session.profile?.targetCefrLevel ?? onboarding.targetLevel;
    final rawScores = (_lastAttempt?['skillScores'] as List<dynamic>?) ?? const [];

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
        onRefreshPressed: _loadRealStats,
      ),
      body: SafeArea(
        child: _isLoading
            ? const Center(child: CircularProgressIndicator(color: AppColors.primary))
            : ListView(
                padding: const EdgeInsets.all(20.0),
                children: [
                  const Text(
                    'سجل الإنجاز والتقدم الفعلي',
                    style: TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'المستوى الحالي: ${currentLevel.code}  •  الهدف: ${targetLevel.code}',
                    style: const TextStyle(color: AppColors.textSecondary, fontSize: 12),
                  ),
                  const SizedBox(height: 12),
                  _weeklyGoalButton(context),
                  const SizedBox(height: 8),
                  SizedBox(
                    height: 40,
                    child: OutlinedButton.icon(
                      onPressed: () => context.push('/before-after'),
                      icon: const Icon(Icons.graphic_eq_rounded,
                          size: 16, color: AppColors.primary),
                      label: const Text(
                        'قبل/بعد: سمع الفرق فصوتك',
                        style: TextStyle(
                          color: AppColors.primary,
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      style: OutlinedButton.styleFrom(
                        side: const BorderSide(color: AppColors.borderTurquoise),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(AppDimens.radiusButton),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 18),

                  // بطاقة الإنجاز الفعلي اليومي
                  Row(
                    children: [
                      Expanded(
                        child: _buildMetricCard(
                          'الأيام المنجزة',
                          '${_learningState?.completedDaysCount ?? 0} / ${_learningState?.totalPlanDays ?? onboarding.selectedDays}',
                          Icons.check_circle_outline_rounded,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _buildMetricCard(
                          'سلسلة الالتزام',
                          '${_learningState?.streakDays ?? 0} يوم',
                          Icons.local_fire_department_rounded,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _buildMetricCard(
                          'دقائق التعلم',
                          '${_learningState?.totalMinutesSpent ?? 0} د',
                          Icons.timer_outlined,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  // توزيع بطاقات نظام لايتنر الحقيقية (5 صناديق)
                  Container(
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'صناديق لايتنر (${leitnerState.cards.length} بطاقة)',
                              style: const TextStyle(
                                color: AppColors.textPrimary,
                                fontSize: 14,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Text(
                              'متقن: ${leitnerState.masteredCount}',
                              style: const TextStyle(
                                color: AppColors.primary,
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 14),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceAround,
                          children: [
                            _buildLeitnerBoxBadge('ص 1', '${boxCounts[1] ?? 0}', 'يومي'),
                            _buildLeitnerBoxBadge('ص 2', '${boxCounts[2] ?? 0}', '3 أيام'),
                            _buildLeitnerBoxBadge('ص 3', '${boxCounts[3] ?? 0}', '7 أيام'),
                            _buildLeitnerBoxBadge('ص 4', '${boxCounts[4] ?? 0}', '14 يوم'),
                            _buildLeitnerBoxBadge('ص 5', '${boxCounts[5] ?? 0}', '30 يوم'),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),

                  // تفصيل المهارات المقاسة فعلياً في التقييم
                  Container(
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'تحليل المهارات المقاسة (CEFR)',
                          style: TextStyle(
                            color: AppColors.textPrimary,
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 12),
                        if (rawScores.isEmpty) ...[
                          const Text(
                            'لم يُجرَ تقييم مهارات بعد. أكمل اختبار تحديد المستوى أو اختبارات الدروس لعرض تقييمك الفعلي هنا.',
                            style: TextStyle(
                              color: AppColors.textSecondary,
                              fontSize: 12,
                              height: 1.5,
                            ),
                          ),
                        ] else ...[
                          ...rawScores.map((item) {
                            final map = item as Map<String, dynamic>;
                            final rawSkillCode = (map['skill_type'] as String?) ?? (map['skill'] as String?) ?? '';
                            final skillName = _skillLabelAr(rawSkillCode);
                            final score = ((map['score_percentage'] as num?) ?? (map['score'] as num?) ?? 0)
                                .toDouble()
                                .clamp(0.0, 100.0);
                            final levelCode = (map['cefr_estimate'] as String?) ??
                                (map['estimatedLevel'] as String?) ??
                                currentLevel.code;
                            final isMeasuredFlag = map.containsKey('is_measured')
                                ? (map['is_measured'] as int? ?? 1) == 1
                                : !((rawSkillCode == 'speaking' || rawSkillCode == 'writing') && score == 0);
                            return _buildSkillRow(
                              skillName,
                              score / 100.0,
                              !isMeasuredFlag ? 'تدريب ذاتي أوفلاين' : '${score.round()}% • $levelCode',
                            );
                          }),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),

                  // التوجيه الواقعي لساعات CEFR
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: AppColors.borderTurquoise),
                    ),
                    child: const Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(Icons.info_outline_rounded, color: AppColors.primary, size: 18),
                            SizedBox(width: 8),
                            Text(
                              'معيار الساعات الواقعي وفق CEFR',
                              style: TextStyle(
                                color: AppColors.primary,
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 8),
                        Text(
                          'يحتاج الوصول إلى مستوى B2 الفعلي إلى قرابة 500–600 ساعة تعلم موجهة. خطتك اليومية تمنحك تقدماً عملياً ثابتاً دون وعود مبالغ فيها.',
                          style: TextStyle(color: AppColors.textSecondary, fontSize: 11, height: 1.5),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
      ),
    );
  }

  Widget _buildMetricCard(String label, String value, IconData icon) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        children: [
          Icon(icon, color: AppColors.primary, size: 20),
          const SizedBox(height: 6),
          Text(
            value,
            style: const TextStyle(
              color: AppColors.textPrimary,
              fontSize: 14,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            textAlign: TextAlign.center,
            style: const TextStyle(color: AppColors.textSecondary, fontSize: 10),
          ),
        ],
      ),
    );
  }

  Widget _buildSkillRow(String label, double value, String scoreText) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  label,
                  style: const TextStyle(color: AppColors.textSecondary, fontSize: 11),
                ),
              ),
              Text(
                scoreText,
                style: const TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: value.clamp(0.0, 1.0),
              backgroundColor: AppColors.background,
              valueColor: const AlwaysStoppedAnimation<Color>(AppColors.primary),
              minHeight: 6,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLeitnerBoxBadge(String name, String count, String interval) {
    return Column(
      children: [
        Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: AppColors.primaryTurquoiseGlow,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.borderTurquoise),
          ),
          child: Center(
            child: Text(
              count,
              style: const TextStyle(
                color: AppColors.primary,
                fontSize: 15,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ),
        const SizedBox(height: 4),
        Text(
          name,
          style: const TextStyle(color: AppColors.textPrimary, fontSize: 10, fontWeight: FontWeight.bold),
        ),
        Text(
          interval,
          style: const TextStyle(color: AppColors.textSecondary, fontSize: 9),
        ),
      ],
    );
  }
}
