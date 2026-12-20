import 'dart:convert';
import 'dart:io';
import 'dart:math';

import '../../core/config/app_config.dart';
import '../../core/services/supabase_auth_client.dart';

/// تحدي مع صاحب: كود 6 حروف، ولوحة أسبوعية بالدقائق.
class Challenge {
  const Challenge({required this.id, required this.code, required this.createdBy});

  final String id;
  final String code;
  final String createdBy;

  static Challenge fromJson(Map<String, dynamic> json) => Challenge(
        id: (json['id'] ?? '').toString(),
        code: (json['code'] ?? '').toString(),
        createdBy: (json['created_by'] ?? '').toString(),
      );
}

class LeaderboardEntry {
  const LeaderboardEntry({
    required this.userId,
    required this.displayName,
    required this.minutes,
  });

  final String userId;
  final String displayName;
  final int minutes;

  static LeaderboardEntry fromJson(Map<String, dynamic> json) => LeaderboardEntry(
        userId: (json['user_id'] ?? '').toString(),
        displayName: (json['display_name'] ?? '').toString(),
        minutes: (json['minutes'] as num?)?.toInt() ?? 0,
      );
}

/// خدمة التحدي: PostgREST مباشرة مع توكن المستخدم، والـRLS كيحمي الصفوف.
///
/// الكتابة كتدوز عبر دوال RPC (create_challenge / join_challenge /
/// set_challenge_minutes) حيت الـRLS كتمنع غير الأعضاء من قراءة التحدي،
/// فالانضمام بكود مستحيل بلا دالة security definer.
class ChallengeService {
  ChallengeService({
    String? baseUrl,
    String? anonKey,
    SupabaseHttpFn? httpFn,
    Duration? timeout,
  })  : _baseUrl = (baseUrl ?? AppConfig.supabaseUrl).trim().replaceAll(RegExp(r'/$'), ''),
        _anonKey = (anonKey ?? AppConfig.supabaseAnonKey).trim(),
        _httpFn = httpFn ?? _defaultHttp,
        _timeout = timeout ?? AppConfig.networkTimeout;

  final String _baseUrl;
  final String _anonKey;
  final SupabaseHttpFn _httpFn;
  final Duration _timeout;

  static final ChallengeService instance = ChallengeService();

  bool get isEnabled => AppConfig.isValidSecureEndpoint(_baseUrl) && _anonKey.isNotEmpty;

  Map<String, String> _headers(SupabaseAccount account) => {
        'apikey': _anonKey,
        'Content-Type': 'application/json',
        'Accept': 'application/json',
        'Authorization': 'Bearer ${account.accessToken}',
        'Prefer': 'return=representation',
      };

  /// كود قصير: 6 حروف كبيرة بلا الحروف اللي كتلتبس (O/0، I/1).
  static String generateCode(Random random) {
    const alphabet = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';
    return List<String>.generate(6, (_) => alphabet[random.nextInt(alphabet.length)]).join();
  }

  /// بداية الأسبوع (الاثنين) بالتاريخ المحلي.
  static DateTime weekStart(DateTime date) {
    final day = DateTime(date.year, date.month, date.day);
    return day.subtract(Duration(days: day.weekday - DateTime.monday));
  }

  /// الترتيب: الدقائق الأعلى أولاً، وبعدها الاسم.
  static List<LeaderboardEntry> rank(List<LeaderboardEntry> entries) {
    final sorted = List<LeaderboardEntry>.from(entries)
      ..sort((a, b) {
        final byMinutes = b.minutes.compareTo(a.minutes);
        return byMinutes != 0 ? byMinutes : a.displayName.compareTo(b.displayName);
      });
    return sorted;
  }

  /// كيصاوب تحدي جديد ويزيد المنشئ كعضو، فطلب واحد.
  Future<Challenge> create({
    required SupabaseAccount account,
    required String displayName,
    Random? random,
  }) async {
    _requireEnabled();
    final rng = random ?? Random.secure();
    for (var attempt = 0; attempt < 5; attempt++) {
      final code = generateCode(rng);
      final res = await _httpFn(
        Uri.parse('$_baseUrl/rest/v1/rpc/create_challenge'),
        'POST',
        _headers(account),
        {'p_code': code, 'p_display_name': displayName},
        _timeout,
      );
      if (res.statusCode == 200 || res.statusCode == 201) {
        final challenge = _parseChallenge(res.body);
        if (challenge != null) {
          return challenge;
        }
        throw const SupabaseAuthException(
          'ما قدرناش نصاوبو التحدي. عاود جرب.',
          statusCode: 200,
        );
      }
      // 409 = الكود مستعمل، كنعاودو بكود آخر.
      if (res.statusCode != 409) {
        throw SupabaseAuthException(_messageFor(res), statusCode: res.statusCode);
      }
    }
    throw const SupabaseAuthException('ما لقيناش كود خاوي. عاود جرب.', statusCode: 409);
  }

  /// الانضمام بكود: الدالة كتلقى التحدي وكتزيدك عضو.
  Future<Challenge> joinByCode({
    required SupabaseAccount account,
    required String code,
    required String displayName,
  }) async {
    _requireEnabled();
    final clean = code.trim().toUpperCase();
    if (clean.length != 6) {
      throw const SupabaseAuthException('الكود خاصو يكون 6 حروف.', statusCode: 400);
    }
    final res = await _httpFn(
      Uri.parse('$_baseUrl/rest/v1/rpc/join_challenge'),
      'POST',
      _headers(account),
      {'p_code': clean, 'p_display_name': displayName},
      _timeout,
    );
    if (res.statusCode < 200 || res.statusCode >= 300) {
      throw SupabaseAuthException(_messageFor(res), statusCode: res.statusCode);
    }
    final challenge = _parseChallenge(res.body);
    if (challenge == null) {
      throw const SupabaseAuthException('ما لقيناش تحدي بهاد الكود.', statusCode: 404);
    }
    return challenge;
  }

