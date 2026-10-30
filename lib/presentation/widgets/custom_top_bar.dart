import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';

/// الشريط العلوي للتطبيق - مطابق لتصميم BeOut مع إضافة "by mouh ait mbark"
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
  Size get preferredSize => const Size.fromHeight(68);

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.background,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      child: SafeArea(
        bottom: false,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            // أيقونة القائمة الجانبية (3 شرطات بلون فيروزي)
            IconButton(
              icon: const Icon(
                Icons.menu_rounded,
                color: AppColors.primaryTurquoise,
                size: 28,
              ),
              onPressed: onMenuPressed,
            ),

            // الشعار المركزي بتناسق الألوان الفيروزي والأبيض مع توقيع by mouh ait mbark
            Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                RichText(
                  text: const TextSpan(
                    style: TextStyle(
                      fontFamily: 'Cairo',
                      fontSize: 20,
                      fontWeight: FontWeight.w900,
                      letterSpacing: -0.5,
                    ),
                    children: [
                      TextSpan(
                        text: 'English ',
                        style: TextStyle(color: AppColors.primaryTurquoise),
                      ),
                      TextSpan(
                        text: 'Journey 60',
                        style: TextStyle(color: AppColors.textWhite),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 1),
                const Text(
                  'by mouh ait mbark',
                  style: TextStyle(
                    color: AppColors.primaryTurquoise,
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    fontFamily: 'Cairo',
                    letterSpacing: 0.5,
                  ),
                ),
              ],
            ),

            // أيقونة التحديث / الإعادة
            IconButton(
              icon: const Icon(
                Icons.refresh_rounded,
                color: AppColors.textWhite,
                size: 26,
              ),
              onPressed: onRefreshPressed,
            ),
          ],
        ),
      ),
    );
  }
}
