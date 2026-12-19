import 'dart:async';
import 'privacy_settings.dart';
import 'dart:convert';
import 'dart:io';
import 'package:shared_preferences/shared_preferences.dart';
import '../config/app_config.dart';
import 'connectivity_service.dart';

typedef SyncPostFn = Future<({int statusCode, String body})> Function(
  Uri uri,
  Map<String, dynamic> payload,
  Duration timeout, {
  Map<String, String>? headers,
});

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
  /// عدد السجلات التي كانت أحدث على الخادم (تبقى محفوظة ولا تُحذف محلياً)
  final int conflictCount;

  const SyncResult({
    required this.syncedToCloud,
    required this.pendingCount,
    this.lastSyncedAt,
    required this.messageAr,
    this.conflictCount = 0,
  });
}

/// خدمة المزامنة الاختيارية (Local-First)
/// تحافظ دائماً على البيانات المحلية، تدعم طابور التغييرات مع الطوابع الزمنية وأرقام الإصدار،
/// وتحل التعارضات دون حذف حسابات أو فقدان تقدم المتعلم.
class SyncService {
  static const String _keyPendingQueue = 'ej60_sync_pending_queue';
  static const String _keyLastSyncedAt = 'ej60_sync_last_synced_at';
  static const String _keyDeviceId = 'ej60_sync_device_id';
  static const String _keyDeviceToken = 'ej60_sync_device_token';
  static const String _keyServerRecords = 'ej60_sync_server_records';

  final ConnectivityService _connectivityService;
  final String _syncUrl;
  final SyncPostFn _syncPost;
  final SyncPostFn _deviceRegister;

  SyncService({
    ConnectivityService? connectivityService,
    String? syncUrl,
    SyncPostFn? syncPost,
    SyncPostFn? deviceRegister,
  })  : _connectivityService = connectivityService ?? ConnectivityService(),
        _syncUrl = (syncUrl ?? AppConfig.syncEndpointUrl).trim(),
        _syncPost = syncPost ?? _defaultSyncPost,
        _deviceRegister = deviceRegister ?? _defaultSyncPost;

