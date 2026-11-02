import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter_tts/flutter_tts.dart';

/// خدمة النطق الصوتي أوفلاين (Offline Text-to-Speech Service)
/// تعتمد على محرك الصوت المدمج في نظام أندرويد (Google TTS / System Voice Engine)
/// تعمل 100% دون الحاجة إلى إنترنت
class OfflineTtsService {
  static final OfflineTtsService _instance = OfflineTtsService._internal();
  factory OfflineTtsService() => _instance;
  OfflineTtsService._internal();

  FlutterTts? _flutterTts;
  bool _isInitialized = false;
  bool _isPlaying = false;
  double _currentRate = 0.45; // معدل نطق هادئ ومناسب للتعلم

  bool get isPlaying => _isPlaying;
  double get currentRate => _currentRate;

  Future<void> init() async {
    if (_isInitialized) return;

    try {
      _flutterTts = FlutterTts();

      // إعدادات أندرويد المتقدمة لضمان النطق دون إنترنت
      if (!kIsWeb && Platform.isAndroid) {
        await _flutterTts?.setEngine('com.google.android.tts');
      }

      await _flutterTts?.setLanguage('en-US');
      await _flutterTts?.setSpeechRate(_currentRate);
      await _flutterTts?.setVolume(1.0);
      await _flutterTts?.setPitch(1.0);

      _flutterTts?.setStartHandler(() {
        _isPlaying = true;
      });

      _flutterTts?.setCompletionHandler(() {
        _isPlaying = false;
      });

      _flutterTts?.setErrorHandler((msg) {
        _isPlaying = false;
        debugPrint('Offline TTS Error: $msg');
      });

      _isInitialized = true;
    } catch (e) {
      debugPrint('Failed to initialize Flutter TTS: $e');
    }
  }

  /// نطق جملة أو كلمة بالإنجليزية دون إنترنت
  Future<void> speak(String text, {double? rate}) async {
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
      await _flutterTts?.speak(text);
    } catch (e) {
      debugPrint('Error speaking text offline: $e');
    }
  }

  /// ضبط سرعة النطق (0.8x, 1.0x, 1.2x)
  Future<void> setRate(double rate) async {
    _currentRate = rate * 0.45; // معايرة تناسب محرك أندرويد
    await _flutterTts?.setSpeechRate(_currentRate);
  }

  /// إيقاف الصوت
  Future<void> stop() async {
    try {
      await _flutterTts?.stop();
      _isPlaying = false;
    } catch (e) {
      debugPrint('Error stopping TTS: $e');
    }
  }
}
