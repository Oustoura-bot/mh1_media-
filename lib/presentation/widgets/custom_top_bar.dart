import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';

/// توافق خلفي للشاشات القديمة، ويستخدم الآن شريط BeOut الموحد فعلياً.
class CustomTopBar extends StatelessWidget implements PreferredSizeWidget {
  final VoidCallback? onMenuPressed;
  final VoidCallback? onRefreshPressed;
  final String title;

  const CustomTopBar({
    super.key,
    this.onMenuPressed,
    this.onRefreshPressed,
    this.title = 'English Journey 60',
  });

  @override
  Size get preferredSize => const Size.fromHeight(56);

  @override
  Widget build(BuildContext context) {
    return BeOutTopAppBar(
      onMenuTap: onMenuPressed,
      onRefreshTap: onRefreshPressed,
      centerWidget: RichText(
        textAlign: TextAlign.center,
        text: TextSpan(
          style: const TextStyle(
            fontFamily: AppTypography.fontLatin,
            fontSize: 18,
            fontWeight: FontWeight.w700,
          ),
          children: [
            TextSpan(text: 'English ', style: const TextStyle(color: AppColors.primary)),
            TextSpan(text: title.replaceFirst('English ', ''), style: const TextStyle(color: AppColors.textPrimary)),
          ],
        ),
      ),
    );
  }
}
