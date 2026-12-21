/// محرك الإنجازات: كيحوّل أرقام التقدم المحفوظة (الدقائق اليومية، السلسلة،
/// الكلمات المتقنة، الدروس المكتملة) لإنجازات فيها نسبة التقدم وتاريخ الفتح.
///
/// هاد الملف نقي: بلا Flutter وبلا قاعدة بيانات، حتى يتختبر وحدوياً بسهولة،
/// وكل الأرقام كتجي من الجداول الموجودة فعلاً: `daily_progress` و `lesson_progress`
/// (وعدد الكلمات المتقنة كيتزاد من نظام لايتنر اللي كاين).
library;

import '../utils/calendar_date.dart';

/// فئة الإنجاز: كيفاش كيتجمع الرقم اللي كيقاس بيه.
enum AchievementCategory { time, streak, consistency, lessons, words }

/// المقياس اللي كيقارن بيه المحرك مع الهدف ديال الإنجاز.
enum AchievementMetric {
  totalMinutes,
  minutesInDay,
  streak,
  studyDays,
  lessons,
  words,
  comeback,
}

/// يوم دراسي واحد: التاريخ (بلا وقت) ومجموع الدقائق فيه.
class StudyDay {
  const StudyDay({required this.date, required this.minutes});

  final DateTime date;
  final int minutes;

  DateTime get day => DateTime(date.year, date.month, date.day);
}

/// تعريف إنجاز واحد. التعريفات ثابتة وما كتبدلش، والتقدم كيتحسب من الأرقام.
class AchievementDefinition {
  const AchievementDefinition({
    required this.id,
    required this.titleAr,
    required this.descriptionAr,
    required this.category,
    required this.metric,
    required this.target,
    required this.unitAr,
    required this.iconKey,
    this.secret = false,
  });

  final String id;
  final String titleAr;
  final String descriptionAr;
  final AchievementCategory category;
  final AchievementMetric metric;
  final int target;
  final String unitAr;

  /// مفتاح الأيقونة؛ الشاشة هي اللي كتحوّله لأيقونة Material.
  final String iconKey;

  /// إنجاز مفاجأة: الوصف كيتخبى حتى يتفتح.
  final bool secret;
}

/// حالة إنجاز واحد عند المستخدم.
class AchievementProgress {
  const AchievementProgress({
    required this.definition,
    required this.current,
    required this.unlockedAt,
  });

  final AchievementDefinition definition;
  final int current;

  /// تاريخ الفتح؛ null إلا كان الإنجاز مازال مسدود، ولا ماعندناش تاريخو
  /// (إنجازات الكلمات والدروس كتجي من عدّاد بلا تاريخ دقيق).
  final DateTime? unlockedAt;

  bool get isUnlocked => current >= definition.target;

  double get ratio {
    if (definition.target <= 0) return 1;
    final value = current / definition.target;
    if (value.isNaN || value.isInfinite) return 0;
    return value.clamp(0.0, 1.0).toDouble();
  }

  int get remaining {
    final left = definition.target - current;
    return left < 0 ? 0 : left;
  }

  String get progressLabelAr =>
      '$current من ${definition.target} ${definition.unitAr}';
}

/// كل الأرقام اللي كيحتاجها المحرك، محسوبة من الأيام الدراسية.
class AchievementStats {
  const AchievementStats({
    required this.days,
    required this.goalMinutes,
    required this.totalMinutes,
    required this.currentStreak,
    required this.bestStreak,
    required this.studyDaysCount,
    required this.maxMinutesInDay,
    required this.wordsMastered,
    required this.lessonsCompleted,
    required this.comebackAt,
  });

  final List<StudyDay> days;
  final int goalMinutes;
  final int totalMinutes;
  final int currentStreak;
  final int bestStreak;
  final int studyDaysCount;
  final int maxMinutesInDay;
  final int wordsMastered;
  final int lessonsCompleted;

  /// تاريخ أول يوم رجع فيه المستخدم بعد انقطاع 7 أيام ولا أكثر.
  final DateTime? comebackAt;

