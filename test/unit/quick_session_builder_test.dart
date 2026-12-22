import 'package:flutter_test/flutter_test.dart';

import '../../lib/core/services/quick_session_builder.dart';
import '../../lib/data/datasources/local/content/comprehensive_curriculum_data.dart';

CurriculumLessonData _lesson(List<Map<String, String>> vocabulary) {
  return CurriculumLessonData(
    id: 'test_lesson',
    topicKey: 'test',
    topicNameAr: 'تجربة',
    topicNameEn: 'test',
    lessonNumber: 1,
    cefrLevel: 'a1',
    titleAr: 'درس التجربة',
    titleEn: 'Test lesson',
    summaryAr: 'شرح',
    vocabulary: vocabulary,
    phrases: const [],
    dialogue: const [],
    exercises: const [],
  );
}

Map<String, String> _word(String en, String ar, {String example = ''}) =>
    <String, String>{
      'id': 'w_$en',
      'en': en,
      'ar': ar,
      'phonetic': '/$en/',
      if (example.isNotEmpty) 'example': example,
    };

void main() {
  test('كيبني 4 كلمات و3 أسئلة من درس اليوم', () {
    final plan = QuickSessionBuilder.build(
      lesson: _lesson([
        _word('passport', 'جواز سفر', example: 'Keep your passport ready.'),
        _word('luggage', 'أمتعة'),
        _word('gate', 'بوابة'),
        _word('ticket', 'تذكرة'),
        _word('seat', 'مقعد'),
        _word('delay', 'تأخير'),
      ]),
    );

    expect(plan.words.length, QuickSessionBuilder.defaultWordCount);
    expect(plan.questions.length, QuickSessionBuilder.defaultQuestionCount);
    expect(plan.words.first.en, 'passport');
    expect(plan.words.first.ar, 'جواز سفر');
    expect(plan.words.first.hasExample, isTrue);
    expect(plan.isEmpty, isFalse);
  });

  test('كل سؤال عندو 4 اختيارات والجواب الصحيح واحد منهم', () {
    final plan = QuickSessionBuilder.build(
      lesson: _lesson([
        _word('passport', 'جواز سفر'),
        _word('luggage', 'أمتعة'),
        _word('gate', 'بوابة'),
        _word('ticket', 'تذكرة'),
      ]),
    );

    for (final question in plan.questions) {
      expect(question.optionsAr.length, QuickSessionBuilder.optionsPerQuestion);
      expect(question.correctIndex, inInclusiveRange(0, question.optionsAr.length - 1));
      expect(question.isCorrect(question.correctIndex), isTrue);
      // ما كاين حتى اختيار مكرر، والجواب الصحيح كيظهر مرة وحدة.
      expect(question.optionsAr.toSet().length, question.optionsAr.length);
      final word = plan.words.firstWhere((w) => w.en == question.wordEn);
      expect(question.optionsAr[question.correctIndex], word.ar);
    }
  });

  test('المكان الصحيح كيتبدل بين الأسئلة', () {
    final plan = QuickSessionBuilder.build(
      lesson: _lesson([
        _word('a', 'أ'),
        _word('b', 'ب'),
        _word('c', 'ج'),
        _word('d', 'د'),
      ]),
    );
    final positions = plan.questions.map((q) => q.correctIndex).toList();
    expect(positions.toSet().length, greaterThan(1));
  });

  test('كلمة بلا معنى ولا مكررة ما كتدخلش للجلسة', () {
    final plan = QuickSessionBuilder.build(
      lesson: _lesson([
        _word('passport', 'جواز سفر'),
        _word('passport', 'جواز سفر'),
        _word('', 'خاوي'),
        _word('gate', ''),
        _word('ticket', 'تذكرة'),
        _word('seat', 'مقعد'),
      ]),
    );
    expect(plan.words.map((w) => w.en), ['passport', 'ticket', 'seat']);
    expect(plan.questions.length, 3);
  });

  test('درس بكلمة وحدة ما كيديرش أسئلة (ما كاين حتى اختيار غلط)', () {
    final plan = QuickSessionBuilder.build(
      lesson: _lesson([_word('passport', 'جواز سفر')]),
    );
    expect(plan.words.length, 1);
    expect(plan.questions, isEmpty);
    expect(plan.isEmpty, isTrue);
  });

  test('درس حقيقي من المنهج كيعطي جلسة كاملة', () {
    final lesson = ComprehensiveCurriculumData.allLessons.first;
    final plan = QuickSessionBuilder.build(lesson: lesson);
    expect(plan.lessonId, lesson.id);
    expect(plan.words, isNotEmpty);
    expect(plan.questions, isNotEmpty);
    expect(plan.isEmpty, isFalse);
  });
}
