import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:speech_to_text/speech_recognition_error.dart';
import 'package:speech_to_text/speech_recognition_result.dart';
import 'package:speech_to_text/speech_to_text.dart';

import 'privacy_settings.dart';

typedef ReadingTranscriptCallback = void Function(String text, bool isFinal, double confidence);
typedef ReadingLevelCallback = void Function(double level);
typedef ReadingSpeechErrorCallback = void Function(String messageAr);

/// واجهة محرك الصوت لتدريب القراءة (قابلة للاستبدال ف الاختبارات).
///
/// كل التنفيذ كيستعمل التعرف على الكلام داخل الهاتف (on-device):
/// بلا سيرفر، بلا مفتاح API، وبلا أي تكلفة بالدقيقة. كيخدم ف وضع الطيران
/// بشرط تكون حزمة اللغة الإنجليزية للتعرف على الجهاز منصبة فالهاتف.
abstract class ReadingSpeechEngine {
  bool get isListening;
  bool get isAvailable;

  /// واش آخر تعرف دار على الشبكة (ماشي فالجهاز)؟ الواجهة كتقولها للمستخدم.
  bool get usedNetworkRecogniser;

  Future<bool> initialize({
    ReadingSpeechErrorCallback? onError,
    void Function(String status)? onStatus,
  });

  Future<bool> start({
    required ReadingTranscriptCallback onResult,
    ReadingLevelCallback? onLevel,
    Duration listenFor = const Duration(seconds: 30),
    Duration pauseFor = const Duration(seconds: 3),
  });

  Future<void> stop();

  Future<void> cancel();
}

/// التنفيذ الفعلي عبر حزمة speech_to_text بوضع onDevice.
///
/// ليش هاد المحرك (بلا موديل مدمج): الحجم الزايد فالـAPK هو 0 ميغا، حيت
/// كنستعملو موديل التعرف اللي ديجا كاين فالهاتف (Google / نظام أندرويد).
class SpeechToTextReadingEngine implements ReadingSpeechEngine {
  SpeechToTextReadingEngine();

  final SpeechToText _speech = SpeechToText();
  bool _initialized = false;

  /// آخر استماع، باش نعاودوه أوتوماتيك بالوضع السحابي إلا فشل التعرف المحلي
  /// (مثلاً حزمة اللغة الإنجليزية ماشي منصبة فالهاتف).
  _ReadingListenRequest? _pending;
  ReadingSpeechErrorCallback? _onError;
  bool _currentOnDevice = true;
  bool _triedNetworkFallback = false;

  @override
  bool usedNetworkRecogniser = false;

  /// رسالة واضحة ملي ما تكونش حزمة التعرف المحلي منصبة.
  static const String offlinePackMissingMessageAr =
      'ما كاينش حزمة تعرف صوتي إنجليزية محلية فالهاتف. '
      'زيدها من: الإعدادات  -  الإدارة العامة  -  اللغة والإدخال  -  التعرف الصوتي على الجهاز، '
      'ولا من إعدادات Google  -  الصوت  -  التنزيل بلا إنترنت. '
      'وتقدر دابا تجرب بالكتابة: «كتب بدل ما سمعت».';

  static const String unavailableMessageAr =
      'التعرف الصوتي على الجهاز ما متوفرش فهاد الهاتف. استعمل «كتب بدل ما سمعت» حتى يتوفر.';

  static const String micPermissionMessageAr =
      'صلاحية الميكروفون ماشي مفعلة. فعّلها من إعدادات الهاتف وعاود جرّب.';

  @override
  bool get isListening => _speech.isListening;

  @override
  bool get isAvailable => _initialized && _speech.isAvailable;

  @override
  Future<bool> initialize({
    ReadingSpeechErrorCallback? onError,
    void Function(String status)? onStatus,
  }) async {
    _onError = onError;
    if (_initialized) return _speech.isAvailable;
    try {
      final available = await _speech.initialize(
        onError: (SpeechRecognitionError error) {
          if (_retryOnNetwork(error.errorMsg)) return;
          onError?.call(mapErrorToAr(error.errorMsg));
        },
        onStatus: (String status) {
          onStatus?.call(status);
        },
      );
      _initialized = available;
      return available;
    } catch (error) {
      debugPrint('ReadingSpeechEngine init error: $error');
      _initialized = false;
      return false;
    }
  }

  @override
  Future<bool> start({
    required ReadingTranscriptCallback onResult,
    ReadingLevelCallback? onLevel,
    Duration listenFor = const Duration(seconds: 30),
    Duration pauseFor = const Duration(seconds: 3),
  }) async {
    if (!_initialized) {
      final ok = await initialize(onError: _onError);
      if (!ok) return false;
    }
    _pending = _ReadingListenRequest(
      onResult: onResult,
      onLevel: onLevel,
      listenFor: listenFor,
      pauseFor: pauseFor,
    );
    _triedNetworkFallback = false;
    return _listen(onDevice: true);
  }

