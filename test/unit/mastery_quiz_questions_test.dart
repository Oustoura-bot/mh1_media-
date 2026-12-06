import 'package:flutter_test/flutter_test.dart';
import 'package:english_journey_60/data/datasources/local/content/comprehensive_curriculum_data.dart';

void main() {
  test('every lesson exercise has a question, options and a valid answer index', () {
    for (final l in ComprehensiveCurriculumData.allLessons) {
      expect(l.exercises.isNotEmpty, true, reason: l.id);
      for (final q in l.exercises) {
        final text = (q['questionEn'] ?? q['question'] ?? '').toString();
        expect(text.isNotEmpty, true, reason: l.id);
        final opts = List<String>.from(q['options'] as List);
        expect(q['correctIndex'] as int, inInclusiveRange(0, opts.length - 1));
      }
    }
  });
}
