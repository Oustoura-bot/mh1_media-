/// حساب التواريخ بالتقويم، ماشي بجمع `Duration`.
///
/// `date.add(Duration(days: 1))` كيزيد 24 ساعة بالضبط. ملي كيتبدل التوقيت
/// (المغرب كيبدل مرتين فالعام: بداية ونهاية رمضان)، النتيجة كتولي 23:00 ولا
/// 01:00، فاليوم كيتزحزح ولا كيتعاود فالحساب: السلسلة كتنقطع، دقايق نهار
/// كتتحسب على نهار آخر، والتاريخ اللي كيتسجل فقاعدة البيانات كيولي غالط.
///
/// هاد الدوال كتحسب بالسنة/الشهر/اليوم وكتعاود تبني الساعة 00:00، فكل يوم
/// كيبقى يوم تقويمي كامل بلا ما يتأثر بتبديل التوقيت.
class CalendarDate {
  const CalendarDate._();

  /// نهار بلا ساعة: 00:00 ديال نفس اليوم فالتوقيت المحلي.
  static DateTime dayOnly(DateTime at) => DateTime(at.year, at.month, at.day);

  /// زيد ولا نقّص أيام بالتقويم. كيرجع 00:00 ديال اليوم المطلوب.
  static DateTime addDays(DateTime date, int days) =>
      DateTime(date.year, date.month, date.day + days);

  /// بداية الأسبوع (الاثنين 00:00).
  static DateTime startOfWeek(DateTime at) {
    final day = dayOnly(at);
    return addDays(day, -(day.weekday - DateTime.monday));
  }
}
