import 'dart:io';
import 'dart:convert';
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

  /// كيصاوب تحدي جديد ويزيد المنشئ كعضو.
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
        Uri.parse('$_baseUrl/rest/v1/challenges'),
        'POST',
        _headers(account),
        {'code': code, 'created_by': account.userId},
        _timeout,
      );
      if (res.statusCode == 201 || res.statusCode == 200) {
        final decoded = jsonDecode(res.body);
        if (decoded is List && decoded.isNotEmpty && decoded.first is Map<String, dynamic>) {
          final challenge = Challenge.fromJson(decoded.first as Map<String, dynamic>);
          await join(account: account, challengeId: challenge.id, displayName: displayName);
          return challenge;
        }
      }
      if (res.statusCode != 409) {
        throw SupabaseAuthException('ما قدرناش نصاوبو التحدي. عاود جرب.', statusCode: res.statusCode);
      }
    }
    throw const SupabaseAuthException('ما لقيناش كود خاوي. عاود جرب.', statusCode: 409);
  }

  Future<void> join({
    required SupabaseAccount account,
    required String challengeId,
    required String displayName,
  }) async {
    await _httpFn(
      Uri.parse('$_baseUrl/rest/v1/challenge_members?on_conflict=challenge_id,user_id'),
      'POST',
      {..._headers(account), 'Prefer': 'resolution=merge-duplicates,return=minimal'},
      {
        'challenge_id': challengeId,
        'user_id': account.userId,
        'display_name': displayName,
      },
      _timeout,
    );
  }

  /// الانضمام بكود: كيلقى التحدي بالكود ومن بعد كيزيد العضو.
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
      Uri.parse('$_baseUrl/rest/v1/challenges?code=eq.$clean&select=id,code,created_by'),
      'GET',
      _headers(account),
      null,
      _timeout,
    );
    if (res.statusCode < 200 || res.statusCode >= 300) {
      throw SupabaseAuthException('ما قدرناش نقلبو على الكود.', statusCode: res.statusCode);
    }
    final decoded = jsonDecode(res.body);
    if (decoded is! List || decoded.isEmpty) {
      throw const SupabaseAuthException('ما لقيناش تحدي بهاد الكود.', statusCode: 404);
    }
    final challenge = Challenge.fromJson(decoded.first as Map<String, dynamic>);
    await join(account: account, challengeId: challenge.id, displayName: displayName);
    return challenge;
  }

  /// كيدفع دقائق المستخدم ديال الأسبوع (صف واحد لكل أسبوع).
  Future<void> pushMinutes({
    required SupabaseAccount account,
    required String challengeId,
    required DateTime week,
    required int minutes,
  }) async {
    await _httpFn(
      Uri.parse('$_baseUrl/rest/v1/challenge_minutes?on_conflict=challenge_id,user_id,week_start'),
      'POST',
      {..._headers(account), 'Prefer': 'resolution=merge-duplicates,return=minimal'},
      {
        'challenge_id': challengeId,
        'user_id': account.userId,
        'week_start': weekStart(week).toIso8601String().substring(0, 10),
        'minutes': minutes,
      },
      _timeout,
    );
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
      throw SupabaseAuthException('ما قدرناش نجيبو الترتيب.', statusCode: res.statusCode);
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
