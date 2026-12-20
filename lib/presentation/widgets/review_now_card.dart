import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/app_theme.dart';
import '../providers/leitner_provider.dart';

/// كارت «راجع دابا»: شحال من كلمة مستحقة اليوم، والتقدير الزمني، وزر مباشر
/// لجلسة المراجعة (حوالي 10 كلمات ف5 دقائق).
class ReviewNowCard extends ConsumerWidget {
  const ReviewNowCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final leitnerState = ref.watch(leitnerProvider);
    final dueCount = leitnerState.dueCards.length;
    final minutes = ((dueCount * 20) / 60).ceil().clamp(1, 5);
    final empty = dueCount == 0;

    return InkWell(
      borderRadius: BorderRadius.circular(18),
      onTap: () => context.push('/spaced-repetition'),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: AppColors.borderTurquoise),
        ),
        child: Row(
          children: [
            Container(
              width: 34,
              height: 34,
              decoration: BoxDecoration(
                color: AppColors.primaryTurquoiseGlow,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: AppColors.borderTurquoise),
              ),
              child: Icon(
                empty ? Icons.verified_rounded : Icons.style_rounded,
                color: AppColors.primary,
                size: 18,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'راجع دابا',
                    style: TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    empty
                        ? 'ما كاين حتى كلمة مستحقة دابا — نرجعو غدا'
                        : '$dueCount كلمة مستحقة · ~$minutes دقائق',
                    style: const TextStyle(color: AppColors.textSecondary, fontSize: 10.5),
                  ),
                ],
              ),
            ),
            const Icon(Icons.chevron_left_rounded, color: AppColors.primary, size: 18),
          ],
        ),
      ),
    );
  }
}
