import 'package:flutter_test/flutter_test.dart';

import '../../lib/core/enums/cefr_level.dart';
import '../../lib/core/services/paragraph_evaluator.dart';
import '../../lib/core/services/vocabulary_index.dart';
import '../../lib/data/datasources/local/content/paragraph_writing_data.dart';

/// موضوعات «كتابة فقرة»: البنية، المستويات، والكلمات — والكلمات كلها من
/// مفردات التطبيق باش المتعلم يعرفها من الدروس.
void main() {
  test('ten topics per level from A1 to C1, in order', () {
    expect(ParagraphWritingData.levels, [
      CefrLevel.a1,
      CefrLevel.a2,
      CefrLevel.b1,
      CefrLevel.b2,
      CefrLevel.c1,
    ]);
    expect(ParagraphWritingData.tasks.length, 50);
    for (final level in ParagraphWritingData.levels) {
      final topics = ParagraphWritingData.topicsForLevel(level);
      expect(topics.length, 10, reason: level.code);
      expect(ParagraphWritingData.forLevel(level), same(topics.first));
      for (final topic in topics) {
        expect(topic.level, level);
        expect(topic.titleShortAr.trim(), isNotEmpty, reason: topic.id);
      }
    }
    // C2 ما عندوش موضوع، وهادشي متوقع.
    expect(ParagraphWritingData.forLevel(CefrLevel.c2), isNull);
  });

  test('every topic has a full structure and unique ids', () {
    final ids = <String>{};
    for (final task in ParagraphWritingData.tasks) {
      expect(ids.add(task.id), isTrue, reason: 'id مكرر: ${task.id}');
      expect(task.topicAr.trim(), isNotEmpty);
      expect(task.topicEn.trim(), isNotEmpty);
      expect(task.guideAr.trim(), isNotEmpty);
      expect(task.structure.length, 4);
      for (final step in task.structure) {
        expect(step.labelAr.trim(), isNotEmpty);
        expect(step.hintAr.trim(), isNotEmpty);
      }
      expect(ParagraphWritingData.findById(task.id), same(task));
    }
  });

  test('word and sentence ranges make sense', () {
    for (final task in ParagraphWritingData.tasks) {
      expect(task.minWords, greaterThan(10), reason: task.id);
      expect(task.maxWords, greaterThan(task.minWords), reason: task.id);
      expect(task.minSentences, 4, reason: task.id);
      expect(task.maxSentences, 6, reason: task.id);
      expect(task.minKeyWords, greaterThan(0), reason: task.id);
      expect(task.minKeyWords, lessThanOrEqualTo(task.keyWords.length),
          reason: task.id);
      expect(task.minLinkWords, greaterThanOrEqualTo(2), reason: task.id);
      expect(task.minLinkWords, lessThanOrEqualTo(task.linkWords.length),
          reason: task.id);
    }
  });

  test('key words and link words come from the app vocabulary', () {
    final vocabulary = <String>{
      for (final word in VocabularyIndex.byId.values)
        (word['en'] ?? '').trim().toLowerCase(),
    };
    for (final task in ParagraphWritingData.tasks) {
      for (final word in task.keyWords) {
        expect(vocabulary.contains(word.toLowerCase()), isTrue,
            reason: '${task.id}: الكلمة «$word» ما كايناش فمفردات التطبيق');
      }
      expect(task.keyWords.toSet().length, task.keyWords.length,
          reason: '${task.id}: كلمة مكررة');
    }
    for (final link in ParagraphWritingData.linkWords) {
      expect(link, isNotEmpty);
    }
    for (final task in ParagraphWritingData.tasks) {
      expect(task.linkWords, containsAll(['first', 'because', 'but', 'finally']),
          reason: task.id);
    }
  });

  test('the model paragraph fits the task and teaches what is asked', () {
    for (final task in ParagraphWritingData.tasks) {
      final sentences = ParagraphEvaluator.sentences(task.modelParagraphText);
      expect(sentences.length, inInclusiveRange(task.minSentences, task.maxSentences),
          reason: task.id);
      final words = ParagraphEvaluator.words(task.modelParagraphText);
      expect(words.length, inInclusiveRange(task.minWords, task.maxWords),
          reason: '${task.id}: ${words.length} كلمة');

      // الفقرة النموذجية كتستعمل الكلمات المفتاحية والروابط اللي طلبناها.
      var usedKeyWords = 0;
      for (final word in task.keyWords) {
        if (ParagraphEvaluator.containsWord(words, word)) usedKeyWords++;
      }
      expect(usedKeyWords, greaterThanOrEqualTo(task.minKeyWords),
          reason: task.id);
      var usedLinks = 0;
      for (final link in task.linkWords) {
        if (ParagraphEvaluator.containsWord(words, link)) usedLinks++;
      }
      expect(usedLinks, greaterThanOrEqualTo(task.minLinkWords), reason: task.id);

      for (final sentence in task.modelParagraph) {
        expect(sentence.en.trim(), isNotEmpty);
        expect(sentence.ar.trim(), isNotEmpty);
        expect(ParagraphEvaluator.words(sentence.en).length,
            greaterThanOrEqualTo(3),
            reason: '${task.id}: جملة قصيرة: ${sentence.en}');
      }
    }
  });
}
