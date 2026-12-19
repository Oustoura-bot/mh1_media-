import 'package:flutter_test/flutter_test.dart';
import 'package:befahm/core/services/curriculum_service.dart';
import 'package:befahm/core/services/dialogue_personalizer.dart';
import 'package:befahm/data/datasources/local/content/comprehensive_curriculum_data.dart';

/// سمية المتعلم فالحوارات: الشخصية الأولى كتاخد اسم المستخدم المسجل.
void main() {
  List<Map<String, String>> omarDialogue() => [
        {'speaker': 'Omar', 'en': 'Hello! My name is Omar.', 'ar': 'مرحباً! اسمي عمر.'},
        {'speaker': 'Sara', 'en': 'Nice to meet you, Omar.', 'ar': 'تشرفت بمعرفتك يا عمر.'},
        {'speaker': 'Omar', 'en': 'How are you today?', 'ar': 'كيف حالك اليوم؟'},
      ];

  test('the first character takes the registered name', () {
    final lines = DialoguePersonalizer.personalize(
      omarDialogue(),
      displayName: 'Mouh',
    );

    expect(lines.first['speaker'], 'Mouh');
    expect(lines.first['en'], 'Hello! My name is Mouh.');
    expect(lines[1]['speaker'], 'Sara');
    expect(lines[1]['en'], 'Nice to meet you, Mouh.');
    expect(lines[2]['speaker'], 'Mouh');
    expect(lines.first['ar'], isNot(contains('عمر')));
  });

  test('another registered name is used the same way', () {
    final lines = DialoguePersonalizer.personalize(
      omarDialogue(),
      displayName: 'Sara',
    );
    expect(lines.first['en'], 'Hello! My name is Sara.');
  });

  test('with no name the learner is called Learner, never another person', () {
    final lines =
        DialoguePersonalizer.personalize(omarDialogue(), displayName: '  ');
    expect(lines.first['speaker'], DialoguePersonalizer.fallbackNameEn);
    expect(lines.first['en'], 'Hello! My name is Learner.');
    expect(lines.first['en'], isNot(contains('Omar')));
    expect(lines.first['ar'], contains(DialoguePersonalizer.fallbackNameAr));
    expect(lines.first['ar'], isNot(contains('عمر')));
  });

  test('the generic profile label is not used as a name', () {
    final lines =
        DialoguePersonalizer.personalize(omarDialogue(), displayName: 'المتعلم');
    expect(lines.first['speaker'], DialoguePersonalizer.fallbackNameEn);
    expect(lines.first['en'], isNot(contains('Omar')));
  });

  test('a name mentioned inside another speaker line is swapped too', () {
    final lines = [
      {'speaker': 'Dietitian', 'en': 'Good morning Omar. How is your energy?', 'ar': 'صباح الخير عمر. كيف طاقتك؟'},
      {'speaker': 'Client', 'en': 'I feel tired after lunch.', 'ar': 'كنحس بالتعب بعد الغدا.'},
    ];
    final out = DialoguePersonalizer.personalize(lines, displayName: 'Mouh');
    expect(out.first['speaker'], 'Dietitian');
    expect(out.first['en'], 'Good morning Mouh. How is your energy?');
    // الاسم كيتكتب كيف ما سجل بيه المستخدم، فالترجمة حتى هي.
    expect(out.first['ar'], contains('Mouh'));
    expect(out.first['ar'], isNot(contains('عمر')));
  });

  test('a dialogue with no learner name in it is left alone', () {
    final lines = [
      {'speaker': 'Waiter', 'en': 'Good evening.', 'ar': 'مساء الخير.'},
      {'speaker': 'You', 'en': 'A table for two.', 'ar': 'طاولة لشخصين.'},
    ];
    final out = DialoguePersonalizer.personalize(lines, displayName: 'Mouh');
    expect(identical(out, lines), isTrue);
  });

  test('every lesson that names the learner is personalised, at every level',
      () {
    var personalised = 0;
    for (final lesson in ComprehensiveCurriculumData.allLessons) {
      final lines = CurriculumService.contentFromLesson(lesson).dialogueLines;
      if (lines.isEmpty) {
        continue;
      }
      final out =
          DialoguePersonalizer.personalize(lines, displayName: 'Mouh');
      final namedLearner = DialoguePersonalizer.learnerPersonas
          .contains((lines.first['speaker'] ?? '').trim());
      if (!namedLearner) {
        continue;
      }
      personalised++;
      for (final line in out) {
        expect(line['speaker'], isNot('Omar'), reason: lesson.id);
        for (final value in line.values) {
          expect(value.contains('Omar'), isFalse, reason: lesson.id);
        }
      }
    }
    expect(personalised, greaterThan(0));
  });
}
