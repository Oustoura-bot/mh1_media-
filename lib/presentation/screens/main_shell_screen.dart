import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/services/content_selection_service.dart';
import '../../core/services/home_widget_plan.dart';
import '../../core/services/home_widget_service.dart';
import '../../core/services/vocabulary_index.dart';
import '../../core/theme/app_theme.dart';
import '../../data/datasources/local/content/comprehensive_curriculum_data.dart';
import '../../data/repositories/content_repository.dart';
import '../../data/repositories/user_session_repository.dart';
import '../../domain/models/progress_models.dart';
import '../providers/leitner_provider.dart';
import '../providers/onboarding_provider.dart';
import '../../core/services/whatsapp_channel_prompt.dart';
import '../widgets/whatsapp_channel_dialog.dart';
import '../providers/selected_lesson_provider.dart';
import '../providers/selected_lessons_topic_provider.dart';
import '../providers/tutor_provider.dart';
import '../providers/navigation_provider.dart';
import '../providers/session_provider.dart';
import '../widgets/connection_status_banner.dart';
import '../widgets/custom_bottom_nav.dart';
import '../widgets/custom_top_bar.dart';
import '../widgets/review_now_card.dart';
import 'plan_dashboard_screen.dart';

/// الشاشة الهيكلية الرئيسية (Shell Screen)
/// تحافظ على حالة التبويبات الخمسة عبر IndexedStack وتعرض بيانات حقيقية ديناميكية
class MainShellScreen extends ConsumerStatefulWidget {
  const MainShellScreen({super.key});

  @override
  ConsumerState<MainShellScreen> createState() => _MainShellScreenState();
}

class _MainShellScreenState extends ConsumerState<MainShellScreen> {
  final UserSessionRepository _sessionRepo = UserSessionRepository();
  final ContentRepository _contentRepo = ContentRepository();
  UserLearningState? _learningState;

  /// الدروس اللي كمّلهم المتعلم فعلاً (باش العلامة ✓ تكون صحيحة).
  Set<String> _completedLessonIds = const <String>{};

