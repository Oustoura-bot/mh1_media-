import 'package:flutter_test/flutter_test.dart';
import 'package:english_journey_60/core/content/word_emoji.dart';
import 'package:english_journey_60/data/datasources/local/content/comprehensive_curriculum_data.dart';

void main() {
  test('every curriculum word gets a picture (own emoji or its topic emoji)', () {
    for (final lesson in ComprehensiveCurriculumData.allLessons) {
      for (final w in lesson.vocabulary) {
        final e = WordEmoji.of(w['en'] ?? '', topicKey: lesson.topicKey);
        expect(e.isNotEmpty, true);
        expect(WordEmoji.byTopic.containsKey(lesson.topicKey), true, reason: 'no topic emoji for ${lesson.topicKey}');
      }
    }
  });

  test('concrete words use their own emoji', () {
    expect(WordEmoji.of('passport'), '🛂');
    expect(WordEmoji.of('Luggage'), '🧳');
  });
}
