import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';

/// الشريط العلوي المضغوط للتطبيق (~52dp)
class CustomTopBar extends StatelessWidget implements PreferredSizeWidget {
  final VoidCallback? onMenuPressed;
  final VoidCallback? onRefreshPressed;
  final String title;
  final IconData? actionIcon;

  const CustomTopBar({
    super.key,
    this.onMenuPressed,
    this.onRefreshPressed,
    this.title = 'English Journey 60',
    this.actionIcon,
  });

  @override
  Size get preferredSize => const Size.fromHeight(AppDimens.topBarHeight);

  @override
  Widget build(BuildContext context) {
    final canPop = Navigator.of(context).canPop();

    return Container(
      color: AppColors.background,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: SafeArea(
        bottom: false,
        child: SizedBox(
          height: AppDimens.topBarHeight,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              if (onMenuPressed != null)
                canPop
                    ? IconButton(
                        icon: const Icon(
                          Icons.arrow_back_ios_new_rounded,
                          color: AppColors.primary,
                          size: 22,
                        ),
                        onPressed: onMenuPressed,
                      )
                    : AppMenuIcon(onTap: onMenuPressed)
              else
                const SizedBox(width: AppDimens.minTouchTarget),
              Expanded(
                child: Center(
                  child: RichText(
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    text: const TextSpan(
                      style: TextStyle(
                        fontFamily: AppTypography.fontLatin,
                        fontSize: 17,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.2,
                      ),
                      children: [
                        TextSpan(
                          text: 'English ',
                          style: TextStyle(color: AppColors.primary),
                        ),
                        TextSpan(
                          text: 'Journey 60',
                          style: TextStyle(color: AppColors.textPrimary),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              if (onRefreshPressed != null)
                IconButton(
                  icon: Icon(
                    actionIcon ?? Icons.refresh_rounded,
                    color: AppColors.textPrimary,
                    size: 22,
                  ),
                  onPressed: onRefreshPressed,
                  tooltip: 'تحديث',
                )
              else
                const SizedBox(width: AppDimens.minTouchTarget),
            ],
          ),
        ),
      ),
    );
  }
}
