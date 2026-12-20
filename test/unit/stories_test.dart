import 'package:flutter_test/flutter_test.dart';

import '../../lib/data/datasources/local/content/stories_data.dart';
import '../../lib/domain/models/story_models.dart';

/// قصص قصيرة متدرجة: بنية صحيحة لكل مستوى.
void main() {
  test('there are at least eight stories across four levels', () {
    expect(StoriesData.stories.length, greaterThanOrEqualTo(8));
    for (final level in const ['A1', 'A2', 'B1', 'B2']) {
      expect(StoriesData.byLevel(level).length, greaterThanOrEqualTo(2), reason: level);
    }
  });

  test('every story is complete and readable in about a minute', () {
    final ids = <String>{};
    for (final story in StoriesData.stories) {
      expect(ids.add(story.id), isTrue, reason: 'duplicate id ${story.id}');
      expect(story.titleAr.trim().isEmpty, isFalse, reason: story.id);
      expect(story.titleEn.trim().isEmpty, isFalse, reason: story.id);
      expect(story.sentences.length, greaterThanOrEqualTo(4), reason: story.id);
      for (final sentence in story.sentences) {
        expect(sentence.en.trim().isEmpty, isFalse, reason: story.id);
        expect(sentence.ar.trim().isEmpty, isFalse, reason: story.id);
      }
      expect(story.wordCount, greaterThan(30), reason: story.id);
      expect(story.wordCount, lessThan(160), reason: story.id);
      expect(story.minutes, inInclusiveRange(1, 3), reason: story.id);
      expect(story.glossary.length, greaterThanOrEqualTo(4), reason: story.id);
    }
  });

  test('every glossed word actually appears in its story', () {
    for (final story in StoriesData.stories) {
      final text = story.fullText.toLowerCase();
      for (final word in story.glossary.keys) {
        expect(text.contains(word.toLowerCase()), isTrue,
            reason: '${story.id}: "$word" is not in the text');
        expect(story.glossary[word]!.trim().isEmpty, isFalse, reason: story.id);
      }
    }
  });

  test('levels and lookup work', () {
    expect(StoriesData.levels, containsAll(const ['A1', 'A2', 'B1', 'B2']));
    final first = StoriesData.stories.first;
    expect(StoriesData.findById(first.id)?.id, first.id);
    expect(StoriesData.findById('nope'), isNull);
  });

  test('every story has two to four comprehension questions with a real answer', () {
    for (final story in StoriesData.stories) {
      expect(story.questions.length, inInclusiveRange(2, 4), reason: story.id);
      for (final question in story.questions) {
        expect(question.questionAr.trim().isEmpty, isFalse, reason: story.id);
        expect(question.options.length, greaterThanOrEqualTo(3), reason: story.id);
        expect(
          question.correctIndex,
          inInclusiveRange(0, question.options.length - 1),
          reason: story.id,
        );
        expect(question.explanationAr.trim().isEmpty, isFalse, reason: story.id);
        expect(
          question.options.toSet().length,
          question.options.length,
          reason: '${story.id}: repeated option',
        );
      }
    }
  });

  test('every story asks at least one inference question, not only details', () {
    for (final story in StoriesData.stories) {
      final kinds = story.questions.map((q) => q.kind).toSet();
      expect(
        kinds.contains(StoryQuestionKind.inference),
        isTrue,
        reason: '${story.id} has no inference question',
      );
    }
  });
}
