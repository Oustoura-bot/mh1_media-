import 'package:flutter_test/flutter_test.dart';
import 'package:befahm/data/datasources/local/content/comprehensive_curriculum_data.dart';

/// ملاحظات الاستعمال والأخطاء الشائعة: كاينين، وكاملين، وما كيمسوش المحتوى القديم.
void main() {
  test('every lesson still has its vocabulary, phrases and dialogue', () {
    for (final lesson in ComprehensiveCurriculumData.allLessons) {
      expect(lesson.vocabulary.length, greaterThanOrEqualTo(2),
          reason: lesson.id);
      expect(lesson.phrases.length, greaterThanOrEqualTo(2), reason: lesson.id);
      expect(lesson.dialogue.length, greaterThanOrEqualTo(10),
          reason: lesson.id);
    }
  });

  test('the lessons with notes carry at least two notes each', () {
    final withNotes = ComprehensiveCurriculumData.allLessons
        .where((l) => l.usageNotesAr.isNotEmpty)
        .toList();
    expect(withNotes.length, ComprehensiveCurriculumData.allLessons.length);
    for (final lesson in withNotes) {
      expect(lesson.usageNotesAr.length, greaterThanOrEqualTo(2),
          reason: lesson.id);
      for (final note in lesson.usageNotesAr) {
        expect(note.trim().isNotEmpty, isTrue, reason: lesson.id);
      }
    }
  });

  test('every common mistake has the wrong form, the right form and why',
      () {
    for (final lesson in ComprehensiveCurriculumData.allLessons) {
      for (final mistake in lesson.commonMistakes) {
        expect((mistake['wrong'] ?? '').trim().isNotEmpty, isTrue,
            reason: lesson.id);
        expect((mistake['right'] ?? '').trim().isNotEmpty, isTrue,
            reason: lesson.id);
        expect((mistake['whyAr'] ?? '').trim().isNotEmpty, isTrue,
            reason: lesson.id);
        expect(mistake['wrong'], isNot(mistake['right']), reason: lesson.id);
      }
    }
  });

  test('a lesson with notes also has at least one common mistake', () {
    for (final lesson in ComprehensiveCurriculumData.allLessons) {
      if (lesson.usageNotesAr.isEmpty) continue;
      expect(lesson.commonMistakes, isNotEmpty, reason: lesson.id);
    }
  });
}
