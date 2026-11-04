import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';
import '../providers/navigation_provider.dart';

/// شريط التنقل السفلي التعليمي المعتمد بنمط BeOut الداكن:
/// - الارتفاع: 72dp
/// - الأيقونات: 28dp
/// - اللون: أخضر #00E0B0 عند النشاط، وأبيض #FFFFFF عند عدم النشاط
/// - الخلفية: #12141F بدون ظل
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
      height: AppDimens.bottomNavHeight,
      decoration: const BoxDecoration(
        color: AppColors.bottomNavBackground,
        border: Border(
          top: BorderSide(
            color: AppColors.border,
            width: 1.0,
          ),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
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
    );
  }

  Widget _buildNavItem({
    required IconData icon,
    required String label,
    required MainTab tab,
  }) {
    final isSelected = currentTab == tab;
    final color = isSelected ? AppColors.primary : AppColors.textWhite;

    return Expanded(
      child: InkWell(
        onTap: () => onTabSelected(tab),
        splashColor: AppColors.transparent,
        highlightColor: AppColors.transparent,
        child: SizedBox(
          height: AppDimens.bottomNavHeight,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                color: color,
                size: AppDimens.bottomNavIconSize,
              ),
              const SizedBox(height: 2),
              Text(
                label,
                style: TextStyle(
                  color: color,
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  fontFamily: AppTypography.fontArabicFallback,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
