import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:shared_preferences/shared_preferences.dart';
import '../../core/config/app_config.dart';
import '../../core/services/connectivity_service.dart';

typedef HttpGetJsonFn = Future<({int statusCode, String body})> Function(
  Uri uri,
  Duration timeout,
);

/// نتيجة تحديث المحتوى الاختياري عبر الإنترنت
class RemoteContentFetchResult {
  final bool success;
  final int newlyCachedCount;
  final int totalCachedCount;
  final String messageAr;

  const RemoteContentFetchResult({
    required this.success,
    required this.newlyCachedCount,
    required this.totalCachedCount,
    required this.messageAr,
  });
}

/// مستودع المحتوى السحابي الاختياري مع التخزين المحلي للعمل Offline بعد التحميل
class RemoteContentRepository {
  static const String _keyCachedVocab = 'ej60_remote_cached_vocab';
  static const String _keyLastFetchedAt = 'ej60_remote_last_fetched_at';

  final ConnectivityService _connectivityService;
  final String _contentUrl;
  final HttpGetJsonFn _httpGet;

  RemoteContentRepository({
    ConnectivityService? connectivityService,
    String? contentUrl,
    HttpGetJsonFn? httpGet,
  })  : _connectivityService = connectivityService ?? ConnectivityService(),
        _contentUrl = (contentUrl ?? AppConfig.remoteContentUrl).trim(),
        _httpGet = httpGet ?? _defaultHttpGet;

  static Future<({int statusCode, String body})> _defaultHttpGet(
    Uri uri,
    Duration timeout,
  ) async {
    final client = HttpClient()..connectionTimeout = timeout;
    try {
      final request = await client.getUrl(uri).timeout(timeout);
      request.headers.set(HttpHeaders.acceptHeader, 'application/json');
      final response = await request.close().timeout(timeout);
      final body = await response.transform(utf8.decoder).join().timeout(timeout);
      return (statusCode: response.statusCode, body: body);
    } finally {
      client.close(force: true);
    }
  }