  /// عدد الإنجازات المفتوحة من أصل الكاتالوغ.
  int unlockedCount(List<AchievementProgress> list) =>
      list.where((item) => item.isUnlocked).length;
}

/// محرك الإنجازات: كل الحساب هنا، بلا أي أثر جانبي.
class AchievementsEngine {
  const AchievementsEngine._();

  /// الهدف اليومي الافتراضي: 15 دقيقة (نفس خطة التطبيق).
  static const int defaultGoalMinutes = 15;

  /// انقطاع كيتحسب "رجعة" من بعد 7 أيام ولا أكثر.
  static const int comebackGapDays = 7;

  /// لائحة الإنجازات. الترتيب هنا هو ترتيب العرض داخل كل فئة.
  static const List<AchievementDefinition> catalog = [
    // ---------- الوقت ----------
    AchievementDefinition(
      id: 'time_first_15',
      titleAr: 'البداية',
      descriptionAr: 'أول 15 دقيقة ديال التعلم فـBeFahm',
      category: AchievementCategory.time,
      metric: AchievementMetric.totalMinutes,
      target: 15,
      unitAr: 'دقيقة',
      iconKey: 'seed',
    ),
    AchievementDefinition(
      id: 'time_60',
      titleAr: 'ساعة كاملة',
      descriptionAr: 'ساعة ديال التعلم فالـمجموع',
      category: AchievementCategory.time,
      metric: AchievementMetric.totalMinutes,
      target: 60,
      unitAr: 'دقيقة',
      iconKey: 'hourglass',
    ),
    AchievementDefinition(
      id: 'time_300',
      titleAr: '5 سوايع',
      descriptionAr: '5 سوايع ديال التعلم فالـمجموع',
      category: AchievementCategory.time,
      metric: AchievementMetric.totalMinutes,
      target: 300,
      unitAr: 'دقيقة',
      iconKey: 'clock',
    ),
    AchievementDefinition(
      id: 'time_600',
      titleAr: '10 سوايع',
      descriptionAr: '10 سوايع ديال التعلم فالـمجموع',
      category: AchievementCategory.time,
      metric: AchievementMetric.totalMinutes,
      target: 600,
      unitAr: 'دقيقة',
      iconKey: 'clock',
    ),
    AchievementDefinition(
      id: 'time_1500',
      titleAr: '25 ساعة',
      descriptionAr: '25 ساعة ديال التعلم فالـمجموع',
      category: AchievementCategory.time,
      metric: AchievementMetric.totalMinutes,
      target: 1500,
      unitAr: 'دقيقة',
      iconKey: 'trophy',
    ),
    AchievementDefinition(
      id: 'day_30',
      titleAr: 'نهار قوي',
      descriptionAr: '30 دقيقة فنهار واحد',
      category: AchievementCategory.time,
      metric: AchievementMetric.minutesInDay,
      target: 30,
      unitAr: 'دقيقة',
      iconKey: 'fire',
    ),
    AchievementDefinition(
      id: 'day_60',
      titleAr: 'جلسة عميقة',
      descriptionAr: '60 دقيقة فنهار واحد',
      category: AchievementCategory.time,
      metric: AchievementMetric.minutesInDay,
      target: 60,
      unitAr: 'دقيقة',
      iconKey: 'deep',
    ),

    // ---------- الانتظام ----------
    AchievementDefinition(
      id: 'streak_3',
      titleAr: '3 أيام متتالية',
      descriptionAr: '3 أيام متتالية فيهم 15 دقيقة على الأقل',
      category: AchievementCategory.streak,
      metric: AchievementMetric.streak,
      target: 3,
      unitAr: 'يوم',
      iconKey: 'flame',
    ),
    AchievementDefinition(
      id: 'streak_7',
      titleAr: 'أسبوع بلا انقطاع',
      descriptionAr: '7 أيام متتالية فيهم 15 دقيقة على الأقل',
      category: AchievementCategory.streak,
      metric: AchievementMetric.streak,
      target: 7,
      unitAr: 'يوم',
      iconKey: 'calendar_week',
    ),
    AchievementDefinition(
      id: 'streak_14',
      titleAr: '14 يوم متتالي',
      descriptionAr: 'أسبوعين متتاليين ديال الالتزام',
      category: AchievementCategory.streak,
      metric: AchievementMetric.streak,
      target: 14,
      unitAr: 'يوم',
      iconKey: 'calendar_week',
    ),
    AchievementDefinition(
      id: 'streak_30',
      titleAr: 'شهر متتالي',
      descriptionAr: '30 يوم متتالي بلا ما تفوت نهار',
      category: AchievementCategory.streak,
      metric: AchievementMetric.streak,
      target: 30,
      unitAr: 'يوم',
      iconKey: 'trophy',
    ),
    AchievementDefinition(
      id: 'streak_60',
      titleAr: '60 يوم متتالي',
      descriptionAr: 'الرحلة كاملة بلا انقطاع: 60 يوم متتالي',
      category: AchievementCategory.streak,
      metric: AchievementMetric.streak,
      target: 60,
      unitAr: 'يوم',
      iconKey: 'crown',
    ),

    // ---------- المثابرة ----------
    AchievementDefinition(
      id: 'days_10',
      titleAr: '10 أيام ديال الجهد',
      descriptionAr: '10 أيام فيهم 15 دقيقة على الأقل، ولو ماشي متتاليين',
      category: AchievementCategory.consistency,
      metric: AchievementMetric.studyDays,
      target: 10,
      unitAr: 'يوم',
      iconKey: 'steps',
    ),
    AchievementDefinition(
      id: 'days_30',
      titleAr: '30 يوم فالمسار',
      descriptionAr: '30 يوم فيهم 15 دقيقة على الأقل',
      category: AchievementCategory.consistency,
      metric: AchievementMetric.studyDays,
      target: 30,
      unitAr: 'يوم',
      iconKey: 'steps',
    ),
    AchievementDefinition(
      id: 'days_60',
      titleAr: '60 يوم فالمسار',
      descriptionAr: '60 يوم فيهم 15 دقيقة على الأقل',
      category: AchievementCategory.consistency,
      metric: AchievementMetric.studyDays,
      target: 60,
      unitAr: 'يوم',
      iconKey: 'road',
    ),
    AchievementDefinition(
      id: 'comeback',
      titleAr: 'رجعتي',
      descriptionAr: 'عاودت التعلم من بعد انقطاع 7 أيام ولا أكثر',
      category: AchievementCategory.consistency,
      metric: AchievementMetric.comeback,
      target: 1,
      unitAr: 'رجعة',
      iconKey: 'return_arrow',
      secret: true,
    ),

    // ---------- الدروس ----------
    AchievementDefinition(
      id: 'lessons_1',
      titleAr: 'أول درس كامل',
      descriptionAr: 'كمّلت أول درس من المسار',
      category: AchievementCategory.lessons,
      metric: AchievementMetric.lessons,
      target: 1,
      unitAr: 'درس',
      iconKey: 'book',
    ),
    AchievementDefinition(
      id: 'lessons_10',
      titleAr: '10 دروس',
      descriptionAr: 'كمّلت 10 دروس من المسار',
      category: AchievementCategory.lessons,
      metric: AchievementMetric.lessons,
      target: 10,
      unitAr: 'درس',
      iconKey: 'book',
    ),
    AchievementDefinition(
      id: 'lessons_30',
      titleAr: '30 درس',
      descriptionAr: 'كمّلت 30 درس من المسار',
      category: AchievementCategory.lessons,
      metric: AchievementMetric.lessons,
      target: 30,
      unitAr: 'درس',
      iconKey: 'books',
    ),
    AchievementDefinition(
      id: 'lessons_60',
      titleAr: '60 درس',
      descriptionAr: 'كمّلت المسار كامل: 60 درس',
      category: AchievementCategory.lessons,
      metric: AchievementMetric.lessons,
      target: 60,
      unitAr: 'درس',
      iconKey: 'crown',
    ),

    // ---------- المفردات ----------
    AchievementDefinition(
      id: 'words_10',
      titleAr: '10 كلمات متقنة',
      descriptionAr: '10 كلمات خرجو من المراجعة وولّاو متقنين',
      category: AchievementCategory.words,
      metric: AchievementMetric.words,
      target: 10,
      unitAr: 'كلمة',
      iconKey: 'word',
    ),
    AchievementDefinition(
      id: 'words_50',
      titleAr: '50 كلمة متقنة',
      descriptionAr: '50 كلمة متقنة فصندوق لايتنر 4 ولا 5',
      category: AchievementCategory.words,
      metric: AchievementMetric.words,
      target: 50,
      unitAr: 'كلمة',
      iconKey: 'word',
    ),
    AchievementDefinition(
      id: 'words_100',
      titleAr: '100 كلمة متقنة',
      descriptionAr: '100 كلمة متقنة فصندوق لايتنر 4 ولا 5',
      category: AchievementCategory.words,
      metric: AchievementMetric.words,
      target: 100,
      unitAr: 'كلمة',
      iconKey: 'medal',
    ),
    AchievementDefinition(
      id: 'words_250',
      titleAr: '250 كلمة متقنة',
      descriptionAr: '250 كلمة متقنة: حصيلة كبيرة ديال المفردات',
      category: AchievementCategory.words,
      metric: AchievementMetric.words,
      target: 250,
      unitAr: 'كلمة',
      iconKey: 'medal',
    ),
  ];

