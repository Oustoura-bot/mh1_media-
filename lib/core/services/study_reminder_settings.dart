
import '../../data/datasources/local/drift/app_database.dart';

/// اختيار المستخدم لوقيتة الدراسة اليومية + إعدادات التذكير.
///
/// كيتحفظ فجدول `app_settings` اللي كاين من قبل (مفتاح/قيمة)، بلا جدول جديد
/// وبلا هجرة (migration) جديدة، حتى ما يتعرضش تقدم المستخدم لأي خطر.

/// اقتراح جاهز ديال وقيتة الدراسة.
class StudyTimePreset {
  const StudyTimePreset({
    required this.key,
    required this.labelAr,
    required this.hintAr,
    required this.hour,
    required this.minute,
    required this.iconKey,
  });

  final String key;
  final String labelAr;
  final String hintAr;
  final int hour;
  final int minute;
  final String iconKey;

  String get timeLabel => '${hour.toString().padLeft(2, '0')}:${minute.toString().padLeft(2, '0')}';
}

/// الاقتراحات اللي كتظهر فشاشة اختيار الوقيتة.
const List<StudyTimePreset> studyTimePresets = [
  StudyTimePreset(
    key: 'morning',
    labelAr: 'الصباح',
    hintAr: 'قبل ما تبدا النهار، والدماغ مرتاح',
    hour: 7,
    minute: 30,
    iconKey: 'sunrise',
  ),
  StudyTimePreset(
    key: 'noon',
    labelAr: 'الظهيرة',
    hintAr: 'فوقت الراحة ولا الغدا',
    hour: 13,
    minute: 0,
    iconKey: 'sun',
  ),
  StudyTimePreset(
    key: 'evening',
    labelAr: 'العشية',
    hintAr: 'من بعد القارية، فوقت هادي',
    hour: 17,
    minute: 30,
    iconKey: 'sunset',
  ),
  StudyTimePreset(
    key: 'night',
    labelAr: 'الليل',
    hintAr: 'قبل ما تنعس، 15 دقيقة وكتسالي',
    hour: 21,
    minute: 0,
    iconKey: 'moon',
  ),
];

/// إعدادات التذكير اليومي.
class StudyReminderSettings {
  const StudyReminderSettings({
    required this.enabled,
    required this.hour,
    required this.minute,
    required this.presetKey,
    this.goalMinutes = StudyReminderSettings.defaultGoalMinutes,
  });

  static const int defaultGoalMinutes = 15;

  /// الافتراضي: العشية 17:30، والتذكير مطفي حتى يختار المستخدم وقتو.
  static const StudyReminderSettings defaults = StudyReminderSettings(
    enabled: false,
    hour: 17,
    minute: 30,
    presetKey: 'evening',
  );

  final bool enabled;
  final int hour;
  final int minute;

  /// مفتاح الاقتراح اللي اختارو المستخدم، ولا 'custom' إلا اختار وقت بنفسو.
  final String presetKey;
  final int goalMinutes;

  String get timeLabel => '${hour.toString().padLeft(2, '0')}:${minute.toString().padLeft(2, '0')}';

  StudyTimePreset? get preset {
    for (final item in studyTimePresets) {
      if (item.key == presetKey) return item;
    }
    return null;
  }

  String get labelAr => preset?.labelAr ?? 'وقت خاص';

  StudyReminderSettings copyWith({
    bool? enabled,
    int? hour,
    int? minute,
    String? presetKey,
    int? goalMinutes,
  }) {
    return StudyReminderSettings(
      enabled: enabled ?? this.enabled,
      hour: hour ?? this.hour,
      minute: minute ?? this.minute,
      presetKey: presetKey ?? this.presetKey,
      goalMinutes: goalMinutes ?? this.goalMinutes,
    );
  }

