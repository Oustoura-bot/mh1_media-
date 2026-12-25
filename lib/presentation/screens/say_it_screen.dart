import 'dart:async';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:go_router/go_router.dart';

import '../../core/services/coach_voice_service.dart';
import '../../core/services/connectivity_service.dart';
import '../../core/services/lesson_lookup.dart';
import '../../core/services/microphone_permission_service.dart';
import '../../core/services/phrase_audio_assets.dart';
import '../../core/services/say_it_engine.dart';
import '../../core/services/speech_recognition_service.dart';
import '../../core/services/text_to_speech_service.dart';
import '../../core/theme/app_theme.dart';
import '../../data/datasources/local/content/comprehensive_curriculum_data.dart';
import '../../data/datasources/local/content/say_it_bank.dart';
import '../providers/selected_lesson_provider.dart';
import '../widgets/custom_top_bar.dart';

/// شاشة «قولها بالإنجليزية»: المتعلم كيقرا الجملة بالعربية فقط، كيقولها
/// بالإنجليزية بصوتو، والتطبيق كيسمعو وكيصحح ليه: «صحّح كلامك: قول ...».
///
/// كلشي محلي: التعرف على الصوت من الهاتف، والتقييم بـ`SayItEngine`، والصوت
/// من الملفات المرفقة ولا من محرك النطق فالجهاز. بلا إنترنت وبلا أي API.
class SayItScreen extends ConsumerStatefulWidget {
  const SayItScreen({super.key});

  @override
  ConsumerState<SayItScreen> createState() => _SayItScreenState();
}

class _SayItScreenState extends ConsumerState<SayItScreen> {
  final AudioPlayer _player = AudioPlayer();
  final TextToSpeechService _tts = TextToSpeechService();

  /// صوت المدرب: محرك خاص بيه (ماشي محرك النطق الإنجليزي) باش العربية تخدم.
  final CoachVoiceService _coach = CoachVoiceService();
  bool _coachEnabled = true;
  bool _arabicMissing = false;
  final SpeechRecognitionService _stt = SpeechRecognitionService();
  final MicrophonePermissionService _permission = MicrophonePermissionService();
  final ConnectivityService _connectivity = ConnectivityService();
  final TextEditingController _typing = TextEditingController();

  String _topic = 'all';
  int _index = 0;
  bool _listening = false;
  bool _busy = false;
  bool _revealed = false;
  bool _hintShown = false;
  bool _showTyping = false;
  String _liveTranscript = '';
  String _spoken = '';
  SayItResult? _result;
  String? _statusAr;
  int _correct = 0;
  int _attempts = 0;
  int _streak = 0;

  @override
  void initState() {
    super.initState();
    _bootstrapCoach();
  }

  /// كتحمّل سويتش «صوت المدرب»، وتهيّئ محرك النطق، وكتشوف واش كاين صوت عربي.
  Future<void> _bootstrapCoach() async {
    var enabled = true;
    try {
      final prefs = await SharedPreferences.getInstance();
      enabled = prefs.getBool(CoachVoiceService.prefsKey) ?? true;
    } catch (e) {
      debugPrint('SayIt coach prefs failed: $e');
    }
    await _coach.ensureReady();
    if (!mounted) return;
    setState(() {
      _coachEnabled = enabled;
      _arabicMissing = !_coach.arabicAvailable;
    });
    if (enabled) _announcePrompt(isNext: false);
  }

