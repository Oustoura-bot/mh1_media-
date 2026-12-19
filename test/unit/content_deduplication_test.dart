import 'package:flutter_test/flutter_test.dart';
import '../../lib/core/enums/cefr_level.dart';
import '../../lib/core/services/content_selection_service.dart';
import '../../lib/data/datasources/local/content/comprehensive_curriculum_data.dart';

void main() {
  group('Comprehensive Curriculum & Vocabulary Deduplication Tests', () {
    test('Curriculum library meets minimum 300 words, 100 phrases, 30 dialogues across 10 topics', () {
      final metrics = ContentSelectionService.getCurriculumMetrics();

      expect(metrics['totalTopics'], equals(11), reason: 'Should have 10 topics plus the basics foundation topic');
      expect(metrics['totalLessons'], greaterThanOrEqualTo(60), reason: 'Should have 60 lessons for the 60-day plan');
      expect(metrics['totalWords'], greaterThanOrEqualTo(300), reason: 'Should have at least 300 vocabulary items');
      expect(metrics['totalPhrases'], greaterThanOrEqualTo(100), reason: 'Should have at least 100 phrases');
      expect(metrics['totalDialogues'], greaterThanOrEqualTo(30), reason: 'Should have at least 30 dialogues');

      // Verify specific requested topics exist
      final topicKeys = ComprehensiveCurriculumData.topics.map((t) => t['key']).toSet();
      expect(topicKeys.contains('travel'), isTrue);
      expect(topicKeys.contains('football'), isTrue);
      expect(topicKeys.contains('tech'), isTrue);
      expect(topicKeys.contains('work'), isTrue);
      expect(topicKeys.contains('study'), isTrue);
      expect(topicKeys.contains('restaurant'), isTrue);
      expect(topicKeys.contains('hotel'), isTrue);
      expect(topicKeys.contains('shopping'), isTrue);
      expect(topicKeys.contains('health'), isTrue);
      expect(topicKeys.contains('daily_life'), isTrue);
    });

    test('ContentSelectionService filters out already encountered words to avoid repetition', () {
      final allWords = ComprehensiveCurriculumData.getLessonsByTopic('travel').first.vocabulary;
      final knownWordIds = {
        allWords[0]['id']!,
        allWords[1]['id']!,
        allWords[2]['id']!,
      };

      final selectedLesson = ContentSelectionService.selectLessonForDay(
        dayNumber: 1,
        primaryHobbyKey: 'travel',
        userLevel: CefrLevel.a1,
        encounteredWordIds: knownWordIds,
      );

      // The selected lesson should prioritize unencountered words
      final selectedWordIds = selectedLesson.vocabulary.map((w) => w['id']).toSet();
      expect(selectedWordIds.contains(allWords[0]['id']), isFalse);
      expect(selectedWordIds.contains(allWords[1]['id']), isFalse);
      expect(selectedWordIds.contains(allWords[2]['id']), isFalse);
    });

    test('Deterministic lesson selection progresses with CEFR levels and days', () {
      final beginnerLesson = ContentSelectionService.selectLessonForDay(
        dayNumber: 1,
        primaryHobbyKey: 'travel',
        userLevel: CefrLevel.a1,
        encounteredWordIds: {},
      );

      final advancedLesson = ContentSelectionService.selectLessonForDay(
        dayNumber: 45,
        primaryHobbyKey: 'travel',
        userLevel: CefrLevel.b1,
        encounteredWordIds: {},
      );

      expect(beginnerLesson.cefrLevel, equals('A1'));
      // اليوم 45 بيرفع المستوى التكيفي لـB2، ودابا كاين درس B2 فالسفر،
      // فالمختار هو الأقرب للمستوى (B2). قبل ما نزيدو B2 كان كيرجع B1.
      expect(advancedLesson.cefrLevel, equals('B2'));
    });
  });
}
