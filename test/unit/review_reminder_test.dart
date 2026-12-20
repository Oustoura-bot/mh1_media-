import 'package:flutter_test/flutter_test.dart';

import '../../lib/core/services/study_reminder_service.dart';
import '../../lib/domain/models/progress_models.dart';
import '../../lib/presentation/providers/leitner_provider.dart';

void main() {
  final now = DateTime(2026, 12, 20, 10, 0);

  test('10 كلمات ولا أكثر: الإشعار كيتبرمج فوقت التذكير', () {
    final at = StudyReminderService.reviewReminderTime(
      dueCount: 10,
      now: now,
      hour: 17,
      minute: 30,
    );
    expect(at, DateTime(2026, 12, 20, 17, 30));
  });

  test('أقل من 10 كلمات: بلا إشعار', () {
    expect(
      StudyReminderService.reviewReminderTime(dueCount: 9, now: now, hour: 17, minute: 30),
      isNull,
    );
  });

  test('إلا فات الوقت: بلا إشعار اليوم', () {
    expect(
      StudyReminderService.reviewReminderTime(
        dueCount: 20,
        now: DateTime(2026, 12, 20, 19, 0),
        hour: 17,
        minute: 30,
      ),
      isNull,
    );
  });

  test('كلمات اليوم: غير الجديدة المستحقة اليوم', () {
    final today = DateTime.now();
    ReviewCard card(String id, {required int repetitions, required DateTime due}) => ReviewCard(
          id: id,
          userId: 'u',
          vocabularyItemId: 'w_$id',
          hobbyId: 'travel',
          boxNumber: 1,
          intervalDays: 1,
          easeFactor: 2.5,
          repetitionCount: repetitions,
          failureCount: 0,
          lastReviewedAt: today,
          nextReviewAt: due,
        );
    final state = LeitnerState(
      cards: {
        'a': card('a', repetitions: 0, due: today),
        'b': card('b', repetitions: 2, due: today),
        'c': card('c', repetitions: 0, due: today.add(const Duration(days: 3))),
      },
      isLoaded: true,
    );
    final words = state.todayNewWords();
    expect(words.map((item) => item.id).toList(), ['a']);
  });
}
