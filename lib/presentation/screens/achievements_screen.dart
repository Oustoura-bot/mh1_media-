import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/services/achievements_engine.dart';
import '../../core/services/certificate_service.dart';
import '../providers/session_provider.dart';
import '../widgets/achievement_share_card.dart';
import '../../core/services/study_reminder_settings.dart';
import '../../core/theme/app_theme.dart';
import '../../data/providers/study_achievements_provider.dart';
import '../../data/repositories/user_session_repository.dart';
import '../providers/leitner_provider.dart';
import '../widgets/achievement_icon.dart';

/// شاشة الإنجازات والانتظام: كتعرض السلسلة الحالية، دقائق اليوم،
/// وكل الإنجازات مع التقدم ديالها، وكتخلي المستخدم يبدل وقيتة التذكير.
class AchievementsScreen extends ConsumerStatefulWidget {
  const AchievementsScreen({super.key});

  @override
  ConsumerState<AchievementsScreen> createState() => _AchievementsScreenState();
}

class _AchievementsScreenState extends ConsumerState<AchievementsScreen> {
  AchievementStats? _stats;
  List<AchievementProgress> _achievements = const [];
  StudyReminderSettings _settings = StudyReminderSettings.defaults;
  bool _loading = true;
  bool _permissionAllowed = true;
  bool _certificateUnlocked = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  Future<void> _load() async {
    final repo = ref.read(studyProgressRepositoryProvider);
    final service = ref.read(studyReminderServiceProvider);
    final leitnerMastered = ref.read(leitnerProvider).masteredCount;

    AchievementStats? stats;
    List<AchievementProgress> achievements = const [];
    StudyReminderSettings settings = StudyReminderSettings.defaults;
    var allowed = true;
    var certificateUnlocked = false;

    try {
      final userId = await UserSessionRepository().getActiveUserId();
      settings = await service.loadSettings();
      final words = leitnerMastered > 0 ? leitnerMastered : 0;
      stats = await repo.loadStats(
        userId: userId,
        today: DateTime.now(),
        goalMinutes: settings.goalMinutes,
        wordsMastered: words,
      );
      achievements = AchievementsEngine.evaluate(stats);
      allowed = await service.notificationsAllowed();
      // الشهادة كتفتح غير ملي يكمل المسار كامل (60 يوم) من التقدم الحقيقي.
      final learning = await UserSessionRepository().getUserLearningState();
      certificateUnlocked = CertificateService.isEligible(
        completedDays: learning.completedDayNumbers.length,
        totalDays: learning.totalPlanDays,
      );
    } catch (_) {
      stats = null;
    }

    if (!mounted) return;
    setState(() {
      _stats = stats;
      _achievements = achievements;
      _settings = settings;
      _permissionAllowed = allowed;
      _certificateUnlocked = certificateUnlocked;
      _loading = false;
    });
  }