  Map<String, String> toStorage() => {
        StudyReminderSettingsStore.keyEnabled: enabled ? '1' : '0',
        StudyReminderSettingsStore.keyHour: hour.toString(),
        StudyReminderSettingsStore.keyMinute: minute.toString(),
        StudyReminderSettingsStore.keyPreset: presetKey,
        StudyReminderSettingsStore.keyGoalMinutes: goalMinutes.toString(),
      };

  static StudyReminderSettings fromStorage(Map<String, String> values) {
    final hour = int.tryParse(values[StudyReminderSettingsStore.keyHour] ?? '');
    final minute = int.tryParse(values[StudyReminderSettingsStore.keyMinute] ?? '');
    final goal = int.tryParse(values[StudyReminderSettingsStore.keyGoalMinutes] ?? '');
    return StudyReminderSettings(
      enabled: values[StudyReminderSettingsStore.keyEnabled] == '1',
      hour: (hour != null && hour >= 0 && hour <= 23) ? hour : defaults.hour,
      minute: (minute != null && minute >= 0 && minute <= 59) ? minute : defaults.minute,
      presetKey: values[StudyReminderSettingsStore.keyPreset] ?? defaults.presetKey,
      goalMinutes: (goal != null && goal >= 1 && goal <= 180) ? goal : defaultGoalMinutes,
    );
  }

  /// كيرجع مفتاح الاقتراح المطابق لوقت معين، ولا 'custom'.
  static String presetKeyFor(int hour, int minute) {
    for (final item in studyTimePresets) {
      if (item.hour == hour && item.minute == minute) return item.key;
    }
    return 'custom';
  }
}

/// واش التذكير شاعل ولكن النظام مبلوكيه (الإذن مرفوض ولا الإشعارات مطفية).
bool reminderBlockedBySystem({
  required StudyReminderSettings? settings,
  required bool notificationsAllowed,
}) {
  if (settings == null || !settings.enabled) return false;
  return !notificationsAllowed;
}

/// نص حالة التذكير اللي كيبان فالإعدادات.
///
/// - ما تحملاتش الإعدادات بعد: '…'
/// - التذكير مطفي: 'مطفي'
/// - شاعل ولكن الإشعارات مطفية فالهاتف: 'مطفي فالهاتف'
/// - شاعل: 'كل نهار فـHH:MM'
String reminderStatusLabel({
  required StudyReminderSettings? settings,
  required bool notificationsAllowed,
}) {
  if (settings == null) return '…';
  if (!settings.enabled) return 'مطفي';
  if (!notificationsAllowed) return 'مطفي فالهاتف';
  return 'كل نهار فـ${settings.timeLabel}';
}

/// قراءة وكتابة إعدادات التذكير فجدول `app_settings` المحلي.
class StudyReminderSettingsStore {
  StudyReminderSettingsStore(this._db);

  final AppDatabase _db;

  static const String keyEnabled = 'study_reminder_enabled';
  static const String keyHour = 'study_reminder_hour';
  static const String keyMinute = 'study_reminder_minute';
  static const String keyPreset = 'study_reminder_preset';
  static const String keyGoalMinutes = 'study_reminder_goal_minutes';

  static const List<String> keys = [keyEnabled, keyHour, keyMinute, keyPreset, keyGoalMinutes];

  Future<StudyReminderSettings> load() async {
    final rows = await (_db.select(_db.appSettingsTable)
          ..where((t) => t.key.isIn(keys)))
        .get();
    if (rows.isEmpty) {
      return StudyReminderSettings.defaults;
    }
    return StudyReminderSettings.fromStorage({
      for (final row in rows) row.key: row.value,
    });
  }

  Future<void> save(StudyReminderSettings settings) async {
    final now = DateTime.now();
    final values = settings.toStorage();
    for (final entry in values.entries) {
      await _db.into(_db.appSettingsTable).insertOnConflictUpdate(
            AppSettingsTableCompanion.insert(
              key: entry.key,
              value: entry.value,
              updatedAt: now,
            ),
          );
    }
  }
}
