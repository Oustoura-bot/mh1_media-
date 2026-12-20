import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import 'app_router.dart';

/// كتسمع لطلبات الفتح اللي كتوصل من ودجت الشاشة الرئيسية.
///
/// زر «راجع دابا» فالودجت كيحل التطبيق ويبعت `review`، وهنا كنوجهوه لشاشة
/// المراجعة. إلا كان التطبيق مسدود، الطلب كيتخزن فـMainActivity حتى يولي
/// Flutter واجد (بلا ما يضيع).
class AppLaunchService {
  const AppLaunchService._();

  static const EventChannel _channel = EventChannel('befahm/launch');
  static bool _started = false;

  static void start() {
    if (_started) return;
    _started = true;
    _channel.receiveBroadcastStream().listen(
      (event) => _handleTarget(event?.toString()),
      onError: (_) {},
    );
  }

  static void _handleTarget(String? target) {
    if (target != 'review') return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      try {
        AppRouter.router.go('/spaced-repetition');
      } catch (_) {
        // المسار ما تسجلش (نسخة قديمة) — ما كاين ما نديرو.
      }
    });
  }
}
