import 'package:flutter/material.dart';

import '../../core/services/achievements_engine.dart';
import '../../core/theme/app_theme.dart';

/// تحويل مفتاح الأيقونة النصي (اللي فمحرك الإنجازات) لأيقونة Material،
/// حتى يبقى المحرك نقي بلا اعتماد على Flutter.
IconData achievementIcon(String key) {
  switch (key) {
    case 'seed':
      return Icons.spa_rounded;
    case 'hourglass':
      return Icons.hourglass_bottom_rounded;
    case 'clock':
      return Icons.schedule_rounded;
    case 'trophy':
      return Icons.emoji_events_rounded;
    case 'fire':
      return Icons.local_fire_department_rounded;
    case 'deep':
      return Icons.self_improvement_rounded;
    case 'flame':
      return Icons.whatshot_rounded;
    case 'calendar_week':
      return Icons.calendar_month_rounded;
    case 'crown':
      return Icons.workspace_premium_rounded;
    case 'steps':
      return Icons.stairs_rounded;
    case 'road':
      return Icons.route_rounded;
    case 'return_arrow':
      return Icons.replay_rounded;
    case 'book':
      return Icons.menu_book_rounded;
    case 'books':
      return Icons.auto_stories_rounded;
    case 'word':
      return Icons.translate_rounded;
    case 'medal':
      return Icons.military_tech_rounded;
    default:
      return Icons.star_rounded;
  }
}

/// لون الفئة: كيميّز الأقسام بلا ما يخرج على هوية التطبيق (برتقالي + رمادي).
Color achievementCategoryColor(AchievementCategory category) {
  switch (category) {
    case AchievementCategory.time:
      return AppColors.primary;
    case AchievementCategory.streak:
      return AppColors.accentAmber;
    case AchievementCategory.consistency:
      return const Color(0xFF6FC3A8);
    case AchievementCategory.lessons:
      return const Color(0xFF7FA8F5);
    case AchievementCategory.words:
      return const Color(0xFFC79BF2);
  }
}

String achievementCategoryLabel(AchievementCategory category) {
  switch (category) {
    case AchievementCategory.time:
      return 'الوقت';
    case AchievementCategory.streak:
      return 'الانتظام';
    case AchievementCategory.consistency:
      return 'المثابرة';
    case AchievementCategory.lessons:
      return 'الدروس';
    case AchievementCategory.words:
      return 'المفردات';
  }
}

/// دائرة الأيقونة: ملوّنة ملي كيتفتح الإنجاز، ورمادية مقفولة قبل.
class AchievementBadge extends StatelessWidget {
  const AchievementBadge({
    super.key,
    required this.iconKey,
    required this.category,
    required this.unlocked,
    this.size = 46,
  });

  final String iconKey;
  final AchievementCategory category;
  final bool unlocked;
  final double size;

  @override
  Widget build(BuildContext context) {
    final color = unlocked ? achievementCategoryColor(category) : AppColors.textMuted;
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: unlocked ? color.withValues(alpha: 0.16) : AppColors.background,
        shape: BoxShape.circle,
        border: Border.all(
          color: unlocked ? color.withValues(alpha: 0.55) : AppColors.border,
        ),
      ),
      child: Icon(
        unlocked ? achievementIcon(iconKey) : Icons.lock_rounded,
        size: size * 0.46,
        color: color,
      ),
    );
  }
}
