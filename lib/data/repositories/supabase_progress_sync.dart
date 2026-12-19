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
class SupabaseProgressSync {
  SupabaseProgressSync(this._db, {SupabaseAuthClient? client})
      : _client = client ?? SupabaseAuthClient.instance;

  final AppDatabase _db;
  final SupabaseAuthClient _client;

  static const String entityType = 'progress';

  /// كيرفع صفوف التقدم ديال المستخدم. كيرجع عدد السجلات المرفوعة.
  Future<int> push({
    required SupabaseAccount account,
    required String userId,
  }) async {
    final rows = await (_db.select(_db.lessonProgressTable)
          ..where((t) => t.userId.equals(userId)))
        .get();
    if (rows.isEmpty) {
      return 0;
    }

    final records = rows
        .map(
          (row) => <String, dynamic>{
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
          },
        )
        .toList();

    await _client.upsertRecords(account: account, records: records);
    return records.length;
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
