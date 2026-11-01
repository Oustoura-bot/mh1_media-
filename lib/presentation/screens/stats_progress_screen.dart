import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';
import '../widgets/custom_top_bar.dart';

/// الشاشة 15: شاشة الإحصائيات والتقدم (Stats & Progress Screen)
/// تفصيل المهارات الست المنفصلة (CEFR)، توزيع صناديق لايتنر، وساعات الاستثمار
class StatsProgressScreen extends StatelessWidget {
  const StatsProgressScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: CustomTopBar(
        onMenuPressed: () => Navigator.of(context).pop(),
        onRefreshPressed: () {},
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(20.0),
          children: [
            // العنوان
            const Text(
              'سجل الإنجاز والمهارات الست المنفصلة',
              style: TextStyle(
                color: AppColors.textWhite,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 4),
            const Text(
              'تقييم إرشادي مستمر مبني على معايير CEFR الأوروبية',
              style: TextStyle(color: AppColors.textMuted, fontSize: 12),
            ),
            const SizedBox(height: 20),

            // بطاقة المهارات الست
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(22),
                border: Border.all(color: AppColors.border),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('المهارات الست المنفصلة (CEFR Framework)', style: TextStyle(color: AppColors.textWhite, fontSize: 13, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 14),
                  _buildSkillRow('المفردات السياقية (Vocabulary)', 0.78, '78% • A2'),
                  _buildSkillRow('القواعد والاستعمال (Grammar)', 0.65, '65% • A2'),
                  _buildSkillRow('الاستماع وفهم المنطوق (Listening)', 0.72, '72% • A2'),
                  _buildSkillRow('القراءة والفهم (Reading)', 0.80, '80% • B1'),
                  _buildSkillRow('الكتابة الوظيفية (Writing)', 0.45, '45% • A1 (أوفلاين)'),
                  _buildSkillRow('المحادثة والنطق (Speaking)', 0.55, '55% • A1 (أوفلاين)'),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // توزيع بطاقات نظام لايتنر (5 صناديق)
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(22),
                border: Border.all(color: AppColors.border),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('توزيع المفردات في صناديق لايتنر (120 كلمة)', style: TextStyle(color: AppColors.textWhite, fontSize: 13, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 14),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      _buildLeitnerBoxBadge('ص 1', '14', 'يومي', Colors.amber),
                      _buildLeitnerBoxBadge('ص 2', '28', '3 أيام', AppColors.primaryTurquoise),
                      _buildLeitnerBoxBadge('ص 3', '35', '7 أيام', Colors.cyan),
                      _buildLeitnerBoxBadge('ص 4', '25', '14 يوم', Colors.indigoAccent),
                      _buildLeitnerBoxBadge('ص 5', '18', '30 يوم', Colors.purpleAccent),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // واقعية ساعات CEFR (تجنب الوعود الكاذبة)
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xFF142436),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: AppColors.primaryTurquoise.withOpacity(0.4)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: const [
                  Row(
                    children: [
                      Icon(Icons.info_outline_rounded, color: AppColors.primaryTurquoise, size: 18),
                      SizedBox(width: 8),
                      Text('واقعية ساعات التعلم المعتمدة عالمياً', style: TextStyle(color: AppColors.primaryTurquoise, fontSize: 12, fontWeight: FontWeight.bold)),
                    ],
                  ),
                  SizedBox(height: 8),
                  Text(
                    'يتطلب الوصول إلى مستوى B2 الحقيقي ما بين 500 إلى 600 ساعة تعلم موجهة حسب معايير كامبردج وALTE. خطتك الحالية تمنحك تقدماً مرحلياً آمناً وقوياً دون وعود غير واقعية.',
                    style: TextStyle(color: AppColors.textWhite, fontSize: 11, height: 1.5),
                  ),
                ],
              ),
            ),
          ],
        ),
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
              Text(label, style: const TextStyle(color: AppColors.textMuted, fontSize: 11)),
              Text(scoreText, style: const TextStyle(color: AppColors.textWhite, fontSize: 11, fontWeight: FontWeight.bold)),
            ],
          ),
          const SizedBox(height: 6),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: value,
              backgroundColor: AppColors.background,
              valueColor: const AlwaysStoppedAnimation<Color>(AppColors.primaryTurquoise),
              minHeight: 6,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLeitnerBoxBadge(String name, String count, String interval, Color color) {
    return Column(
      children: [
        Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: color.withOpacity(0.15),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: color.withOpacity(0.6)),
          ),
          child: Center(
            child: Text(
              count,
              style: TextStyle(color: color, fontSize: 16, fontWeight: FontWeight.bold),
            ),
          ),
        ),
        const SizedBox(height: 4),
        Text(name, style: const TextStyle(color: AppColors.textWhite, fontSize: 10, fontWeight: FontWeight.bold)),
        Text(interval, style: const TextStyle(color: AppColors.textSubtle, fontSize: 8)),
      ],
    );
  }
}
