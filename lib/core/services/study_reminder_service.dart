import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:timezone/data/latest_all.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

import '../../data/datasources/local/drift/app_database.dart';
import 'daily_word_source.dart';
import 'study_reminder_settings.dart';

/// خطة التذكير: فوقاش كيضرب الإشعار الأول، وواش خاص إشعار التشجيع.
class ReminderPlan {
  const ReminderPlan({required this.daily, required this.encouragement});

  /// الإشعار اليومي فالوقيتة اللي اختار المستخدم (كل نهار).
  final DateTime? daily;

  /// إشعار التشجيع من بعد ساعتين، غير إلا كان النهار مازال ما كمّلش.
  final DateTime? encouragement;

  bool get isEmpty => daily == null && encouragement == null;
}

/// حساب أوقات التذكير بلا أي اتصال بنظام الإشعارات (قابل للاختبار وحدوياً).
class StudyReminderPlanner {
  const StudyReminderPlanner._();

  /// شحال من دقيقة من بعد وقيتة الدراسة كيوصل إشعار التشجيع.
  static const int encouragementDelayMinutes = 120;

  /// أقصى وقت فاليوم لإشعار التشجيع، باش ما نفيقوش المستخدم متأخر.
  static const int latestEncouragementHour = 22;

  static ReminderPlan plan({
    required StudyReminderSettings settings,
    required int todayMinutes,
    required int goalMinutes,
    required DateTime now,
  }) {
    if (!settings.enabled) {
      return const ReminderPlan(daily: null, encouragement: null);
    }

    final daily = nextDailyOccurrence(now, settings.hour, settings.minute);
    final goalMet = todayMinutes >= goalMinutes;
    var encouragement = goalMet
        ? null
        : nextEncouragementOccurrence(now, settings.hour, settings.minute);

    // إلا كان وقت الدراسة متأخر (بحال 21:00)، إشعار التشجيع كيتقيّد قبل 22:00
    // وكيقدر يوقع قبل التذكير نفسو — فكنلغيو التشجيع فهاد الحالة.
    if (encouragement != null && !encouragement.isAfter(daily)) {
      encouragement = null;
    }

    return ReminderPlan(daily: daily, encouragement: encouragement);
  }

  /// أول مرة كيوصل فيها الإشعار اليومي: اليوم إلا مازال الوقت، ولا غدا.
  static DateTime nextDailyOccurrence(DateTime now, int hour, int minute) {
    final today = DateTime(now.year, now.month, now.day, hour, minute);
    if (today.isAfter(now)) {
      return today;
    }
    return DateTime(now.year, now.month, now.day, hour, minute)
        .add(const Duration(days: 1));
  }

  /// وقت إشعار التشجيع: وقيتة الدراسة + ساعتين، مقيّد قبل 22:00.
  /// كيرجع null إلا كان التشجيع غادي يوقع قبل التذكير نفسو (وقيتة دراسة متأخرة).
  static DateTime? nextEncouragementOccurrence(DateTime now, int hour, int minute) {
    final reminderToday = DateTime(now.year, now.month, now.day, hour, minute);
    var target = reminderToday.add(const Duration(minutes: encouragementDelayMinutes));
    final limit = DateTime(now.year, now.month, now.day, latestEncouragementHour, 0);
    if (target.isAfter(limit)) {
      target = limit;
    }
    if (!target.isAfter(reminderToday)) {
      return null;
    }
    if (target.isAfter(now)) {
      return target;
    }
    // فات وقت اليوم: الإشعار الجاي غدا فنفس الوقيتة.
    return target.add(const Duration(days: 1));
  }
}

/// واجهة نظام الإشعارات، قابلة للاستبدال فالتستات.
abstract class LocalNotificationsAdapter {
  Future<void> initialize();

  Future<bool> notificationsEnabled();

  Future<bool> requestPermission();

  Future<bool> openSystemSettings();

  Future<bool> exactAlarmsAllowed();

  /// كيبرمج إشعار كيتعاود كل نهار فنفس الوقيتة.
  Future<void> scheduleDaily({
    required int id,
    required String title,
    required String body,
    required DateTime firstFire,
    required bool exact,
  });

  /// كيبرمج إشعار مرة وحدة فوقت محدد (بلا تكرار).
  Future<void> scheduleOnce({
    required int id,
    required String title,
    required String body,
    required DateTime fireAt,
    required bool exact,
  });

  Future<void> cancel(int id);
}

/// التنفيذ الحقيقي فوق flutter_local_notifications.
class FlutterLocalNotificationsAdapter implements LocalNotificationsAdapter {
  FlutterLocalNotificationsAdapter({FlutterLocalNotificationsPlugin? plugin})
      : _plugin = plugin ?? FlutterLocalNotificationsPlugin();

  final FlutterLocalNotificationsPlugin _plugin;
  bool _initialized = false;

  static const String channelId = 'befahm_daily_reminder';
  static const String channelName = 'تذكير الدرس اليومي';
  static const String channelDescription = 'تذكير يومي فوقت الدراسة اللي اختارو المستخدم، وإشعار تشجيع إلا ما كمّلش.';

