import 'package:flutter_test/flutter_test.dart';
import 'package:drift/native.dart';
import 'package:befahm/core/services/study_reminder_service.dart';
import 'package:befahm/core/services/study_reminder_settings.dart';
import 'package:befahm/data/datasources/local/drift/app_database.dart';

/// تخطيط إشعارات التذكير: الأوقات، إشعار التشجيع، وحفظ الإعدادات.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('تخطيط الأوقات', () {
    const evening = StudyReminderSettings(
      enabled: true,
      hour: 17,
      minute: 30,
      presetKey: 'evening',
    );

    test('التذكير كيوصل اليوم إلا كان الوقت مازال ما فاتش', () {
      final plan = StudyReminderPlanner.plan(
        settings: evening,
        todayMinutes: 0,
        goalMinutes: 15,
        now: DateTime(2026, 12, 19, 10, 0),
      );

      expect(plan.daily, DateTime(2026, 12, 19, 17, 30));
      expect(plan.encouragement, DateTime(2026, 12, 19, 19, 30));
    });

    test('إلا فات الوقت، التذكير كيوصل غدا فنفس الساعة', () {
      final plan = StudyReminderPlanner.plan(
        settings: evening,
        todayMinutes: 0,
        goalMinutes: 15,
        now: DateTime(2026, 12, 19, 20, 0),
      );

      expect(plan.daily, DateTime(2026, 12, 20, 17, 30));
      expect(plan.encouragement, DateTime(2026, 12, 20, 19, 30));
    });

    test('إلا كمّل المستخدم 15 دقيقة، ما كاينش إشعار تشجيع', () {
      final plan = StudyReminderPlanner.plan(
        settings: evening,
        todayMinutes: 15,
        goalMinutes: 15,
        now: DateTime(2026, 12, 19, 12, 0),
      );

      expect(plan.daily, DateTime(2026, 12, 19, 17, 30));
      expect(plan.encouragement, isNull);
    });

    test('التذكير المطفي كيلغي كلشي', () {
      final plan = StudyReminderPlanner.plan(
        settings: evening.copyWith(enabled: false),
        todayMinutes: 0,
        goalMinutes: 15,
        now: DateTime(2026, 12, 19, 10, 0),
      );

      expect(plan.isEmpty, isTrue);
    });

    test('إشعار التشجيع كيتقيّد قبل 22:00', () {
      const late = StudyReminderSettings(
        enabled: true,
        hour: 21,
        minute: 0,
        presetKey: 'night',
      );
      final target = StudyReminderPlanner.nextEncouragementOccurrence(
        DateTime(2026, 12, 19, 9, 0),
        late.hour,
        late.minute,
      );

      expect(target, DateTime(2026, 12, 19, 22, 0));
    });

    test('إلا كان التشجيع غادي يوقع قبل التذكير، كيتلغى', () {
      const veryLate = StudyReminderSettings(
        enabled: true,
        hour: 23,
        minute: 0,
        presetKey: 'custom',
      );
      final plan = StudyReminderPlanner.plan(
        settings: veryLate,
        todayMinutes: 0,
        goalMinutes: 15,
        now: DateTime(2026, 12, 19, 9, 0),
      );

      expect(plan.daily, DateTime(2026, 12, 19, 23, 0));
      expect(plan.encouragement, isNull);
    });

    test('وقت مخصص دقيق كيتحفظ كيفما هو', () {
      const custom = StudyReminderSettings(
        enabled: true,
        hour: 6,
        minute: 45,
        presetKey: 'custom',
      );
      final plan = StudyReminderPlanner.plan(
        settings: custom,
        todayMinutes: 3,
        goalMinutes: 15,
        now: DateTime(2026, 12, 19, 5, 0),
      );

      expect(plan.daily, DateTime(2026, 12, 19, 6, 45));
      expect(plan.encouragement, DateTime(2026, 12, 19, 8, 45));
    });
  });

  group('حفظ الإعدادات فجدول app_settings', () {
    late AppDatabase db;
    late StudyReminderSettingsStore store;

    setUp(() {
      db = AppDatabase(NativeDatabase.memory());
      store = StudyReminderSettingsStore(db);
    });

    tearDown(() async {
      await db.close();
    });

    test('بلا أي إعداد محفوظ كنرجعو للافتراضي (مطفي)', () async {
      final settings = await store.load();
      expect(settings.enabled, isFalse);
      expect(settings.goalMinutes, 15);
    });

    test('الحفظ والقراءة كيدورو بنفس القيم', () async {
      const chosen = StudyReminderSettings(
        enabled: true,
        hour: 7,
        minute: 30,
        presetKey: 'morning',
      );
      await store.save(chosen);
      final loaded = await store.load();

      expect(loaded.enabled, isTrue);
      expect(loaded.hour, 7);
      expect(loaded.minute, 30);
      expect(loaded.presetKey, 'morning');
      expect(loaded.timeLabel, '07:30');
      expect(loaded.labelAr, 'الصباح');
    });

    test('القيم الخاطئة كترجع للافتراضي بلا ما تطيّح التطبيق', () async {
      final loaded = StudyReminderSettings.fromStorage({
        StudyReminderSettingsStore.keyEnabled: '1',
        StudyReminderSettingsStore.keyHour: '99',
        StudyReminderSettingsStore.keyMinute: 'oops',
        StudyReminderSettingsStore.keyPreset: 'custom',
      });

      expect(loaded.enabled, isTrue);
      expect(loaded.hour, StudyReminderSettings.defaults.hour);
      expect(loaded.minute, StudyReminderSettings.defaults.minute);
    });

    test('الاقتراح كيتعرف من الوقت', () {
      expect(StudyReminderSettings.presetKeyFor(17, 30), 'evening');
      expect(StudyReminderSettings.presetKeyFor(9, 12), 'custom');
    });
  });

  group('جدولة الإشعارات عبر الخدمة', () {
    late AppDatabase db;
    late _FakeNotifications adapter;
    late StudyReminderService service;

    setUp(() {
      db = AppDatabase(NativeDatabase.memory());
      adapter = _FakeNotifications();
      service = StudyReminderService(db: db, adapter: adapter);
    });

    tearDown(() async {
      await db.close();
    });

    test('التذكير اليومي والتشجيع كيتبرمجو بجوج', () async {
      const settings = StudyReminderSettings(
        enabled: true,
        hour: 17,
        minute: 30,
        presetKey: 'evening',
      );
      final plan = await service.apply(
        settings: settings,
        todayMinutes: 0,
        goalMinutes: 15,
        streakDays: 4,
        now: DateTime(2026, 12, 19, 9, 0),
      );

      expect(plan.daily, DateTime(2026, 12, 19, 17, 30));
      expect(adapter.scheduled.length, 2);
      expect(adapter.scheduled.first.id, StudyReminderService.dailyReminderId);
      expect(adapter.scheduled.last.id, StudyReminderService.encouragementId);
      expect(adapter.scheduled.last.title, 'ما تستسلمش 💪');
      expect(adapter.scheduled.last.body, contains('4 أيام'));
      expect(adapter.scheduled.first.body, contains('15 دقيقة'));
    });

    test('ملي يكمل الهدف، إشعار التشجيع كيتلغى', () async {
      const settings = StudyReminderSettings(
        enabled: true,
        hour: 17,
        minute: 30,
        presetKey: 'evening',
      );
      await service.apply(
        settings: settings,
        todayMinutes: 15,
        goalMinutes: 15,
        now: DateTime(2026, 12, 19, 9, 0),
      );

      expect(adapter.scheduled.length, 1);
      expect(adapter.scheduled.single.id, StudyReminderService.dailyReminderId);
    });

    test('ملي التذكير مطفي، كلشي كيتلغى وما كيتبرمج والو', () async {
      await service.apply(
        settings: StudyReminderSettings.defaults,
        todayMinutes: 0,
        goalMinutes: 15,
        now: DateTime(2026, 12, 19, 9, 0),
      );

      expect(adapter.scheduled, isEmpty);
      expect(adapter.cancelled, contains(StudyReminderService.dailyReminderId));
      expect(adapter.cancelled, contains(StudyReminderService.encouragementId));
    });

    test('الجدولة كتعاود كتلغي القديم قبل ما تبرمج الجديد', () async {
      const settings = StudyReminderSettings(
        enabled: true,
        hour: 7,
        minute: 30,
        presetKey: 'morning',
      );
      await service.apply(
        settings: settings,
        todayMinutes: 0,
        goalMinutes: 15,
        now: DateTime(2026, 12, 19, 6, 0),
      );
      await service.apply(
        settings: settings,
        todayMinutes: 0,
        goalMinutes: 15,
        now: DateTime(2026, 12, 19, 6, 0),
      );

      // كل apply كتلغي 3 إشعارات (الدرس، التشجيع، والمراجعة) وكتبرمج 2.
      expect(adapter.cancelled.length, 6);
      expect(adapter.scheduled.length, 4);
    });

    test('إلا كان الإذن مرفوض، الخدمة كترجع الحالة بلا ما تطيّح', () async {
      adapter.enabled = false;
      expect(await service.notificationsAllowed(), isFalse);
      expect(await service.requestPermission(), isFalse);
    });
  });

  group('حالة التذكير فالإعدادات', () {
    const off = StudyReminderSettings(
      enabled: false,
      hour: 17,
      minute: 30,
      presetKey: 'evening',
    );
    const on = StudyReminderSettings(
      enabled: true,
      hour: 7,
      minute: 5,
      presetKey: 'morning',
    );

    test('ما تحملاتش الإعدادات بعد', () {
      expect(
        reminderStatusLabel(settings: null, notificationsAllowed: true),
        '…',
      );
    });

    test('التذكير مطفي', () {
      expect(
        reminderStatusLabel(settings: off, notificationsAllowed: true),
        'مطفي',
      );
    });

    test('شاعل وكيبين الوقت اللي اختار المستخدم', () {
      expect(
        reminderStatusLabel(settings: on, notificationsAllowed: true),
        'كل نهار فـ07:05',
      );
    });

    test('شاعل ولكن الإشعارات مطفية فالهاتف', () {
      expect(
        reminderStatusLabel(settings: on, notificationsAllowed: false),
        'مطفي فالهاتف',
      );
      expect(
        reminderBlockedBySystem(settings: on, notificationsAllowed: false),
        isTrue,
      );
    });

    test('مطفي فالإعدادات ماشي مبلوكي', () {
      expect(
        reminderBlockedBySystem(settings: off, notificationsAllowed: false),
        isFalse,
      );
      expect(
        reminderBlockedBySystem(settings: null, notificationsAllowed: false),
        isFalse,
      );
    });
  });
}

