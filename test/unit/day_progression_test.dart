import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../lib/data/repositories/user_session_repository.dart';
import '../../lib/domain/models/progress_models.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('Day-to-Day Progression & Catch-up Mode Tests', () {
    setUp(() {
      SharedPreferences.setMockInitialValues({});
    });

    test('UserLearningState preserves progress on missed calendar days', () {
      final startDate = DateTime.now().subtract(const Duration(days: 5));
      final state = UserLearningState(
        userId: 'test_user',
        currentActiveDay: 2,
        totalPlanDays: 60,
        planStartDate: startDate,
        completedDaysCount: 1,
        streakDays: 1,
      );

      expect(state.calendarDaysPassed, greaterThanOrEqualTo(5));
      expect(state.currentActiveDay, equals(2));
      expect(state.hasMissedDays, isTrue);
      expect(state.missedDaysCount, greaterThanOrEqualTo(3));
    });

    test('Lesson learning status cycles through new, in_progress, completed, review, mastered', () {
      expect(LessonLearningStatus.fromString('new'), equals(LessonLearningStatus.newLesson));
      expect(LessonLearningStatus.fromString('in_progress'), equals(LessonLearningStatus.inProgress));
      expect(LessonLearningStatus.fromString('completed'), equals(LessonLearningStatus.completed));
      expect(LessonLearningStatus.fromString('review'), equals(LessonLearningStatus.review));
      expect(LessonLearningStatus.fromString('mastered'), equals(LessonLearningStatus.mastered));
    });

    test('Overall progress percentage scales accurately from 0% to 100%', () {
      final stateZero = UserLearningState(
        userId: 'u1',
        currentActiveDay: 1,
        totalPlanDays: 60,
        planStartDate: DateTime.now(),
        completedDaysCount: 0,
      );
      expect(stateZero.overallProgressPercentage, equals(0.0));

      final stateThirty = UserLearningState(
        userId: 'u1',
        currentActiveDay: 31,
        totalPlanDays: 60,
        planStartDate: DateTime.now(),
        completedDaysCount: 30,
      );
      expect(stateThirty.overallProgressPercentage, equals(0.5));

      final stateSixty = UserLearningState(
        userId: 'u1',
        currentActiveDay: 60,
        totalPlanDays: 60,
        planStartDate: DateTime.now(),
        completedDaysCount: 60,
      );
      expect(stateSixty.overallProgressPercentage, equals(1.0));
    });

    test('a missed calendar day clears the displayed streak, not progress', () async {
      final repo = UserSessionRepository();
      await repo.setActiveUserId('streak_expiry_test');
      final lastLesson = DateTime(2026, 12, 31, 23, 55);
      final state = await repo.completeDayActivity(dayNumber: 1, atDate: lastLesson);

      expect(state.currentStreakOn(lastLesson), 1);
      expect(state.currentStreakOn(DateTime(2027, 1, 1, 23, 59)), 1);
      expect(state.currentStreakOn(DateTime(2027, 1, 2)), 0);
      expect(state.streakDays, 1);
      expect(state.completedDayNumbers, [1]);

      final resumed = await repo.completeDayActivity(
        dayNumber: 2,
        atDate: DateTime(2027, 1, 2, 8),
      );
      expect(resumed.streakDays, 1);
      expect(resumed.completedDayNumbers, [1, 2]);
    });

    test('completeDayActivity does not double-count streak or completed day on same calendar date', () async {
      final repo = UserSessionRepository();
      await repo.setActiveUserId('same_day_completion_test');
      final dayOneDate = DateTime(2026, 4, 10, 10, 0);

      final first = await repo.completeDayActivity(
        dayNumber: 1,
        minutesLearned: 15,
        atDate: dayOneDate,
      );
      expect(first.streakDays, equals(1));
      expect(first.completedDaysCount, equals(1));
      expect(first.currentActiveDay, equals(2));
      expect(first.completedDayNumbers, equals([1]));

      // استدعاء ثانٍ في نفس اليوم التقويمي ولنفس اليوم أو يوم آخر لا يضاعف السلسلة
      final secondSameDay = await repo.completeDayActivity(
        dayNumber: 1,
        minutesLearned: 10,
        atDate: dayOneDate.add(const Duration(hours: 3)),
      );
      expect(secondSameDay.streakDays, equals(1));
      expect(secondSameDay.completedDaysCount, equals(1));
      expect(secondSameDay.totalMinutesSpent, equals(25));

      // اليوم التالي التقويمي يزيد السلسلة إلى 2
      final nextCalendarDay = await repo.completeDayActivity(
        dayNumber: 2,
        minutesLearned: 15,
        atDate: dayOneDate.add(const Duration(days: 1)),
      );
      expect(nextCalendarDay.streakDays, equals(2));
      expect(nextCalendarDay.completedDaysCount, equals(2));
      expect(nextCalendarDay.currentActiveDay, equals(3));
    });
  });
}
