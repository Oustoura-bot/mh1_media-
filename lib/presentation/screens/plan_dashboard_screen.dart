import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/enums/cefr_level.dart';
import '../../core/services/adaptive_level_service.dart';
import '../../core/services/content_selection_service.dart';
import '../../core/theme/app_theme.dart';
import '../../data/datasources/local/content/comprehensive_curriculum_data.dart';
import '../../data/repositories/content_repository.dart';
import '../../data/repositories/user_session_repository.dart';
import '../../domain/models/progress_models.dart';
import '../providers/leitner_provider.dart';
import '../providers/onboarding_provider.dart';
import '../providers/plan_revision_provider.dart';
import '../providers/selected_lesson_provider.dart';
import '../providers/session_provider.dart';
import '../widgets/connection_status_banner.dart';
import '../widgets/review_now_card.dart';
import '../widgets/today_words_card.dart';

/// الشاشة الرئيسية لخطة التعلم اليومية (Plan Dashboard)
/// تعرض ترحيب المتعلم، المستوى الحالي والمستهدف، إحصائيات السلسلة والكلمات،
/// الإجراءات السريعة، وتفصيل درس اليوم وزر بدء الجلسة.
class PlanDashboardScreen extends ConsumerStatefulWidget {
  const PlanDashboardScreen({super.key});

  @override
  ConsumerState<PlanDashboardScreen> createState() => _PlanDashboardScreenState();
}

class _PlanDashboardScreenState extends ConsumerState<PlanDashboardScreen> {
  final UserSessionRepository _sessionRepo = UserSessionRepository();
  final ContentRepository _contentRepo = ContentRepository();
  final AdaptiveLevelService _levelService = AdaptiveLevelService();
  UserLearningState? _learningState;

  /// الدروس اللي كمّلهم المتعلم. كنمرروهم لاختيار درس اليوم باش الخطة
  /// ما تعاودش نفس الدرس (كانت كتعاود 11 درس ف 60 يوم).
  Set<String> _completedLessonIds = const <String>{};

