import 'package:flutter_test/flutter_test.dart';
import 'package:befahm/core/services/achievements_engine.dart';

/// محرك الإنجازات: السلسلة، التواريخ، ونسب التقدم — حساب نقي بلا قاعدة بيانات.
void main() {
  StudyDay day(int year, int month, int dayOfMonth, int minutes) =>
      StudyDay(date: DateTime(year, month, dayOfMonth), minutes: minutes);

  AchievementStats statsFor(
    List<StudyDay> days, {
    required DateTime today,
    int goal = 15,
    int words = 0,
    int lessons = 0,
  }) =>
      AchievementsEngine.statsFrom(
        days: days,
        today: today,
        goalMinutes: goal,
        wordsMastered: words,
        lessonsCompleted: lessons,
      );

  AchievementProgress find(List<AchievementProgress> list, String id) =>
      list.firstWhere((item) => item.definition.id == id);

  group('السلسلة والانتظام', () {
    test('يوم بلا دراسة اليوم ما كيقطعش السلسلة ديال البارح', () {
      final stats = statsFor(
        [day(2026, 12, 15, 15), day(2026, 12, 16, 15), day(2026, 12, 17, 15)],
        today: DateTime(2026, 12, 18, 9),
      );

      expect(stats.currentStreak, 3);
      expect(stats.bestStreak, 3);
      expect(stats.studyDaysCount, 3);
    });

    test('النهار اللي فيه أقل من 15 دقيقة ما كيتحسبش فالانتظام', () {
      final stats = statsFor(
        [day(2026, 12, 16, 15), day(2026, 12, 17, 14)],
        today: DateTime(2026, 12, 18, 22),
      );

      expect(stats.currentStreak, 0);
      expect(stats.studyDaysCount, 1);
      expect(stats.totalMinutes, 29);
    });

    test('الانقطاع كيرجع السلسلة لواحد وأفضل سلسلة كتبقى محفوظة', () {
      final stats = statsFor(
        [
          day(2026, 12, 5, 20),
          day(2026, 12, 6, 20),
          day(2026, 12, 7, 20),
          day(2026, 12, 8, 20),
          day(2026, 12, 18, 20),
        ],
        today: DateTime(2026, 12, 18, 20),
      );

      expect(stats.currentStreak, 1);
      expect(stats.bestStreak, 4);
      expect(stats.comebackAt, DateTime(2026, 12, 18));
    });

    test('الأيام المكررة كتتدمج فنفس اليوم', () {
      final stats = statsFor(
        [day(2026, 12, 17, 10), day(2026, 12, 17, 5)],
        today: DateTime(2026, 12, 17, 23),
      );

      expect(stats.days.length, 1);
      expect(stats.totalMinutes, 15);
      expect(stats.currentStreak, 1);
    });

    test('هدف اليوم كيتبدل مع الإعدادات (30 دقيقة)', () {
      final stats = statsFor(
        [day(2026, 12, 17, 20)],
        today: DateTime(2026, 12, 17, 23),
        goal: 30,
      );

      expect(stats.currentStreak, 0);
      expect(stats.studyDaysCount, 0);
    });
  });

  group('تواريخ فتح الإنجازات', () {
    test('إنجاز الوقت كيتفتح فأول نهار وصل فيه المجموع للهدف', () {
      final stats = statsFor(
        [day(2026, 12, 10, 10), day(2026, 12, 11, 10)],
        today: DateTime(2026, 12, 11, 23),
      );
      final achievements = AchievementsEngine.evaluate(stats);
      final first = find(achievements, 'time_first_15');

      expect(first.isUnlocked, isTrue);
      expect(first.unlockedAt, DateTime(2026, 12, 11));
      expect(find(achievements, 'time_60').isUnlocked, isFalse);
      expect(find(achievements, 'time_60').current, 20);
    });

    test('إنجاز اليوم القوي كيتفتح بتاريخ النهار اللي فيه 30 دقيقة', () {
      final stats = statsFor(
        [day(2026, 12, 12, 30), day(2026, 12, 13, 15)],
        today: DateTime(2026, 12, 13, 23),
      );
      final achievements = AchievementsEngine.evaluate(stats);

      expect(find(achievements, 'day_30').isUnlocked, isTrue);
      expect(find(achievements, 'day_30').unlockedAt, DateTime(2026, 12, 12));
      expect(find(achievements, 'day_60').isUnlocked, isFalse);
    });

    test('إنجاز السلسلة كيتفتح بتاريخ اليوم اللي كمّل فيه الرقم', () {
      final stats = statsFor(
        [day(2026, 12, 15, 15), day(2026, 12, 16, 15), day(2026, 12, 17, 15)],
        today: DateTime(2026, 12, 17, 23),
      );
      final achievements = AchievementsEngine.evaluate(stats);

      expect(find(achievements, 'streak_3').unlockedAt, DateTime(2026, 12, 17));
      expect(find(achievements, 'streak_7').isUnlocked, isFalse);
      expect(find(achievements, 'streak_7').remaining, 4);
    });

    test('إنجاز 10 أيام كيتفتح فاليوم العاشر من الأيام المؤهلة', () {
      final days = List.generate(10, (index) => day(2026, 11, index + 1, 15));
      final stats = statsFor(days, today: DateTime(2026, 11, 10, 23));
      final achievements = AchievementsEngine.evaluate(stats);

      expect(find(achievements, 'days_10').isUnlocked, isTrue);
      expect(find(achievements, 'days_10').unlockedAt, DateTime(2026, 11, 10));
      expect(find(achievements, 'days_30').current, 10);
    });

    test('إنجاز الرجعة كيتفتح من بعد انقطاع 7 أيام', () {
      final stats = statsFor(
        [day(2026, 12, 1, 20), day(2026, 12, 8, 20)],
        today: DateTime(2026, 12, 8, 23),
      );
      final achievements = AchievementsEngine.evaluate(stats);
      final comeback = find(achievements, 'comeback');

      expect(comeback.isUnlocked, isTrue);
      expect(comeback.unlockedAt, DateTime(2026, 12, 8));
    });

    test('إنجازات الكلمات والدروس كتتفتح بلا تاريخ دقيق', () {
      final stats = statsFor(
        [day(2026, 12, 17, 15)],
        today: DateTime(2026, 12, 17, 23),
        words: 12,
        lessons: 2,
      );
      final achievements = AchievementsEngine.evaluate(stats);

      expect(find(achievements, 'words_10').isUnlocked, isTrue);
      expect(find(achievements, 'words_10').unlockedAt, isNull);
      expect(find(achievements, 'words_50').isUnlocked, isFalse);
      expect(find(achievements, 'lessons_1').isUnlocked, isTrue);
      expect(find(achievements, 'lessons_10').isUnlocked, isFalse);
    });
  });

  group('نسب التقدم والكاتالوغ', () {
    test('النسبة كتوقف بين 0 و1 والقيمة الحالية كتجي من الأرقام', () {
      final stats = statsFor(
        [day(2026, 12, 17, 30)],
        today: DateTime(2026, 12, 17, 23),
      );
      final achievements = AchievementsEngine.evaluate(stats);
      final hour = find(achievements, 'time_60');

      expect(hour.current, 30);
      expect(hour.ratio, 0.5);
      expect(hour.remaining, 30);
      expect(hour.progressLabelAr, '30 من 60 دقيقة');
    });

    test('الكاتالوغ فيه معرّفات فريدة وأهداف موجبة', () {
      final ids = AchievementsEngine.catalog.map((item) => item.id).toList();
      expect(ids.toSet().length, ids.length);
      for (final item in AchievementsEngine.catalog) {
        expect(item.target, greaterThan(0));
        expect(item.titleAr.isNotEmpty, isTrue);
      }
      expect(AchievementsEngine.catalog.length, greaterThanOrEqualTo(20));
    });

    test('بلا أي يوم دراسة كلشي مسدود', () {
      final stats = statsFor([], today: DateTime(2026, 12, 17));
      final achievements = AchievementsEngine.evaluate(stats);

      expect(achievements.every((item) => !item.isUnlocked), isTrue);
      expect(stats.currentStreak, 0);
      expect(stats.totalMinutes, 0);
    });
  });
}
