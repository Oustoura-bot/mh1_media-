import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:befahm/core/services/connectivity_service.dart';
import 'package:befahm/core/services/pronunciation_evaluation_service.dart';
import 'package:befahm/core/services/speech_recognition_service.dart';

/// تدريب النطق بلا إنترنت: ما كاينش محرك تعرف محلي ← تقييم تقريبي صريح
/// مبني على مدة النطق، ماشي رسالة «تعذر التعرف» اللي كانت كتوقف التدريب.
void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  const sentence = 'We checked the itinerary, booked rooms, and wanted rest.';

  group('offline pronunciation evaluation', () {
    test('labels the result as an offline approximation', () {
      final feedback = PronunciationEvaluationService.evaluateOfflineAttempt(
        targetSentence: sentence,
        attemptDuration: const Duration(milliseconds: 3000),
        focusPhoneme: 'ed',
      );

      expect(feedback.isOfflineApproximation, isTrue);
      expect(feedback.disclaimerAr, contains('بلا إنترنت'));
      expect(feedback.missingWords, isEmpty);
      expect(feedback.spokenTranscript, isEmpty);
      expect(feedback.approximateRatio, inInclusiveRange(0.0, 1.0));
      expect(feedback.totalTargetWords, 9);
    });

    test('asks for another attempt when almost nothing was said', () {
      final feedback = PronunciationEvaluationService.evaluateOfflineAttempt(
        targetSentence: sentence,
        attemptDuration: const Duration(milliseconds: 300),
      );

      expect(feedback.honestRatingAr, contains('لم نسمع نطقاً كافياً'));
      expect(feedback.isOfflineApproximation, isTrue);
    });

    test('says the pace was too fast', () {
      final feedback = PronunciationEvaluationService.evaluateOfflineAttempt(
        targetSentence: sentence,
        attemptDuration: const Duration(milliseconds: 900),
      );

      expect(feedback.honestRatingAr, contains('أسرع من اللازم'));
    });

    test('says the pace was too slow', () {
      final feedback = PronunciationEvaluationService.evaluateOfflineAttempt(
        targetSentence: sentence,
        attemptDuration: const Duration(seconds: 12),
      );

      expect(feedback.honestRatingAr, contains('أبطأ بكثير'));
    });

    test('accepts a natural pace and scores it highest', () {
      // 9 كلمات × 0.42 ثانية ≈ 3.8 ثانية
      final natural = PronunciationEvaluationService.evaluateOfflineAttempt(
        targetSentence: sentence,
        attemptDuration: const Duration(milliseconds: 3800),
      );
      final rushed = PronunciationEvaluationService.evaluateOfflineAttempt(
        targetSentence: sentence,
        attemptDuration: const Duration(milliseconds: 900),
      );

      expect(natural.honestRatingAr, contains('إيقاع النطق قريب'));
      expect(natural.approximateRatio, greaterThan(rushed.approximateRatio));
    });
  });

  group('speech recognition offline preference', () {
    test('asks the engine for on-device recognition when offline', () async {
      final adapter = _RecordingAdapter();
      final service = SpeechRecognitionService.withAdapter(adapter);

      await service.startListening(
        preferOnDevice: true,
        onPartialResult: (_) {},
        onFinalResult: (_) {},
        onError: (_) {},
      );

      expect(adapter.lastPreferOnDevice, isTrue);
      expect(adapter.listenCalls, 1);
    });

    test('uses the default recognizer when online', () async {
      final adapter = _RecordingAdapter();
      final service = SpeechRecognitionService.withAdapter(adapter);

      await service.startListening(
        onPartialResult: (_) {},
        onFinalResult: (_) {},
        onError: (_) {},
      );

      expect(adapter.lastPreferOnDevice, isFalse);
    });

    test('connectivity probe reports offline in airplane mode', () async {
      final offline =
          ConnectivityService.withProbe(({required timeout}) async => false);
      expect(await offline.hasInternetConnection(), isFalse);
    });
  });
}

class _RecordingAdapter implements SpeechRecognizerAdapter {
  int listenCalls = 0;
  bool lastPreferOnDevice = false;
  @override
  bool usedNetworkRecogniser = false;

  @override
  bool get isListening => false;

  @override
  Future<bool> initialize({
    SpeechErrorCallback? onError,
    SpeechStatusCallback? onStatus,
  }) async =>
      true;

  @override
  Future<void> listen({
    required String localeId,
    required Duration listenFor,
    required Duration pauseFor,
    required void Function(String words, bool isFinal) onResult,
    bool preferOnDevice = false,
  }) async {
    listenCalls += 1;
    lastPreferOnDevice = preferOnDevice;
  }

  @override
  Future<void> stop() async {}

  @override
  Future<void> cancel() async {}
}
