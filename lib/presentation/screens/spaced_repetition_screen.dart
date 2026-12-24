import '../../core/content/arabic_pronunciation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/services/sound_effects_service.dart';
import '../widgets/word_picture.dart';
import '../../core/enums/mastery_status.dart';
import '../../core/services/microphone_permission_service.dart';
import '../../core/services/reading_alignment_engine.dart';
import '../../core/services/speech_recognition_service.dart';
import '../../core/services/speech_service.dart';
import '../../core/theme/app_theme.dart';
import '../../data/datasources/local/content/comprehensive_curriculum_data.dart';
import '../../data/datasources/local/content/legacy_vocabulary_data.dart';
import '../../domain/models/progress_models.dart';
import '../../data/providers/database_provider.dart';
import '../../data/repositories/word_exposure_repository.dart';
import '../providers/leitner_provider.dart';
import '../widgets/custom_top_bar.dart';
import '../widgets/weekly_missed_words_card.dart';

/// شاشة مراجعة الكلمات المتباعدة (Spaced Repetition / Leitner 5-Box Screen)
/// مرتبطة فعلياً بـ leitnerProvider وتُحدّث الصناديق ومواعيد المراجعة الحقيقية مع حفظ محلي دائم.
class SpacedRepetitionScreen extends ConsumerStatefulWidget {
  const SpacedRepetitionScreen({super.key});

  /// جملة الدرس مع فراغ فبلاصة الكلمة.
  static String buildClozeSentence(String example, String word) {
    final trimmed = example.trim();
    if (trimmed.isEmpty) return '_____';
    final pattern = RegExp('\\b${RegExp.escape(word)}\\b', caseSensitive: false);
    if (!pattern.hasMatch(trimmed)) return '$trimmed  _____';
    return trimmed.replaceFirst(pattern, '_____');
  }


  @override
  ConsumerState<SpacedRepetitionScreen> createState() => _SpacedRepetitionScreenState();
}

class _SpacedRepetitionScreenState extends ConsumerState<SpacedRepetitionScreen> {
  final SpeechService _speechService = SpeechService();
  bool _isFlipped = false;

  /// واش المتعلم حاول يقلب بلا ما يكتب حتى حاجة (باش نطلبوا منو يكتب).
  bool _needsAnswer = false;

  /// وضع الاستماع: تسمع الكلمة وتكتبها، بلا صورة وبلا معنى ظاهر.
  bool _listeningMode = false;

  /// وضع الفراغ: جملة من الدرس فيها الكلمة ناقصة، والمتعلم كيكملها.
  bool _clozeMode = false;

  /// وضع النطق: تقول الكلمة، ومحرك التعرف على الجهاز كيقيّمها كلمة بكلمة.
  bool _pronunciationMode = false;
  bool _isPronouncing = false;
  String _heardWord = '';
  ReadingWordStatus? _pronunciationStatus;
  final SpeechRecognitionService _stt = SpeechRecognitionService();
  final MicrophonePermissionService _micPermission = MicrophonePermissionService();
  final TextEditingController _typed = TextEditingController();

  @override
  void dispose() {
    _typed.dispose();
    super.dispose();
  }

  /// مقارنة ما كتبه المتعلم بالكلمة الصحيحة (تقبل البدائل مثل "cab / taxi")
  bool _isTypedCorrect(String correct, String typed) {
    String norm(String v) => v.toLowerCase().replaceAll(RegExp(r'[^a-z0-9 ]'), '').replaceAll(RegExp(r'\s+'), ' ').trim();
    final t = norm(typed);
    if (t.isEmpty) return false;
    final options = correct.split('/').map(norm).where((e) => e.isNotEmpty).toList()..add(norm(correct));
    return options.contains(t);
  }