  @override
  Future<void> initialize() async {
    if (_initialized) return;
    await _configureTimeZone();
    const settings = InitializationSettings(
      android: AndroidInitializationSettings('@mipmap/ic_launcher'),
      iOS: DarwinInitializationSettings(
        requestAlertPermission: false,
        requestBadgePermission: false,
        requestSoundPermission: false,
      ),
    );
    await _plugin.initialize(settings);
    _initialized = true;
  }

  Future<void> _configureTimeZone() async {
    try {
      tzdata.initializeTimeZones();
      try {
        final name = await FlutterTimezone.getLocalTimezone();
        tz.setLocalLocation(tz.getLocation(name));
      } catch (_) {
        // احتياط: كنستعملو الفرق الحالي ديال الجهاز باش الأوقات تبقى صحيحة.
        final offset = DateTime.now().timeZoneOffset.inHours;
        final sign = offset >= 0 ? '-' : '+';
        tz.setLocalLocation(tz.getLocation('Etc/GMT$sign${offset.abs()}'));
      }
    } catch (_) {
      // إلا فشل التحميل كنخليو tz.local كيفما كان؛ الإشعارات كتبقى كتخدم بالتوقيت العالمي.
    }
  }

  @override
  Future<bool> notificationsEnabled() async {
    try {
      final android = _plugin.resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin>();
      final enabled = await android?.areNotificationsEnabled();
      return enabled ?? true;
    } catch (_) {
      return true;
    }
  }

  @override
  Future<bool> requestPermission() async {
    try {
      final android = _plugin.resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin>();
      final granted = await android?.requestNotificationsPermission();
      return granted ?? true;
    } catch (_) {
      return false;
    }
  }

  @override
  Future<bool> openSystemSettings() async {
    try {
      return await openAppSettings();
    } catch (_) {
      return false;
    }
  }

  @override
  Future<bool> exactAlarmsAllowed() async {
    try {
      final android = _plugin.resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin>();
      final allowed = await android?.canScheduleExactNotifications();
      return allowed ?? false;
    } catch (_) {
      return false;
    }
  }

  @override
  Future<void> scheduleDaily({
    required int id,
    required String title,
    required String body,
    required DateTime firstFire,
    required bool exact,
  }) async {
    await initialize();
    final when = tz.TZDateTime(
      tz.local,
      firstFire.year,
      firstFire.month,
      firstFire.day,
      firstFire.hour,
      firstFire.minute,
    );
    final details = NotificationDetails(
      android: AndroidNotificationDetails(
        channelId,
        channelName,
        channelDescription: channelDescription,
        importance: Importance.high,
        priority: Priority.high,
        styleInformation: BigTextStyleInformation(body),
      ),
      iOS: const DarwinNotificationDetails(),
    );
    await _plugin.zonedSchedule(
      id,
      title,
      body,
      when,
      details,
      androidScheduleMode: exact
          ? AndroidScheduleMode.exactAllowWhileIdle
          : AndroidScheduleMode.inexactAllowWhileIdle,
      matchDateTimeComponents: DateTimeComponents.time,
    );
  }

  @override
  Future<void> scheduleOnce({
    required int id,
    required String title,
    required String body,
    required DateTime fireAt,
    required bool exact,
  }) async {
    await initialize();
    final when = tz.TZDateTime(
      tz.local,
      fireAt.year,
      fireAt.month,
      fireAt.day,
      fireAt.hour,
      fireAt.minute,
    );
    final details = NotificationDetails(
      android: AndroidNotificationDetails(
        channelId,
        channelName,
        channelDescription: channelDescription,
        importance: Importance.high,
        priority: Priority.high,
        styleInformation: BigTextStyleInformation(body),
      ),
      iOS: const DarwinNotificationDetails(),
    );
    await _plugin.zonedSchedule(
      id,
      title,
      body,
      when,
      details,
      androidScheduleMode: exact
          ? AndroidScheduleMode.exactAllowWhileIdle
          : AndroidScheduleMode.inexactAllowWhileIdle,
    );
  }

  @override
  Future<void> cancel(int id) async {
    await _plugin.cancel(id);
  }
}

/// خدمة التذكير اليومي: كتقرا الإعدادات، كتخطط، وكتبرمج الإشعارات.
class StudyReminderService {
  StudyReminderService({
    required AppDatabase db,
    LocalNotificationsAdapter? adapter,
  })  : _store = StudyReminderSettingsStore(db),
        _adapter = adapter ?? FlutterLocalNotificationsAdapter();

  static const int dailyReminderId = 4301;
  static const int encouragementId = 4302;
  static const int reviewDueId = 4303;

  /// عتبة إشعار المراجعة: ما كنشعروش إلا كانو 10 كلمات ولا أكثر مستحقين.
  static const int reviewThreshold = 10;

