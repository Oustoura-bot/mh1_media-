import 'dart:convert';

/// كلمة اليوم كما كتظهر فالودجت: نفس المصدر، بلا مصدر ثاني.
class DailyWord {
  const DailyWord({required this.word, required this.meaning, this.example = ''});

  final String word;
  final String meaning;
  final String example;

  bool get hasExample => example.trim().isNotEmpty;
}

/// كيقرا خطة «كلمة اليوم» اللي كتبها التطبيق للودجت (نفس المفاتيح فـ
/// SharedPreferences: `befahm_widget_schedule` و`befahm_widget_word/...`)،
/// وكيختار كلمة اليوم منها. إذن الإشعار والودجت كيعرضو دايماً نفس الكلمة.
///
/// كلشي بلا إنترنت وبلا أي خدمة خارجية.
class DailyWordSource {
  const DailyWordSource._();

  /// مفتاح خطة 14 يوم (JSON: [{d,w,m,e}]).
  static const String scheduleKey = 'befahm_widget_schedule';

  /// آخر حالة كتبها التطبيق (احتياط إلا ما كانتش الخطة).
  static const String wordKey = 'befahm_widget_word';
  static const String meaningKey = 'befahm_widget_meaning';
  static const String exampleKey = 'befahm_widget_example';

  /// كتختار كلمة اليوم من الخطة، وإلا من آخر حالة كتبها التطبيق.
  static DailyWord? pickForToday(
    String? scheduleJson, {
    required DateTime today,
    String fallbackWord = '',
    String fallbackMeaning = '',
    String fallbackExample = '',
  }) {
    final dateKey = _dateKey(today);
    if (scheduleJson != null && scheduleJson.trim().isNotEmpty) {
      try {
        final decoded = jsonDecode(scheduleJson);
        if (decoded is List) {
          for (final item in decoded) {
            if (item is! Map) continue;
            if ((item['d'] ?? '') != dateKey) continue;
            final word = (item['w'] ?? '').toString().trim();
            final meaning = (item['m'] ?? '').toString().trim();
            if (word.isEmpty || meaning.isEmpty) break;
            return DailyWord(
              word: word,
              meaning: meaning,
              example: (item['e'] ?? '').toString().trim(),
            );
          }
        }
      } catch (_) {
        // خطة خاسرة: كنرجعو لآخر حالة.
      }
    }
    final word = fallbackWord.trim();
    final meaning = fallbackMeaning.trim();
    if (word.isEmpty || meaning.isEmpty) return null;
    return DailyWord(word: word, meaning: meaning, example: fallbackExample.trim());
  }

  /// نص الإشعار: كلمة + معنى + مثال (نفس اللي فالودجت).
  static ({String title, String body})? notificationText(DailyWord? word) {
    if (word == null) return null;
    final body = word.hasExample ? '${word.meaning} — ${word.example}' : word.meaning;
    return (title: 'كلمة اليوم: ${word.word}', body: body);
  }

  static String _dateKey(DateTime date) {
    final month = date.month.toString().padLeft(2, '0');
    final day = date.day.toString().padLeft(2, '0');
    return '${date.year}-$month-$day';
  }
}