  /// كيحسب كل الأرقام من الأيام الدراسية (كيدمج الأيام المكررة وكيرتب تصاعدياً).
  static AchievementStats statsFrom({
    required List<StudyDay> days,
    required DateTime today,
    int goalMinutes = defaultGoalMinutes,
    int wordsMastered = 0,
    int lessonsCompleted = 0,
  }) {
    final goal = goalMinutes < 1 ? defaultGoalMinutes : goalMinutes;
    final normalized = _normalize(days);
    final qualifying = normalized.where((d) => d.minutes >= goal).toList();

    var totalMinutes = 0;
    var maxMinutesInDay = 0;
    for (final day in normalized) {
      totalMinutes += day.minutes;
      if (day.minutes > maxMinutesInDay) {
        maxMinutesInDay = day.minutes;
      }
    }

    final todayDay = DateTime(today.year, today.month, today.day);
    final currentStreak = _currentStreak(qualifying, todayDay);

    return AchievementStats(
      days: normalized,
      goalMinutes: goal,
      totalMinutes: totalMinutes,
      currentStreak: currentStreak,
      bestStreak: _bestStreak(qualifying),
      studyDaysCount: qualifying.length,
      maxMinutesInDay: maxMinutesInDay,
      wordsMastered: wordsMastered < 0 ? 0 : wordsMastered,
      lessonsCompleted: lessonsCompleted < 0 ? 0 : lessonsCompleted,
      comebackAt: _comebackAt(qualifying),
    );
  }

