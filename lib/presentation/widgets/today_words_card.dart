import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';

/// كلمة من كلمات اليوم: الكلمة ومعناها.
class TodayWordEntry {
  const TodayWordEntry({required this.word, required this.meaningAr});

  final String word;
  final String meaningAr;
}

/// كارت «كلمات اليوم»: الكلمات الجديدة اللي دخلو لجدول المراجعة اليوم.
class TodayWordsCard extends StatelessWidget {
  const TodayWordsCard({super.key, required this.words});

  final List<TodayWordEntry> words;

  @override
  Widget build(BuildContext context) {
    if (words.isEmpty) return const SizedBox.shrink();
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const Icon(Icons.auto_awesome_rounded, color: AppColors.primary, size: 16),
              const SizedBox(width: 6),
              const Flexible(
                child: Text(
                  'كلمات اليوم',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                      color: AppColors.textPrimary, fontSize: 13, fontWeight: FontWeight.bold),
                ),
              ),
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  '${words.length} كلمة جديدة',
                  textAlign: TextAlign.end,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(color: AppColors.textSecondary, fontSize: 10.5),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          // الشاشات الضيقة (320dp): كل شريحة كتاخد أقصى عرض الكارت،
          // والمعنى كيتلوى بدل ما يخرج على اليمين.
          LayoutBuilder(
            builder: (context, constraints) => Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                for (final word in words)
                  ConstrainedBox(
                    constraints: BoxConstraints(maxWidth: constraints.maxWidth),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 6),
                      decoration: BoxDecoration(
                        color: AppColors.background,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            word.word,
                            textDirection: TextDirection.ltr,
                            style: const TextStyle(
                              color: AppColors.textPrimary,
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                              fontFamily: AppTypography.fontLatin,
                            ),
                          ),
                          if (word.meaningAr.isNotEmpty) ...[
                            const SizedBox(width: 6),
                            Flexible(
                              child: Text(
                                word.meaningAr,
                                style: const TextStyle(
                                    color: AppColors.textSecondary, fontSize: 10.5),
                              ),
                            ),
                          ],
                        ],
                      ),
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
