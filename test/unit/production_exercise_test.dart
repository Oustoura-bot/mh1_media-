import 'package:flutter_test/flutter_test.dart';
import 'package:befahm/core/services/production_exercise_service.dart';
import 'package:befahm/data/datasources/local/content/comprehensive_curriculum_data.dart';

/// تمارين الإنتاج: المتعلم كيكتب جملة، والتصحيح محلي بقواعد ثابتة بلا إنترنت.
void main() {
  final lesson = ComprehensiveCurriculumData.getLessonById('lsn_tr_01')!;

  ProductionPrompt composePrompt() => ProductionExerciseService
      .promptsForLesson(lesson)
      .firstWhere((p) => p.type == 'compose');

  test('every lesson offers a compose prompt and a situation prompt', () {
    for (final l in ComprehensiveCurriculumData.allLessons.take(20)) {
      final prompts = ProductionExerciseService.promptsForLesson(l);
      expect(prompts.isNotEmpty, isTrue, reason: l.id);
      expect(prompts.map((p) => p.type), contains('compose'), reason: l.id);
      for (final p in prompts) {
        expect(p.instructionAr.isNotEmpty, isTrue, reason: l.id);
        expect(p.checklistAr.isNotEmpty, isTrue, reason: l.id);
      }
    }
  });

  test('compose prompts ask for real vocabulary words from the lesson', () {
    final prompt = composePrompt();
    expect(prompt.requiredWords.length, 2);
    final lessonWords =
        lesson.vocabulary.map((w) => (w['en'] ?? '').toLowerCase()).toSet();
    for (final word in prompt.requiredWords) {
      expect(lessonWords.contains(word.toLowerCase()), isTrue, reason: word);
    }
    expect(prompt.sampleAnswers.isNotEmpty, isTrue);
  });

  test('a clean answer scores high and needs no correction', () {
    final prompt = composePrompt();
    final answer = 'I keep my passport and boarding pass in one bag.';
    final feedback =
        ProductionExerciseService.evaluate(prompt: prompt, answer: answer);

    expect(feedback.score, greaterThanOrEqualTo(0.9));
    expect(feedback.correctedSentence, answer);
    expect(feedback.failedChecks, isEmpty);
    expect(feedback.disclaimerAr, contains('محلي'));
  });

  test('subject-verb agreement mistakes are caught and corrected', () {
    final prompt = composePrompt();
    final feedback = ProductionExerciseService.evaluate(
      prompt: prompt,
      answer: 'i is happy with my passport and boarding pass.',
    );

    final agreement = feedback.checks
        .firstWhere((c) => c.labelAr.contains('تطابق'));
    expect(agreement.passed, isFalse);
    expect(feedback.correctedSentence, contains('I am happy'));
    expect(feedback.correctedSentence, startsWith('I'));
  });

  test('a/an mistakes are caught and corrected', () {
    final prompt = composePrompt();
    final feedback = ProductionExerciseService.evaluate(
      prompt: prompt,
      answer: 'I have a apple and a passport with my boarding pass.',
    );

    final article = feedback.checks.firstWhere((c) => c.labelAr.contains('a / an'));
    expect(article.passed, isFalse);
    expect(feedback.correctedSentence, contains('an apple'));
  });

  test('a missing required word is reported', () {
    final prompt = composePrompt();
    final feedback = ProductionExerciseService.evaluate(
      prompt: prompt,
      answer: 'I keep my passport in my bag.',
    );

    final missing = feedback.checks
        .where((c) => c.labelAr.contains('استعملت الكلمة'))
        .where((c) => !c.passed)
        .toList();
    expect(missing, isNotEmpty);
  });

  test('punctuation and capital letter are added when missing', () {
    final prompt = composePrompt();
    final feedback = ProductionExerciseService.evaluate(
      prompt: prompt,
      answer: 'my passport and boarding pass are ready',
    );

    expect(feedback.correctedSentence, 'My passport and boarding pass are ready.');
    expect(
      feedback.checks.firstWhere((c) => c.labelAr.contains('حرف كبير')).passed,
      isFalse,
    );
    expect(
      feedback.checks.firstWhere((c) => c.labelAr.contains('ترقيم')).passed,
      isFalse,
    );
  });

  test('a repeated word is flagged and removed', () {
    final prompt = composePrompt();
    final feedback = ProductionExerciseService.evaluate(
      prompt: prompt,
      answer: 'I keep the the passport and boarding pass.',
    );

    expect(
      feedback.checks.firstWhere((c) => c.labelAr.contains('تكرار')).passed,
      isFalse,
    );
    expect(feedback.correctedSentence, isNot(contains('the the')));
  });

  test('an empty answer never crashes and asks for an attempt', () {
    final prompt = composePrompt();
    final feedback =
        ProductionExerciseService.evaluate(prompt: prompt, answer: '   ');

    expect(feedback.score, lessThan(0.5));
    expect(feedback.summaryAr, contains('ما كتبتي'));
  });
}
