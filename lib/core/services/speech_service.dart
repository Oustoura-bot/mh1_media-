import 'package:flutter/foundation.dart';
import 'audio_playback_service.dart';
import 'offline_tts_service.dart';
import 'phrase_audio_assets.dart';
import 'voice_pack_service.dart';

/// سرعات النطق الصوتي المتاحة
enum SpeechPlaybackRate {
  slow(0.75, '0.75x بطيء'),
  normal(1.0, '1.0x عادي'),
  fast(1.25, '1.25x سريع');

  final double rate;
  final String labelAr;

  const SpeechPlaybackRate(this.rate, this.labelAr);
}

/// خدمة النطق الصوتي الموحدة (Speech Service)
/// 1. تحاول أولاً تشغيل الملف الصوتي المسجل محلياً (Audio Asset)
/// 2. في حال عدم وجود ملف صوتي مسجل، تعود تلقائياً لمحرك النطق المدمج بأندرويد (Offline TTS Fallback)
/// 3. تدعم التحكم في السرعة (Rate Control: 0.75x, 1.0x, 1.25x)، اللغة (en-US / en-GB)، إعادة التشغيل والإيقاف
/// 4. تقدم ملاحظات صادقة باللغة العربية حول حالة محرك الصوت
class SpeechService {
  static final SpeechService _instance = SpeechService._internal();
  factory SpeechService() => _instance;
  SpeechService._internal();

  final AudioPlaybackService _audioPlayback = AudioPlaybackService();
  final OfflineTtsService _ttsService = OfflineTtsService();

  SpeechPlaybackRate _currentRate = SpeechPlaybackRate.normal;
  bool _showTranslation = true;
  bool _isPlaying = false;
  String _lastSpokenText = '';
  String _currentLocale = 'en-US';

  SpeechPlaybackRate get currentRate => _currentRate;
  bool get showTranslation => _showTranslation;
  bool get isPlaying => _isPlaying;
  String get lastSpokenText => _lastSpokenText;
  String get currentLocale => _currentLocale;
  bool get isEnglishVoicePackAvailable => _ttsService.isEnglishPackAvailable;

  void setHandlers({
    VoidCallback? onStart,
    VoidCallback? onComplete,
    void Function(String message)? onError,
  }) {
    _ttsService.setHandlers(
      onStart: () {
        _isPlaying = true;
        onStart?.call();
      },
      onComplete: () {
        _isPlaying = false;
        onComplete?.call();
      },
      onError: (msg) {
        _isPlaying = false;
        onError?.call(msg);
      },
    );
  }

  /// تبديل حالة عرض الترجمة
  bool toggleTranslation() {
    _showTranslation = !_showTranslation;
    return _showTranslation;
  }

  /// ضبط سرعة النطق
  Future<void> setPlaybackRate(SpeechPlaybackRate rate) async {
    _currentRate = rate;
    await _ttsService.setRate(rate.rate);
    await _audioPlayback.setPlaybackRate(rate.rate);
  }

  /// تغيير لهجة النطق (en-US أو en-GB)
  Future<bool> setLanguage(String localeId) async {
    final normalized =
        (localeId == 'en_GB' || localeId == 'en-GB') ? 'en-GB' : 'en-US';
    _currentLocale = normalized;
    return _ttsService.setLanguage(normalized);
  }

  Future<List<Map<String, String>>> getAvailableVoices() {
    return _ttsService.getAvailableEnglishVoices();
  }

  Future<void> setVoice(String name, String locale) {
    return _ttsService.setVoice(name, locale);
  }

  /// نطق الكلمة أو العبارة الإنجليزية مع مسار صوتي اختياري
  Future<bool> playOrSpeak(String englishText, {String? audioAssetPath}) async {
    if (englishText.trim().isEmpty) return false;
    _lastSpokenText = englishText;
    _isPlaying = true;

    // 1. محاولة تشغيل الملف الصوتي المحلي إذا كان متوفراً
    if (audioAssetPath != null && audioAssetPath.isNotEmpty) {
      final playedAsset = await _audioPlayback.playAsset(
        audioAssetPath,
        playbackRate: _currentRate.rate,
      );
      if (playedAsset) {
        _isPlaying = false;
        return true;
      }
    }

    // 2. الجمل المرفقة مع التطبيق (نفس الصوت المولّد)
    final phraseAsset = await PhraseAudioAssets.resolveBundled(englishText);
    if (phraseAsset != null) {
      final played = await _audioPlayback.playAsset(
        phraseAsset,
        playbackRate: _currentRate.rate,
      );
      if (played) {
        _isPlaying = false;
        return true;
      }
    }

    // 3. حزمة جمل الأمثلة إلا كانت منزلة فمساحة التطبيق
    final packFile = await VoicePackService.findPhrase(englishText);
    if (packFile != null) {
      final played = await _audioPlayback.playFile(
        packFile,
        playbackRate: _currentRate.rate,
      );
      if (played) {
        _isPlaying = false;
        return true;
      }
    }

    // 4. الرجوع الاحتياطي الصادق إلى محرك أندرويد الصوتي دون اتصال
    try {
      final ok = await _ttsService.speak(
        englishText,
        rate: _currentRate.rate * 0.45,
      );
      _isPlaying = ok;
      return ok;
    } catch (e) {
      _isPlaying = false;
      debugPrint('TTS fallback error: $e');
      return false;
    }
  }

  /// إعادة تشغيل آخر جملة نُطقت
  Future<bool> replayLast() async {
    if (_lastSpokenText.isEmpty) return false;
    return playOrSpeak(_lastSpokenText);
  }

  /// إيقاف أي صوت مشغل حالياً
  Future<void> stop() async {
    await _audioPlayback.stop();
    await _ttsService.stop();
    _isPlaying = false;
  }

  /// رسالة توجيهية واضحة وصادقة في حال تعذر النطق على جهاز أندرويد قديم
  static String getOfflineTtsGuidanceAr() {
    return 'يعتمد النطق الصوتي أوفلاين على محرك Google TTS المدمج في هاتفك. إذا لم تسمع صوتاً، تأكد من تنزيل حزمة اللغة الإنجليزية (en-US أو en-GB) دون إنترنت من إعدادات النظام: الإعدادات > إمكانية الوصول > تحويل النص إلى كلام.';
  }
}
