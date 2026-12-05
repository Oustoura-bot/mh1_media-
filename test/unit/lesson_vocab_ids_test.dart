import 'package:flutter_test/flutter_test.dart';
import 'package:english_journey_60/core/services/curriculum_service.dart';
import 'package:english_journey_60/data/datasources/local/content/comprehensive_curriculum_data.dart';

void main() {
  test('every lesson vocab item carries its word id and topic', () {
    for (final lesson in ComprehensiveCurriculumData.allLessons) {
      final content = CurriculumService.contentFromLesson(lesson);
      for (final v in content.vocabList) {
        expect((v['id'] ?? '').startsWith('w_'), true, reason: 'no id for ${v['word']}');
        expect(v['topicKey'], lesson.topicKey);
      }
    }
  });
}
