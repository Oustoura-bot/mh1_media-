import 'dart:async';

import 'package:befahm/core/services/coach_voice_service.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:flutter_test/flutter_test.dart';

/// محرك نطق وهمي: كيسجل كل نداء لـ`speak` باش نتأكدو أن TTS ما كيتعيّطش
/// عليه إلا ما كانش ملف صوت مرفق.
class _FakeTts extends FlutterTts {
  int speakCalls = 0;
  int stopCalls = 0;
  final List<String> spoken = [];

  @override
  Future<dynamic> speak(String text, {bool focus = false}) async {
    speakCalls++;
    spoken.add(text);
    return 1;
  }

  @override
  Future<dynamic> stop() async {
    stopCalls++;
    return 1;
  }

  @override
  Future<dynamic> setLanguage(String language) async => 1;

  @override
  Future<dynamic> setSpeechRate(double rate) async => 1;

  @override
  Future<dynamic> setVolume(double volume) async => 1;

  @override
  Future<dynamic> setPitch(double pitch) async => 1;

  @override
  Future<dynamic> setEngine(String engine) async => 1;

  @override
  Future<dynamic> isLanguageAvailable(String language) async => 0;

  @override
  Future<dynamic> get getVoices async => <Map<String, String>>[];

  @override
  void setCompletionHandler(VoidCallback callback) {}

  @override
  void setCancelHandler(VoidCallback callback) {}

  @override
  void setErrorHandler(void Function(String message) callback) {}
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('نص عندو ملف صوت مرفق: TTS ما كيتعيّطش عليه حتى مرة', () async {
    final tts = _FakeTts();
    final coach = CoachVoiceService(
      tts: tts,
      bundledAudio: (text) async => true,
    );

    final ok = await coach.speak('الآن.');

    expect(ok, isTrue);
    expect(tts.speakCalls, 0, reason: 'خاص الصوت المرفق يكفي بلا TTS');
  });

  test('جملة عربية بلا ملف: كيرجع لـTTS مرة وحدة', () async {
    final tts = _FakeTts();
    final coach = CoachVoiceService(
      tts: tts,
      bundledAudio: (text) async => false,
    );

    final ok = await coach.speak('جملة ما عندهاش ملف');

    expect(ok, isTrue);
    expect(tts.speakCalls, 1);
  });

  test('مقاطع: كل مقطع عندو ملف → ولا مرة TTS', () async {
    final tts = _FakeTts();
    final coach = CoachVoiceService(
      tts: tts,
      bundledAudio: (text) async => true,
    );

    final ok = await coach.speakSegments(['الآن.', 'أنا جوعان']);

    expect(ok, isTrue);
    expect(tts.speakCalls, 0);
  });

  test('مقطع واحد بلا ملف → TTS غير على هاد المقطع', () async {
    final tts = _FakeTts();
    final coach = CoachVoiceService(
      tts: tts,
      bundledAudio: (text) async => text != 'مقطع بلا ملف',
    );

    await coach.speakSegments(['الآن.', 'مقطع بلا ملف', 'رائع!']);

    expect(tts.speakCalls, 1);
    expect(tts.spoken, ['مقطع بلا ملف']);
  });

  test('waitUntilIdle كتنتسى الصوت المرفق فعلاً', () async {
    final gate = Completer<void>();
    var finished = false;
    final coach = CoachVoiceService(
      tts: _FakeTts(),
      bundledAudio: (text) async {
        await gate.future;
        finished = true;
        return true;
      },
    );

    final speaking = coach.speakSegments(['الآن.', 'أنا جوعان']);
    await Future<void>.delayed(Duration.zero);
    expect(coach.isSpeaking, isTrue);

    final waiter = coach.waitUntilIdle();
    await Future<void>.delayed(const Duration(milliseconds: 20));
    expect(finished, isFalse, reason: 'ما زال ما سالاش الصوت');

    gate.complete();
    await waiter;
    await speaking;

    expect(finished, isTrue);
    expect(coach.isSpeaking, isFalse);
  });

  test('waitUntilIdle كتسالي حتى إلا ما كان حتى صوت', () async {
    final coach = CoachVoiceService(tts: _FakeTts(), bundledAudio: (t) async => true);
    await coach.waitUntilIdle();
    expect(coach.isSpeaking, isFalse);
  });
}
