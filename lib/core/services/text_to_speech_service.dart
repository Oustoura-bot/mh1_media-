import 'package:flutter/foundation.dart';
import 'speech_service.dart';

/// واجهة قابلة للحقن والاختبار لمحرك Text-to-Speech
abstract class TtsEngineAdapter {
  Future<bool> speak(String text);
  Future<void> stop();
  Future<void> setRate(double rate);
  Future<bool> setLanguage(String localeId);
  Future<List<Map<String, String>>> getAvailableVoices();
  Future<void> setVoice(String name, String locale);
  void setHandlers({
    VoidCallback? onStart,
    VoidCallback? onComplete,
    void Function(String message)? onError,
  });
}

class DefaultSpeechServiceAdapter implements TtsEngineAdapter {
  final SpeechService _speechService;
  DefaultSpeechServiceAdapter([SpeechService? speechService])
      : _speechService = speechService ?? SpeechService();

  @override
  Future<bool> speak(String text) => _speechService.playOrSpeak(text);

  @override
  Future<void> stop() => _speechService.stop();

  @override
  Future<void> setRate(double rate) {
    final matched = SpeechPlaybackRate.values.firstWhere(
      (r) => (r.rate - rate).abs() < 0.05,
      orElse: () => SpeechPlaybackRate.normal,
    );
    return _speechService.setPlaybackRate(matched);
  }

  @override
  Future<bool> setLanguage(String localeId) =>
      _speechService.setLanguage(localeId);

  @override
  Future<List<Map<String, String>>> getAvailableVoices() =>
      _speechService.getAvailableVoices();

  @override
  Future<void> setVoice(String name, String locale) =>
      _speechService.setVoice(name, locale);

  @override
  void setHandlers({
    VoidCallback? onStart,
    VoidCallback? onComplete,
    void Function(String message)? onError,
  }) {
    _speechService.setHandlers(
      onStart: onStart,
      onComplete: onComplete,
      onError: onError,
    );
  }
}

/// خدمة Text-to-Speech عالية المستوى للمحادثة الصوتية وتدريب النطق
class TextToSpeechService {
  final TtsEngineAdapter _adapter;
  bool _isSpeaking = false;
  String _lastSpokenText = '';
  double _currentRate = 1.0;
  String _currentLocale = 'en_US';

  static final TextToSpeechService _instance =
      TextToSpeechService._internal(DefaultSpeechServiceAdapter());

  factory TextToSpeechService() => _instance;

  TextToSpeechService.withAdapter(TtsEngineAdapter adapter)
      : _adapter = adapter;

  TextToSpeechService._internal(this._adapter);

  bool get isSpeaking => _isSpeaking;
  String get lastSpokenText => _lastSpokenText;
  double get currentRate => _currentRate;
  String get currentLocale => _currentLocale;

  void setHandlers({
    VoidCallback? onStart,
    VoidCallback? onComplete,
    void Function(String message)? onError,
  }) {
    _adapter.setHandlers(
      onStart: () {
        _isSpeaking = true;
        onStart?.call();
      },
      onComplete: () {
        _isSpeaking = false;
        onComplete?.call();
      },
      onError: (msg) {
        _isSpeaking = false;
        onError?.call(msg);
      },
    );
  }

  Future<bool> speak(String text) async {
    if (text.trim().isEmpty) return false;
    _lastSpokenText = text.trim();
    _isSpeaking = true;
    final ok = await _adapter.speak(_lastSpokenText);
    if (!ok) _isSpeaking = false;
    return ok;
  }

  Future<bool> replayLast() async {
    if (_lastSpokenText.isEmpty) return false;
    return speak(_lastSpokenText);
  }

  Future<void> stop() async {
    await _adapter.stop();
    _isSpeaking = false;
  }

  Future<void> setSpeed(double rate) async {
    _currentRate = rate;
    await _adapter.setRate(rate);
  }

  Future<bool> setLocale(String localeId) async {
    final normalized = localeId.replaceAll('-', '_');
    if (normalized.startsWith('ar')) {
      // المدرب فـ«قولها بالإنجليزية» كيهدر بالعربية.
      _currentLocale = 'ar_SA';
    } else if (normalized == 'en_GB') {
      _currentLocale = 'en_GB';
    } else {
      _currentLocale = 'en_US';
    }
    return _adapter.setLanguage(_currentLocale);
  }

  Future<List<Map<String, String>>> getVoices() =>
      _adapter.getAvailableVoices();

  Future<void> setVoice(String name, String locale) =>
      _adapter.setVoice(name, locale);
}
