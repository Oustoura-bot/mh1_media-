import 'package:flutter_test/flutter_test.dart';

import '../../lib/core/services/study_time_history.dart';

void main() {
  final now = DateTime(2026, 12, 22, 12);

  test('كيقترح الساعة الغالبة فآخر 14 يوم', () {
    final sessions = <DateTime>[
      DateTime(2026, 12, 20, 20, 10),
      DateTime(2026, 12, 19, 20, 40),
      DateTime(2026, 12, 18, 20, 5),
      DateTime(2026, 12, 17, 8, 0),
    ];
    final suggestion = StudyTimeSuggester.suggest(sessions, now: now);
    expect(suggestion, isNotNull);
    expect(suggestion!.hour, 20);
    expect(suggestion.sessions, 3);
    expect(suggestion.days, 3);
    expect(suggestion.timeLabel, '20:10');
  });

  test('بأقل من 3 جلسات ما كيقترحش', () {
    final sessions = <DateTime>[
      DateTime(2026, 12, 20, 20, 10),
      DateTime(2026, 12, 19, 20, 40),
    ];
    expect(StudyTimeSuggester.suggest(sessions, now: now), isNull);
    expect(StudyTimeSuggester.suggest(const [], now: now), isNull);
  });

  test('الجلسات الأقدم من 14 يوم ما كيتحسبوش', () {
    final sessions = <DateTime>[
      DateTime(2026, 12, 1, 20, 0),
      DateTime(2026, 11, 30, 20, 0),
      DateTime(2026, 11, 29, 20, 0),
      DateTime(2026, 12, 21, 9, 0),
      DateTime(2026, 12, 20, 9, 30),
      DateTime(2026, 12, 19, 9, 10),
    ];
    final suggestion = StudyTimeSuggester.suggest(sessions, now: now);
    expect(suggestion!.hour, 9);
    expect(suggestion.sessions, 3);
  });

  test('عند التعادل كيتفضل الساعة اللي فيها أكثر نهارات', () {
    final sessions = <DateTime>[
      // 21:00 جلسة وحدة فنهار واحد مرتين
      DateTime(2026, 12, 20, 21, 0),
      DateTime(2026, 12, 20, 21, 30),
      // 7:00 جوج جلسات فجوج نهارات
      DateTime(2026, 12, 19, 7, 0),
      DateTime(2026, 12, 18, 7, 15),
    ];
    final suggestion = StudyTimeSuggester.suggest(sessions, now: now);
    expect(suggestion!.hour, 7);
    expect(suggestion.days, 2);
  });

  test('التشفير والقراءة كيرجعو نفس الجلسات', () {
    final sessions = [
      DateTime(2026, 12, 20, 20, 10),
      DateTime(2026, 12, 19, 8, 40),
    ];
    final decoded = StudyTimeHistoryStore.decode(StudyTimeHistoryStore.encode(sessions));
    expect(decoded.length, 2);
    expect(decoded.first.hour, 20);
    expect(decoded.last.minute, 40);
  });

  test('قراءة قيمة خاسرة ما كتطيحش', () {
    expect(StudyTimeHistoryStore.decode(''), isEmpty);
    expect(StudyTimeHistoryStore.decode('not json'), isEmpty);
    expect(StudyTimeHistoryStore.decode('{"a":1}'), isEmpty);
    expect(StudyTimeHistoryStore.decode('[1, "x", "2026-12-20T20:10:00"]').length, 1);
  });
}
