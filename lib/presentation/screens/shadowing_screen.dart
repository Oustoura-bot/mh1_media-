import 'dart:async';
import 'dart:io';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';

import '../../core/services/microphone_permission_service.dart';
import '../../core/services/native_recorder_service.dart';
import '../../core/services/phrase_audio_assets.dart';
import '../../core/services/shadowing_score_service.dart';
import '../../core/services/speech_span_detector.dart';
import '../../core/services/shadowing_take_store.dart';
import '../../core/services/text_to_speech_service.dart';
import '../../core/theme/app_theme.dart';
import '../../data/datasources/local/content/shadowing_sentences_data.dart';
import '../widgets/custom_top_bar.dart';
import '../widgets/shadowing_score_card.dart';

/// وضع «الظل الصوتي» (Shadowing): كتسمع الجملة بالصوت الواضح المرفق مع
/// التطبيق، كتعاودها بصوتك، وكتسمع التسجيل ديالك حدا النموذج، وكتخبي أحسن
/// محاولة لكل جملة. كلشي محلي (بلا إنترنت).
class ShadowingScreen extends StatefulWidget {
  const ShadowingScreen({super.key});

  @override
  State<ShadowingScreen> createState() => _ShadowingScreenState();
}

class _ShadowingScreenState extends State<ShadowingScreen> {
  final AudioPlayer _player = AudioPlayer();
  final TextToSpeechService _tts = TextToSpeechService();
  final NativeRecorderService _recorder = NativeRecorderService();
  final MicrophonePermissionService _permission = MicrophonePermissionService();
  final ShadowingTakeStore _store = ShadowingTakeStore();

  Map<String, ShadowingTake> _takes = <String, ShadowingTake>{};
  String _topic = 'all';
  ShadowingSentence? _active;

  bool _isRecording = false;
  bool _busy = false;
  String? _recordedPath;
  String? _statusAr;
  Timer? _timer;
  int _recordSeconds = 0;

  /// درجة تقريبية لآخر تسجيل (إيقاع + واش فيه صوت). ماشي تقييم نطق.
  ShadowingScore? _score;

  /// عينات الصوت وقت التسجيل، باش نحيدو السكات من الطرفين.
  final List<AmplitudeSample> _samples = <AmplitudeSample>[];
  Timer? _amplitudeTimer;
  DateTime? _recordStartedAt;

  @override
  void initState() {
    super.initState();
    _loadTakes();
  }

  @override
  void dispose() {
    _timer?.cancel();
    _amplitudeTimer?.cancel();
    _player.dispose();
    _tts.stop();
    if (_isRecording) {
      _recorder.cancel();
    }
    super.dispose();
  }

  Future<void> _loadTakes() async {
    final takes = await _store.load();
    if (!mounted) return;
    setState(() => _takes = takes);
  }

  ShadowingTake? _takeFor(ShadowingSentence sentence) =>
      _takes[PhraseAudioAssets.keyFor(sentence.en)];

  // ---------------------------------------------------------------- الصوت

  String _relativeAsset(String fullPath) => fullPath.startsWith('assets/')
      ? fullPath.substring('assets/'.length)
      : fullPath;

  Future<void> _playBundled(String sentenceEn, {double rate = 1.0}) async {
    final relative = _relativeAsset(PhraseAudioAssets.assetPathFor(sentenceEn));
    try {
      final done = _player.onPlayerComplete.first;
      await _player.stop();
      await _player.setPlaybackRate(rate);
      await _player.play(AssetSource(relative));
      await done.timeout(const Duration(seconds: 25), onTimeout: () {});
    } catch (_) {
      // ما كانش الملف ولا المشغل ما خدمش: كنرجعو لمحرك النطق المدمج.
      await _tts.setSpeed(rate < 1.0 ? 0.45 : 1.0);
      await _tts.speak(sentenceEn);
    }
  }

  Future<void> _playFile(String path) async {
    try {
      final done = _player.onPlayerComplete.first;
      await _player.stop();
      await _player.play(DeviceFileSource(path));
      await done.timeout(const Duration(seconds: 25), onTimeout: () {});
    } catch (_) {
      _setStatus('ما قدرناش نشغلو التسجيل. عاود سجّل من جديد.');
    }
  }

