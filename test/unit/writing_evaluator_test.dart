import 'package:flutter_test/flutter_test.dart';

import '../../lib/core/enums/cefr_level.dart';
import '../../lib/core/services/paragraph_evaluator.dart';
import '../../lib/data/datasources/local/content/paragraph_writing_data.dart';
import '../../lib/domain/models/writing_models.dart';

/// تصحيح الفقرة: العد، الفحوصات، والنقاط — كلشي بلا إنترنت.
void main() {
  ParagraphCheck check(ParagraphEvaluation evaluation, String label) {
    return evaluation.checks.firstWhere((item) => item.labelAr == label);
  }

  ParagraphTask taskFor(CefrLevel level) {
    final task = ParagraphWritingData.forLevel(level);
    expect(task, isNotNull, reason: 'ما كاين حتى موضوع لـ${level.code}');
    return task!;
  }

  test('words and sentences are counted the way a learner expects', () {
    const text = 'I am happy.  My family is small! Is it?';
    expect(ParagraphEvaluator.words(text).length, 9);
    expect(ParagraphEvaluator.sentences(text).length, 3);
    expect(ParagraphEvaluator.words('   '), isEmpty);
    expect(ParagraphEvaluator.sentences('   '), isEmpty);
  });

  test('a key word counts with a simple inflection', () {
    final tokens = ParagraphEvaluator.words('She works here and he is working.');
    expect(ParagraphEvaluator.containsWord(tokens, 'work'), isTrue);
    expect(ParagraphEvaluator.containsWord(tokens, 'family'), isFalse);
  });

  test('every level topic model paragraph passes all the checks', () {
    for (final task in ParagraphWritingData.tasks) {
      final evaluation = ParagraphEvaluator.evaluate(
        task: task,
        text: task.modelParagraphText,
      );
      final failed = evaluation.failedChecks
          .map((item) => '${item.labelAr}: ${item.detailAr}')
          .join(' | ');
      expect(evaluation.score, 1.0, reason: '${task.id} → $failed');
      expect(evaluation.percent, 100);
      expect(evaluation.isEmpty, isFalse);
    }
  });

  test('an empty paragraph is reported as empty with zero score', () {
    final task = taskFor(CefrLevel.a1);
    final evaluation = ParagraphEvaluator.evaluate(task: task, text: '   ');
    expect(evaluation.isEmpty, isTrue);
    expect(evaluation.score, 0);
    expect(evaluation.wordCount, 0);
    expect(evaluation.checks.every((item) => !item.passed), isTrue);
  });

  test('a short paragraph fails the word count but passes punctuation', () {
    final task = taskFor(CefrLevel.b1);
    final evaluation = ParagraphEvaluator.evaluate(
      task: task,
      text: 'My job is hard. I like it. We work a lot. It is fine.',
    );
    expect(evaluation.wordCount, lessThan(task.minWords));
    expect(check(evaluation, 'عدد الكلمات').passed, isFalse);
    expect(check(evaluation, 'علامة الترقيم فالآخر').passed, isTrue);
    expect(evaluation.score, lessThan(1.0));
  });

  test('a lowercase sentence start and a missing full stop are caught', () {
    final task = taskFor(CefrLevel.a2);
    final evaluation = ParagraphEvaluator.evaluate(
      task: task,
      text: 'on the weekend I cook dinner with my mother and we plan the week. '
          'First, I buy bread because the shops are cheap, but I am tired. '
          'Finally, I sleep early and I start Monday with a clear head',
    );
    expect(check(evaluation, 'الحرف الكبير فالبداية').passed, isFalse);
    expect(check(evaluation, 'علامة الترقيم فالآخر').passed, isFalse);
    expect(evaluation.usedKeyWords, contains('weekend'));
    expect(evaluation.usedKeyWords, contains('cook'));
    expect(evaluation.usedLinkWords, contains('first'));
  });

  test('missing key words and link words are listed for the learner', () {
    final task = taskFor(CefrLevel.c1);
    final evaluation = ParagraphEvaluator.evaluate(
      task: task,
      text: 'I think the idea is good. People should change. '
          'The town needs more time and money. Thank you very much.',
    );
    expect(check(evaluation, 'كلمات المستوى').passed, isFalse);
    expect(check(evaluation, 'روابط الربط').passed, isFalse);
    expect(evaluation.missingKeyWords, isNotEmpty);
    expect(evaluation.missingKeyWords.length, task.keyWords.length);
    expect(evaluation.usedLinkWords, isEmpty);
  });

  test('a very short sentence is reported as incomplete', () {
    final task = taskFor(CefrLevel.a1);
    final evaluation = ParagraphEvaluator.evaluate(
      task: task,
      text: 'Yes. My family is small and happy. We live in a house. '
          'My mother works and my father works. Finally we talk every evening.',
    );
    expect(check(evaluation, 'جملة كاملة').passed, isFalse);
  });

  test('summary and disclaimer are in Arabic and never empty', () {
    final task = taskFor(CefrLevel.b2);
    final evaluation = ParagraphEvaluator.evaluate(
      task: task,
      text: task.modelParagraphText,
    );
    expect(evaluation.summaryAr.trim(), isNotEmpty);
    expect(ParagraphEvaluator.disclaimerAr.trim(), isNotEmpty);
    expect(evaluation.checks.length, 7);
  });
}
