import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/services/weekly_review_quiz_service.dart';
import '../../core/theme/app_theme.dart';
import '../providers/leitner_provider.dart';
import '../providers/session_provider.dart';
import '../widgets/custom_top_bar.dart';

/// اختبار الأسبوع: قياس قصير للاحتفاظ بالكلمات اللي تراجعت فآخر 7 أيام.
///
/// هاد الاختبار قياس ماشي مراجعة: ما كيبدلش مواعيد المراجعة المتباعدة.
class WeeklyReviewQuizScreen extends ConsumerStatefulWidget {
  const WeeklyReviewQuizScreen({super.key});

  @override
  ConsumerState<WeeklyReviewQuizScreen> createState() => _WeeklyReviewQuizScreenState();
}

class _WeeklyReviewQuizScreenState extends ConsumerState<WeeklyReviewQuizScreen> {
  List<WeeklyQuizQuestion> _questions = const [];
  final Map<int, int> _answers = <int, int>{};
  int _index = 0;
  bool _finished = false;

  /// آخر محاولة محفوظة (إلا كانت). كاتمنع إعادة الاختبار نيشان بعد كشف الأجوبة.
  WeeklyQuizAttempt? _lastAttempt;
  bool _loadingAttempt = true;

  @override
  void initState() {
    super.initState();
    final cards = ref.read(leitnerProvider).cards.values;
    _questions = WeeklyReviewQuizService.build(cards);
    _loadLastAttempt();
  }

  String get _userId => ref.read(sessionProvider).profile?.userId ?? 'local';

  Future<void> _loadLastAttempt() async {
    final attempt = await WeeklyReviewQuizService.lastAttempt(_userId);
    if (!mounted) return;
    setState(() {
      _lastAttempt = attempt;
      _loadingAttempt = false;
    });
  }

  bool get _locked =>
      _lastAttempt != null && !WeeklyReviewQuizService.canRetake(_lastAttempt);

  int get _score {
    var score = 0;
    for (var i = 0; i < _questions.length; i++) {
      if (_answers[i] == _questions[i].correctIndex) score++;
    }
    return score;
  }

  void _choose(int option) {
    setState(() {
      _answers[_index] = option;
      if (_index + 1 >= _questions.length) {
        _finished = true;
      } else {
        _index++;
      }
    });
    if (_finished) {
      _recordAttempt();
    }
  }

  /// كنسجلو النتيجة مرة وحدة فآخر الاختبار، باش تبقى وما تتنساش،
  /// وما يبقاش ممكن يتعاود نيشان.
  Future<void> _recordAttempt() async {
    final attempt = WeeklyQuizAttempt(
      at: DateTime.now(),
      score: _score,
      total: _questions.length,
    );
    await WeeklyReviewQuizService.saveAttempt(_userId, attempt);
    if (!mounted) return;
    setState(() => _lastAttempt = attempt);
  }

  void _restart() {
    if (_locked) return;
    setState(() {
      _answers.clear();
      _index = 0;
      _finished = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: CustomTopBar(
        onMenuPressed: () {
          if (Navigator.of(context).canPop()) {
            context.pop();
          } else {
            context.go('/home');
          }
        },
        onRefreshPressed: () {},
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: _questions.isEmpty
              ? const _EmptyQuiz()
              : (_loadingAttempt
                  ? const Center(child: CircularProgressIndicator())
                  : (_locked && !_finished
                      ? _buildLockedResult()
                      : (_finished ? _buildResult() : _buildQuestion()))),
        ),
      ),
    );
  }

