import 'package:flutter_test/flutter_test.dart';

import '../../lib/data/datasources/local/content/podcast_data.dart';
import '../../lib/data/datasources/local/content/podcast_quiz_data.dart';

/// أسئلة الفهم: 3 أسئلة لكل حلقة من الحلقات 20، كلشي مربوط بالحلقة.
void main() {
  test('every episode has exactly three questions', () {
    for (final episode in PodcastData.episodes) {
      final questions = PodcastQuizData.forEpisode(episode.id);
      expect(questions.length, 3, reason: '${episode.id} needs three questions');
    }
    expect(PodcastQuizData.questions.length, PodcastData.episodes.length);
  });

  test('no quiz questions for an episode that does not exist', () {
    final ids = PodcastData.episodes.map((e) => e.id).toSet();
    for (final id in PodcastQuizData.questions.keys) {
      expect(ids.contains(id), isTrue, reason: 'orphan quiz id $id');
    }
    expect(PodcastQuizData.forEpisode('nope'), isEmpty);
    expect(PodcastQuizData.hasQuestions('a1_07'), isTrue);
  });

  test('every question is answerable: options, one correct index, explanation', () {
    for (final entry in PodcastQuizData.questions.entries) {
      final prompts = <String>{};
      for (final question in entry.value) {
        expect(question.questionAr.trim().isEmpty, isFalse, reason: entry.key);
        expect(prompts.add(question.questionAr), isTrue,
            reason: '${entry.key} has a duplicate question');
        expect(question.options.length, inInclusiveRange(3, 4),
            reason: '${entry.key} question needs 3-4 options');
        expect(question.options.toSet().length, question.options.length,
            reason: '${entry.key} has duplicate options');
        expect(question.correctIndex,
            inInclusiveRange(0, question.options.length - 1),
            reason: '${entry.key} correctIndex out of range');
        expect(question.explanationAr.trim().length, greaterThan(20),
            reason: '${entry.key} needs a real explanation');
        for (final option in question.options) {
          expect(option.trim().isEmpty, isFalse, reason: entry.key);
        }
      }
    }
  });

  test('the questions are not all the same option', () {
    final answers = PodcastQuizData.questions.values
        .expand((questions) => questions)
        .map((q) => q.correctIndex)
        .toSet();
    expect(answers.length, greaterThan(1));
  });
}
