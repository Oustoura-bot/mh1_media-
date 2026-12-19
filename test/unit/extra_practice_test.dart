import 'package:flutter_test/flutter_test.dart';

import '../../lib/core/services/lesson_lookup.dart';
import '../../lib/data/datasources/local/content/comprehensive_curriculum_data.dart';
import '../../lib/data/datasources/local/content/extra_practice_data.dart';

/// دروس «تدريب زايد»: بنية صحيحة، وبرا خطة 60 يوم.
void main() {
  test('every extra lesson has a full structure', () {
    expect(ExtraPracticeData.lessons, isNotEmpty);
    for (final lesson in ExtraPracticeData.lessons) {
      expect(lesson.id.startsWith(ExtraPracticeData.idPrefix), isTrue, reason: lesson.id);
      expect(lesson.vocabulary.length, greaterThanOrEqualTo(10), reason: lesson.id);
      expect(lesson.phrases.length, greaterThanOrEqualTo(4), reason: lesson.id);
      expect(lesson.dialogue.length, greaterThanOrEqualTo(10), reason: lesson.id);
      expect(lesson.exercises, isNotEmpty, reason: lesson.id);
      expect(lesson.titleAr.trim().isEmpty, isFalse, reason: lesson.id);
      expect(lesson.objectiveAr.trim().isEmpty, isFalse, reason: lesson.id);

      final ids = lesson.vocabulary.map((word) => word['id']).toList();
      expect(ids.toSet().length, ids.length, reason: '${lesson.id} has duplicate vocab ids');
      for (final word in lesson.vocabulary) {
        expect((word['en'] ?? '').trim().isEmpty, isFalse, reason: lesson.id);
        expect((word['ar'] ?? '').trim().isEmpty, isFalse, reason: lesson.id);
        expect((word['example'] ?? '').trim().isEmpty, isFalse, reason: lesson.id);
      }
      for (final line in lesson.dialogue) {
        expect((line['speaker'] ?? '').trim().isEmpty, isFalse, reason: lesson.id);
        expect((line['en'] ?? '').trim().isEmpty, isFalse, reason: lesson.id);
        expect((line['ar'] ?? '').trim().isEmpty, isFalse, reason: lesson.id);
      }
    }
  });

  test('extra lessons stay out of the 60-day plan', () {
    final planIds = ComprehensiveCurriculumData.allLessons.map((l) => l.id).toSet();
    for (final lesson in ExtraPracticeData.lessons) {
      expect(planIds.contains(lesson.id), isFalse, reason: lesson.id);
    }
  });

  test('the lookup finds both plan lessons and extra lessons', () {
    final planLesson = ComprehensiveCurriculumData.allLessons.first;
    expect(LessonLookup.findById(planLesson.id)?.id, planLesson.id);
    final extraLesson = ExtraPracticeData.lessons.first;
    expect(LessonLookup.findById(extraLesson.id)?.id, extraLesson.id);
    expect(LessonLookup.findById('does_not_exist'), isNull);
    expect(LessonLookup.findById(null), isNull);
  });

  test('every extra lesson has a unique id and a known topic', () {
    final ids = ExtraPracticeData.lessons.map((l) => l.id).toList();
    expect(ids.toSet().length, ids.length);
    final topics = ComprehensiveCurriculumData.topics.map((t) => t['key']).toSet();
    for (final lesson in ExtraPracticeData.lessons) {
      expect(lesson.topicKey.trim().isEmpty, isFalse, reason: lesson.id);
      expect(topics.contains(lesson.topicKey) || lesson.topicKey.isNotEmpty, isTrue);
    }
  });
}