  /// مستوى المتعلم بعد التكيّف، محفوظ بين الجلسات (AdaptiveLevelService).
  CefrLevel? _effectiveLevel;
  bool _isLoading = true;
  late final AppLifecycleListener _lifecycle;
  Timer? _streakExpiryTimer;

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(onResume: _refreshStreakDate);
    _loadState();
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    _streakExpiryTimer?.cancel();
    super.dispose();
  }

  void _refreshStreakDate() {
    if (!mounted) return;
    setState(() {});
    _scheduleStreakExpiry();
  }

  void _scheduleStreakExpiry() {
    _streakExpiryTimer?.cancel();
    final now = DateTime.now();
    final state = _learningState;
    final last = state?.lastActivityDate?.toLocal();
    if (state == null || last == null || state.currentStreakOn(now) == 0) {
      return;
    }
    final expiry = DateTime(last.year, last.month, last.day + 2);
    _streakExpiryTimer = Timer(expiry.difference(now), _refreshStreakDate);
  }

  Future<void> _loadState() async {
    final userId = await _sessionRepo.getActiveUserId();
    final state = await _sessionRepo.getUserLearningState();
    final completed = await _contentRepo.getCompletedLessonIds(userId);

    final baseLevel = ref.read(sessionProvider).profile?.currentCefrLevel ??
        ref.read(onboardingProvider).currentLevel;
    final masteredInLeitner = ref
        .read(leitnerProvider)
        .cards
        .values
        .where((card) => card.boxNumber >= 4)
        .length;
    final snapshot = await _levelService.resolve(
      userId: userId,
      baseLevel: baseLevel,
      dayNumber: state.currentActiveDay,
      masteredCount: masteredInLeitner,
    );

    if (!mounted) return;
    setState(() {
      _learningState = state;
      _completedLessonIds = completed;
      _effectiveLevel = snapshot.level;
      _isLoading = false;
    });
    _scheduleStreakExpiry();
  }

  @override
  Widget build(BuildContext context) {
    // من بعد كل جلسة كنساليوها، الشاشة كتعاود تقرا اليوم والدروس المكمّلة.
    ref.listen<int>(planRevisionProvider, (_, __) {
      _loadState();
    });
    final onboarding = ref.watch(onboardingProvider);
    final session = ref.watch(sessionProvider);
    final leitner = ref.watch(leitnerProvider);

    if (_isLoading || _learningState == null) {
      return const Center(
        child: CircularProgressIndicator(color: AppColors.primary),
      );
    }

    final state = _learningState!;
    final currentStreak = state.currentStreakOn(DateTime.now());
    final profile = session.profile;
    final displayName = (profile?.displayName.isNotEmpty ?? false)
        ? profile!.displayName
        : 'المتعلم';
    final currentLevel = profile?.currentCefrLevel ?? onboarding.currentLevel;
    final targetLevel = profile?.targetCefrLevel ?? onboarding.targetLevel;
    final dailyMinutes = profile?.dailyMinutes ?? onboarding.selectedDailyMinutes;
    final activeDay = state.currentActiveDay;
    final totalDays = state.totalPlanDays > 0 ? state.totalPlanDays : onboarding.selectedDays;
    final overallPercent = (state.overallProgressPercentage * 100).round();
    final masteredInLeitner =
        leitner.cards.values.where((c) => c.boxNumber >= 4).length;
    final masteredTotal = state.wordsMasteredCount > masteredInLeitner
        ? state.wordsMasteredCount
        : masteredInLeitner;

    final encounteredIds = leitner.cards.values.map((c) => c.vocabularyItemId).toSet();
    final weakIds = leitner.cards.values
        .where((c) => c.boxNumber <= 2 && c.failureCount > 0)
        .map((c) => c.vocabularyItemId)
        .toSet();
    final masteredIds = leitner.cards.values
        .where((c) => c.boxNumber >= 4)
        .map((c) => c.vocabularyItemId)
        .toSet();

    final dailyBundle = ContentSelectionService.buildDailyBundle(
      dayNumber: activeDay,
      primaryHobbyKey: onboarding.primaryHobby,
      userLevel: currentLevel,
      encounteredWordIds: encounteredIds,
      completedLessonIds: _completedLessonIds,
      weakWordIds: weakIds,
      masteredWordIds: masteredIds,
      dailyMinutes: dailyMinutes,
      levelOverride: _effectiveLevel,
    );
    final todayLesson = dailyBundle.lesson;

    final isTodayDone = state.todayActivitiesCompleted;
    final dayProgress = isTodayDone ? 1.0 : 0.25;

    // نهاية الرحلة: كل أيام الخطة تكملو. قبل هادشي اليوم 60 كان كيبقى
    // بحال أي نهار آخر، بلا أي نهاية ولا خلاصة للمتعلم.
    final planFinished = state.completedDaysCount >= totalDays;

    return RefreshIndicator(
      color: AppColors.primary,
      backgroundColor: AppColors.surface,
      onRefresh: _loadState,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
          const Padding(
            padding: EdgeInsets.only(bottom: 10),
            child: ReviewNowCard(),
          ),
          const Padding(
            padding: EdgeInsets.only(bottom: 10),
            child: _TodayWordsSection(),
          ),
            const ConnectionStatusBanner(),
            const SizedBox(height: 12),

            // 1. بطاقة الترحيب والمستوى والتقدم العام
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(AppDimens.radiusCard),
                border: Border.all(color: AppColors.border),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'أهلاً بك، $displayName',
                              style: const TextStyle(
                                color: AppColors.textPrimary,
                                fontSize: 18,
                                fontWeight: FontWeight.w800,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            const SizedBox(height: 2),
                            Text(
                              'اليوم $activeDay من $totalDays • الهدف: ${targetLevel.code}',
                              style: const TextStyle(
                                color: AppColors.textSecondary,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: AppColors.primaryTurquoiseGlow,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: AppColors.borderTurquoise),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              currentLevel.code,
                              style: const TextStyle(
                                color: AppColors.primary,
                                fontSize: 12,
                                fontWeight: FontWeight.w800,
                                fontFamily: AppTypography.fontLatin,
                              ),
                            ),
                            // سهم كأيقونة، ماشي حرف: Cairo ما فيهش ← →.
                            const Padding(
                              padding: EdgeInsets.symmetric(horizontal: 4),
                              child: Icon(
                                Icons.west_rounded,
                                size: 13,
                                color: AppColors.primary,
                              ),
                            ),
                            Text(
                              targetLevel.code,
                              style: const TextStyle(
                                color: AppColors.primary,
                                fontSize: 12,
                                fontWeight: FontWeight.w800,
                                fontFamily: AppTypography.fontLatin,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'تقدّم الخطة الإجمالي',
                        style: TextStyle(color: AppColors.textSecondary, fontSize: 12),
                      ),
                      Text(
                        '$overallPercent% ($activeDay/$totalDays)',
                        style: const TextStyle(
                          color: AppColors.primary,
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: LinearProgressIndicator(
                      value: state.overallProgressPercentage,
                      minHeight: 8,
                      backgroundColor: AppColors.background,
                      valueColor: const AlwaysStoppedAnimation<Color>(AppColors.primary),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // الإحصائيات الثلاثية
                  Row(
                    children: [
                      Expanded(
                        child: _buildStatMiniBox(
                          icon: Icons.local_fire_department_rounded,
                          value: '$currentStreak',
                          valueKey: const Key('home-current-streak'),
                          label: 'أيام متتالية',
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: _buildStatMiniBox(
                          icon: Icons.auto_awesome_rounded,
                          value: '$masteredTotal',
                          label: 'كلمات متقنة',
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: _buildStatMiniBox(
                          icon: Icons.timer_rounded,
                          value: '$dailyMinutes د',
                          label: 'الدراسة اليومية',
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            const SizedBox(height: 16),

            // 2. الإجراءات السريعة (4 أزرار)
            const Text(
              'إجراءات سريعة',
              style: TextStyle(
                color: AppColors.textPrimary,
                fontSize: 15,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: _quickAction(
                    context,
                    Icons.translate_rounded,
                    'المفردات',
                    '/vocabulary',
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _quickAction(
                    context,
                    Icons.headphones_rounded,
                    'الاستماع',
                    '/listening',
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _quickAction(
                    context,
                    Icons.style_rounded,
                    'المراجعة',
                    '/spaced-repetition',
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _quickAction(
                    context,
                    Icons.insights_rounded,
                    'التقدم',
                    '/stats',
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _quickAction(
                    context,
                    Icons.record_voice_over_rounded,
                    'الصوتيات',
                    '/phonics',
                  ),
                ),
              ],
            ),

            // 2.b جلسة «5 دقايق»: نسخة مصغرة من درس اليوم للنهار المزدحم.
            const SizedBox(height: 12),
            InkWell(
              onTap: () {
                ref.read(selectedLessonIdProvider.notifier).state =
                    todayLesson.id;
                context.push('/quick-session');
              },
              borderRadius: BorderRadius.circular(AppDimens.radiusCard),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(AppDimens.radiusCard),
                  border: Border.all(color: AppColors.borderTurquoise),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.bolt_rounded, color: AppColors.primary, size: 22),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            isTodayDone
                                ? 'نهارك عامر؟ جلسة 5 دقايق باش تثبّت'
                                : 'نهار مزدحم؟ جلسة 5 دقايق وكافي',
                            style: AppTypography.body.copyWith(
                              color: AppColors.textPrimary,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'نفس كلمات درس اليوم، تمارين أقصر، واليوم كيتحسب كامل.',
                            style: AppTypography.caption.copyWith(
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    const Icon(Icons.arrow_forward_ios_rounded,
                        color: AppColors.primary, size: 14),
                  ],
                ),
              ),
            ),

            // 3. تنبيه الاستدراك عند وجود أيام فائتة
            if (state.hasMissedDays) ...[
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.accentAmber.withValues(alpha: 0.5)),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.history_toggle_off_rounded, color: AppColors.accentAmber, size: 24),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'وضع الاستدراك متاح (${state.missedDaysCount} أيام)',
                            style: const TextStyle(
                              color: AppColors.accentAmber,
                              fontSize: 13,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 2),
                          const Text(
                            'خطتك محفوظة تماماً ولم يفتك أي درس؛ تابع من حيث توقفت بأمان.',
                            style: TextStyle(color: AppColors.textSecondary, fontSize: 11),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],

            const SizedBox(height: 16),

            // 4. الدرس المقترح لليوم وتفاصيل خطة اليوم
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(AppDimens.radiusCard),
                border: Border.all(color: AppColors.borderTurquoise),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: AppColors.primaryTurquoiseGlow,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          isTodayDone ? 'جلسة اليوم مكتملة ✓' : 'درس اليوم المقترح • ${todayLesson.cefrLevel}',
                          style: const TextStyle(
                            color: AppColors.primary,
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      Flexible(
                        child: Text(
                          todayLesson.topicNameAr,
                          style: const TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    todayLesson.titleAr,
                    style: const TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    todayLesson.titleEn,
                    style: const TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 12.5,
                      fontFamily: AppTypography.fontLatin,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    todayLesson.summaryAr,
                    style: const TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 12,
                      height: 1.45,
                    ),
                  ),
                  if (todayLesson.objectiveAr.isNotEmpty) ...[
                    const SizedBox(height: 6),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Icon(Icons.flag_rounded,
                            color: AppColors.primary, size: 15),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            todayLesson.objectiveAr,
                            style: const TextStyle(
                              color: AppColors.primary,
                              fontSize: 12,
                              height: 1.45,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                  const SizedBox(height: 14),

                  // شريط إنجاز جلسة اليوم
                  Row(
                    children: [
                      Expanded(
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(6),
                          child: LinearProgressIndicator(
                            value: dayProgress,
                            minHeight: 7,
                            backgroundColor: AppColors.background,
                            valueColor: const AlwaysStoppedAnimation<Color>(AppColors.primary),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Text(
                        isTodayDone ? '100%' : '25%',
                        style: const TextStyle(
                          color: AppColors.primary,
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),

                  // خطة اليوم المختصرة (فصل الجديد عن المراجعة والضعيفة والمتقنة)
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppColors.background,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        _buildPlanSegment('${dailyBundle.newVocabulary.length}', 'جديدة'),
                        _buildPlanSegment('${dailyBundle.reviewVocabulary.length}', 'مراجعة'),
                        _buildPlanSegment('${dailyBundle.weakWordsToPractice.length}', 'تحتاج تركيز'),
                        _buildPlanSegment('${dailyBundle.masteredWordsCount}', 'متقنة'),
                      ],
                    ),
                  ),
                  const SizedBox(height: 10),
                  InkWell(
                    onTap: () => context.push('/pronunciation-practice'),
                    borderRadius: BorderRadius.circular(12),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
                      decoration: BoxDecoration(
                        color: AppColors.background,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.mic_rounded, color: AppColors.primary, size: 17),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              dailyBundle.dailyPronunciationTargetAr,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(color: AppColors.textSecondary, fontSize: 11),
                            ),
                          ),
                          const Icon(Icons.arrow_forward_ios_rounded, color: AppColors.primary, size: 13),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),

                  if (planFinished) ...[
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: AppColors.primaryTurquoiseGlow,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: AppColors.primary),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Row(
                            children: [
                              Icon(Icons.emoji_events_rounded,
                                  color: AppColors.primary, size: 22),
                              SizedBox(width: 8),
                              Text(
                                'كمّلت رحلة 60 يوم!',
                                style: TextStyle(
                                  color: AppColors.primary,
                                  fontSize: 15,
                                  fontWeight: FontWeight.w900,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'وصلت لآخر يوم فخطتك: ${state.completedDaysCount} يوم مكمّل، '
                            'سلسلة $currentStreak يوم، و$masteredTotal كلمة متقنة. '
                            'دابا الوقت باش تثبّت: راجع كلماتك، وجرّب دروس «تدريب زايد» باش تكمل بلا ما تبدل خطتك.',
                            style: const TextStyle(
                              color: AppColors.textSecondary,
                              fontSize: 12,
                              height: 1.5,
                            ),
                          ),
                          const SizedBox(height: 12),
                          Row(
                            children: [
                              Expanded(
                                child: OutlinedButton.icon(
                                  onPressed: () => context.push('/spaced-repetition'),
                                  icon: const Icon(Icons.style_rounded,
                                      size: 16, color: AppColors.primary),
                                  label: const Text(
                                    'راجع كلماتك',
                                    style: TextStyle(
                                        color: AppColors.primary, fontSize: 12),
                                  ),
                                  style: OutlinedButton.styleFrom(
                                    side: const BorderSide(color: AppColors.primary),
                                    shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(12)),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: OutlinedButton.icon(
                                  onPressed: () => context.push('/extra-practice'),
                                  icon: const Icon(Icons.auto_awesome_rounded,
                                      size: 16, color: AppColors.primary),
                                  label: const Text(
                                    'تدريب زايد',
                                    style: TextStyle(
                                        color: AppColors.primary, fontSize: 12),
                                  ),
                                  style: OutlinedButton.styleFrom(
                                    side: const BorderSide(color: AppColors.primary),
                                    shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(12)),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 10),
                  ] else
                  SizedBox(
                    width: double.infinity,
                    height: 48,
                    child: ElevatedButton.icon(
                      onPressed: () {
                        // نمرّر درس اليوم المعروض في البطاقة حتى تفتح شاشة الدرس
                        // نفس المحتوى بدل وحدة الهواية الافتراضية
                        ref.read(selectedLessonIdProvider.notifier).state =
                            dailyBundle.lesson.id;
                        context.push('/lesson');
                      },
                      icon: Icon(
                        isTodayDone ? Icons.replay_rounded : Icons.play_arrow_rounded,
                        size: 20,
                      ),
                      label: Text(
                        isTodayDone
                            ? 'مراجعة جلسة اليوم $activeDay'
                            : 'ابدأ جلسة اليوم $activeDay ($dailyMinutes دقيقة)',
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      onPressed: () => context.push(
                        '/voice-tutor?scenario=${dailyBundle.suggestedVoiceScenario}',
                      ),
                      icon: const Icon(Icons.record_voice_over_rounded, size: 17, color: AppColors.primary),
                      label: const Text(
                        'محادثة صوتية سريعة لهذا الدرس (اختياري)',
                        style: TextStyle(color: AppColors.primary, fontSize: 12, fontWeight: FontWeight.bold),
                      ),
                      style: OutlinedButton.styleFrom(
                        side: const BorderSide(color: AppColors.borderTurquoise),
                        padding: const EdgeInsets.symmetric(vertical: 10),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      onPressed: () {
                        ref.read(selectedLessonIdProvider.notifier).state =
                            dailyBundle.lesson.id;
                        context.push('/production-practice');
                      },
                      icon: const Icon(Icons.edit_note_rounded, size: 18, color: AppColors.primary),
                      label: const Text(
                        'تدريب الإنتاج: اكتب جملة من عندك (تصحيح محلي)',
                        style: TextStyle(color: AppColors.primary, fontSize: 12, fontWeight: FontWeight.bold),
                      ),
                      style: OutlinedButton.styleFrom(
                        side: const BorderSide(color: AppColors.borderTurquoise),
                        padding: const EdgeInsets.symmetric(vertical: 10),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 16),

            // 5. توقع المستوى بناءً على الالتزام الحالي
            _buildForecastCard(onboarding.prediction),
          ],
        ),
      ),
    );
  }

  Widget _quickAction(
    BuildContext context,
    IconData icon,
    String label,
    String route,
  ) {
    return InkWell(
      onTap: () => context.push(route),
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 6),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.border),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: AppColors.primary, size: 22),
            const SizedBox(height: 6),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: AppColors.textPrimary,
                fontSize: 11.5,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatMiniBox({
    required IconData icon,
    required String value,
    required String label,
    Key? valueKey,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        children: [
          Icon(icon, color: AppColors.primary, size: 18),
          const SizedBox(height: 4),
          Text(
            value,
            key: valueKey,
            style: const TextStyle(
              color: AppColors.textPrimary,
              fontSize: 15,
              fontWeight: FontWeight.w800,
            ),
          ),
          Text(
            label,
            style: const TextStyle(
              color: AppColors.textSecondary,
              fontSize: 10,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPlanSegment(String count, String label) {
    return Column(
      children: [
        Text(
          count,
          style: const TextStyle(
            color: AppColors.primary,
            fontSize: 15,
            fontWeight: FontWeight.w800,
          ),
        ),
        Text(
          label,
          style: const TextStyle(
            color: AppColors.textSecondary,
            fontSize: 10.5,
          ),
        ),
      ],
    );
  }

  Widget _buildForecastCard(dynamic prediction) {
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
          const Row(
            children: [
              Icon(Icons.insights_rounded, color: AppColors.primary, size: 18),
              SizedBox(width: 8),
              Expanded(
                child: Text(
                  'المسار المتوقع لمستوى CEFR',
                  style: TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 13.5,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _buildPredictionTile(
                  'محافظ',
                  prediction.conservativeLevel.code,
                  AppColors.textSecondary,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _buildPredictionTile(
                  'التزام يومي',
                  prediction.optimisticLevel.code,
                  AppColors.primary,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _buildPredictionTile(
                  'هدفك',
                  prediction.targetLevel.code,
                  AppColors.textPrimary,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildPredictionTile(String title, String code, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Text(
            title,
            style: const TextStyle(color: AppColors.textSecondary, fontSize: 10),
          ),
          const SizedBox(height: 2),
          Text(
            code,
            style: TextStyle(
              color: color,
              fontSize: 18,
              fontWeight: FontWeight.w800,
              fontFamily: AppTypography.fontLatin,
            ),
          ),
        ],
      ),
    );
  }
}


/// كلمات اليوم من جدول المراجعة (الكلمات الجديدة اللي دخلو اليوم).
class _TodayWordsSection extends ConsumerWidget {
  const _TodayWordsSection();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(leitnerProvider);
    final cards = state.todayNewWords(limit: 8);
    if (cards.isEmpty) return const SizedBox.shrink();
    final words = <TodayWordEntry>[];
    for (final card in cards) {
      for (final lesson in ComprehensiveCurriculumData.allLessons) {
        var found = false;
        for (final word in lesson.vocabulary) {
          if (word['id'] == card.vocabularyItemId) {
            words.add(TodayWordEntry(
              word: word['en'] ?? card.vocabularyItemId,
              meaningAr: word['ar'] ?? '',
            ));
            found = true;
            break;
          }
        }
        if (found) break;
      }
    }
    if (words.isEmpty) return const SizedBox.shrink();
    return TodayWordsCard(words: words);
  }
}
