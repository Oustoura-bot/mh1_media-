import 'package:flutter_test/flutter_test.dart';
import 'package:befahm/core/enums/cefr_level.dart';
import 'package:befahm/core/services/content_selection_service.dart';
import 'package:befahm/data/datasources/local/content/comprehensive_curriculum_data.dart';

/// كتشبه اللي كيدير التطبيق: كل نهار كيختار درس، ومن بعد كيتسجل كمكمّل،
/// والنهار الجاي كياخد الدرس المكمّل بعين الاعتبار.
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
    );
    completed.add(bundle.lesson.id);
    picked.add(bundle.lesson.id);
  }
  return picked;
}

void main() {
  group('خطة 60 يوم', () {
    test('60 نهار كيعطيو 60 درس مختلف — بلا تكرار', () {
      final picked = _simulatePlan(
        days: 60,
        level: CefrLevel.a1,
        primaryTopic: 'daily_life',
      );

      expect(picked.length, 60);
      expect(
        picked.toSet().length,
        60,
        reason: 'الخطة كتعاود شي درس: ${picked.length - picked.toSet().length} تكرار',
      );

      final counts = <String, int>{};
      for (final id in picked) {
        counts[id] = (counts[id] ?? 0) + 1;
      }
      final worst = counts.entries.reduce((a, b) => a.value >= b.value ? a : b);
      expect(worst.value, 1, reason: 'الدرس ${worst.key} تكرر ${worst.value} مرات');
    });

    test('بلا سجل الدروس المكمّلة (السلوك القديم) الدرس كيتعاود بزاف', () {
      // هاد الاختبار كيحرس السبب الحقيقي ديال المشكل: إلا ما مررناش
      // completedLessonIds، الاختيار كيبقى معتمد غير على رقم النهار.
      final picked = <String>[];
      for (var day = 1; day <= 60; day++) {
        final bundle = ContentSelectionService.buildDailyBundle(
          dayNumber: day,
          primaryHobbyKey: 'daily_life',
          userLevel: CefrLevel.a1,
          encounteredWordIds: const <String>{},
          dailyMinutes: 15,
        );
        picked.add(bundle.lesson.id);
      }

      expect(
        picked.toSet().length,
        lessThan(20),
        reason: 'من غير سجل الإكمال، الخطة كتعاود نفس الدروس',
      );
    });

    test('المنهج فيه دروس كافيين لـ60 نهار', () {
      expect(ComprehensiveCurriculumData.allLessons.length, greaterThanOrEqualTo(60));
    });
  });
}
