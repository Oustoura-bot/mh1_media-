import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';

/// النافذة المنبثقة الاحترافية - مطابقة للتصميم في Screenshot_20261029_201234_BeOut
/// مع إضافة توقيع "by mouh ait mbark"
class CustomModalDialog extends StatelessWidget {
  final String title;
  final String description;
  final Widget? contentWidget;
  final String primaryButtonText;
  final VoidCallback onPrimaryPressed;
  final String? secondaryButtonText;
  final VoidCallback? onSecondaryPressed;

  const CustomModalDialog({
    super.key,
    required this.title,
    required this.description,
    this.contentWidget,
    required this.primaryButtonText,
    required this.onPrimaryPressed,
    this.secondaryButtonText,
    this.onSecondaryPressed,
  });

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 24),
      child: Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: AppColors.surfaceModal,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(
            color: const Color(0xFF263248),
            width: 1.2,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.6),
              blurRadius: 30,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // العنوان الرئيسي
            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: AppColors.textWhite,
                fontSize: 18,
                fontWeight: FontWeight.bold,
                fontFamily: 'Cairo',
              ),
            ),
            const SizedBox(height: 12),

            // الوصف التوضيحي
            Text(
              description,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: AppColors.textWhite,
                fontSize: 13,
                height: 1.6,
                fontFamily: 'Cairo',
              ),
            ),
            const SizedBox(height: 20),

            // صندوق المحتوى / الإدخال الداخلي
            if (contentWidget != null) contentWidget!,

            const SizedBox(height: 20),

            // أزرار التحكم
            Row(
              children: [
                if (secondaryButtonText != null) ...[
                  Expanded(
                    child: SizedBox(
                      height: 48,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF2A364E),
                          foregroundColor: AppColors.textWhite,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                        onPressed: onSecondaryPressed,
                        child: Text(
                          secondaryButtonText!,
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.bold,
                            fontFamily: 'Cairo',
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                ],
                Expanded(
                  child: SizedBox(
                    height: 48,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primaryTurquoise,
                        foregroundColor: const Color(0xFF0B0F19),
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      onPressed: onPrimaryPressed,
                      child: Text(
                        primaryButtonText,
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w900,
                          fontFamily: 'Cairo',
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 16),

            // التوقيع أسفل النافذة المطابق للصورة 2: "by mouh ait mbark"
            Container(
              padding: const EdgeInsets.only(top: 12),
              decoration: const BoxDecoration(
                border: Border(top: BorderSide(color: Color(0xFF222D42))),
              ),
              child: Column(
                children: [
                  const Text(
                    'by mouh ait mbark',
                    style: TextStyle(
                      color: AppColors.primaryTurquoise,
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 0.5,
                      fontFamily: 'Cairo',
                    ),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(width: 3, height: 10, decoration: BoxDecoration(color: AppColors.primaryTurquoise, borderRadius: BorderRadius.circular(2))),
                      const SizedBox(width: 3),
                      Container(width: 3, height: 16, decoration: BoxDecoration(color: AppColors.primaryTurquoise, borderRadius: BorderRadius.circular(2))),
                      const SizedBox(width: 3),
                      Container(width: 3, height: 8, decoration: BoxDecoration(color: AppColors.primaryTurquoise, borderRadius: BorderRadius.circular(2))),
                      const SizedBox(width: 3),
                      Container(width: 3, height: 14, decoration: BoxDecoration(color: AppColors.primaryTurquoise, borderRadius: BorderRadius.circular(2))),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
