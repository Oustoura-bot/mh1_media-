import 'package:flutter_test/flutter_test.dart';
import 'package:befahm/data/datasources/local/content/basics_curriculum_data.dart';
import 'package:befahm/data/datasources/local/content/comprehensive_curriculum_data.dart';

/// عدد الدروس: 44 مواضيع + 26 أساسيات = 70، والرحلة كتبقى 60 يوم.
void main() {
  test('the catalogue holds 44 topic lessons and 26 basics lessons', () {
    final topicLessons = ComprehensiveCurriculumData.allLessons
        .where((l) => !BasicsCurriculumData.lessons.contains(l))
        .toList();
    expect(topicLessons.length, 44);
    expect(BasicsCurriculumData.lessons.length, 26);
    expect(ComprehensiveCurriculumData.allLessons.length, 70);
  });

  test('the journey stays 60 days, so ten lessons are bonus', () {
    final extra = ComprehensiveCurriculumData.allLessons.length - 60;
    expect(extra, 10);
  });

  test('lesson ids are unique across topics and basics', () {
    final ids = ComprehensiveCurriculumData.allLessons.map((l) => l.id).toList();
    expect(ids.toSet().length, ids.length);
  });
}
