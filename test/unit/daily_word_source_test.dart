import 'package:flutter_test/flutter_test.dart';

import '../../lib/core/services/daily_word_source.dart';

void main() {
  const schedule = '[{"d":"2026-12-22","w":"passport","m":"جواز سفر","e":"Keep your passport ready."},'
      '{"d":"2026-12-23","w":"gate","m":"بوابة"}]';

  test('كيتختار سطر اليوم من الخطة (نفس مصدر الودجت)', () {
    final word = DailyWordSource.pickForToday(schedule, today: DateTime(2026, 12, 22, 9));
    expect(word, isNotNull);
    expect(word!.word, 'passport');
    expect(word.meaning, 'جواز سفر');
    expect(word.example, 'Keep your passport ready.');
  });

  test('نهار آخر = كلمة أخرى، وبلا مثال إلا ما كانش', () {
    final word = DailyWordSource.pickForToday(schedule, today: DateTime(2026, 12, 23, 9));
    expect(word!.word, 'gate');
    expect(word.hasExample, isFalse);
  });

  test('نهار ما كاينش فالخطة = كيرجع لآخر حالة كتبها التطبيق', () {
    final word = DailyWordSource.pickForToday(
      schedule,
      today: DateTime(2026, 12, 30),
      fallbackWord: 'ticket',
      fallbackMeaning: 'تذكرة',
    );
    expect(word!.word, 'ticket');
  });

  test('بلا خطة وبلا حالة = null (بلا كلمة مخترعة)', () {
    expect(DailyWordSource.pickForToday(null, today: DateTime(2026, 12, 22)), isNull);
    expect(DailyWordSource.pickForToday('not json', today: DateTime(2026, 12, 22)), isNull);
  });

  test('نص الإشعار: عنوان الكلمة والجسم فيها المعنى والمثال', () {
    const word = DailyWord(word: 'passport', meaning: 'جواز سفر', example: 'Keep it ready.');
    final text = DailyWordSource.notificationText(word)!;
    expect(text.title, 'كلمة اليوم: passport');
    expect(text.body, contains('جواز سفر'));
    expect(text.body, contains('Keep it ready.'));
    expect(DailyWordSource.notificationText(null), isNull);
  });
}
