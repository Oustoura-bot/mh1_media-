import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/app_theme.dart';
import '../../data/providers/database_provider.dart';
import '../../data/repositories/user_session_repository.dart';
import '../../data/repositories/weekly_stats_repository.dart';
import '../widgets/custom_top_bar.dart';
import '../../core/utils/calendar_date.dart';

/// الهدف الأسبوعي والإحصائيات: دقائق هاد الأسبوع، الدقة، الكلمات الجديدة،
/// أحسن نهار، وهدف بالأيام كيختارو المستخدم.
///
/// كل رقم كيجي من اللي كيسجلو التطبيق (daily_progress، lesson_progress،
/// vocabulary_exposure). إلا ما كانش سجل، كيبان «—» ماشي صفر مخترع.
class WeeklyGoalScreen extends ConsumerStatefulWidget {
  const WeeklyGoalScreen({super.key});

  @override
  ConsumerState<WeeklyGoalScreen> createState() => _WeeklyGoalScreenState();
}

class _WeeklyGoalScreenState extends ConsumerState<WeeklyGoalScreen> {
  final UserSessionRepository _sessionRepo = UserSessionRepository();
  WeeklyStats? _stats;
  bool _isLoading = true;

  static const List<String> _dayNames = [
    'الاثنين',
    'الثلاثاء',
    'الأربعاء',
    'الخميس',
    'الجمعة',
    'السبت',
    'الأحد',
  ];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _isLoading = true);
    final userId = await _sessionRepo.getActiveUserId();
    final repo = WeeklyStatsRepository(ref.read(databaseProvider));
    final stats = await repo.load(userId: userId);
    if (!mounted) return;
    setState(() {
      _stats = stats;
      _isLoading = false;
    });
  }

  Future<void> _setGoal(int days) async {
    final repo = WeeklyStatsRepository(ref.read(databaseProvider));
    await repo.saveGoalDays(days);
    if (!mounted) return;
    await _load();
  }

  String _shortDate(DateTime date) => '${date.day}/${date.month}';

  @override
  Widget build(BuildContext context) {
    final stats = _stats;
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
        onRefreshPressed: _load,
      ),
      body: SafeArea(
        child: _isLoading || stats == null
            ? const Center(
                child: CircularProgressIndicator(color: AppColors.primary),
              )
            : ListView(
                padding: const EdgeInsets.all(20),
                children: [
                  const Text(
                    'الهدف الأسبوعي',
                    style: TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'الأسبوع من ${_shortDate(stats.weekStart)} حتى '
                    '${_shortDate(CalendarDate.addDays(stats.weekStart, 6))}',
                    style: const TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 12,
                    ),
                  ),
                  const SizedBox(height: 18),
                  _goalCard(stats),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      Expanded(
                        child: _metricCard(
                          icon: Icons.timer_outlined,
                          label: 'دقائق التعلم',
                          value: '${stats.totalMinutes} د',
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _metricCard(
                          icon: Icons.check_circle_outline_rounded,
                          label: 'الدقة',
                          value: stats.accuracy == null
                              ? '—'
                              : '${stats.accuracyPercent}%',
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _metricCard(
                          icon: Icons.auto_stories_outlined,
                          label: 'كلمات جديدة',
                          value: '${stats.newWords}',
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  _weekCard(stats),
                  const SizedBox(height: 14),
                  _goalPickerCard(stats),
                  const SizedBox(height: 12),
                  const Text(
                    'هاد الأرقام غير من اللي سجل التطبيق: الدقائق كتسجل ملي '
                    'تكمل درس، والدقة من نتائج التمارين، والكلمات الجديدة من '
                    'الكلمات اللي شفتيها فالمراجعة.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 10.5,
                      height: 1.6,
                    ),
                  ),
                ],
              ),
      ),
    );
  }

  Widget _goalCard(WeeklyStats stats) {
    final reached = stats.activeDays >= stats.goalDays;
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Icon(
                reached ? Icons.emoji_events_rounded : Icons.flag_rounded,
                size: 20,
                color: AppColors.primary,
              ),
              const SizedBox(width: 8),
              Text(
                '${stats.activeDays} من ${stats.goalDays} أيام',
                style: const TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const Spacer(),
              Text(
                '${(stats.goalProgress * 100).round()}%',
                style: const TextStyle(
                  color: AppColors.primary,
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: stats.goalProgress,
              minHeight: 10,
              backgroundColor: AppColors.background,
              valueColor: const AlwaysStoppedAnimation<Color>(AppColors.primary),
            ),
          ),
          const SizedBox(height: 10),
          Text(
            !stats.hasData
                ? 'ما كاين حتى نشاط مسجل هاد الأسبوع. بدا درس وها الأرقام غادي يتحركو.'
                : reached
                    ? 'كمّلت الهدف ديال هاد الأسبوع. زيد عليه إلا بغيت.'
                    : 'باقي ${stats.goalDays - stats.activeDays} أيام باش توصل للهدف.',
            style: const TextStyle(
              color: AppColors.textSecondary,
              fontSize: 11.5,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }

  Widget _metricCard({
    required IconData icon,
    required String label,
    required String value,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        children: [
          Icon(icon, size: 18, color: AppColors.primary),
          const SizedBox(height: 6),
          Text(
            value,
            style: const TextStyle(
              color: AppColors.textPrimary,
              fontSize: 15,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: AppColors.textSecondary,
              fontSize: 10,
            ),
          ),
        ],
      ),
    );
  }

  Widget _weekCard(WeeklyStats stats) {
    final best = stats.bestDay;
    final maxMinutes = stats.days.fold<int>(
      0,
      (max, day) => day.minutes > max ? day.minutes : max,
    );
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const Icon(Icons.local_fire_department_rounded,
                  size: 18, color: AppColors.primary),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  best == null
                      ? 'أحسن نهار: —'
                      : 'أحسن نهار: ${_dayNames[best.date.weekday - 1]} • ${best.minutes} د',
                  style: const TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          SizedBox(
            height: 108,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                for (var i = 0; i < stats.days.length; i++)
                  Expanded(
                    child: _dayBar(
                      stats.days[i],
                      _dayNames[i],
                      maxMinutes,
                      isToday: _isToday(stats.days[i].date),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _dayBar(WeeklyDay day, String name, int maxMinutes,
      {required bool isToday}) {
    final ratio = maxMinutes == 0 ? 0.0 : day.minutes / maxMinutes;
    final height = day.minutes == 0 ? 4.0 : (12 + ratio * 52).clamp(12.0, 64.0);
    return Column(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        Text(
          day.minutes == 0 ? '' : '${day.minutes}',
          style: const TextStyle(color: AppColors.textSecondary, fontSize: 9),
        ),
        const SizedBox(height: 4),
        Container(
          height: height,
          margin: const EdgeInsets.symmetric(horizontal: 4),
          decoration: BoxDecoration(
            color: day.active
                ? AppColors.primary
                : AppColors.background,
            borderRadius: BorderRadius.circular(6),
            border: Border.all(
              color: isToday ? AppColors.primary : AppColors.border,
            ),
          ),
        ),
        const SizedBox(height: 6),
        Text(
          name,
          maxLines: 1,
          overflow: TextOverflow.visible,
          softWrap: false,
          style: TextStyle(
            color: isToday ? AppColors.primary : AppColors.textSecondary,
            fontSize: 8.5,
            fontWeight: isToday ? FontWeight.bold : FontWeight.normal,
          ),
        ),
      ],
    );
  }

  bool _isToday(DateTime date) {
    final now = DateTime.now();
    return date.year == now.year &&
        date.month == now.month &&
        date.day == now.day;
  }

  Widget _goalPickerCard(WeeklyStats stats) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text(
            'هدف الأسبوع: شحال من يوم بغيت تخدم',
            style: TextStyle(
              color: AppColors.textPrimary,
              fontSize: 13,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (var days = WeeklyStatsRepository.minGoalDays;
                  days <= WeeklyStatsRepository.maxGoalDays;
                  days++)
                _goalChip(days, stats.goalDays == days),
            ],
          ),
        ],
      ),
    );
  }

  Widget _goalChip(int days, bool selected) {
    return GestureDetector(
      onTap: () => _setGoal(days),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          color: selected ? AppColors.primary : AppColors.background,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: selected ? AppColors.primary : AppColors.border,
          ),
        ),
        child: Text(
          '$days أيام',
          style: TextStyle(
            color: selected ? AppColors.background : AppColors.textPrimary,
            fontSize: 12,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }
}
