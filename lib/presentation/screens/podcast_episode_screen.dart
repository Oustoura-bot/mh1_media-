import 'dart:async';

import 'package:just_audio/just_audio.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../core/theme/app_theme.dart';
import '../../data/datasources/local/content/podcast_data.dart';
import '../../domain/models/podcast_models.dart';
import '../widgets/custom_top_bar.dart';

/// شاشة حلقة بودكاست: تشغيل الصوت، سرعة 0.75 ولا 1.0، النص الكامل والكلمات.
///
/// النص كيكون مخفي فالبداية باش يسمع الأول، ومن بعد يفتحه.
class PodcastEpisodeScreen extends StatefulWidget {
  const PodcastEpisodeScreen({super.key, required this.episodeId});

  final String episodeId;

  @override
  State<PodcastEpisodeScreen> createState() => _PodcastEpisodeScreenState();
}

class _PodcastEpisodeScreenState extends State<PodcastEpisodeScreen> {
  final AudioPlayer _player = AudioPlayer();
  final List<StreamSubscription<dynamic>> _subs = [];
  PodcastEpisode? _episode;
  Duration _position = Duration.zero;
  Duration _duration = Duration.zero;
  bool _playing = false;
  bool _ready = false;
  bool _showTranscript = false;
  double _rate = 1.0;
  String? _error;

  @override
  void initState() {
    super.initState();
    _episode = PodcastData.findById(widget.episodeId);
    final episode = _episode;
    if (episode != null) {
      _duration = Duration(seconds: episode.durationSeconds);
    }
    _subs.add(_player.durationStream.listen((d) {
      if (!mounted || d == null || d.inMilliseconds <= 0) return;
      setState(() => _duration = d);
    }));
    _subs.add(_player.positionStream.listen((p) {
      if (!mounted) return;
      setState(() => _position = p);
    }));
    _subs.add(_player.playerStateStream.listen((state) {
      if (!mounted) return;
      final finished = state.processingState == ProcessingState.completed;
      setState(() {
        _playing = state.playing && !finished;
        if (finished) _position = Duration.zero;
      });
      if (finished) {
        _player.pause();
        _player.seek(Duration.zero);
      }
    }));
    _prepare();
  }

  Future<void> _prepare() async {
    final episode = _episode;
    if (episode == null) {
      setState(() => _error = 'ما لقيناش هاد الحلقة.');
      return;
    }
    try {
      await _player.setAsset('assets/${episode.assetPath}');
      if (!mounted) return;
      setState(() => _ready = true);
    } catch (e) {
      debugPrint('Podcast audio error: $e');
      if (!mounted) return;
      setState(() => _ready = false);
    }
  }

  Future<void> _togglePlay() async {
    try {
      if (_playing) {
        await _player.pause();
        if (!mounted) return;
        setState(() => _playing = false);
        return;
      }
      if (!_ready) {
        await _prepare();
        if (!_ready) {
          if (!mounted) return;
          setState(() => _error = 'ما قدرناش نقراو الملف الصوتي.');
          return;
        }
      }
      setState(() => _error = null);
      unawaited(_player.play());
      if (!mounted) return;
      setState(() => _playing = true);
    } catch (e) {
      debugPrint('Podcast play error: $e');
      if (!mounted) return;
      setState(() => _error = 'ما قدرناش نشغلو الصوت.');
    }
  }

  Future<void> _restart() async {
    try {
      await _player.seek(Duration.zero);
      unawaited(_player.play());
      if (!mounted) return;
      setState(() {
        _playing = true;
        _position = Duration.zero;
      });
    } catch (e) {
      debugPrint('Podcast restart error: $e');
    }
  }

  Future<void> _setRate(double rate) async {
    try {
      await _player.setSpeed(rate);
      if (!mounted) return;
      setState(() => _rate = rate);
    } catch (e) {
      debugPrint('Podcast rate error: $e');
    }
  }

  @override
  void dispose() {
    for (final sub in _subs) {
      sub.cancel();
    }
    _player.dispose();
    super.dispose();
  }

