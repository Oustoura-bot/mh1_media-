import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../core/services/grammar_progress_service.dart';
import '../../core/theme/app_theme.dart';
import '../../data/datasources/local/content/grammar_data.dart';
import '../../domain/models/grammar_models.dart';
import '../widgets/custom_top_bar.dart';

/// دروس القواعد: 21 درس قصير بالدارجة، كل واحد فيه شرح وأمثلة وتمرين.
///
/// كلشي محلي: بلا إنترنت وبلا أي مفتاح. النتيجة كتتحفظ فالهاتف.
class GrammarScreen extends StatefulWidget {
  const GrammarScreen({super.key});

  @override
  State<GrammarScreen> createState() => _GrammarScreenState();
}

class _GrammarScreenState extends State<GrammarScreen> {
  final GrammarProgressService _progress = const GrammarProgressService();
  Map<String, int> _best = const {};

  @override
  void initState() {
    super.initState();
    _loadProgress();
  }

  Future<void> _loadProgress() async {
    final results = <String, int>{};
    for (final lesson in GrammarData.lessons) {
      final best = await _progress.bestScore(lesson.id);
      if (best != null) results[lesson.id] = best;
    }
    if (!mounted) return;
    setState(() => _best = results);
  }

  @override
  Widget build(BuildContext context) {
    final done = _best.entries
        .where((e) {
          final lesson = GrammarData.findById(e.key);
          return lesson != null && e.value >= lesson.exercises.length;
        })
        .length;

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
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
          children: [
            const Text(
              'دروس القواعد',
              style: TextStyle(
                color: AppColors.textPrimary,
                fontSize: 21,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              '${GrammarData.lessons.length} درس قصير بالدارجة: شرح، أمثلة بصوت، وتمرين فالآخر. '
              'كلشي كيخدم بلا إنترنت.',
              style: const TextStyle(
                color: AppColors.textSecondary,
                fontSize: 12,
                height: 1.6,
              ),
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.borderTurquoise),
              ),
              child: Row(
                children: [
                  const Icon(Icons.school_rounded, color: AppColors.primary, size: 20),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      done == 0
                          ? 'ما زال ما كملتي حتى شي تمرين. بدا بالدرس الأول.'
                          : 'كملتي $done من ${GrammarData.lessons.length} درس بنتيجة كاملة.',
                      style: const TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: 12,
                        height: 1.5,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            for (var i = 0; i < GrammarData.lessons.length; i++) ...[
              _LessonCard(
                index: i + 1,
                lesson: GrammarData.lessons[i],
                best: _best[GrammarData.lessons[i].id],
                onTap: () async {
                  await context.push('/grammar/${GrammarData.lessons[i].id}');
                  if (!mounted) return;
                  await _loadProgress();
                },
              ),
              const SizedBox(height: 10),
            ],
          ],
        ),
      ),
    );
  }
}

class _LessonCard extends StatelessWidget {
  const _LessonCard({
    required this.index,
    required this.lesson,
    required this.best,
    required this.onTap,
  });

  final int index;
  final GrammarLesson lesson;
  final int? best;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final total = lesson.exercises.length;
    final finished = best != null && best! >= total;
    return InkWell(
      borderRadius: BorderRadius.circular(18),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: finished ? AppColors.borderTurquoise : AppColors.border,
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 34,
              height: 34,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: AppColors.primaryTurquoiseGlow,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: AppColors.borderTurquoise),
              ),
              child: Text(
                '$index',
                style: const TextStyle(
                  color: AppColors.primary,
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    lesson.titleAr,
                    style: const TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 13.5,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    lesson.titleEn,
                    style: const TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 10.5,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    lesson.summaryAr,
                    style: const TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 10.5,
                      height: 1.5,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            if (finished)
              const Icon(Icons.check_circle_rounded, color: AppColors.primary, size: 18)
            else if (best != null)
              Text(
                '$best/$total',
                style: const TextStyle(color: AppColors.textSecondary, fontSize: 11),
              )
            else
              const Icon(Icons.chevron_left_rounded, color: AppColors.primary, size: 18),
          ],
        ),
      ),
    );
  }
}
