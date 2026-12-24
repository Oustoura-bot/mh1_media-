import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:speech_to_text/speech_recognition_error.dart';
import 'package:speech_to_text/speech_recognition_result.dart';
import 'package:speech_to_text/speech_to_text.dart';

import 'privacy_settings.dart';

typedef PartialTranscriptCallback = void Function(String partialText);
typedef FinalTranscriptCallback = void Function(String finalText);
typedef SpeechErrorCallback = void Function(String errorMessageAr);
typedef SpeechStatusCallback = void Function(String status);

/// واجهة مجردة قابلة للاختبار لمحرك تحويل الكلام إلى نص (Speech-to-Text)
abstract class SpeechRecognizerAdapter {
  Future<bool> initialize({
    SpeechErrorCallback? onError,
    SpeechStatusCallback? onStatus,
  });

  Future<void> listen({
    required String localeId,
    required Duration listenFor,
    required Duration pauseFor,
    required void Function(String words, bool isFinal) onResult,
    /// عند الطلب: ابدأ مباشرة بالتعرف على الجهاز (بلا إنترنت) بدل التعرف السحابي.
    bool preferOnDevice = false,
  });

  Future<void> stop();
  Future<void> cancel();
  bool get isListening;

  /// واش آخر تعبئة دارت على الشبكة (ماشي فالجهاز)؟
  bool get usedNetworkRecogniser;
}

/// التنفيذ الفعلي باستخدام حزمة speech_to_text المتوافقة مع Flutter 3.27
class SpeechToTextPluginAdapter implements SpeechRecognizerAdapter {
  final SpeechToText _speech = SpeechToText();
  bool _initialized = false;

  // آخر جلسة استماع، لإعادة المحاولة تلقائياً بالتعرف على الجهاز عند انقطاع الشبكة
  String? _lastLocale;
  Duration? _lastListenFor;
  Duration? _lastPauseFor;
  void Function(String words, bool isFinal)? _lastOnResult;
  bool _triedFallback = false;
  bool _currentOnDevice = false;

  /// واش آخر تعرف دار على الشبكة (ماشي فالجهاز)؟
  bool usedNetworkRecogniser = false;

  static bool _isNetworkLikeError(String code) {
    final lower = code.toLowerCase();
    return lower.contains('network') || lower.contains('server');
  }

  @override
  bool get isListening => _speech.isListening;

  @override
  Future<bool> initialize({
    SpeechErrorCallback? onError,
    SpeechStatusCallback? onStatus,
  }) async {
    if (_initialized) return _speech.isAvailable;
    try {
      final available = await _speech.initialize(
        onError: (SpeechRecognitionError error) {
          // محاولة واحدة بالوضع الآخر قبل إعلان الفشل:
          // - التعرف السحابي فشل بسبب الشبكة ← جرّب التعرف على الجهاز.
          // - التعرف على الجهاز غير متوفر/فشل ← جرّب السحابي.
          if (!_triedFallback && _lastOnResult != null) {
            final shouldRetryOnDevice = !_currentOnDevice &&
                _isNetworkLikeError(error.errorMsg);
            final shouldRetryOnNetwork = _currentOnDevice;
            if (shouldRetryOnDevice || shouldRetryOnNetwork) {
              _triedFallback = true;
              unawaited(PrivacySettings.offlineOnly().then((offlineOnly) {
                // وضع «بلا اتصال» كيحكم: ما كنرجعوش للشبكة حتى إلا فشل الجهاز.
                if (offlineOnly && shouldRetryOnNetwork) {
                  onError?.call(SpeechRecognitionService.offlinePackMissingMessageAr);
                  return;
                }
                if (shouldRetryOnNetwork) usedNetworkRecogniser = true;
                _startListen(onDevice: shouldRetryOnDevice).catchError((_) {
                  onError?.call(_mapErrorToAr(error.errorMsg));
                });
              }));
              return;
            }
          }
          onError?.call(_mapErrorToAr(error.errorMsg));
        },
        onStatus: (String status) {
          onStatus?.call(status);
        },
      );
      _initialized = available;
      return available;
    } catch (_) {
      return false;
    }
  }

