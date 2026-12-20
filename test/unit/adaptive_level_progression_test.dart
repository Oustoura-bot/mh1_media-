import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:befahm/core/enums/cefr_level.dart';
import 'package:befahm/core/services/adaptive_level_service.dart';
import 'package:befahm/core/services/content_selection_service.dart';
import 'package:befahm/data/datasources/local/content/comprehensive_curriculum_data.dart';

/// نهار من الخطة: المستوى اللي كان مطبق والدرس اللي تختار.
class _PlanDay {
  const _PlanDay({required this.day, required this.level, required this.lesson});

  final int day;
  final CefrLevel level;
  final CurriculumLessonData lesson;
}

/// كتحاكي الخطة بنفس الطريقة اللي كتخدم بيها لوحة الخطة: مستوى محفوظ
/// (AdaptiveLevelService) + اختيار درس (buildDailyBundle) + تسجيل الإكمال.
Future<List<_PlanDay>> _simulate(
  AdaptiveLevelService service, {
  required String userId,
  required CefrLevel baseLevel,
  required int days,
  int masteredCount = 0,
}) async {
  final completed = <String>{};
  final plan = <_PlanDay>[];
  for (var day = 1; day <= days; day++) {
    final snapshot = await service.resolve(
      userId: userId,
      baseLevel: baseLevel,
      dayNumber: day,
      masteredCount: masteredCount,
    );
    final bundle = ContentSelectionService.buildDailyBundle(
      dayNumber: day,
      primaryHobbyKey: 'daily_life',
      userLevel: baseLevel,
      encounteredWordIds: const <String>{},
      completedLessonIds: completed,
      dailyMinutes: 15,
      levelOverride: snapshot.level,
    );
    completed.add(bundle.lesson.id);
    plan.add(_PlanDay(day: day, level: snapshot.level, lesson: bundle.lesson));
  }
  return plan;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('تقدم المستوى كيتحفظ بين الجلسات بدل ما يبقى واقف', () async {
    final service = AdaptiveLevelService();

    final first = await service.resolve(
      userId: 'u_progress',
      baseLevel: CefrLevel.a1,
      dayNumber: 50,
      masteredCount: 30,
    );
    expect(first.level, CefrLevel.a2);
    expect(first.changed, isTrue);

    final sameDay = await service.resolve(
      userId: 'u_progress',
      baseLevel: CefrLevel.a1,
      dayNumber: 50,
      masteredCount: 30,
    );
    expect(sameDay.level, CefrLevel.a2, reason: 'المستوى ما خاصوش يرجع لـA1');
    expect(sameDay.changed, isFalse);

    // نهار مواليه: ما كتترقاش دغيا (الترقية مرة كل 7 أيام).
    final nextDay = await service.resolve(
      userId: 'u_progress',
      baseLevel: CefrLevel.a1,
      dayNumber: 51,
      masteredCount: 30,
    );
    expect(nextDay.level, CefrLevel.a2);

    // من بعد 7 أيام: كتترقى مرة وحدة، من وين وقفت.
    final nextWeek = await service.resolve(
      userId: 'u_progress',
      baseLevel: CefrLevel.a1,
      dayNumber: 57,
      masteredCount: 30,
    );
    expect(nextWeek.level, CefrLevel.b1, reason: 'الترقية كتكمل من وين وقفت');
  });

  test('إعادة اختبار تحديد المستوى كتبدل الأساس', () async {
    final service = AdaptiveLevelService();
    await service.resolve(
      userId: 'u_retake',
      baseLevel: CefrLevel.a1,
      dayNumber: 50,
      masteredCount: 30,
    );

    final afterRetake = await service.resolve(
      userId: 'u_retake',
      baseLevel: CefrLevel.b1,
      dayNumber: 1,
    );
    expect(afterRetake.level, CefrLevel.b1);
  });

  test('المتعلم A1 ما كيتعطاهش دروس بعيدة على مستواه', () async {
    final plan = await _simulate(
      AdaptiveLevelService(),
      userId: 'u_a1',
      baseLevel: CefrLevel.a1,
      days: 60,
    );

    for (final entry in plan) {
      final lessonLevel = CefrLevel.fromString(entry.lesson.cefrLevel);
      expect(
        (lessonLevel.orderIndex - entry.level.orderIndex).abs(),
        lessThanOrEqualTo(1),
        reason:
            'اليوم ${entry.day}: مستوى المتعلم ${entry.level.code} والدرس ${entry.lesson.cefrLevel}',
      );
    }

    // قبل الترقية (اليوم 43) ما كاين حتى درس فوق A2.
    for (final entry in plan.where((e) => e.day <= 42)) {
      final lessonLevel = CefrLevel.fromString(entry.lesson.cefrLevel);
      expect(
        lessonLevel.orderIndex,
        lessThanOrEqualTo(CefrLevel.a2.orderIndex),
        reason: 'اليوم ${entry.day}: متعلم A1 عطاوه ${entry.lesson.cefrLevel}',
      );
    }
  });

  test('المتعلم B1 ما كيتعطاهش دروس الأساسيات ولا دروس A1', () async {
    final plan = await _simulate(
      AdaptiveLevelService(),
      userId: 'u_b1',
      baseLevel: CefrLevel.b1,
      days: 60,
    );

    expect(
      plan.where((entry) => entry.lesson.topicKey == 'basics'),
      isEmpty,
      reason: 'دروس الأساسيات ماشي لمستوى B1',
    );

    for (final entry in plan.take(30)) {
      final lessonLevel = CefrLevel.fromString(entry.lesson.cefrLevel);
      expect(
        lessonLevel.orderIndex,
        greaterThanOrEqualTo(CefrLevel.a2.orderIndex),
        reason: 'اليوم ${entry.day}: متعلم B1 عطاوه ${entry.lesson.cefrLevel}',
      );
    }
  });
}
