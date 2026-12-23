import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';

/// الشريط العلوي المضغوط للتطبيق (~52dp)
class CustomTopBar extends StatelessWidget implements PreferredSizeWidget {
  final VoidCallback? onMenuPressed;
  final VoidCallback? onRefreshPressed;
  final String title;
  final IconData? actionIcon;

  /// إخفاء لوغو BeFahm من الشريط (بعض الشاشات ما بغاتش اللوغو).
  final bool showBrand;

  const CustomTopBar({
    super.key,
    this.onMenuPressed,
    this.onRefreshPressed,
    this.title = 'BeFahm',
    this.actionIcon,
    this.showBrand = true,
  });

  /// الارتفاع المحجوز لازم يحسب شريط الحالة، وإلا المحتوى كيدخل تحت الهيدر
  /// فالأجهزة اللي فيها status bar (فالتستات padding كيكون 0، إذن ما كيبانش).
  @override
  Size get preferredSize {
    var topInset = 0.0;
    final binding = WidgetsBinding.instance.platformDispatcher;
    final view = binding.implicitView ??
        (binding.views.isEmpty ? null : binding.views.first);
    if (view != null && view.devicePixelRatio > 0) {
      topInset = view.padding.top / view.devicePixelRatio;
    }
    return Size.fromHeight(AppDimens.topBarHeight + topInset);
  }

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
                  child: title == 'BeFahm'
                      ? (showBrand
                          ? Semantics(
                              label: 'BeFahm',
                              child: ExcludeSemantics(
                                child: Image.asset(
                                  'assets/images/befahm_header_logo.png',
                                  height: 18,
                                  fit: BoxFit.contain,
                                ),
                              ),
                            )
                          : const SizedBox.shrink())
                      : Text(
                          title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: AppColors.primary,
                            fontFamily: AppTypography.fontLatin,
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                            letterSpacing: -0.2,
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
