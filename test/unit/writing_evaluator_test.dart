import 'package:flutter_test/flutter_test.dart';

import '../../lib/core/enums/cefr_level.dart';
import '../../lib/core/services/paragraph_evaluator.dart';
import '../../lib/data/datasources/local/content/paragraph_types_data.dart';
import '../../lib/data/datasources/local/content/paragraph_writing_data.dart';
import '../../lib/domain/models/writing_models.dart';

/// تصحيح الفقرة: العد، الفحوصات، وبنية نوع الفقرة — كلشي بلا إنترنت.
void main() {
  ParagraphCheck check(ParagraphEvaluation evaluation, String label) {
    return evaluation.checks.firstWhere((item) => item.labelAr == label);
  }

  ParagraphTask taskFor(CefrLevel level) {
    final task = ParagraphWritingData.forLevel(level);
    expect(task, isNotNull, reason: 'ما كاين حتى موضوع لـ${level.code}');
    return task!;
  }

  /// موضوع مصطنع كنستعملوه باش نصححو الفقرة النموذجية ديال نوع.
  ParagraphTask taskOfType(ParagraphType type) {
    return ParagraphTask(
      id: 'tmp_${type.code}',
      level: CefrLevel.b1,
      type: type,
      titleShortAr: 'تمرين',
      topicAr: 'تمرين',
      topicEn: 'Exercise',
      guideAr: 'كتب فقرة.',
      structure: const [],
      keyWords: const [],
      minWords: 40,
      maxWords: 160,
      minKeyWords: 0,
      minLinkWords: 2,
      modelParagraph: const [],
    );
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

  test('a cue is matched on word boundaries, not inside another word', () {
    expect(ParagraphEvaluator.hasCue('I also like it', 'so'), isFalse);
    expect(ParagraphEvaluator.hasCue('I like it, so I stay', 'so'), isTrue);
    expect(ParagraphEvaluator.hasCue('For example, in my school', 'example'),
        isTrue);
    expect(ParagraphEvaluator.hasCue('This is amazing', 'is a'), isFalse);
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
      expect(evaluation.checks.length, 7, reason: task.id);
    }
  });

  test('every type model paragraph passes the form and the type checks', () {
    for (final type in ParagraphTypesData.types) {
      final text = type.modelParagraphText;
      final sentences = ParagraphEvaluator.sentences(text);
      final typeChecks = ParagraphEvaluator.typeChecksFor(
        type: type,
        sentences: sentences,
      );
      expect(typeChecks, isNotEmpty, reason: type.code);
      final evaluation = ParagraphEvaluator.evaluate(
        task: taskOfType(type),
        text: text,
      );
      final failed = evaluation.failedChecks
          .map((item) => '${item.labelAr}: ${item.detailAr}')
          .join(' | ');
      expect(evaluation.score, 1.0, reason: '${type.code} → $failed');
      expect(evaluation.checks.length, 6 + typeChecks.length,
          reason: type.code);
    }
  });

  test('the argumentative checks look for thesis, two arguments and an end',
      () {
    final task = taskOfType(ParagraphTypesData.argumentative);

    // فقرة وصفية بلا أطروحة ولا حجج: خاصها تطيح ففحوصات النوع.
    final weak = ParagraphEvaluator.evaluate(
      task: task,
      text: 'Football is a popular sport in my city. Many people play it in '
          'the street. The stadium is big and the players are fast. '
          'It is a nice game for everybody.',
    );
    expect(check(weak, 'الأطروحة (جملة الرأي)').passed, isFalse);
    expect(check(weak, 'الحجة الأولى').passed, isFalse);
    expect(check(weak, 'الحجة الثانية').passed, isFalse);
    expect(check(weak, 'الخاتمة').passed, isFalse);
    expect(weak.score, lessThan(0.6));

    // نفس الموضوع ببنية حجاجية: النوع كيتحقق وحدو.
    final strong = ParagraphEvaluator.evaluate(
      task: task,
      text: 'In my opinion, football is the best sport for young people. '
          'First, it keeps the body healthy and strong. '
          'For example, my brother plays every weekend and he is never tired. '
          'Moreover, it teaches children how to work in a team. '
          'In conclusion, for all these reasons, every school should have a '
          'football team.',
    );
    expect(check(strong, 'الأطروحة (جملة الرأي)').passed, isTrue);
    expect(check(strong, 'الحجة الأولى').passed, isTrue);
    expect(check(strong, 'مثال ولا دليل').passed, isTrue);
    expect(check(strong, 'الحجة الثانية').passed, isTrue);
    expect(check(strong, 'الخاتمة').passed, isTrue);
    expect(strong.percent, greaterThan(weak.percent));
  });

  test('a real argumentative paragraph passes even without stock formulas',
      () {
    final task = taskOfType(ParagraphTypesData.argumentative);
    // بلا «In my opinion» وبلا «Moreover»: غير رأي واضح + أسباب + دليل.
    const text = 'School uniforms make all students equal. They are cheaper '
        'than expensive clothes, so poor families do not feel different. '
        'My cousin stopped buying costly clothes when his school changed the '
        'rule, and he told me that he feels equal now. Teachers spend less time '
        'on clothes and more time on lessons. For these reasons, uniforms help '
        'students and teachers in every school.';
    final evaluation = ParagraphEvaluator.evaluate(task: task, text: text);
    final failed = evaluation.failedChecks
        .map((item) => '${item.labelAr}: ${item.detailAr}')
        .join(' | ');
    expect(evaluation.structurePassed, evaluation.structureTotal,
        reason: failed);
    expect(evaluation.structurePercent, 100, reason: failed);
  });

  test('connectors without a real argument do not pass as argumentative', () {
    final task = taskOfType(ParagraphTypesData.argumentative);
    // كل الروابط واجدة، ولكن كل جملة كتعاود نفس الأطروحة.
    const text = 'In my opinion, school is very good for all the students. '
        'First, school is very good for all the students. '
        'Moreover, school is very good and it is important for everybody. '
        'For example, school is good and the students like it. '
        'In conclusion, school is good for all the students in the world.';
    final evaluation = ParagraphEvaluator.evaluate(task: task, text: text);
    // الحجة الثانية خاصها تكون جديدة: هادي كتعاود الأولى.
    expect(check(evaluation, 'الحجة الثانية').passed, isFalse);
    // والفقرة كاملة كتعاود نفس الكلمات، فما كايناش أفكار جديدة.
    expect(check(evaluation, 'أفكار جديدة (بلا تكرار)').passed, isFalse);
    expect(check(evaluation, 'مثال ولا دليل').passed, isFalse);
    expect(evaluation.structurePassed, lessThan(evaluation.structureTotal));
    expect(evaluation.structurePercent, lessThan(60));
  });

  test('a description of a school is descriptive, not argumentative', () {
    const text = 'My school is a big, quiet place in the middle of my city. '
        'It has three floors, a red door and a large playground behind the '
        'building. Near the entrance, there is a small garden with green trees '
        'and white flowers. You can hear the students in the morning and smell '
        'the mint from the garden. Finally, I feel calm in my school because '
        'the teachers are kind and the classrooms are full of light.';

    final asArgumentative = ParagraphEvaluator.evaluate(
      task: taskOfType(ParagraphTypesData.argumentative),
      text: text,
    );
    expect(check(asArgumentative, 'الأطروحة (جملة الرأي)').passed, isFalse);
    expect(check(asArgumentative, 'الحجة الأولى').passed, isFalse);
    expect(asArgumentative.structurePercent, lessThan(70));

    final asDescriptive = ParagraphEvaluator.evaluate(
      task: taskOfType(ParagraphTypesData.descriptive),
      text: text,
    );
    expect(asDescriptive.structurePassed, asDescriptive.structureTotal);
    expect(asDescriptive.structurePercent, 100);
  });

  test('a narrative without past verbs fails the narrative check', () {
    final task = taskOfType(ParagraphTypesData.narrative);
    final evaluation = ParagraphEvaluator.evaluate(
      task: task,
      text: 'Yesterday I go to the market with my mother. '
          'Then we buy some fruit and we see my uncle. '
          'After that we drink tea in a small cafe near the market. '
          'In the end I feel happy because we spend the morning together.',
    );
    expect(check(evaluation, 'البداية: الزمان والمكان').passed, isTrue);
    expect(check(evaluation, 'تسلسل الأحداث').passed, isTrue);
    expect(check(evaluation, 'الأفعال فالماضي').passed, isFalse);
  });

  test('an empty paragraph is reported as empty with zero score', () {
    final task = taskFor(CefrLevel.a1);
    final evaluation = ParagraphEvaluator.evaluate(task: task, text: '   ');
    expect(evaluation.isEmpty, isTrue);
    expect(evaluation.score, 0);
    expect(evaluation.wordCount, 0);
    expect(evaluation.checks.every((item) => !item.passed), isTrue);
  });

  test('an empty typed paragraph reports the type checks too', () {
    final task = taskOfType(ParagraphTypesData.argumentative);
    final evaluation = ParagraphEvaluator.evaluate(task: task, text: ' ');
    expect(evaluation.isEmpty, isTrue);
    expect(evaluation.score, 0);
    expect(evaluation.checks.length, 6 + 6);
    expect(evaluation.summaryAr, contains('حجاجية'));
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
