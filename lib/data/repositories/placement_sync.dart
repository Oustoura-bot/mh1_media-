import '../../core/enums/cefr_level.dart';
import '../../core/enums/placement_status.dart';
import '../../core/services/local_session_service.dart';
import '../../core/services/supabase_auth_client.dart';
import 'user_session_repository.dart';

/// مزامنة نتيجة اختبار تحديد المستوى مع الحساب.
///
/// النتيجة محفوظة محلياً فـSharedPreferences (حالة الاختبار + المستوى فالملف
/// الشخصي)، فهاد الصنف كيقراها من تماك وكيرفعها كسجل واحد `placement_<userId>`.
/// فـpull، إلا كان الجهاز الجديد ما دارش الاختبار، كناخدو النتيجة من السيرفر
/// باش المستخدم ما يعاودش الاختبار من الأول بعد المسح.
class PlacementSync {
  PlacementSync({
    SupabaseAuthClient? client,
    UserSessionRepository? sessions,
    LocalSessionService? localSession,
  })  : _client = client ?? SupabaseAuthClient.instance,
        _sessions = sessions ?? UserSessionRepository(),
        _localSession = localSession ?? LocalSessionService();

  final SupabaseAuthClient _client;
  final UserSessionRepository _sessions;
  final LocalSessionService _localSession;

  static const String entityType = 'placement';

  /// كيرفع نتيجة تحديد المستوى إلا كانت مكتملة. كيرجع عدد السجلات (0 أو 1).
  Future<int> push({
    required SupabaseAccount account,
    required String userId,
  }) async {
    final status = await _sessions.getPlacementStatus();
    final profile = await _localSession.getUserProfile(userId);
    final completed = status == PlacementStatus.completed ||
        (profile?.placementCompleted ?? false);
    if (!completed) {
      return 0;
    }

    final level = profile?.currentCefrLevel ?? CefrLevel.preA1;
    final eligibility = await _sessions.checkRetakeEligibility();
    final lastDate = eligibility['lastDate'];
    final completedAt = lastDate is DateTime ? lastDate.toUtc() : DateTime.now().toUtc();

    await _client.upsertRecords(
      account: account,
      records: [
        <String, dynamic>{
          'user_id': account.userId,
          'id': '${entityType}_$userId',
          'entity_type': entityType,
          'version': 1,
          'updated_at': completedAt.toIso8601String(),
          'payload': <String, dynamic>{
            'finalLevel': level.code,
            'completedAt': completedAt.toIso8601String(),
          },
        },
      ],
    );
    return 1;
  }

  /// كيطبّق نتيجة السيرفر إلا كان المحلي ما كملش الاختبار. كيرجع true إلا تبدل شي حاجة.
  Future<bool> pull({
    required SupabaseAccount account,
    required String userId,
  }) async {
    final records = await _client.fetchRecords(account: account);
    var applied = false;

    for (final record in records) {
      if ((record['entity_type'] ?? '').toString() != entityType) {
        continue;
      }
      final payload = record['payload'];
      if (payload is! Map) {
        continue;
      }
      final levelCode = (payload['finalLevel'] ?? '').toString().trim();
      if (levelCode.isEmpty) {
        continue;
      }

      final status = await _sessions.getPlacementStatus();
      final profile = await _localSession.getUserProfile(userId);
      final alreadyDone = status == PlacementStatus.completed ||
          (profile?.placementCompleted ?? false);
      if (alreadyDone) {
        continue;
      }

      final level = CefrLevel.fromString(levelCode);
      await _sessions.setPlacementStatus(PlacementStatus.completed);
      await _localSession.markPlacementCompleted(level);
      applied = true;
    }

    return applied;
  }
}
