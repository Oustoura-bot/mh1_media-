import 'dart:convert';

import 'package:drift/drift.dart';

import '../../data/datasources/local/drift/app_database.dart';
import '../../data/providers/database_provider.dart';

/// اقتراح وقيتة الدراسة: الساعة اللي كيتعلم فيها المستخدم بزاف.
class StudyTimeSuggestion {
  const StudyTimeSuggestion({
    required this.hour,
    required this.minute,
    required this.sessions,
    required this.days,
  });

  final int hour;
  final int minute;

  /// شحال من جلسة فهاد الساعة (فآخر [days] يوم).
  final int sessions;

  /// شحال من نهار فيهم جلسة فهاد الساعة.
  final int days;

  String get timeLabel =>
      '${hour.toString().padLeft(2, '0')}:${minute.toString().padLeft(2, '0')}';
}

/// سجل محلي لبدايات الجلسات (الساعة والنهار)، وكيحسب منها الساعة الغالبة.
///
/// كيتخزن فجدول `app_settings` (مفتاح/قيمة) — بلا جدول جديد وبلا هجرة،
/// إذن ما كاين حتى خطر على تقدم المستخدم.
class StudyTimeHistoryStore {
  StudyTimeHistoryStore(this._db);

  final AppDatabase _db;

  static const String keySessions = 'study_session_starts';

  /// كنسجلو غير بدايات الجلسات، وكنحتفظو بآخر 120 (يكفي لـ14 يوم).
  static const int maxEntries = 120;

  Future<List<DateTime>> load() async {
    final row = await (_db.select(_db.appSettingsTable)
          ..where((t) => t.key.equals(keySessions)))
        .getSingleOrNull();
    if (row == null) return const [];
    return decode(row.value);
  }

  /// كتسجل بداية جلسة (وقت واحد لكل جلسة، بلا تكرار فحال نفس الدقيقة).
  Future<void> record(DateTime at) async {
    final sessions = List<DateTime>.from(await load());
    final last = sessions.isEmpty ? null : sessions.last;
    if (last != null && at.difference(last).inMinutes.abs() < 1) return;
    sessions.add(at);
    final trimmed = sessions.length > maxEntries
        ? sessions.sublist(sessions.length - maxEntries)
        : sessions;
    await (_db.into(_db.appSettingsTable)).insertOnConflictUpdate(
          AppSettingsTableCompanion.insert(
            key: keySessions,
            value: encode(trimmed),
            updatedAt: at,
          ),
        );
  }

  static String encode(Iterable<DateTime> sessions) => jsonEncode(
        sessions.map((session) => session.toIso8601String()).toList(growable: false),
      );

  static List<DateTime> decode(String raw) {
    if (raw.trim().isEmpty) return const [];
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! List) return const [];
      final result = <DateTime>[];
      for (final item in decoded) {
        if (item is! String) continue;
        final parsed = DateTime.tryParse(item);
        if (parsed != null) result.add(parsed.toLocal());
      }
      return result;
    } catch (_) {
      return const [];
    }
  }
}

/// حساب «الوقت المقترح» من سجل الجلسات (بلا قاعدة بيانات، قابل للاختبار).
class StudyTimeSuggester {
  const StudyTimeSuggester._();

  /// أقل عدد جلسات باش نقترحو وقت (تحت هادشي ما كاين حتى نمط).
  static const int minSessions = 3;

  /// عدد الأيام اللي كنشوفو فيهم.
  static const int windowDays = 14;

  /// كيرجع الساعة الغالبة، ولا null إلا ما كانش معطيات كافيين.
  ///
  /// كنجمعو الجلسات فساعات (مثلا 20:00–20:59 = 20)، وكنفضلو الساعة اللي
  /// فيها أكثر جلسات؛ عند التعادل، الأقرب للعشية/الليل ما كيتفضلش — كناخدو
  /// الساعة اللي فيها أكثر نهارات مختلفة، ومن بعد الأحدث.
  static StudyTimeSuggestion? suggest(
    Iterable<DateTime> sessions, {
    DateTime? now,
    int days = windowDays,
    int minSessions = StudyTimeSuggester.minSessions,
  }) {
    final moment = now ?? DateTime.now();
    final cutoff = moment.subtract(Duration(days: days));
    final recent = <DateTime>[];
    for (final session in sessions) {
      final local = session.toLocal();
      if (local.isBefore(cutoff) || local.isAfter(moment.add(const Duration(minutes: 5)))) {
        continue;
      }
      recent.add(local);
    }
    if (recent.length < minSessions) return null;

    final perHour = <int, List<DateTime>>{};
    for (final session in recent) {
      perHour.putIfAbsent(session.hour, () => <DateTime>[]).add(session);
    }

    int? bestHour;
    var bestCount = 0;
    var bestDays = 0;
    for (final entry in perHour.entries) {
      final count = entry.value.length;
      final distinctDays = entry.value
          .map((s) => '${s.year}-${s.month}-${s.day}')
          .toSet()
          .length;
      final better = count > bestCount ||
          (count == bestCount && distinctDays > bestDays) ||
          (count == bestCount &&
              distinctDays == bestDays &&
              bestHour != null &&
              entry.key > bestHour);
      if (bestHour == null || better) {
        bestHour = entry.key;
        bestCount = count;
        bestDays = distinctDays;
      }
    }
    if (bestHour == null) return null;

    // الدقيقة الغالبة فديك الساعة (كتعطي وقت مقترح ماشي غير الساعة كاملة).
    final minutes = perHour[bestHour]!.map((s) => s.minute).toList()..sort();
    final minute = minutes[minutes.length ~/ 2];

    return StudyTimeSuggestion(
      hour: bestHour,
      minute: minute,
      sessions: bestCount,
      days: bestDays,
    );
  }
}

/// واجهة سهلة: تسجيل بداية جلسة، وقراءة الاقتراح.
///
/// كل خطأ كيتخبى عمداً: هادشي ماشي خاصو يوقف الدرس ولا التطبيق.
class StudyTimeHistory {
  const StudyTimeHistory._();

  static Future<void> recordSessionStart({DateTime? at}) async {
    try {
      await StudyTimeHistoryStore(getAppDatabaseInstance())
          .record(at ?? DateTime.now());
    } catch (_) {
      // بلا قاعدة بيانات (اختبارات): ما كاين ما نديرو.
    }
  }

  static Future<StudyTimeSuggestion?> suggestion({DateTime? now}) async {
    try {
      final sessions = await StudyTimeHistoryStore(getAppDatabaseInstance()).load();
      return StudyTimeSuggester.suggest(sessions, now: now);
    } catch (_) {
      return null;
    }
  }
}
