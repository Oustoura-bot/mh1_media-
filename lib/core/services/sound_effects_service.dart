import 'dart:io';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// مؤثرات صوتية قصيرة داخل التطبيق (صحيحة / غالطة / سالا / ضغطة).
///
/// - كلها مولّدة بـsynthesis (sine + envelope) فهاد المستودع، بلا ترخيص خارجي.
/// - كلها أقل من 0.4 ثانية وهادية (volume منخفض فـالملف نفسو).
/// - كتحترم وضع الصامت/الاهتزاز ديال النظام: `AVAudioSessionCategory.ambient` + `mixWithOthers` و
///   `AndroidUsageType.assistanceSonification` بلا أخذ focus، إذن ما كتقطعش
///   TTS ولا تشغيل الكلمات.
/// - عندها toggle محفوظ فالتخزين (`ej60_sound_effects`، ON افتراضياً).
class SoundEffectsService {
  SoundEffectsService({AudioPlayer? player}) : _player = player;

  static const String prefsKey = 'ej60_sound_effects';

  static const String correctAsset = 'assets/sounds/correct.wav';
  static const String wrongAsset = 'assets/sounds/wrong.wav';
  static const String completeAsset = 'assets/sounds/complete.wav';
  static const String tapAsset = 'assets/sounds/tap.wav';

  static const List<String> allAssets = [
    correctAsset,
    wrongAsset,
    completeAsset,
    tapAsset,
  ];

  AudioPlayer? _player;
  bool _configured = false;
  bool _lastEnabled = true;

  /// فالاختبارات ما كنلمسوش البلوجين: AudioPlayer كيطلق قناة ماشي موجودة.
  static bool get _isFlutterTest => Platform.environment['FLUTTER_TEST'] == 'true';

  static SoundEffectsService? _instance;
  static SoundEffectsService get instance => _instance ??= SoundEffectsService();

  /// واش المؤثرات مفعّلة؟ (ON افتراضياً)
  Future<bool> enabled() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return prefs.getBool(prefsKey) ?? true;
    } catch (_) {
      return true;
    }
  }

  Future<void> setEnabled(bool value) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(prefsKey, value);
    } catch (_) {}
    _lastEnabled = value;
  }

  Future<void> _configure() async {
    if (_configured || _isFlutterTest) return;
    _configured = true;
    try {
      await _player!.setAudioContext(
        AudioContext(
          android: const AudioContextAndroid(
            isSpeakerphoneOn: false,
            stayAwake: false,
            contentType: AndroidContentType.sonification,
            usageType: AndroidUsageType.assistanceSonification,
            audioFocus: AndroidAudioFocus.none,
          ),
          // ambient: كيحترم الصامت وكيخلط مع صوت آخر بلا ما يقطع TTS.
          iOS: AudioContextIOS(category: AVAudioSessionCategory.ambient),
        ),
      );
      await _player!.setReleaseMode(ReleaseMode.stop);
      await _player!.setPlayerMode(PlayerMode.lowLatency);
    } catch (error) {
      debugPrint('SoundEffectsService configure error: $error');
    }
  }

  Future<void> play(String assetPath) async {
    final isEnabled = await enabled();
    _lastEnabled = isEnabled;
    if (!isEnabled || _isFlutterTest) return;
    _player ??= AudioPlayer();
    await _configure();
    try {
      await _player!.stop();
      await _player!.play(
        AssetSource(assetPath.replaceFirst('assets/', '')),
        volume: 0.7,
      );
    } catch (error) {
      debugPrint('SoundEffectsService play error: $error');
    }
  }

  /// كتستعمل فالتستات: واش آخر قراءة للـtoggle كانت مفعّلة.
  bool get lastKnownEnabled => _lastEnabled;

  Future<void> correct() => play(correctAsset);
  Future<void> wrong() => play(wrongAsset);
  Future<void> complete() => play(completeAsset);
  Future<void> tap() => play(tapAsset);

  Future<void> dispose() async {
    try {
      await _player?.dispose();
    } catch (_) {}
  }
}
