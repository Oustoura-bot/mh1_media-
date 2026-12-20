import 'package:flutter_test/flutter_test.dart';
import 'package:befahm/core/services/curriculum_service.dart';
import 'package:befahm/core/services/production_exercise_service.dart';
import 'package:befahm/data/datasources/local/content/comprehensive_curriculum_data.dart';

/// B2 وC1: مهام إنتاج حقيقية (تلخيص، رد على اعتراض، رسالة قصيرة)
/// بمعايير تصحيح واضحة، وC1 موضح بلي تمهيدي.
void main() {
  final lessons = ComprehensiveCurriculumData.allLessons;
  final b2 = lessons.where((l) => l.cefrLevel == 'B2').toList();
  final c1 = lessons.where((l) => l.cefrLevel == 'C1').toList();

  test('B2 and C1 lessons get summary, objection and message tasks', () {
    expect(b2, isNotEmpty);
    expect(c1, isNotEmpty);
    for (final lesson in [...b2, ...c1]) {
      final types = ProductionExerciseService.promptsForLesson(lesson)
          .map((p) => p.type)
          .toSet();
      expect(types, containsAll(['summary', 'objection', 'message']), reason: lesson.id);
      for (final prompt in ProductionExerciseService.promptsForLesson(lesson)) {
        expect(prompt.checklistAr, isNotEmpty, reason: '${lesson.id}/${prompt.type}');
        expect(prompt.instructionAr, isNotEmpty, reason: '${lesson.id}/${prompt.type}');
      }
    }
  });

  test('A1 and A2 lessons keep the short compose and situation tasks only', () {
    for (final lesson in lessons.where((l) => l.cefrLevel == 'A1' || l.cefrLevel == 'A2')) {
      final types = ProductionExerciseService.promptsForLesson(lesson)
          .map((p) => p.type)
          .toSet();
      expect(types.contains('summary'), isFalse, reason: lesson.id);
      expect(types.contains('message'), isFalse, reason: lesson.id);
    }
  });

  test('the summary task asks for at least three sentences', () {
    final lesson = b2.first;
    final prompt = ProductionExerciseService.promptsForLesson(lesson)
        .firstWhere((p) => p.type == 'summary');
    final short = ProductionExerciseService.evaluate(
      prompt: prompt,
      answer: 'The team built a product.',
    );
    expect(short.checks.any((c) => c.labelAr.contains('جمل') && !c.passed), isTrue);
    expect(short.score, lessThan(1));
  });

  test('the objection task wants an acknowledgement and a reason', () {
    final lesson = b2.first;
    final prompt = ProductionExerciseService.promptsForLesson(lesson)
        .firstWhere((p) => p.type == 'objection');
    final missing = ProductionExerciseService.evaluate(
      prompt: prompt,
      answer: 'No. It is wrong. Do it my way.',
    );
    expect(
      missing.checks.any((c) => c.labelAr.contains('تعبيراً') && !c.passed),
      isTrue,
    );
    final good = ProductionExerciseService.evaluate(
      prompt: prompt,
      answer: 'I see your point because the price matters. What if we start smaller?',
    );
    expect(good.checks.any((c) => c.labelAr.contains('تعبيراً')), isTrue);
    expect(
      good.checks.where((c) => c.labelAr.contains('تعبيراً')).every((c) => c.passed),
      isTrue,
    );
  });

  test('the short message task checks the closing', () {
    final lesson = c1.first;
    final prompt = ProductionExerciseService.promptsForLesson(lesson)
        .firstWhere((p) => p.type == 'message');
    final withoutClosing = ProductionExerciseService.evaluate(
      prompt: prompt,
      answer: 'I am writing about my booking. The room was noisy. Can you help me?',
    );
    expect(
      withoutClosing.checks.any((c) => c.labelAr.contains('خاتمة') && !c.passed),
      isTrue,
    );
    final withClosing = ProductionExerciseService.evaluate(
      prompt: prompt,
      answer: 'I am writing about my booking. The room was noisy. Can you help me? '
          'Best regards.',
    );
    expect(
      withClosing.checks.firstWhere((c) => c.labelAr.contains('خاتمة')).passed,
      isTrue,
    );
  });

  test('C1 is labelled as an introductory level in the lesson screen', () {
    for (final lesson in c1) {
      final content = CurriculumService.contentFromLesson(lesson);
      expect(content.levelNoteAr, contains('تمهيدي'), reason: lesson.id);
    }
    for (final lesson in b2) {
      final content = CurriculumService.contentFromLesson(lesson);
      expect(content.levelNoteAr.isEmpty, isTrue, reason: lesson.id);
    }
  });
}
