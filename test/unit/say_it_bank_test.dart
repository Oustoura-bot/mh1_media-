import 'package:befahm/data/datasources/local/content/comprehensive_curriculum_data.dart';
import 'package:befahm/data/datasources/local/content/say_it_bank.dart';
import 'package:befahm/data/datasources/local/content/shadowing_sentences_data.dart';
import 'package:flutter_test/flutter_test.dart';

/// بنك «قولها بالإنجليزية»: كل جملة خاص يكون عندها معنى عربي وجملة إنجليزية،
/// وإلا الشاشة كتعرض بطاقة خاوية.
void main() {
  test('every everyday prompt has Arabic meaning and English sentence', () {
    final prompts = SayItBank.everyday;
    expect(prompts, isNotEmpty);
    for (final prompt in prompts) {
      expect(prompt.en.trim(), isNotEmpty);
      expect(prompt.ar.trim(), isNotEmpty);
      expect(prompt.level, anyOf('A1', 'A2', 'B1', 'B2'));
      expect(prompt.lessonId, isEmpty);
    }
  });

  test('everyday prompts are unique and cover the shadowing bank', () {
    final ids = <String>{};
    for (final prompt in SayItBank.everyday) {
      expect(ids.add(prompt.id), isTrue, reason: 'id مكرر: ${prompt.id}');
    }
    // 50 جملة جديدة (say_it_extra_data) + 60 جملة الظل الصوتي القديمة.
    expect(
      SayItBank.everyday.length,
      ShadowingSentencesData.sentences.length + 50,
    );
  });

  test('topic filtering returns only that topic', () {
    final travel = SayItBank.byTopic('travel');
    expect(travel, isNotEmpty);
    expect(travel.every((p) => p.topicKey == 'travel'), isTrue);
    expect(SayItBank.byTopic('all').length, SayItBank.everyday.length);
    for (final prompt in SayItBank.everyday) {
      expect(SayItBank.everydayTopics, contains(prompt.topicKey));
      expect(SayItBank.topicNameAr(prompt.topicKey), isNotEmpty);
    }
  });

  test('lesson prompts come from the lesson phrases with its id', () {
    final lesson = ComprehensiveCurriculumData.allLessons.first;
    final prompts = SayItBank.fromLesson(lesson);
    expect(prompts, isNotEmpty);
    for (final prompt in prompts) {
      expect(prompt.lessonId, lesson.id);
      expect(prompt.topicKey, SayItBank.lessonTopicKey);
      expect(prompt.en.trim(), isNotEmpty);
      expect(prompt.ar.trim(), isNotEmpty);
    }
    expect(SayItBank.topicNameAr(SayItBank.lessonTopicKey), isNotEmpty);
  });
}