  @override
  Future<void> listen({
    required String localeId,
    required Duration listenFor,
    required Duration pauseFor,
    required void Function(String words, bool isFinal) onResult,
    bool preferOnDevice = false,
  }) async {
    _lastLocale = localeId;
    _lastListenFor = listenFor;
    _lastPauseFor = pauseFor;
    _lastOnResult = onResult;
    _triedFallback = false;
    await _startListen(onDevice: preferOnDevice);
  }

  Future<void> _startListen({required bool onDevice}) {
    final onResult = _lastOnResult!;
    _currentOnDevice = onDevice;
    return _speech.listen(
      localeId: _lastLocale!,
      listenFor: _lastListenFor,
      pauseFor: _lastPauseFor,
      listenOptions: SpeechListenOptions(
        partialResults: true,
        cancelOnError: false,
        listenMode: ListenMode.confirmation,
        // عند توفر الإنترنت: التعرف العادي (والذي يستخدم حزمة الجهاز إن وجدت).
        // بلا إنترنت: نبدأ مباشرة بالتعرف على الجهاز، وإلا فشل التعرف كلياً.
        onDevice: onDevice,
      ),
      onResult: (SpeechRecognitionResult result) {
        onResult(result.recognizedWords, result.finalResult);
      },
    );
  }

  @override
  Future<void> stop() => _speech.stop();

  @override
  Future<void> cancel() => _speech.cancel();

  static String _mapErrorToAr(String code) {
    final lower = code.toLowerCase();
    if (lower.contains('speech_timeout') || lower.contains('no_match')) {
      return 'توقف الاستماع لعدم سماع كلام واضح. حاول التحدث بوضوح أو استخدم الكتابة.';
    }
    if (lower.contains('network')) {
      return 'تأثر التعرف الصوتي السحابي بانقطاع الشبكة. يمكنك استخدام الكتابة أو إعادة المحاولة.';
    }
    if (lower.contains('permission')) {
      return 'صلاحية الميكروفون غير مفعلة على هذا الجهاز.';
    }
    if (lower.contains('language_unavailable') ||
        lower.contains('language_not_supported') ||
        lower.contains('on_device')) {
      return SpeechRecognitionService.offlinePackMissingMessageAr;
    }
    return 'تعذر التعرف على الصوت مؤقتاً، يمكنك المحاولة مجدداً أو استخدام الكتابة.';
  }
}

/// خدمة تحويل كلام المتعلم الإنجليزي إلى نص نظيف (en_US أو en_GB)
class SpeechRecognitionService {
  /// رسالة صريحة ملي ما تكونش حزمة التعرف الصوتي المحلي منصبة فالهاتف.
  static const String offlinePackMissingMessageAr =
      'ما كاينش حزمة تعرف صوتي محلية (Offline speech) لهذه اللغة فالهاتف. '
      'زيدها من: الإعدادات  -  الإدارة العامة  -  اللغة والإدخال  -  التعرف الصوتي على الجهاز، '
      'ولا من إعدادات Google  -  الصوت  -  التنزيل بلا إنترنت. '
      'التدريب مازال شغال: غادي تحصل على تقييم تقريبي بلا إنترنت.';

  static const String unavailableMessageAr =
      'التعرف الصوتي غير متاح على هذا الجهاز حاليًا. يمكنك استخدام الكتابة أو تفعيل خدمات التعرف الصوتي.';

  final SpeechRecognizerAdapter _adapter;
  bool _isAvailable = false;
  bool _isListening = false;
  String _lastTranscript = '';
  Timer? _silenceTimer;
  SpeechStatusCallback? _sessionStatusHandler;

  static final SpeechRecognitionService _instance =
      SpeechRecognitionService._internal(SpeechToTextPluginAdapter());

  factory SpeechRecognitionService() => _instance;

  SpeechRecognitionService.withAdapter(SpeechRecognizerAdapter adapter)
      : _adapter = adapter;

  SpeechRecognitionService._internal(this._adapter);

  bool get isAvailable => _isAvailable;

  /// واش آخر تعرف دار على الشبكة (ماشي فالجهاز)؟
  bool get usedNetworkRecogniser => _adapter.usedNetworkRecogniser;
  bool get isListening => _isListening || _adapter.isListening;
  String get lastTranscript => _lastTranscript;