  void _setStatus(String? message) {
    if (!mounted) return;
    setState(() => _statusAr = message);
  }

  Future<void> _hearOriginal({double rate = 1.0}) async {
    final sentence = _active;
    if (sentence == null || _busy || _isRecording) return;
    setState(() {
      _busy = true;
      _statusAr = rate < 1.0 ? 'كيتسمع النموذج بشوية...' : 'كيتسمع النموذج...';
    });
    await _playBundled(sentence.en, rate: rate);
    if (!mounted) return;
    setState(() {
      _busy = false;
      _statusAr = 'دابا عاود الجملة بصوتك.';
    });
  }

  Future<void> _hearMyTake() async {
    final path = _recordedPath ?? _takeFor(_active!)?.path;
    if (path == null) {
      _setStatus('ما كاين حتى تسجيل لهذه الجملة بعد.');
      return;
    }
    setState(() {
      _busy = true;
      _statusAr = 'كيتسمع تسجيلك...';
    });
    await _playFile(path);
    if (!mounted) return;
    setState(() => _busy = false);
  }

  Future<void> _compare() async {
    final sentence = _active;
    if (sentence == null) return;
    final path = _recordedPath ?? _takeFor(sentence)?.path;
    if (path == null) {
      _setStatus('سجل الأول، ومن بعد قارن.');
      return;
    }
    setState(() {
      _busy = true;
      _statusAr = '1/2 — النموذج...';
    });
    await _playBundled(sentence.en);
    if (!mounted) return;
    setState(() => _statusAr = '2/2 — تسجيلك...');
    await _playFile(path);
    if (!mounted) return;
    setState(() {
      _busy = false;
      _statusAr = 'قارن: واش الإيقاع والنطق قريبين؟ عاود إلا بغيت.';
    });
  }

  // ------------------------------------------------------------- التسجيل

  Future<void> _toggleRecording() async {
    if (_busy) return;
    if (_isRecording) {
      await _stopRecording();
    } else {
      await _startRecording();
    }
  }

