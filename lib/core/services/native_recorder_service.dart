import 'package:flutter/services.dart';

/// جسر بسيط مع مسجل الصوت الأصلي فـأندرويد (MediaRecorder).
///
/// التطبيق ما كانش عندو تسجيل لملف: `speech_to_text` كيسمع ويحول لنص بلا ما
/// يخلي ملف صوت. هاد الجسر كيسجل فملف m4a فـcache التطبيق باش المتعلم يسمع
/// راسو ويعاود المقارنة — بلا أي مكتبة زايدة، وبلا إنترنت.
class NativeRecorderService {
  static const MethodChannel _channel = MethodChannel('befahm/shadowing');

  /// كيبدا التسجيل وكيرجع مسار الملف المؤقت.
  Future<String> start() async {
    final path = await _channel.invokeMethod<String>('start');
    if (path == null || path.isEmpty) {
      throw StateError('recorder_start_failed');
    }
    return path;
  }

  /// أعلى amplitude من آخر مرة (0 إلا ما كانش تسجيل ولا الجسر ما خدمش).
  ///
  /// كتستعمل باش نلقاو حدود الهضرة داخل التسجيل ونحيدو السكات.
  Future<int> amplitude() async {
    try {
      final value = await _channel.invokeMethod<int>('amplitude');
      return value ?? 0;
    } catch (_) {
      return 0;
    }
  }

  /// كيسالي التسجيل وكيرجع مسار الملف (null إلا ما كانش تسجيل جاري).
  Future<String?> stop() => _channel.invokeMethod<String>('stop');

  /// كيلغي التسجيل وكيمسح الملف المؤقت.
  Future<void> cancel() async {
    try {
      await _channel.invokeMethod<bool>('cancel');
    } catch (_) {
      // ما كاين حتى تسجيل جاري، ولا المنصة ما عندهاش الجسر (اختبارات).
    }
  }
}
