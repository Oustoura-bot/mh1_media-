import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter_tts/flutter_tts.dart';

/// خدمة النطق الصوتي أوفلاين (Offline Text-to-Speech Service)
/// تعتمد على محرك الصوت المدمج في نظام أندرويد (Google TTS / System Voice Engine)
/// تعمل 100% دون الحاجة إلى إنترنت وتدعم en-US و en-GB وتغيير الصوت والسرعة
class OfflineTtsService {
  static final OfflineTtsService _instance = OfflineTtsService._internal();
  factory OfflineTtsService() => _instance;
  OfflineTtsService._internal();

  FlutterTts? _flutterTts;
  bool _isInitialized = false;
  bool _isPlaying = false;
  bool _isEnglishPackAvailable = true;
  double _currentRate = 0.45; // معدل نطق هادئ ومناسب للتعلم
  String _currentLocale = 'en-US';
  VoidCallback? _onStartCallback;
  VoidCallback? _onCompleteCallback;
  void Function(String message)? _onErrorCallback;

  bool get isPlaying => _isPlaying;
  double get currentRate => _currentRate;
  String get currentLocale => _currentLocale;
  bool get isEnglishPackAvailable => _isEnglishPackAvailable;

  void setHandlers({
    VoidCallback? onStart,
    VoidCallback? onComplete,
    void Function(String message)? onError,
  }) {
    _onStartCallback = onStart;
    _onCompleteCallback = onComplete;
    _onErrorCallback = onError;
  }

  Future<void> init() async {
    if (_isInitialized) return;

    try {
      _flutterTts = FlutterTts();

      // إعدادات أندرويد المتقدمة لضمان النطق دون إنترنت
      if (!kIsWeb && Platform.isAndroid) {
        try {
          await _flutterTts?.setEngine('com.google.android.tts');
        } catch (_) {}
      }

      try {
        final langAvailable = await _flutterTts?.isLanguageAvailable(_currentLocale);
        if (langAvailable == false || langAvailable == 0) {
          _isEnglishPackAvailable = false;
        }
      } catch (_) {}

      await _flutterTts?.setLanguage(_currentLocale);
      await _flutterTts?.setSpeechRate(_currentRate);
      await _flutterTts?.setVolume(1.0);
      await _flutterTts?.setPitch(1.0);

      _flutterTts?.setStartHandler(() {
        _isPlaying = true;
        _onStartCallback?.call();
      });

      _flutterTts?.setCompletionHandler(() {
        _isPlaying = false;
        _onCompleteCallback?.call();
      });

      _flutterTts?.setCancelHandler(() {
        _isPlaying = false;
        _onCompleteCallback?.call();
      });

      _flutterTts?.setErrorHandler((msg) {
        _isPlaying = false;
        debugPrint('Offline TTS Error: $msg');
        _onErrorCallback?.call(msg.toString());
      });

      _isInitialized = true;
    } catch (e) {
      debugPrint('Failed to initialize Flutter TTS: $e');
    }
  }

  /// تبديل اللغة بين الإنجليزية الأمريكية والبريطانية
  Future<bool> setLanguage(String locale) async {
    final normalized = (locale == 'en_GB' || locale == 'en-GB') ? 'en-GB' : 'en-US';
    _currentLocale = normalized;
    if (!_isInitialized) await init();
    try {
      final available = await _flutterTts?.isLanguageAvailable(normalized);
      if (available == false || available == 0) {
        _isEnglishPackAvailable = false;
        return false;
      }
      await _flutterTts?.setLanguage(normalized);
      _isEnglishPackAvailable = true;
      return true;
    } catch (_) {
      return false;
    }
  }

  /// جلب الأصوات الإنجليزية المتاحة على الجهاز إن وُجدت
  Future<List<Map<String, String>>> getAvailableEnglishVoices() async {
    if (!_isInitialized) await init();
    try {
      final rawVoices = await _flutterTts?.getVoices;
      if (rawVoices is! List) return const [];
      final voices = <Map<String, String>>[];
      for (final item in rawVoices) {
        if (item is Map) {
          final name = item['name']?.toString() ?? '';
          final locale = item['locale']?.toString() ?? '';
          if (name.isNotEmpty && locale.toLowerCase().startsWith('en')) {
            voices.add({'name': name, 'locale': locale});
          }
        }
      }
      return voices;
    } catch (_) {
      return const [];
    }
  }

  /// تعيين صوت معين من الأصوات المتوفرة
  Future<void> setVoice(String name, String locale) async {
    if (!_isInitialized) await init();
    try {
      await _flutterTts?.setVoice({'name': name, 'locale': locale});
    } catch (_) {}
  }

  /// نطق جملة أو كلمة بالإنجليزية دون إنترنت
  Future<bool> speak(String text, {double? rate}) async {
    if (text.trim().isEmpty) return false;
    if (!_isInitialized) {
      await init();
    }

    try {
      if (rate != null) {
        await _flutterTts?.setSpeechRate(rate);
      } else {
        await _flutterTts?.setSpeechRate(_currentRate);
      }

      await _flutterTts?.stop();
      final res = await _flutterTts?.speak(text);
      _isPlaying = true;
      return res != 0;
    } catch (e) {
      _isPlaying = false;
      debugPrint('Error speaking text offline: $e');
      return false;
    }
  }

  /// ضبط سرعة النطق (0.75x, 1.0x, 1.25x)
  Future<void> setRate(double rate) async {
    _currentRate = rate * 0.45; // معايرة تناسب محرك أندرويد
    try {
      await _flutterTts?.setSpeechRate(_currentRate);
    } catch (_) {}
  }

  /// إيقاف الصوت
  Future<void> stop() async {
    try {
      await _flutterTts?.stop();
      _isPlaying = false;
      _onCompleteCallback?.call();
    } catch (e) {
      debugPrint('Error stopping TTS: $e');
    }
  }
}