  /// البحث عن بيانات الكلمة الكاملة من المنهج عبر vocabularyItemId
  Map<String, String> _resolveVocabDetails(ReviewCard card) {
    for (final lesson in ComprehensiveCurriculumData.allLessons) {
      for (final word in lesson.vocabulary) {
        if (word['id'] == card.vocabularyItemId) {
          return {
            'word': word['en'] ?? card.vocabularyItemId,
            'phonetic': word['phonetic'] ?? '',
            'meaningAr': word['ar'] ?? '',
            'exampleEn': word['example'] ?? '',
            'topicAr': lesson.topicNameAr,
            'topicKey': lesson.topicKey,
            'id': word['id'] ?? '',
          };
        }
      }
    }
    // كلمة تحيدت من المنهج حيت كانت مكررة: كنعرضو الكلمة الحقيقية من
    // جدول الكلمات القديمة بلاصة المعرف الخام.
    final legacy = LegacyVocabularyData.removedWords[card.vocabularyItemId];
    if (legacy != null) {
      return {
        'word': legacy['en'] ?? card.vocabularyItemId,
        'phonetic': '',
        'meaningAr': legacy['ar'] ?? 'مفردة محفوظة للمراجعة',
        'exampleEn': '',
        'topicAr': card.hobbyId,
        'topicKey': '',
        'id': card.vocabularyItemId,
      };
    }
    return {
      'word': card.vocabularyItemId,
      'phonetic': '',
      'meaningAr': 'مفردة محفوظة للمراجعة',
      'exampleEn': '',
      'topicAr': card.hobbyId,
      'topicKey': '',
      'id': card.vocabularyItemId,
    };
  }

  String _formatDateAr(DateTime? date) {
    if (date == null) return 'غير محدد';
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final target = DateTime(date.year, date.month, date.day);
    final diff = target.difference(today).inDays;
    if (diff <= 0) return 'اليوم';
    if (diff == 1) return 'غداً (${date.day}/${date.month})';
    return 'بعد $diff أيام (${date.day}/${date.month})';
  }