  static Future<({int statusCode, String body})> _defaultSyncPost(
    Uri uri,
    Map<String, dynamic> payload,
    Duration timeout, {
    Map<String, String>? headers,
  }) async {
    final client = HttpClient()..connectionTimeout = timeout;
    try {
      final request = await client.postUrl(uri).timeout(timeout);
      request.headers
          .set(HttpHeaders.contentTypeHeader, 'application/json; charset=utf-8');
      headers?.forEach((name, value) => request.headers.set(name, value));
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

  /// يفك ترميز رد الخادم ويعيده فقط إذا كان نجاحاً حقيقياً (success == true).
  static Map<String, dynamic>? _decodeSyncResponse(String body) {
    try {
      final decoded = jsonDecode(body);
      if (decoded is! Map<String, dynamic>) return null;
      if (decoded['success'] != true) return null;
      return decoded;
    } catch (_) {
      return null;
    }
  }

  /// عنوان تسجيل الجهاز مشتق من عنوان المزامنة نفسه (نفس الخادم، بلا أي query).
  String? _deviceRegisterUrl() {
    final base = Uri.tryParse(_syncUrl);
    if (base == null || !base.hasScheme || base.host.isEmpty) return null;
    return Uri(
      scheme: base.scheme,
      userInfo: base.userInfo.isEmpty ? null : base.userInfo,
      host: base.host,
      port: base.hasPort ? base.port : null,
      path: '/api/device/register',
    ).toString();
  }

  /// رمز الجهاز: يُطلب مرة واحدة ويُخزَّن محلياً، ويُستعمل كهوية للمزامنة.
  Future<({String deviceId, String token})?> _ensureDeviceCredentials() async {
    final prefs = await SharedPreferences.getInstance();
    final existingId = prefs.getString(_keyDeviceId) ?? '';
    final existingToken = prefs.getString(_keyDeviceToken) ?? '';
    if (existingId.isNotEmpty && existingToken.isNotEmpty) {
      return (deviceId: existingId, token: existingToken);
    }

    final registerUrl = _deviceRegisterUrl();
    if (registerUrl == null) return null;

    try {
      final res = await _deviceRegister(
        Uri.parse(registerUrl),
        const <String, dynamic>{},
        AppConfig.networkTimeout,
      ).timeout(AppConfig.networkTimeout);
      if (res.statusCode < 200 || res.statusCode >= 300) return null;

      final decoded = jsonDecode(res.body);
      if (decoded is! Map<String, dynamic> || decoded['success'] != true) return null;
      final deviceId = decoded['deviceId']?.toString() ?? '';
      final deviceToken = decoded['deviceToken']?.toString() ?? '';
      if (deviceId.isEmpty || deviceToken.isEmpty) return null;

      await prefs.setString(_keyDeviceId, deviceId);
      await prefs.setString(_keyDeviceToken, deviceToken);
      return (deviceId: deviceId, token: deviceToken);
    } catch (_) {
      return null;
    }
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

    // وضع بلا اتصالات خارجية: المزامنة كتبقى فالطابور المحلي.
    if (!await PrivacySettings.allowsOutboundCalls()) {
      return SyncResult(
        syncedToCloud: false,
        pendingCount: pending.length,
        lastSyncedAt: lastSynced,
        messageAr:
            'وضع بلا اتصالات خارجية نشط — تقدمك محفوظ محلياً (${pending.length} سجل بانتظار المزامنة).',
      );
    }

    if (!AppConfig.isValidSecureEndpoint(_syncUrl)) {
      return SyncResult(
        // No endpoint means no cloud upload happened; keep the queue pending.
        syncedToCloud: false,
        pendingCount: pending.length,
        lastSyncedAt: lastSynced,
        messageAr: 'المزامنة السحابية غير مفعّلة — تقدمك محفوظ محلياً (${pending.length} سجل بانتظار المزامنة).',
      );
    }

    try {
      final credentials = await _ensureDeviceCredentials();
      if (credentials == null) {
        return SyncResult(
          syncedToCloud: false,
          pendingCount: pending.length,
          lastSyncedAt: lastSynced,
          messageAr:
              'تعذر تسجيل هذا الجهاز في خادم المزامنة، وتقدمك محفوظ محلياً بالكامل.',
        );
      }

      final res = await _syncPost(
        Uri.parse(_syncUrl),
        {
          'records': pending.map((r) => r.toMap()).toList(),
          'clientTime': DateTime.now().toIso8601String(),
        },
        AppConfig.networkTimeout,
        headers: {'Authorization': 'Bearer ${credentials.token}'},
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

      // لا نمسح الطابور إلا بعد تأكيد نجاح حقيقي من الخادم (success: true)
      final decoded = _decodeSyncResponse(res.body);
      if (decoded == null) {
        return SyncResult(
          syncedToCloud: false,
          pendingCount: pending.length,
          lastSyncedAt: lastSynced,
          messageAr:
              'لم يتأكد نجاح المزامنة من الخادم، وبقيت جميع بياناتك محفوظة محلياً.',
        );
      }

      final now = DateTime.now();
      final prefs = await SharedPreferences.getInstance();
      final serverRecords = decoded['records'];

      // الخادم أكّد كل السجلات إلا اللي رجّعها كتعارض (نسخته أحدث أو مساوية).
      // نمسح من الطابور كل اللي تأكد — وإلا بقى كيعاود يبعثو للأبد ويشوف تعارض دائم —
      // ونخلي غير اللي عند الخادم نسخة أحدث منه، محفوظة للمراجعة.
      final conflictedKeys = <String>{};
      if (serverRecords is List) {
        for (final entry in serverRecords) {
          if (entry is Map && entry['id'] is String && entry['entityType'] is String) {
            conflictedKeys.add('${entry['entityType']}:${entry['id']}');
          }
        }
      }
      final remaining = pending
          .where((r) => conflictedKeys.contains('${r.entityType}:${r.id}'))
          .toList();

      await prefs.setString(
        _keyPendingQueue,
        jsonEncode(remaining.map((r) => r.toMap()).toList()),
      );
      await prefs.setString(_keyLastSyncedAt, now.toIso8601String());

      if (remaining.isNotEmpty) {
        await prefs.setString(_keyServerRecords, jsonEncode(serverRecords));
        return SyncResult(
          syncedToCloud: true,
          pendingCount: remaining.length,
          lastSyncedAt: now,
          conflictCount: remaining.length,
          messageAr:
              'تمت المزامنة، و${remaining.length} سجل أحدث على الخادم. تقدمك المحلي محفوظ كما هو.',
        );
      }

      await prefs.remove(_keyServerRecords);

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
