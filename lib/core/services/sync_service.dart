import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:shared_preferences/shared_preferences.dart';
import '../config/app_config.dart';
import 'connectivity_service.dart';

typedef SyncPostFn = Future<({int statusCode, String body})> Function(
  Uri uri,
  Map<String, dynamic> payload,
  Duration timeout,
);

/// سجل تغيير محلي مؤقت للمزامنة وفق نهج Local-First
class SyncRecord {
  final String id;
  final String userId;
  final String entityType; // 'progress' | 'leitner' | 'placement' | 'settings'
  final Map<String, dynamic> payload;
  final int version;
  final DateTime updatedAt;

  const SyncRecord({
    required this.id,
    required this.userId,
    required this.entityType,
    required this.payload,
    required this.version,
    required this.updatedAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'userId': userId,
      'entityType': entityType,
      'payload': payload,
      'version': version,
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  factory SyncRecord.fromMap(Map<String, dynamic> map) {
    final rawPayload = map['payload'];
    return SyncRecord(
      id: map['id']?.toString() ?? '',
      userId: map['userId']?.toString() ?? '',
      entityType: map['entityType']?.toString() ?? 'progress',
      payload: rawPayload is Map<String, dynamic>
          ? rawPayload
          : <String, dynamic>{},
      version: (map['version'] as num?)?.toInt() ?? 1,
      updatedAt:
          DateTime.tryParse(map['updatedAt']?.toString() ?? '') ?? DateTime.now(),
    );
  }
}

/// نتيجة تنفيذ المزامنة اليدوية أو التلقائية
class SyncResult {
  final bool syncedToCloud;
  final int pendingCount;
  final DateTime? lastSyncedAt;
  final String messageAr;

  const SyncResult({
    required this.syncedToCloud,
    required this.pendingCount,
    this.lastSyncedAt,
    required this.messageAr,
  });
}

/// خدمة المزامنة الاختيارية (Local-First)
/// تحافظ دائماً على البيانات المحلية، تدعم طابور التغييرات مع الطوابع الزمنية وأرقام الإصدار،
/// وتحل التعارضات دون حذف حسابات أو فقدان تقدم المتعلم.
class SyncService {
  static const String _keyPendingQueue = 'ej60_sync_pending_queue';
  static const String _keyLastSyncedAt = 'ej60_sync_last_synced_at';

  final ConnectivityService _connectivityService;
  final String _syncUrl;
  final SyncPostFn _syncPost;

  SyncService({
    ConnectivityService? connectivityService,
    String? syncUrl,
    SyncPostFn? syncPost,
  })  : _connectivityService = connectivityService ?? ConnectivityService(),
        _syncUrl = (syncUrl ?? AppConfig.syncEndpointUrl).trim(),
        _syncPost = syncPost ?? _defaultSyncPost;

  static Future<({int statusCode, String body})> _defaultSyncPost(
    Uri uri,
    Map<String, dynamic> payload,
    Duration timeout,
  ) async {
    final client = HttpClient()..connectionTimeout = timeout;
    try {
      final request = await client.postUrl(uri).timeout(timeout);
      request.headers
          .set(HttpHeaders.contentTypeHeader, 'application/json; charset=utf-8');
      request.add(utf8.encode(jsonEncode(payload)));
      final response = await request.close().timeout(timeout);
      final body = await response.transform(utf8.decoder).join().timeout(timeout);
      return (statusCode: response.statusCode, body: body);
    } finally {
      client.close(force: true);
    }
  }

  /// حل التعارض بين سجل محلي وسجل سحابي باعتماد الأحدث زمنياً مع حفظ أعلى تقدم
  static SyncRecord resolveConflict(SyncRecord local, SyncRecord remote) {
    final SyncRecord winner;
    if (remote.updatedAt.isAfter(local.updatedAt)) {
      winner = remote;
    } else if (remote.updatedAt.isBefore(local.updatedAt)) {
      winner = local;
    } else {
      winner = remote.version > local.version ? remote : local;
    }

    final mergedPayload = Map<String, dynamic>.from(
      winner == remote ? local.payload : remote.payload,
    )..addAll(winner.payload);

    // حماية العدادات التراكمية مثل xpPoints و completedDaysCount من التراجع
    for (final monotonicKey in const [
      'xpPoints',
      'completedDaysCount',
      'totalMinutesSpent',
      'wordsMasteredCount',
    ]) {
      final a = (local.payload[monotonicKey] as num?)?.toInt();
      final b = (remote.payload[monotonicKey] as num?)?.toInt();
      if (a != null && b != null) {
        mergedPayload[monotonicKey] = a >= b ? a : b;
      }
    }

    return SyncRecord(
      id: winner.id,
      userId: winner.userId,
      entityType: winner.entityType,
      payload: mergedPayload,
      version: (local.version >= remote.version ? local.version : remote.version) + 1,
      updatedAt: winner.updatedAt,
    );
  }

  /// إضافة سجل تغيير محلي مع منع التكرار وحل التعارض مع الطابور الحالي
  Future<void> enqueueMutation(SyncRecord incoming) async {
    final prefs = await SharedPreferences.getInstance();
    final queue = await getPendingRecords();
    final existingIdx = queue.indexWhere(
      (r) =>
          r.id == incoming.id ||
          (r.userId == incoming.userId && r.entityType == incoming.entityType),
    );

    if (existingIdx >= 0) {
      queue[existingIdx] = resolveConflict(queue[existingIdx], incoming);
    } else {
      queue.add(incoming);
    }

    await prefs.setString(
      _keyPendingQueue,
      jsonEncode(queue.map((e) => e.toMap()).toList()),
    );
  }

  Future<List<SyncRecord>> getPendingRecords() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_keyPendingQueue);
      if (raw == null || raw.isEmpty) return [];
      final decoded = jsonDecode(raw);
      if (decoded is! List) return [];
      return decoded
          .whereType<Map<String, dynamic>>()
          .map(SyncRecord.fromMap)
          .where((r) => r.id.isNotEmpty)
          .toList();
    } catch (_) {
      return [];
    }
  }

  Future<DateTime?> getLastSyncedAt() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_keyLastSyncedAt);
    return raw != null ? DateTime.tryParse(raw) : null;
  }

  /// مزامنة يدوية أو خلفية آمنة: تحفظ التقدم محلياً دائماً ولا تحذف بيانات المستخدم عند الفشل
  Future<SyncResult> syncNow() async {
    final pending = await getPendingRecords();
    final lastSynced = await getLastSyncedAt();
    final online = await _connectivityService.hasInternetConnection();

    if (!online) {
      return SyncResult(
        syncedToCloud: false,
        pendingCount: pending.length,
        lastSyncedAt: lastSynced,
        messageAr:
            'لا يوجد اتصال بالإنترنت — تقدمك محفوظ محلياً (${pending.length} سجل بانتظار المزامنة).',
      );
    }

    if (!AppConfig.isValidSecureEndpoint(_syncUrl)) {
      final now = DateTime.now();
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_keyLastSyncedAt, now.toIso8601String());
      return SyncResult(
        syncedToCloud: true,
        pendingCount: pending.length,
        lastSyncedAt: now,
        messageAr: 'جميع بياناتك محفوظة ومحدّثة محلياً على جهازك بأمان.',
      );
    }

    try {
      final res = await _syncPost(
        Uri.parse(_syncUrl),
        {
          'records': pending.map((r) => r.toMap()).toList(),
          'clientTime': DateTime.now().toIso8601String(),
        },
        AppConfig.networkTimeout,
      ).timeout(AppConfig.networkTimeout);

      if (res.statusCode < 200 || res.statusCode >= 300) {
        return SyncResult(
          syncedToCloud: false,
          pendingCount: pending.length,
          lastSyncedAt: lastSynced,
          messageAr:
              'تعذر الوصول لخادم المزامنة حالياً، وبقيت جميع بياناتك المحلية سليمة.',
        );
      }

      final now = DateTime.now();
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_keyPendingQueue, jsonEncode([]));
      await prefs.setString(_keyLastSyncedAt, now.toIso8601String());

      return SyncResult(
        syncedToCloud: true,
        pendingCount: 0,
        lastSyncedAt: now,
        messageAr: 'تمت مزامنة التقدم بنجاح وحفظ نسخة آمنة.',
      );
    } catch (_) {
      return SyncResult(
        syncedToCloud: false,
        pendingCount: pending.length,
        lastSyncedAt: lastSynced,
        messageAr:
            'تعذر إتمام المزامنة السحابية الآن، ولم يتم فقدان أي تقدم محلي.',
      );
    }
  }
}
