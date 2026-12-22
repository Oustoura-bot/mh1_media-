import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/services/connectivity_service.dart';
import '../../core/services/microphone_permission_service.dart';
import '../../core/services/pronunciation_evaluation_service.dart';
import '../../core/services/pronunciation_scorer.dart';
import '../../core/services/speech_recognition_service.dart';
import '../../core/services/text_to_speech_service.dart';
import '../../core/theme/app_theme.dart';
import '../../domain/models/voice_tutor_models.dart';
import '../providers/onboarding_provider.dart';
import '../providers/session_provider.dart';
import '../providers/voice_tutor_provider.dart';
import '../widgets/custom_modal_dialog.dart';
import '../widgets/custom_top_bar.dart';

class _PronunciationPromptItem {
  final String phonemeKey;
  final String titleAr;
  final String cefrLevel;
  final String tipAr;
  final String sentenceEn;
  final String sentenceAr;

  const _PronunciationPromptItem({
    required this.phonemeKey,
    required this.titleAr,
    required this.cefrLevel,
    required this.tipAr,
    required this.sentenceEn,
    required this.sentenceAr,
  });
}

/// شاشة تدريب النطق العملي (Pronunciation Practice Screen)
/// تتيح الاستماع للجملة، اختيار الأصوات الصعبة على المتعلم العربي (th, r, l, v, p, b, sh, ch, ed, s, z)،
/// تسجيل النطق أو إدخاله كتابياً كبديل، وعرض مقارنة كلمة بكلمة وتقييم تدريبي تقريبي صادق.
class PronunciationPracticeScreen extends ConsumerStatefulWidget {
  const PronunciationPracticeScreen({super.key});

  @override
  ConsumerState<PronunciationPracticeScreen> createState() =>
      _PronunciationPracticeScreenState();
}

