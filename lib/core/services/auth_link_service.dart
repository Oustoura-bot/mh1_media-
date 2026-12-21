import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../models/auth_link_payload.dart';
import 'supabase_account_store.dart';
import 'supabase_auth_client.dart';
import '../../presentation/navigation/app_router.dart';

/// كيسمع للروابط اللي كترجع من إيميل Supabase (`befahm://auth-callback#...`).
///
/// الرابط كيوصل من Android عبر قناة `befahm/authlink` (شوف MainActivity):
///  - التطبيق مسدود: الرابط كيتخزن فالجهاز حتى يولي Flutter واجد.
///  - التطبيق محلول: كيوصل مباشرة.
/// من بعد كنقراو الـfragment وكنوجهو: إعادة الباسورد، ولا تأكيد الحساب، ولا خطأ.
class AuthLinkService {
  const AuthLinkService._();

  static const EventChannel _channel = EventChannel('befahm/authlink');
  static bool _started = false;

  static void start() {
    if (_started) return;
    _started = true;
    _channel.receiveBroadcastStream().listen(
          (event) => handle(event?.toString()),
          onError: (_) {},
        );
  }

  /// كيتنادى حتى من الاختبارات ولا من شاشة أخرى إلا احتاجينا.
  static Future<void> handle(String? raw) async {
    final payload = AuthLinkPayload.parse(raw);
    if (payload == null) return;

    if (payload.hasError) {
      _go('/reset-password?state=expired');
      return;
    }

    if (payload.isRecovery && payload.hasSession) {
      await SupabaseAccountStore.saveRecovery(
        SupabaseAccount(
          userId: '',
          email: '',
          accessToken: payload.accessToken,
          refreshToken: payload.refreshToken,
        ),
      );
      _go('/reset-password');
      return;
    }

    if (payload.isSignup && payload.hasSession) {
      _go('/confirm-email?state=confirmed');
    }
  }

  static void _go(String location) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      try {
        AppRouter.router.go(location);
      } catch (_) {
        // المسار ما تسجلش (نسخة قديمة) — ما كاين ما نديرو.
      }
    });
  }
}