  Widget _buildQuestion() {
    final question = _questions[_index];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'اختبار الأسبوع',
          style: const TextStyle(
            color: AppColors.textPrimary,
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          'سؤال ${_index + 1} من ${_questions.length}',
          style: const TextStyle(color: AppColors.textSecondary, fontSize: 11),
        ),
        const SizedBox(height: 16),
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
              const Text(
                'شنو الكلمة الإنجليزية اللي كتعني:',
                style: TextStyle(color: AppColors.textSecondary, fontSize: 11),
              ),
              const SizedBox(height: 8),
              Text(
                question.promptAr,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: AppColors.primary,
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        for (var i = 0; i < question.options.length; i++)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: InkWell(
              borderRadius: BorderRadius.circular(12),
              onTap: () => _choose(i),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.border),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.circle_outlined,
                        size: 14, color: AppColors.textSecondary),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        question.options[i],
                        textDirection: TextDirection.ltr,
                        style: const TextStyle(
                          color: AppColors.textPrimary,
                          fontSize: 14,
                          fontFamily: AppTypography.fontLatin,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }

  /// كاتبان ملي يكون اختبار مسجل قريب: النتيجة كتبقى، والإعادة مسدودة مؤقتاً.
  Widget _buildLockedResult() {
    final attempt = _lastAttempt!;
    return ListView(
      children: [
        const Text(
          'اختبار الأسبوع',
          style: TextStyle(
            color: AppColors.textPrimary,
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: AppColors.border),
          ),
          child: Column(
            children: [
              Text(
                '${attempt.score} / ${attempt.total}',
                style: const TextStyle(
                  color: AppColors.primary,
                  fontSize: 30,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 6),
              const Text(
                'هاد نتيجة آخر اختبار. باش النتيجة تبقى ذات معنى، ما كاينش إعادة '
                'نيشان من بعد ما تتكشف الأجوبة: الاختبار كيتفتح من بعد 20 ساعة.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 12,
                  height: 1.5,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildResult() {
    final total = _questions.length;
    final percent = total == 0 ? 0 : ((_score / total) * 100).round();
    final message = percent >= 80
        ? 'الاحتفاظ مزيان: الكلمات بقاو معاك من بعد أسبوع.'
        : (percent >= 50
            ? 'متوسط: شي كلمات محتاجة مراجعة زايدة هاد السيمانة.'
            : 'ضعيف: عاود راجع الكلمات اللي غلطتي فيهم، ومن بعد عاود الاختبار.');

    return ListView(
      children: [
        const Text(
          'مؤشر الاحتفاظ (تقريبي)',
          style: TextStyle(
            color: AppColors.textPrimary,
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: AppColors.borderTurquoise),
          ),
          child: Column(
            children: [
              Text(
                '$_score / $total',
                style: const TextStyle(
                  color: AppColors.primary,
                  fontSize: 30,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                message,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 12,
                  height: 1.5,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        for (var i = 0; i < _questions.length; i++)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: _ResultRow(
              question: _questions[i],
              selected: _answers[i],
            ),
          ),
        const SizedBox(height: 6),
        const Text(
          'مؤشر تقريبي: مبني على أسئلة من الكلمات اللي مرّيتي عليها هاد السيمانة. '
          'ما كيبدلش مواعيد المراجعة المتباعدة، وما كايتحسبش كإتقان فالخطة.',
          textAlign: TextAlign.center,
          style: TextStyle(color: AppColors.textMuted, fontSize: 10.5),
        ),
        const SizedBox(height: 14),
        SizedBox(
          height: 46,
          child: ElevatedButton(
            onPressed: _locked ? null : _restart,
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: AppColors.background,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
            ),
            child: Text(
              _locked ? 'الاختبار كيتفتح من بعد 20 ساعة' : 'عاود الاختبار',
              style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold),
            ),
          ),
        ),
      ],
    );
  }
}

class _ResultRow extends StatelessWidget {
  const _ResultRow({required this.question, required this.selected});

  final WeeklyQuizQuestion question;
  final int? selected;

  @override
  Widget build(BuildContext context) {
    final right = selected == question.correctIndex;
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: right ? AppColors.borderTurquoise : AppColors.border),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            right ? Icons.check_circle_rounded : Icons.cancel_rounded,
            color: right ? AppColors.primary : AppColors.error,
            size: 16,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  question.promptAr,
                  style: const TextStyle(color: AppColors.textPrimary, fontSize: 12),
                ),
                const SizedBox(height: 4),
                Text(
                  right
                      ? question.correctAnswer
                      : 'الصح: ${question.correctAnswer}'
                          '${selected == null ? '' : ' • جوابك: ${question.options[selected!]}'}',
                  textDirection: TextDirection.ltr,
                  style: TextStyle(
                    color: right ? AppColors.textSecondary : AppColors.error,
                    fontSize: 12,
                    fontFamily: AppTypography.fontLatin,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _EmptyQuiz extends StatelessWidget {
  const _EmptyQuiz();

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Padding(
        padding: EdgeInsets.all(24),
        child: Text(
          'ما كايناش كلمات كافية باش نديرو اختبار الأسبوع.\n'
          'بدا درس وراجع شوية كلمات، ومن بعد ارجع هنا.',
          textAlign: TextAlign.center,
          style: TextStyle(color: AppColors.textSecondary, fontSize: 12, height: 1.6),
        ),
      ),
    );
  }
}
