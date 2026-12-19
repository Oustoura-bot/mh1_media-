import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/services/offline_tts_service.dart';
import '../../core/theme/app_theme.dart';
import '../../data/repositories/personal_dictionary_repository.dart';
import '../widgets/custom_top_bar.dart';

/// «كلماتي الصعيبة»: الكلمات اللي غلط فيها المستخدم، مع مراجعة سريعة 5 دقائق.
class PersonalDictionaryScreen extends ConsumerStatefulWidget {
  const PersonalDictionaryScreen({super.key});

  @override
  ConsumerState<PersonalDictionaryScreen> createState() => _PersonalDictionaryScreenState();
}

class _PersonalDictionaryScreenState extends ConsumerState<PersonalDictionaryScreen> {
  final PersonalDictionaryRepository _repo = PersonalDictionaryRepository();
  final OfflineTtsService _tts = OfflineTtsService();
  List<WeakWord> _words = const [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final words = await _repo.weakWords();
    if (!mounted) return;
    setState(() {
      _words = words;
      _loading = false;
    });
  }

  Future<void> _startQuickReview() async {
    if (_words.isEmpty) return;
    await context.push('/weak-review');
    _load();
  }

  @override
  Widget build(BuildContext context) {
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
        onRefreshPressed: _load,
      ),
      body: SafeArea(
        child: _loading
            ? const Center(child: CircularProgressIndicator(color: AppColors.primary))
            : ListView(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
                children: [
                  const Text(
                    'كلماتي الصعيبة',
                    style: TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 21,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'كل كلمة غلطت فيها كتتسجل هنا. ملي تجيبها صحيحة 3 مرات متتالية كتخرج من القائمة.',
                    style: TextStyle(color: AppColors.textSecondary, fontSize: 12, height: 1.5),
                  ),
                  const SizedBox(height: 14),
                  Container(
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
                              width: 30,
                              height: 30,
                              decoration: BoxDecoration(
                                color: AppColors.primaryTurquoiseGlow,
                                borderRadius: BorderRadius.circular(9),
                                border: Border.all(color: AppColors.borderTurquoise),
                              ),
                              child: const Icon(Icons.school_rounded,
                                  color: AppColors.primary, size: 16),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                '${_words.length} كلمة فالقائمة',
                                style: const TextStyle(
                                  color: AppColors.textPrimary,
                                  fontSize: 13.5,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        SizedBox(
                          height: 46,
                          child: ElevatedButton.icon(
                            onPressed: _words.isEmpty ? null : _startQuickReview,
                            icon: const Icon(Icons.timer_rounded, size: 18),
                            label: const Text(
                              'مراجعة سريعة 5 دقائق',
                              style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.bold),
                            ),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.primary,
                              foregroundColor: AppColors.background,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                  if (_words.isEmpty)
                    Container(
                      padding: const EdgeInsets.all(18),
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        borderRadius: BorderRadius.circular(22),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: const Text(
                        'ما كايناش كلمات صعيبة دابا. دوز شي درس ولا اختبار، وكل غلطة كتتسجل هنا بوحدها.',
                        style: TextStyle(color: AppColors.textSecondary, fontSize: 12, height: 1.6),
                      ),
                    )
                  else
                    ..._words.map((word) => Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: Container(
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              color: AppColors.surface,
                              borderRadius: BorderRadius.circular(18),
                              border: Border.all(color: AppColors.border),
                            ),
                            child: Row(
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        word.en,
                                        textDirection: TextDirection.ltr,
                                        style: const TextStyle(
                                          color: AppColors.textPrimary,
                                          fontSize: 14,
                                          fontWeight: FontWeight.bold,
                                          fontFamily: AppTypography.fontLatin,
                                        ),
                                      ),
                                      if (word.ar.isNotEmpty) ...[
                                        const SizedBox(height: 3),
                                        Text(
                                          word.ar,
                                          style: const TextStyle(
                                              color: AppColors.textSecondary, fontSize: 11.5),
                                        ),
                                      ],
                                      const SizedBox(height: 5),
                                      Text(
                                        'غلطت ${word.wrongCount} • سلسلة ${word.correctStreak}/${PersonalDictionaryRepository.clearStreak}',
                                        style: const TextStyle(
                                            color: AppColors.textSecondary, fontSize: 10),
                                      ),
                                    ],
                                  ),
                                ),
                                IconButton(
                                  icon: const Icon(Icons.volume_up_rounded,
                                      color: AppColors.primary, size: 20),
                                  onPressed: () => _tts.speak(word.en),
                                ),
                              ],
                            ),
                          ),
                        )),
                ],
              ),
      ),
    );
  }
}

/// مراجعة سريعة: بطاقات على الكلمات الصعيبة فقط، 5 دقائق.
class WeakReviewScreen extends ConsumerStatefulWidget {
  const WeakReviewScreen({super.key});

  @override
  ConsumerState<WeakReviewScreen> createState() => _WeakReviewScreenState();
}

class _WeakReviewScreenState extends ConsumerState<WeakReviewScreen> {
  final PersonalDictionaryRepository _repo = PersonalDictionaryRepository();
  final OfflineTtsService _tts = OfflineTtsService();
  List<WeakWord> _words = const [];
  int _index = 0;
  bool _revealed = false;
  bool _loading = true;
  int _known = 0;
  int _again = 0;
  Timer? _timer;
  int _secondsLeft = 300;

