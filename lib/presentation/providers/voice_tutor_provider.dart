import 'dart:async';
import '../../core/services/ai_tutor_service.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/services/microphone_permission_service.dart';
import '../../core/services/pronunciation_evaluation_service.dart';
import '../../core/services/speech_recognition_service.dart';
import '../../core/services/text_to_speech_service.dart';
import '../../data/repositories/voice_tutor_repository.dart';
import '../../domain/models/voice_tutor_models.dart';
import 'network_status_provider.dart';
import 'onboarding_provider.dart';
import 'session_provider.dart';
import 'tutor_provider.dart';

/// حالة المساعد الصوتي المتكاملة للعرض والتحكم
class VoiceTutorState {
  final VoiceTutorStatus status;
  final VoiceTutorSession? session;
  final String scenarioId;
  final String cefrLevel;
  final String liveTranscript;
  final String pendingTranscript;
  final String lastUserTranscript;
  final String? lastCorrection;
  final String? lastExplanationAr;
  final String lastAiReplyEn;
  final String lastAiReplyAr;
  final PronunciationFeedback? lastPronunciation;
  final MicPermissionState micPermission;
  final MicrophoneSettings settings;
  final String statusLabelAr;
  final String? noticeAr;
  final String? errorMessageAr;
  final bool isTypingMode;
  final bool speechEngineAvailable;
  final int elapsedSeconds;

  const VoiceTutorState({
    this.status = VoiceTutorStatus.idle,
    this.session,
    this.scenarioId = 'airport',
    this.cefrLevel = 'A1',
    this.liveTranscript = '',
    this.pendingTranscript = '',
    this.lastUserTranscript = '',
    this.lastCorrection,
    this.lastExplanationAr,
    this.lastAiReplyEn = '',
    this.lastAiReplyAr = '',
    this.lastPronunciation,
    this.micPermission = MicPermissionState.denied,
    this.settings = const MicrophoneSettings(),
    this.statusLabelAr = 'اضغط للحديث',
    this.noticeAr,
    this.errorMessageAr,
    this.isTypingMode = false,
    this.speechEngineAvailable = true,
    this.elapsedSeconds = 0,
  });

  VoiceTutorState copyWith({
    VoiceTutorStatus? status,
    VoiceTutorSession? session,
    String? scenarioId,
    String? cefrLevel,
    String? liveTranscript,
    String? pendingTranscript,
    String? lastUserTranscript,
    String? lastCorrection,
    String? lastExplanationAr,
    String? lastAiReplyEn,
    String? lastAiReplyAr,
    PronunciationFeedback? lastPronunciation,
    MicPermissionState? micPermission,
    MicrophoneSettings? settings,
    String? statusLabelAr,
    String? noticeAr,
    String? errorMessageAr,
    bool? isTypingMode,
    bool? speechEngineAvailable,
    int? elapsedSeconds,
    bool clearNotice = false,
    bool clearError = false,
    bool clearCorrection = false,
  }) {
    return VoiceTutorState(
      status: status ?? this.status,
      session: session ?? this.session,
      scenarioId: scenarioId ?? this.scenarioId,
      cefrLevel: cefrLevel ?? this.cefrLevel,
      liveTranscript: liveTranscript ?? this.liveTranscript,
      pendingTranscript: pendingTranscript ?? this.pendingTranscript,
      lastUserTranscript: lastUserTranscript ?? this.lastUserTranscript,
      lastCorrection:
          clearCorrection ? null : (lastCorrection ?? this.lastCorrection),
      lastExplanationAr: clearCorrection
          ? null
          : (lastExplanationAr ?? this.lastExplanationAr),
      lastAiReplyEn: lastAiReplyEn ?? this.lastAiReplyEn,
      lastAiReplyAr: lastAiReplyAr ?? this.lastAiReplyAr,
      lastPronunciation: lastPronunciation ?? this.lastPronunciation,
      micPermission: micPermission ?? this.micPermission,
      settings: settings ?? this.settings,
      statusLabelAr: statusLabelAr ?? this.statusLabelAr,
      noticeAr: clearNotice ? null : (noticeAr ?? this.noticeAr),
      errorMessageAr:
          clearError ? null : (errorMessageAr ?? this.errorMessageAr),
      isTypingMode: isTypingMode ?? this.isTypingMode,
      speechEngineAvailable:
          speechEngineAvailable ?? this.speechEngineAvailable,
      elapsedSeconds: elapsedSeconds ?? this.elapsedSeconds,
    );
  }
}

