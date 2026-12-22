import 'package:flutter_test/flutter_test.dart';

import '../../lib/core/services/mistake_report_service.dart';
import '../../lib/domain/models/progress_models.dart';

ReviewCard _card(String id, String wordId, {int failures = 0, int box = 1}) =>
    ReviewCard(
      id: id,
      userId: 'u1',
      vocabularyItemId: wordId,
      hobbyId: 'travel',
      boxNumber: box,
      intervalDays: 1,
      easeFactor: 2.5,
      repetitionCount: 0,
      failureCount: failures,
      lastReviewedAt: DateTime(2026, 12, 1),
      nextReviewAt: DateTime(2026, 12, 2),
    );

void main() {
  test('كيجمع غير الكلمات اللي فيها غلطات، مرتّبة بالأكثر غلطات', () {
    final entries = MistakeReportService.build([
      _card('c1', 'w_tr_01', failures: 1, box: 2),
      _card('c2', 'w_tr_02', failures: 4, box: 1),
      _card('c3', 'w_tr_03', failures: 0, box: 4),
      _card('c4', 'w_tr_04', failures: 2, box: 3),
    ]);

    expect(entries.length, 3);
    expect(entries.first.cardId, 'c2');
    expect(entries.first.failures, 4);
    expect(entries.first.meaningAr.isNotEmpty, isTrue);
    expect(entries.first.wordEn.isNotEmpty, isTrue);
  });

  test('كلمة ما كايناش فالفهرس ما كتظهرش (بلا معنى مخترع)', () {
    final entries = MistakeReportService.build([
      _card('c1', 'w_does_not_exist', failures: 3),
    ]);
    expect(entries, isEmpty);
  });

  test('needsFocus: غلطتين ولا أكثر، ولا مازال فالصندوق 1', () {
    final entries = MistakeReportService.build([
      _card('c1', 'w_tr_01', failures: 1, box: 1),
      _card('c2', 'w_tr_02', failures: 3, box: 4),
      _card('c3', 'w_tr_03', failures: 1, box: 3),
    ]);
    expect(MistakeReportService.focusCount(entries), 2);
  });

  test('الحد الأقصى كيتحترم', () {
    final cards = List.generate(30, (i) => _card('c$i', 'w_tr_01', failures: i + 1));
    expect(MistakeReportService.build(cards, limit: 5).length, 5);
    expect(MistakeReportService.build(cards).length, 20);
  });
}