  /// وقت إشعار المراجعة: نفس ساعة تذكير الدرس. كيرجع null إلا ما كانش
  /// نصاب الكلمات المستحقة ولا الوقت فات.
  static DateTime? reviewReminderTime({
    required int dueCount,
    required DateTime now,
    required int hour,
    required int minute,
    int threshold = reviewThreshold,
  }) {
    if (dueCount < threshold) return null;
    final at = DateTime(now.year, now.month, now.day, hour, minute);
    if (!at.isAfter(now)) return null;
    return at;
  }

  /// كيبرمج إشعار «عندك كلمات مستحقة» ولا كيلغيه إلا ما بقاش النصاب.
  Future<void> scheduleReviewDue({
    required int dueCount,
    required DateTime? firstFire,
    bool exact = false,
  }) async {
    if (kIsWeb) return;
    await _adapter.cancel(reviewDueId);
    if (firstFire == null || dueCount < reviewThreshold) return;
    await _adapter.scheduleDaily(
      id: reviewDueId,
      title: 'عندك كلمات مستحقة 📚',
      body: '$dueCount كلمة مستحقة اليوم — 5 دقائق وكتمشي. راجع دابا قبل ما تتنسى.',
      firstFire: firstFire,
      exact: exact,
    );
  }

  final StudyReminderSettingsStore _store;
  final LocalNotificationsAdapter _adapter;

  Future<StudyReminderSettings> loadSettings() => _store.load();

  Future<void> saveSettings(StudyReminderSettings settings) => _store.save(settings);

  /// واش الإشعارات مسموحة دابا فالجهاز؟ (Android 13+ كتحتاج إذن صريح)
  Future<bool> notificationsAllowed() async {
    if (kIsWeb) return false;
    return _adapter.notificationsEnabled();
  }

  /// كيطلب الإذن مرة واحدة فقط فبلاصة مفهومة (شاشة اختيار الوقيتة).
  Future<bool> requestPermission() async {
    if (kIsWeb) return false;
    return _adapter.requestPermission();
  }

  /// إلا رفض المستخدم الإذن: كنفتحو إعدادات التطبيق باش يقدر يفعّلها من بعد.
  Future<bool> openNotificationSettings() async {
    if (kIsWeb) return false;
    return _adapter.openSystemSettings();
  }

  /// كتطبّق الإعدادات الحالية: كتلغي القديم وكتبرمج الجديد.
  /// كلمة اليوم للإشعار: من نفس خطة الودجت (مصدر واحد).
  Future<DailyWord?> dailyWord({DateTime? now}) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return DailyWordSource.pickForToday(
        prefs.getString(DailyWordSource.scheduleKey),
        today: now ?? DateTime.now(),
        fallbackWord: prefs.getString(DailyWordSource.wordKey) ?? '',
        fallbackMeaning: prefs.getString(DailyWordSource.meaningKey) ?? '',
        fallbackExample: prefs.getString(DailyWordSource.exampleKey) ?? '',
      );
    } catch (_) {
      return null;
    }
  }

  Future<ReminderPlan> apply({
    required StudyReminderSettings settings,
    required int todayMinutes,
    required int goalMinutes,
    int streakDays = 0,
    DateTime? now,
    DailyWord? word,
  }) async {
    final moment = now ?? DateTime.now();
    final plan = StudyReminderPlanner.plan(
      settings: settings,
      todayMinutes: todayMinutes,
      goalMinutes: goalMinutes,
      now: moment,
    );

    if (kIsWeb) {
      return plan;
    }

    await cancelAll();
    if (plan.isEmpty) {
      return plan;
    }

    final exact = await _adapter.exactAlarmsAllowed();

    if (plan.daily != null) {
      // الإشعار اليومي كيحمل كلمة اليوم (نفس اللي فالودجت) إلا كانت واجدة،
      // وإلا كيبقى النص التشجيعي القديم.
      final wordText = DailyWordSource.notificationText(word);
      await _adapter.scheduleDaily(
        id: dailyReminderId,
        title: wordText?.title ?? 'وقت الدرس ديالك ⏰',
        body: wordText?.body ??
            '$goalMinutes دقيقة اليوم كافيين باش تزيد نهار فالمسار. نبداو دابا؟',
        firstFire: plan.daily!,
        exact: exact,
      );
    }

    if (plan.encouragement != null) {
      await _adapter.scheduleDaily(
        id: encouragementId,
        title: 'ما تستسلمش 💪',
        body: _encouragementBody(goalMinutes: goalMinutes, streakDays: streakDays),
        firstFire: plan.encouragement!,
        exact: exact,
      );
    }

    return plan;
  }

  static String _encouragementBody({required int goalMinutes, required int streakDays}) {
    final base = 'باقي عندك $goalMinutes دقيقة اليوم. حتى 5 دقايق كيحتسبو، وماشي محتاج تبدأ من الصفر.';
    if (streakDays > 0) {
      return '$base سلسلتك ديال $streakDays أيام كتبقى محفوظة اليوم.';
    }
    return '$base سلسلتك كتبدا من اليوم.';
  }

  Future<void> cancelAll() async {
    if (kIsWeb) return;
    await _adapter.cancel(dailyReminderId);
    await _adapter.cancel(encouragementId);
    await _adapter.cancel(reviewDueId);
  }
}
