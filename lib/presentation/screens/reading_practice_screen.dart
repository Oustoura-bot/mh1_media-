import 'dart:async';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/services/microphone_permission_service.dart';
import '../../core/services/offline_tts_service.dart';
import '../../core/services/reading_alignment_engine.dart';
import '../../core/services/reading_speech_engine.dart';
import '../../core/theme/app_theme.dart';
import '../../data/datasources/local/content/stories_data.dart';
import '../../domain/models/story_models.dart';
import '../widgets/custom_top_bar.dart';

/// تدريب القراءة بصوت عال: تسجيل جملة بجملة، تحويل الكلام لنص داخل الهاتف
/// (offline)، ومحاذاة الكلمة بالكلمة مع نص القصة باش كل كلمة تتلون:
/// خضراء = صحيحة، برتقالية منقطة = مشكوك فيها (ما كتتحسبش)،
/// حمراء = غالطة ولا ناقصة (كتتحسب).
class ReadingPracticeScreen extends StatefulWidget {
  const ReadingPracticeScreen({
    super.key,
    required this.storyId,
    this.speechEngine,
    this.ensureMicPermission,
  });

  final String storyId;

  /// محرك الصوت: كيتبدل ف الاختبارات بمحرك وهمي.
  final ReadingSpeechEngine? speechEngine;

  /// طلب صلاحية الميكروفون: كيتبدل ف الاختبارات.
  final Future<bool> Function()? ensureMicPermission;

  @override
  State<ReadingPracticeScreen> createState() => _ReadingPracticeScreenState();
}

class _ReadingPracticeScreenState extends State<ReadingPracticeScreen> {
  static const Color _correctColor = Color(0xFF2ED47A);
  static const Color _wrongBackground = Color(0x2EFF3B3B);
  static const Color _correctBackground = Color(0x1F2ED47A);

  late final ReadingSpeechEngine _speech = widget.speechEngine ?? SpeechToTextReadingEngine();
  final MicrophonePermissionService _permissions = MicrophonePermissionService();
  final OfflineTtsService _tts = OfflineTtsService();

  Story? _story;
  int _index = 0;
  final Map<int, SentenceReadingResult> _results = <int, SentenceReadingResult>{};
  bool _recording = false;
  Timer? _ticker;
  Duration _elapsed = Duration.zero;
  List<double> _levels = <double>[];
  String _partial = '';
  String? _messageAr;
  bool _starting = false;

  /// آخر نص سمعه المحرك (نهائي ولا مؤقت) — كنستعملوه ملي كنوقف التسجيل.
  String _lastTranscript = '';
  double _lastConfidence = -1;

  /// ما سمعناش كلام واضح فهاد المحاولة: ما كنسجلوش نتيجة، كنقولو «عاود».
  bool _heardNothing = false;

  /// واش قلنا للمستخدم بلي التعرف دار على الشبكة فهاد الجلسة؟
  bool _onlineNoticeShown = false;

  /// خطأ حقيقي من محرك التعرف (ماشي جواب غالط): ما كنحسبوهش غلطات.
  String? _speechErrorAr;

  @override
  void initState() {
    super.initState();
    _story = StoriesData.findById(widget.storyId);
  }

  @override
  void dispose() {
    _ticker?.cancel();
    _speech.cancel();
    _tts.stop();
    super.dispose();
  }

  List<StorySentence> get _sentences => _story?.sentences ?? const <StorySentence>[];

  bool get _finished => _index >= _sentences.length;

  StorySentence? get _currentSentence => _finished ? null : _sentences[_index];

  SentenceReadingResult? get _currentResult => _results[_index];

  int get _totalErrors =>
      _results.values.fold(0, (sum, result) => sum + result.wrongCount);

  int get _totalUncertain =>
      _results.values.fold(0, (sum, result) => sum + result.uncertainCount);

  int get _overallPercent {
    if (_results.isEmpty) return 0;
    var correct = 0;
    var counted = 0;
    for (final result in _results.values) {
      correct += result.correctCount;
      counted += result.countedCount;
    }
    if (counted == 0) return 100;
    return ((correct * 100) / counted).round().clamp(0, 100).toInt();
  }