  @override
  void initState() {
    super.initState();
    _start();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  Future<void> _start() async {
    final words = await _repo.weakWords();
    if (!mounted) return;
    setState(() {
      _words = words;
      _loading = false;
    });
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) return;
      if (_secondsLeft <= 1) {
        timer.cancel();
        setState(() => _secondsLeft = 0);
        _finish();
      } else {
        setState(() => _secondsLeft--);
      }
    });
  }

  Future<void> _answer({required bool known}) async {
    if (_words.isEmpty || _index >= _words.length) return;
    final word = _words[_index];
    if (known) {
      _known++;
      await _repo.recordCorrect(word.en);
    } else {
      _again++;
      await _repo.recordWrong(en: word.en, ar: word.ar);
    }
    if (_index + 1 >= _words.length) {
      _finish();
      return;
    }
    setState(() {
      _index++;
      _revealed = false;
    });
  }

  void _finish() {
    _timer?.cancel();
    if (!mounted) return;
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.surface,
        title: const Text('خلصت المراجعة السريعة',
            style: TextStyle(color: AppColors.textPrimary, fontSize: 15)),
        content: Text(
          'عرفت: $_known • عاودتي: $_again',
          style: const TextStyle(color: AppColors.textSecondary, fontSize: 12),
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
              if (Navigator.of(this.context).canPop()) {
                Navigator.of(this.context).pop();
              }
            },
            child: const Text('سير', style: TextStyle(color: AppColors.primary)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final minutes = (_secondsLeft ~/ 60).toString().padLeft(2, '0');
    final seconds = (_secondsLeft % 60).toString().padLeft(2, '0');

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: CustomTopBar(
        onMenuPressed: () => Navigator.of(context).maybePop(),
        onRefreshPressed: () {},
      ),
      body: SafeArea(
        child: _loading
            ? const Center(child: CircularProgressIndicator(color: AppColors.primary))
            : _words.isEmpty
                ? const Center(
                    child: Text('ما كايناش كلمات للمراجعة.',
                        style: TextStyle(color: AppColors.textSecondary)),
                  )
                : Padding(
                    padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(
                          children: [
                            Text(
                              '$minutes:$seconds',
                              style: const TextStyle(
                                color: AppColors.primary,
                                fontSize: 14,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const Spacer(),
                            Text(
                              '${_index + 1} / ${_words.length}',
                              style: const TextStyle(
                                  color: AppColors.textSecondary, fontSize: 12),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Expanded(
                          child: Container(
                            padding: const EdgeInsets.all(20),
                            decoration: BoxDecoration(
                              color: AppColors.surface,
                              borderRadius: BorderRadius.circular(22),
                              border: Border.all(color: AppColors.border),
                            ),
                            child: Center(
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Text(
                                    _words[_index].en,
                                    textAlign: TextAlign.center,
                                    textDirection: TextDirection.ltr,
                                    style: const TextStyle(
                                      color: AppColors.textPrimary,
                                      fontSize: 24,
                                      fontWeight: FontWeight.bold,
                                      fontFamily: AppTypography.fontLatin,
                                    ),
                                  ),
                                  const SizedBox(height: 14),
                                  if (_revealed)
                                    Text(
                                      _words[_index].ar.isEmpty
                                          ? '—'
                                          : _words[_index].ar,
                                      style: const TextStyle(
                                        color: AppColors.textSecondary,
                                        fontSize: 16,
                                      ),
                                    )
                                  else
                                    TextButton.icon(
                                      onPressed: () => setState(() => _revealed = true),
                                      icon: const Icon(Icons.visibility_rounded,
                                          color: AppColors.primary, size: 18),
                                      label: const Text(
                                        'بين الترجمة',
                                        style: TextStyle(color: AppColors.primary, fontSize: 12),
                                      ),
                                    ),
                                  const SizedBox(height: 8),
                                  IconButton(
                                    icon: const Icon(Icons.volume_up_rounded,
                                        color: AppColors.primary),
                                    onPressed: () => _tts.speak(_words[_index].en),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 14),
                        Row(
                          children: [
                            Expanded(
                              child: SizedBox(
                                height: 46,
                                child: OutlinedButton(
                                  onPressed: () => _answer(known: false),
                                  style: OutlinedButton.styleFrom(
                                    backgroundColor: const Color(0xFF1B1E2B),
                                    side: const BorderSide(color: AppColors.error),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(14),
                                    ),
                                  ),
                                  child: const Text(
                                    'ما عرفتهاش',
                                    style: TextStyle(
                                      color: AppColors.error,
                                      fontSize: 12.5,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: SizedBox(
                                height: 46,
                                child: ElevatedButton(
                                  onPressed: () => _answer(known: true),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: AppColors.primary,
                                    foregroundColor: AppColors.background,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(14),
                                    ),
                                  ),
                                  child: const Text(
                                    'عرفتها',
                                    style: TextStyle(
                                        fontSize: 12.5, fontWeight: FontWeight.bold),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
      ),
    );
  }
}