class _PronunciationPracticeScreenState
    extends ConsumerState<PronunciationPracticeScreen> {
  final MicrophonePermissionService _permissionService =
      MicrophonePermissionService();
  final SpeechRecognitionService _sttService = SpeechRecognitionService();
  final ConnectivityService _connectivityService = ConnectivityService();
  final TextToSpeechService _ttsService = TextToSpeechService();
  final TextEditingController _manualController = TextEditingController();

  String _selectedPhoneme = 'all';
  int _selectedPromptIndex = 0;
  double _ttsSpeed = 1.0;
  String _localeId = 'en-US';
  bool _isListening = false;
  bool _isSpeaking = false;
  bool _showManualFallback = false;
  String _liveTranscript = '';
  String? _statusMessageAr;
  bool _permissionDenied = false;
  PronunciationFeedback? _lastFeedback;
  PronunciationScore? _lastScore;
  DateTime? _attemptStartedAt;

  static const List<String> _phonemeFilters = [
    'all',
    'th',
    'p',
    'b',
    'v',
    'r',
    'l',
    'sh',
    'ch',
    'ed',
    's',
    'z',
  ];

  @override
  void initState() {
    super.initState();
    _ttsService.setHandlers(
      onStart: () {
        if (mounted) setState(() => _isSpeaking = true);
      },
      onComplete: () {
        if (mounted) setState(() => _isSpeaking = false);
      },
      onError: (_) {
        if (mounted) setState(() => _isSpeaking = false);
      },
    );
  }

  @override
  void dispose() {
    _manualController.dispose();
    _ttsService.stop();
    super.dispose();
  }

  List<_PronunciationPromptItem> _filteredPrompts() {
    final onboarding = ref.read(onboardingProvider);
    final cefr = ref.read(sessionProvider).profile?.currentCefrLevel.code ??
        onboarding.currentLevel.code;
    final lessons = PronunciationEvaluationService.lessonsForCefr(cefr);
    final flattened = <_PronunciationPromptItem>[];
    for (final lesson in lessons) {
      if (_selectedPhoneme != 'all' &&
          lesson.phonemeKey != _selectedPhoneme) {
        continue;
      }
      for (final s in lesson.practiceSentences) {
        flattened.add(
          _PronunciationPromptItem(
            phonemeKey: lesson.phonemeKey,
            titleAr: lesson.titleAr,
            cefrLevel: lesson.cefrLevel,
            tipAr: lesson.tipAr,
            sentenceEn: s['en'] ?? '',
            sentenceAr: s['ar'] ?? '',
          ),
        );
      }
    }
    if (flattened.isNotEmpty) return flattened;
    final firstLesson = lessons.first;
    final firstSent = firstLesson.practiceSentences.first;
    return [
      _PronunciationPromptItem(
        phonemeKey: firstLesson.phonemeKey,
        titleAr: firstLesson.titleAr,
        cefrLevel: firstLesson.cefrLevel,
        tipAr: firstLesson.tipAr,
        sentenceEn: firstSent['en'] ?? '',
        sentenceAr: firstSent['ar'] ?? '',
      ),
    ];
  }

  Future<void> _listenPrompt(String sentence) async {
    await _ttsService.setLocale(_localeId);
    await _ttsService.setSpeed(_ttsSpeed);
    await _ttsService.speak(sentence);
  }

  Future<void> _onRecordTap(_PronunciationPromptItem prompt) async {
    if (_isListening) {
      final finalText = await _sttService.stopListening();
      if (!mounted) return;
      setState(() => _isListening = false);
      await _evaluateAndSave(
        prompt,
        finalText.isNotEmpty ? finalText : _liveTranscript,
      );
      if (mounted && _sttService.usedNetworkRecogniser) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'هاد المحاولة تعرفات على الشبكة (ماشي فالجهاز)، حيت حزمة التعرف المحلي ما توفراتش.',
            ),
            duration: Duration(seconds: 4),
          ),
        );
      }
      return;
    }

    final repo = ref.read(voiceTutorRepositoryProvider);
    final userId =
        ref.read(sessionProvider).profile?.userId ?? 'user_guest_01';
    final micSettings = await repo.getMicrophoneSettings(userId);

    if (!micSettings.voiceConsentAccepted) {
      if (!mounted) return;
      showDialog(
        context: context,
        builder: (ctx) => CustomModalDialog(
          title: 'استخدام الميكروفون لتدريب النطق',
          description: MicrophonePermissionService.permissionRationaleAr,
          primaryButtonText: 'السماح وبدء التسجيل',
          secondaryButtonText: 'استخدام الكتابة',
          onPrimaryPressed: () async {
            Navigator.of(ctx).pop();
            await repo.saveMicrophoneSettings(
              userId: userId,
              settings: micSettings.copyWith(voiceConsentAccepted: true),
            );
            await _beginListening(prompt);
          },
          onSecondaryPressed: () {
            Navigator.of(ctx).pop();
            setState(() => _showManualFallback = true);
          },
        ),
      );
      return;
    }

    await _beginListening(prompt);
  }

  Future<void> _beginListening(_PronunciationPromptItem prompt) async {
    var status = await _permissionService.checkMicrophoneStatus();
    if (status != MicPermissionState.granted) {
      status = await _permissionService.requestMicrophonePermission();
    }
    if (!mounted) return;
    if (status != MicPermissionState.granted) {
      setState(() {
        _permissionDenied = true;
        _showManualFallback = true;
        _statusMessageAr = MicrophonePermissionService.deniedNoticeAr;
      });
      return;
    }

    // بلا إنترنت: نطلب التعرف على الجهاز مباشرة بدل التعرف السحابي.
    final online = await _connectivityService.hasInternetConnection();
    if (!mounted) return;

    setState(() {
      _permissionDenied = false;
      _isListening = true;
      _liveTranscript = '';
      _attemptStartedAt = DateTime.now();
      _statusMessageAr = online
          ? 'أنا أستمع لنطقك... انطق الجملة بوضوح.'
          : 'أنا أستمع لنطقك بلا إنترنت... انطق الجملة كاملة بوضوح.';
    });

    final ok = await _sttService.startListening(
      localeId: _localeId.replaceAll('-', '_'),
      preferOnDevice: !online,
      onPartialResult: (partial) {
        if (mounted) setState(() => _liveTranscript = partial);
      },
      onFinalResult: (finalText) async {
        if (!mounted) return;
        setState(() => _isListening = false);
        await _evaluateAndSave(prompt, finalText);
      },
      onError: (err) async {
        if (!mounted) return;
        setState(() {
          _isListening = false;
          _showManualFallback = true;
          _statusMessageAr = err;
        });
        // ما كنوقّفوش التدريب: بلا محرك تعرف محلي كنعطي تقييماً تقريبياً
        // مبني على مدة النطق، ومكتوب صراحة أنه بلا إنترنت.
        // إلا كان المشكل فالميكروفون، التقييم التقريبي ما عندو معنى.
        if (!_isMicrophoneIssue(err)) {
          await _evaluateOfflineAttempt(prompt);
        }
      },
    );

    if (!ok && mounted) {
      setState(() {
        _isListening = false;
        _showManualFallback = true;
        // بلا إنترنت: السبب الغالب هو ما كاينش حزمة تعرف محلية منصبة،
        // فنقولوها صراحة مع الخطوات بدل رسالة عامة.
        _statusMessageAr = online
            ? SpeechRecognitionService.unavailableMessageAr
            : SpeechRecognitionService.offlinePackMissingMessageAr;
      });
      if (!_isMicrophoneIssue(
          SpeechRecognitionService.unavailableMessageAr)) {
        await _evaluateOfflineAttempt(prompt);
      }
    }
  }

  static bool _isMicrophoneIssue(String messageAr) {
    return messageAr.contains('صلاحية') || messageAr.contains('الميكروفون');
  }

  /// تقييم تقريبي بلا إنترنت عندما يتعذر التعرف الصوتي: كيقيس مدة النطق
  /// وكيعطي نتيجة واضحة بدل رسالة «تعذر التعرف» اللي كانت كتوقف التدريب.
  Future<void> _evaluateOfflineAttempt(_PronunciationPromptItem prompt) async {
    final startedAt = _attemptStartedAt;
    if (startedAt == null) return;
    final elapsed = DateTime.now().difference(startedAt);
    if (elapsed < const Duration(milliseconds: 700)) return;

    final cefr = ref.read(sessionProvider).profile?.currentCefrLevel.code ?? 'A1';
    final feedback = PronunciationEvaluationService.evaluateOfflineAttempt(
      targetSentence: prompt.sentenceEn,
      attemptDuration: elapsed,
      cefrLevel: cefr,
      focusPhoneme: prompt.phonemeKey,
    );

    final userId = ref.read(sessionProvider).profile?.userId ?? 'user_guest_01';
    await ref.read(voiceTutorRepositoryProvider).savePronunciationAttempt(
          userId: userId,
          feedback: feedback,
        );

    if (!mounted) return;
    setState(() {
      _lastFeedback = feedback;
      _statusMessageAr = 'تقييم تقريبي بلا إنترنت — التدريب ما توقفش.';
    });
  }

  Future<void> _evaluateAndSave(
    _PronunciationPromptItem prompt,
    String spoken,
  ) async {
    final cleaned = SpeechRecognitionService.sanitizeTranscript(spoken);
    if (cleaned.isEmpty) {
      setState(() {
        _statusMessageAr = 'لم يُلتقط كلام واضح. يمكنك إعادة المحاولة أو الكتابة.';
      });
      return;
    }

    final cefr = ref.read(sessionProvider).profile?.currentCefrLevel.code ?? 'A1';
    final feedback = PronunciationEvaluationService.evaluate(
      targetSentence: prompt.sentenceEn,
      spokenTranscript: cleaned,
      cefrLevel: cefr,
      focusPhoneme: prompt.phonemeKey,
    );

    final userId =
        ref.read(sessionProvider).profile?.userId ?? 'user_guest_01';
    await ref.read(voiceTutorRepositoryProvider).savePronunciationAttempt(
          userId: userId,
          feedback: feedback,
        );

    final score = PronunciationScorer.score(
      target: prompt.sentenceEn,
      spoken: cleaned,
    );

    if (!mounted) return;
    setState(() {
      _lastFeedback = feedback;
      _lastScore = score;
      _statusMessageAr = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final prompts = _filteredPrompts();
    final safeIdx = _selectedPromptIndex.clamp(0, prompts.length - 1);
    final activePrompt = prompts[safeIdx];

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: CustomTopBar(
        onMenuPressed: () {
          if (Navigator.of(context).canPop()) {
            Navigator.of(context).pop();
          } else {
            context.go('/home');
          }
        },
        onRefreshPressed: () => setState(() => _lastFeedback = null),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(18),
          children: [
            const Text(
              'تدريب النطق • Pronunciation Practice',
              style: TextStyle(
                color: AppColors.textPrimary,
                fontSize: 18,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 4),
            const Text(
              'استمع للنطق النموذجي، ركّز على الأصوات الدقيقة، وتدرّب عملياً بمقارنة فورية.',
              style: TextStyle(color: AppColors.textSecondary, fontSize: 12),
            ),
            const SizedBox(height: 12),

            // فلاتر الأصوات المهمة للمتعلم العربي
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: _phonemeFilters.map((ph) {
                  final selected = _selectedPhoneme == ph;
                  return Padding(
                    padding: const EdgeInsets.only(left: 6),
                    child: InkWell(
                      onTap: () => setState(() {
                        _selectedPhoneme = ph;
                        _selectedPromptIndex = 0;
                        _lastFeedback = null;
                      }),
                      borderRadius: BorderRadius.circular(14),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: selected
                              ? AppColors.primary
                              : AppColors.surface,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: selected
                                ? AppColors.primary
                                : AppColors.border,
                          ),
                        ),
                        child: Text(
                          ph == 'all' ? 'الكل' : 'صوت /$ph/',
                          style: TextStyle(
                            color: selected
                                ? AppColors.background
                                : AppColors.textPrimary,
                            fontSize: 11.5,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
            const SizedBox(height: 14),

            // بطاقة الجملة المستهدفة والاستماع
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: AppColors.borderTurquoise),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: AppColors.primaryTurquoiseGlow,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          '${activePrompt.cefrLevel} • /${activePrompt.phonemeKey}/',
                          style: const TextStyle(
                            color: AppColors.primary,
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                            fontFamily: AppTheme.fontFamilyEn,
                          ),
                        ),
                      ),
                      Row(
                        children: [
                          DropdownButton<double>(
                            value: _ttsSpeed,
                            dropdownColor: AppColors.surface,
                            underline: const SizedBox(),
                            items: const [
                              DropdownMenuItem(
                                  value: 0.75,
                                  child: Text('0.75x',
                                      style: TextStyle(
                                          color: AppColors.textPrimary,
                                          fontSize: 11))),
                              DropdownMenuItem(
                                  value: 1.0,
                                  child: Text('1.0x',
                                      style: TextStyle(
                                          color: AppColors.textPrimary,
                                          fontSize: 11))),
                              DropdownMenuItem(
                                  value: 1.25,
                                  child: Text('1.25x',
                                      style: TextStyle(
                                          color: AppColors.textPrimary,
                                          fontSize: 11))),
                            ],
                            onChanged: (v) {
                              if (v != null) setState(() => _ttsSpeed = v);
                            },
                          ),
                          const SizedBox(width: 8),
                          InkWell(
                            onTap: () => setState(() {
                              _localeId =
                                  _localeId == 'en-US' ? 'en-GB' : 'en-US';
                            }),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 8, vertical: 4),
                              decoration: BoxDecoration(
                                color: AppColors.background,
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(color: AppColors.border),
                              ),
                              child: Text(
                                _localeId,
                                style: const TextStyle(
                                  color: AppColors.primary,
                                  fontSize: 11,
                                  fontWeight: FontWeight.bold,
                                  fontFamily: AppTheme.fontFamilyEn,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Directionality(
                    textDirection: TextDirection.ltr,
                    child: Text(
                      activePrompt.sentenceEn,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        fontFamily: AppTheme.fontFamilyEn,
                        height: 1.4,
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    activePrompt.sentenceAr,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: AppColors.primary,
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: AppColors.background,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      '${activePrompt.titleAr}: ${activePrompt.tipAr}',
                      style: const TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 11.5,
                        height: 1.4,
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () {
                            if (_isSpeaking) {
                              _ttsService.stop();
                              setState(() => _isSpeaking = false);
                            } else {
                              _listenPrompt(activePrompt.sentenceEn);
                            }
                          },
                          icon: Icon(
                            _isSpeaking
                                ? Icons.stop_rounded
                                : Icons.volume_up_rounded,
                            size: 18,
                          ),
                          label: Text(_isSpeaking ? 'إيقاف' : 'استمع للجملة'),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: AppColors.primary,
                            side: const BorderSide(
                                color: AppColors.borderTurquoise),
                            padding: const EdgeInsets.symmetric(vertical: 12),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: () => _onRecordTap(activePrompt),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: _isListening
                                ? AppColors.error
                                : AppColors.primary,
                            foregroundColor: _isListening
                                ? AppColors.textPrimary
                                : AppColors.background,
                            padding: const EdgeInsets.symmetric(vertical: 12),
                          ),
                          icon: Icon(
                            _isListening
                                ? Icons.stop_rounded
                                : Icons.mic_rounded,
                            size: 18,
                          ),
                          label: Text(
                            _isListening ? 'إيقاف والتحقق' : 'ابدأ التحدث',
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            if (_isListening && _liveTranscript.isNotEmpty) ...[
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: AppColors.primary),
                ),
                child: Directionality(
                  textDirection: TextDirection.ltr,
                  child: Text(
                    _liveTranscript,
                    style: const TextStyle(
                      color: AppColors.textPrimary,
                      fontFamily: AppTheme.fontFamilyEn,
                    ),
                  ),
                ),
              ),
            ],

            if (_statusMessageAr != null) ...[
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: _permissionDenied
                        ? AppColors.error
                        : AppColors.borderTurquoise,
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _statusMessageAr!,
                      style: const TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: 11.5,
                      ),
                    ),
                    if (_permissionDenied) ...[
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          OutlinedButton.icon(
                            onPressed: _permissionService.openSystemSettings,
                            icon: const Icon(Icons.settings_rounded, size: 15),
                            label: const Text('فتح الإعدادات',
                                style: TextStyle(fontSize: 11)),
                          ),
                          const SizedBox(width: 8),
                          ElevatedButton.icon(
                            onPressed: () =>
                                setState(() => _showManualFallback = true),
                            icon: const Icon(Icons.keyboard_rounded, size: 15),
                            label: const Text('استخدام الكتابة',
                                style: TextStyle(fontSize: 11)),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
            ],

            if (_showManualFallback) ...[
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: AppColors.border),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _manualController,
                        style: const TextStyle(
                          color: AppColors.textPrimary,
                          fontSize: 13,
                          fontFamily: AppTheme.fontFamilyEn,
                        ),
                        decoration: const InputDecoration(
                          hintText: 'اكتب الجملة للمقارنة النصية السريعة...',
                          hintStyle: TextStyle(
                              color: AppColors.textSecondary, fontSize: 11.5),
                          border: InputBorder.none,
                        ),
                      ),
                    ),
                    ElevatedButton(
                      onPressed: () => _evaluateAndSave(
                          activePrompt, _manualController.text),
                      child: const Text('مقارنة'),
                    ),
                  ],
                ),
              ),
            ],

            // نتيجة المقارنة والتقييم التدريبي التقريبي
            if (_lastFeedback != null) ...[
              const SizedBox(height: 14),
              _buildFeedbackCard(_lastFeedback!),
            ],

            const SizedBox(height: 14),

            // إخلاء المسؤولية الإلزامي الصادق
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AppColors.border),
              ),
              child: const Row(
                children: [
                  Icon(Icons.info_outline_rounded,
                      color: AppColors.primary, size: 18),
                  SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      PronunciationEvaluationService.honestDisclaimerAr,
                      style: TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 11,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 16),
            const Text(
              'جمل تدريبية إضافية:',
              style: TextStyle(
                color: AppColors.textPrimary,
                fontSize: 13,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            ...prompts.asMap().entries.map((entry) {
              final i = entry.key;
              final item = entry.value;
              final isSelected = i == safeIdx;
              return Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: InkWell(
                  onTap: () => setState(() {
                    _selectedPromptIndex = i;
                    _lastFeedback = null;
                  }),
                  borderRadius: BorderRadius.circular(14),
                  child: Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? AppColors.primaryTurquoiseGlow
                          : AppColors.surface,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: isSelected
                            ? AppColors.primary
                            : AppColors.border,
                      ),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          Icons.record_voice_over_rounded,
                          color: isSelected
                              ? AppColors.primary
                              : AppColors.textSecondary,
                          size: 18,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Directionality(
                                textDirection: TextDirection.ltr,
                                child: Text(
                                  item.sentenceEn,
                                  style: const TextStyle(
                                    color: AppColors.textPrimary,
                                    fontSize: 12.5,
                                    fontFamily: AppTheme.fontFamilyEn,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                item.sentenceAr,
                                style: const TextStyle(
                                  color: AppColors.textSecondary,
                                  fontSize: 11,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }),
          ],
        ),
      ),
    );
  }

  /// نتيجة بلا إنترنت: ما كاينش نص مكتشف، فكنعرضو المدة والإيقاع بوضوح
  /// مع تنبيه أن التقييم تقريبي وماشي تصحيح حروف.
  Widget _buildOfflineFeedbackCard(PronunciationFeedback fb) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.primaryTurquoiseGlow),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.wifi_off_rounded,
                  color: AppColors.primary, size: 18),
              const SizedBox(width: 8),
              const Text(
                'تقييم تقريبي بلا إنترنت',
                style: TextStyle(
                  color: AppColors.primary,
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const Spacer(),
              Text(
                '${(fb.approximateRatio * 100).round()}%',
                style: const TextStyle(
                  color: AppColors.primary,
                  fontSize: 14,
                  fontWeight: FontWeight.w800,
                  fontFamily: AppTheme.fontFamilyEn,
                ),
              ),
            ],
          ),
          if (_lastScore != null && _lastScore!.problems.isNotEmpty) ...[
            const SizedBox(height: 10),
            const Text(
              'فين غلطت:',
              style: TextStyle(
                color: AppColors.textPrimary,
                fontSize: 12,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 6),
            for (final problem in _lastScore!.problems.take(4))
              Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Text(
                  '• ${problem.targetWord}: ${problem.detailAr}',
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 11,
                    height: 1.5,
                  ),
                ),
              ),
            const SizedBox(height: 8),
          ],
          const SizedBox(height: 10),
          Text(
            fb.honestRatingAr,
            style: const TextStyle(
              color: AppColors.textPrimary,
              fontSize: 12,
              fontWeight: FontWeight.bold,
              height: 1.45,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            fb.phonemeTipAr,
            style: const TextStyle(
              color: AppColors.textSecondary,
              fontSize: 11.5,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            fb.disclaimerAr,
            style: const TextStyle(
              color: AppColors.textSecondary,
              fontSize: 11,
              height: 1.4,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFeedbackCard(PronunciationFeedback fb) {
    if (fb.isOfflineApproximation) {
      return _buildOfflineFeedbackCard(fb);
    }
    final targetWords = fb.targetSentence
        .split(RegExp(r'\s+'))
        .where((w) => w.isNotEmpty)
        .toList();
    final missingLower = fb.missingWords.map((w) => w.toLowerCase()).toSet();

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.primary),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.fact_check_rounded,
                  color: AppColors.primary, size: 18),
              const SizedBox(width: 8),
              const Text(
                'نتيجة المقارنة الصوتية التقريبية',
                style: TextStyle(
                  color: AppColors.primary,
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const Spacer(),
              Text(
                '${(fb.approximateRatio * 100).round()}%',
                style: const TextStyle(
                  color: AppColors.primary,
                  fontSize: 14,
                  fontWeight: FontWeight.w800,
                  fontFamily: AppTheme.fontFamilyEn,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Directionality(
            textDirection: TextDirection.ltr,
            child: Wrap(
              spacing: 6,
              runSpacing: 6,
              children: targetWords.map((word) {
                final clean =
                    word.toLowerCase().replaceAll(RegExp(r'[^a-z0-9]'), '');
                final isMissing = missingLower.contains(clean);
                return Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: isMissing
                        ? AppColors.error.withValues(alpha: 0.15)
                        : AppColors.primaryTurquoiseGlow,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: isMissing ? AppColors.error : AppColors.primary,
                    ),
                  ),
                  child: Text(
                    word,
                    style: TextStyle(
                      color: isMissing
                          ? AppColors.error
                          : AppColors.textPrimary,
                      fontSize: 12,
                      fontFamily: AppTheme.fontFamilyEn,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
          if (_lastScore != null && _lastScore!.problems.isNotEmpty) ...[
            const SizedBox(height: 10),
            const Text(
              'فين غلطت:',
              style: TextStyle(
                color: AppColors.textPrimary,
                fontSize: 12,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 6),
            for (final problem in _lastScore!.problems.take(4))
              Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Text(
                  '• ${problem.targetWord}: ${problem.detailAr}',
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 11,
                    height: 1.5,
                  ),
                ),
              ),
            const SizedBox(height: 8),
          ],
          const SizedBox(height: 10),
          Text(
            fb.honestRatingAr,
            style: const TextStyle(
              color: AppColors.textPrimary,
              fontSize: 12,
              fontWeight: FontWeight.bold,
              height: 1.45,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            fb.phonemeTipAr,
            style: const TextStyle(
              color: AppColors.textSecondary,
              fontSize: 11.5,
              height: 1.4,
            ),
          ),
          if (fb.missingWords.isNotEmpty) ...[
            const SizedBox(height: 6),
            Text(
              'كلمات غير واضحة أو ناقصة: ${fb.missingWords.join(', ')}',
              style: const TextStyle(
                color: AppColors.accentAmber,
                fontSize: 11,
              ),
            ),
          ],
          if (fb.extraWords.isNotEmpty) ...[
            const SizedBox(height: 4),
            Text(
              'كلمات زائدة ملتقطة: ${fb.extraWords.join(', ')}',
              style: const TextStyle(
                color: AppColors.textSecondary,
                fontSize: 11,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
