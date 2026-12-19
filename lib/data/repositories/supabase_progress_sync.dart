import 'package:drift/drift.dart';

import '../../core/services/supabase_auth_client.dart';
import '../datasources/local/drift/app_database.dart';

/// مزامنة التقدم بين قاعدة البيانات المحلية وحساب Supabase.
///
/// الاتجاهين:
///  - push: من الجهاز للسيرفر (بعد كل جلسة، فالخلفية).
///  - pull: من السيرفر للجهاز (ملي كيدخل المستخدم من جديد، مثلاً بعد مسح التطبيق).
///
/// كل سجل كيتعرف بمعرّف ثابت `progress_<lessonId>`، والسيرفر كيعاود يكتب
/// فوق نفس الصف بلا ما يتكرر.
///
/// من بعد ما تزادت الإنجازات والسلسلة، كنرفعو حتى الأيام الدراسية
/// (`daily_progress`) فنفس النوع `progress` وبمعرّف `progress_daily_<ymd>`،
/// حتى الدقائق والسلسلة يسافرو مع الحساب بحال باقي التقدم.
class SupabaseProgressSync {
  SupabaseProgressSync(this._db, {SupabaseAuthClient? client})
      : _client = client ?? SupabaseAuthClient.instance;

  final AppDatabase _db;
  final SupabaseAuthClient _client;

  static const String entityType = 'progress';

  /// بادئة معرّف سجل اليوم الدراسي.
  static const String dailyIdPrefix = 'progress_daily_';

  /// مفتاح كيميّز سجل اليوم الدراسي داخل payload.
  static const String dailyKind = 'daily';

  /// كيرفع صفوف التقدم ديال المستخدم. كيرجع عدد السجلات المرفوعة.
  Future<int> push({
    required SupabaseAccount account,
    required String userId,
  }) async {
    final lessonRows = await (_db.select(_db.lessonProgressTable)
          ..where((t) => t.userId.equals(userId)))
        .get();
    final dailyRows = await (_db.select(_db.dailyProgressTable)
          ..where((t) => t.userId.equals(userId) & t.minutesSpent.isBiggerThanValue(0)))
        .get();

    final records = <Map<String, dynamic>>[
      ...lessonRows.map((row) => _lessonRecord(account, row)),
      ...dailyRows.map((row) => _dailyRecord(account, row)),
    ];

    if (records.isEmpty) {
      return 0;
    }

    await _client.upsertRecords(account: account, records: records);
    return records.length;
  }

  Map<String, dynamic> _lessonRecord(
    SupabaseAccount account,
    LessonProgressTableData row,
  ) {
    return <String, dynamic>{
      'user_id': account.userId,
      'id': '${entityType}_${row.lessonId}',
      'entity_type': entityType,
      'version': 1,
      'updated_at': row.lastViewedAt.toUtc().toIso8601String(),
      'payload': <String, dynamic>{
        'lessonId': row.lessonId,
        'dayNumber': row.dayNumber,
        'mastery': row.masteryScore,
        'bestScore': row.score,
        'attempts': row.attemptsCount,
        'minutes': 0,
        'status': row.status,
        'lastViewedAt': row.lastViewedAt.toUtc().toIso8601String(),
      },
    };
  }

  /// سجل اليوم الدراسي: النسخة كتكبر مع الدقائق والدروس، فالسيرفر كيقبل التحديث
  /// والإنجازات ما كتضيعش فحالة تعارض بين جهازين.
  Map<String, dynamic> _dailyRecord(
    SupabaseAccount account,
    DailyProgressTableData row,
  ) {
    final day = _parseDay(row.dateYmd);
    return <String, dynamic>{
      'user_id': account.userId,
      'id': '$dailyIdPrefix${row.dateYmd}',
      'entity_type': entityType,
      'version': 1 + (row.minutesSpent * 10) + row.lessonsCompletedCount,
      'updated_at': DateTime.utc(day.year, day.month, day.day, 12).toIso8601String(),
      'payload': <String, dynamic>{
        'kind': dailyKind,
        'dateYmd': row.dateYmd,
        'minutesSpent': row.minutesSpent,
        'lessonsCompleted': row.lessonsCompletedCount,
        'wordsReviewed': row.wordsReviewedCount,
        'streakMaintained': row.streakMaintained,
        'masteryScoreAvg': row.masteryScoreAvg,
      },
    };
  }

