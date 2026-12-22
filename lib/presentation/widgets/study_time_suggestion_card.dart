import 'package:flutter/material.dart';

import '../../core/services/study_time_history.dart';
import '../../core/theme/app_theme.dart';

/// كارت «الوقت المقترح» فشاشة وقيتة الدراسة: الساعة اللي كيتعلم فيها
/// المستخدم بزاف، بضغطة وحدة.
class StudyTimeSuggestionCard extends StatelessWidget {
  const StudyTimeSuggestionCard({
    super.key,
    required this.suggestion,
    required this.alreadySelected,
    required this.onApply,
    this.busy = false,
  });

  final StudyTimeSuggestion suggestion;
  final bool alreadySelected;
  final VoidCallback onApply;
  final bool busy;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppDimens.radiusCard),
        border: Border.all(color: AppColors.borderTurquoise),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.auto_awesome_rounded, color: AppColors.primary, size: 18),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  'الوقت المقترح: ${suggestion.timeLabel}',
                  style: AppTypography.body.copyWith(
                    color: AppColors.primary,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            'كتتعلم غالباً فهاد الساعة: ${suggestion.sessions} جلسة فـ${suggestion.days} '
            '${suggestion.days == 1 ? 'نهار' : 'أيام'} فآخر ${StudyTimeSuggester.windowDays} يوم.',
            style: AppTypography.caption.copyWith(color: AppColors.textSecondary),
          ),
          const SizedBox(height: 10),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: alreadySelected || busy ? null : onApply,
              icon: const Icon(Icons.schedule_rounded, size: 16, color: AppColors.primary),
              label: Text(
                alreadySelected ? 'هادا هو الوقت المختار' : 'استعمل هاد الوقت',
                style: const TextStyle(
                  color: AppColors.primary,
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                ),
              ),
              style: OutlinedButton.styleFrom(
                side: const BorderSide(color: AppColors.borderTurquoise),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AppDimens.radiusButton),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