  /// كيرجع لائحة الإنجازات مرتّبة بالكاتالوغ، كل واحد بنسبتو وتاريخ فتحو.
  static List<AchievementProgress> evaluate(AchievementStats stats) {
    return catalog.map((definition) {
      final current = _currentValue(definition, stats);
      final isUnlocked = current >= definition.target;
      return AchievementProgress(
        definition: definition,
        current: current,
        unlockedAt: isUnlocked ? _unlockedAt(definition, stats) : null,
      );
    }).toList(growable: false);
  }

  static int _currentValue(AchievementDefinition definition, AchievementStats stats) {
    switch (definition.metric) {
      case AchievementMetric.totalMinutes:
        return stats.totalMinutes;
      case AchievementMetric.minutesInDay:
        return stats.maxMinutesInDay;
      case AchievementMetric.streak:
        // أفضل سلسلة وصل ليها المستخدم، حتى إلا كانت السلسلة الحالية مقطوعة.
        return stats.bestStreak > stats.currentStreak
            ? stats.bestStreak
            : stats.currentStreak;
      case AchievementMetric.studyDays:
        return stats.studyDaysCount;
      case AchievementMetric.lessons:
        return stats.lessonsCompleted;
      case AchievementMetric.words:
        return stats.wordsMastered;
      case AchievementMetric.comeback:
        return stats.comebackAt == null ? 0 : 1;
    }
  }

