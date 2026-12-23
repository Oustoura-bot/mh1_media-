import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';
import 'word_meaning_sheet.dart';

/// نص إنجليزي كل كلمة فيه قابلة للضغط: الضغط كيحل نافذة المعنى والصوت
/// فبلاصتو، بلا ما يخرج المتعلم من الشاشة.
///
/// كنستعملو `Wrap` ماشي `RichText`: كل كلمة كتولى عنصر بوحدو، فالضغط
/// كيبان واضح وكيخدم بنفس الشكل فكل الشاشات (قصص، بودكاست، تصحيح).
class TappableEnglishText extends StatelessWidget {
  const TappableEnglishText({
    super.key,
    required this.text,
    this.style,
    this.glossary,
    this.textAlign = WrapAlignment.start,
    this.runSpacing = 2,
    this.tapKeyPrefix,
    this.onWordTap,
  });

  final String text;
  final TextStyle? style;

  /// ترجمة خاصة بالشاشة (بحال ترجمة القصة)، كتاخد الأولوية على فهرس المنهج.
  final Map<String, String>? glossary;
  final WrapAlignment textAlign;
  final double runSpacing;

  /// بادئة مفتاح للاختبارات (مثلا `story-word`).
  final String? tapKeyPrefix;

  /// إلا تعطا، الضغط كيمشي ليه (بحال شاشة القصة اللي كتسجل آخر كلمة).
  /// إلا ما تعطاش، كنحلو نافذة المعنى والصوت بأنفسنا.
  final ValueChanged<String>? onWordTap;

  @override
  Widget build(BuildContext context) {
    final words = text.split(RegExp(r'\s+'));
    final wordStyle = style ??
        AppTypography.body.copyWith(
          fontFamily: AppTypography.fontLatin,
          color: AppColors.textPrimary,
          height: 1.5,
        );

    return Wrap(
      spacing: 0,
      runSpacing: runSpacing,
      alignment: textAlign,
      // النص الإنجليزي كيتقرا من اليسار لليمين واخا الصفحة RTL.
      textDirection: TextDirection.ltr,
      children: [
        for (var index = 0; index < words.length; index++)
          if (words[index].isEmpty)
            const SizedBox.shrink()
          else
            InkWell(
              key: tapKeyPrefix == null ? null : Key('$tapKeyPrefix-$index'),
              onTap: () {
                final handler = onWordTap;
                if (handler != null) {
                  handler(words[index]);
                  return;
                }
                showWordMeaningSheet(
                  context,
                  rawWord: words[index],
                  glossary: glossary,
                );
              },
              child: Text(
                index == words.length - 1 ? words[index] : '${words[index]} ',
                textDirection: TextDirection.ltr,
                style: wordStyle,
              ),
            ),
      ],
    );
  }
}
