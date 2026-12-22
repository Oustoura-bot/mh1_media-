import 'package:flutter/material.dart';

import '../../core/services/offline_tts_service.dart';
import '../../core/services/word_lookup_service.dart';
import '../../core/theme/app_theme.dart';

/// نافذة سفلية (bottom sheet) كتعرض معنى الكلمة والصوت ديالها بلا ما تخرج
/// من الشاشة. كتستعمل فالقصص، البودكاست، التصحيح، وأي نص إنجليزي.
Future<void> showWordMeaningSheet(
  BuildContext context, {
  required String rawWord,
  Map<String, String>? glossary,
}) {
  return showModalBottomSheet<void>(
    context: context,
    backgroundColor: AppColors.surface,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(AppDimens.radiusDialog)),
    ),
    builder: (context) => WordMeaningSheet(rawWord: rawWord, glossary: glossary),
  );
}

/// جسم النافذة: الكلمة، النطق، المعنى، مثال، وزر السماع.
class WordMeaningSheet extends StatefulWidget {
  const WordMeaningSheet({super.key, required this.rawWord, this.glossary});

  final String rawWord;
  final Map<String, String>? glossary;

  @override
  State<WordMeaningSheet> createState() => _WordMeaningSheetState();
}

class _WordMeaningSheetState extends State<WordMeaningSheet> {
  final OfflineTtsService _tts = OfflineTtsService();
  late final String _word;
  late final WordMeaning? _meaning;

  @override
  void initState() {
    super.initState();
    _meaning = WordLookupService.lookup(widget.rawWord, glossary: widget.glossary);
    _word = _meaning?.word ?? WordLookupService.normalize(widget.rawWord);
  }

  @override
  void dispose() {
    _tts.stop();
    super.dispose();
  }

  Future<void> _speak() async {
    if (_word.isEmpty) return;
    try {
      await _tts.speak(_word);
    } catch (_) {
      // بلا محرك نطق: النافذة كتبقى تخدم بالمعنى.
    }
  }

  @override
  Widget build(BuildContext context) {
    final meaning = _meaning;
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    _word.isEmpty ? widget.rawWord : _word,
                    textDirection: TextDirection.ltr,
                    style: AppTypography.title.copyWith(
                      fontFamily: AppTypography.fontLatin,
                      color: AppColors.textPrimary,
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                IconButton(
                  key: const Key('word-sheet-audio'),
                  onPressed: _speak,
                  icon: const Icon(Icons.volume_up_rounded, color: AppColors.primary),
                  tooltip: 'سمع الكلمة',
                ),
              ],
            ),
            if (meaning != null && meaning.hasPhonetic) ...[
              Text(
                meaning.phonetic,
                textDirection: TextDirection.ltr,
                style: AppTypography.pronunciation.copyWith(
                  color: AppColors.textSecondary,
                  fontSize: 13,
                ),
              ),
              const SizedBox(height: 8),
            ] else
              const SizedBox(height: 4),
            Text(
              meaning?.meaningAr ?? 'ما لقيناش هاد الكلمة فقاموس التطبيق. سمعها وقدّر معناها من السياق.',
              style: AppTypography.subtitle.copyWith(
                color: meaning == null ? AppColors.textSecondary : AppColors.primary,
                fontWeight: FontWeight.w700,
                height: 1.45,
              ),
            ),
            if (meaning != null && meaning.hasExample) ...[
              const SizedBox(height: 10),
              Text(
                meaning.exampleEn,
                textDirection: TextDirection.ltr,
                style: AppTypography.body.copyWith(
                  fontFamily: AppTypography.fontLatin,
                  color: AppColors.textSecondary,
                  height: 1.5,
                ),
              ),
            ],
            if (meaning != null && meaning.fromStoryGlossary) ...[
              const SizedBox(height: 8),
              Text(
                'المعنى من ترجمة هاد القصة.',
                style: AppTypography.caption.copyWith(color: AppColors.textMuted),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
