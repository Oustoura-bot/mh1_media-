import 'package:flutter_test/flutter_test.dart';

import '../../lib/data/datasources/local/content/grammar_data.dart';

/// دروس القواعد: 21 درس، كل واحد فيه شرح وأمثلة وتمرين صحيح.
void main() {
  test('twenty-one lessons with unique ids and titles', () {
    expect(GrammarData.lessons.length, 21);
    final ids = <String>{};
    final titles = <String>{};
    for (final lesson in GrammarData.lessons) {
      expect(ids.add(lesson.id), isTrue, reason: 'duplicate id ${lesson.id}');
      expect(titles.add(lesson.titleAr), isTrue,
          reason: 'duplicate title ${lesson.titleAr}');
    }
  });

  test('every lesson has an explanation, examples and an exercise', () {
    for (final lesson in GrammarData.lessons) {
      expect(lesson.titleAr.trim().isEmpty, isFalse, reason: lesson.id);
      expect(lesson.titleEn.trim().isEmpty, isFalse, reason: lesson.id);
      expect(lesson.summaryAr.trim().isEmpty, isFalse, reason: lesson.id);
      expect(lesson.explanationAr.length, inInclusiveRange(2, 3),
          reason: '${lesson.id} needs 2-3 short paragraphs');
      expect(lesson.examples.length, inInclusiveRange(4, 6),
          reason: '${lesson.id} needs 4-6 examples');
      expect(lesson.exercises.length, inInclusiveRange(3, 5),
          reason: '${lesson.id} needs 3-5 exercises');
    }
  });

  test('examples are real English with an Arabic translation', () {
    final arabic = RegExp(r'[\u0600-\u06FF]');
    for (final lesson in GrammarData.lessons) {
      for (final example in lesson.examples) {
        final en = example.en.trim();
        expect(en.isEmpty, isFalse, reason: lesson.id);
        expect(arabic.hasMatch(en), isFalse,
            reason: '${lesson.id} example is not English: $en');
        expect(en[0], en[0].toUpperCase(),
            reason: '${lesson.id} example must start with a capital: $en');
        expect('.!?'.contains(en[en.length - 1]), isTrue,
            reason: '${lesson.id} example must end with punctuation: $en');
        expect(arabic.hasMatch(example.ar), isTrue,
            reason: '${lesson.id} example needs an Arabic translation: $en');
      }
    }
  });

  test('every exercise has one correct answer and a clear explanation', () {
    for (final lesson in GrammarData.lessons) {
      for (final exercise in lesson.exercises) {
        expect(exercise.promptAr.trim().isEmpty, isFalse, reason: lesson.id);
        expect(exercise.options.length, inInclusiveRange(3, 4),
            reason: '${lesson.id} exercise needs 3-4 options');
        expect(exercise.correctIndex, inInclusiveRange(0, exercise.options.length - 1),
            reason: '${lesson.id} correctIndex out of range');
        expect(exercise.options.toSet().length, exercise.options.length,
            reason: '${lesson.id} has duplicate options');
        expect(exercise.explanationAr.trim().isEmpty, isFalse,
            reason: '${lesson.id} needs an explanation');
        expect(exercise.correctOption.trim().isEmpty, isFalse, reason: lesson.id);
      }
    }
  });

  test('the beginner list is covered', () {
    final ids = GrammarData.lessons.map((l) => l.id).toSet();
    for (final id in const [
      'present_simple',
      'past_simple',
      'questions',
      'articles',
      'prepositions',
      'comparatives',
      'present_continuous',
      'future_going_to',
      'future_will',
      'plurals',
      'pronouns',
      'modals',
      'there_is_are',
      'countable_uncountable',
      'adverbs',
      'adjective_order',
      'past_continuous',
      'present_perfect',
      'imperatives',
      'possessives',
    ]) {
      expect(ids.contains(id), isTrue, reason: 'missing lesson $id');
    }
  });

  test('findById and indexOf behave', () {
    expect(GrammarData.findById('present_simple'), isNotNull);
    expect(GrammarData.findById('nope'), isNull);
    expect(GrammarData.indexOf('verb_to_be'), 1);
    expect(GrammarData.indexOf('nope'), 0);
    expect(GrammarData.totalExercises, greaterThan(60));
  });
}