  Future<bool> _ensurePermission() async {
    final injected = widget.ensureMicPermission;
    if (injected != null) return injected();
    var status = await _permissions.checkMicrophoneStatus();
    if (status != MicPermissionState.granted) {
      status = await _permissions.requestMicrophonePermission();
    }
    return status == MicPermissionState.granted;
  }

  void _startTicker() {
    _ticker?.cancel();
    _ticker = Timer.periodic(const Duration(milliseconds: 200), (_) {
      if (!mounted) return;
      setState(() => _elapsed += const Duration(milliseconds: 200));
    });
  }

  void _stopTicker() {
    _ticker?.cancel();
    _ticker = null;
  }

  Future<void> _toggleRecording() async {
    if (_recording) {
      await _speech.stop();
      final transcript = _lastTranscript.isNotEmpty ? _lastTranscript : _partial;
      _finishSentence(transcript, confidence: _lastConfidence);
      return;
    }
    if (_starting) return;
    setState(() {
      _starting = true;
      _messageAr = null;
      _speechErrorAr = null;
      _heardNothing = false;
    });

    final allowed = await _ensurePermission();
    if (!mounted) return;
    if (!allowed) {
      setState(() {
        _starting = false;
        _messageAr = SpeechToTextReadingEngine.micPermissionMessageAr;
      });
      return;
    }

    final ready = await _speech.initialize(onError: (message) {
      if (!mounted) return;
      // خطأ من المحرك (ما كاينش تعرف، ما سمعناش...) = ما كايناش نتيجة،
      // ماشي كل الكلمات غالطة.
      _stopTicker();
      setState(() {
        _recording = false;
        _starting = false;
        _speechErrorAr = message;
        _heardNothing = true;
        _partial = '';
      });
    });
    if (!mounted) return;
    if (!ready) {
      setState(() {
        _starting = false;
        _messageAr = SpeechToTextReadingEngine.unavailableMessageAr;
      });
      return;
    }

    setState(() {
      _starting = false;
      _recording = true;
      _elapsed = Duration.zero;
      _levels = <double>[];
      _partial = '';
      _lastTranscript = '';
      _lastConfidence = -1;
      _heardNothing = false;
      _speechErrorAr = null;
      _results.remove(_index);
    });
    _startTicker();

    final started = await _speech.start(
      onLevel: (level) {
        if (!mounted) return;
        setState(() {
          final next = List<double>.from(_levels)..add(level);
          if (next.length > 28) next.removeRange(0, next.length - 28);
          _levels = next;
        });
      },
      onResult: _onTranscript,
    );

    if (!mounted) return;
    if (!started) {
      _stopTicker();
      setState(() {
        _recording = false;
        _messageAr = SpeechToTextReadingEngine.unavailableMessageAr;
      });
    }
  }

  void _onTranscript(String text, bool isFinal, double confidence) {
    if (!mounted) return;
    final cleaned = text.trim();
    if (cleaned.isEmpty) {
      // بعض الأجهزة كتسالي بالنتيجة النهائية خاوية حتى ملي كانت عندها
      // نتائج مؤقتة فيها الكلام كامل. فهاد الحالة كنحسبو آخر نص مؤقت
      // اللي سمعناه، ماشي نص خاوي — وإلا كنخسرو قراءة صحيحة.
      if (isFinal) {
        _finishSentence(
          _lastTranscript,
          confidence: _lastConfidence >= 0 ? _lastConfidence : confidence,
        );
      }
      return;
    }
    _lastTranscript = cleaned;
    _lastConfidence = confidence;
    if (!isFinal) {
      setState(() => _partial = cleaned);
      return;
    }
    _finishSentence(cleaned, confidence: confidence);
  }

