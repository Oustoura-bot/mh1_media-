import 'package:flutter_test/flutter_test.dart';
import 'package:befahm/core/enums/cefr_level.dart';
import 'package:befahm/data/datasources/local/content/advanced_curriculum_data.dart';
import 'package:befahm/data/datasources/local/content/basics_curriculum_data.dart';
import 'package:befahm/data/datasources/local/content/comprehensive_curriculum_data.dart';

/// عدد الدروس: 44 مواضيع + 30 B1/B2 زايدين + 26 أساسيات = 100، والرحلة كتبقى 60 يوم.
void main() {
  test('the catalogue holds 44 topic lessons, 30 advanced and 26 basics lessons', () {
    final advanced = AdvancedCurriculumData.lessons.toSet();
    final topicLessons = ComprehensiveCurriculumData.allLessons
        .where((l) => !BasicsCurriculumData.lessons.contains(l) && !advanced.contains(l))
        .toList();
    expect(topicLessons.length, 44);
    expect(AdvancedCurriculumData.lessons.length, 30);
    expect(BasicsCurriculumData.lessons.length, 26);
    expect(ComprehensiveCurriculumData.allLessons.length, 100);
  });

  test('the journey stays 60 days, so the extra lessons are bonus', () {
    final extra = ComprehensiveCurriculumData.allLessons.length - 60;
    expect(extra, 40);
  });

  test('lesson ids are unique across topics, advanced and basics', () {
    final ids = ComprehensiveCurriculumData.allLessons.map((l) => l.id).toList();
    expect(ids.toSet().length, ids.length);
  });

  test('the advanced block adds fifteen B1 and fifteen B2 lessons', () {
    final b1 = AdvancedCurriculumData.lessons.where((l) => l.cefrLevel == 'B1');
    final b2 = AdvancedCurriculumData.lessons.where((l) => l.cefrLevel == 'B2');
    expect(b1.length, 15);
    expect(b2.length, 15);
  });

  test('الدروس مرتبة بالمستوى ملي كتعرضهم كمسار واحد', () {
    final ordered = ComprehensiveCurriculumData.lessonsByLevel;
    expect(ordered.length, ComprehensiveCurriculumData.allLessons.length);
    expect(ordered.map((l) => l.id).toSet(), ComprehensiveCurriculumData.allLessons.map((l) => l.id).toSet());
    final levels = ordered.map((l) => CefrLevel.fromString(l.cefrLevel).orderIndex).toList();
    for (var i = 1; i < levels.length; i++) {
      expect(levels[i], greaterThanOrEqualTo(levels[i - 1]),
          reason: 'الدرس ${ordered[i].id} (${ordered[i].cefrLevel}) جا من بعد ${ordered[i - 1].id} (${ordered[i - 1].cefrLevel})');
    }
  });

  test('ما كاين حتى درس بمستوى ما معروفش', () {
    for (final lesson in ComprehensiveCurriculumData.allLessons) {
      expect(CefrLevel.fromString(lesson.cefrLevel).code, isNot('Pre-A1'),
          reason: 'الدرس ${lesson.id} عندو مستوى «${lesson.cefrLevel}» ما تعرفش');
    }
  });
}
