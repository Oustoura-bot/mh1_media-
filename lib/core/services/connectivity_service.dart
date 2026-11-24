import 'dart:async';
import 'dart:io';

/// حالات الاتصال المتاحة في التطبيق
enum AppConnectionStatus {
  online,
  offline,
  connecting,
}

typedef ConnectivityProbe = Future<bool> Function({required Duration timeout});

/// خدمة فحص توفر الاتصال بالإنترنت بشكل آمن وغير معطّل للواجهة (Non-blocking)
class ConnectivityService {
  final ConnectivityProbe _probe;

  static final ConnectivityService _instance =
      ConnectivityService._internal(_defaultProbe);

  factory ConnectivityService() => _instance;

  /// مُنشئ مخصص للاختبارات الآلية دون الحاجة لاتصال حقيقي
  ConnectivityService.withProbe(ConnectivityProbe probe) : _probe = probe;

  ConnectivityService._internal(this._probe);

  static Future<bool> _defaultProbe({required Duration timeout}) async {
    try {
      final result = await InternetAddress.lookup('example.com').timeout(
        timeout,
        onTimeout: () => const <InternetAddress>[],
      );
      return result.isNotEmpty && result.first.rawAddress.isNotEmpty;
    } on SocketException {
      return false;
    } on TimeoutException {
      return false;
    } catch (_) {
      return false;
    }
  }

  /// التحقق الفعلي من وجود اتصال نشط بالإنترنت خلال مهلة محددة
  Future<bool> hasInternetConnection({
    Duration timeout = const Duration(seconds: 3),
  }) async {
    try {
      return await _probe(timeout: timeout).timeout(
        timeout,
        onTimeout: () => false,
      );
    } catch (_) {
      return false;
    }
  }
}