  /// كيدفع دقائق المستخدم ديال الأسبوع (السيرفر كيحتفظ بالرقم الأعلى).
  Future<void> pushMinutes({
    required SupabaseAccount account,
    required String challengeId,
    required DateTime week,
    required int minutes,
  }) async {
    if (!isEnabled) {
      return;
    }
    final res = await _httpFn(
      Uri.parse('$_baseUrl/rest/v1/rpc/set_challenge_minutes'),
      'POST',
      _headers(account),
      {
        'p_challenge_id': challengeId,
        'p_week_start': weekStart(week).toIso8601String().substring(0, 10),
        'p_minutes': minutes < 0 ? 0 : minutes,
      },
      _timeout,
    );
    if (res.statusCode < 200 || res.statusCode >= 300) {
      throw SupabaseAuthException(_messageFor(res), statusCode: res.statusCode);
    }
  }

  /// لوحة الأسبوع: أعضاء التحدي بالدقائق ديالهم.
  Future<List<LeaderboardEntry>> leaderboard({
    required SupabaseAccount account,
    required String challengeId,
    required DateTime week,
  }) async {
    _requireEnabled();
    final day = weekStart(week).toIso8601String().substring(0, 10);
    final res = await _httpFn(
      Uri.parse(
        '$_baseUrl/rest/v1/challenge_minutes?challenge_id=eq.$challengeId'
        '&week_start=eq.$day&select=user_id,minutes',
      ),
      'GET',
      _headers(account),
      null,
      _timeout,
    );
    if (res.statusCode < 200 || res.statusCode >= 300) {
      throw SupabaseAuthException(_messageFor(res), statusCode: res.statusCode);
    }
    final decoded = jsonDecode(res.body);
    final minutes = <String, int>{};
    if (decoded is List) {
      for (final row in decoded) {
        if (row is Map<String, dynamic>) {
          minutes[(row['user_id'] ?? '').toString()] =
              (row['minutes'] as num?)?.toInt() ?? 0;
        }
      }
    }

    final membersRes = await _httpFn(
      Uri.parse('$_baseUrl/rest/v1/challenge_members?challenge_id=eq.$challengeId&select=user_id,display_name'),
      'GET',
      _headers(account),
      null,
      _timeout,
    );
    final names = <String, String>{};
    if (membersRes.statusCode >= 200 && membersRes.statusCode < 300) {
      final members = jsonDecode(membersRes.body);
      if (members is List) {
        for (final row in members) {
          if (row is Map<String, dynamic>) {
            names[(row['user_id'] ?? '').toString()] =
                (row['display_name'] ?? '').toString();
          }
        }
      }
    }

    final entries = <LeaderboardEntry>[
      for (final entry in minutes.entries)
        LeaderboardEntry(
          userId: entry.key,
          displayName: names[entry.key]?.isNotEmpty == true
              ? names[entry.key]!
              : 'متعلم',
          minutes: entry.value,
        ),
    ];
    return rank(entries);
  }

  /// كيقرا صف التحدي من رد RPC (PostgREST كيرجع جدول، يعني لائحة).
  static Challenge? _parseChallenge(String body) {
    try {
      final decoded = jsonDecode(body);
      Map<String, dynamic>? row;
      if (decoded is List && decoded.isNotEmpty && decoded.first is Map) {
        row = Map<String, dynamic>.from(decoded.first as Map);
      } else if (decoded is Map) {
        row = Map<String, dynamic>.from(decoded);
      }
      if (row == null) {
        return null;
      }
      final challenge = Challenge.fromJson(row);
      return challenge.id.isEmpty ? null : challenge;
    } catch (_) {
      return null;
    }
  }

  static String _messageFor(({int statusCode, String body}) res) {
    switch (res.statusCode) {
      case 409:
        return 'هاد الكود مستعمل. عاود جرب.';
      case 403:
        return 'ما عندكش الحق فهاد التحدي.';
      case 404:
        return 'ما لقيناش تحدي بهاد الكود.';
      default:
        return 'ما قدرناش نكملو العملية. تأكد من الإنترنت وعاود جرب.';
    }
  }

  void _requireEnabled() {
    if (!isEnabled) {
      throw const SupabaseAuthException('التحدي كيحتاج اتصال بحسابك.', statusCode: 503);
    }
  }

  static Future<({int statusCode, String body})> _defaultHttp(
    Uri uri,
    String method,
    Map<String, String> headers,
    Object? body,
    Duration timeout,
  ) async {
    final client = HttpClient()..connectionTimeout = timeout;
    try {
      final request = await client.openUrl(method, uri).timeout(timeout);
      headers.forEach(request.headers.set);
      if (body != null) {
        request.add(utf8.encode(jsonEncode(body)));
      }
      final response = await request.close().timeout(timeout);
      final text = await response.transform(utf8.decoder).join().timeout(timeout);
      return (statusCode: response.statusCode, body: text);
    } finally {
      client.close(force: true);
    }
  }
}
