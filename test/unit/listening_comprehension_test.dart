import 'package:flutter_test/flutter_test.dart';
import 'package:befahm/core/services/listening_comprehension_service.dart';
import 'package:befahm/data/datasources/local/content/comprehensive_curriculum_data.dart';

/// أسئلة الفهم بعد الاستماع: كل درس فيه حوار كافي خاصو أسئلة صحيحة،
/// والجواب الصحيح خاصو يكون واحد وكاين فالخيارات.
void main() {
  final lessons = ComprehensiveCurriculumData.allLessons;

  test('every lesson with a full dialogue gets listening questions', () {
    for (final lesson in lessons) {
      final lines = lesson.dialogue
          .where((line) => (line['en'] ?? '').trim().isNotEmpty)
          .length;
      if (lines < 3) continue;
      final questions = ListeningComprehensionService.build(lesson);
      expect(questions, isNotEmpty, reason: '${lesson.id} has no listening questions');
      expect(questions.length, lessThanOrEqualTo(3), reason: lesson.id);
    }
  });

  test('every listening question has valid, unique options', () {
    for (final lesson in lessons) {
      for (final question in ListeningComprehensionService.build(lesson)) {
        expect(question.questionAr.trim().isEmpty, isFalse, reason: lesson.id);
        expect(question.options.length, greaterThanOrEqualTo(3), reason: lesson.id);
        expect(
          question.correctIndex,
          inInclusiveRange(0, question.options.length - 1),
          reason: lesson.id,
        );
        expect(
          question.options.toSet().length,
          question.options.length,
          reason: '${lesson.id}: repeated option',
        );
        expect(question.explanationAr.trim().isEmpty, isFalse, reason: lesson.id);
      }
    }
  });

  test('the correct answer is not always the first option', () {
    final positions = <int>{};
    for (final lesson in lessons) {
      for (final question in ListeningComprehensionService.build(lesson)) {
        positions.add(question.correctIndex);
      }
    }
    expect(positions.length, greaterThan(1));
  });

  test('a lesson with no dialogue gets no questions instead of crashing', () {
    const empty = CurriculumLessonData(
      id: 'lsn_empty',
      topicKey: 'test',
      topicNameAr: 'اختبار',
      topicNameEn: 'Test',
      lessonNumber: 1,
      cefrLevel: 'A1',
      titleAr: 'اختبار',
      titleEn: 'Test',
      summaryAr: 'اختبار',
      vocabulary: [],
      phrases: [],
      dialogue: [],
      exercises: [],
    );
    expect(ListeningComprehensionService.build(empty), isEmpty);
  });
}