  Future<void> _startRecording() async {
    var state = await _permission.checkMicrophoneStatus();
    if (state != MicPermissionState.granted) {
      state = await _permission.requestMicrophonePermission();
    }
    if (!mounted) return;
    if (state != MicPermissionState.granted) {
      _showPermissionHelp(state == MicPermissionState.permanentlyDenied);
      return;
    }
    await _player.stop();
    await _tts.stop();
    setState(() {
      _busy = true;
      _statusAr = null;
    });
    try {
      await _recorder.start();
      if (!mounted) return;
      setState(() {
        _isRecording = true;
        _recordSeconds = 0;
        _recordedPath = null;
        _score = null;
        _statusAr = 'كيتسجل... عاود الجملة دابا.';
      });
      _samples.clear();
      _recordStartedAt = DateTime.now();
      _amplitudeTimer?.cancel();
      _amplitudeTimer = Timer.periodic(const Duration(milliseconds: 120), (timer) async {
        final started = _recordStartedAt;
        if (!_isRecording || started == null) return;
        final amplitude = await _recorder.amplitude();
        _samples.add(
          AmplitudeSample(
            ms: DateTime.now().difference(started).inMilliseconds,
            amplitude: amplitude,
          ),
        );
      });
      _timer?.cancel();
      _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
        if (!mounted) {
          timer.cancel();
          return;
        }
        setState(() => _recordSeconds++);
        if (_recordSeconds >= 30) {
          _stopRecording();
        }
      });
    } catch (_) {
      _setStatus('ما قدرناش نبداو التسجيل. تأكد من صلاحية الميكروفون.');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _stopRecording() async {
    _timer?.cancel();
    _timer = null;
    _amplitudeTimer?.cancel();
    _amplitudeTimer = null;
    String? path;
    try {
      path = await _recorder.stop();
    } catch (_) {
      path = null;
    }
    if (!mounted) return;
    setState(() {
      _isRecording = false;
      _recordedPath = path;
      _statusAr = path == null
          ? 'ما تسجل حتى حاجة. عاود المحاولة.'
          : 'تسجل! سمع راسك ولا قارن مع النموذج.';
    });
    final sentence = _active;
    if (sentence != null && path != null) {
      final takes = await _store.recordAttempt(sentence.en);
      if (!mounted) return;
      setState(() => _takes = takes);
      final score = await _scoreRecording(sentence, path);
      if (!mounted) return;
      setState(() => _score = score);
    }
  }

  /// مدة النموذج من الملف المرفق (بلا ما نبدل المشغل اللي كيتسمع بيه).
  Future<Duration?> _modelDuration(String sentenceEn) async {
    final asset = await PhraseAudioAssets.resolveBundled(sentenceEn);
    if (asset == null) return null;
    final probe = AudioPlayer();
    try {
      await probe.setSource(AssetSource(_relativeAsset(asset)));
      return await probe.getDuration();
    } catch (_) {
      return null;
    } finally {
      await probe.dispose();
    }
  }

  /// كتحسب الدرجة التقريبية: المدة، الإيقاع، وواش التسجيل فيه صوت.
  Future<ShadowingScore> _scoreRecording(
    ShadowingSentence sentence,
    String path,
  ) async {
    final span = SpeechSpanDetector.detect(_samples);
    final model = await _modelDuration(sentence.en);
    // إلا ما قدرناش نقيسو النموذج، كنقدّرو 2.4 كلمة فالثانية (إيقاع هادي).
    final wordCount = sentence.en
        .split(RegExp(r'\s+'))
        .where((word) => word.trim().isNotEmpty)
        .length;
    final modelDuration = model ??
        Duration(milliseconds: (wordCount / 2.4 * 1000).round().clamp(600, 60000).toInt());
    return ShadowingScoreService.evaluate(
      wordCount: wordCount,
      speechDuration: span.duration,
      modelDuration: modelDuration,
      hasVoice: span.hasVoice,
    );
  }

  Future<void> _saveBest() async {
    final sentence = _active;
    final path = _recordedPath ?? (sentence == null ? null : _takeFor(sentence)?.path);
    if (sentence == null || path == null) {
      _setStatus('سجل الأول باش تخبي أحسن محاولة.');
      return;
    }
    try {
      final takes = await _store.saveBest(
        sentenceEn: sentence.en,
        recordedPath: path,
      );
      if (!mounted) return;
      setState(() {
        _takes = takes;
        _statusAr = 'تخبى أحسن تسجيل لهذه الجملة.';
      });
    } catch (_) {
      _setStatus('ما قدرناش نخبيو التسجيل.');
    }
  }

  Future<void> _deleteTake() async {
    final sentence = _active;
    if (sentence == null) return;
    final takes = await _store.removeTake(sentence.en);
    if (!mounted) return;
    setState(() {
      _takes = takes;
      _recordedPath = null;
      _statusAr = 'تحيد التسجيل المحفوظ.';
    });
  }

  void _showPermissionHelp(bool permanent) {
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: AppColors.surface,
        title: const Text(
          'الميكروفون مسدود',
          style: TextStyle(color: AppColors.textPrimary, fontSize: 16),
        ),
        content: Text(
          permanent
              ? '${MicrophonePermissionService.deniedNoticeAr}\n\nفعّل الميكروفون من إعدادات التطبيق.'
              : MicrophonePermissionService.deniedNoticeAr,
          style: const TextStyle(color: AppColors.textSecondary, fontSize: 13),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('من بعد'),
          ),
          if (permanent)
            TextButton(
              onPressed: () {
                Navigator.of(dialogContext).pop();
                _permission.openSystemSettings();
              },
              child: const Text('فتح الإعدادات'),
            ),
        ],
      ),
    );
  }

  // ----------------------------------------------------------------- الواجهة

  @override
  Widget build(BuildContext context) {
    final sentence = _active;
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: CustomTopBar(
        title: 'الظل الصوتي (Shadowing)',
        showBrand: false,
        onRefreshPressed: sentence == null ? null : () => setState(() => _active = null),
      ),
      body: SafeArea(
        child: sentence == null ? _buildList() : _buildPractice(sentence),
      ),
    );
  }

  Widget _buildList() {
    final sentences = ShadowingSentencesData.byTopic(_topic);
    final savedCount = _takes.values.where((take) => take.hasTake).length;
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
      children: [
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: AppColors.borderTurquoise),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'سمع، عاود، وقارن',
                style: TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 15,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 6),
              const Text(
                '1) سمع الجملة بالصوت الواضح المرفق مع التطبيق.\n'
                '2) سجل راسك وأنت كتعاودها.\n'
                '3) سمع التسجيل ديالك حدا النموذج وخبي أحسن محاولة.',
                style: TextStyle(color: AppColors.textSecondary, fontSize: 12, height: 1.6),
              ),
              const SizedBox(height: 8),
              Text(
                '$savedCount جملة محفوظة من ${ShadowingSentencesData.sentences.length}',
                style: const TextStyle(color: AppColors.primary, fontSize: 11.5, fontWeight: FontWeight.bold),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: 34,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: ShadowingSentencesData.topics.length,
            separatorBuilder: (_, __) => const SizedBox(width: 8),
            itemBuilder: (context, index) {
              final key = ShadowingSentencesData.topics[index];
              return _topicChip(key, ShadowingSentencesData.topicNamesAr[key] ?? key);
            },
          ),
        ),
        const SizedBox(height: 12),
        for (final sentence in sentences) _sentenceCard(sentence),
      ],
    );
  }

  Widget _topicChip(String key, String label) {
    final selected = _topic == key;
    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: () => setState(() => _topic = key),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
        decoration: BoxDecoration(
          color: selected ? AppColors.primaryTurquoiseGlow : AppColors.surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: selected ? AppColors.primary : AppColors.border),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: selected ? AppColors.primary : AppColors.textSecondary,
            fontSize: 11.5,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }

  Widget _sentenceCard(ShadowingSentence sentence) {
    final take = _takeFor(sentence);
    final attempts = take?.attempts ?? 0;
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () => setState(() {
          _active = sentence;
          _recordedPath = null;
          _statusAr = null;
          _recordSeconds = 0;
        }),
        child: Container(
          padding: const EdgeInsets.all(13),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                    decoration: BoxDecoration(
                      color: AppColors.background,
                      borderRadius: BorderRadius.circular(7),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Text(
                      sentence.word,
                      textDirection: TextDirection.ltr,
                      style: const TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 10,
                        fontFamily: AppTypography.fontLatin,
                      ),
                    ),
                  ),
                  const Spacer(),
                  if (take?.hasTake ?? false)
                    const Icon(Icons.check_circle_rounded, color: AppColors.primary, size: 15)
                  else if (attempts > 0)
                    Text(
                      '$attempts محاولة',
                      style: const TextStyle(color: AppColors.textSecondary, fontSize: 10),
                    ),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                sentence.en,
                textDirection: TextDirection.ltr,
                style: const TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 14.5,
                  fontWeight: FontWeight.bold,
                  fontFamily: AppTypography.fontLatin,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                sentence.ar,
                style: const TextStyle(color: AppColors.textSecondary, fontSize: 11.5),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPractice(ShadowingSentence sentence) {
    final take = _takeFor(sentence);
    final savedPath = (take != null && take.hasTake) ? take.path : null;
    final canCompare = _recordedPath != null || savedPath != null;
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
      children: [
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: TextButton.icon(
            onPressed: () => setState(() {
              _active = null;
              _recordedPath = null;
              _statusAr = null;
              _score = null;
              _samples.clear();
            }),
            icon: const Icon(Icons.arrow_forward_rounded, size: 16, color: AppColors.primary),
            label: const Text(
              'رجوع للائحة',
              style: TextStyle(color: AppColors.primary, fontSize: 12),
            ),
          ),
        ),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: AppColors.borderTurquoise),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                sentence.en,
                textDirection: TextDirection.ltr,
                style: const TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 19,
                  height: 1.45,
                  fontWeight: FontWeight.w800,
                  fontFamily: AppTypography.fontLatin,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                sentence.ar,
                style: const TextStyle(color: AppColors.textSecondary, fontSize: 12.5),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: _actionButton(
                      icon: Icons.volume_up_rounded,
                      label: 'سمع',
                      filled: true,
                      enabled: !_busy && !_isRecording,
                      onTap: () => _hearOriginal(),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _actionButton(
                      icon: Icons.slow_motion_video_rounded,
                      label: 'بشوية',
                      enabled: !_busy && !_isRecording,
                      onTap: () => _hearOriginal(rate: 0.7),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: _isRecording ? AppColors.alert : AppColors.border,
            ),
          ),
          child: Column(
            children: [
              _actionButton(
                icon: _isRecording ? Icons.stop_circle_rounded : Icons.mic_rounded,
                label: _isRecording ? 'وقف التسجيل (${_recordSeconds}ث)' : 'سجل صوتك',
                filled: true,
                enabled: !_busy || _isRecording,
                onTap: _toggleRecording,
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: _actionButton(
                      icon: Icons.headphones_rounded,
                      label: 'سمع راسك',
                      enabled: !_busy && !_isRecording && canCompare,
                      onTap: _hearMyTake,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _actionButton(
                      icon: Icons.compare_arrows_rounded,
                      label: 'قارن',
                      enabled: !_busy && !_isRecording && canCompare,
                      onTap: _compare,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: _actionButton(
                      icon: Icons.bookmark_add_rounded,
                      label: 'خبي أحسن تسجيل',
                      enabled: !_busy && !_isRecording && canCompare,
                      onTap: _saveBest,
                    ),
                  ),
                  if (savedPath != null) ...[
                    const SizedBox(width: 8),
                    Expanded(
                      child: _actionButton(
                        icon: Icons.delete_outline_rounded,
                        label: 'حيد المحفوظ',
                        enabled: !_busy && !_isRecording,
                        onTap: _deleteTake,
                      ),
                    ),
                  ],
                ],
              ),
            ],
          ),
        ),
        if (_score != null) ...[
          const SizedBox(height: 12),
          ShadowingScoreCard(score: _score!),
        ],
        if (_statusAr != null) ...[
          const SizedBox(height: 12),
          Text(
            _statusAr!,
            textAlign: TextAlign.center,
            style: const TextStyle(color: AppColors.textSecondary, fontSize: 12, height: 1.5),
          ),
        ],
        if (savedPath != null) ...[
          const SizedBox(height: 12),
          Text(
            'عندك تسجيل محفوظ لهذه الجملة${take?.savedAt != null ? ' — ${_formatDate(take!.savedAt!)}' : ''}.',
            textAlign: TextAlign.center,
            style: const TextStyle(color: AppColors.primary, fontSize: 11),
          ),
        ],
        const SizedBox(height: 16),
        const Text(
          'نصيحة: سمع الجملة مرة، عاودها بلا ما تشوف النص، ومن بعد قارن. '
          'التسجيلات كتبع ليك غير فالهاتف ديالك.',
          textAlign: TextAlign.center,
          style: TextStyle(color: AppColors.textMuted, fontSize: 10.5, height: 1.6),
        ),
      ],
    );
  }

  String _formatDate(DateTime date) =>
      '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year}';

  Widget _actionButton({
    required IconData icon,
    required String label,
    required bool enabled,
    required VoidCallback onTap,
    bool filled = false,
  }) {
    final color = enabled
        ? (filled ? AppColors.background : AppColors.textPrimary)
        : AppColors.textMuted;
    return InkWell(
      borderRadius: BorderRadius.circular(14),
      onTap: enabled ? onTap : null,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 11),
        decoration: BoxDecoration(
          color: filled ? AppColors.primary : AppColors.background,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: filled ? AppColors.primary : AppColors.border),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 16, color: color),
            const SizedBox(width: 6),
            Flexible(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(color: color, fontSize: 11.5, fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
