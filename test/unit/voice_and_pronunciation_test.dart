import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../lib/core/services/ai_tutor_service.dart';
import '../../lib/core/services/connectivity_service.dart';
import '../../lib/core/services/microphone_permission_service.dart';
import '../../lib/core/services/pronunciation_evaluation_service.dart';
import '../../lib/core/services/speech_recognition_service.dart';
import '../../lib/core/services/text_to_speech_service.dart';
import '../../lib/data/repositories/voice_tutor_repository.dart';
import '../../lib/domain/models/voice_tutor_models.dart';
import '../../lib/presentation/providers/network_status_provider.dart';
import '../../lib/presentation/providers/voice_tutor_provider.dart';

class _FakeMicPermissionAdapter implements MicPermissionAdapter {
  MicPermissionState currentStatus;
  MicPermissionState requestResult;
  bool settingsOpened = false;

  _FakeMicPermissionAdapter({
    this.currentStatus = MicPermissionState.denied,
    this.requestResult = MicPermissionState.granted,
  });

  @override
  Future<MicPermissionState> checkStatus() async => currentStatus;

  @override
  Future<MicPermissionState> requestPermission() async {
    currentStatus = requestResult;
    return requestResult;
  }

  @override
  Future<bool> openSettings() async {
    settingsOpened = true;
    return true;
  }
}

class _FakeSttAdapter implements SpeechRecognizerAdapter {
  bool shouldInitialize;
  bool listening = false;
  bool lastPreferOnDevice = false;
  @override
  bool usedNetworkRecogniser = false;
  void Function(String, bool)? _onResult;
  SpeechErrorCallback? _onError;
  SpeechStatusCallback? _onStatus;

  _FakeSttAdapter({this.shouldInitialize = true});

  @override
  bool get isListening => listening;

  @override
  Future<bool> initialize({
    SpeechErrorCallback? onError,
    SpeechStatusCallback? onStatus,
  }) async {
    _onError = onError;
    _onStatus = onStatus;
    return shouldInitialize;
  }

  @override
  Future<void> listen({
    required String localeId,
    required Duration listenFor,
    required Duration pauseFor,
    required void Function(String words, bool isFinal) onResult,
    bool preferOnDevice = false,
  }) async {
    listening = true;
    lastPreferOnDevice = preferOnDevice;
    _onResult = onResult;
  }

  @override
  Future<void> stop() async {
    listening = false;
  }

  @override
  Future<void> cancel() async {
    listening = false;
  }

  void emitPartial(String text) => _onResult?.call(text, false);

  void emitFinal(String text) {
    listening = false;
    _onResult?.call(text, true);
  }

  void triggerError(String msg) {
    listening = false;
    _onError?.call(msg);
  }

  void emitStatus(String status) {
    listening = false;
    _onStatus?.call(status);
  }
}

class _FakeTtsAdapter implements TtsEngineAdapter {
  final List<String> spokenTexts = [];
  double currentRate = 1.0;
  String currentLocale = 'en_US';
  bool englishPackAvailable;
  int stopCalls = 0;

  VoidCallback? _onStart;
  VoidCallback? _onComplete;
  void Function(String)? _onError;

  _FakeTtsAdapter({this.englishPackAvailable = true});

  @override
  Future<bool> speak(String text) async {
    if (!englishPackAvailable) {
      _onError?.call('Missing voice pack');
      return false;
    }
    _onStart?.call();
    spokenTexts.add(text);
    _onComplete?.call();
    return true;
  }

  @override
  Future<void> stop() async {
    stopCalls++;
  }

  @override
  Future<void> setRate(double rate) async {
    currentRate = rate;
  }

  @override
  Future<bool> setLanguage(String localeId) async {
    currentLocale = localeId;
    return englishPackAvailable;
  }