/// وحدة التحكم الكاملة بالمساعد الصوتي وتدريب النطق (منفصلة تماماً عن Widgets)
class VoiceTutorController extends StateNotifier<VoiceTutorState> {
  final Ref _ref;
  final MicrophonePermissionService _permissionService;
  final SpeechRecognitionService _sttService;
  final TextToSpeechService _ttsService;
  final VoiceTutorRepository _repository;

  Timer? _durationTimer;

  VoiceTutorController(
    this._ref, {
    MicrophonePermissionService? permissionService,
    SpeechRecognitionService? sttService,
    TextToSpeechService? ttsService,
    VoiceTutorRepository? repository,
  })  : _permissionService = permissionService ?? MicrophonePermissionService(),
        _sttService = sttService ?? SpeechRecognitionService(),
        _ttsService = ttsService ?? TextToSpeechService(),
        _repository = repository ?? VoiceTutorRepository(),
        super(const VoiceTutorState()) {
    _ttsService.setHandlers(
      onStart: () {
        if (mounted) {
          state = state.copyWith(
            status: VoiceTutorStatus.speaking,
            statusLabelAr: 'المساعد يتحدث',
          );
        }
      },
      onComplete: () {
        if (mounted && state.status == VoiceTutorStatus.speaking) {
          state = state.copyWith(
            status: VoiceTutorStatus.idle,
            statusLabelAr: 'اضغط للحديث',
          );
        }
      },
      onError: (_) {
        if (mounted) {
          state = state.copyWith(
            status: VoiceTutorStatus.idle,
            statusLabelAr: 'اضغط للحديث',
            noticeAr:
                'تعذر تشغيل النطق الصوتي على الجهاز، يمكنك قراءة الرد والضغط للإعادة.',
          );
        }
      },
    );
  }

  String _userId() =>
      _ref.read(sessionProvider).profile?.userId ?? 'user_guest_01';

  String _cefrCode() {
    final profileLvl = _ref.read(sessionProvider).profile?.currentCefrLevel;
    final onboardingLvl = _ref.read(onboardingProvider).currentLevel;
    return (profileLvl ?? onboardingLvl).code;
  }

  /// تهيئة جلسة صوتية جديدة دون طلب صلاحية الميكروفون إلا عند ضغط «ابدأ التحدث»
  Future<void> initSession({String? scenarioId}) async {
    final userId = _userId();
    final cefr = _cefrCode();
    final settings = await _repository.getMicrophoneSettings(userId);
    final micStatus = await _permissionService.checkMicrophoneStatus();
    await _ttsService.setSpeed(settings.ttsRate);
    await _ttsService.setLocale(settings.localeId);

    final chosenScenario = (scenarioId != null && scenarioId.isNotEmpty)
        ? scenarioId
        : state.scenarioId;

    final matchedScenario = availableScenarios.firstWhere(
      (s) => s.id == chosenScenario,
      orElse: () => availableScenarios.first,
    );

    final initialTurn = VoiceTutorTurn(
      id: 'vt_init_${DateTime.now().millisecondsSinceEpoch}',
      speaker: 'tutor',
      transcript: matchedScenario.initialPromptEn,
      replyAr: matchedScenario.initialPromptAr,
      timestamp: DateTime.now(),
    );

    final session = VoiceTutorSession(
      id: 'vsession_${DateTime.now().millisecondsSinceEpoch}',
      scenarioId: matchedScenario.id,
      cefrLevel: cefr,
      startedAt: DateTime.now(),
      turns: [initialTurn],
      correctionsCount: 0,
      newWordsCount: 0,
    );

    _startElapsedTimer();

    state = state.copyWith(
      status: VoiceTutorStatus.idle,
      session: session,
      scenarioId: matchedScenario.id,
      cefrLevel: cefr,
      lastAiReplyEn: matchedScenario.initialPromptEn,
      lastAiReplyAr: matchedScenario.initialPromptAr,
      micPermission: micStatus,
      settings: settings,
      statusLabelAr: 'اضغط للحديث',
      elapsedSeconds: 0,
      clearNotice: true,
      clearError: true,
      clearCorrection: true,
    );
  }

