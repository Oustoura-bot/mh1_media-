import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/services/lesson_lookup.dart';

import '../../core/services/production_exercise_service.dart';
import '../../core/theme/app_theme.dart';
import '../../data/datasources/local/content/comprehensive_curriculum_data.dart';
import '../../domain/models/session_models.dart';
import '../../core/services/supabase_account_store.dart';
import '../../core/services/supabase_auth_client.dart';
import '../../data/providers/database_provider.dart';
import '../../data/providers/production_progress_provider.dart';
import '../../data/repositories/supabase_progress_sync.dart';
import '../providers/selected_lesson_provider.dart';
import '../providers/session_provider.dart';
import '../widgets/custom_top_bar.dart';

/// تدريب الإنتاج: المتعلم كيكتب جملة من عندو (ماشي كيختار من خيارات)،
/// والتصحيح كيتم محلياً بقواعد ثابتة بلا إنترنت وبلا أي مساعد سحابي.
class ProductionPracticeScreen extends ConsumerStatefulWidget {
  const ProductionPracticeScreen({super.key});

  @override
  ConsumerState<ProductionPracticeScreen> createState() =>
      _ProductionPracticeScreenState();
}

class _ProductionPracticeScreenState
    extends ConsumerState<ProductionPracticeScreen> {
  final TextEditingController _controller = TextEditingController();

  List<ProductionPrompt> _prompts = const [];
  int _promptIndex = 0;
  ProductionFeedback? _feedback;
  String _lessonId = '';
  bool _saved = false;

  @override
  void initState() {
    super.initState();
    final id = ref.read(selectedLessonIdProvider);
    final lesson = (id != null
            ? LessonLookup.findById(id)
            : null) ??
        ComprehensiveCurriculumData.allLessons.first;
    _lessonId = lesson.id;
    _prompts = ProductionExerciseService.promptsForLesson(lesson);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_prompts.isEmpty) return;
    final feedback = ProductionExerciseService.evaluate(
      prompt: _prompts[_promptIndex],
      answer: _controller.text,
    );
    setState(() {
      _feedback = feedback;
      _saved = false;
    });
    await _saveAttempt(feedback);
  }

  /// كنسجلو المحاولة فقاعدة البيانات المحلية باش النتيجة ما تضيعش.
  Future<void> _saveAttempt(ProductionFeedback feedback) async {
    final profile = ref.read(sessionProvider).profile;
    if (profile == null || _lessonId.isEmpty) {
      return;
    }
    try {
      await ref.read(productionProgressRepositoryProvider).recordAttempt(
            userId: profile.userId,
            lessonId: _lessonId,
            dayNumber: _dayNumber(profile),
            score: feedback.score,
          );
      if (mounted) {
        setState(() => _saved = true);
      }
      await _pushToAccount(profile.userId);
    } catch (_) {
      // الحفظ المحلي ما كيمنعش التصحيح يبان على الشاشة.
    }
  }

  /// إلا كان المستخدم داخل بحساب سحابي، كنرفعو التقدم دغيا.
  /// بلا إنترنت ولا بلا حساب، كل شي كيبقى محلي وما كيتوقفش.
  Future<void> _pushToAccount(String userId) async {
    final account = await SupabaseAccountStore.load();
    final client = SupabaseAuthClient.instance;
    if (account == null || !client.isEnabled) {
      return;
    }
    try {
      final db = await DatabaseManager.instance.databaseAsync;
      await SupabaseProgressSync(db, client: client)
          .push(account: account, userId: userId);
    } catch (_) {
      // كيبقى فقاعدة البيانات المحلية، والمزامنة كتعاود فالدخول الجاي.
    }
  }

  int _dayNumber(LocalUserProfile profile) {
    final start = profile.planStartedAt;
    if (start == null) {
      return 1;
    }
    final days = DateTime.now().difference(start).inDays + 1;
    return days < 1 ? 1 : days;
  }

  void _nextPrompt() {
    if (_prompts.isEmpty) return;
    setState(() {
      _promptIndex = (_promptIndex + 1) % _prompts.length;
      _feedback = null;
      _saved = false;
      _controller.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    final prompt = _prompts.isEmpty ? null : _prompts[_promptIndex];

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: CustomTopBar(
        onMenuPressed: () {
          if (Navigator.of(context).canPop()) {
            Navigator.of(context).pop();
          }
        },
        onRefreshPressed: () => setState(() {
          _feedback = null;
          _controller.clear();
        }),
      ),
      body: SafeArea(
        child: prompt == null
            ? const Center(
                child: Text(
                  'ما كاينش تمرين إنتاج لهذا الدرس.',
                  style: TextStyle(color: AppColors.textSecondary),
                ),
              )
            : ListView(
                padding: const EdgeInsets.all(18),
                children: [
                  const Text(
                    'تدريب الإنتاج • Production Practice',
                    style: TextStyle(
                      color: AppColors.textWhite,
                      fontSize: 18,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'كتب جملة من عندك. التصحيح كيتم فالهاتف بقواعد ثابتة، بلا إنترنت.',
                    style: TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 12,
                      height: 1.45,
                    ),
                  ),
                  const SizedBox(height: 14),
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          prompt.instructionAr,
                          style: const TextStyle(
                            color: AppColors.textWhite,
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            height: 1.5,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          prompt.situationAr,
                          style: const TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: 12,
                            height: 1.45,
                          ),
                        ),
                        if (prompt.checklistAr.isNotEmpty) ...[
                          const SizedBox(height: 10),
                          for (final item in prompt.checklistAr)
                            Padding(
                              padding: const EdgeInsets.only(bottom: 4),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Icon(Icons.check_circle_outline_rounded,
                                      color: AppColors.primary, size: 14),
                                  const SizedBox(width: 6),
                                  Expanded(
                                    child: Text(
                                      item,
                                      style: const TextStyle(
                                        color: AppColors.textSecondary,
                                        fontSize: 11.5,
                                        height: 1.4,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _controller,
                    minLines: 2,
                    maxLines: 4,
                    textDirection: TextDirection.ltr,
                    style: const TextStyle(
                      color: AppColors.textWhite,
                      fontSize: 14,
                      fontFamily: AppTypography.fontLatin,
                    ),
                    decoration: InputDecoration(
                      hintText: 'Write your sentence in English...',
                      hintStyle: const TextStyle(
                        color: AppColors.textMuted,
                        fontSize: 12,
                      ),
                      filled: true,
                      fillColor: AppColors.surface,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide: const BorderSide(color: AppColors.border),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide: const BorderSide(color: AppColors.border),
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: ElevatedButton(
                          onPressed: _submit,
                          child: const Text('صحّح جملتي'),
                        ),
                      ),
                      const SizedBox(width: 8),
                      OutlinedButton(
                        onPressed: _nextPrompt,
                        child: const Text('تمرين آخر'),
                      ),
                    ],
                  ),
                  if (_feedback != null) ...[
                    const SizedBox(height: 14),
                    if (_saved)
                      const Padding(
                        padding: EdgeInsets.only(bottom: 8),
                        child: Text(
                          'تحفظت النتيجة فالتقدم ديالك.',
                          style: TextStyle(
                            color: AppColors.primaryTurquoise,
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    _buildFeedback(_feedback!),
                  ],
                  const SizedBox(height: 12),
                  const Text(
                    ProductionExerciseService.disclaimerAr,
                    style: TextStyle(
                      color: AppColors.textMuted,
                      fontSize: 11,
                      height: 1.4,
                    ),
                  ),
                ],
              ),
      ),
    );
  }

  Widget _buildFeedback(ProductionFeedback feedback) {
    final percent = (feedback.score * 100).round();
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.primaryTurquoise),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Text(
                'التصحيح المحلي',
                style: TextStyle(
                  color: AppColors.primaryTurquoise,
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const Spacer(),
              Text(
                '$percent%',
                style: const TextStyle(
                  color: AppColors.primaryTurquoise,
                  fontSize: 14,
                  fontWeight: FontWeight.w800,
                  fontFamily: AppTypography.fontLatin,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            feedback.summaryAr,
            style: const TextStyle(
              color: AppColors.textWhite,
              fontSize: 12,
              fontWeight: FontWeight.bold,
              height: 1.45,
            ),
          ),
          const SizedBox(height: 10),
          for (final check in feedback.checks)
            Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    check.passed
                        ? Icons.check_circle_rounded
                        : Icons.error_outline_rounded,
                    color: check.passed
                        ? AppColors.primaryTurquoise
                        : const Color(0xFFFFB020),
                    size: 16,
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          check.labelAr,
                          style: const TextStyle(
                            color: AppColors.textWhite,
                            fontSize: 12,
                            height: 1.4,
                          ),
                        ),
                        if (check.hintAr != null)
                          Text(
                            check.hintAr!,
                            style: const TextStyle(
                              color: AppColors.textSecondary,
                              fontSize: 11,
                              height: 1.4,
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          if (feedback.correctedSentence.isNotEmpty) ...[
            const SizedBox(height: 8),
            const Text(
              'الجملة بعد التصحيح الميكانيكي:',
              style: TextStyle(color: AppColors.textSecondary, fontSize: 11),
            ),
            const SizedBox(height: 4),
            Directionality(
              textDirection: TextDirection.ltr,
              child: Text(
                feedback.correctedSentence,
                style: const TextStyle(
                  color: AppColors.primaryTurquoise,
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                  fontFamily: AppTypography.fontLatin,
                  height: 1.5,
                ),
              ),
            ),
          ],
          if (feedback.sampleAnswers.isNotEmpty) ...[
            const SizedBox(height: 10),
            const Text(
              'أمثلة من الدرس:',
              style: TextStyle(color: AppColors.textSecondary, fontSize: 11),
            ),
            const SizedBox(height: 4),
            for (final sample in feedback.sampleAnswers)
              Directionality(
                textDirection: TextDirection.ltr,
                child: Padding(
                  padding: const EdgeInsets.only(bottom: 3),
                  child: Text(
                    '• $sample',
                    style: const TextStyle(
                      color: AppColors.textWhite,
                      fontSize: 12,
                      fontFamily: AppTypography.fontLatin,
                      height: 1.4,
                    ),
                  ),
                ),
              ),
          ],
        ],
      ),
    );
  }
}