class _ScheduledNotification {
  const _ScheduledNotification({
    required this.id,
    required this.title,
    required this.body,
    required this.firstFire,
    required this.exact,
  });

  final int id;
  final String title;
  final String body;
  final DateTime firstFire;
  final bool exact;
}

class _FakeNotifications implements LocalNotificationsAdapter {
  final List<_ScheduledNotification> scheduled = [];
  final List<int> cancelled = [];
  bool enabled = true;
  bool exact = false;

  @override
  Future<void> initialize() async {}

  @override
  Future<bool> notificationsEnabled() async => enabled;

  @override
  Future<bool> requestPermission() async => enabled;

  @override
  Future<bool> openSystemSettings() async => true;

  @override
  Future<bool> exactAlarmsAllowed() async => exact;

  @override
  Future<void> scheduleDaily({
    required int id,
    required String title,
    required String body,
    required DateTime firstFire,
    required bool exact,
  }) async {
    scheduled.add(_ScheduledNotification(
      id: id,
      title: title,
      body: body,
      firstFire: firstFire,
      exact: exact,
    ));
  }

  @override
  Future<void> scheduleOnce({
    required int id,
    required String title,
    required String body,
    required DateTime fireAt,
    required bool exact,
  }) async {
    scheduled.add(_ScheduledNotification(
      id: id,
      title: title,
      body: body,
      firstFire: fireAt,
      exact: exact,
    ));
  }

  @override
  Future<void> cancel(int id) async {
    cancelled.add(id);
  }
}
