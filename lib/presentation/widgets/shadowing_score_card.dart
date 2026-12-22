import 'package:flutter/material.dart';

import '../../core/services/shadowing_score_service.dart';
import '../../core/theme/app_theme.dart';

/// كارت «الدرجة التقريبية» ديال الظل الصوتي: المستوى + سبب واحد بالدارجة
/// + الإيقاع (كلمة/دقيقة).
///
/// الكارت كيقول بصراحة أنها مقارنة تقريبية للمدة والإيقاع، ماشي تقييم نطق.
class ShadowingScoreCard extends StatelessWidget {
  const ShadowingScoreCard({super.key, required this.score});

  final ShadowingScore score;

  @override
  Widget build(BuildContext context) {
    final Color color = switch (score.band) {
      ShadowingBand.close => AppColors.primary,
      ShadowingBand.medium => AppColors.accentAmber,
      ShadowingBand.far => AppColors.alert,
      null => AppColors.textSecondary,
    };
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppDimens.radiusCard),
        border: Border.all(color: color.withValues(alpha: 0.6)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                !score.hasVoice
                    ? Icons.mic_off_rounded
                    : (score.band == ShadowingBand.close
                        ? Icons.check_circle_rounded
                        : Icons.speed_rounded),
                color: color,
                size: 18,
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  score.hasVoice ? 'إيقاعك: ${score.band!.labelAr}' : 'ما سمعتش صوت',
                  style: AppTypography.body.copyWith(
                    color: color,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              if (score.hasVoice)
                Text(
                  '${score.wordsPerMinute} كلمة/دقيقة',
                  style: AppTypography.caption.copyWith(color: AppColors.textSecondary),
                ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            score.reasonAr,
            style: AppTypography.body.copyWith(
              color: AppColors.textSecondary,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'هادي مقارنة للإيقاع والمدة فقط — ماشي تقييم نطق.',
            style: AppTypography.caption.copyWith(color: AppColors.textMuted),
          ),
        ],
      ),
    );
  }
}
