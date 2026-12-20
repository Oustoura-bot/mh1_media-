import 'package:flutter_test/flutter_test.dart';
import 'package:befahm/data/datasources/local/content/comprehensive_curriculum_data.dart';

/// كل درس فالمسار خاصو هدف أداء قابل للقياس، ماشي غير ملخص.
/// الهدف كيتكتب بصيغة «هدف الدرس: بعد هذا الدرس تقدر + فعل ملموس»،
/// باش المتعلم يعرف شنو خاصو يولي قادر يدير فآخر الدرس.
void main() {
  final lessons = ComprehensiveCurriculumData.allLessons;

  test('every lesson in the plan states a measurable objective', () {
    for (final lesson in lessons) {
      expect(
        lesson.objectiveAr.trim().isNotEmpty,
        isTrue,
        reason: '${lesson.id} (${lesson.cefrLevel}) has no objectiveAr',
      );
      expect(lesson.objectiveAr, startsWith('هدف الدرس'), reason: lesson.id);
      expect(lesson.objectiveAr, contains('تقدر'), reason: lesson.id);
    }
  });

  test('the objective is an action, not a copy of the summary', () {
    for (final lesson in lessons) {
      expect(lesson.objectiveAr, isNot(equals(lesson.summaryAr)), reason: lesson.id);
      expect(lesson.objectiveAr.length, greaterThan(30), reason: lesson.id);
    }
  });

  test('A1 to C1 lessons are all covered', () {
    for (final level in const ['A1', 'A2', 'B1', 'B2', 'C1']) {
      final inLevel = lessons.where((l) => l.cefrLevel == level).toList();
      expect(inLevel, isNotEmpty, reason: level);
      for (final lesson in inLevel) {
        expect(lesson.objectiveAr, contains('تقدر'), reason: '${level}/${lesson.id}');
      }
    }
  });
}
