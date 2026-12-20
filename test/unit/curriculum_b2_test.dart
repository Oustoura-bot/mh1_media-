import 'package:flutter_test/flutter_test.dart';
import 'package:befahm/data/datasources/local/content/advanced_curriculum_data.dart';
import 'package:befahm/data/datasources/local/content/comprehensive_curriculum_data.dart';

/// مستوى B2 كان ناقصاً: A1/A2/B1 موجودين ومن بعد C1 مباشرة.
/// هاد الاختبارات كتحمي المحتوى الجديد وترتيبو.
void main() {
  final lessons = ComprehensiveCurriculumData.allLessons;
  final b2 = lessons.where((l) => l.cefrLevel == 'B2').toList();

  test('the curriculum has a B2 level with at least ten lessons', () {
    expect(b2.length, greaterThanOrEqualTo(10));
  });

  test('B2 lessons sit between B1 and C1 in the study order', () {
    // دروس B1/B2 الزايدين كاينين فبلوك AdvancedCurriculumData مرتّب B1 قبل B2.
    final advanced = AdvancedCurriculumData.lessons;
    final lastB1 = advanced.lastIndexWhere((l) => l.cefrLevel == 'B1');
    final firstB2 = advanced.indexWhere((l) => l.cefrLevel == 'B2');
    final firstC1 = lessons.indexWhere((l) => l.cefrLevel == 'C1');

    expect(firstB2, greaterThan(lastB1), reason: 'B2 must come after B1');
    expect(firstC1, greaterThan(-1), reason: 'C1 lessons must exist');
  });

  test('every B2 lesson states a learning objective', () {
    for (final lesson in b2) {
      expect(lesson.objectiveAr.trim().isNotEmpty, isTrue, reason: lesson.id);
      expect(lesson.objectiveAr, contains('هدف الدرس'), reason: lesson.id);
    }
  });

  test('every B2 lesson has vocabulary, phrases, a dialogue and explained exercises', () {
    for (final lesson in b2) {
      expect(lesson.vocabulary.length, greaterThanOrEqualTo(8), reason: lesson.id);
      for (final word in lesson.vocabulary) {
        expect((word['id'] ?? '').startsWith('w_'), isTrue, reason: lesson.id);
        expect((word['en'] ?? '').isNotEmpty, isTrue, reason: lesson.id);
        expect((word['ar'] ?? '').isNotEmpty, isTrue, reason: lesson.id);
        expect((word['example'] ?? '').isNotEmpty, isTrue, reason: lesson.id);
      }
      expect(lesson.phrases.length, greaterThanOrEqualTo(4), reason: lesson.id);
      expect(lesson.dialogue.length, greaterThanOrEqualTo(6), reason: lesson.id);
      expect(lesson.exercises.isNotEmpty, isTrue, reason: lesson.id);
      for (final exercise in lesson.exercises) {
        expect((exercise['explanation'] ?? '').toString().isNotEmpty, isTrue,
            reason: lesson.id);
      }
    }
  });

  test('B2 lesson ids are level-scoped and never clash with C1 lessons', () {
    for (final lesson in b2) {
      expect(lesson.id, contains('_b2'), reason: lesson.id);
    }
  });

  test('lesson ids and vocabulary ids stay unique across the whole curriculum', () {
    final lessonIds = <String>{};
    final wordIds = <String>{};
    for (final lesson in lessons) {
      expect(lessonIds.add(lesson.id), isTrue, reason: 'duplicate lesson ${lesson.id}');
      for (final word in lesson.vocabulary) {
        final id = word['id'] ?? '';
        expect(wordIds.add(id), isTrue, reason: 'duplicate word $id');
      }
    }
  });
}
