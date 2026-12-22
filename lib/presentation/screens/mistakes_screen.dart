import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/services/mistake_report_service.dart';
import '../../core/theme/app_theme.dart';
import '../providers/leitner_provider.dart';
import '../widgets/custom_top_bar.dart';

/// صفحة «شنو كنغلط فيه»: تجميع الكلمات اللي غلط فيهم المتعلم (من بطاقات
/// المراجعة الحقيقية)، ودرس تدريب قصير عليهم.
///
/// كل غلطة كتجي من `failureCount` مسجل، ما كاين حتى تخمين.
class MistakesScreen extends ConsumerStatefulWidget {
  const MistakesScreen({super.key});

  @override
  ConsumerState<MistakesScreen> createState() => _MistakesScreenState();
}

class _MistakesScreenState extends ConsumerState<MistakesScreen> {
  /// الكلمات اللي بدينا بيهم التدريب (كنثبتوهم باش الترتيب ما يتبدلش وسط الدرس).
  List<MistakeEntry> _queue = const [];
  bool _practicing = false;
  int _index = 0;
  int? _selected;
  int _correct = 0;
  bool _finished = false;

  @override
  Widget build(BuildContext context) {
    final leitner = ref.watch(leitnerProvider);
    final entries = MistakeReportService.build(leitner.cards.values);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: CustomTopBar(
        title: 'شنو كنغلط فيه',
        onMenuPressed: () {
          if (Navigator.of(context).canPop()) {
            Navigator.of(context).pop();
          } else {
            context.go('/plan-dashboard');
          }
        },
      ),
      body: SafeArea(
        child: leitner.isLoaded == false
            ? const Center(child: CircularProgressIndicator(color: AppColors.primary))
            : entries.isEmpty
                ? _emptyState()
                : _practicing
                    ? _buildPractice(_queue.isEmpty ? entries : _queue)
                    : _buildList(entries),
      ),
    );
  }

  Widget _emptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.verified_rounded, color: AppColors.primary, size: 44),
            const SizedBox(height: 10),
            Text(
              'ما كاين حتى غلطة مسجلة دابا',
              style: AppTypography.subtitle.copyWith(color: AppColors.textPrimary),
            ),
            const SizedBox(height: 6),
            Text(
              'من بعد كل مراجعة، الكلمات اللي كتغلط فيها كتتجمع هنا باش تعاودها.',
              textAlign: TextAlign.center,
              style: AppTypography.caption.copyWith(color: AppColors.textSecondary),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildList(List<MistakeEntry> entries) {
    final focus = MistakeReportService.focusCount(entries);
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
      children: [
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(AppDimens.radiusCard),
            border: Border.all(color: AppColors.borderTurquoise),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '${entries.length} كلمة غلطت فيها، منها $focus محتاجة تركيز',
                style: AppTypography.body.copyWith(
                  color: AppColors.textPrimary,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                'هادي الكلمات اللي تراكمت فيهم الأخطاء فمراجعتك. درس قصير عليهم كيثبتهم قبل ما ينساو.',
                style: AppTypography.caption.copyWith(color: AppColors.textSecondary, height: 1.5),
              ),
              const SizedBox(height: 10),
              SizedBox(
                width: double.infinity,
                height: 44,
                child: ElevatedButton.icon(
                  onPressed: () => setState(() {
                    _queue = entries;
                    _practicing = true;
                    _index = 0;
                    _selected = null;
                    _correct = 0;
                    _finished = false;
                  }),
                  icon: const Icon(Icons.fitness_center_rounded, size: 18),
                  label: const Text('درس تدريب على الأخطاء'),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        for (final entry in entries) ...[
          _entryTile(entry),
          const SizedBox(height: 8),
        ],
      ],
    );
  }

  Widget _entryTile(MistakeEntry entry) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppDimens.radiusCard),
        border: Border.all(
          color: entry.needsFocus ? AppColors.borderTurquoise : AppColors.border,
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  entry.wordEn,
                  textDirection: TextDirection.ltr,
                  style: AppTypography.body.copyWith(
                    color: AppColors.textPrimary,
                    fontFamily: AppTypography.fontLatin,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  entry.meaningAr,
                  style: AppTypography.caption.copyWith(color: AppColors.textSecondary),
                ),
              ],
            ),
          ),
          Text(
            '${entry.failures} ${entry.failures == 1 ? 'غلطة' : 'غلطات'}',
            style: AppTypography.caption.copyWith(
              color: entry.needsFocus ? AppColors.accentAmber : AppColors.textMuted,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPractice(List<MistakeEntry> entries) {
    if (_finished) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.stars_rounded, color: AppColors.primary, size: 46),
              const SizedBox(height: 10),
              Text(
                'سالي التدريب: $_correct من ${entries.length}',
                style: AppTypography.subtitle.copyWith(color: AppColors.textPrimary),
              ),
              const SizedBox(height: 6),
              Text(
                'الكلمات اللي غلطت فيها تعاودو، والنتيجة تحدثات فجدول المراجعة.',
                textAlign: TextAlign.center,
                style: AppTypography.caption.copyWith(color: AppColors.textSecondary),
              ),
              const SizedBox(height: 16),
              SizedBox(
                height: 46,
                child: ElevatedButton(
                  onPressed: () => setState(() => _practicing = false),
                  child: const Text('رجع للائحة'),
                ),
              ),
            ],
          ),
        ),
      );
    }

    final entry = entries[_index];
    final options = _optionsFor(entries, entry);
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
      children: [
        Text(
          'سؤال ${_index + 1} من ${entries.length}',
          style: AppTypography.caption.copyWith(color: AppColors.textSecondary),
        ),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(AppDimens.radiusCard),
            border: Border.all(color: AppColors.border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'شنو معنى «${entry.wordEn}»؟',
                style: AppTypography.subtitle.copyWith(
                  color: AppColors.textPrimary,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 12),
              for (var i = 0; i < options.length; i++)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: _optionTile(entry, options[i], i, options),
                ),
            ],
          ),
        ),
        if (_selected != null) ...[
          const SizedBox(height: 12),
          SizedBox(
            height: 46,
            child: ElevatedButton(
              onPressed: _next,
              child: Text(_index + 1 < entries.length ? 'اللي بعدو' : 'سالي'),
            ),
          ),
        ],
      ],
    );
  }

  /// اختيارات السؤال: المعنى الصحيح + 3 معاني من باقي الأخطاء (ولا من الفهرس).
  List<String> _optionsFor(List<MistakeEntry> entries, MistakeEntry entry) {
    final options = <String>[entry.meaningAr];
    for (final other in entries) {
      if (options.length >= 4) break;
      if (other.meaningAr == entry.meaningAr) continue;
      if (options.contains(other.meaningAr)) continue;
      options.add(other.meaningAr);
    }
    // ترتيب ثابت بالنسبة للسؤال: الجواب الصحيح كيدور بين البلايص.
    final shift = _index % options.length;
    final rotated = <String>[...options.sublist(shift), ...options.sublist(0, shift)];
    return rotated;
  }

  Widget _optionTile(MistakeEntry entry, String option, int index, List<String> options) {
    final chosen = _selected;
    final isCorrect = option == entry.meaningAr;
    var border = AppColors.border;
    var color = AppColors.textPrimary;
    if (chosen != null) {
      if (isCorrect) {
        border = AppColors.primary;
        color = AppColors.primary;
      } else if (chosen == index) {
        border = AppColors.error;
        color = AppColors.error;
      }
    }
    return InkWell(
      key: Key('mistake-option-$index'),
      borderRadius: BorderRadius.circular(AppDimens.radiusInput),
      onTap: chosen == null
          ? () {
              setState(() {
                _selected = index;
                if (isCorrect) _correct++;
              });
              ref.read(leitnerProvider.notifier).recordReview(entry.cardId, isCorrect);
            }
          : null,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: AppColors.background,
          borderRadius: BorderRadius.circular(AppDimens.radiusInput),
          border: Border.all(color: border),
        ),
        child: Text(
          option,
          style: AppTypography.body.copyWith(color: color),
        ),
      ),
    );
  }

  void _next() {
    if (_index + 1 >= _queue.length) {
      setState(() => _finished = true);
      return;
    }
    setState(() {
      _index++;
      _selected = null;
    });
  }
}
