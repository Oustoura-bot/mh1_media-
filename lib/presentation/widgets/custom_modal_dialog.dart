import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';

/// نافذة حوارية موحدة لتطبيق BeFahm
class CustomModalDialog extends StatelessWidget {
  final String title;
  final String description;
  final Widget? contentWidget;
  final String primaryButtonText;
  final VoidCallback onPrimaryPressed;
  final Color? primaryButtonColor;
  final String? secondaryButtonText;
  final VoidCallback? onSecondaryPressed;

  const CustomModalDialog({
    super.key,
    required this.title,
    required this.description,
    this.contentWidget,
    required this.primaryButtonText,
    required this.onPrimaryPressed,
    this.primaryButtonColor,
    this.secondaryButtonText,
    this.onSecondaryPressed,
  });

  @override
  Widget build(BuildContext context) {
    final btnColor = primaryButtonColor ?? AppColors.primary;
    final btnTextColor =
        btnColor == AppColors.alert ? AppColors.textPrimary : AppColors.background;

    // النافذة كاتبقى داخل حدود الشاشة: النص كايتسكرول إلا طال (شاشة صغيرة ولا
    // خط النظام كبير)، والزرور كايبقاو دائماً ظاهرين. بلا هادشي كان ممكن
    // المحتوى يتقص ولا تبان بطاقة خاوية.
    final maxHeight = MediaQuery.sizeOf(context).height * 0.82;

    return Dialog(
      backgroundColor: AppColors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
      child: ConstrainedBox(
        constraints: BoxConstraints(maxHeight: maxHeight),
        child: Container(
          padding: const EdgeInsets.fromLTRB(22, 24, 22, 20),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(AppDimens.radiusDialog),
            border: Border.all(
              color: AppColors.border,
              width: 1.2,
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Flexible(
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: AppColors.textPrimary,
                fontSize: 18,
                fontWeight: FontWeight.w700,
                fontFamily: AppTypography.fontArabic,
              ),
            ),
                      const SizedBox(height: 12),
                      Text(
                        description,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 13,
                          height: 1.6,
                          fontFamily: AppTypography.fontArabic,
                        ),
                      ),
                      if (contentWidget != null) ...[
                        const SizedBox(height: 14),
                        contentWidget!,
                      ],
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Row(
              children: [
                if (secondaryButtonText != null) ...[
                  Expanded(
                    flex: 4,
                    child: SizedBox(
                      height: AppDimens.minTouchTarget,
                      child: OutlinedButton(
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppColors.textPrimary,
                          side: const BorderSide(color: AppColors.border),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(AppDimens.radiusInput),
                          ),
                        ),
                        onPressed: onSecondaryPressed,
                        child: Text(
                          secondaryButtonText!,
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            fontFamily: AppTypography.fontArabic,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                ],
                Expanded(
                  flex: 6,
                  child: SizedBox(
                    height: AppDimens.minTouchTarget,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: btnColor,
                        foregroundColor: btnTextColor,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(AppDimens.radiusInput),
                        ),
                      ),
                      onPressed: onPrimaryPressed,
                      child: Text(
                        primaryButtonText,
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          fontFamily: AppTypography.fontArabic,
                        ),
                      ),
                    ),
                  ),
                ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
