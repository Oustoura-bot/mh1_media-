import 'dart:async';

import 'package:just_audio/just_audio.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../core/services/podcast_quiz_service.dart';
import '../../core/theme/app_theme.dart';
import '../../data/datasources/local/content/podcast_data.dart';
import '../../data/datasources/local/content/podcast_quiz_data.dart';
import '../../domain/models/podcast_models.dart';
import '../widgets/custom_top_bar.dart';
import '../widgets/tappable_english_text.dart';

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

  /// أسئلة الفهم: كتبان من بعد ما يسمع الحلقة (ولا إلا فتحها بيدو).
  final PodcastQuizService _quizService = const PodcastQuizService();
  bool _listened = false;
  final Map<int, int> _answers = {};
  int? _best;
  bool _saved = false;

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
        if (finished) {
          _position = Duration.zero;
          // سالات الحلقة: دابا وقّت أسئلة الفهم.
          _listened = true;
        }
      });
      if (finished) {
        _player.pause();
        _player.seek(Duration.zero);
      }
    }));
    _prepare();
    _loadBest();
  }

  Future<void> _loadBest() async {
    final best = await _quizService.bestScore(widget.episodeId);
    if (!mounted) return;
    setState(() => _best = best);
  }

  Future<void> _answerQuestion(int questionIndex, int optionIndex) async {
    final episode = _episode;
    if (episode == null) return;
    final questions = PodcastQuizData.forEpisode(episode.id);
    if (questionIndex >= questions.length) return;
    if (_answers.containsKey(questionIndex)) return;
    setState(() => _answers[questionIndex] = optionIndex);
    if (_answers.length != questions.length) return;
    var correct = 0;
    for (var i = 0; i < questions.length; i++) {
      if (_answers[i] == questions[i].correctIndex) correct++;
    }
    final best = await _quizService.saveScore(episode.id, correct);
    if (!mounted) return;
    setState(() {
      _best = best;
      _saved = true;
    });
  }

  void _retryQuestions() {
    setState(() {
      _answers.clear();
      _saved = false;
    });
  }

  /// «أعد الاستماع»: من اللول، والأسئلة كترجع خاوية باش تعاود تجاوب.
  Future<void> _listenAgain() async {
    setState(() {
      _answers.clear();
      _saved = false;
      _listened = true;
      _showTranscript = false;
    });
    await _restart();
  }

  int _correctAnswers(PodcastEpisode episode) {
    final questions = PodcastQuizData.forEpisode(episode.id);
    var correct = 0;
    for (var i = 0; i < questions.length; i++) {
      if (_answers[i] == questions[i].correctIndex) correct++;
    }
    return correct;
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

  /// أسئلة الفهم: 3 أسئلة على الحلقة، كتبان من بعد الاستماع.
  Widget _buildQuiz(PodcastEpisode episode) {
    final questions = PodcastQuizData.forEpisode(episode.id);
    if (questions.isEmpty) return const SizedBox.shrink();

    if (!_listened) {
      return Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: AppColors.border),
        ),
        child: Column(
          children: [
            const Icon(Icons.headphones_rounded, color: AppColors.primary, size: 26),
            const SizedBox(height: 8),
            const Text(
              'أسئلة الفهم',
              style: TextStyle(
                color: AppColors.textPrimary,
                fontSize: 14,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 6),
            const Text(
              'سمع الحلقة الأول، ومن بعد جاوب على 3 أسئلة كتقيس واش فهمت الصوت ماشي غير الكلمات.',
              textAlign: TextAlign.center,
              style: TextStyle(color: AppColors.textSecondary, fontSize: 11, height: 1.6),
            ),
            const SizedBox(height: 10),
            OutlinedButton.icon(
              onPressed: () => setState(() => _listened = true),
              icon: const Icon(Icons.playlist_add_check_rounded,
                  size: 18, color: AppColors.primary),
              label: const Text(
                'سمعت الحلقة، وريني الأسئلة',
                style: TextStyle(color: AppColors.primary, fontSize: 11.5),
              ),
              style: OutlinedButton.styleFrom(
                side: const BorderSide(color: AppColors.borderTurquoise),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
              ),
            ),
          ],
        ),
      );
    }

    final answeredAll = _answers.length == questions.length;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.borderTurquoise),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Expanded(
                child: Text(
                  'أسئلة الفهم',
                  style: TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              if (_best != null)
                Text(
                  'أحسن نتيجة: $_best/${questions.length}',
                  style: const TextStyle(color: AppColors.textSecondary, fontSize: 10.5),
                ),
            ],
          ),
          const SizedBox(height: 4),
          const Text(
            'جاوب من غير ما تفتح النص. كل جواب كيبان ليك صحيح ولا غلط مع الشرح.',
            style: TextStyle(color: AppColors.textSecondary, fontSize: 10.5, height: 1.5),
          ),
          const SizedBox(height: 12),
          for (var i = 0; i < questions.length; i++) ...[
            _PodcastQuestionCard(
              index: i + 1,
              question: questions[i],
              selected: _answers[i],
              onSelect: (option) => _answerQuestion(i, option),
            ),
            const SizedBox(height: 10),
          ],
          if (answeredAll) ...[
            const SizedBox(height: 2),
            Text(
              'جبت ${_correctAnswers(episode)} من ${questions.length}',
              style: const TextStyle(
                color: AppColors.primary,
                fontSize: 15,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              _correctAnswers(episode) == questions.length
                  ? 'كلشي صحيح. الحلقة فهمتيها مزيان.'
                  : 'سمع الحلقة مرة أخرى، ومن بعد عاود الأسئلة.',
              style: const TextStyle(
                color: AppColors.textSecondary,
                fontSize: 11,
                height: 1.6,
              ),
            ),
            if (_saved && _best != null) ...[
              const SizedBox(height: 4),
              Text(
                'أحسن نتيجة محفوظة: $_best/${questions.length}',
                style: const TextStyle(color: AppColors.textSecondary, fontSize: 10.5),
              ),
            ],
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: FilledButton.icon(
                    onPressed: _listenAgain,
                    icon: const Icon(Icons.replay_rounded, size: 18),
                    label: const Text('أعد الاستماع', style: TextStyle(fontSize: 11.5)),
                    style: FilledButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 10),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: _retryQuestions,
                    icon: const Icon(Icons.quiz_rounded, size: 18, color: AppColors.primary),
                    label: const Text(
                      'عاود الأسئلة',
                      style: TextStyle(color: AppColors.primary, fontSize: 11.5),
                    ),
                    style: OutlinedButton.styleFrom(
                      side: const BorderSide(color: AppColors.borderTurquoise),
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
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
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Row(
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
            _buildQuiz(episode),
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
                                      TappableEnglishText(
                                        text: line.text,
                                        tapKeyPrefix: 'podcast-word',
                                        style: const TextStyle(
                                          color: AppColors.textPrimary,
                                          fontSize: 12.5,
                                          height: 1.65,
                                          fontFamily: AppTypography.fontLatin,
                                        ),
                                      ),
                                    ],
                                  )
                                : TappableEnglishText(
                                    text: line.text,
                                    tapKeyPrefix: 'podcast-word',
                                    style: const TextStyle(
                                      color: AppColors.textPrimary,
                                      fontSize: 12.5,
                                      height: 1.65,
                                      fontFamily: AppTypography.fontLatin,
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

/// سؤال واحد من أسئلة الفهم: الاختيارات + التصحيح مع الشرح.
class _PodcastQuestionCard extends StatelessWidget {
  const _PodcastQuestionCard({
    required this.index,
    required this.question,
    required this.selected,
    required this.onSelect,
  });

  final int index;
  final PodcastQuestion question;
  final int? selected;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) {
    final answered = selected != null;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '$index. ${question.questionAr}',
          style: const TextStyle(
            color: AppColors.textPrimary,
            fontSize: 12.5,
            fontWeight: FontWeight.bold,
            height: 1.6,
          ),
        ),
        const SizedBox(height: 8),
        for (var i = 0; i < question.options.length; i++)
          Padding(
            padding: const EdgeInsets.only(bottom: 6),
            child: InkWell(
              key: Key('podcast-option-$index-$i'),
              borderRadius: BorderRadius.circular(12),
              onTap: answered ? null : () => onSelect(i),
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                decoration: BoxDecoration(
                  color: AppColors.background,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: !answered
                        ? AppColors.border
                        : i == question.correctIndex
                            ? AppColors.primary
                            : i == selected
                                ? AppColors.alert
                                : AppColors.border,
                  ),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        question.options[i],
                        style: TextStyle(
                          color: !answered
                              ? AppColors.textPrimary
                              : i == question.correctIndex
                                  ? AppColors.primary
                                  : AppColors.textSecondary,
                          fontSize: 11.5,
                          height: 1.5,
                        ),
                      ),
                    ),
                    if (answered && i == question.correctIndex)
                      const Icon(Icons.check_rounded, color: AppColors.primary, size: 16),
                    if (answered && i == selected && i != question.correctIndex)
                      const Icon(Icons.close_rounded, color: AppColors.alert, size: 16),
                  ],
                ),
              ),
            ),
          ),
        if (answered) ...[
          const SizedBox(height: 2),
          Text(
            question.explanationAr,
            style: const TextStyle(
              color: AppColors.textSecondary,
              fontSize: 10.5,
              height: 1.6,
            ),
          ),
        ],
      ],
    );
  }
}