  /// تنظيف النص المستخرج قبل إرساله لمحرك التحليل أو الذكاء الاصطناعي
  static String sanitizeTranscript(String raw) {
    return raw
        .replaceAll(RegExp(r'\s+'), ' ')
        .replaceAll(RegExp(r'[\u0000-\u001F\u007F]'), '')
        .trim();
  }

  Future<bool> initialize({
    SpeechErrorCallback? onError,
    SpeechStatusCallback? onStatus,
  }) async {
    try {
      _isAvailable = await _adapter.initialize(
        onError: onError,
        onStatus: (status) {
          _sessionStatusHandler?.call(status);
          if (status == 'done' || status == 'notListening') {
            _isListening = false;
          }
          onStatus?.call(status);
        },
      );
      return _isAvailable;
    } catch (e) {
      debugPrint('SpeechRecognitionService init error: $e');
      _isAvailable = false;
      return false;
    }
  }

  /// بدء الاستماع مع دعم النص الحي والانتهاء التلقائي بعد صمت مناسب
  Future<bool> startListening({
    String localeId = 'en_US',
    Duration listenFor = const Duration(seconds: 30),
    Duration pauseFor = const Duration(seconds: 4),
    /// بلا إنترنت: نطلب من المحرك التعرف على الجهاز مباشرة.
    bool preferOnDevice = false,
    required PartialTranscriptCallback onPartialResult,
    required FinalTranscriptCallback onFinalResult,
    required SpeechErrorCallback onError,
  }) async {
    final normalizedLocale = localeId == 'en_GB' ? 'en_GB' : 'en_US';
    _lastTranscript = '';

    if (!_isAvailable) {
      final ok = await initialize(onError: onError);
      if (!ok) {
        onError(unavailableMessageAr);
        return false;
      }
    }

    _isListening = true;
    _silenceTimer?.cancel();

    // تسليم النتيجة النهائية مرة واحدة فقط (قد تصل من النتيجة النهائية
    // أو من حالة المحرك done؛ بعض الأجهزة لا ترسل finalResult أبداً)
    var delivered = false;
    void deliverFinal() {
      if (delivered) return;
      delivered = true;
      _silenceTimer?.cancel();
      _sessionStatusHandler = null;
      _isListening = false;
      onFinalResult(_lastTranscript);
    }

    // عند توقف المحرك (done/notListening) مع وجود نص ملتقط ولم يُسلَّم بعد،
    // سلّمه كنتيجة نهائية حتى لا يضيع كلام المستخدم.
    _sessionStatusHandler = (status) {
      if ((status == 'done' || status == 'notListening') &&
          !delivered &&
          _lastTranscript.isNotEmpty) {
        deliverFinal();
      }
    };

    _silenceTimer = Timer(listenFor, () async {
      if (delivered || !_isListening) return;
      if (_lastTranscript.isEmpty) {
        await stopListening();
        onError('توقف الاستماع تلقائياً بعد فترة صمت. يمكنك الضغط للتحدث مرة أخرى.');
      } else {
        try {
          await _adapter.stop();
        } catch (_) {}
        deliverFinal();
      }
    });

    try {
      await _adapter.listen(
        localeId: normalizedLocale,
        listenFor: listenFor,
        pauseFor: pauseFor,
        preferOnDevice: preferOnDevice,
        onResult: (words, isFinal) {
          final cleaned = sanitizeTranscript(words);
          if (cleaned.isNotEmpty) {
            _lastTranscript = cleaned;
            onPartialResult(cleaned);
          }
          if (isFinal) {
            deliverFinal();
          }
        },
      );
      return true;
    } catch (_) {
      _silenceTimer?.cancel();
      _sessionStatusHandler = null;
      _isListening = false;
      onError(unavailableMessageAr);
      return false;
    }
  }

  Future<String> stopListening() async {
    _silenceTimer?.cancel();
    _sessionStatusHandler = null;
    _isListening = false;
    try {
      await _adapter.stop();
    } catch (_) {}
    return _lastTranscript;
  }

  Future<void> cancelListening() async {
    _silenceTimer?.cancel();
    _sessionStatusHandler = null;
    _isListening = false;
    try {
      await _adapter.cancel();
    } catch (_) {}
  }
}
