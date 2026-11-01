import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';
import '../providers/navigation_provider.dart';

/// شريط التنقل السفلي التعليمي الاحترافي
/// يعتمد نفس جماليات التصميم الداكن والفيروزي، ومخصص 100% لتعلم اللغة الإنجليزية
class CustomBottomNav extends StatelessWidget {
  final MainTab currentTab;
  final ValueChanged<MainTab> onTabSelected;

  const CustomBottomNav({
    super.key,
    required this.currentTab,
    required this.onTabSelected,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: AppColors.bottomNavBackground,
        border: Border(
          top: BorderSide(
            color: Color(0xFF192337),
            width: 1.0,
          ),
        ),
      ),
      padding: const EdgeInsets.only(top: 8, bottom: 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _buildNavItem(
            icon: Icons.calendar_today_rounded,
            label: 'الخطة اليومية',
            tab: MainTab.plan,
          ),
          _buildNavItem(
            icon: Icons.auto_stories_rounded,
            label: 'الدروس',
            tab: MainTab.lessons,
          ),
          _buildNavItem(
            icon: Icons.style_rounded,
            label: 'المراجعة (Leitner)',
            tab: MainTab.review,
          ),
          _buildNavItem(
            icon: Icons.headset_mic_rounded,
            label: 'المعلم الذكي',
            tab: MainTab.tutor,
          ),
          _buildNavItem(
            icon: Icons.insights_rounded,
            label: 'التقدم',
            tab: MainTab.stats,
          ),
        ],
      ),
    );
  }

  Widget _buildNavItem({
    required IconData icon,
    required String label,
    required MainTab tab,
  }) {
    final isSelected = currentTab == tab;
    final color = isSelected ? AppColors.primaryTurquoise : AppColors.textMuted;

    return GestureDetector(
      onTap: () => onTabSelected(tab),
      behavior: HitTestBehavior.opaque,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon,
            color: color,
            size: 24,
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: TextStyle(
              color: color,
              fontSize: 10,
              fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}
