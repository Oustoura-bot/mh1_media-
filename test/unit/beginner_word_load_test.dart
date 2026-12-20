import 'package:flutter_test/flutter_test.dart';
import 'package:befahm/core/services/curriculum_service.dart';
import 'package:befahm/data/datasources/local/content/comprehensive_curriculum_data.dart';

/// الحمل على المبتدئ: الدروس الموضوعاتية A1–B1 كتعطي 6-8 كلمات أساسية
/// فالجلسة، والباقي كيمشي لخانة «توسّع» ماشي لواجب حفظ.
void main() {
  final lessons = ComprehensiveCurriculumData.allLessons;
  const topicKeys = [
    'travel',
    'football',
    'tech',
    'work',
    'study',
    'restaurant',
    'hotel',
    'shopping',
    'health',
    'daily_life',
  ];
  final beginnerTopic = lessons
      .where((l) => topicKeys.contains(l.topicKey) && ['A1', 'A2', 'B1'].contains(l.cefrLevel))
      .toList();

  test('A1 to B1 topic lessons keep six to eight core words', () {
    expect(beginnerTopic, isNotEmpty);
    for (final lesson in beginnerTopic) {
      expect(lesson.coreWordCount, inInclusiveRange(6, 8), reason: lesson.id);
      expect(
        lesson.vocabulary.length,
        greaterThan(lesson.coreWordCount),
        reason: '${lesson.id} has no expansion words left',
      );
    }
  });

  test('the extra words go to the expansion list, not the core one', () {
    for (final lesson in beginnerTopic) {
      final content = CurriculumService.contentFromLesson(lesson);
      expect(content.vocabList.length, lesson.coreWordCount, reason: lesson.id);
      expect(
        content.expansionVocabList.length,
        lesson.vocabulary.length - lesson.coreWordCount,
        reason: lesson.id,
      );
      final coreIds = content.vocabList.map((w) => w['id']).toSet();
      final extraIds = content.expansionVocabList.map((w) => w['id']).toSet();
      expect(coreIds.intersection(extraIds), isEmpty, reason: lesson.id);
      expect(coreIds.length + extraIds.length, lesson.vocabulary.length, reason: lesson.id);
    }
  });

  test('every lesson still carries its objective to the lesson screen', () {
    for (final lesson in lessons) {
      final content = CurriculumService.contentFromLesson(lesson);
      expect(content.objectiveAr.trim().isEmpty, isFalse, reason: lesson.id);
      expect(content.objectiveAr, lesson.objectiveAr, reason: lesson.id);
    }
  });

  test('core words keep their picture id, topic and example', () {
    for (final lesson in beginnerTopic) {
      final content = CurriculumService.contentFromLesson(lesson);
      for (final word in content.vocabList) {
        expect((word['id'] ?? '').startsWith('w_'), isTrue, reason: lesson.id);
        expect((word['topicKey'] ?? '').isEmpty, isFalse, reason: lesson.id);
        expect((word['word'] ?? '').isEmpty, isFalse, reason: lesson.id);
        expect((word['arabic'] ?? '').isEmpty, isFalse, reason: lesson.id);
      }
    }
  });
}