  Future<void> _speakWord(String word) async {
    final ok = await _speechService.playOrSpeak(word);
    if (!ok && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(SpeechService.getOfflineTtsGuidanceAr()),
          backgroundColor: AppColors.surface,
        ),
      );
    }
  }

  /// نطق الكلمة: تسجيل بالتعرف على الجهاز (offline) ومقارنة مع الكلمة الهدف.
  Future<void> _togglePronunciation(ReviewCard card, String word) async {
    if (_isPronouncing) {
      await _stt.stopListening();
      if (mounted) setState(() => _isPronouncing = false);
      return;
    }
    var status = await _micPermission.checkMicrophoneStatus();
    if (status != MicPermissionState.granted) {
      status = await _micPermission.requestMicrophonePermission();
    }
    if (status != MicPermissionState.granted) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(SpeechRecognitionService.unavailableMessageAr),
          backgroundColor: AppColors.surface,
        ),
      );
      return;
    }
    final ready = await _stt.initialize();
    if (!ready) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(SpeechRecognitionService.unavailableMessageAr),
          backgroundColor: AppColors.surface,
        ),
      );
      return;
    }
    setState(() {
      _isPronouncing = true;
      _heardWord = '';
      _pronunciationStatus = null;
    });
    await _stt.startListening(
      preferOnDevice: true,
      listenFor: const Duration(seconds: 8),
      pauseFor: const Duration(seconds: 2),
      onPartialResult: (_) {},
      onFinalResult: (text) => _finishPronunciation(card, word, text),
      onError: (message) {
        if (!mounted) return;
        setState(() => _isPronouncing = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(message), backgroundColor: AppColors.surface),
        );
      },
    );
  }

  Future<void> _finishPronunciation(ReviewCard card, String word, String heard) async {
    if (!mounted) return;
    final result = ReadingAlignmentEngine.align(sentence: word, transcript: heard);
    final status = result.words.isEmpty ? ReadingWordStatus.wrong : result.words.first.status;
    setState(() {
      _isPronouncing = false;
      _heardWord = heard;
      _pronunciationStatus = status;
    });
    // القريبة من الصحيحة كتتحسب نطق مقبول، والغالطة كترجع.
    await _handleReview(card, status != ReadingWordStatus.wrong);
  }

  /// التقييم الذاتي ما كيمشيش بوحدو: إلا كتب المتعلم جواب غالط، الترقية
  /// كتسول عليه مرة أخرى قبل ما تبدل موعد المراجعة.
  Future<void> _confirmPromotion(ReviewCard card, String correctWord) async {
    final typed = _typed.text.trim();
    // الترقية خاصها دليل: كتابة الكلمة ولا نطق مقاس. «عرفتها» بلا ما يكتب
    // والو ما كترقّيش البطاقة — التقييم الذاتي بوحدو ماشي كافٍ.
    if (typed.isEmpty) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'باش نرقّيو الكلمة، كتبها ولا سمعها الأول. إلا ما عرفتهاش، اختار «نسيتها».',
          ),
          backgroundColor: AppColors.surface,
          duration: Duration(seconds: 3),
        ),
      );
      return;
    }
    if (typed.isNotEmpty && !_isTypedCorrect(correctWord, typed)) {
      final go = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          backgroundColor: AppColors.surface,
          title: const Text(
            'متأكد؟',
            style: TextStyle(color: AppColors.textPrimary, fontSize: 15),
          ),
          content: Text(
            'كتبت «$typed» والصح «$correctWord». إلا كنت متأكد بلي عرفتي الكلمة، '
            'ترقّيها؛ إلا لا، اختار «نسيتها» باش ترجع لصندوق 1.',
            style: const TextStyle(color: AppColors.textSecondary, fontSize: 12, height: 1.5),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: const Text('راجع'),
            ),
            TextButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: const Text('ترقّيها'),
            ),
          ],
        ),
      );
      if (go != true || !mounted) return;
    }
    await _handleReview(card, true);
  }

  /// ورقة الأسبوع: أكثر 10 كلمات غلط فيهم، كتتصور وكتشارك.
  void _openWeeklyCard() {
    final state = ref.read(leitnerProvider);
    final entries = state.mostMissed(limit: 10).map((card) {
      final details = _resolveVocabDetails(card);
      return MissedWordEntry(
        word: details['word']!,
        meaningAr: details['meaningAr'] ?? '',
        misses: card.failureCount,
      );
    }).toList(growable: false);
    showDialog<void>(
      context: context,
      builder: (_) => WeeklyMissedWordsDialog(words: entries),
    );
  }

  /// القلب مسموح غير من بعد ما يكتب الكلمة. بلا كتابة = ما كتقلبش، وكنقولو ليه.
  void _flipCard() {
    if (_typed.text.trim().isEmpty) {
      setState(() => _needsAnswer = true);
      return;
    }
    setState(() {
      _isFlipped = true;
      _needsAnswer = false;
    });
  }

  Future<void> _handleReview(ReviewCard card, bool isSuccess) async {
    // شحال من بطاقة كانت مستحقة قبل هاد المراجعة، باش نعرفو واش هادي هي الأخيرة.
    final dueBefore = ref.read(leitnerProvider).dueCards.length;
    if (isSuccess) {
      SoundEffectsService.instance.correct();
    } else {
      SoundEffectsService.instance.wrong();
    }
    await ref.read(leitnerProvider.notifier).recordReview(card.id, isSuccess);
    // كنسجلو أول مرة شاف فيها المتعلم الكلمة، باش الإحصائيات الأسبوعية
    // تقدر تقول بصدق شحال من كلمة جديدة تعلم.
    try {
      await WordExposureRepository(ref.read(databaseProvider)).recordSeen(
        userId: card.userId,
        vocabularyItemId: card.vocabularyItemId,
        lessonId: card.hobbyId,
        correct: isSuccess,
      );
    } catch (_) {
      // سجل الإحصائيات ماشي حرج: ما كيوقفش المراجعة.
    }
    if (!mounted) return;
    setState(() {
      _isFlipped = false;
      _needsAnswer = false;
      _typed.clear();
      _heardWord = '';
      _pronunciationStatus = null;
    });
    // سالا الجرد: مؤثر «سالا» ملي ما بقات حتى بطاقة مستحقة.
    if (dueBefore <= 1 && ref.read(leitnerProvider).dueCards.isEmpty) {
      SoundEffectsService.instance.complete();
    }
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          isSuccess
              ? 'أحسنت! تمت ترقية الكلمة إلى الصندوق ${(card.boxNumber + 1).clamp(1, 5)}'
              : 'تمت إعادة الكلمة إلى الصندوق 1 لمراجعتها غداً',
        ),
        backgroundColor: AppColors.surface,
        duration: const Duration(milliseconds: 1400),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final leitnerState = ref.watch(leitnerProvider);
    final dueCards = leitnerState.allDueCards;
    final boxCounts = leitnerState.boxCounts;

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
        onRefreshPressed: () {
          ref.read(leitnerProvider.notifier).loadCardsForActiveUser();
          setState(() { _isFlipped = false; _typed.clear(); });
        },
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: const Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'مراجعة الكلمات المتباعدة (لايتنر)',
                          style: TextStyle(
                            color: AppColors.textPrimary,
                            fontSize: 17,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        SizedBox(height: 2),
                        Text(
                          'الذاكرة طويلة المدى عبر 5 صناديق ذكية',
                          style: TextStyle(color: AppColors.textSecondary, fontSize: 11),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppColors.borderTurquoise),
                    ),
                    child: Text(
                      'مستحق: ${dueCards.length}',
                      style: const TextStyle(
                        color: AppColors.primary,
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),

              // شنو كنغلط فيه: تجميع الأخطاء + درس تدريب عليهم
              SizedBox(
                height: 40,
                child: OutlinedButton.icon(
                  onPressed: () => context.push('/mistakes'),
                  icon: const Icon(Icons.report_problem_rounded, size: 16, color: AppColors.primary),
                  label: const Text(
                    'شنو كنغلط فيه',
                    style: TextStyle(
                      color: AppColors.primary,
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  style: OutlinedButton.styleFrom(
                    side: const BorderSide(color: AppColors.borderTurquoise),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                ),
              ),
              const SizedBox(height: 8),

              // اختبار قصير بعد أسبوع: قياس الاحتفاظ ماشي غير التقييم الذاتي
              SizedBox(
                height: 40,
                child: OutlinedButton.icon(
                  onPressed: () => context.push('/weekly-review'),
                  icon: const Icon(Icons.fact_check_rounded, size: 16, color: AppColors.primary),
                  label: const Text(
                    'اختبار الأسبوع (قياس الاحتفاظ)',
                    style: TextStyle(
                      color: AppColors.primary,
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  style: OutlinedButton.styleFrom(
                    side: const BorderSide(color: AppColors.borderTurquoise),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                ),
              ),
              const SizedBox(height: 8),
              SizedBox(
                height: 40,
                child: OutlinedButton.icon(
                  onPressed: () => _openWeeklyCard(),
                  icon: const Icon(Icons.ios_share_rounded, size: 16, color: AppColors.primary),
                  label: const Text(
                    'ورقة الأسبوع (10 كلمات)',
                    style: TextStyle(color: AppColors.primary, fontSize: 12, fontWeight: FontWeight.bold),
                  ),
                  style: OutlinedButton.styleFrom(
                    side: const BorderSide(color: AppColors.borderTurquoise),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                ),
              ),
              const SizedBox(height: 12),

              // شريط تصفية الصناديق (الكل + 5 صناديق حقيقية)
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    _buildBoxChip(
                      boxNumber: 0,
                      label: 'المستحقة اليوم',
                      subtitle: '${dueCards.length} بطاقة',
                      isSelected: leitnerState.filterBox == 0,
                    ),
                    const SizedBox(width: 6),
                    ...List.generate(5, (index) {
                      final boxNum = index + 1;
                      final intervalLabel = boxNum == 1
                          ? 'يومي'
                          : boxNum == 2
                              ? '3 أيام'
                              : boxNum == 3
                                  ? '7 أيام'
                                  : boxNum == 4
                                      ? '14 يوم'
                                      : '30 يوم';
                      return Padding(
                        padding: const EdgeInsetsDirectional.only(end: 6),
                        child: _buildBoxChip(
                          boxNumber: boxNum,
                          label: 'ص $boxNum (${boxCounts[boxNum] ?? 0})',
                          subtitle: intervalLabel,
                          isSelected: leitnerState.filterBox == boxNum,
                        ),
                      );
                    }),
                  ],
                ),
              ),
              const SizedBox(height: 18),

              // المحتوى الرئيسي: بطاقة مراجعة حقيقية أو حالة فراغ حقيقية
              Expanded(
                child: dueCards.isEmpty
                    ? _buildRealEmptyState(leitnerState)
                    : _buildFlashcardView(dueCards.first, dueCards.length),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBoxChip({
    required int boxNumber,
    required String label,
    required String subtitle,
    required bool isSelected,
  }) {
    return InkWell(
      onTap: () {
        ref.read(leitnerProvider.notifier).setBoxFilter(boxNumber);
        setState(() { _isFlipped = false; _typed.clear(); });
      },
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primaryTurquoiseGlow : AppColors.surface,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: isSelected ? AppColors.primary : AppColors.border,
          ),
        ),
        child: Column(
          children: [
            Text(
              label,
              style: TextStyle(
                color: isSelected ? AppColors.primary : AppColors.textPrimary,
                fontSize: 12,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              subtitle,
              style: const TextStyle(color: AppColors.textSecondary, fontSize: 10),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRealEmptyState(LeitnerState leitnerState) {
    final nextReview = leitnerState.getNextScheduledReviewDate();
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 72,
            height: 72,
            decoration: BoxDecoration(
              color: AppColors.primaryTurquoiseGlow,
              shape: BoxShape.circle,
              border: Border.all(color: AppColors.borderTurquoise),
            ),
            child: const Icon(Icons.task_alt_rounded, color: AppColors.primary, size: 38),
          ),
          const SizedBox(height: 18),
          const Text(
            'أحسنت! لا توجد بطاقات مستحقة للمراجعة الآن',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: AppColors.textPrimary,
              fontSize: 17,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'أنجزت جميع مراجعاتك المجدولة حالياً. موعد المراجعة القادمة: ${_formatDateAr(nextReview)}',
            textAlign: TextAlign.center,
            style: const TextStyle(color: AppColors.textSecondary, fontSize: 12, height: 1.5),
          ),
          const SizedBox(height: 18),
          Row(
            children: [
              Expanded(
                child: _buildStatPill('الكلمات المتقنة', '${leitnerState.masteredCount}'),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _buildStatPill('إجمالي البطاقات', '${leitnerState.cards.length}'),
              ),
            ],
          ),
          const SizedBox(height: 22),
          SizedBox(
            width: double.infinity,
            height: 48,
            child: ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: AppColors.background,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              ),
              onPressed: () {
                if (leitnerState.filterBox != 0) {
                  ref.read(leitnerProvider.notifier).setBoxFilter(0);
                } else {
                  context.go('/lesson');
                }
              },
              icon: Icon(leitnerState.filterBox != 0 ? Icons.filter_alt_off_rounded : Icons.menu_book_rounded),
              label: Text(
                leitnerState.filterBox != 0 ? 'عرض كل البطاقات المستحقة' : 'العودة إلى الدرس',
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatPill(String label, String value) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 10),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        children: [
          Text(
            value,
            style: const TextStyle(color: AppColors.primary, fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: const TextStyle(color: AppColors.textSecondary, fontSize: 11),
          ),
        ],
      ),
    );
  }

  Widget _buildModeChip({
    required IconData icon,
    required String label,
    required bool active,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
        decoration: BoxDecoration(
          color: active ? AppColors.primary : AppColors.background,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: AppColors.borderTurquoise),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 12, color: active ? AppColors.background : AppColors.primary),
            const SizedBox(width: 4),
            Text(
              label,
              style: TextStyle(
                color: active ? AppColors.background : AppColors.primary,
                fontSize: 10.5,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildWordPicture(Map<String, String> details, {required double size}) {
    // بلا صندوق زايد: الصورة كتاخد قدّها بوحدها، باش ما تبقاش بلاصة خاوية.
    return WordPicture(
      id: details['id'] ?? '',
      word: details['word']!,
      topicKey: details['topicKey'] ?? '',
      size: size,
    );
  }

  Widget _buildFlashcardView(ReviewCard card, int remainingCount) {
    final details = _resolveVocabDetails(card);
    final mastery = MasteryStatus.fromString(card.masteryStateCode);

    return Column(
      children: [
        Expanded(
          child: LayoutBuilder(
            builder: (context, constraints) => SingleChildScrollView(
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: constraints.maxHeight),
                child: GestureDetector(
            onTap: () => FocusScope.of(context).unfocus(),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 250),
              width: double.infinity,
              padding: const EdgeInsets.all(22),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: AppColors.borderTurquoise, width: 1.5),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: AppColors.primaryTurquoiseGlow,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          'الصندوق ${card.boxNumber} • كل ${card.intervalDays} ${card.intervalDays == 1 ? 'يوم' : 'أيام'}',
                          style: const TextStyle(color: AppColors.primary, fontSize: 11, fontWeight: FontWeight.bold),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: Alignment.centerRight,
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.end,
                            children: [
                              _buildModeChip(
                                icon: Icons.headphones_rounded,
                                label: 'استماع',
                                active: _listeningMode,
                                onTap: () => setState(() {
                                  _listeningMode = !_listeningMode;
                                  if (_listeningMode) {
                                    _pronunciationMode = false;
                                    _clozeMode = false;
                                  }
                                  _isFlipped = false;
                                  _typed.clear();
                                }),
                              ),
                              const SizedBox(width: 6),
                              _buildModeChip(
                                icon: Icons.mic_rounded,
                                label: 'نطق',
                                active: _pronunciationMode,
                                onTap: () => setState(() {
                                  _pronunciationMode = !_pronunciationMode;
                                  if (_pronunciationMode) {
                                    _listeningMode = false;
                                    _clozeMode = false;
                                  }
                                  _isFlipped = false;
                                  _typed.clear();
                                  _heardWord = '';
                                  _pronunciationStatus = null;
                                }),
                              ),
                              const SizedBox(width: 6),
                              _buildModeChip(
                                icon: Icons.short_text_rounded,
                                label: 'فراغ',
                                active: _clozeMode,
                                onTap: () => setState(() {
                                  _clozeMode = !_clozeMode;
                                  if (_clozeMode) {
                                    _listeningMode = false;
                                    _pronunciationMode = false;
                                  }
                                  _isFlipped = false;
                                  _typed.clear();
                                }),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),

                  if (_clozeMode) ...[
                    Directionality(
                      textDirection: TextDirection.ltr,
                      child: Text(
                        SpacedRepetitionScreen.buildClozeSentence(
                          details['exampleEn'] ?? '',
                          details['word']!,
                        ),
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          color: AppColors.textPrimary,
                          fontSize: 19,
                          height: 1.5,
                          fontWeight: FontWeight.w600,
                          fontFamily: AppTheme.fontFamilyEn,
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      'كمل الفراغ: ${details['meaningAr']!}',
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: AppColors.primary, fontSize: 14, fontWeight: FontWeight.bold),
                    ),
                  ] else if (_pronunciationMode) ...[
                    Directionality(
                      textDirection: TextDirection.ltr,
                      child: Text(
                        details['word']!,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          color: AppColors.textPrimary,
                          fontSize: 28,
                          fontWeight: FontWeight.w800,
                          fontFamily: AppTheme.fontFamilyEn,
                        ),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      details['meaningAr']!,
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: AppColors.primary, fontSize: 16, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 18),
                    GestureDetector(
                      onTap: () => _togglePronunciation(card, details['word']!),
                      child: Container(
                        width: 84,
                        height: 84,
                        decoration: BoxDecoration(
                          color: _isPronouncing ? AppColors.error : AppColors.primary,
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          _isPronouncing ? Icons.stop_rounded : Icons.mic_rounded,
                          color: AppColors.background,
                          size: 38,
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      _isPronouncing
                          ? 'كايسمع... قول الكلمة'
                          : (_pronunciationStatus == null
                              ? 'دوس على الميكروفون وقول الكلمة'
                              : _pronunciationStatus == ReadingWordStatus.correct
                                  ? 'نطق صحيح ✓'
                                  : _pronunciationStatus == ReadingWordStatus.uncertain
                                      ? 'قريبة — تحسب مقبولة'
                                      : 'ما تعرفاتش — عاود'),
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: _pronunciationStatus == null
                            ? AppColors.textSecondary
                            : _pronunciationStatus == ReadingWordStatus.correct
                                ? AppColors.primary
                                : _pronunciationStatus == ReadingWordStatus.uncertain
                                    ? AppColors.accentAmber
                                    : AppColors.error,
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    if (_heardWord.isNotEmpty) ...[
                      const SizedBox(height: 6),
                      Directionality(
                        textDirection: TextDirection.ltr,
                        child: Text(
                          'سمعنا: $_heardWord',
                          textAlign: TextAlign.center,
                          style: const TextStyle(color: AppColors.textSecondary, fontSize: 11),
                        ),
                      ),
                    ],
                  ] else if (_listeningMode) ...[
                    // بطاقة استماع: تسمع الكلمة وتكتبها، بلا صورة وبلا معنى قبل الجواب.
                    TextButton.icon(
                      onPressed: () => _speakWord(details['word']!),
                      icon: const Icon(Icons.volume_up_rounded, color: AppColors.primary, size: 30),
                      label: const Text(
                        'اسمع الكلمة',
                        style: TextStyle(
                          color: AppColors.primary,
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      style: TextButton.styleFrom(
                        backgroundColor: AppColors.background,
                        padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 16),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      _isFlipped ? details['meaningAr']! : 'سمع، من بعد كتب اللي سمعت',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: _isFlipped ? AppColors.primary : AppColors.textSecondary,
                        fontSize: _isFlipped ? 18 : 11.5,
                        fontWeight: _isFlipped ? FontWeight.bold : FontWeight.normal,
                      ),
                    ),
                  ] else ...[
                    // صورة الكلمة (صورة مرفقة إن وُجدت، وإلا رسم إيموجي يعمل بلا إنترنت)
                    _buildWordPicture(details, size: _isFlipped ? 72 : 110),
                    const SizedBox(height: 14),

                    // الاسم بالعربية (السؤال)
                    Text(
                      details['meaningAr']!,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: AppColors.primary,
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                  const SizedBox(height: 16),

                  if (!_isFlipped) ...[
                    if (_needsAnswer)
                      const Padding(
                        padding: EdgeInsets.only(bottom: 8),
                        child: Text(
                          'كتب الكلمة بالإنجليزية قبل ما تقلب البطاقة.',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: AppColors.accentAmber,
                            fontSize: 11.5,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    Directionality(
                      textDirection: TextDirection.ltr,
                      child: TextField(
                        controller: _typed,
                        textAlign: TextAlign.center,
                        autocorrect: false,
                        enableSuggestions: false,
                        textInputAction: TextInputAction.done,
                        onSubmitted: (_) => _flipCard(),
                        style: const TextStyle(
                          color: AppColors.textPrimary,
                          fontSize: 20,
                          fontFamily: AppTheme.fontFamilyEn,
                        ),
                        decoration: InputDecoration(
                          hintText: 'اكتب الكلمة بالإنجليزية',
                          hintStyle: const TextStyle(color: AppColors.textSecondary, fontSize: 13),
                          filled: true,
                          fillColor: AppColors.background,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(14),
                            borderSide: const BorderSide(color: AppColors.border),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        foregroundColor: AppColors.background,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                      ),
                      onPressed: _flipCard,
                      child: const Text(
                        'تحقق من الإجابة',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ),
                  ] else ...[
                    if (_typed.text.trim().isEmpty)
                      const Padding(
                        padding: EdgeInsets.only(bottom: 8),
                        child: Text(
                          'ما كتبتيش الجواب. الاسترجاع الفعلي (تكتب من ذاكرتك) أقوى من التعرف على الكلمة.',
                          textAlign: TextAlign.center,
                          style: TextStyle(color: AppColors.accentAmber, fontSize: 10.5, height: 1.4),
                        ),
                      ),
                    if (_typed.text.trim().isNotEmpty)
                      Container(
                        margin: const EdgeInsets.only(bottom: 10),
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                        decoration: BoxDecoration(
                          color: AppColors.background,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: _isTypedCorrect(details['word']!, _typed.text)
                                ? AppColors.primary
                                : AppColors.error,
                          ),
                        ),
                        child: Column(
                          children: [
                            Directionality(
                              textDirection: TextDirection.ltr,
                              child: Text(
                                _isTypedCorrect(details['word']!, _typed.text)
                                    ? '✓ ${_typed.text.trim()}'
                                    : '✗ ${_typed.text.trim()}',
                                style: TextStyle(
                                  color: _isTypedCorrect(details['word']!, _typed.text)
                                      ? AppColors.primary
                                      : AppColors.error,
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                            if (!_isTypedCorrect(details['word']!, _typed.text)) ...[
                              const SizedBox(height: 4),
                              Directionality(
                                textDirection: TextDirection.ltr,
                                child: Text(
                                  'الصحيح: ${details['word']!}',
                                  style: const TextStyle(
                                    color: AppColors.primary,
                                    fontSize: 14,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Flexible(
                          child: Directionality(
                            textDirection: TextDirection.ltr,
                            child: Text(
                              details['word']!,
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                color: AppColors.textPrimary,
                                fontSize: 28,
                                fontWeight: FontWeight.w800,
                                fontFamily: AppTheme.fontFamilyEn,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        IconButton(
                          onPressed: () => _speakWord(details['word']!),
                          icon: const Icon(Icons.volume_up_rounded, color: AppColors.primary, size: 24),
                          style: IconButton.styleFrom(backgroundColor: AppColors.background),
                        ),
                      ],
                    ),
                    if (details['phonetic']!.isNotEmpty) ...[
                      const SizedBox(height: 6),
                      Text(
                        pronunciationAr(details['phonetic']!),
                        style: AppTypography.pronunciation.copyWith(fontSize: 14),
                      ),
                    ],
                    if (details['exampleEn']!.isNotEmpty) ...[
                      const SizedBox(height: 12),
                      Directionality(
                        textDirection: TextDirection.ltr,
                        child: Text(
                          '"${details['exampleEn']!}"',
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            color: AppColors.textPrimary,
                            fontSize: 13,
                            fontFamily: AppTheme.fontFamilyEn,
                          ),
                        ),
                      ),
                    ],
                    const SizedBox(height: 8),
                    Text(
                      'حالة الإتقان: ${mastery.titleAr}',
                      style: const TextStyle(color: AppColors.textSecondary, fontSize: 11),
                    ),
                  ],
                  const SizedBox(height: 18),

                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        _isFlipped ? Icons.visibility_off_rounded : Icons.touch_app_rounded,
                        color: AppColors.primary,
                        size: 16,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        _isFlipped ? 'إخفاء الإجابة' : 'اكتب ثم اقلب البطاقة',
                        style: const TextStyle(color: AppColors.primary, fontSize: 11, fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 16),

        // أزرار التقييم المربوطة بمحرك لايتنر
        Row(
          children: [
            Expanded(
              child: OutlinedButton(
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.error,
                  side: const BorderSide(color: AppColors.error),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
                onPressed: () => _handleReview(card, false),
                child: const Text(
                  'نسيتها (صندوق 1)',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: AppColors.background,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
                onPressed: () => _confirmPromotion(card, details['word']!),
                child: const Text(
                  'تذكرتها (ترقية)',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
