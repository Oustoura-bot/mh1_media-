import 'package:flutter/foundation.dart';

import '../../data/datasources/local/drift/app_database.dart';
import '../../data/providers/database_provider.dart';
import '../../data/repositories/study_progress_repository.dart';
import '../../data/repositories/user_session_repository.dart';
import 'review_schedule_service.dart';
import 'study_reminder_service.dart';

/// نقطة وحدة كتجمّع كلشي: كتسجل الدقائق (إلا كانو)، كتقرا الإعدادات،
/// وكتبرمج إشعارات اليوم من جديد.
///
/// كتستعمل من main عند فتح التطبيق، ومن شاشة اختيار الوقيتة، ومن بعد
/// إكمال درس — فالأوقات كتبقى دايمًا مطابقة لحالة المستخدم الحقيقية.
class StudyReminderCoordinator {
  const StudyReminderCoordinator._();

  /// كتحدّث جدولة الإشعارات. `addMinutes` كتزيد دقائق الدراسة لليوم.
  /// كل خطأ كيتخبى عمداً: التذكير ماشي خاصو يطيّح التطبيق.
  static Future<void> refresh({int addMinutes = 0, DateTime? now}) async {
    try {
      final AppDatabase db = getAppDatabaseInstance();
      final repo = StudyProgressRepository(db);
      final userId = await UserSessionRepository().getActiveUserId();
      final moment = now ?? DateTime.now();

      if (addMinutes > 0) {
        await repo.recordMinutes(userId: userId, minutes: addMinutes, at: moment);
      }

      final service = StudyReminderService(db: db);
      final settings = await service.loadSettings();
      if (!settings.enabled) {
        await service.cancelAll();
        return;
      }

      final todayMinutes = await repo.minutesOnDay(userId, moment);
      final stats = await repo.loadStats(
        userId: userId,
        today: moment,
        goalMinutes: settings.goalMinutes,
      );

      final word = await service.dailyWord(now: moment);
      await service.apply(
        word: word,
        settings: settings,
        todayMinutes: todayMinutes,
        goalMinutes: settings.goalMinutes,
        streakDays: stats.currentStreak,
        now: moment,
      );

      // إشعار المراجعة: غير إلا كانو 10 كلمات ولا أكثر مستحقين اليوم.
      final reviewService = ReviewScheduleService();
      await reviewService.ensureRealCards(userId: userId, now: moment);
      final dueCount = await reviewService.dueCount(userId: userId, now: moment);
      final reviewAt = StudyReminderService.reviewReminderTime(
        dueCount: dueCount,
        now: moment,
        hour: settings.hour,
        minute: settings.minute,
      );
      await service.scheduleReviewDue(dueCount: dueCount, firstFire: reviewAt);
    } catch (error) {
      debugPrint('⚠️ [StudyReminderCoordinator] تعذّر تحديث إشعارات التذكير: $error');
    }
  }

  /// كتسجل إكمال درس (15 دقيقة) وكتعاود تجدول الإشعارات.
  static Future<void> onLessonCompleted({int minutes = 15}) async {
    try {
      final AppDatabase db = getAppDatabaseInstance();
      final repo = StudyProgressRepository(db);
      final userId = await UserSessionRepository().getActiveUserId();
      await repo.recordLessonCompleted(userId: userId, minutes: minutes);
    } catch (error) {
      debugPrint('⚠️ [StudyReminderCoordinator] تعذّر تسجيل وقت الدرس: $error');
    }
    await refresh();
  }
}
