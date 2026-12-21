import 'package:flutter_test/flutter_test.dart';

import '../../lib/core/utils/calendar_date.dart';

/// حساب التواريخ بالتقويم: خاصو يبقى صحيح حول الشهر، السنة، 29 فبراير،
/// وتبديل التوقيت (اللي كيفرق بين add(Duration(days:)) وCalendarDate.addDays).
void main() {
  group('CalendarDate.addDays', () {
    test('كيدوز من آخر الشهر للي بعده', () {
      expect(CalendarDate.addDays(DateTime(2026, 1, 31), 1), DateTime(2026, 2, 1));
      expect(CalendarDate.addDays(DateTime(2026, 4, 30), 1), DateTime(2026, 5, 1));
      expect(CalendarDate.addDays(DateTime(2026, 3, 1), -1), DateTime(2026, 2, 28));
    });

    test('كيدوز من آخر السنة', () {
      expect(CalendarDate.addDays(DateTime(2026, 12, 31), 1), DateTime(2027, 1, 1));
      expect(CalendarDate.addDays(DateTime(2027, 1, 1), -1), DateTime(2026, 12, 31));
    });

    test('كيتعامل مع 29 فبراير فالسنة الكبيسة', () {
      expect(CalendarDate.addDays(DateTime(2028, 2, 28), 1), DateTime(2028, 2, 29));
      expect(CalendarDate.addDays(DateTime(2028, 2, 29), 1), DateTime(2028, 3, 1));
      expect(CalendarDate.addDays(DateTime(2026, 2, 28), 1), DateTime(2026, 3, 1));
    });

    test('دايماً كيرجع 00:00 ديال اليوم المطلوب', () {
      final withTime = DateTime(2026, 3, 15, 23, 45);
      final next = CalendarDate.addDays(withTime, 1);
      expect(next.hour, 0);
      expect(next.minute, 0);
      expect(next.day, 16);
    });

    test('7 أيام = نفس النهار فالأسبوع اللي بعده، بلا ما يتبدل الوقت', () {
      final monday = DateTime(2026, 2, 9);
      final nextMonday = CalendarDate.addDays(monday, 7);
      expect(nextMonday, DateTime(2026, 2, 16));
      expect(nextMonday.weekday, DateTime.monday);
      expect(nextMonday.hour, 0);
    });
  });

  group('CalendarDate.startOfWeek', () {
    test('كيرجع الاثنين 00:00 لكل نهار فالأسبوع', () {
      final monday = DateTime(2026, 12, 21);
      for (var i = 0; i < 7; i++) {
        final day = CalendarDate.addDays(monday, i);
        expect(CalendarDate.startOfWeek(day), monday, reason: 'day $i');
      }
    });

    test('كيتعامل مع بداية الشهر والسنة', () {
      expect(CalendarDate.startOfWeek(DateTime(2027, 1, 1)), DateTime(2026, 12, 28));
      expect(CalendarDate.startOfWeek(DateTime(2026, 3, 1)), DateTime(2026, 2, 23));
    });

    test('كيمسح الساعة من النهار', () {
      final weekStart = CalendarDate.startOfWeek(DateTime(2026, 12, 24, 18, 30));
      expect(weekStart, DateTime(2026, 12, 21));
      expect(weekStart.hour, 0);
    });
  });

  group('CalendarDate.dayOnly', () {
    test('كيمسح الساعة', () {
      expect(CalendarDate.dayOnly(DateTime(2026, 7, 9, 13, 5, 59)), DateTime(2026, 7, 9));
    });
  });
}