  Future<void> _toggleReminder(bool value) async {
    final service = ref.read(studyReminderServiceProvider);
    setState(() => _settings = _settings.copyWith(enabled: value));
    await service.saveSettings(_settings);

    if (value && !_permissionAllowed) {
      final granted = await service.requestPermission();
      if (mounted) setState(() => _permissionAllowed = granted);
      if (!granted) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('خصنا إذن الإشعارات باش يوصلك التذكير. فعّلو من إعدادات الهاتف.'),
            ),
          );
        }
        await service.openNotificationSettings();
      }
    }

    final repo = ref.read(studyProgressRepositoryProvider);
    try {
      final userId = await UserSessionRepository().getActiveUserId();
      final todayMinutes = await repo.minutesOnDay(userId, DateTime.now());
      await service.apply(
        settings: _settings,
        todayMinutes: todayMinutes,
        goalMinutes: _settings.goalMinutes,
        streakDays: _stats?.currentStreak ?? 0,
      );
    } catch (_) {}
    await _load();
  }

  Future<void> _openStudyTime() async {
    await context.push('/study-time');
    await _load();
  }

  Future<void> _openShareCard() async {
    final stats = _stats;
    if (stats == null) return;
    final profile = ref.read(sessionProvider).profile;
    await showDialog<void>(
      context: context,
      builder: (context) => ShareCardDialog(
        stats: stats,
        displayName: profile?.displayName ?? '',
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: BeOutSubPageAppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_forward_ios_rounded, color: AppColors.textWhite, size: 20),
          onPressed: () {
            if (context.canPop()) {
              context.pop();
            } else {
              context.go('/home');
            }
          },
        ),
        title: const Text('الإنجازات والانتظام'),
        actions: [
          IconButton(
            tooltip: 'شارك إنجازك',
            icon: const Icon(Icons.share_rounded, color: AppColors.primary, size: 20),
            onPressed: _openShareCard,
          ),
          IconButton(
            icon: const Icon(Icons.refresh_rounded, color: AppColors.textMuted, size: 20),
            onPressed: _load,
          ),
        ],
      ),
      body: SafeArea(
        child: _loading
            ? const Center(child: CircularProgressIndicator(color: AppColors.primary))
            : RefreshIndicator(
                color: AppColors.primary,
                onRefresh: _load,
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(18, 6, 18, 30),
                  children: [
                    _buildStreakCard(),
                    const SizedBox(height: 10),
                    if (_certificateUnlocked) SizedBox(
                      height: 42,
                      child: OutlinedButton.icon(
                        onPressed: () => context.push('/certificate'),
                        icon: const Icon(Icons.workspace_premium_rounded,
                            size: 18, color: AppColors.primary),
                        label: const Text(
                          'شهادة الإكمال (60 يوم)',
                          style: TextStyle(
                            color: AppColors.primary,
                            fontSize: 12.5,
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
                    const SizedBox(height: 14),
                    _buildReminderCard(),
                    const SizedBox(height: 20),
                    _buildSummaryRow(),
                    const SizedBox(height: 20),
                    ..._buildCategorySections(),
                  ],
                ),
              ),
      ),
    );
  }

  Widget _buildStreakCard() {
    final stats = _stats;
    final streak = stats?.currentStreak ?? 0;
    final best = stats?.bestStreak ?? 0;
    final goal = _settings.goalMinutes;
    final todayMinutes = _todayMinutes(stats);
    final ratio = goal <= 0 ? 0.0 : (todayMinutes / goal).clamp(0.0, 1.0);

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF222530), Color(0xFF1A1D28)],
          begin: Alignment.topRight,
          end: Alignment.bottomLeft,
        ),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: AppColors.borderTurquoise),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 54,
                height: 54,
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.15),
                  shape: BoxShape.circle,
                  border: Border.all(color: AppColors.primary.withValues(alpha: 0.5)),
                ),
                child: const Icon(Icons.local_fire_department_rounded, color: AppColors.primary, size: 28),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '$streak',
                      style: const TextStyle(
                        color: AppColors.textWhite,
                        fontSize: 34,
                        fontWeight: FontWeight.w900,
                        height: 1.0,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      streak == 1 ? 'يوم متتالي فالانتظام' : 'أيام متتالية فالانتظام',
                      style: const TextStyle(color: AppColors.textSecondary, fontSize: 12.5),
                    ),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  const Text('أحسن سلسلة', style: TextStyle(color: AppColors.textSubtle, fontSize: 10.5)),
                  const SizedBox(height: 2),
                  Text(
                    '$best',
                    style: const TextStyle(color: AppColors.primary, fontSize: 18, fontWeight: FontWeight.w800),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'دقائق اليوم: $todayMinutes من $goal',
                style: const TextStyle(color: AppColors.textWhite, fontSize: 12.5, fontWeight: FontWeight.bold),
              ),
              Text(
                ratio >= 1 ? 'كمّلتي هدف اليوم' : 'باقي ${(goal - todayMinutes).clamp(0, goal)} دقيقة',
                style: TextStyle(
                  color: ratio >= 1 ? AppColors.primary : AppColors.textMuted,
                  fontSize: 11.5,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: ratio,
              minHeight: 9,
              backgroundColor: AppColors.background,
              valueColor: const AlwaysStoppedAnimation<Color>(AppColors.primary),
            ),
          ),
          const SizedBox(height: 12),
          Text(
            streak > 0
                ? 'دوز 15 دقيقة اليوم باش السلسلة تكمل. إلا فوتي نهار، كتبدا من جديد بلا ما يضيع تقدمك.'
                : 'دوز 15 دقيقة اليوم باش تبدا السلسلة ديالك.',
            style: const TextStyle(color: AppColors.textSubtle, fontSize: 11.5, height: 1.5),
          ),
        ],
      ),
    );
  }

  Widget _buildReminderCard() {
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
          Row(
            children: [
              const Icon(Icons.alarm_rounded, color: AppColors.primary, size: 20),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  _settings.enabled
                      ? 'تذكير كل نهار فـ${_settings.timeLabel}'
                      : 'التذكير اليومي مطفي',
                  style: const TextStyle(color: AppColors.textWhite, fontSize: 13.5, fontWeight: FontWeight.bold),
                ),
              ),
              Switch(
                value: _settings.enabled,
                activeColor: AppColors.primary,
                onChanged: _toggleReminder,
              ),
            ],
          ),
          const SizedBox(height: 2),
          Text(
            _settings.enabled
                ? 'وإلا ما كمّلتيش 15 دقيقة، كيوصلك إشعار تشجيع من بعد ساعتين.'
                : 'فعّل التذكير باش ما تنساش درسك اليومي.',
            style: const TextStyle(color: AppColors.textMuted, fontSize: 11.5, height: 1.5),
          ),
          if (!_permissionAllowed) ...[
            const SizedBox(height: 8),
            const Text(
              'الإشعارات مازال ما مسموحةش فالجهاز، فالتذكير ما غاديش يوصل.',
              style: TextStyle(color: AppColors.accentAmber, fontSize: 11.5),
            ),
          ],
          const SizedBox(height: 10),
          Row(
            children: [
              OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.primary,
                  side: const BorderSide(color: AppColors.borderTurquoise),
                  minimumSize: const Size(0, 40),
                ),
                onPressed: _openStudyTime,
                icon: const Icon(Icons.edit_calendar_rounded, size: 17),
                label: const Text('بدّل الوقيتة', style: TextStyle(fontSize: 12)),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryRow() {
    final stats = _stats;
    final unlocked = _achievements.where((a) => a.isUnlocked).length;
    return Row(
      children: [
        Expanded(
          child: _summaryTile(
            'إجمالي وقت التعلم',
            '${stats?.totalMinutes ?? 0}',
            'دقيقة',
            Icons.timelapse_rounded,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _summaryTile(
            'الإنجازات المفتوحة',
            '$unlocked من ${_achievements.length}',
            'إنجاز',
            Icons.emoji_events_rounded,
          ),
        ),
      ],
    );
  }

  Widget _summaryTile(String label, String value, String unit, IconData icon) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppDimens.radiusCard),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 18, color: AppColors.primary),
          const SizedBox(height: 8),
          Text(label, style: const TextStyle(color: AppColors.textSecondary, fontSize: 10.5)),
          const SizedBox(height: 4),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                value,
                style: const TextStyle(color: AppColors.textWhite, fontSize: 19, fontWeight: FontWeight.w800),
              ),
              const SizedBox(width: 4),
              Padding(
                padding: const EdgeInsets.only(bottom: 2),
                child: Text(unit, style: const TextStyle(color: AppColors.textSubtle, fontSize: 10)),
              ),
            ],
          ),
        ],
      ),
    );
  }

  List<Widget> _buildCategorySections() {
    final sections = <Widget>[];
    for (final category in AchievementCategory.values) {
      final items = _achievements.where((a) => a.definition.category == category).toList();
      if (items.isEmpty) continue;
      final unlocked = items.where((a) => a.isUnlocked).length;
      sections.add(
        Padding(
          padding: const EdgeInsets.only(bottom: 8, top: 4),
          child: Row(
            children: [
              Container(
                width: 6,
                height: 18,
                decoration: BoxDecoration(
                  color: achievementCategoryColor(category),
                  borderRadius: BorderRadius.circular(3),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                achievementCategoryLabel(category),
                style: const TextStyle(color: AppColors.textWhite, fontSize: 14, fontWeight: FontWeight.bold),
              ),
              const SizedBox(width: 6),
              Text(
                '$unlocked من ${items.length}',
                style: const TextStyle(color: AppColors.textSubtle, fontSize: 11),
              ),
            ],
          ),
        ),
      );
      for (final item in items) {
        sections.add(_buildAchievementTile(item));
      }
      sections.add(const SizedBox(height: 12));
    }
    return sections;
  }

  Widget _buildAchievementTile(AchievementProgress item) {
    final definition = item.definition;
    final unlocked = item.isUnlocked;
    final color = achievementCategoryColor(definition.category);
    final isSecretLocked = definition.secret && !unlocked;

    return Container(
      margin: const EdgeInsets.only(bottom: 9),
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        color: unlocked ? AppColors.surface : AppColors.surface.withValues(alpha: 0.55),
        borderRadius: BorderRadius.circular(AppDimens.radiusCard),
        border: Border.all(color: unlocked ? color.withValues(alpha: 0.35) : AppColors.border),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AchievementBadge(
            iconKey: definition.iconKey,
            category: definition.category,
            unlocked: unlocked,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        definition.titleAr,
                        style: TextStyle(
                          color: unlocked ? AppColors.textWhite : AppColors.textSecondary,
                          fontSize: 13.5,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    if (unlocked)
                      const Icon(Icons.verified_rounded, color: AppColors.primary, size: 17),
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  isSecretLocked ? 'إنجاز مفاجأة... كمّل وراه' : definition.descriptionAr,
                  style: const TextStyle(color: AppColors.textSubtle, fontSize: 11.5, height: 1.4),
                ),
                const SizedBox(height: 8),
                if (unlocked)
                  Text(
                    item.unlockedAt != null
                        ? 'فتحتيه فـ${formatArabicDate(item.unlockedAt!)}'
                        : 'مفتوح',
                    style: TextStyle(color: color, fontSize: 11, fontWeight: FontWeight.bold),
                  )
                else ...[
                  ClipRRect(
                    borderRadius: BorderRadius.circular(6),
                    child: LinearProgressIndicator(
                      value: item.ratio,
                      minHeight: 6,
                      backgroundColor: AppColors.background,
                      valueColor: AlwaysStoppedAnimation<Color>(color.withValues(alpha: 0.8)),
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    '${item.progressLabelAr} · باقي ${item.remaining} ${definition.unitAr}',
                    style: const TextStyle(color: AppColors.textSubtle, fontSize: 10.5),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  int _todayMinutes(AchievementStats? stats) {
    if (stats == null) return 0;
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    for (final day in stats.days) {
      if (day.day == today) return day.minutes;
    }
    return 0;
  }
}

/// أسماء الشهور بالدارجة المغربية، باش ما نعتمدوش على تحميل بيانات intl.
const List<String> _monthNamesAr = [
  'يناير',
  'فبراير',
  'مارس',
  'أبريل',
  'ماي',
  'يونيو',
  'يوليوز',
  'غشت',
  'شتنبر',
  'أكتوبر',
  'نونبر',
  'دجنبر',
];

String formatArabicDate(DateTime date) {
  final month = _monthNamesAr[(date.month - 1).clamp(0, 11)];
  return '${date.day} $month ${date.year}';
}
