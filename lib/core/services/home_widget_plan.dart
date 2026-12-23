import 'dart:convert';

import '../../domain/models/progress_models.dart';
import '../utils/calendar_date.dart';

/// يوم واحد من برنامج ودجت «كلمة اليوم».
class HomeWidgetDay {
  const HomeWidgetDay({
    required this.dateKey,
    required this.word,
    required this.meaning,
    this.example = '',
  });

  /// `yyyy-MM-dd` بالتوقيت المحلي للهاتف (نفس الصيغة اللي كتقرا فـKotlin).
  final String dateKey;
  final String word;
  final String meaning;

  /// مثال إنجليزي قصير من المنهج (اختياري).
  final String example;

  Map<String, String> toMap() => <String, String>{
        'd': dateKey,
        'w': word,
        'm': meaning,
        if (example.isNotEmpty) 'e': example,
      };
}

/// خطة الودجت: كلمة كل نهار لـ14 يوم + عدد الكلمات المستحقة اليوم.
///
/// الودجت كيقرا الخطة من SharedPreferences وكيختار اليوم بوحدو، إذن الكلمة
/// كتبدل كل نهار حتى إلا التطبيق ما تحلش (بلا أي خدمة فالخلفية).
class HomeWidgetPlan {
  const HomeWidgetPlan({required this.days, required this.dueCount});

  final List<HomeWidgetDay> days;
  final int dueCount;

  bool get isEmpty => days.isEmpty;

  String get todayWord => days.isEmpty ? '' : days.first.word;

  String get todayMeaning => days.isEmpty ? '' : days.first.meaning;

  String get todayExample => days.isEmpty ? '' : days.first.example;

  String encodeSchedule() =>
      jsonEncode(days.map((day) => day.toMap()).toList(growable: false));

  /// المثال كيتقصّر باش يدخل فودجت صغير (سطرين): أول 60 حرف تقريباً.
  static String _shortExample(String raw) {
    final text = raw.trim().replaceAll(RegExp(r'\s+'), ' ');
    if (text.length <= 64) return text;
    final cut = text.substring(0, 64);
    final space = cut.lastIndexOf(' ');
    return '${space > 30 ? cut.substring(0, space) : cut}…';
  }

  static String dateKeyFor(DateTime date) {
    final month = date.month.toString().padLeft(2, '0');
    final day = date.day.toString().padLeft(2, '0');
    return '${date.year}-$month-$day';
  }

  /// كيبني الخطة من بطاقات المراجعة الحقيقية.
  ///
  /// الترتيب: المستحقة اليوم، من بعد الكلمات الجديدة، من بعد الباقي. إلا ما
  /// كانش عند المستخدم حتى بطاقة كنستعملو `fallbackWords` (أول كلمات المنهج)
  /// باش الودجت ما يبقاش خاوي.
  static HomeWidgetPlan build({
    required Iterable<ReviewCard> cards,
    required Map<String, Map<String, String>> vocabulary,
    required List<Map<String, String>> fallbackWords,
    int dueCount = 0,
    DateTime? now,
    int horizonDays = 14,
  }) {
    final today = now ?? DateTime.now();
    final endOfToday = DateTime(today.year, today.month, today.day, 23, 59, 59);

    final all = cards.toList(growable: false);
    final due = all
        .where((card) => !card.nextReviewAt.isAfter(endOfToday))
        .toList()
      ..sort((a, b) => a.nextReviewAt.compareTo(b.nextReviewAt));
    final fresh = all
        .where((card) =>
            card.repetitionCount == 0 && card.nextReviewAt.isAfter(endOfToday))
        .toList()
      ..sort((a, b) => a.nextReviewAt.compareTo(b.nextReviewAt));
    final rest = all
        .where((card) =>
            card.repetitionCount != 0 && card.nextReviewAt.isAfter(endOfToday))
        .toList()
      ..sort((a, b) => a.nextReviewAt.compareTo(b.nextReviewAt));

    final orderedWords = <Map<String, String>>[];
    final seenWords = <String>{};
    void addWord(Map<String, String>? word) {
      final en = word?['en'] ?? '';
      if (en.isEmpty || !seenWords.add(en)) return;
      orderedWords.add(word!);
    }

    for (final card in [...due, ...fresh, ...rest]) {
      addWord(vocabulary[card.vocabularyItemId]);
    }
    if (orderedWords.isEmpty) {
      for (final word in fallbackWords) {
        addWord(word);
      }
    }

    final days = <HomeWidgetDay>[];
    if (orderedWords.isNotEmpty) {
      for (var index = 0; index < horizonDays; index++) {
        final word = orderedWords[index % orderedWords.length];
        days.add(
          HomeWidgetDay(
            dateKey: dateKeyFor(CalendarDate.addDays(today, index)),
            word: word['en'] ?? '',
            meaning: word['ar'] ?? '',
            example: _shortExample(word['example'] ?? ''),
          ),
        );
      }
    }

    return HomeWidgetPlan(days: days, dueCount: dueCount);
  }
}
