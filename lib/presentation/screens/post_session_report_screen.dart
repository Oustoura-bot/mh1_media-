import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';
import '../widgets/custom_top_bar.dart';

/// الشاشة 14: شاشة التقرير بعد المحادثة أو الاختبار (Post-Session Report Screen)
/// تعرض ملخص الجلسة، الكلمات المكتسبة، الدقة النحوية، والتقدم نحو الهدف
class PostSessionReportScreen extends StatelessWidget {
  final int wordsLearned;
  final int minutesSpent;
  final int accuracyPercent;
  final int streakDays;

  const PostSessionReportScreen({
    super.key,
    this.wordsLearned = 8,
    this.minutesSpent = 15,
    this.accuracyPercent = 88,
    this.streakDays = 5,
  });

  @override
  Widget build(BuildContext context) {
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
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // الشعار والتهنئة
              Container(
                padding: const EdgeInsets.all(22),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: AppColors.borderTurquoise),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.primaryTurquoise.withValues(alpha: 0.1),
                      blurRadius: 30,
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    Container(
                      width: 64,
                      height: 64,
                      decoration: const BoxDecoration(
                        color: AppColors.primaryTurquoiseGlow,
                        shape: BoxShape.circle,
                      ),
                      child: const Center(
                        child: Icon(Icons.emoji_events_rounded, color: AppColors.primaryTurquoise, size: 36),
                      ),
                    ),
                    const SizedBox(height: 14),
                    const Text(
                      'أحسنت! أكملت جلسة اليوم بنجاح',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: AppColors.textWhite,
                        fontSize: 18,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      'Session completed with high retention & local storage',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: AppColors.textMuted, fontSize: 11, fontFamily: AppTypography.fontLatin),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              // بطاقات الأرقام والإحصائيات
              Row(
                children: [
                  Expanded(
                    child: _buildMetricCard('الكلمات الجديدة', '$wordsLearned', Icons.menu_book_rounded),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _buildMetricCard('وقت الدراسة', '$minutesSpent د', Icons.timer_outlined),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: _buildMetricCard('دقة الإجابات', '$accuracyPercent%', Icons.check_circle_outline_rounded),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _buildMetricCard('أيام الالتزام', '$streakDays أيام 🔥', Icons.local_fire_department_rounded),
                  ),
                ],
              ),
              const SizedBox(height: 20),

              // ملخص التقدم التراكمي
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: AppColors.border),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('التقدم نحو الهدف الأسبوعي', style: TextStyle(color: AppColors.textWhite, fontSize: 13, fontWeight: FontWeight.bold)),
                        Text('75%', style: TextStyle(color: AppColors.primaryTurquoise, fontSize: 12, fontWeight: FontWeight.bold)),
                      ],
                    ),
                    const SizedBox(height: 8),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(6),
                      child: const LinearProgressIndicator(
                        value: 0.75,
                        backgroundColor: AppColors.background,
                        valueColor: AlwaysStoppedAnimation<Color>(AppColors.primaryTurquoise),
                        minHeight: 8,
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'تمت مزامنة الجلسة محلياً داخل جدول DailyProgressTable في قاعدة بيانات Drift SQLite.',
                      style: TextStyle(color: AppColors.textSubtle, fontSize: 10),
                    ),
                  ],
                ),
              ),
              const Spacer(),

              // زر المتابعة
              SizedBox(
                height: 50,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primaryTurquoise,
                    foregroundColor: const Color(0xFF090D16),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  ),
                  onPressed: () => Navigator.of(context).pop(),
                  child: const Text('العودة للوحة الخطة اليومية', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 13)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMetricCard(String label, String value, IconData icon) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(label, style: const TextStyle(color: AppColors.textMuted, fontSize: 11)),
              Icon(icon, color: AppColors.primaryTurquoise, size: 16),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            value,
            style: const TextStyle(color: AppColors.textWhite, fontSize: 18, fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }
}