  void _finishSentence(String transcript, {double confidence = -1}) {
    final sentence = _currentSentence;
    _stopTicker();
    if (!mounted || sentence == null) return;

    // إلا وصلنا نص خاوي ولكن سمعنا شي حاجة قبيل، كنحسبو اللي سمعناه.
    final spoken = transcript.trim().isEmpty ? _lastTranscript.trim() : transcript;

    // خطأ من المحرك (تعرف ماشي متوفر، ما سمعناش، ولا صلاحية): ما كايناش نتيجة.
    final error = _speechErrorAr;
    if (error != null) {
      setState(() {
        _recording = false;
        _partial = '';
        _heardNothing = true;
      });
      return;
    }

    final result = ReadingAlignmentEngine.align(
      sentence: sentence.en,
      transcript: spoken,
      confidence: confidence,
    );

    // ما سمعناش حتى كلام، ولا النص المسموع ما عندو شي حاجة مشتركة مع الجملة:
    // ما كنحسبوش نتيجة، وما كنكتبوش فالسجل — كنقولو للمتعلم يعاود.
    if (result.heardNothing) {
      setState(() {
        _recording = false;
        _partial = '';
        _heardNothing = true;
        _messageAr = null;
      });
      return;
    }

    setState(() {
      _recording = false;
      _partial = '';
      _heardNothing = false;
      _results[_index] = result;
    });
    _noteIfRecognisedOnline();
  }