  @override
  void initState() {
    super.initState();
    _refreshLocalStats();
    // أول تحديث للودجت بعد ما يتزاد فالشاشة الرئيسية (ما كيديرش والو إلا ما كانش مضاف).
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _syncHomeWidget(ref.read(leitnerProvider));
      _maybeShowWhatsappChannelPrompt();
    });
  }

  /// نافذة قناة واتساب: كتبان مرة وحدة فأول دخول للرئيسية من بعد التسجيل.
  /// «تجاهل» كتساليها نهائياً، وسطر «حول» كيبقى كيرجع ليها.
  Future<void> _maybeShowWhatsappChannelPrompt() async {
    if (!mounted) return;
    final profile = ref.read(sessionProvider).profile;
    if (profile == null || profile.planStartedAt == null) return;
    const prompt = WhatsappChannelPrompt();
    if (!await prompt.shouldShow(profile.userId)) return;
    if (!mounted) return;
    await prompt.markShown(profile.userId);
    if (!mounted) return;
    await showWhatsappChannelDialog(context);
  }

  /// كيكتب كلمة اليوم وعدد المستحق فودجت الشاشة الرئيسية.
  void _syncHomeWidget(LeitnerState state) {
    if (!state.isLoaded) return;
    final plan = HomeWidgetPlan.build(
      cards: state.cards.values,
      vocabulary: VocabularyIndex.byId,
      fallbackWords: VocabularyIndex.firstWords(10),
      dueCount: state.dueCards.length,
    );
    HomeWidgetService.syncPlan(plan);
  }

  Future<void> _refreshLocalStats() async {
    final userId = await _sessionRepo.getActiveUserId();
    final state = await _sessionRepo.getUserLearningState();
    final completed = await _contentRepo.getCompletedLessonIds(userId);
    if (!mounted) return;
    setState(() {
      _learningState = state;
      _completedLessonIds = completed;
    });
  }

  @override
  Widget build(BuildContext context) {
    final activeTab = ref.watch(activeTabProvider);
    // كل تبديل فبطاقات المراجعة (من بعد جلسة، ولا تحميل) كيحدّث الودجت.
    ref.listen<LeitnerState>(leitnerProvider, (previous, next) {
      _syncHomeWidget(next);
    });

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: CustomTopBar(
        onMenuPressed: () => context.push('/about'),
        onRefreshPressed: () async {
          await _refreshLocalStats();
          if (!context.mounted) return;
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('تم تحديث بيانات الخطة والتقدم المحلي'),
              duration: Duration(seconds: 1),
            ),
          );
        },
      ),
      body: IndexedStack(
        index: activeTab.index,
        children: [
          const PlanDashboardScreen(),
          _buildLessonsTab(context),
          _buildSpacedReviewTab(context),
          _buildTutorTab(context),
          _buildStatsTab(context),
        ],
      ),
      bottomNavigationBar: CustomBottomNav(
        currentTab: activeTab,
        onTabSelected: (tab) {
          ref.read(activeTabProvider.notifier).state = tab;
          if (tab == MainTab.stats || tab == MainTab.lessons) {
            _refreshLocalStats();
          }
        },
      ),
    );
  }

  /// تبويب الدروس والوحدات التعليمية الديناميكي
  Widget _buildLessonsTab(BuildContext context) {
    final selectedTopic = ref.watch(selectedLessonsTopicProvider);
    final lessons = selectedTopic == 'all'
        ? ComprehensiveCurriculumData.lessonsByLevel
        : ComprehensiveCurriculumData.getLessonsByTopic(selectedTopic);
    // درس اليوم الحقيقي (نفس اللي كيبان فلوحة الخطة)، ماشي كل درس رقمه
    // كيساوي رقم النهار — قبل هادشي كانو عشرة دروس كيبانو «حاليين».
    final onboarding = ref.watch(onboardingProvider);
    final profile = ref.watch(sessionProvider).profile;
    final activeDay = _learningState?.currentActiveDay ?? 1;
    final todayLessonId = ContentSelectionService.buildDailyBundle(
      dayNumber: activeDay,
      primaryHobbyKey: onboarding.primaryHobby,
      userLevel: profile?.currentCefrLevel ?? onboarding.currentLevel,
      encounteredWordIds: const <String>{},
      completedLessonIds: _completedLessonIds,
      dailyMinutes: profile?.dailyMinutes ?? onboarding.selectedDailyMinutes,
    ).lesson.id;

    // كلشي داخل CustomScrollView وحدة: البطاقات واللائحة كيتزحلقو بجوج،
    // إذن حتى شي حاجة ما كتّقص ولا كتغرق تحت شريط التنقل فالشاشة القصيرة.
    return CustomScrollView(
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(18, 14, 18, 8),
          sliver: SliverToBoxAdapter(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Flexible(
                      child: Text(
                        'مسار الدروس اليومية',
                        style: TextStyle(
                          color: AppColors.textPrimary,
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    TextButton.icon(
                      onPressed: () => context.push('/vocabulary'),
                      icon: const Icon(Icons.menu_book_rounded,
                          size: 16, color: AppColors.primary),
                      label: const Text(
                        'المفردات',
                        style: TextStyle(
                            color: AppColors.primary,
                            fontSize: 12,
                            fontWeight: FontWeight.bold),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                // المواضيع ولّات فشاشة بوحدها: هاد الزر هو المدخل ليها،
                // وكيبان فيه الموضوع المختار باش تعرف علاش اللائحة مصفّاة.
                _buildTopicsEntry(context, selectedTopic),
                const SizedBox(height: 10),
                // «راجع دابا»: جلسة قصيرة بكلمات مستحقة اليوم
                const ReviewNowCard(),
                const SizedBox(height: 10),
                // وضع الظل الصوتي: سمع، عاود بصوتك، وقارن (الصوت مرفق، بلا إنترنت)
                InkWell(
                  borderRadius: BorderRadius.circular(18),
                  onTap: () => context.push('/shadowing'),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 14, vertical: 12),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 34,
                          height: 34,
                          decoration: BoxDecoration(
                            color: AppColors.primaryTurquoiseGlow,
                            borderRadius: BorderRadius.circular(10),
                            border:
                                Border.all(color: AppColors.borderTurquoise),
                          ),
                          child: const Icon(Icons.record_voice_over_rounded,
                              color: AppColors.primary, size: 18),
                        ),
                        const SizedBox(width: 10),
                        const Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'الظل الصوتي (Shadowing)',
                                style: TextStyle(
                                  color: AppColors.textPrimary,
                                  fontSize: 13,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              SizedBox(height: 3),
                              Text(
                                'سمع، عاود بصوتك، وقارن — الصوت مرفق مع التطبيق',
                                style: TextStyle(
                                    color: AppColors.textSecondary,
                                    fontSize: 10.5),
                              ),
                            ],
                          ),
                        ),
                        const Icon(Icons.chevron_left_rounded,
                            color: AppColors.primary, size: 18),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                // «قولها بالإنجليزية»: معنى بالعربية ← المتعلم كيقولها بالإنجليزية
                // ← تصحيح فوري بالصوت، كلشي محلي.
                InkWell(
                  borderRadius: BorderRadius.circular(18),
                  onTap: () => context.push('/say-it'),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 14, vertical: 12),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 34,
                          height: 34,
                          decoration: BoxDecoration(
                            color: AppColors.primaryTurquoiseGlow,
                            borderRadius: BorderRadius.circular(10),
                            border:
                                Border.all(color: AppColors.borderTurquoise),
                          ),
                          child: const Icon(Icons.translate_rounded,
                              color: AppColors.primary, size: 18),
                        ),
                        const SizedBox(width: 10),
                        const Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'قولها بالإنجليزية',
                                style: TextStyle(
                                  color: AppColors.textPrimary,
                                  fontSize: 13,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              SizedBox(height: 3),
                              // سطرين بالماكسيموم: الكارطة كتبقى بنفس علو اللي حداها.
                              Text(
                                'قول الجملة بالإنجليزية، وكتصلح فوراً',
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                    color: AppColors.textSecondary,
                                    fontSize: 10.5),
                              ),
                            ],
                          ),
                        ),
                        const Icon(Icons.chevron_left_rounded,
                            color: AppColors.primary, size: 18),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                // تدريب زايد: دروس اختيارية برا خطة 60 يوم
                InkWell(
                  borderRadius: BorderRadius.circular(18),
                  onTap: () => context.push('/extra-practice'),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 14, vertical: 12),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: AppColors.borderTurquoise),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 30,
                          height: 30,
                          decoration: BoxDecoration(
                            color: AppColors.primaryTurquoiseGlow,
                            borderRadius: BorderRadius.circular(9),
                            border:
                                Border.all(color: AppColors.borderTurquoise),
                          ),
                          child: const Icon(Icons.auto_awesome_rounded,
                              color: AppColors.primary, size: 16),
                        ),
                        const SizedBox(width: 10),
                        const Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'تدريب زايد (اختياري)',
                                style: TextStyle(
                                  color: AppColors.textPrimary,
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              SizedBox(height: 3),
                              Text(
                                'دروس إضافية برا خطة 60 يوم — ما كتبدلش مسارك',
                                style: TextStyle(
                                    color: AppColors.textSecondary,
                                    fontSize: 10.5),
                              ),
                            ],
                          ),
                        ),
                        const Icon(Icons.chevron_left_rounded,
                            color: AppColors.primary, size: 18),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                // كتابة فقرة: موضوع لكل مستوى + تصحيح محلي + دفتر
                InkWell(
                  borderRadius: BorderRadius.circular(18),
                  onTap: () => context.push('/writing'),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 14, vertical: 12),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 30,
                          height: 30,
                          decoration: BoxDecoration(
                            color: AppColors.primaryTurquoiseGlow,
                            borderRadius: BorderRadius.circular(9),
                            border:
                                Border.all(color: AppColors.borderTurquoise),
                          ),
                          child: const Icon(Icons.edit_note_rounded,
                              color: AppColors.primary, size: 16),
                        ),
                        const SizedBox(width: 10),
                        const Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'كتابة فقرة',
                                style: TextStyle(
                                  color: AppColors.textPrimary,
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              SizedBox(height: 3),
                              Text(
                                'حجاجية، وصفية، سردية، تفسيرية ورأي — تصحيح بلا إنترنت ودفتر',
                                style: TextStyle(
                                    color: AppColors.textSecondary,
                                    fontSize: 10.5),
                              ),
                            ],
                          ),
                        ),
                        const Icon(Icons.chevron_left_rounded,
                            color: AppColors.primary, size: 18),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                // كلماتي الصعيبة: قاموس شخصي من غلطات المستخدم
                InkWell(
                  borderRadius: BorderRadius.circular(18),
                  onTap: () => context.push('/dictionary'),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 14, vertical: 12),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 30,
                          height: 30,
                          decoration: BoxDecoration(
                            color: AppColors.primaryTurquoiseGlow,
                            borderRadius: BorderRadius.circular(9),
                            border:
                                Border.all(color: AppColors.borderTurquoise),
                          ),
                          child: const Icon(Icons.bookmark_rounded,
                              color: AppColors.primary, size: 16),
                        ),
                        const SizedBox(width: 10),
                        const Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'كلماتي الصعيبة',
                                style: TextStyle(
                                  color: AppColors.textPrimary,
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              SizedBox(height: 3),
                              Text(
                                'كل غلطة كتتسجل هنا — مراجعة سريعة 5 دقائق',
                                style: TextStyle(
                                    color: AppColors.textSecondary,
                                    fontSize: 10.5),
                              ),
                            ],
                          ),
                        ),
                        const Icon(Icons.chevron_left_rounded,
                            color: AppColors.primary, size: 18),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                // قصص قصيرة متدرجة: قصة دقيقة لكل مستوى
                InkWell(
                  borderRadius: BorderRadius.circular(18),
                  onTap: () => context.push('/stories'),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 14, vertical: 12),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 30,
                          height: 30,
                          decoration: BoxDecoration(
                            color: AppColors.primaryTurquoiseGlow,
                            borderRadius: BorderRadius.circular(9),
                            border:
                                Border.all(color: AppColors.borderTurquoise),
                          ),
                          child: const Icon(Icons.auto_stories_rounded,
                              color: AppColors.primary, size: 16),
                        ),
                        const SizedBox(width: 10),
                        const Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'قصص قصيرة',
                                style: TextStyle(
                                  color: AppColors.textPrimary,
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              SizedBox(height: 3),
                              Text(
                                'قصة دقيقة لكل مستوى — دوس على الكلمة باش تشوف ترجمتها',
                                style: TextStyle(
                                    color: AppColors.textSecondary,
                                    fontSize: 10.5),
                              ),
                            ],
                          ),
                        ),
                        const Icon(Icons.chevron_left_rounded,
                            color: AppColors.primary, size: 18),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                // بودكاست: 20 حلقة بصوت حقيقي، 5 لكل مستوى
                InkWell(
                  borderRadius: BorderRadius.circular(18),
                  onTap: () => context.push('/podcast'),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 14, vertical: 12),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 30,
                          height: 30,
                          decoration: BoxDecoration(
                            color: AppColors.primaryTurquoiseGlow,
                            borderRadius: BorderRadius.circular(9),
                            border:
                                Border.all(color: AppColors.borderTurquoise),
                          ),
                          child: const Icon(Icons.podcasts_rounded,
                              color: AppColors.primary, size: 16),
                        ),
                        const SizedBox(width: 10),
                        const Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'البودكاست',
                                style: TextStyle(
                                  color: AppColors.textPrimary,
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              SizedBox(height: 3),
                              Text(
                                '20 حلقة بصوت حقيقي، 5 لكل مستوى — كتخدم بلا إنترنت',
                                style: TextStyle(
                                    color: AppColors.textSecondary,
                                    fontSize: 10.5),
                              ),
                            ],
                          ),
                        ),
                        const Icon(Icons.chevron_left_rounded,
                            color: AppColors.primary, size: 18),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                // دروس القواعد: 21 درس قصير بالدارجة مع أمثلة وتمارين
                InkWell(
                  borderRadius: BorderRadius.circular(18),
                  onTap: () => context.push('/grammar'),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 14, vertical: 12),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: AppColors.borderTurquoise),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 30,
                          height: 30,
                          decoration: BoxDecoration(
                            color: AppColors.primaryTurquoiseGlow,
                            borderRadius: BorderRadius.circular(9),
                            border:
                                Border.all(color: AppColors.borderTurquoise),
                          ),
                          child: const Icon(Icons.school_rounded,
                              color: AppColors.primary, size: 16),
                        ),
                        const SizedBox(width: 10),
                        const Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'دروس القواعد',
                                style: TextStyle(
                                  color: AppColors.textPrimary,
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              SizedBox(height: 3),
                              Text(
                                '21 درس قصير: شرح بالدارجة، أمثلة، وتمرين — بلا إنترنت',
                                style: TextStyle(
                                    color: AppColors.textSecondary,
                                    fontSize: 10.5),
                              ),
                            ],
                          ),
                        ),
                        const Icon(Icons.chevron_left_rounded,
                            color: AppColors.primary, size: 18),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(18, 4, 18, 4),
            child: Material(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(16),
              child: InkWell(
                borderRadius: BorderRadius.circular(16),
                onTap: () => context.push('/phonics'),
                child: Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppColors.borderTurquoise),
                  ),
                  child: const Row(
                    children: [
                      Icon(Icons.record_voice_over_rounded,
                          color: AppColors.primary),
                      SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          'أصوات الإنجليزية (Phonics): تعلّم نطق الحروف والأصوات',
                          style: TextStyle(
                              color: AppColors.textPrimary,
                              fontWeight: FontWeight.bold,
                              fontSize: 14),
                        ),
                      ),
                      Icon(Icons.chevron_left_rounded,
                          color: AppColors.primary),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(18, 8, 18, 20),
          sliver: SliverList.separated(
            itemCount: lessons.length,
            separatorBuilder: (_, __) => const SizedBox(height: 10),
            itemBuilder: (context, index) {
              final lesson = lessons[index];
              final isCompleted = _completedLessonIds.contains(lesson.id);
              final isCurrent = !isCompleted && lesson.id == todayLessonId;

              return InkWell(
                onTap: () {
                  ref.read(selectedLessonIdProvider.notifier).state = lesson.id;
                  context.push('/lesson');
                },
                borderRadius: BorderRadius.circular(AppDimens.radiusCard),
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(AppDimens.radiusCard),
                    border: Border.all(
                      color: isCurrent ? AppColors.primary : AppColors.border,
                      width: isCurrent ? 1.5 : 1,
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 10, vertical: 3),
                            decoration: BoxDecoration(
                              color: AppColors.primaryTurquoiseGlow,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              '${lesson.cefrLevel} • ${lesson.topicNameAr}',
                              style: const TextStyle(
                                color: AppColors.primary,
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          Icon(
                            isCompleted
                                ? Icons.check_circle_rounded
                                : Icons.play_circle_fill_rounded,
                            color: AppColors.primary,
                            size: 24,
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Text(
                        lesson.titleAr,
                        style: const TextStyle(
                          color: AppColors.textPrimary,
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        lesson.titleEn,
                        style: const TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 12,
                          fontFamily: AppTypography.fontLatin,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        '${lesson.vocabulary.length} مفردات • ${lesson.phrases.length} عبارات • حوار ${lesson.dialogue.length} أسطر',
                        style: const TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 11,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  /// زر «المواضيع»: المدخل لشاشة المواضيع، وكيبان فيه الموضوع المختار دابا.
  /// نفس شكل الشيبات القديمة ولكن واحد فقط، إذن ما كيعمّرش الشاشة.
  Widget _buildTopicsEntry(BuildContext context, String selectedTopic) {
    final topicName = selectedTopic == 'all'
        ? 'الكل'
        : ComprehensiveCurriculumData.topics.firstWhere(
            (t) => t['key'] == selectedTopic,
            orElse: () => const <String, String>{'nameAr': 'الكل'},
          )['nameAr']!;
    final isFiltered = selectedTopic != 'all';

    return Align(
      alignment: AlignmentDirectional.centerStart,
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: () => context.push('/lessons-topics'),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color:
                isFiltered ? AppColors.primaryTurquoiseGlow : AppColors.surface,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
                color: isFiltered ? AppColors.primary : AppColors.border),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.tune_rounded,
                  size: 14, color: AppColors.primary),
              const SizedBox(width: 6),
              Text(
                'المواضيع: $topicName',
                style: const TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 11.5,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(width: 2),
              const Icon(Icons.expand_more_rounded,
                  size: 16, color: AppColors.primary),
            ],
          ),
        ),
      ),
    );
  }

  /// تبويب المراجعة المتباعدة المتصل بمحرك لايتنر الحقيقي
  Widget _buildSpacedReviewTab(BuildContext context) {
    final leitnerState = ref.watch(leitnerProvider);
    final dueCards = leitnerState.dueCards;
    final boxCounts = leitnerState.boxCounts;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text(
            'المراجعة المتباعدة (نظام لايتنر)',
            style: TextStyle(
              color: AppColors.textPrimary,
              fontSize: 18,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'بطاقات مستحقة اليوم: ${dueCards.length} • إتقان طويل المدى: ${leitnerState.longTermMasteryPercentage.toStringAsFixed(0)}%',
            style:
                const TextStyle(color: AppColors.textSecondary, fontSize: 12),
          ),
          const SizedBox(height: 16),

          // صناديق لايتنر الخمسة الحقيقية
          Row(
            children: List.generate(5, (i) {
              final box = i + 1;
              final count = boxCounts[box] ?? 0;
              return Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 3),
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Column(
                      children: [
                        Text(
                          '$count',
                          style: const TextStyle(
                            color: AppColors.primary,
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'صندوق $box',
                          style: const TextStyle(
                            color: AppColors.textPrimary,
                            fontSize: 10.5,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }),
          ),
          const SizedBox(height: 18),

          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(AppDimens.radiusCard),
              border: Border.all(color: AppColors.borderTurquoise),
            ),
            child: Column(
              children: [
                Icon(
                  dueCards.isEmpty
                      ? Icons.verified_rounded
                      : Icons.style_rounded,
                  color: AppColors.primary,
                  size: 46,
                ),
                const SizedBox(height: 12),
                Text(
                  dueCards.isEmpty
                      ? 'أنهيت مراجعة جميع البطاقات المستحقة اليوم!'
                      : 'لديك ${dueCards.length} بطاقة جاهزة للمراجعة السياقية',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  dueCards.isEmpty
                      ? 'جميع كلماتك موزعة على الصناديق وفق منحنى إبينغهاوس. يمكنك استعراض الصناديق أو بدء درس جديد.'
                      : 'تُقيّم الكلمات عبر الصناديق الخمسة وتعود الكلمات الصعبة للمراجعة المكثفة تلقائياً.',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 12,
                      height: 1.5),
                ),
                const SizedBox(height: 18),
                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: ElevatedButton.icon(
                    onPressed: () => context.push('/spaced-repetition'),
                    icon: const Icon(Icons.play_arrow_rounded),
                    label: Text(
                      dueCards.isEmpty
                          ? 'استعراض الصناديق الخمسة'
                          : 'بدء جلسة المراجعة الآن',
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// تبويب المساعد الذكي (يدعم Online و Offline لجميع السيناريوهات الحياتية)
  Widget _buildTutorTab(BuildContext context) {
    final scenarios = [
      {
        'id': 'airport',
        'titleAr': 'المطار وإجراءات السفر',
        'titleEn': 'Airport Check-in & Travel',
        'icon': Icons.flight_takeoff_rounded,
      },
      {
        'id': 'hotel',
        'titleAr': 'الفندق والاستقبال',
        'titleEn': 'Hotel Reception & Room Service',
        'icon': Icons.hotel_rounded,
      },
      {
        'id': 'restaurant',
        'titleAr': 'المطعم وطلب الطعام',
        'titleEn': 'Ordering Food at a Restaurant',
        'icon': Icons.restaurant_rounded,
      },
      {
        'id': 'business',
        'titleAr': 'العمل والمقابلات المهنية',
        'titleEn': 'Workplace & Job Interviews',
        'icon': Icons.work_outline_rounded,
      },
      {
        'id': 'study',
        'titleAr': 'الدراسة والجامعة',
        'titleEn': 'University & Study Discussions',
        'icon': Icons.school_rounded,
      },
      {
        'id': 'shopping',
        'titleAr': 'المتجر والتسوق',
        'titleEn': 'Shopping & Asking Prices',
        'icon': Icons.shopping_bag_rounded,
      },
      {
        'id': 'health',
        'titleAr': 'الصحة والعيادة الطبية',
        'titleEn': 'Health & Doctor Consultation',
        'icon': Icons.medical_services_rounded,
      },
      {
        'id': 'football_tactics',
        'titleAr': 'كرة القدم والرياضة',
        'titleEn': 'Football Tactics & Sports Talk',
        'icon': Icons.sports_soccer_rounded,
      },
      {
        'id': 'tech_review',
        'titleAr': 'التقنية والبرمجة',
        'titleEn': 'Software & Tech Discussions',
        'icon': Icons.code_rounded,
      },
      {
        'id': 'introductions',
        'titleAr': 'الحياة اليومية والتعارف',
        'titleEn': 'Daily Life & Small Talk',
        'icon': Icons.waving_hand_rounded,
      },
    ];

    // مجال المستخدم المختار يظهر أولاً في قائمة المحادثة
    final mine = TutorNotifier.scenarioForHobby(
        ref.watch(onboardingProvider).primaryHobby);
    scenarios.sort((a, b) {
      final ai = a['id'] == mine ? 0 : 1;
      final bi = b['id'] == mine ? 0 : 1;
      return ai.compareTo(bi);
    });

    return ListView(
      padding: const EdgeInsets.all(18),
      children: [
        const Text(
          'المساعد الذكي للمحادثة',
          style: TextStyle(
            color: AppColors.textPrimary,
            fontSize: 18,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 4),
        const Text(
          'يعمل محلياً دون إنترنت تلقائياً، ويتصل بالمساعد الذكي السحابي عند التوفر مع شرح الأخطاء واقتراح الصياغة الطبيعية.',
          style: TextStyle(color: AppColors.textSecondary, fontSize: 12),
        ),
        const SizedBox(height: 12),
        const ConnectionStatusBanner(),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: ElevatedButton.icon(
                onPressed: () => context.push('/voice-tutor'),
                icon: const Icon(Icons.mic_rounded, size: 18),
                label: const Text('المحادثة الصوتية',
                    style: TextStyle(fontSize: 12)),
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14)),
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: OutlinedButton.icon(
                onPressed: () => context.push('/pronunciation-practice'),
                icon: const Icon(Icons.record_voice_over_rounded,
                    size: 18, color: AppColors.primary),
                label: const Text(
                  'تدريب النطق',
                  style: TextStyle(
                      color: AppColors.primary,
                      fontSize: 12,
                      fontWeight: FontWeight.bold),
                ),
                style: OutlinedButton.styleFrom(
                  side: const BorderSide(color: AppColors.borderTurquoise),
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14)),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),
        ...scenarios.map(
          (item) => Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: _buildScenarioCard(
              context: context,
              scenarioId: item['id'] as String,
              titleAr: item['titleAr'] as String,
              titleEn: item['titleEn'] as String,
              icon: item['icon'] as IconData,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildScenarioCard({
    required BuildContext context,
    required String scenarioId,
    required String titleAr,
    required String titleEn,
    required IconData icon,
  }) {
    return InkWell(
      onTap: () => context.push('/tutor?scenario=$scenarioId'),
      borderRadius: BorderRadius.circular(AppDimens.radiusCard),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(AppDimens.radiusCard),
          border: Border.all(color: AppColors.border),
        ),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: AppColors.primaryTurquoiseGlow,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(icon, color: AppColors.primary, size: 22),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    titleAr,
                    style: const TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    titleEn,
                    style: const TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 11.5,
                      fontFamily: AppTypography.fontLatin,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(Icons.arrow_forward_ios_rounded,
                color: AppColors.primary, size: 16),
          ],
        ),
      ),
    );
  }

  /// تبويب التقدم والإحصائيات الحقيقي
  Widget _buildStatsTab(BuildContext context) {
    final session = ref.watch(sessionProvider);
    final leitner = ref.watch(leitnerProvider);
    final state = _learningState;
    final minutes = state?.totalMinutesSpent ?? 0;
    final streak = state?.currentStreakOn(DateTime.now()) ?? 0;
    final mastered = leitner.cards.values.where((c) => c.boxNumber >= 4).length;
    final completedDays = state?.completedDaysCount ?? 0;
    final totalDays = state?.totalPlanDays ?? session.profile?.totalDays ?? 60;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text(
            'التقدم والإحصائيات الفعلية',
            style: TextStyle(
              color: AppColors.textPrimary,
              fontSize: 18,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 4),
          const Text(
            'أرقامك الحقيقية المحفوظة محلياً من جلسات التعلم والمراجعة',
            style: TextStyle(color: AppColors.textSecondary, fontSize: 12),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                  child: _buildStatItem(
                      'الدقائق المنجزة', '$minutes', 'دقيقة تعلّم')),
              const SizedBox(width: 10),
              Expanded(
                  child: _buildStatItem(
                      'سلسلة الالتزام', '$streak', 'يوم متتالي')),
              const SizedBox(width: 10),
              Expanded(
                  child: _buildStatItem('المتقنة', '$mastered', 'صندوق 4 و 5')),
            ],
          ),
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(AppDimens.radiusCard),
              border: Border.all(color: AppColors.border),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'الأيام المنجزة: $completedDays من $totalDays يوماً',
                  style: const TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                ClipRRect(
                  borderRadius: BorderRadius.circular(6),
                  child: LinearProgressIndicator(
                    value: totalDays > 0
                        ? (completedDays / totalDays).clamp(0.0, 1.0)
                        : 0.0,
                    minHeight: 8,
                    backgroundColor: AppColors.background,
                    valueColor:
                        const AlwaysStoppedAnimation<Color>(AppColors.primary),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          ElevatedButton.icon(
            onPressed: () => context.push('/stats'),
            icon: const Icon(Icons.analytics_rounded, size: 20),
            label: const Text('عرض التقرير التفصيلي وتحليل المهارات'),
          ),
          const SizedBox(height: 10),
          OutlinedButton.icon(
            style: OutlinedButton.styleFrom(
              foregroundColor: AppColors.primary,
              side: const BorderSide(color: AppColors.borderTurquoise),
              minimumSize: const Size.fromHeight(48),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppDimens.radiusButton),
              ),
            ),
            onPressed: () => context.push('/achievements'),
            icon: const Icon(Icons.emoji_events_rounded, size: 19),
            label: const Text('الإنجازات والانتظام'),
          ),
          const SizedBox(height: 10),
          OutlinedButton.icon(
            style: OutlinedButton.styleFrom(
              foregroundColor: AppColors.primary,
              side: const BorderSide(color: AppColors.borderTurquoise),
              minimumSize: const Size.fromHeight(48),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppDimens.radiusButton),
              ),
            ),
            onPressed: () => context.push('/settings'),
            icon: const Icon(Icons.settings_rounded, size: 19),
            label: const Text('الإعدادات وإدارة الحساب'),
          ),
        ],
      ),
    );
  }

  Widget _buildStatItem(String label, String value, String sub) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        children: [
          Text(label,
              style: const TextStyle(
                  color: AppColors.textSecondary, fontSize: 10.5)),
          const SizedBox(height: 6),
          Text(
            value,
            style: const TextStyle(
              color: AppColors.primary,
              fontSize: 22,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 2),
          Text(sub,
              style: const TextStyle(
                  color: AppColors.textSecondary, fontSize: 9.5)),
        ],
      ),
    );
  }
}