  Future<void> _setCoachEnabled(bool value) async {
    setState(() => _coachEnabled = value);
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(CoachVoiceService.prefsKey, value);
    } catch (e) {
      debugPrint('SayIt coach prefs save failed: $e');
    }
    if (!value) {
      await _coach.stop();
    } else {
      _announcePrompt(isNext: false);
    }
  }

  /// كيهدر مقاطع (كل مقطع من الملف المرفق ديالو إلا كان).
  Future<void> _speakCoachSegments(List<String> segments) async {
    if (!_coachEnabled) return;
    final ok = await _coach.speakSegments(segments);
    if (!ok) debugPrint('SayIt coach could not speak: $segments');
  }

  CoachVoiceLanguage get _coachLanguage => _coach.language;

  /// إعلان الجملة الجديدة.
  void _announcePrompt({required bool isNext}) {
    final prompt = _current();
    if (prompt == null) return;
    unawaited(_speakCoachSegments(
      CoachVoiceService.announceSegments(_coachLanguage, prompt.ar, isNext: isNext),
    ));
  }

  @override
  void dispose() {
    _typing.dispose();
    _player.dispose();
    _tts.stop();
    _coach.stop();
    if (_listening) {
      _stt.cancelListening();
    }
    super.dispose();
  }

  // --------------------------------------------------------------- البيانات

  CurriculumLessonData? _lesson() =>
      LessonLookup.findById(ref.read(selectedLessonIdProvider));

  List<SayItPrompt> _pool() {
    if (_topic == SayItBank.lessonTopicKey) {
      final lesson = _lesson();
      if (lesson != null) {
        final prompts = SayItBank.fromLesson(lesson);
        if (prompts.isNotEmpty) return prompts;
      }
    }
    return SayItBank.byTopic(_topic);
  }

  SayItPrompt? _current() {
    final pool = _pool();
    if (pool.isEmpty) return null;
    return pool[_index % pool.length];
  }

  void _resetPrompt() {
    _revealed = false;
    _hintShown = false;
    _result = null;
    _spoken = '';
    _liveTranscript = '';
    _typing.clear();
    _statusAr = null;
  }

  void _selectTopic(String topic) {
    if (_listening) {
      _stt.cancelListening();
    }
    setState(() {
      _topic = topic;
      _index = 0;
      _listening = false;
      _resetPrompt();
    });
    _announcePrompt(isNext: false);
  }

  void _next() {
    if (_listening) {
      _stt.cancelListening();
    }
    setState(() {
      _index++;
      _listening = false;
      _resetPrompt();
    });
    _announcePrompt(isNext: true);
  }

  // ------------------------------------------------------------------ الصوت

  Future<void> _playModel() async {
    final prompt = _current();
    if (prompt == null) return;
    // ما نطلقوش صوت الجملة والمدرب مازال كيهدر: كنسناوه، وإلا كنوقفوه.
    await _coach.waitUntilIdle();
    if (_coach.isSpeaking) {
      await _coach.stop();
    }
    try {
      await _tts.stop();
    } catch (_) {}
    if (mounted) {
      setState(() {
        _busy = true;
        _statusAr = 'كيتسمع الجواب...';
      });
    }
    var played = false;
    try {
      final relative = PhraseAudioAssets.assetPathFor(prompt.en);
      final assetPath = relative.startsWith('assets/')
          ? relative.substring('assets/'.length)
          : relative;
      final done = _player.onPlayerComplete.first;
      await _player.stop();
      await _player.play(AssetSource(assetPath));
      await done.timeout(const Duration(seconds: 20), onTimeout: () {});
      played = true;
    } catch (_) {
      // ما كانش ملف مرفق لهذه الجملة: كنرجعو لمحرك النطق فالجهاز.
      played = false;
    }
    if (!played) {
      try {
        await _tts.setSpeed(0.9);
        await _tts.speak(prompt.en);
      } catch (_) {}
    }
    if (!mounted) return;
    setState(() {
      _busy = false;
      _statusAr = null;
    });
  }

  // ------------------------------------------------------------------- النطق

  Future<void> _startListening() async {
    if (_busy) return;
    if (_listening) {
      await _stt.stopListening();
      if (mounted) setState(() => _listening = false);
      return;
    }
    final prompt = _current();
    if (prompt == null) return;

    var permission = await _permission.checkMicrophoneStatus();
    if (permission != MicPermissionState.granted) {
      permission = await _permission.requestMicrophonePermission();
    }
    if (!mounted) return;
    if (permission != MicPermissionState.granted) {
      setState(() {
        _statusAr = MicrophonePermissionService.deniedNoticeAr;
        _showTyping = true;
      });
      return;
    }

    await _player.stop();
    // كنسناو صوت المدرب يسالي (بلا ما نقطعوه) قبل ما يبدا الميكرو.
    await _coach.waitUntilIdle();
    await _tts.stop();
    final online = await _connectivity.hasInternetConnection();
    if (!mounted) return;

    setState(() {
      _listening = true;
      _liveTranscript = '';
      _result = null;
      _spoken = '';
      _statusAr = online
          ? 'كنسمع... قول الجملة بالإنجليزية.'
          : 'كنسمع بلا إنترنت... قول الجملة بالإنجليزية.';
    });

    final started = await _stt.startListening(
      localeId: 'en_US',
      preferOnDevice: !online,
      onPartialResult: (partial) {
        if (mounted) setState(() => _liveTranscript = partial);
      },
      onFinalResult: (finalText) {
        if (!mounted) return;
        setState(() => _listening = false);
        _evaluate(finalText);
      },
      onError: (messageAr) {
        if (!mounted) return;
        setState(() {
          _listening = false;
          _statusAr = messageAr;
          _showTyping = true;
        });
      },
    );

    if (!started && mounted) {
      setState(() {
        _listening = false;
        _showTyping = true;
        _statusAr = online
            ? SpeechRecognitionService.unavailableMessageAr
            : SpeechRecognitionService.offlinePackMissingMessageAr;
      });
    }
  }

  void _evaluate(String spoken) {
    final prompt = _current();
    if (prompt == null) return;
    final cleaned = SpeechRecognitionService.sanitizeTranscript(spoken);
    final result = SayItEngine.evaluate(targetEn: prompt.en, spokenEn: cleaned);
    setState(() {
      _spoken = cleaned;
      _result = result;
      _revealed = true;
      _statusAr = null;
      if (result.verdict != SayItVerdict.noSpeech) {
        _attempts++;
        if (result.isCorrect) {
          _correct++;
          _streak++;
        } else {
          _streak = 0;
        }
      }
    });
    // المدرب كيهدر بعد الجواب (عربي إلا كان الصوت العربي، وإلا إنجليزي).
    unawaited(_speakCoachSegments(
      CoachVoiceService.verdictSegments(
        _coachLanguage,
        result.verdict,
        correctCount: _correct,
      ),
    ));
    // الجواب الصحيح كيتسمع من بعد ما يسالي المدرب، باش ما يتلاقاوش جوج أصوات.
    if (result.verdict != SayItVerdict.correct &&
        result.verdict != SayItVerdict.noSpeech) {
      unawaited(() async {
        await _coach.waitUntilIdle();
        await _playModel();
      }());
    }
  }

  void _submitTyped() {
    final text = _typing.text.trim();
    if (text.isEmpty) {
      setState(() => _statusAr = 'كتب الجملة بالإنجليزية قبل ما تصحح.');
      return;
    }
    _evaluate(text);
  }

  void _reveal() {
    setState(() {
      _revealed = true;
      _statusAr = null;
    });
  }

  void _toggleHint() {
    setState(() => _hintShown = !_hintShown);
  }

  // -------------------------------------------------------------------- UI

  @override
  Widget build(BuildContext context) {
    final pool = _pool();
    final prompt = pool.isEmpty ? null : pool[_index % pool.length];
    final lesson = _lesson();
    final hasLessonPrompts =
        lesson != null && SayItBank.fromLesson(lesson).isNotEmpty;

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
        onRefreshPressed: () => setState(() {
          _index = 0;
          _correct = 0;
          _attempts = 0;
          _streak = 0;
          _resetPrompt();
        }),
      ),
      body: SafeArea(
        child: prompt == null
            ? const Center(
                child: Text(
                  'ما كايناش جمل فهاد المجال.',
                  style: TextStyle(color: AppColors.textSecondary, fontSize: 13),
                ),
              )
            : ListView(
                // + viewPadding.bottom: باش آخر سطر ما يدخلش تحت شريط النظام.
                padding: EdgeInsets.fromLTRB(
                  18,
                  6,
                  18,
                  26 + MediaQuery.viewPaddingOf(context).bottom,
                ),
                children: [
                  Row(
                    children: [
                      const Expanded(
                        child: Text(
                          'قولها بالإنجليزية',
                          style: TextStyle(
                            color: AppColors.textPrimary,
                            fontSize: 21,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                      // زر صوت المدرب: كيبين واش الصوت شاعل ولا مكتّم.
                      IconButton(
                        tooltip: _coachEnabled
                            ? 'سكّت صوت المدرب'
                            : 'شغّل صوت المدرب',
                        visualDensity: VisualDensity.compact,
                        icon: Icon(
                          _coachEnabled
                              ? Icons.volume_up_rounded
                              : Icons.volume_off_rounded,
                          color: _coachEnabled
                              ? AppColors.primary
                              : AppColors.textMuted,
                          size: 20,
                        ),
                        onPressed: () => _setCoachEnabled(!_coachEnabled),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'كتشوف الجملة بالعربية، كتقولها بالإنجليزية بصوتك، '
                    'والتطبيق كيسمعك وكيصحح ليك.',
                    style: TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 12,
                      height: 1.5,
                    ),
                  ),
                  if (_coachEnabled && _arabicMissing) ...[
                    const SizedBox(height: 10),
                    _buildArabicMissingBanner(),
                  ],
                  const SizedBox(height: 12),
                  _buildStats(),
                  const SizedBox(height: 12),
                  _buildTopics(hasLessonPrompts),
                  const SizedBox(height: 14),
                  _buildCoachCard(prompt),
                  if (_result != null) ...[
                    const SizedBox(height: 12),
                    _buildVerdictCard(),
                  ],
                  const SizedBox(height: 16),
                  _buildMicButton(),
                  if (_liveTranscript.isNotEmpty && _listening) ...[
                    const SizedBox(height: 10),
                    // «سمعت:» بالعربية (RTL)، والنص المسجل معزول LTR باش
                    // ما يتقلبش ترتيبو وسط السطر.
                    Text(
                      'سمعت: \u2066$_liveTranscript\u2069',
                      textDirection: TextDirection.rtl,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 12,
                      ),
                    ),
                  ],
                  if (_statusAr != null) ...[
                    const SizedBox(height: 10),
                    Text(
                      _statusAr!,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 11.5,
                        height: 1.5,
                      ),
                    ),
                  ],
                  const SizedBox(height: 14),
                  _buildActions(),
                  if (_showTyping) ...[
                    const SizedBox(height: 12),
                    _buildTypingField(),
                  ],
                  const SizedBox(height: 18),
                  const Text(
                    'كلشي كيتقصر فالهاتف: الصوت والتعرف والتقييم بلا إنترنت، '
                    'وبلا أي حساب ولا مفتاح.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: AppColors.textMuted,
                      fontSize: 10.5,
                      height: 1.5,
                    ),
                  ),
                ],
              ),
      ),
    );
  }

  /// تنبيه: ما كاينش صوت عربي فالهاتف — المدرب كيهدر بالإنجليزية، وهاد الزر
  /// كيحل إعدادات النطق ديال النظام باش يتنصّب.
  Widget _buildArabicMissingBanner() {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.info_outline_rounded,
                  color: AppColors.primary, size: 16),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'صوت العربية ماشي منصّب فالهاتف، إذن المدرب كيهدر بالإنجليزية.',
                  style: TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 11.5,
                    height: 1.5,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: TextButton.icon(
              onPressed: () async {
                final opened = await _coach.openSystemTtsSettings();
                if (!mounted) return;
                if (!opened) {
                  setState(() => _statusAr =
                      'ما قدرناش نفتحو الإعدادات. دخل بيدك: الإعدادات ثم اللغة والإدخال ثم تحويل النص إلى كلام ثم تثبيت بيانات الصوت ثم العربية.');
                }
              },
              icon: const Icon(Icons.download_rounded, size: 16),
              label: const Text('ثبّت صوت العربية'),
              style: TextButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: 6),
                visualDensity: VisualDensity.compact,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStats() {
    return Row(
      children: [
        _statPill(
          icon: Icons.check_circle_rounded,
          label: 'صحيح $_correct',
        ),
        const SizedBox(width: 8),
        _statPill(
          icon: Icons.mic_rounded,
          label: 'محاولات $_attempts',
        ),
        const SizedBox(width: 8),
        _statPill(
          icon: Icons.local_fire_department_rounded,
          label: '$_streak متتالية',
          highlight: _streak > 0,
        ),
      ],
    );
  }

  Widget _statPill({
    required IconData icon,
    required String label,
    bool highlight = false,
  }) {
    final color = highlight ? AppColors.primary : AppColors.textSecondary;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: highlight ? AppColors.borderTurquoise : AppColors.border,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: color),
          const SizedBox(width: 5),
          Text(
            label,
            style: TextStyle(
              color: color,
              fontSize: 11,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTopics(bool hasLessonPrompts) {
    final keys = <String>[
      if (hasLessonPrompts) SayItBank.lessonTopicKey,
      ...SayItBank.everydayTopics,
    ];
    return SizedBox(
      height: 36,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: keys.length,
        separatorBuilder: (context, i) => const SizedBox(width: 8),
        itemBuilder: (context, i) {
          final key = keys[i];
          final selected = key == _topic;
          return InkWell(
            borderRadius: BorderRadius.circular(12),
            onTap: () => _selectTopic(key),
            child: Container(
              alignment: Alignment.center,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              decoration: BoxDecoration(
                color: selected ? AppColors.primaryTurquoiseGlow : AppColors.surface,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: selected ? AppColors.primary : AppColors.border,
                ),
              ),
              child: Text(
                SayItBank.topicNameAr(key),
                style: TextStyle(
                  color: selected ? AppColors.primary : AppColors.textSecondary,
                  fontSize: 11.5,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildCoachCard(SayItPrompt prompt) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  color: AppColors.primaryTurquoiseGlow,
                  borderRadius: BorderRadius.circular(11),
                  border: Border.all(color: AppColors.borderTurquoise),
                ),
                child: const Icon(
                  Icons.smart_toy_rounded,
                  color: AppColors.primary,
                  size: 19,
                ),
              ),
              const SizedBox(width: 10),
              const Expanded(
                child: Text(
                  'المدرب',
                  style: TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              Text(
                '${prompt.topicNameAr} • ${prompt.level}',
                style: const TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 10.5,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Text(
            prompt.ar,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: AppColors.textPrimary,
              fontSize: 20,
              fontWeight: FontWeight.w800,
              height: 1.6,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'قولها بالإنجليزية بصوتك 👇',
            textAlign: TextAlign.center,
            style: TextStyle(color: AppColors.textSecondary, fontSize: 11.5),
          ),
          if (_hintShown && !_revealed) ...[
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: AppColors.background,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.border),
              ),
              child: Text(
                SayItEngine.maskHint(prompt.en),
                textDirection: TextDirection.ltr,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: AppColors.primary,
                  fontSize: 14,
                  letterSpacing: 1.2,
                ),
              ),
            ),
          ],
          if (_revealed) ...[
            const SizedBox(height: 14),
            const Divider(color: AppColors.border, height: 1),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: Text(
                    prompt.en,
                    textDirection: TextDirection.ltr,
                    style: const TextStyle(
                      color: AppColors.primary,
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      height: 1.4,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                _roundIconButton(
                  icon: Icons.volume_up_rounded,
                  onTap: _busy ? null : _playModel,
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildVerdictCard() {
    final result = _result!;
    final Color accent = switch (result.verdict) {
      SayItVerdict.correct => AppColors.primary,
      SayItVerdict.close => AppColors.accentAmber,
      SayItVerdict.wrong => AppColors.alert,
      SayItVerdict.noSpeech => AppColors.textSecondary,
    };
    final IconData icon = switch (result.verdict) {
      SayItVerdict.correct => Icons.check_circle_rounded,
      SayItVerdict.close => Icons.trending_up_rounded,
      SayItVerdict.wrong => Icons.error_outline_rounded,
      SayItVerdict.noSpeech => Icons.hearing_disabled_rounded,
    };

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: accent),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: accent, size: 18),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  result.headlineAr,
                  style: TextStyle(
                    color: accent,
                    fontSize: 12.5,
                    fontWeight: FontWeight.bold,
                    height: 1.5,
                  ),
                ),
              ),
              if (result.verdict != SayItVerdict.noSpeech)
                Text(
                  '${result.percent}%',
                  style: TextStyle(
                    color: accent,
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
            ],
          ),
          if (_spoken.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(
              'سمعت: \u2066$_spoken\u2069',
              textDirection: TextDirection.rtl,
              style: const TextStyle(
                color: AppColors.textSecondary,
                fontSize: 11.5,
              ),
            ),
          ],
          if (result.missingWords.isNotEmpty &&
              result.verdict != SayItVerdict.correct) ...[
            const SizedBox(height: 10),
            const Text(
              'ركّز على هاد الكلمات:',
              style: TextStyle(color: AppColors.textSecondary, fontSize: 11),
            ),
            const SizedBox(height: 6),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                for (final word in result.missingWords.take(6))
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                    decoration: BoxDecoration(
                      color: AppColors.background,
                      borderRadius: BorderRadius.circular(9),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Text(
                      word,
                      textDirection: TextDirection.ltr,
                      style: const TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: 11.5,
                      ),
                    ),
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildMicButton() {
    final Color bg;
    final IconData icon;
    if (_busy) {
      bg = AppColors.surfaceLight;
      icon = Icons.hourglass_top_rounded;
    } else if (_listening) {
      bg = AppColors.alert;
      icon = Icons.stop_rounded;
    } else {
      bg = AppColors.primary;
      icon = Icons.mic_rounded;
    }

    return Center(
      child: Column(
        children: [
          InkWell(
            borderRadius: BorderRadius.circular(44),
            onTap: _busy ? null : _startListening,
            child: Container(
              width: 84,
              height: 84,
              decoration: BoxDecoration(
                color: bg,
                shape: BoxShape.circle,
                boxShadow: _listening
                    ? [
                        BoxShadow(
                          color: AppColors.alert.withValues(alpha: 0.35),
                          blurRadius: 18,
                          spreadRadius: 4,
                        ),
                      ]
                    : null,
              ),
              child: Icon(
                icon,
                color: _busy ? AppColors.textSecondary : AppColors.background,
                size: 38,
              ),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            _listening ? 'اضغط باش تسالي الهدرة' : 'اضغط وهدر',
            style: const TextStyle(
              color: AppColors.textSecondary,
              fontSize: 11,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActions() {
    return Wrap(
      alignment: WrapAlignment.center,
      spacing: 10,
      runSpacing: 10,
      children: [
        if (!_revealed)
          OutlinedButton.icon(
            onPressed: _toggleHint,
            icon: const Icon(Icons.lightbulb_outline_rounded, size: 16),
            label: Text(_hintShown ? 'خبي التلميح' : 'تلميح'),
            style: OutlinedButton.styleFrom(
              foregroundColor: AppColors.primary,
              side: const BorderSide(color: AppColors.borderTurquoise),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
          ),
        if (!_revealed)
          OutlinedButton.icon(
            onPressed: _reveal,
            icon: const Icon(Icons.visibility_rounded, size: 16),
            label: const Text('وريني الجواب'),
            style: OutlinedButton.styleFrom(
              foregroundColor: AppColors.textPrimary,
              side: const BorderSide(color: AppColors.border),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
          ),
        OutlinedButton.icon(
          onPressed: () => setState(() => _showTyping = !_showTyping),
          icon: const Icon(Icons.keyboard_alt_rounded, size: 16),
          label: const Text('كتب بدل ما تهدر'),
          style: OutlinedButton.styleFrom(
            foregroundColor: AppColors.textSecondary,
            side: const BorderSide(color: AppColors.border),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
          ),
        ),
        if (_revealed)
          FilledButton.icon(
            onPressed: _next,
            icon: const Icon(Icons.arrow_forward_rounded, size: 16),
            label: const Text('التالي'),
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: AppColors.background,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildTypingField() {
    return Column(
      children: [
        TextField(
          controller: _typing,
          textDirection: TextDirection.ltr,
          textAlign: TextAlign.left,
          style: const TextStyle(color: AppColors.textPrimary, fontSize: 13),
          decoration: InputDecoration(
            hintText: 'Write it in English…',
            hintStyle: const TextStyle(
              color: AppColors.textMuted,
              fontSize: 12,
            ),
            filled: true,
            fillColor: AppColors.surface,
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: const BorderSide(color: AppColors.border),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: const BorderSide(color: AppColors.border),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: const BorderSide(color: AppColors.primary),
            ),
          ),
          onSubmitted: (_) => _submitTyped(),
        ),
        const SizedBox(height: 8),
        FilledButton(
          onPressed: _submitTyped,
          style: FilledButton.styleFrom(
            backgroundColor: AppColors.primary,
            foregroundColor: AppColors.background,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
          ),
          child: const Text('صحّح ليا'),
        ),
      ],
    );
  }

  Widget _roundIconButton({
    required IconData icon,
    required VoidCallback? onTap,
  }) {
    return InkWell(
      borderRadius: BorderRadius.circular(20),
      onTap: onTap,
      child: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: AppColors.primaryTurquoiseGlow,
          shape: BoxShape.circle,
          border: Border.all(color: AppColors.borderTurquoise),
        ),
        child: Icon(
          icon,
          color: onTap == null ? AppColors.textMuted : AppColors.primary,
          size: 20,
        ),
      ),
    );
  }
}
