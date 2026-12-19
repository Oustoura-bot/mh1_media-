import 'package:flutter_test/flutter_test.dart';
import 'package:befahm/data/datasources/local/content/comprehensive_curriculum_data.dart';

/// الحوارات خاصها تكون طويلة ومفيدة: 10 سطور على الأقل فكل درس، وكل سطر فيه
/// المتكلم والجملة بالإنجليزية والترجمة العربية.
void main() {
  test('every dialogue line has a speaker, English and Arabic', () {
    for (final lesson in ComprehensiveCurriculumData.allLessons) {
      for (final line in lesson.dialogue) {
        expect((line['speaker'] ?? '').trim().isNotEmpty, isTrue,
            reason: lesson.id);
        expect((line['en'] ?? '').trim().isNotEmpty, isTrue, reason: lesson.id);
        expect((line['ar'] ?? '').trim().isNotEmpty, isTrue, reason: lesson.id);
      }
    }
  });

  test('every lesson dialogue carries ten to twelve lines', () {
    for (final lesson in ComprehensiveCurriculumData.allLessons) {
      final lines = lesson.dialogue;
      expect(lines.length, greaterThanOrEqualTo(10), reason: lesson.id);
      expect(lines.length, lessThanOrEqualTo(12), reason: lesson.id);
      // دروس الأساس جملها قصيرة بطبيعتها (مستوى pre-A1)، فالمطلوب فيها أقل.
      final minLongLines = lesson.id.startsWith('lsn_bs_') ? 4 : 8;
      final fullSentences =
          lines.where((l) => (l['en'] ?? '').length >= 25).toList();
      expect(fullSentences.length, greaterThanOrEqualTo(minLongLines),
          reason: lesson.id);
      final questions = lines.where((l) => (l['en'] ?? '').contains('?'));
      expect(questions.length, greaterThanOrEqualTo(2), reason: lesson.id);
    }
  });
}