  Future<bool> _listen({required bool onDevice}) async {
    final request = _pending;
    if (request == null) return false;
    _currentOnDevice = onDevice;
    try {
      await _speech.listen(
        // التعرف لازم يكون بالإنجليزية، حتى إلا كان الهاتف بالعربية.
        localeId: 'en_US',
        listenFor: request.listenFor,
        pauseFor: request.pauseFor,
        onSoundLevelChange: request.onLevel,
        listenOptions: SpeechListenOptions(
          partialResults: true,
          cancelOnError: false,
          // قراءة جمل كاملة: الوضع ديال الإملاء أدق من وضع الأوامر القصيرة.
          listenMode: ListenMode.dictation,
          onDevice: onDevice,
        ),
        onResult: (SpeechRecognitionResult result) {
          var confidence = -1.0;
          if (result.alternates.isNotEmpty) {
            confidence = result.alternates.first.confidence;
          }
          request.onResult(result.recognizedWords, result.finalResult, confidence);
        },
      );
      return true;
    } catch (error) {
      debugPrint('ReadingSpeechEngine start error: $error');
      if (onDevice && !_triedNetworkFallback) {
        // التعرف على الجهاز ما اشتغلش: كنعاودو مرة وحدة بالسحابي.
        _triedNetworkFallback = true;
        return _listen(onDevice: false);
      }
      return false;
    }
  }

  /// التعرف على الجهاز ما توفرش (حزمة إنجليزية ناقصة، محرك معطل...):
  /// كنعاودو مرة وحدة بلا `onDevice` قبل ما نعلنو الفشل للمتعلم.
  ///
  /// ولكن وضع «بلا اتصال» كيحكم: إلا كان مفعّل، ما كنعاودوش على الشبكة
  /// نهائياً وكنقولو للمتعلم ينصب الحزمة المحلية. وإلا، كنعاودو وكنسجلو
  /// بلي هاد المحاولة تعرفات على الشبكة باش الواجهة تقولها.
  bool _retryOnNetwork(String errorMsg) {
    final lower = errorMsg.toLowerCase();
    final deviceProblem = lower.contains('on_device') ||
        lower.contains('ondevice') ||
        lower.contains('language') ||
        lower.contains('client') ||
        lower.contains('network') ||
        lower.contains('server') ||
        lower.contains('busy');
    if (!deviceProblem) return false;
    if (!_currentOnDevice || _triedNetworkFallback || _pending == null) return false;
    _triedNetworkFallback = true;
    unawaited(PrivacySettings.offlineOnly().then((offlineOnly) {
      if (offlineOnly) {
        _onError?.call(offlinePackMissingMessageAr);
        return;
      }
      usedNetworkRecogniser = true;
      _listen(onDevice: false).catchError((Object error) {
        debugPrint('ReadingSpeechEngine network fallback error: $error');
        _onError?.call(mapErrorToAr(errorMsg));
        return false;
      });
    }));
    return true;
  }

  @override
  Future<void> stop() async {
    try {
      await _speech.stop();
    } catch (_) {}
  }

  @override
  Future<void> cancel() async {
    try {
      await _speech.cancel();
    } catch (_) {}
  }

  /// كتحول كود الخطأ ديال المحرك لرسالة عربية واضحة.
  static String mapErrorToAr(String code) {
    final lower = code.toLowerCase();
    if (lower.contains('permission') || lower.contains('not_allowed')) {
      return micPermissionMessageAr;
    }
    if (lower.contains('language') ||
        lower.contains('on_device') ||
        lower.contains('ondevice') ||
        lower.contains('offline') ||
        lower.contains('network') ||
        lower.contains('server') ||
        lower.contains('client')) {
      return offlinePackMissingMessageAr;
    }
    if (lower.contains('no_match') || lower.contains('speech_timeout')) {
      return 'ما سمعناش كلام واضح. عاود الجملة بصوت عادي وقريب من الميكروفون.';
    }
    return 'تعذر التعرف على الصوت مؤقتاً. عاود جرّب، ولا استعمل «كتب بدل ما سمعت».';
  }
}

/// طلب استماع محفوظ باش نعاودوه بالوضع السحابي إلا فشل المحلي.
class _ReadingListenRequest {
  const _ReadingListenRequest({
    required this.onResult,
    required this.listenFor,
    required this.pauseFor,
    this.onLevel,
  });

  final ReadingTranscriptCallback onResult;
  final ReadingLevelCallback? onLevel;
  final Duration listenFor;
  final Duration pauseFor;
}
