import 'package:flutter_test/flutter_test.dart';

import '../../lib/core/enums/cefr_level.dart';
import '../../lib/core/services/paragraph_evaluator.dart';
import '../../lib/data/datasources/local/content/paragraph_types_data.dart';

/// أنواع الفقرات: البنية، الروابط، النموذج، والتمارين — كلشي محلي.
void main() {
  test('the five types are there, argumentative first', () {
    expect(ParagraphTypesData.types.length, 5);
    expect(ParagraphTypesData.types.first.code, 'argumentative');
    expect(ParagraphTypesData.defaultType.code, 'argumentative');
    final codes = ParagraphTypesData.types.map((type) => type.code).toSet();
    expect(codes.length, 5);
    expect(codes, containsAll(<String>[
      'argumentative',
      'descriptive',
      'narrative',
      'expository',
      'opinion',
    ]));
    for (final type in ParagraphTypesData.types) {
      expect(ParagraphTypesData.byCode(type.code), same(type));
      expect(type.labelAr.trim(), isNotEmpty);
      expect(type.labelEn.trim(), isNotEmpty);
      expect(type.descAr.trim(), isNotEmpty);
      expect(type.whenAr.trim(), isNotEmpty);
      expect(type.modelTitleAr.trim(), isNotEmpty);
      expect(type.mistakesAr, isNotEmpty);
    }
    expect(ParagraphTypesData.byCode('unknown'), isNull);
  });

  test('every type teaches a full structure with at least four steps', () {
    for (final type in ParagraphTypesData.types) {
      expect(type.structure.length, greaterThanOrEqualTo(4),
          reason: type.code);
      for (final step in type.structure) {
        expect(step.labelAr.trim(), isNotEmpty, reason: type.code);
        expect(step.hintAr.trim(), isNotEmpty, reason: type.code);
      }
    }
    // الحجاجية عندها خمس خطوات: أطروحة، حجة، مثال، حجة، خاتمة.
    expect(ParagraphTypesData.argumentative.structure.length, 5);
  });

  test('every type has its own connectors and a full model paragraph', () {
    for (final type in ParagraphTypesData.types) {
      expect(type.connectorGroups.length, greaterThanOrEqualTo(2),
          reason: type.code);
      for (final group in type.connectorGroups) {
        expect(group.labelAr.trim(), isNotEmpty, reason: type.code);
        expect(group.hintAr.trim(), isNotEmpty, reason: type.code);
        expect(group.items.length, greaterThanOrEqualTo(2), reason: type.code);
        for (final item in group.items) {
          expect(item.trim(), isNotEmpty, reason: type.code);
        }
      }
      expect(type.allConnectors.length, greaterThanOrEqualTo(6),
          reason: type.code);

      expect(type.modelParagraph.length, greaterThanOrEqualTo(4),
          reason: type.code);
      for (final sentence in type.modelParagraph) {
        expect(sentence.en.trim(), isNotEmpty, reason: type.code);
        expect(sentence.ar.trim(), isNotEmpty, reason: type.code);
        expect(ParagraphEvaluator.words(sentence.en).length,
            greaterThanOrEqualTo(3),
            reason: '${type.code}: جملة قصيرة: ${sentence.en}');
      }
      // النموذج خاصو يبان بحال فقرة واحدة كاملة.
      final sentences =
          ParagraphEvaluator.sentences(type.modelParagraphText);
      expect(sentences.length, type.modelParagraph.length, reason: type.code);
      expect(ParagraphEvaluator.startsWithCapital(sentences), isTrue,
          reason: type.code);
      expect(ParagraphEvaluator.endsWithPunctuation(type.modelParagraphText),
          isTrue,
          reason: type.code);
    }
  });

  test('the connectors of one type are not the connectors of another', () {
    final argumentative = ParagraphTypesData.argumentative.allConnectors;
    final narrative = ParagraphTypesData.narrative.allConnectors;
    expect(argumentative, contains('moreover'));
    expect(argumentative, contains('in conclusion'));
    expect(narrative, contains('suddenly'));
    expect(narrative, contains('after that'));
    // الروابط ديال السرد ماشي هي ديال الحجاج.
    expect(narrative, isNot(contains('moreover')));
  });

  test('every type has exercises at the level of the learner', () {
    for (final type in ParagraphTypesData.types) {
      final list = ParagraphTypesData.exercisesFor(type);
      expect(list.length, greaterThanOrEqualTo(2), reason: type.code);
      for (final exercise in list) {
        expect(exercise.type, same(type), reason: exercise.id);
        expect(exercise.levelCode, isNotEmpty);
        expect(exercise.titleShortAr.trim(), isNotEmpty, reason: exercise.id);
        expect(exercise.topicAr.trim(), isNotEmpty, reason: exercise.id);
        expect(exercise.topicEn.trim(), isNotEmpty, reason: exercise.id);
        expect(exercise.guideAr.trim(), isNotEmpty, reason: exercise.id);
        expect(exercise.keyWords.length, greaterThanOrEqualTo(4),
            reason: exercise.id);
        expect(exercise.keyWords.toSet().length, exercise.keyWords.length,
            reason: '${exercise.id}: كلمة مكررة');
        expect(exercise.minWords, greaterThan(20), reason: exercise.id);
        expect(exercise.maxWords, greaterThan(exercise.minWords),
            reason: exercise.id);
        expect(exercise.minLinkWords, greaterThanOrEqualTo(2),
            reason: exercise.id);
        expect(exercise.minKeyWords, 0, reason: exercise.id);
        // البنية والروابط كيجيو من النوع، ماشي من التمرين.
        expect(exercise.structure, isEmpty, reason: exercise.id);
        expect(exercise.steps.length, type.structure.length,
            reason: exercise.id);
        expect(exercise.connectors, type.allConnectors, reason: exercise.id);
      }
      expect(ParagraphTypesData.firstExerciseFor(type, CefrLevel.a1), isNotNull,
          reason: type.code);
      expect(ParagraphTypesData.firstExerciseFor(type, CefrLevel.b1)?.level,
          CefrLevel.b1,
          reason: type.code);
    }
  });

  test('exercise ids are unique and findable', () {
    final ids = <String>{};
    for (final exercise in ParagraphTypesData.exercises) {
      expect(ids.add(exercise.id), isTrue, reason: 'id مكرر: ${exercise.id}');
      expect(ParagraphTypesData.exerciseById(exercise.id), same(exercise));
    }
    expect(ParagraphTypesData.exercises.length, greaterThanOrEqualTo(10));
    expect(ParagraphTypesData.exerciseById('nope'), isNull);
  });

  test('every type has at least four exercises, argumentative the most', () {
    final counts = <String, int>{};
    for (final type in ParagraphTypesData.types) {
      counts[type.code] = ParagraphTypesData.exercisesFor(type).length;
    }
    expect(counts['argumentative'], greaterThanOrEqualTo(6));
    for (final entry in counts.entries) {
      expect(entry.value, greaterThanOrEqualTo(4), reason: entry.key);
    }
    expect(counts['argumentative'],
        counts.values.reduce((a, b) => a > b ? a : b));

    // كل التمارين فمستوى B1 ولا B2 — نفس مستوى 1Bac.
    for (final exercise in ParagraphTypesData.exercises) {
      expect(
        exercise.level == CefrLevel.b1 || exercise.level == CefrLevel.b2,
        isTrue,
        reason: '${exercise.id}: ${exercise.levelCode}',
      );
    }
    expect(ParagraphTypesData.exercises.length, greaterThanOrEqualTo(20));
  });

  test('the argumentative exercises cover the school topics of 1Bac', () {
    final list = ParagraphTypesData.exercisesFor(
      ParagraphTypesData.argumentative,
    );
    expect(list.length, greaterThanOrEqualTo(4));
    final levels = list.map((exercise) => exercise.level).toSet();
    expect(levels, contains(CefrLevel.b1));
    expect(levels, contains(CefrLevel.b2));
  });
}