  String _fmt(Duration d) {
    final m = d.inMinutes;
    final s = d.inSeconds % 60;
    return '$m:${s.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    final episode = _episode;
    if (episode == null) {
      return Scaffold(
        backgroundColor: AppColors.background,
        appBar: CustomTopBar(onMenuPressed: () => context.pop()),
        body: const Center(
          child: Text('ما لقيناش هاد الحلقة.',
              style: TextStyle(color: AppColors.textSecondary)),
        ),
      );
    }

    final totalMs = _duration.inMilliseconds > 0
        ? _duration.inMilliseconds
        : episode.durationSeconds * 1000;
    final posMs = _position.inMilliseconds.clamp(0, totalMs).toDouble();

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: CustomTopBar(onMenuPressed: () => context.pop()),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: AppColors.primaryTurquoiseGlow,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: AppColors.borderTurquoise),
                  ),
                  child: Text(
                    episode.level,
                    style: const TextStyle(
                      color: AppColors.primary,
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  '${episode.durationLabel} · ${episode.wordCount} كلمة',
                  style: const TextStyle(color: AppColors.textSecondary, fontSize: 10.5),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              episode.titleAr,
              style: const TextStyle(
                color: AppColors.textPrimary,
                fontSize: 20,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              episode.titleEn,
              style: const TextStyle(color: AppColors.textSecondary, fontSize: 12),
            ),
            const SizedBox(height: 8),
            Text(
              episode.summaryAr,
              style: const TextStyle(
                color: AppColors.textSecondary,
                fontSize: 12,
                height: 1.6,
              ),
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: AppColors.border),
              ),
              child: Column(
                children: [
                  SliderTheme(
                    data: SliderTheme.of(context).copyWith(
                      activeTrackColor: AppColors.primary,
                      inactiveTrackColor: AppColors.border,
                      thumbColor: AppColors.primary,
                      overlayColor: AppColors.primaryTurquoiseGlow,
                      trackHeight: 3,
                    ),
                    child: Slider(
                      value: posMs,
                      max: totalMs.toDouble(),
                      onChanged: (v) async {
                        final target = Duration(milliseconds: v.round());
                        setState(() => _position = target);
                        try {
                          await _player.seek(target);
                        } catch (_) {}
                      },
                    ),
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(_fmt(_position),
                          style: const TextStyle(
                              color: AppColors.textSecondary, fontSize: 10.5)),
                      Text(_fmt(_duration),
                          style: const TextStyle(
                              color: AppColors.textSecondary, fontSize: 10.5)),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      IconButton(
                        onPressed: _restart,
                        icon: const Icon(Icons.replay_rounded,
                            color: AppColors.textSecondary, size: 22),
                        tooltip: 'من اللول',
                      ),
                      const SizedBox(width: 10),
                      InkWell(
                        borderRadius: BorderRadius.circular(40),
                        onTap: _togglePlay,
                        child: Container(
                          width: 62,
                          height: 62,
                          decoration: BoxDecoration(
                            color: AppColors.primary,
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            _playing ? Icons.pause_rounded : Icons.play_arrow_rounded,
                            color: Colors.white,
                            size: 32,
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      IconButton(
                        onPressed: () => _setRate(_rate == 1.0 ? 0.75 : 1.0),
                        icon: Text(
                          _rate == 1.0 ? '1x' : '0.75x',
                          style: const TextStyle(
                            color: AppColors.primary,
                            fontSize: 13,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        tooltip: 'السرعة',
                      ),
                    ],
                  ),
                  if (_error != null) ...[
                    const SizedBox(height: 8),
                    Text(
                      _error!,
                      style: const TextStyle(color: AppColors.alert, fontSize: 11),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 14),
            if (episode.keyWords.isNotEmpty) ...[
              const Text(
                'كلمات مفتاحية',
                style: TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final word in episode.keyWords)
                    Container(
                      padding:
                          const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            word.en,
                            style: const TextStyle(
                              color: AppColors.primary,
                              fontSize: 11.5,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(width: 6),
                          Text(
                            word.ar,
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
              const SizedBox(height: 16),
            ],
            Row(
              children: [
                const Expanded(
                  child: Text(
                    'النص الكامل',
                    style: TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                TextButton.icon(
                  onPressed: () => setState(() => _showTranscript = !_showTranscript),
                  icon: Icon(
                    _showTranscript
                        ? Icons.visibility_off_rounded
                        : Icons.visibility_rounded,
                    color: AppColors.primary,
                    size: 18,
                  ),
                  label: Text(
                    _showTranscript ? 'خبي النص' : 'بين النص',
                    style: const TextStyle(color: AppColors.primary, fontSize: 11.5),
                  ),
                ),
              ],
            ),
            if (!_showTranscript)
              const Padding(
                padding: EdgeInsets.only(bottom: 8),
                child: Text(
                  'سمع الحلقة الأول بلا نص، من بعد بين النص باش تتأكد شنو سمعت.',
                  style: TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 11,
                    height: 1.6,
                  ),
                ),
              ),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.border),
              ),
              child: _showTranscript
                  ? Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        for (final line in episode.transcript)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 9),
                            child: line.hasSpeaker
                                ? Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        line.speaker!,
                                        style: const TextStyle(
                                          color: AppColors.primary,
                                          fontSize: 10.5,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        line.text,
                                        style: const TextStyle(
                                          color: AppColors.textPrimary,
                                          fontSize: 12.5,
                                          height: 1.65,
                                        ),
                                      ),
                                    ],
                                  )
                                : Text(
                                    line.text,
                                    style: const TextStyle(
                                      color: AppColors.textPrimary,
                                      fontSize: 12.5,
                                      height: 1.65,
                                    ),
                                  ),
                          ),
                      ],
                    )
                  : const Text(
                      '•••••  النص مخفي  •••••',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: AppColors.textSecondary, fontSize: 11),
                    ),
            ),
            const SizedBox(height: 14),
            InkWell(
              onTap: () async {
                final uri = Uri.tryParse(episode.sourceUrl);
                if (uri != null) {
                  await launchUrl(uri, mode: LaunchMode.externalApplication);
                }
              },
              child: Text(
                'المصدر: ${episode.sourceLabel}\n${episode.sourceUrl}',
                style: const TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 10,
                  height: 1.6,
                  decoration: TextDecoration.underline,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