  /// استرجاع المفردات المخزنة محلياً من حزم التحديث للعمل بدون إنترنت
  Future<List<Map<String, String>>> getCachedRemoteVocabulary() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_keyCachedVocab);
      if (raw == null || raw.isEmpty) return const [];
      final decoded = jsonDecode(raw);
      if (decoded is! List) return const [];

      final List<Map<String, String>> result = [];
      for (final item in decoded) {
        if (item is Map) {
          final map = <String, String>{};
          item.forEach((k, v) {
            if (k != null && v != null) {
              map[k.toString()] = v.toString();
            }
          });
          if ((map['id']?.isNotEmpty ?? false) &&
              (map['en']?.isNotEmpty ?? false)) {
            result.add(map);
          }
        }
      }
      return result;
    } catch (_) {
      return const [];
    }
  }

  /// استخراج كلمات إضافية جديدة غير مكررة مع الكلمات التي درسها المستخدم سابقاً
  Future<List<Map<String, String>>> getAvailableNewRemoteWords(
    Set<String> encounteredWordIds,
  ) async {
    final allCached = await getCachedRemoteVocabulary();
    final seenLower = <String>{};
    final filtered = <Map<String, String>>[];

    for (final word in allCached) {
      final id = word['id'] ?? '';
      final enLower = (word['en'] ?? '').toLowerCase();
      if (id.isEmpty ||
          encounteredWordIds.contains(id) ||
          seenLower.contains(enLower)) {
        continue;
      }
      seenLower.add(enLower);
      filtered.add(word);
    }
    return filtered;
  }

  /// تخزين حزمة مفردات محلياً مع منع التكرار
  Future<int> cacheVocabularyPacket(List<Map<String, String>> incoming) async {
    final prefs = await SharedPreferences.getInstance();
    final existing = await getCachedRemoteVocabulary();
    final existingIds = existing.map((e) => e['id'] ?? '').toSet();
    final existingEn =
        existing.map((e) => (e['en'] ?? '').toLowerCase()).toSet();

    int added = 0;
    final merged = List<Map<String, String>>.from(existing);
    for (final item in incoming) {
      final id = item['id']?.trim() ?? '';
      final en = item['en']?.trim() ?? '';
      if (id.isEmpty || en.isEmpty) continue;
      if (existingIds.contains(id) || existingEn.contains(en.toLowerCase())) {
        continue;
      }
      existingIds.add(id);
      existingEn.add(en.toLowerCase());
      merged.add(item);
      added++;
    }

    await prefs.setString(_keyCachedVocab, jsonEncode(merged));
    await prefs.setString(_keyLastFetchedAt, DateTime.now().toIso8601String());
    return added;
  }

  /// محاولة تحميل محتوى تعليمي إضافي عند توفر الإنترنت وتخزينه محلياً
  Future<RemoteContentFetchResult> fetchAndCacheLessons() async {
    final current = await getCachedRemoteVocabulary();
    final hasInternet = await _connectivityService.hasInternetConnection();

    if (!hasInternet) {
      return RemoteContentFetchResult(
        success: false,
        newlyCachedCount: 0,
        totalCachedCount: current.length,
        messageAr:
            'لا يتوفر اتصال بالإنترنت حالياً. تستمر الدروس المخزنة محلياً بالعمل بشكل طبيعي.',
      );
    }

    if (!AppConfig.isValidSecureEndpoint(_contentUrl)) {
      return RemoteContentFetchResult(
        success: true,
        newlyCachedCount: 0,
        totalCachedCount: current.length,
        messageAr:
            'المحتوى التعليمي الأساسي متاح بالكامل دون إنترنت، ولا توجد حزم سحابية مضافة حالياً.',
      );
    }

    try {
      final res = await _httpGet(
        Uri.parse(_contentUrl),
        AppConfig.networkTimeout,
      ).timeout(AppConfig.networkTimeout);

      if (res.statusCode < 200 || res.statusCode >= 300) {
        return RemoteContentFetchResult(
          success: false,
          newlyCachedCount: 0,
          totalCachedCount: current.length,
          messageAr:
              'تعذر جلب الدروس الإضافية مؤقتاً (رمز ${res.statusCode}).',
        );
      }

      final decoded = jsonDecode(res.body);
      final rawList = decoded is Map<String, dynamic>
          ? decoded['vocabulary']
          : decoded;

      if (rawList is! List) {
        return RemoteContentFetchResult(
          success: false,
          newlyCachedCount: 0,
          totalCachedCount: current.length,
          messageAr: 'صيغة بيانات الدروس الإضافية غير صالحة.',
        );
      }

      final parsed = <Map<String, String>>[];
      for (final entry in rawList) {
        if (entry is Map) {
          final map = <String, String>{};
          entry.forEach((k, v) {
            if (k != null && v != null) {
              map[k.toString()] = v.toString();
            }
          });
          if ((map['id']?.isNotEmpty ?? false) &&
              (map['en']?.isNotEmpty ?? false)) {
            parsed.add(map);
          }
        }
      }

      final added = await cacheVocabularyPacket(parsed);
      final updated = await getCachedRemoteVocabulary();
      return RemoteContentFetchResult(
        success: true,
        newlyCachedCount: added,
        totalCachedCount: updated.length,
        messageAr: added > 0
            ? 'تم تحميل وحفظ $added كلمة جديدة للعمل بها لاحقاً بدون إنترنت.'
            : 'جميع الدروس الإضافية محدّثة ومحفوظة محلياً.',
      );
    } catch (_) {
      return RemoteContentFetchResult(
        success: false,
        newlyCachedCount: 0,
        totalCachedCount: current.length,
        messageAr: 'تعذر تحديث المحتوى الإضافي الآن، تبقى دروسك المحلية جاهزة.',
      );
    }
  }

  Future<DateTime?> getLastFetchedAt() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_keyLastFetchedAt);
    return raw != null ? DateTime.tryParse(raw) : null;
  }
}