  @override
  Future<List<Map<String, String>>> getAvailableVoices() async {
    if (!englishPackAvailable) return const [];
    return const [
      {'name': 'en-us-x-sfg', 'locale': 'en-US'},
      {'name': 'en-gb-x-rjs', 'locale': 'en-GB'},
    ];
  }

  @override
  Future<void> setVoice(String name, String locale) async {
    currentLocale = locale;
  }

  @override
  void setHandlers({
    VoidCallback? onStart,
    VoidCallback? onComplete,
    void Function(String message)? onError,
  }) {
    _onStart = onStart;
    _onComplete = onComplete;
    _onError = onError;
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('MicrophonePermissionService Tests', () {
    test('Handles grant, temporary denial, permanent denial, and open settings',
        () async {
      final grantedAdapter = _FakeMicPermissionAdapter(
        currentStatus: MicPermissionState.denied,
        requestResult: MicPermissionState.granted,
      );
      final permGranted =
          MicrophonePermissionService.withAdapter(grantedAdapter);
      expect(await permGranted.requestMicrophonePermission(),
          MicPermissionState.granted);

      final deniedAdapter = _FakeMicPermissionAdapter(
        currentStatus: MicPermissionState.denied,
        requestResult: MicPermissionState.denied,
      );
      final permDenied = MicrophonePermissionService.withAdapter(deniedAdapter);
      expect(await permDenied.requestMicrophonePermission(),
          MicPermissionState.denied);

      final permanentAdapter = _FakeMicPermissionAdapter(
        currentStatus: MicPermissionState.permanentlyDenied,
        requestResult: MicPermissionState.permanentlyDenied,
      );
      final permPermanent =
          MicrophonePermissionService.withAdapter(permanentAdapter);
      expect(
        await permPermanent.requestMicrophonePermission(),
        MicPermissionState.permanentlyDenied,
      );
      expect(await permPermanent.openSystemSettings(), isTrue);
      expect(permanentAdapter.settingsOpened, isTrue);
    });
  });

  group('SpeechRecognitionService Tests', () {
    test(
        'Captures live partial results, final result on silence/stop, and sanitizes text',
        () async {
      final sttAdapter = _FakeSttAdapter();
      final sttService = SpeechRecognitionService.withAdapter(sttAdapter);

      String partialCaptured = '';
      String finalCaptured = '';

      final started = await sttService.startListening(
        localeId: 'en_US',
        onPartialResult: (p) => partialCaptured = p,
        onFinalResult: (f) => finalCaptured = f,
        onError: (_) {},
      );
      expect(started, isTrue);
      expect(sttService.isListening, isTrue);

      sttAdapter.emitPartial('  hello   from  ');
      expect(partialCaptured, 'hello from');

      sttAdapter.emitFinal('  Hello   from   the airport!  ');
      expect(finalCaptured, 'Hello from the airport!');
      expect(sttService.lastTranscript, 'Hello from the airport!');

      final stoppedText = await sttService.stopListening();
      expect(stoppedText, 'Hello from the airport!');
      expect(sttService.isListening, isFalse);
    });

    test(
        'Delivers last transcript as final when engine reports done without finalResult',
        () async {
      final sttAdapter = _FakeSttAdapter();
      final sttService = SpeechRecognitionService.withAdapter(sttAdapter);

      final finals = <String>[];

      final started = await sttService.startListening(
        localeId: 'en_US',
        onPartialResult: (_) {},
        onFinalResult: finals.add,
        onError: (_) {},
      );
      expect(started, isTrue);

      sttAdapter.emitPartial('I want to practice');
      // يحاكي أجهزة أندرويد التي توقف الاستماع دون إرسال نتيجة نهائية
      sttAdapter.emitStatus('done');

      expect(finals, ['I want to practice']);
      expect(sttService.isListening, isFalse);

      // لا تسليم مزدوج إذا وصلت نتيجة نهائية بعد ذلك
      sttAdapter.emitFinal('I want to practice');
      expect(finals.length, 1);
    });

    test('Handles STT unavailable or initialization failure gracefully without crashing',
        () async {
      final failAdapter = _FakeSttAdapter(shouldInitialize: false);
      final sttService = SpeechRecognitionService.withAdapter(failAdapter);

      String? errorMessage;
      final started = await sttService.startListening(
        onPartialResult: (_) {},
        onFinalResult: (_) {},
        onError: (e) => errorMessage = e,
      );
      expect(started, isFalse);
      expect(errorMessage, SpeechRecognitionService.unavailableMessageAr);
    });
  });

  group('TextToSpeechService Tests', () {
    test(
        'Supports speak, replayLast, stop, speed 0.75/1.0/1.25, and en-US/en-GB switching',
        () async {
      final adapter = _FakeTtsAdapter();
      final tts = TextToSpeechService.withAdapter(adapter);

      await tts.setSpeed(0.75);
      expect(adapter.currentRate, 0.75);
      await tts.setSpeed(1.25);
      expect(adapter.currentRate, 1.25);

      await tts.setLocale('en-GB');
      expect(adapter.currentLocale, 'en_GB');
      await tts.setLocale('en-US');
      expect(adapter.currentLocale, 'en_US');

      expect(await tts.speak('Good morning!'), isTrue);
      expect(await tts.replayLast(), isTrue);
      expect(adapter.spokenTexts, ['Good morning!', 'Good morning!']);

      await tts.stop();
      expect(adapter.stopCalls, 1);
      final voices = await tts.getVoices();
      expect(voices.length, 2);
    });

    test('Handles missing voice pack cleanly without throwing', () async {
      final adapter = _FakeTtsAdapter(englishPackAvailable: false);
      final tts = TextToSpeechService.withAdapter(adapter);

      expect(await tts.getVoices(), isEmpty);
      expect(await tts.speak('Testing audio'), isFalse);
    });
  });

  group('PronunciationEvaluationService Tests', () {
    test('Detects missing words, extra words, ratio, and preserves honest disclaimer',
        () {
      final fb = PronunciationEvaluationService.evaluate(
        targetSentence: 'Could I have a window seat please',
        spokenTranscript: 'Could I have a seat today',
        cefrLevel: 'A2',
        focusPhoneme: 's',
      );

      expect(fb.matchedWordsCount, 5);
      expect(fb.missingWords, containsAll(['window', 'please']));
      expect(fb.extraWords, contains('today'));
      expect(fb.approximateRatio, closeTo(5 / 7, 0.01));
      expect(fb.disclaimerAr, PronunciationEvaluationService.honestDisclaimerAr);
      expect(fb.honestRatingAr, isNotEmpty);
      expect(fb.phonemeTipAr, isNotEmpty);

      final lessonsB1 = PronunciationEvaluationService.lessonsForCefr('B1');
      expect(lessonsB1, isNotEmpty);
      expect(lessonsB1.first.cefrLevel, 'B1');
    });
  });

  group('VoiceTutorController End-to-End Flow Tests', () {
    test(
        'Full voice loop: consent -> mic -> STT -> Offline fallback -> TTS -> session save & summary',
        () async {
      final permAdapter = _FakeMicPermissionAdapter(
        currentStatus: MicPermissionState.denied,
        requestResult: MicPermissionState.granted,
      );
      final sttAdapter = _FakeSttAdapter();
      final ttsAdapter = _FakeTtsAdapter();

      final aiRepo = AiTutorRepository(
        connectivityService: ConnectivityService.withProbe(
          ({required timeout}) async => false,
        ),
      );
      final voiceRepo = VoiceTutorRepository(aiTutorRepository: aiRepo);

      final container = ProviderContainer(
        overrides: [
          networkStatusProvider.overrideWith(
            (ref) => NetworkStatusNotifier(
              connectivityService: ConnectivityService.withProbe(
                ({required timeout}) async => false,
              ),
              autoCheck: false,
            ),
          ),
          voiceTutorRepositoryProvider.overrideWithValue(voiceRepo),
        ],
      );
      addTearDown(container.dispose);

      late VoiceTutorController controller;
      final testProvider =
          StateNotifierProvider<VoiceTutorController, VoiceTutorState>((ref) {
        controller = VoiceTutorController(
          ref,
          permissionService:
              MicrophonePermissionService.withAdapter(permAdapter),
          sttService: SpeechRecognitionService.withAdapter(sttAdapter),
          ttsService: TextToSpeechService.withAdapter(ttsAdapter),
          repository: voiceRepo,
        );
        return controller;
      });

      container.read(testProvider);
      await controller.initSession(scenarioId: 'airport');
      await controller.updateSettings(
        const MicrophoneSettings(autoSendAfterSilence: true),
      );
      await controller.acceptConsentAndStartListening();

      expect(container.read(testProvider).status, VoiceTutorStatus.listening);
      expect(container.read(testProvider).micPermission,
          MicPermissionState.granted);

      sttAdapter.emitPartial('He go');
      expect(container.read(testProvider).liveTranscript, 'He go');

      sttAdapter.emitFinal('He go to airport');
      await Future<void>.delayed(const Duration(milliseconds: 50));

      final afterReply = container.read(testProvider);
      expect(afterReply.lastUserTranscript, 'He go to airport');
      expect(afterReply.lastCorrection, 'He goes to airport');
      expect(afterReply.lastAiReplyEn, isNotEmpty);
      expect(ttsAdapter.spokenTexts, isNotEmpty);

      final finished = await controller.endSession();
      expect(finished, isNotNull);
      expect(finished!.endedAt, isNotNull);
      expect(finished.correctionsCount, 1);

      final stored = await voiceRepo.getVoiceSessions('user_guest_01');
      expect(stored.length, 1);
    });

    test(
        'Falls back smoothly to permissionDenied & typing mode without crash when mic rejected',
        () async {
      final permAdapter = _FakeMicPermissionAdapter(
        currentStatus: MicPermissionState.denied,
        requestResult: MicPermissionState.permanentlyDenied,
      );
      final sttAdapter = _FakeSttAdapter();
      final ttsAdapter = _FakeTtsAdapter();
      final aiRepo = AiTutorRepository(
        connectivityService: ConnectivityService.withProbe(
          ({required timeout}) async => false,
        ),
      );
      final voiceRepo = VoiceTutorRepository(aiTutorRepository: aiRepo);

      final container = ProviderContainer(
        overrides: [
          networkStatusProvider.overrideWith(
            (ref) => NetworkStatusNotifier(
              connectivityService: ConnectivityService.withProbe(
                ({required timeout}) async => false,
              ),
              autoCheck: false,
            ),
          ),
        ],
      );
      addTearDown(container.dispose);

      late VoiceTutorController controller;
      final testProvider =
          StateNotifierProvider<VoiceTutorController, VoiceTutorState>((ref) {
        controller = VoiceTutorController(
          ref,
          permissionService:
              MicrophonePermissionService.withAdapter(permAdapter),
          sttService: SpeechRecognitionService.withAdapter(sttAdapter),
          ttsService: TextToSpeechService.withAdapter(ttsAdapter),
          repository: voiceRepo,
        );
        return controller;
      });

      container.read(testProvider);
      await controller.initSession(scenarioId: 'hotel');
      await controller.startListening();

      final deniedState = container.read(testProvider);
      expect(deniedState.status, VoiceTutorStatus.permissionDenied);
      expect(deniedState.errorMessageAr,
          MicrophonePermissionService.deniedNoticeAr);

      controller.toggleTypingMode(true);
      await controller.submitTranscript('I have a booking');
      expect(container.read(testProvider).isTypingMode, isTrue);
      expect(container.read(testProvider).lastAiReplyEn, isNotEmpty);
    });
  });
}
