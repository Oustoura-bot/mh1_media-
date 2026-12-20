import 'package:flutter_test/flutter_test.dart';
import 'package:befahm/core/services/weekly_review_quiz_service.dart';
import 'package:befahm/domain/models/progress_models.dart';

/// اختبار الأسبوع: قياس الاحتفاظ بكلمات المراجعة، بلا ما يبدل مواعيدها.
void main() {
  ReviewCard card(String wordId, {int daysAgo = 1}) {
    final reviewed = DateTime.now().subtract(Duration(days: daysAgo));
    return ReviewCard(
      id: 'card_$wordId',
      userId: 'u1',
      vocabularyItemId: wordId,
      hobbyId: 'travel',
      boxNumber: 2,
      intervalDays: 3,
      easeFactor: 2.5,
      repetitionCount: 2,
      failureCount: 0,
      lastReviewedAt: reviewed,
      nextReviewAt: reviewed.add(const Duration(days: 3)),
    );
  }

  test('no cards means no quiz instead of a crash', () {
    expect(WeeklyReviewQuizService.build(const []), isEmpty);
  });

  test('a week of reviewed words becomes a short quiz', () {
    final questions = WeeklyReviewQuizService.build([
      card('w_tr_01'),
      card('w_tr_02'),
      card('w_tr_03'),
      card('w_tr_04'),
      card('w_tr_05'),
      card('w_tr_06'),
    ]);
    expect(questions, isNotEmpty);
    expect(questions.length, lessThanOrEqualTo(WeeklyReviewQuizService.maxQuestions));
    for (final question in questions) {
      expect(question.promptAr.trim().isEmpty, isFalse);
      expect(question.options.length, 4);
      expect(question.correctIndex, inInclusiveRange(0, 3));
      expect(question.options.toSet().length, question.options.length);
      expect(question.options[question.correctIndex], question.correctAnswer);
    }
  });

  test('words reviewed this week come before older ones', () {
    final questions = WeeklyReviewQuizService.build([
      card('w_tr_01', daysAgo: 40),
      card('w_tr_02', daysAgo: 40),
      card('w_tr_03', daysAgo: 40),
      card('w_tr_04', daysAgo: 1),
      card('w_tr_05', daysAgo: 2),
      card('w_tr_06', daysAgo: 3),
    ]);
    expect(questions, isNotEmpty);
    final firstIds = questions.take(3).map((q) => q.vocabularyItemId).toSet();
    expect(firstIds.contains('w_tr_04'), isTrue);
  });

  test('unknown word ids are skipped, not shown with an empty question', () {
    final questions = WeeklyReviewQuizService.build([
      card('w_tr_01'),
      card('w_tr_02'),
      card('w_tr_03'),
      card('w_tr_04'),
      card('does_not_exist'),
    ]);
    expect(questions.any((q) => q.vocabularyItemId == 'does_not_exist'), isFalse);
  });

  test('the quiz does not touch the review schedule', () {
    final cards = [card('w_tr_01'), card('w_tr_02'), card('w_tr_03'), card('w_tr_04')];
    final before = cards.map((c) => c.nextReviewAt).toList();
    WeeklyReviewQuizService.build(cards);
    final after = cards.map((c) => c.nextReviewAt).toList();
    expect(after, before);
  });
}
