import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/theme/app_theme.dart';
import '../providers/network_status_provider.dart';

/// شريط مضغوط لحالة الاتصال بالإنترنت وتوفر المساعد الذكي وفق الهوية البصرية الداكنة
class ConnectionStatusBanner extends ConsumerWidget {
  final bool showRetryButton;
  final VoidCallback? onRetryPressed;

  /// فالشاشات العادية الشريط كيبان غير ملي كاين مشكل حقيقي.
  /// الإعدادات كتستعمل `alwaysShow: true` باش تبقى التشخيص متاح.
  final bool alwaysShow;

  const ConnectionStatusBanner({
    super.key,
    this.showRetryButton = false,
    this.onRetryPressed,
    this.alwaysShow = false,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final network = ref.watch(networkStatusProvider);

    // متصل وكلشي مزيان؟ ما كيبانش والو.
    final healthy =
        network.isOnline && !network.isChecking && !network.isConnecting;
    if (!alwaysShow && healthy) return const SizedBox.shrink();

    final Color indicatorColor;
    final IconData icon;

    if (network.isChecking || network.isConnecting) {
      indicatorColor = AppColors.accentAmber;
      icon = Icons.sync_rounded;
    } else if (network.isOnline) {
      indicatorColor = AppColors.primary;
      icon = network.canUseOnlineAi
          ? Icons.cloud_done_rounded
          : Icons.wifi_rounded;
    } else {
      indicatorColor = AppColors.textSecondary;
      icon = Icons.wifi_off_rounded;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: network.isOnline
              ? AppColors.borderTurquoise
              : AppColors.border,
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(
              color: indicatorColor,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 8),
          Icon(icon, color: indicatorColor, size: 16),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              network.statusMessageAr,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: AppColors.textPrimary,
                fontSize: 11,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          if (showRetryButton && !network.isChecking)
            TextButton(
              style: TextButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                minimumSize: Size.zero,
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
              onPressed: onRetryPressed ??
                  () => ref.read(networkStatusProvider.notifier).checkConnectivity(),
              child: const Text(
                'فحص',
                style: TextStyle(
                  color: AppColors.primary,
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
        ],
      ),
    );
  }
}