  void _startElapsedTimer() {
    _durationTimer?.cancel();
    _durationTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted &&
          state.status != VoiceTutorStatus.completed &&
          state.status != VoiceTutorStatus.paused) {
        state = state.copyWith(elapsedSeconds: state.elapsedSeconds + 1);
      }
    });
  }

  /// قبول التوضيح العربي الخاص باستخدام الميكروفون ثم طلب الصلاحية من النظام
  Future<void> acceptConsentAndStartListening() async {
    final updated = state.settings.copyWith(voiceConsentAccepted: true);
    state = state.copyWith(settings: updated);
    await _repository.saveMicrophoneSettings(
      userId: _userId(),
      settings: updated,
    );
    await startListening();
  }

  /// الضغط على زر الميكروفون: يطلب الصلاحية أثناء الاستخدام ويعالج جميع حالات الرفض
  Future<void> startListening() async {
    // مقاطعة المساعد أثناء الكلام إذا كان يتحدث الآن
    if (state.status == VoiceTutorStatus.speaking) {
      await _ttsService.stop();
    }

    state = state.copyWith(
      status: VoiceTutorStatus.requestingPermission,
      statusLabelAr: 'أطلب صلاحية الميكروفون',
      clearError: true,
      clearNotice: true,
    );

    var permission = await _permissionService.checkMicrophoneStatus();
    if (permission != MicPermissionState.granted) {
      permission = await _permissionService.requestMicrophonePermission();
    }

    if (permission != MicPermissionState.granted) {
      state = state.copyWith(
        status: VoiceTutorStatus.permissionDenied,
        micPermission: permission,
        statusLabelAr: 'اضغط للحديث',
        errorMessageAr: MicrophonePermissionService.deniedNoticeAr,
      );
      return;
    }

    state = state.copyWith(
      status: VoiceTutorStatus.listening,
      micPermission: MicPermissionState.granted,
      statusLabelAr: 'أنا أستمع إليك',
      liveTranscript: '',
      clearError: true,
    );

    final started = await _sttService.startListening(
      localeId: state.settings.localeId,
      onPartialResult: (partial) {
        if (mounted) {
          state = state.copyWith(liveTranscript: partial);
        }
      },
      onFinalResult: (finalWords) async {
        if (!mounted) return;
        final cleaned = SpeechRecognitionService.sanitizeTranscript(finalWords);
        if (cleaned.isEmpty) {
          state = state.copyWith(
            status: VoiceTutorStatus.idle,
            statusLabelAr: 'اضغط للحديث',
            noticeAr: 'لم يتم التقاط كلام واضح، اضغط للتحدث أو استخدم الكتابة.',
          );
          return;
        }

        state = state.copyWith(
          status: VoiceTutorStatus.processingSpeech,
          statusLabelAr: 'أحلل نطقك',
          liveTranscript: cleaned,
          pendingTranscript: cleaned,
        );

        if (state.settings.autoSendAfterSilence) {
          await submitTranscript(cleaned);
        } else {
          state = state.copyWith(
            status: VoiceTutorStatus.idle,
            statusLabelAr: 'اضغط للحديث',
            noticeAr: 'راجع النص المكتشف ثم اضغط إرسال، أو عدّله إذا أردت.',
          );
        }
      },
      onError: (errMsg) {
        if (!mounted) return;
        final sttAvailable = errMsg != SpeechRecognitionService.unavailableMessageAr;
        state = state.copyWith(
          status: VoiceTutorStatus.error,
          statusLabelAr: 'اضغط للحديث',
          speechEngineAvailable: sttAvailable,
          errorMessageAr: errMsg,
        );
      },
    );

    if (!started && mounted) {
      state = state.copyWith(
        status: VoiceTutorStatus.error,
        speechEngineAvailable: false,
        statusLabelAr: 'اضغط للحديث',
        errorMessageAr: SpeechRecognitionService.unavailableMessageAr,
      );
    }
  }

  /// إيقاف الاستماع يدوياً ومعالجة النص الملتقط
  Future<void> stopListening() async {
    final captured = await _sttService.stopListening();
    final cleaned = SpeechRecognitionService.sanitizeTranscript(
      captured.isNotEmpty ? captured : state.liveTranscript,
    );
    if (cleaned.isEmpty) {
      state = state.copyWith(
        status: VoiceTutorStatus.idle,
        statusLabelAr: 'اضغط للحديث',
      );
      return;
    }

    state = state.copyWith(
      status: VoiceTutorStatus.processingSpeech,
      statusLabelAr: 'أحلل نطقك',
      pendingTranscript: cleaned,
    );

    if (state.settings.autoSendAfterSilence) {
      await submitTranscript(cleaned);
    } else {
      state = state.copyWith(
        status: VoiceTutorStatus.idle,
        statusLabelAr: 'اضغط للحديث',
      );
    }
  }

  /// إرسال الجملة (من الكلام أو من الكتابة) إلى Online AI أو Offline NLP ثم تشغيل TTS
  Future<void> submitTranscript(String rawText) async {
    final cleaned = SpeechRecognitionService.sanitizeTranscript(rawText);
    if (cleaned.isEmpty) return;

    final session = state.session;
    final userTurn = VoiceTutorTurn(
      id: 'vturn_u_${DateTime.now().millisecondsSinceEpoch}',
      speaker: 'user',
      transcript: cleaned,
      timestamp: DateTime.now(),
    );

    final updatedTurns = <VoiceTutorTurn>[
      ...(session?.turns ?? const <VoiceTutorTurn>[]),
      userTurn,
    ];

    state = state.copyWith(
      status: VoiceTutorStatus.waitingForAi,
      statusLabelAr: 'أنتظر رد المساعد',
      lastUserTranscript: cleaned,
      pendingTranscript: '',
      liveTranscript: '',
      clearError: true,
      session: session?.copyWith(turns: updatedTurns),
    );

    final recentReplies = updatedTurns
        .where((t) => t.speaker == 'tutor')
        .map((t) => t.transcript)
        .toList(growable: false);

    final onlineOptIn = _ref.read(networkStatusProvider).onlineAiOptIn;
    final response = await _repository.requestTutorResponse(
      userText: cleaned,
      scenarioId: state.scenarioId,
      cefrLevel: state.cefrLevel,
      turnCount: updatedTurns.where((t) => t.speaker == 'user').length,
      onlineAiEnabled: onlineOptIn,
      recentTutorReplies: recentReplies,
      history: [
        for (final t in updatedTurns.length > 13
            ? updatedTurns.sublist(updatedTurns.length - 13, updatedTurns.length - 1)
            : updatedTurns.sublist(0, updatedTurns.isEmpty ? 0 : updatedTurns.length - 1))
          TutorHistoryTurn(
            role: t.speaker == 'user' ? 'user' : 'model',
            text: t.transcript,
          ),
      ],
    );

    // تقييم تقريبي إن كان هناك تصحيح
    final eval = response.correctedSentence != null
        ? PronunciationEvaluationService.evaluate(
            targetSentence: response.correctedSentence!,
            spokenTranscript: cleaned,
            cefrLevel: state.cefrLevel,
          )
        : null;

    final tutorTurn = VoiceTutorTurn(
      id: 'vturn_t_${DateTime.now().millisecondsSinceEpoch + 1}',
      speaker: 'tutor',
      transcript: response.replyEn,
      correctedSentence: response.correctedSentence,
      explanationAr: response.explanationAr,
      replyAr: response.replyAr,
      pronunciationScore: eval?.approximateRatio,
      timestamp: DateTime.now(),
    );

    final allTurns = <VoiceTutorTurn>[...updatedTurns, tutorTurn];
    final prevCorrections = session?.correctionsCount ?? 0;
    final newCorrections =
        response.correctedSentence != null ? prevCorrections + 1 : prevCorrections;

    final nextSession = (session ??
            VoiceTutorSession(
              id: 'vsession_${DateTime.now().millisecondsSinceEpoch}',
              scenarioId: state.scenarioId,
              cefrLevel: state.cefrLevel,
              startedAt: DateTime.now(),
              turns: allTurns,
              correctionsCount: newCorrections,
              newWordsCount: cleaned.split(' ').length,
            ))
        .copyWith(
      turns: allTurns,
      correctionsCount: newCorrections,
      newWordsCount: (session?.newWordsCount ?? 0) +
          response.suggestions.join(' ').split(' ').take(3).length,
      pronunciationScore: eval?.approximateRatio ?? session?.pronunciationScore,
      usedOnlineAi: response.isFromOnlineAi || (session?.usedOnlineAi ?? false),
    );

    await _repository.saveVoiceSession(
      userId: _userId(),
      session: nextSession,
    );

    final usedFallback = !response.isFromOnlineAi;
    state = state.copyWith(
      status: usedFallback
          ? VoiceTutorStatus.offlineFallback
          : VoiceTutorStatus.idle,
      session: nextSession,
      lastCorrection: response.correctedSentence,
      lastExplanationAr: response.explanationAr,
      lastAiReplyEn: response.replyEn,
      lastAiReplyAr: response.replyAr,
      lastPronunciation: eval ?? state.lastPronunciation,
      noticeAr: response.fallbackNoticeAr,
      statusLabelAr: 'اضغط للحديث',
    );

    if (state.settings.autoSpeakAiReplies) {
      await speakReply(response.replyEn);
    }
  }

  Future<void> speakReply(String text) async {
    if (text.trim().isEmpty) return;
    state = state.copyWith(
      status: VoiceTutorStatus.speaking,
      statusLabelAr: 'المساعد يتحدث',
    );
    final ok = await _ttsService.speak(text);
    if (!ok && mounted) {
      state = state.copyWith(
        status: VoiceTutorStatus.idle,
        statusLabelAr: 'اضغط للحديث',
        noticeAr: 'تعذر نطق الرد صوتياً؛ يمكنك قراءة الرد بالأسفل.',
      );
    }
  }

  Future<void> replayLastReply() async {
    if (state.lastAiReplyEn.isEmpty) return;
    await speakReply(state.lastAiReplyEn);
  }

  Future<void> stopSpeaking() async {
    await _ttsService.stop();
    state = state.copyWith(
      status: VoiceTutorStatus.idle,
      statusLabelAr: 'اضغط للحديث',
    );
  }

  void toggleTypingMode(bool typingMode) {
    state = state.copyWith(isTypingMode: typingMode);
  }

  void updatePendingTranscript(String value) {
    state = state.copyWith(pendingTranscript: value);
  }

  Future<bool> openMicSettings() => _permissionService.openSystemSettings();

  Future<void> updateSettings(MicrophoneSettings updated) async {
    state = state.copyWith(settings: updated);
    await _ttsService.setSpeed(updated.ttsRate);
    await _ttsService.setLocale(updated.localeId);
    await _repository.saveMicrophoneSettings(
      userId: _userId(),
      settings: updated,
    );
  }

  Future<VoiceTutorSession?> endSession() async {
    _durationTimer?.cancel();
    await _sttService.cancelListening();
    await _ttsService.stop();
    final finished = state.session?.copyWith(endedAt: DateTime.now());
    if (finished != null) {
      await _repository.saveVoiceSession(
        userId: _userId(),
        session: finished,
      );
    }
    state = state.copyWith(
      status: VoiceTutorStatus.completed,
      session: finished,
      statusLabelAr: 'تم إيقاف الجلسة',
    );
    return finished;
  }

  @override
  void dispose() {
    _durationTimer?.cancel();
    super.dispose();
  }
}

final voiceTutorRepositoryProvider = Provider<VoiceTutorRepository>((ref) {
  return VoiceTutorRepository(
    aiTutorRepository: ref.watch(aiTutorRepositoryProvider),
  );
});

final voiceTutorProvider =
    StateNotifierProvider<VoiceTutorController, VoiceTutorState>((ref) {
  return VoiceTutorController(
    ref,
    repository: ref.watch(voiceTutorRepositoryProvider),
  );
});