  /// إلا دار التعرف على الشبكة (حزمة الجهاز ما توفراتش و«بلا اتصال» مطفي)،
  /// كنقولوها للمستخدم فالحين — ماشي نسكتو عليها.
  void _noteIfRecognisedOnline() {
    if (_onlineNoticeShown || !_speech.usedNetworkRecogniser) return;
    _onlineNoticeShown = true;
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text(
          'هاد المحاولة تعرفات على الشبكة (ماشي فالجهاز)، حيت حزمة التعرف المحلي ما توفراتش.',
        ),
        backgroundColor: AppColors.surface,
        duration: Duration(seconds: 4),
      ),
    );
  }

  Future<void> _openManualEntry() async {
    final sentence = _currentSentence;
    if (sentence == null) return;
    final controller = TextEditingController();
    final text = await showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: AppColors.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text(
          'كتب اللي قريت',
          style: TextStyle(color: AppColors.textPrimary, fontSize: 16, fontWeight: FontWeight.bold),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              sentence.en,
              textDirection: TextDirection.ltr,
              style: const TextStyle(color: AppColors.textSecondary, fontSize: 12.5),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: controller,
              autofocus: true,
              textDirection: TextDirection.ltr,
              style: const TextStyle(color: AppColors.textPrimary, fontSize: 14),
              decoration: InputDecoration(
                hintText: 'اكتب الجملة كيف قرأتها',
                hintStyle: const TextStyle(color: AppColors.textSecondary, fontSize: 12),
                filled: true,
                fillColor: AppColors.background,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: const BorderSide(color: AppColors.border),
                ),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('إلغاء', style: TextStyle(color: AppColors.textSecondary)),
          ),
          ElevatedButton(
            onPressed: () => Navigator.of(dialogContext).pop(controller.text),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: AppColors.background,
            ),
            child: const Text('قيّم'),
          ),
        ],
      ),
    );
    controller.dispose();
    if (text == null || text.trim().isEmpty) return;
    _finishSentence(text.trim(), confidence: -1);
  }

  Future<void> _speak(String text) async {
    await _tts.init();
    await _tts.speak(text);
  }

  void _nextSentence() {
    setState(() {
      _index++;
      _elapsed = Duration.zero;
      _levels = <double>[];
      _partial = '';
      _messageAr = null;
      _speechErrorAr = null;
      _heardNothing = false;
      _lastTranscript = '';
      _lastConfidence = -1;
    });
  }

  void _restart() {
    setState(() {
      _index = 0;
      _results.clear();
      _elapsed = Duration.zero;
      _levels = <double>[];
      _partial = '';
      _messageAr = null;
      _speechErrorAr = null;
      _heardNothing = false;
      _lastTranscript = '';
      _lastConfidence = -1;
    });
  }

  String _formatDuration(Duration duration) {
    final minutes = duration.inMinutes.toString().padLeft(2, '0');
    final seconds = (duration.inSeconds % 60).toString().padLeft(2, '0');
    return '$minutes:$seconds';
  }

  @override
  Widget build(BuildContext context) {
    final story = _story;
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: CustomTopBar(
        title: 'قراءة بصوت عال',
        onMenuPressed: () {
          if (Navigator.of(context).canPop()) {
            Navigator.of(context).pop();
          } else {
            context.go('/stories');
          }
        },
      ),
      body: SafeArea(
        child: story == null
            ? const Center(
                child: Text('القصة ما كايناش.', style: TextStyle(color: AppColors.textSecondary)),
              )
            : Column(
                children: [
                  _buildProgressDots(),
                  Expanded(
                    child: ListView(
                      padding: const EdgeInsets.fromLTRB(18, 6, 18, 18),
                      children: [
                        if (_messageAr != null) _buildMessage(_messageAr!),
                        if (_finished) ..._buildSummary(story) else ..._buildSentence(story),
                      ],
                    ),
                  ),
                  if (!_finished) _buildRecordingPanel(),
                ],
              ),
      ),
    );
  }

  Widget _buildProgressDots() {
    final total = _sentences.length;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          for (var i = 0; i < total; i++)
            Container(
              width: i == _index ? 22.0 : 9.0,
              height: 9,
              margin: const EdgeInsets.symmetric(horizontal: 3),
              decoration: BoxDecoration(
                color: _results.containsKey(i)
                    ? (_results[i]!.isPerfect ? _correctColor : AppColors.primary)
                    : (i == _index ? AppColors.primary : AppColors.border),
                borderRadius: BorderRadius.circular(6),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildMessage(String message) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.info_outline_rounded, color: AppColors.primary, size: 18),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              message,
              style: const TextStyle(color: AppColors.textSecondary, fontSize: 11.5, height: 1.6),
            ),
          ),
        ],
      ),
    );
  }

  List<Widget> _buildSentence(Story story) {
    final sentence = _sentences[_index];
    final result = _currentResult;
    return [
      Row(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
            decoration: BoxDecoration(
              color: AppColors.primaryTurquoiseGlow,
              borderRadius: BorderRadius.circular(9),
              border: Border.all(color: AppColors.borderTurquoise),
            ),
            child: Text(
              story.level,
              style: const TextStyle(
                color: AppColors.primary,
                fontSize: 10.5,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          const SizedBox(width: 8),
          Text(
            'الجملة ${_index + 1} من ${_sentences.length}',
            style: const TextStyle(color: AppColors.textSecondary, fontSize: 11),
          ),
        ],
      ),
      const SizedBox(height: 10),
      Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: AppColors.border),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Directionality(
              textDirection: TextDirection.ltr,
              child: Wrap(
                key: const Key('reading-words'),
                spacing: 8,
                runSpacing: 10,
                children: [
                  for (final word in (result?.words ??
                      [
                        for (final token in ReadingAlignmentEngine.tokenize(sentence.en))
                          ReadingWordResult(word: token.raw, status: ReadingWordStatus.correct),
                      ]))
                    _buildWordChip(word, pending: result == null),
                ],
              ),
            ),
            const SizedBox(height: 14),
            Text(
              sentence.ar,
              textAlign: TextAlign.right,
              style: const TextStyle(color: AppColors.textSecondary, fontSize: 12, height: 1.7),
            ),
            if (_recording && _partial.isNotEmpty) ...[
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: AppColors.background,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  _partial,
                  textDirection: TextDirection.ltr,
                  style: const TextStyle(color: AppColors.textSecondary, fontSize: 12.5),
                ),
              ),
            ],
          ],
        ),
      ),
      if (result != null) ...[
        const SizedBox(height: 12),
        _buildResultCard(result),
      ] else if (_heardNothing) ...[
        const SizedBox(height: 12),
        _buildNoSpeechCard(),
      ],
      const SizedBox(height: 12),
      _buildLegend(),
    ];
  }

  Widget _buildWordChip(ReadingWordResult word, {required bool pending}) {
    var color = AppColors.textPrimary;
    var background = Colors.transparent;
    TextDecoration? decoration;
    if (!pending) {
      switch (word.status) {
        case ReadingWordStatus.correct:
          color = _correctColor;
          background = _correctBackground;
          break;
        case ReadingWordStatus.uncertain:
          color = AppColors.primary;
          decoration = TextDecoration.underline;
          break;
        case ReadingWordStatus.wrong:
          color = AppColors.alert;
          background = _wrongBackground;
          break;
      }
    }
    return GestureDetector(
      onTap: () => _speak(ReadingAlignmentEngine.normalizeWord(word.word)),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
        decoration: BoxDecoration(
          color: background,
          borderRadius: BorderRadius.circular(7),
        ),
        child: Text(
          word.word,
          style: TextStyle(
            color: color,
            fontSize: 18,
            height: 1.5,
            fontWeight: FontWeight.w600,
            decoration: decoration,
            decorationStyle: TextDecorationStyle.dotted,
            decorationColor: AppColors.primary,
          ),
        ),
      ),
    );
  }

  /// حالة «ما سمعناش»: ما كايناش نتيجة، غير رسالة واضحة وزر إعادة.
  Widget _buildNoSpeechCard() {
    final heard = _lastTranscript.trim();
    return Container(
      key: const Key('reading-no-speech'),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const Icon(Icons.hearing_disabled_rounded, color: AppColors.primary, size: 22),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  _speechErrorAr ?? 'ما سمعتش مزيان، عاود',
                  style: const TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 13.5,
                    fontWeight: FontWeight.bold,
                    height: 1.5,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          const Text(
            'ما تسجلتش حتى نتيجة فهاد المحاولة، وما كاين حتى غلطة محسوبة. '
            'قرّب من الميكروفون، انطق الجملة كاملة، وعاود.',
            style: TextStyle(color: AppColors.textSecondary, fontSize: 11.5, height: 1.7),
          ),
          if (heard.isNotEmpty) ...[
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: AppColors.background,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                'سمعت: "$heard"',
                textDirection: TextDirection.ltr,
                textAlign: TextAlign.left,
                style: const TextStyle(color: AppColors.textSecondary, fontSize: 11.5),
              ),
            ),
          ],
          const SizedBox(height: 12),
          SizedBox(
            height: 44,
            child: ElevatedButton.icon(
              key: const Key('reading-retry-button'),
              onPressed: _starting ? null : _toggleRecording,
              icon: const Icon(Icons.mic_rounded, size: 18),
              label: const Text(
                'عاود سجّل',
                style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.bold),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: AppColors.background,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildResultCard(SentenceReadingResult result) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              SizedBox(
                width: 62,
                height: 62,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    SizedBox(
                      width: 62,
                      height: 62,
                      child: CircularProgressIndicator(
                        value: result.hasScore ? result.scorePercent / 100 : 0,
                        strokeWidth: 6,
                        backgroundColor: AppColors.border,
                        valueColor: const AlwaysStoppedAnimation<Color>(AppColors.primary),
                      ),
                    ),
                    Text(
                      result.hasScore ? '${result.scorePercent}%' : '—',
                      key: const Key('reading-score'),
                      style: const TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      !result.hasScore
                          ? 'ما تأكداتش حتى كلمة — عاود قرّاها'
                          : (result.wrongCount == 0
                              ? 'ما كاين حتى غلطة محسوبة'
                              : '${result.wrongCount} غلطة محسوبة'),
                      style: TextStyle(
                        color: !result.hasScore
                            ? AppColors.textSecondary
                            : (result.wrongCount == 0 ? _correctColor : AppColors.alert),
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${result.correctCount} صحيحة · ${result.uncertainCount} مشكوك فيها (ما كتتحسبش)'
                      '${result.extraWords.isEmpty ? '' : ' · ${result.extraWords.length} كلمة زايدة'}',
                      style: const TextStyle(color: AppColors.textSecondary, fontSize: 10.5, height: 1.5),
                    ),
                  ],
                ),
              ),
            ],
          ),
          // النص اللي سمعو المحرك بالضبط: باش المتعلم يشوف واش التطبيق سمعو
          // مزيان ولا سمع شي حاجة أخرى، بدل ما يخمن.
          if (result.transcript.trim().isNotEmpty) ...[
            const SizedBox(height: 12),
            Container(
              key: const Key('reading-heard-text'),
              width: double.infinity,
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: AppColors.background,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'سمعت:',
                    style: TextStyle(color: AppColors.textSecondary, fontSize: 10),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '"${result.transcript.trim()}"',
                    textDirection: TextDirection.ltr,
                    textAlign: TextAlign.left,
                    style: const TextStyle(color: AppColors.textPrimary, fontSize: 12.5, height: 1.6),
                  ),
                ],
              ),
            ),
          ],
          if (result.wordsToRetry.isNotEmpty) ...[
            const SizedBox(height: 12),
            const Text(
              'كلمات خاصها تعاود (دوس باش تسمع):',
              style: TextStyle(color: AppColors.textSecondary, fontSize: 10.5),
            ),
            const SizedBox(height: 6),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                for (final word in result.wordsToRetry)
                  GestureDetector(
                    onTap: () => _speak(ReadingAlignmentEngine.normalizeWord(word)),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
                      decoration: BoxDecoration(
                        color: AppColors.background,
                        borderRadius: BorderRadius.circular(9),
                        border: Border.all(color: AppColors.borderTurquoise),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.volume_up_rounded, size: 12, color: AppColors.primary),
                          const SizedBox(width: 4),
                          Text(
                            word,
                            textDirection: TextDirection.ltr,
                            style: const TextStyle(color: AppColors.textPrimary, fontSize: 11.5),
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          ],
          const SizedBox(height: 12),
          SizedBox(
            height: 44,
            child: ElevatedButton.icon(
              onPressed: _nextSentence,
              icon: const Icon(Icons.arrow_back_rounded, size: 18),
              label: Text(
                _index + 1 >= _sentences.length ? 'شوف النتيجة' : 'الجملة اللي بعدها',
                style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.bold),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: AppColors.background,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLegend() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: const [
          _LegendItem(color: _correctColor, label: 'صحيحة'),
          _LegendItem(color: AppColors.primary, label: 'مشكوك فيها · ما كتتحسبش', dotted: true),
          _LegendItem(color: AppColors.alert, label: 'غالطة · كتتحسب'),
        ],
      ),
    );
  }

  List<Widget> _buildSummary(Story story) {
    return [
      Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: AppColors.border),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'سالي التدريب',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: AppColors.textPrimary,
                fontSize: 18,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              story.titleEn,
              textAlign: TextAlign.center,
              textDirection: TextDirection.ltr,
              style: const TextStyle(color: AppColors.textSecondary, fontSize: 11.5),
            ),
            const SizedBox(height: 16),
            Center(
              child: SizedBox(
                width: 96,
                height: 96,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    SizedBox(
                      width: 96,
                      height: 96,
                      child: CircularProgressIndicator(
                        value: _overallPercent / 100,
                        strokeWidth: 8,
                        backgroundColor: AppColors.border,
                        valueColor: const AlwaysStoppedAnimation<Color>(AppColors.primary),
                      ),
                    ),
                    Text(
                      _results.isEmpty ? '—' : '$_overallPercent%',
                      style: const TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            Text(
              '$_totalErrors غلطة محسوبة · $_totalUncertain مشكوك فيها',
              textAlign: TextAlign.center,
              style: const TextStyle(color: AppColors.textSecondary, fontSize: 11.5),
            ),
            const SizedBox(height: 14),
            for (var i = 0; i < _sentences.length; i++)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Row(
                  children: [
                    Icon(
                      _results[i] == null
                          ? Icons.remove_circle_outline_rounded
                          : (_results[i]!.wrongCount == 0
                              ? Icons.check_circle_rounded
                              : Icons.error_outline_rounded),
                      size: 15,
                      color: _results[i] == null
                          ? AppColors.textSecondary
                          : (_results[i]!.wrongCount == 0 ? _correctColor : AppColors.alert),
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        _sentences[i].en,
                        textDirection: TextDirection.ltr,
                        style: const TextStyle(color: AppColors.textSecondary, fontSize: 11.5),
                      ),
                    ),
                    Text(
                      // جملة ما تسجلتش (ما سمعناش): ما كنعطيوهاش 0% كأنها غالطة.
                      _results[i] == null
                          ? 'ما تسجلش'
                          : (_results[i]!.hasScore ? '${_results[i]!.scorePercent}%' : 'ما تأكدش'),
                      style: const TextStyle(color: AppColors.textPrimary, fontSize: 11.5),
                    ),
                  ],
                ),
              ),
            const SizedBox(height: 10),
            SizedBox(
              height: 44,
              child: ElevatedButton.icon(
                onPressed: _restart,
                icon: const Icon(Icons.refresh_rounded, size: 18),
                label: const Text(
                  'عاود من الأول',
                  style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.bold),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: AppColors.background,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                ),
              ),
            ),
          ],
        ),
      ),
    ];
  }

  Widget _buildRecordingPanel() {
    final bars = List<double>.from(_levels);
    while (bars.length < 28) {
      bars.insert(0, 0);
    }
    return Container(
      margin: const EdgeInsets.fromLTRB(18, 0, 18, 12),
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Text(
                _formatDuration(_elapsed),
                style: const TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const Spacer(),
              Text(
                _recording ? 'كايسمع...' : (_currentResult == null ? 'واجد للتسجيل' : 'سالي هاد الجملة'),
                style: const TextStyle(color: AppColors.textSecondary, fontSize: 10.5),
              ),
            ],
          ),
          const SizedBox(height: 8),
          SizedBox(
            height: 38,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                for (final level in bars)
                  Container(
                    width: 3,
                    height: _recording ? _barHeight(level) : 4,
                    margin: const EdgeInsets.symmetric(horizontal: 1.5),
                    decoration: BoxDecoration(
                      color: _recording ? AppColors.primary : AppColors.border,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              _buildSmallAction(
                icon: Icons.volume_up_rounded,
                label: 'سمع',
                onTap: () => _speak(_currentSentence?.en ?? ''),
              ),
              const Spacer(),
              GestureDetector(
                key: const Key('reading-record-button'),
                onTap: _toggleRecording,
                child: Container(
                  width: 66,
                  height: 66,
                  decoration: BoxDecoration(
                    color: _recording ? AppColors.alert : AppColors.primary,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: (_recording ? AppColors.alert : AppColors.primary)
                            .withAlpha(60),
                        blurRadius: 16,
                        spreadRadius: 2,
                      ),
                    ],
                  ),
                  child: Icon(
                    _recording ? Icons.stop_rounded : Icons.mic_rounded,
                    color: AppColors.background,
                    size: 30,
                  ),
                ),
              ),
              const Spacer(),
              _buildSmallAction(
                icon: Icons.skip_next_rounded,
                label: 'تخطى',
                onTap: _nextSentence,
              ),
            ],
          ),
          const SizedBox(height: 6),
          TextButton.icon(
            onPressed: _openManualEntry,
            icon: const Icon(Icons.keyboard_rounded, size: 15, color: AppColors.textSecondary),
            label: const Text(
              'كتب بدل ما سمعت',
              style: TextStyle(color: AppColors.textSecondary, fontSize: 11),
            ),
          ),
        ],
      ),
    );
  }

  double _barHeight(double level) {
    final normalized = level.clamp(-2.0, 10.0);
    final height = 6 + (normalized + 2) * 2.4;
    return height.clamp(6.0, 34.0).toDouble();
  }

  Widget _buildSmallAction({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: AppColors.textSecondary, size: 20),
          const SizedBox(height: 2),
          Text(label, style: const TextStyle(color: AppColors.textSecondary, fontSize: 9.5)),
        ],
      ),
    );
  }
}

class _LegendItem extends StatelessWidget {
  const _LegendItem({required this.color, required this.label, this.dotted = false});

  final Color color;
  final String label;
  final bool dotted;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 8,
          height: dotted ? 8.0 : 3.0,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(dotted ? 4.0 : 2.0),
          ),
        ),
        const SizedBox(width: 5),
        Text(label, style: const TextStyle(color: AppColors.textSecondary, fontSize: 9)),
      ],
    );
  }
}
