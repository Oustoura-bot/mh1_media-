import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/theme/app_theme.dart';
import '../providers/navigation_provider.dart';
import '../widgets/custom_top_bar.dart';
import '../widgets/custom_bottom_nav.dart';
import '../widgets/custom_modal_dialog.dart';
import 'plan_dashboard_screen.dart';

/// الشاشة الهيكلية الرئيسية (Shell Screen)
class MainShellScreen extends ConsumerWidget {
  const MainShellScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final activeTab = ref.watch(activeTabProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: CustomTopBar(
        onMenuPressed: () {
          _showOfflineInfoDialog(context);
        },
        onRefreshPressed: () {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('تم تحديث إحصائيات المراجعة والتقدم المحلي'),
              duration: Duration(seconds: 1),
            ),
          );
        },
      ),
      body: _buildTabContent(context, activeTab),
      bottomNavigationBar: CustomBottomNav(
        currentTab: activeTab,
        onTabSelected: (tab) {
          ref.read(activeTabProvider.notifier).state = tab;
        },
      ),
    );
  }

  Widget _buildTabContent(BuildContext context, MainTab tab) {
    switch (tab) {
      case MainTab.plan:
        return const PlanDashboardScreen();
      case MainTab.lessons:
        return _buildLessonsTab(context);
      case MainTab.review:
        return _buildSpacedReviewTab(context);
      case MainTab.tutor:
        return _buildTutorTab(context);
      case MainTab.stats:
        return _buildStatsTab(context);
    }
  }

  /// تبويب الدروس والوحدات التعليمية
  Widget _buildLessonsTab(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        const Text(
          'مسار الدروس التأسيسية (CEFR A1)',
          style: TextStyle(
            color: AppColors.textWhite,
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 4),
        const Text(
          'دروس تفاعلية تعمل دون اتصال بالكامل ومخصصة في سياق اهتماماتك (اضغط للبدء)',
          style: TextStyle(
            color: AppColors.textMuted,
            fontSize: 12,
          ),
        ),
        const SizedBox(height: 16),

        _buildLessonCard(
          context: context,
          titleAr: 'الوحدة 1: في المطار وإنهاء إجراءات السفر',
          titleEn: 'Unit 1: At the Airport & Check-in',
          level: 'A1',
          timeMinutes: 15,
          vocabCount: 8,
          isCompleted: false,
          isActive: true,
        ),
        const SizedBox(height: 12),
        _buildLessonCard(
          context: context,
          titleAr: 'الوحدة 2: في الفندق وحجز الغرفة',
          titleEn: 'Unit 2: At the Hotel & Room Reservation',
          level: 'A1',
          timeMinutes: 15,
          vocabCount: 8,
          isCompleted: false,
          isActive: false,
        ),
        const SizedBox(height: 12),
        _buildLessonCard(
          context: context,
          titleAr: 'الوحدة 3: التوجيهات والتنقل في المدينة',
          titleEn: 'Unit 3: Directions & Getting Around the City',
          level: 'A1',
          timeMinutes: 15,
          vocabCount: 8,
          isCompleted: false,
          isActive: false,
        ),
      ],
    );
  }

  Widget _buildLessonCard({
    required BuildContext context,
    required String titleAr,
    required String titleEn,
    required String level,
    required int timeMinutes,
    required int vocabCount,
    required bool isCompleted,
    required bool isActive,
  }) {
    return InkWell(
      onTap: () {
        context.push('/lesson');
      },
      borderRadius: BorderRadius.circular(20),
      child: Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: isActive ? const Color(0xFF142436) : AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: isActive ? AppColors.primaryTurquoise : AppColors.border,
          width: isActive ? 1.5 : 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                decoration: BoxDecoration(
                  color: AppColors.primaryTurquoiseGlow,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  'المستوى $level',
                  style: const TextStyle(
                    color: AppColors.primaryTurquoise,
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              Row(
                children: [
                  const Icon(Icons.timer_outlined, color: AppColors.textMuted, size: 14),
                  const SizedBox(width: 4),
                  Text(
                    '$timeMinutes دقيقة',
                    style: const TextStyle(color: AppColors.textMuted, fontSize: 11),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            titleAr,
            style: const TextStyle(
              color: AppColors.textWhite,
              fontSize: 15,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            titleEn,
            style: const TextStyle(
              color: AppColors.textMuted,
              fontSize: 12,
              fontFamily: 'Roboto',
            ),
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '$vocabCount مفردات • 5 عبارات • حوار صوتي',
                style: const TextStyle(color: AppColors.textSubtle, fontSize: 11),
              ),
              if (isActive)
                const Icon(Icons.play_circle_fill_rounded, color: AppColors.primaryTurquoise, size: 28)
              else
                const Icon(Icons.lock_outline_rounded, color: AppColors.textSubtle, size: 20),
            ],
          ),
        ],
      ),
    ),
    );
  }

  /// تبويب المراجعة المتباعدة (نظام لايتنر)
  Widget _buildSpacedReviewTab(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text(
            'مراجعة الكلمات المتباعدة (نظام لايتنر)',
            style: TextStyle(
              color: AppColors.textWhite,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 4),
          const Text(
            'تعود الكلمات الصعبة في سياقات مختلفة، وتزداد الفواصل للكلمات المتقنة.',
            style: TextStyle(
              color: AppColors.textMuted,
              fontSize: 12,
            ),
          ),
          const SizedBox(height: 20),

          // بطاقة الكلمة المستحقة
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: AppColors.borderTurquoise),
              boxShadow: [
                BoxShadow(
                  color: AppColors.primaryTurquoise.withOpacity(0.08),
                  blurRadius: 30,
                ),
              ],
            ),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: AppColors.primaryTurquoiseGlow,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Text(
                        'الصندوق 2 • مراجعة بعد 3 أيام',
                        style: TextStyle(color: AppColors.primaryTurquoise, fontSize: 11, fontWeight: FontWeight.bold),
                      ),
                    ),
                    const Icon(Icons.volume_up_rounded, color: AppColors.primaryTurquoise, size: 22),
                  ],
                ),
                const SizedBox(height: 24),
                const Text(
                  'Passport',
                  style: TextStyle(
                    color: AppColors.textWhite,
                    fontSize: 28,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 1,
                  ),
                ),
                const SizedBox(height: 4),
                const Text(
                  '/ˈpɑːspɔːt/',
                  style: TextStyle(color: AppColors.textMuted, fontSize: 13, fontFamily: 'Roboto'),
                ),
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.background,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: const Text(
                    '"Could you please show me your passport and boarding pass?"',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: AppColors.textWhite, fontSize: 12, fontStyle: FontStyle.italic),
                  ),
                ),
                const SizedBox(height: 24),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        style: OutlinedButton.styleFrom(
                          side: const BorderSide(color: Color(0xFFEF4444)),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                          padding: const EdgeInsets.symmetric(vertical: 12),
                        ),
                        onPressed: () {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('تمت إعادة الكلمة إلى الصندوق 1 للمراجعة غداً'), duration: Duration(seconds: 1)),
                          );
                        },
                        child: const Text('لم أتذكرها', style: TextStyle(color: Color(0xFFEF4444), fontSize: 11, fontWeight: FontWeight.bold)),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primaryTurquoise,
                          foregroundColor: const Color(0xFF0B0F19),
                          elevation: 0,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                          padding: const EdgeInsets.symmetric(vertical: 12),
                        ),
                        onPressed: () {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('ممتاز! تم ترقية الكلمة إلى الصندوق 3'), duration: Duration(seconds: 1)),
                          );
                        },
                        child: const Text('تذكرتها بسهولة', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold)),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      side: const BorderSide(color: AppColors.primaryTurquoise),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                    onPressed: () => context.push('/spaced-repetition'),
                    icon: const Icon(Icons.style_rounded, color: AppColors.primaryTurquoise, size: 18),
                    label: const Text('فتح واجهة لايتنر الكاملة والملعب ثلاثي الأبعاد', style: TextStyle(color: AppColors.primaryTurquoise, fontSize: 12, fontWeight: FontWeight.bold)),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// تبويب المعلم الذكي (محادثات وسيناريوهات محددة مسبقاً تعمل دون إنترنت)
  Widget _buildTutorTab(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        const Text(
          'المعلم الإنجليزي الذكي (AI Tutor)',
          style: TextStyle(
            color: AppColors.textWhite,
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 4),
        const Text(
          'محادثات وسيناريوهات تفاعلية مبرمجة مسبقاً تعمل دون اتصال 100% مع تصحيح لطيف (اضغط لبدء المحادثة)',
          style: TextStyle(
            color: AppColors.textMuted,
            fontSize: 12,
          ),
        ),
        const SizedBox(height: 16),

        _buildScenarioCard(
          context: context,
          titleAr: 'سيناريو كاونتر المطار وإنهاء إجراءات السفر',
          titleEn: 'Airport Check-in Role-play',
          icon: Icons.flight_takeoff_rounded,
          turnsCount: '6 جولات تفاعلية',
        ),
        const SizedBox(height: 12),
        _buildScenarioCard(
          context: context,
          titleAr: 'سيناريو استقبال الفندق وطلب الخدمات',
          titleEn: 'Hotel Reception & Room Amenities',
          icon: Icons.hotel_rounded,
          turnsCount: '5 جولات تفاعلية',
        ),
        const SizedBox(height: 12),
        _buildScenarioCard(
          context: context,
          titleAr: 'سيناريو طلب الوجبة في المطعم',
          titleEn: 'Ordering Food at a Restaurant',
          icon: Icons.restaurant_rounded,
          turnsCount: '5 جولات تفاعلية',
        ),
      ],
    );
  }

  Widget _buildScenarioCard({
    required BuildContext context,
    required String titleAr,
    required String titleEn,
    required IconData icon,
    required String turnsCount,
  }) {
    return InkWell(
      onTap: () {
        context.push('/tutor');
      },
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: AppColors.border),
        ),
        child: Row(
          children: [
            Container(
              width: 46,
              height: 46,
              decoration: BoxDecoration(
                color: AppColors.primaryTurquoiseGlow,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(icon, color: AppColors.primaryTurquoise, size: 22),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(titleAr, style: const TextStyle(color: AppColors.textWhite, fontSize: 13, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 2),
                  Text(titleEn, style: const TextStyle(color: AppColors.textMuted, fontSize: 11, fontFamily: 'Roboto')),
                  const SizedBox(height: 4),
                  Text(turnsCount, style: const TextStyle(color: AppColors.primaryTurquoise, fontSize: 10, fontWeight: FontWeight.bold)),
                ],
              ),
            ),
            const Icon(Icons.arrow_back_ios_new_rounded, color: AppColors.textMuted, size: 16),
          ],
        ),
      ),
    );
  }

  /// تبويب التقدم والإحصائيات
  Widget _buildStatsTab(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text(
            'سجل الإنجاز والتقدم اللغوي',
            style: TextStyle(
              color: AppColors.textWhite,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 4),
          const Text(
            'جميع إحصائياتك مخزنة محلياً في جدول DailyProgressTable',
            style: TextStyle(
              color: AppColors.textMuted,
              fontSize: 12,
            ),
          ),
          const SizedBox(height: 20),

          Row(
            children: [
              Expanded(
                child: _buildStatItem('الدقائق المكتملة', '15', 'دقيقة اليوم'),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _buildStatItem('سلسلة الأيام', '1', 'يوم متتالي 🔥'),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _buildStatItem('الكلمات المتقنة', '8', 'مفردات سياقية'),
              ),
            ],
          ),
          const SizedBox(height: 20),
          ElevatedButton.icon(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primaryTurquoise,
              foregroundColor: const Color(0xFF0B0F19),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
              padding: const EdgeInsets.symmetric(vertical: 14),
            ),
            onPressed: () => context.push('/stats'),
            icon: const Icon(Icons.analytics_rounded, size: 20),
            label: const Text('عرض تقرير الإحصائيات الشاملة وتحليل CEFR', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
          ),
        ],
      ),
    );
  }

  Widget _buildStatItem(String label, String value, String sub) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        children: [
          Text(label, style: const TextStyle(color: AppColors.textMuted, fontSize: 10)),
          const SizedBox(height: 6),
          Text(value, style: const TextStyle(color: AppColors.primaryTurquoise, fontSize: 22, fontWeight: FontWeight.w900)),
          const SizedBox(height: 2),
          Text(sub, style: const TextStyle(color: AppColors.textSubtle, fontSize: 9)),
        ],
      ),
    );
  }

  void _showOfflineInfoDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => CustomModalDialog(
        title: 'إعدادات ورحلة الإنجليزية 60',
        description:
            'التطبيق يعمل دون اتصال بالكامل. بياناتك وتقدمك مخزنة محلياً في هاتفك بأمان تام دون أي حاجة للإنترنت.',
        primaryButtonText: 'فتح الإعدادات والخصوصية',
        secondaryButtonText: 'إغلاق',
        onPrimaryPressed: () {
          Navigator.of(ctx).pop();
          context.push('/settings');
        },
        onSecondaryPressed: () => Navigator.of(ctx).pop(),
      ),
    );
  }
}
