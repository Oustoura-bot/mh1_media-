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
              const Text(
                'كلمات اليوم',
                style: TextStyle(color: AppColors.textPrimary, fontSize: 13, fontWeight: FontWeight.bold),
              ),
              const Spacer(),
              Text(
                '${words.length} كلمة جديدة',
                style: const TextStyle(color: AppColors.textSecondary, fontSize: 10.5),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              for (final word in words)
                Container(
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
                        Text(
                          word.meaningAr,
                          style: const TextStyle(color: AppColors.textSecondary, fontSize: 10.5),
                        ),
                      ],
                    ],
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
