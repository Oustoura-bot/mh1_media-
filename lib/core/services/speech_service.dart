import 'package:flutter/foundation.dart';
import 'package:audioplayers/audioplayers.dart';
import 'offline_tts_service.dart';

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
/// 3. تدعم التحكم في السرعة (Rate Control: 0.75x, 1.0x, 1.25x)
/// 4. تدعم التبديل بين إظهار وإخفاء الترجمة (Translation Toggle)
/// 5. تقدم ملاحظات صادقة باللغة العربية حول حالة محرك الصوت
class SpeechService {
  static final SpeechService _instance = SpeechService._internal();
  factory SpeechService() => _instance;
  SpeechService._internal();

  final AudioPlayer _audioPlayer = AudioPlayer();
  final OfflineTtsService _ttsService = OfflineTtsService();

  SpeechPlaybackRate _currentRate = SpeechPlaybackRate.normal;
  bool _showTranslation = true;
  bool _isPlaying = false;
  String _lastSpokenText = '';

  SpeechPlaybackRate get currentRate => _currentRate;
  bool get showTranslation => _showTranslation;
  bool get isPlaying => _isPlaying;
  String get lastSpokenText => _lastSpokenText;

  /// تبديل حالة عرض الترجمة
  bool toggleTranslation() {
    _showTranslation = !_showTranslation;
    return _showTranslation;
  }

  /// ضبط سرعة النطق
  Future<void> setPlaybackRate(SpeechPlaybackRate rate) async {
    _currentRate = rate;
    await _ttsService.setRate(rate.rate);
    try {
      await _audioPlayer.setPlaybackRate(rate.rate);
    } catch (_) {}
  }

  /// نطق الكلمة أو العبارة الإنجليزية مع مسار صوتي اختياري
  Future<bool> playOrSpeak(String englishText, {String? audioAssetPath}) async {
    _lastSpokenText = englishText;
    _isPlaying = true;

    // 1. محاولة تشغيل الملف الصوتي المحلي إذا كان متوفراً
    if (audioAssetPath != null && audioAssetPath.isNotEmpty) {
      try {
        await _audioPlayer.stop();
        await _audioPlayer.setPlaybackRate(_currentRate.rate);
        await _audioPlayer.play(AssetSource(audioAssetPath));
        _isPlaying = false;
        return true;
      } catch (e) {
        debugPrint('Audio asset not found, falling back to Android TTS: $e');
      }
    }

    // 2. الرجوع الاحتياطي الصادق إلى محرك أندرويد الصوتي دون اتصال
    try {
      await _ttsService.speak(englishText, rate: _currentRate.rate * 0.45);
      _isPlaying = false;
      return true;
    } catch (e) {
      _isPlaying = false;
      debugPrint('TTS fallback error: $e');
      return false;
    }
  }

  /// إيقاف أي صوت مشغل حالياً
  Future<void> stop() async {
    try {
      await _audioPlayer.stop();
      await _ttsService.stop();
    } catch (_) {}
    _isPlaying = false;
  }

  /// رسالة توجيهية واضحة وصادقة في حال تعذر النطق على جهاز أندرويد قديم
  static String getOfflineTtsGuidanceAr() {
    return 'يعتمد النطق الصوتي أوفلاين على محرك Google TTS المدمج في هاتفك. إذا لم تسمع صوتاً، تأكد من تنزيل حزمة اللغة الإنجليزية (en-US) دون إنترنت من إعدادات النظام: الإعدادات > إمكانية الوصول > تحويل النص إلى كلام.';
  }
}