  /// تاريخ الفتح: أول لحظة وصل فيها الرقم للهدف، محسوبة من نفس السلسلة اليومية.
  static DateTime? _unlockedAt(AchievementDefinition definition, AchievementStats stats) {
    final days = stats.days;
    switch (definition.metric) {
      case AchievementMetric.totalMinutes:
        var cumulative = 0;
        for (final day in days) {
          cumulative += day.minutes;
          if (cumulative >= definition.target) return day.day;
        }
        return null;
      case AchievementMetric.minutesInDay:
        for (final day in days) {
          if (day.minutes >= definition.target) return day.day;
        }
        return null;
      case AchievementMetric.streak:
        var run = 0;
        DateTime? previous;
        for (final day in days.where((d) => d.minutes >= stats.goalMinutes)) {
          if (previous != null && day.day.difference(previous).inDays == 1) {
            run += 1;
          } else {
            run = 1;
          }
          previous = day.day;
          if (run >= definition.target) return day.day;
        }
        return null;
      case AchievementMetric.studyDays:
        final qualifying =
            days.where((d) => d.minutes >= stats.goalMinutes).toList(growable: false);
        if (qualifying.length < definition.target) return null;
        return qualifying[definition.target - 1].day;
      case AchievementMetric.lessons:
      case AchievementMetric.words:
        // ماعندناش تاريخ دقيق لكل درس/كلمة، فكنخليو التاريخ خالي.
        return null;
      case AchievementMetric.comeback:
        return stats.comebackAt;
    }
  }

  /// سلسلة الأيام المتتالية اللي فيها الهدف اليومي، محسوبة من اليوم (ولا من البارح
  /// إلا كان اليوم مازال ما تسجلش، حتى ما تنقطعش السلسلة قبل ما يسالي النهار).
  static int _currentStreak(List<StudyDay> qualifying, DateTime today) {
    if (qualifying.isEmpty) return 0;
    final byDay = <DateTime, bool>{for (final day in qualifying) day.day: true};

    var cursor = CalendarDate.dayOnly(today);
    if (byDay[cursor] != true) {
      cursor = CalendarDate.addDays(cursor, -1);
    }

    var streak = 0;
    while (byDay[cursor] == true) {
      streak += 1;
      cursor = CalendarDate.addDays(cursor, -1);
    }
    return streak;
  }

  static int _bestStreak(List<StudyDay> qualifying) {
    if (qualifying.isEmpty) return 0;
    var best = 1;
    var run = 1;
    var previous = qualifying.first.day;
    for (final day in qualifying.skip(1)) {
      if (day.day.difference(previous).inDays == 1) {
        run += 1;
      } else {
        run = 1;
      }
      if (run > best) best = run;
      previous = day.day;
    }
    return best;
  }

  /// أول يوم رجع فيه المستخدم من بعد انقطاع 7 أيام ولا أكثر.
  static DateTime? _comebackAt(List<StudyDay> qualifying) {
    for (var i = 1; i < qualifying.length; i += 1) {
      final gap = qualifying[i].day.difference(qualifying[i - 1].day).inDays;
      if (gap >= comebackGapDays) {
        return qualifying[i].day;
      }
    }
    return null;
  }

  static List<StudyDay> _normalize(List<StudyDay> days) {
    final merged = <DateTime, int>{};
    for (final day in days) {
      if (day.minutes <= 0) continue;
      final key = day.day;
      merged[key] = (merged[key] ?? 0) + day.minutes;
    }
    final keys = merged.keys.toList()..sort();
    return keys
        .map((key) => StudyDay(date: key, minutes: merged[key]!))
        .toList(growable: false);
  }
}
