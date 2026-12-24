import 'coach_voice_service.dart';
import 'offline_tts_service.dart';

/// دالة نطق قابلة للحقن (باش نقدرو نتيستيو التوجيه بلا محرك صوت).
typedef TtsSpeak = Future<bool> Function(String text, {double? rate});

/// توجيه النطق حسب لغة النص.
///
/// القاعدة: أي نص فيه حروف عربية كيمشي للمحرك العربي (صوت المدرب)، وأي نص
/// إنجليزي كيمشي لمحرك النطق الإنجليزي. هكا ما كنقراوش جملة إنجليزية بصوت
/// عربي (ولا العكس)، وهادشي هو اللي كان كيخلي النطق الإنجليزي يخرج بلكنة.
class TtsRouter {
  TtsRouter({TtsSpeak? speakArabic, TtsSpeak? speakEnglish, Future<void> Function()? stopAll})
      : _speakArabic = speakArabic,
        _speakEnglish = speakEnglish,
        _stopAll = stopAll;

  static final TtsRouter instance = TtsRouter();

  final TtsSpeak? _speakArabic;
  final TtsSpeak? _speakEnglish;
  final Future<void> Function()? _stopAll;

  CoachVoiceService? _coach;
  OfflineTtsService? _english;

  CoachVoiceService get _coachService => _coach ??= CoachVoiceService();
  OfflineTtsService get _englishService => _english ??= OfflineTtsService();

  /// واش النص عربي؟
  static bool isArabic(String text) => CoachVoiceService.containsArabic(text);

  /// اللغة المناسبة للنص.
  static CoachVoiceLanguage languageFor(String text) =>
      CoachVoiceService.languageForText(text);

  /// كتهيّئ محرك النطق الإنجليزي (العربي كيهيّئ راسو فـspeak).
  Future<void> init() => _englishService.init();

  /// كينطق النص بالمحرك المناسب للغتو.
  Future<bool> speak(String text, {double? rate}) async {
    if (text.trim().isEmpty) return false;
    if (isArabic(text)) {
      final speakArabic = _speakArabic;
      if (speakArabic != null) return speakArabic(text, rate: rate);
      return _coachService.speak(text);
    }
    final speakEnglish = _speakEnglish;
    if (speakEnglish != null) return speakEnglish(text, rate: rate);
    return _englishService.speak(text, rate: rate);
  }

  /// كيوقف الجوج محركات.
  Future<void> stop() async {
    final stopAll = _stopAll;
    if (stopAll != null) return stopAll();
    await _englishService.stop();
    await _coachService.stop();
  }
}
