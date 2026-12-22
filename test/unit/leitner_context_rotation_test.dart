import 'package:flutter_test/flutter_test.dart';
import 'package:befahm/core/algorithms/leitner_spaced_repetition.dart';
import 'package:befahm/core/enums/mastery_status.dart';
import 'package:befahm/domain/models/progress_models.dart';

/// التكرار المتباعد كيوعد بأربعة سياقات وحالة إتقان عليا كتطلب تلاتة منهم.
/// هاد الاختبار كيحرس بلي التدوير كيدور على السياقات الأربعة فعلاً وبلي
/// transferMastery ممكنة، وبلي البطاقة المحفوظة كتحافظ على السياقات المجربة.
void main() {
  test('أربع مراجعات كيدورو على السياقات الأربعة', () {
    var tested = <String>[];
    var box = 1;
    var mastery = MasteryStatus.notStarted;
    var context = LeitnerSpacedRepetition.availableContexts.first;

    for (var i = 0; i < 4; i++) {
      final result = LeitnerSpacedRepetition.calculateNextReview(
        isSuccess: true,
        currentBox: box,
        currentEaseFactor: 2.5,
        consecutiveSuccess: i,
        failureCount: 0,
        lastReviewDate: DateTime(2026, 1, 1).add(Duration(days: i)),
        currentContext: context,
        testedContexts: tested,
        currentMasteryStatus: mastery,
      );
      tested = result.testedContexts;
      box = result.nextBox;
      mastery = result.masteryStatus;
      context = result.nextContext;
    }

    expect(
      tested.toSet(),
      containsAll(LeitnerSpacedRepetition.availableContexts),
      reason: 'التدوير ما دارش على السياقات كاملين: $tested',
    );
    expect(mastery, MasteryStatus.transferMastery);
  });

  test('بلا testedContexts (السلوك القديم) السياق كيبقى كيتعاود', () {
    var context = LeitnerSpacedRepetition.availableContexts.first;
    final seen = <String>{context};
    for (var i = 0; i < 4; i++) {
      final result = LeitnerSpacedRepetition.calculateNextReview(
        isSuccess: true,
        currentBox: 1,
        currentEaseFactor: 2.5,
        consecutiveSuccess: 0,
        failureCount: 0,
        lastReviewDate: DateTime(2026, 1, 1),
        currentContext: context,
      );
      context = result.nextContext;
      seen.add(context);
    }
    expect(seen.length, lessThan(LeitnerSpacedRepetition.availableContexts.length));
  });

  test('البطاقة كتحافظ على السياقات المجربة، والقديمة ما كتخسرش', () {
    final card = ReviewCard(
      id: 'c1',
      userId: 'u1',
      vocabularyItemId: 'w1',
      hobbyId: 'travel',
      boxNumber: 3,
      intervalDays: 7,
      easeFactor: 2.5,
      repetitionCount: 2,
      failureCount: 0,
      lastReviewedAt: DateTime(2026, 1, 1),
      nextReviewAt: DateTime(2026, 1, 8),
      currentContextEn: 'cloze',
      masteryStateCode: 'usesWithHelp',
      testedContexts: const ['definition', 'cloze'],
    );
    final restored = ReviewCard.fromMap(card.toMap());
    expect(restored.testedContexts, ['definition', 'cloze']);

    final legacy = Map<String, dynamic>.from(card.toMap())..remove('tested_contexts');
    expect(ReviewCard.fromMap(legacy).testedContexts, isEmpty);
  });
}