  /// كيجيب سجلات التقدم من السيرفر ويكتبهم محلياً. كيرجع عدد الصفوف المحدّثة.
  Future<int> pull({
    required SupabaseAccount account,
    required String userId,
  }) async {
    final records = await _client.fetchRecords(account: account);
    var applied = 0;

    for (final record in records) {
      if (record['entity_type'] != entityType) {
        continue;
      }
      final payload = record['payload'];
      if (payload is! Map) {
        continue;
      }

      if ((payload['kind'] ?? '').toString() == dailyKind) {
        final changed = await _applyDaily(payload: payload, userId: userId);
        if (changed) applied++;
        continue;
      }

      final lessonId = (payload['lessonId'] ?? '').toString();
      if (lessonId.isEmpty) {
        continue;
      }

      final mastery = _num(payload['mastery']);
      final bestScore = _num(payload['bestScore']);
      final attempts = _int(payload['attempts']);
      final dayNumber = _int(payload['dayNumber']);
      final lastViewedAt =
          DateTime.tryParse((payload['lastViewedAt'] ?? '').toString()) ??
              DateTime.now();

      await _db.into(_db.lessonProgressTable).insertOnConflictUpdate(
            LessonProgressTableCompanion.insert(
              id: 'lp_${userId}_$lessonId',
              userId: userId,
              lessonId: lessonId,
              dayNumber: dayNumber < 1 ? 1 : dayNumber,
              startedAt: lastViewedAt,
              lastViewedAt: lastViewedAt,
              status: Value((payload['status'] ?? 'in_progress').toString()),
              score: Value(bestScore),
              masteryScore: Value(mastery),
              attemptsCount: Value(attempts),
              isNew: const Value(false),
            ),
          );
      applied++;
    }

    return applied;
  }

  /// كيدمج يوم دراسي جاي من السيرفر: كياخد الأكبر دائماً حتى ما يضيعش تقدم.
  Future<bool> _applyDaily({
    required Map<dynamic, dynamic> payload,
    required String userId,
  }) async {
    final dateYmd = (payload['dateYmd'] ?? '').toString();
    if (dateYmd.isEmpty) {
      return false;
    }

    final incomingMinutes = _int(payload['minutesSpent']);
    final incomingLessons = _int(payload['lessonsCompleted']);
    final incomingWords = _int(payload['wordsReviewed']);
    final incomingMastery = _num(payload['masteryScoreAvg']);
    final incomingStreak = payload['streakMaintained'] == true;

    final existing = await (_db.select(_db.dailyProgressTable)
          ..where((t) => t.userId.equals(userId) & t.dateYmd.equals(dateYmd)))
        .getSingleOrNull();

    final minutes = _max(existing?.minutesSpent ?? 0, incomingMinutes);
    final lessons = _max(existing?.lessonsCompletedCount ?? 0, incomingLessons);
    final words = _max(existing?.wordsReviewedCount ?? 0, incomingWords);
    final mastery = (existing?.masteryScoreAvg ?? 0.0) > incomingMastery
        ? existing!.masteryScoreAvg
        : incomingMastery;
    final streak = (existing?.streakMaintained ?? false) || incomingStreak;

    final unchanged = existing != null &&
        existing.minutesSpent == minutes &&
        existing.lessonsCompletedCount == lessons &&
        existing.wordsReviewedCount == words &&
        existing.masteryScoreAvg == mastery &&
        existing.streakMaintained == streak;
    if (unchanged) {
      return false;
    }

    await _db.into(_db.dailyProgressTable).insertOnConflictUpdate(
          DailyProgressTableCompanion.insert(
            id: existing?.id ?? 'dp_${userId}_$dateYmd',
            userId: userId,
            dateYmd: dateYmd,
            minutesSpent: Value(minutes),
            lessonsCompletedCount: Value(lessons),
            wordsReviewedCount: Value(words),
            masteryScoreAvg: Value(mastery),
            streakMaintained: Value(streak),
          ),
        );
    return true;
  }

  static int _max(int a, int b) => a > b ? a : b;

  static DateTime _parseDay(String value) {
    final parts = value.split('-');
    if (parts.length == 3) {
      final year = int.tryParse(parts[0]);
      final month = int.tryParse(parts[1]);
      final day = int.tryParse(parts[2]);
      if (year != null && month != null && day != null) {
        return DateTime(year, month, day);
      }
    }
    final now = DateTime.now();
    return DateTime(now.year, now.month, now.day);
  }

  static double _num(Object? value) {
    final parsed = value is num ? value.toDouble() : double.tryParse('$value');
    if (parsed == null || parsed.isNaN) {
      return 0;
    }
    return parsed.clamp(0.0, 1.0).toDouble();
  }

  static int _int(Object? value) {
    if (value is int) return value;
    if (value is num) return value.toInt();
    return int.tryParse('$value') ?? 0;
  }
}
