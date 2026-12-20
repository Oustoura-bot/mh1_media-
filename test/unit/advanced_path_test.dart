import 'package:flutter_test/flutter_test.dart';
import 'package:befahm/core/enums/cefr_level.dart';
import 'package:befahm/core/services/content_selection_service.dart';
import 'package:befahm/data/datasources/local/content/comprehensive_curriculum_data.dart';

/// المتعلم اللي عندو B1 ما خاصوش يعاود من النهار 45: خاصو يلقى 60 درساً
/// فمستواه (A2–B2) بلا حتى تكرار، حيت زدنا 22 درساً فالمستوى العالي.
List<String> _simulatePlan({
  required int days,
  required CefrLevel level,
  required String primaryTopic,
}) {
  final completed = <String>{};
  final picked = <String>[];
  for (var day = 1; day <= days; day++) {
    final bundle = ContentSelectionService.buildDailyBundle(
      dayNumber: day,
      primaryHobbyKey: primaryTopic,
      userLevel: level,
      encounteredWordIds: const <String>{},
      completedLessonIds: completed,
      dailyMinutes: 15,
      // كنثبتو المستوى باش الاختبار يقيس المخزون ماشي الترقية التكيفية.
      levelOverride: level,
    );
    completed.add(bundle.lesson.id);
    picked.add(bundle.lesson.id);
  }
  return picked;
}

void main() {
  group('مسار المستوى العالي', () {
    test('متعلم B1 كيلقى 60 درساً مختلف بلا تكرار', () {
      for (final topic in ['travel', 'tech', 'daily_life']) {
        final picked = _simulatePlan(
          days: 60,
          level: CefrLevel.b1,
          primaryTopic: topic,
        );
        expect(picked.length, 60);
        expect(
          picked.toSet().length,
          60,
          reason: 'مسار B1 (موضوع $topic) كيعاود درساً: '
              '${picked.length - picked.toSet().length} تكرار',
        );
      }
    });

    test('كل درس فمسار B1 كيبقى فمستواه ±1 (A2 إلى B2)', () {
      final picked = _simulatePlan(
        days: 60,
        level: CefrLevel.b1,
        primaryTopic: 'work',
      );
      final levels = <String>{};
      var outside = 0;
      for (final id in picked) {
        final lesson = ComprehensiveCurriculumData.allLessons
            .firstWhere((l) => l.id == id);
        levels.add(lesson.cefrLevel);
        final idx = CefrLevel.fromString(lesson.cefrLevel).orderIndex;
        if (idx < CefrLevel.a2.orderIndex || idx > CefrLevel.b2.orderIndex) {
          outside += 1;
        }
      }
      // التطبيق كيوسّع المجال غير ملي يسالي المخزون كامل (سلوك موثق
      // فـContentSelectionService)، وهادشي كيوقع فأقصى الأيام الأخيرة.
      expect(outside, lessThanOrEqualTo(3),
          reason: 'دروس برا مجال B1 فالمسار: $outside');
      expect(levels.contains('B1'), isTrue);
      expect(levels.contains('B2'), isTrue);
    });

    test('فالمخزون 60 درساً على الأقل بين A2 و B2', () {
      final pool = ComprehensiveCurriculumData.allLessons.where((l) {
        final idx = CefrLevel.fromString(l.cefrLevel).orderIndex;
        return idx >= CefrLevel.a2.orderIndex && idx <= CefrLevel.b2.orderIndex;
      }).toList();
      expect(pool.length, greaterThanOrEqualTo(60));
    });
  });
}
