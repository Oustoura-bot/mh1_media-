import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';
import '../providers/navigation_provider.dart';

/// شريط التنقل السفلي التعليمي:
/// - 5 تبويبات ثابتة ومتساوية (الخطة، الدروس، المراجعة، المساعد، التقدم)
/// - الارتفاع 70dp والأيقونة فوق النص
/// - النشط باللون البرتقالي #F89808 وغير النشط بالأبيض #FFFFFF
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
            color: AppColors.border,
            width: 1.0,
          ),
        ),
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: AppDimens.bottomNavHeight,
          child: Row(
            children: [
              _buildNavItem(
                icon: Icons.calendar_today_rounded,
                label: 'الخطة',
                tab: MainTab.plan,
              ),
              _buildNavItem(
                icon: Icons.auto_stories_rounded,
                label: 'الدروس',
                tab: MainTab.lessons,
              ),
              _buildNavItem(
                icon: Icons.style_rounded,
                label: 'المراجعة',
                tab: MainTab.review,
              ),
              _buildNavItem(
                icon: Icons.headset_mic_rounded,
                label: 'المساعد',
                tab: MainTab.tutor,
              ),
              _buildNavItem(
                icon: Icons.insights_rounded,
                label: 'التقدم',
                tab: MainTab.stats,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildNavItem({
    required IconData icon,
    required String label,
    required MainTab tab,
  }) {
    final isSelected = currentTab == tab;
    final color = isSelected ? AppColors.primary : AppColors.textPrimary;

    return Expanded(
      child: InkWell(
        onTap: () => onTabSelected(tab),
        splashColor: AppColors.transparent,
        highlightColor: AppColors.transparent,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              color: color,
              size: AppDimens.bottomNavIconSize,
            ),
            const SizedBox(height: 4),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: color,
                fontSize: 11.5,
                fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                fontFamily: AppTypography.fontArabic,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
