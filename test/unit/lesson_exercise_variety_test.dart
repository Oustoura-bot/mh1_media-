import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:befahm/core/services/lesson_exercise_builder.dart';
import 'package:befahm/data/datasources/local/content/comprehensive_curriculum_data.dart';

/// تنويع التمارين: كل درس كيولّد أنواع متعددة، والمحاولة كتبدل الأسئلة.
void main() {
  final lessons = ComprehensiveCurriculumData.allLessons;

  test('every lesson can produce at least four exercises', () {
    for (final lesson in lessons) {
      final pool = LessonExerciseBuilder.buildPool(lesson);
      expect(pool.length, greaterThanOrEqualTo(4), reason: lesson.id);
    }
  });

  test('a lesson produces several exercise types, not just one', () {
    final lesson = ComprehensiveCurriculumData.getLessonById('lsn_tr_01')!;
    final types = LessonExerciseBuilder.buildPool(lesson)
        .map((q) => (q['type'] ?? '').toString())
        .toSet();

    expect(types.length, greaterThanOrEqualTo(3), reason: types.join(', '));
    expect(types, contains('mcq'));
    expect(types, contains('order'));
  });

  test('multiple choice items always carry the right answer and an explanation', () {
    for (final lesson in lessons.take(12)) {
      for (final q in LessonExerciseBuilder.buildPool(lesson)) {
        if ((q['type'] ?? '') == 'order') continue;
        final options = List<String>.from(q['options'] as List);
        expect(options.length, greaterThanOrEqualTo(2), reason: lesson.id);
        final index = q['correctIndex'] as int;
        expect(index, inInclusiveRange(0, options.length - 1), reason: lesson.id);
        expect((q['explanation'] ?? '').toString().isNotEmpty, isTrue,
            reason: lesson.id);
      }
    }
  });

  test('word order exercises keep exactly the words of the answer', () {
    final lesson = ComprehensiveCurriculumData.getLessonById('lsn_tr_02')!;
    final orderItems = LessonExerciseBuilder.buildPool(lesson)
        .where((q) => q['type'] == 'order')
        .toList();

    expect(orderItems.isNotEmpty, isTrue);
    for (final q in orderItems) {
      final words = List<String>.from(q['words'] as List);
      final answer = (q['answer'] as String).split(RegExp(r'\s+'));
      final a = words.map((w) => w.toLowerCase()).toList()..sort();
      final b = answer.map((w) => w.toLowerCase()).toList()..sort();
      expect(a, equals(b));
    }
  });

  test('an attempt mixes types and rotates between attempts', () {
    final lesson = ComprehensiveCurriculumData.getLessonById('lsn_wk_01')!;
    final first = LessonExerciseBuilder.selectForAttempt(lesson,
        count: 6, random: Random(7));
    final second = LessonExerciseBuilder.selectForAttempt(lesson,
        count: 6, random: Random(99));

    expect(first.length, 6);
    expect(second.length, 6);
    expect(first.map((q) => q['type']).toSet().length,
        greaterThanOrEqualTo(3));

    final firstQuestions = first.map((q) => q['questionEn'] ?? q['question']).toList();
    final secondQuestions = second.map((q) => q['questionEn'] ?? q['question']).toList();
    expect(firstQuestions, isNot(equals(secondQuestions)),
        reason: 'each attempt should ask a different set');
  });

  test('authored exercises are kept in the pool', () {
    final lesson = ComprehensiveCurriculumData.getLessonById('lsn_tr_01')!;
    final authored = (lesson.exercises.first['question'] ?? '').toString();
    final pool = LessonExerciseBuilder.buildPool(lesson);

    expect(pool.any((q) => (q['question'] ?? '').toString() == authored), isTrue);
  });

  test('order answers are graded without punctuation or case sensitivity', () {
    final question = <String, dynamic>{
      'type': 'order',
      'answer': 'Could you please check my bags?',
    };

    expect(LessonExerciseBuilder.isCorrect(question, 'could you please check my bags'),
        isTrue);
    expect(LessonExerciseBuilder.isCorrect(question, 'you could check please bags'),
        isFalse);
  });
}
