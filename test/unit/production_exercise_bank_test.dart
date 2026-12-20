import 'package:flutter_test/flutter_test.dart';
import 'package:befahm/core/services/production_exercise_service.dart';
import 'package:befahm/data/datasources/local/content/comprehensive_curriculum_data.dart';
import 'package:befahm/data/datasources/local/content/production_exercise_bank.dart';

/// بنك تمارين الإنتاج: 56 تمريناً متدرجاً من A1 حتى B2، كل واحد فيه كلمتين
/// من درس موجود فالتطبيق، وموقف واضح، وجواب نموذجي كيدوز من نفس الفحوصات.
void main() {
  final exercises = ProductionExerciseBank.exercises;
  const levelOrder = ['A1', 'A2', 'B1', 'B2'];

  CurriculumLessonData? lessonById(String id) {
    for (final lesson in ComprehensiveCurriculumData.allLessons) {
      if (lesson.id == id) {
        return lesson;
      }
    }
    return null;
  }

  test('the bank has at least 50 exercises, graded from A1 to B2', () {
    expect(exercises.length, greaterThanOrEqualTo(50));

    var lastIndex = 0;
    for (final exercise in exercises) {
      final index = levelOrder.indexOf(exercise.level);
      expect(index, greaterThanOrEqualTo(0),
          reason: '${exercise.id}: unknown level "${exercise.level}"');
      expect(index, greaterThanOrEqualTo(lastIndex),
          reason: '${exercise.id} breaks the A1 → B2 order');
      lastIndex = index;
    }

    // كل مستوى خاصو يكون فيه تمارين كافيين، ماشي غير تمرين ولا جوج.
    for (final level in ProductionExerciseBank.levels) {
      expect(ProductionExerciseBank.byLevel(level).length,
          greaterThanOrEqualTo(10),
          reason: 'level $level is too thin');
    }
  });

  test('every exercise is well formed: id, level, words inside the prompt', () {
    final ids = <String>{};
    final instructions = <String>{};

    for (final exercise in exercises) {
      expect(ids.add(exercise.id), isTrue,
          reason: 'duplicate id ${exercise.id}');
      expect(exercise.level.isNotEmpty, isTrue, reason: exercise.id);
      expect(exercise.requiredWords.length, 2, reason: exercise.id);
      expect(exercise.situationAr.trim().isNotEmpty, isTrue,
          reason: '${exercise.id}: the hint is empty');
      expect(exercise.checklistAr.isNotEmpty, isTrue, reason: exercise.id);
      expect(exercise.sampleAnswers, isNotEmpty, reason: exercise.id);

      // الكلمات المطلوبة خاصها تكون باينة فنص التمرين، وإلا المتعلم ما
      // كيعرفش شنو خاصو يستعمل.
      final prompt = exercise.instructionAr.toLowerCase();
      for (final word in exercise.requiredWords) {
        expect(word.trim().isNotEmpty, isTrue, reason: exercise.id);
        expect(prompt.contains(word.toLowerCase()), isTrue,
            reason: '${exercise.id}: the prompt does not mention "$word"');
      }

      // بلا نشرة معاودة: كل تمرين عندو صياغة خاصة بيه.
      expect(instructions.add(exercise.instructionAr), isTrue,
          reason: 'duplicate instruction in ${exercise.id}');
    }
  });

  test('no two exercises ask for the same pair of words', () {
    final pairs = <String>{};
    for (final exercise in exercises) {
      final key = exercise.requiredWords.map((w) => w.toLowerCase()).toList()
        ..sort();
      expect(pairs.add(key.join(' + ')), isTrue,
          reason: '${exercise.id} repeats the pair ${key.join(' + ')}');
    }
  });

  test('the target words come from the vocabulary of a real lesson', () {
    for (final exercise in exercises) {
      final lesson = lessonById(exercise.lessonId);
      expect(lesson, isNotNull,
          reason: '${exercise.id}: unknown lesson "${exercise.lessonId}"');

      final vocabulary = lesson!.vocabulary
          .map((word) => (word['en'] ?? '').toLowerCase())
          .toList();
      for (final word in exercise.requiredWords) {
        expect(
          vocabulary.any((entry) => entry.contains(word.toLowerCase())),
          isTrue,
          reason: '${exercise.id}: "$word" is not in ${exercise.lessonId}',
        );
      }
    }
  });

  test('every model answer passes the app\'s own checks', () {
    for (final exercise in exercises) {
      final answer = exercise.sampleAnswers.first;
      final feedback = ProductionExerciseService.evaluate(
        prompt: exercise,
        answer: answer,
      );

      expect(
        feedback.score,
        1.0,
        reason: '${exercise.id}: '
            '${feedback.failedChecks.map((c) => c.labelAr).join(', ')}',
      );
      expect(feedback.correctedSentence, answer, reason: exercise.id);
    }
  });

  test('a weak answer to a bank exercise is still caught and corrected', () {
    final prompt = exercises.first;
    final feedback = ProductionExerciseService.evaluate(
      prompt: prompt,
      answer: 'i has my passport and boarding pass',
    );

    expect(feedback.score, lessThan(1.0));
    expect(feedback.correctedSentence, contains('I have'));
    expect(feedback.correctedSentence, endsWith('.'));
    expect(
      feedback.checks.firstWhere((c) => c.labelAr.contains('حرف كبير')).passed,
      isFalse,
    );
  });

  test('the level counts add up to the whole bank', () {
    final counts = ProductionExerciseBank.countByLevel;
    expect(counts.keys, containsAll(ProductionExerciseBank.levels));
    final total = counts.values.fold<int>(0, (sum, count) => sum + count);
    expect(total, exercises.length);
  });
}
