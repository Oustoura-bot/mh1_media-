import 'dart:async';
import 'dart:convert';
import 'dart:io';

import '../config/app_config.dart';

/// حساب المستخدم فـSupabase (إيميل + باسورد).
class SupabaseAccount {
  const SupabaseAccount({
    required this.userId,
    required this.email,
    required this.accessToken,
    this.refreshToken = '',
  });

  final String userId;
  final String email;
  final String accessToken;
  final String refreshToken;

  bool get isSignedIn => accessToken.isNotEmpty;
}

/// استثناء واضح لأخطاء الحساب السحابي.
class SupabaseAuthException implements Exception {
  const SupabaseAuthException(this.messageAr, {this.statusCode});

  final String messageAr;
  final int? statusCode;

  @override
  String toString() => 'SupabaseAuthException($statusCode): $messageAr';
}

typedef SupabaseHttpFn = Future<({int statusCode, String body})> Function(
  Uri uri,
  String method,
  Map<String, String> headers,
  Object? body,
  Duration timeout,
);

/// عميل صغير لـSupabase Auth وPostgREST بلا أي حزمة إضافية.
///
/// كنستعملو غير الـanon key، والـRLS هو اللي كيحمي البيانات. إلا ما كانش
/// الرابط والمفتاح مضبوطين، كل شي كيبقى محلي (isEnabled = false).
class SupabaseAuthClient {
  SupabaseAuthClient({
    String? baseUrl,
    String? anonKey,
    SupabaseHttpFn? httpFn,
    Duration? timeout,
  })  : _baseUrl = (baseUrl ?? AppConfig.supabaseUrl).trim(),
        _anonKey = (anonKey ?? AppConfig.supabaseAnonKey).trim(),
        _httpFn = httpFn ?? _defaultHttp,
        _timeout = timeout ?? AppConfig.networkTimeout;

  final String _baseUrl;
  final String _anonKey;
  final SupabaseHttpFn _httpFn;
  final Duration _timeout;

  static final SupabaseAuthClient instance = SupabaseAuthClient();

  bool get isEnabled =>
      AppConfig.isValidSecureEndpoint(_baseUrl) && _anonKey.isNotEmpty;

  Map<String, String> get _headers => {
        'apikey': _anonKey,
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      };

  /// تسجيل حساب جديد. الاسم كيتحفظ فالميتاداتا، وtrigger كيصاوب صف profiles.
  Future<SupabaseAccount> signUp({
    required String email,
    required String password,
    required String displayName,
  }) async {
    _requireEnabled();
    final res = await _httpFn(
      Uri.parse('$_baseUrl/auth/v1/signup'),
      'POST',
      _headers,
      {
        'email': email.trim(),
        'password': password,
        'data': {'display_name': displayName.trim()},
      },
      _timeout,
    );
    return _parseAccount(res, fallbackEmail: email);
  }

  /// تسجيل الدخول. كيرجع الحساب مع رمز الوصول.
  Future<SupabaseAccount> signIn({
    required String email,
    required String password,
  }) async {
    _requireEnabled();
    final res = await _httpFn(
      Uri.parse('$_baseUrl/auth/v1/token?grant_type=password'),
      'POST',
      _headers,
      {'email': email.trim(), 'password': password},
      _timeout,
    );
    return _parseAccount(res, fallbackEmail: email);
  }

  /// حساب الجهاز بلا تسجيل: anonymous sign-in (جسم خاوي بلا إيميل ولا باسورد).
  /// كيرجع حساب بتوكن، وكيتخزن فـSupabaseAccountStore بحال أي حساب آخر.
  Future<SupabaseAccount> signInAnonymously({String displayName = ''}) async {
    _requireEnabled();
    final name = displayName.trim();
    final res = await _httpFn(
      Uri.parse('$_baseUrl/auth/v1/signup'),
      'POST',
      _headers,
      name.isEmpty
          ? <String, dynamic>{}
          : <String, dynamic>{
              'data': <String, dynamic>{'display_name': name},
            },
      _timeout,
    );
    return _parseAccount(res, fallbackEmail: '');
  }

  /// تجديد الجلسة بتوكن التجديد (توكن الوصول كيسالي بعد ساعة).
  Future<SupabaseAccount> refresh(SupabaseAccount account) async {
    _requireEnabled();
    if (account.refreshToken.isEmpty) {
      throw const SupabaseAuthException('الجلسة سالات. عاود دخل.', statusCode: 401);
    }
    final res = await _httpFn(
      Uri.parse('$_baseUrl/auth/v1/token?grant_type=refresh_token'),
      'POST',
      _headers,
      {'refresh_token': account.refreshToken},
      _timeout,
    );
    return _parseAccount(res, fallbackEmail: account.email);
  }

  /// إغلاق الجلسة فالسيرفر.
  Future<void> signOut(SupabaseAccount account) async {
    if (!isEnabled || account.accessToken.isEmpty) {
      return;
    }
    await _httpFn(
      Uri.parse('$_baseUrl/auth/v1/logout'),
      'POST',
      {..._headers, 'Authorization': 'Bearer ${account.accessToken}'},
      null,
      _timeout,
    );
  }

  /// رفع سجلات التزامن (progress / leitner / placement / settings).
  /// المفتاح (user_id, id) فالسيرفر كيمنع التكرار ملي كتعاود نفس السجل.
  Future<void> upsertRecords({
    required SupabaseAccount account,
    required List<Map<String, dynamic>> records,
  }) async {
    if (records.isEmpty) {
      return;
    }
    _requireEnabled();
    final res = await _httpFn(
      Uri.parse('$_baseUrl/rest/v1/sync_records?on_conflict=user_id,id'),
      'POST',
      {
        ..._headers,
        'Authorization': 'Bearer ${account.accessToken}',
        'Prefer': 'resolution=merge-duplicates,return=minimal',
      },
      records,
      _timeout,
    );
    if (res.statusCode < 200 || res.statusCode >= 300) {
      throw SupabaseAuthException(
        'تعذر رفع التقدم للسيرفر (رمز ${res.statusCode}).',
        statusCode: res.statusCode,
      );
    }
  }

  /// جلب سجلات المستخدم من السيرفر باش نعاودو نبنيو التقدم بعد المسح.
  Future<List<Map<String, dynamic>>> fetchRecords({
    required SupabaseAccount account,
  }) async {
    _requireEnabled();
    final res = await _httpFn(
      Uri.parse('$_baseUrl/rest/v1/sync_records?select=*'),
      'GET',
      {..._headers, 'Authorization': 'Bearer ${account.accessToken}'},
      null,
      _timeout,
    );
    if (res.statusCode < 200 || res.statusCode >= 300) {
      throw SupabaseAuthException(
        'تعذر جلب التقدم من السيرفر (رمز ${res.statusCode}).',
        statusCode: res.statusCode,
      );
    }
    final decoded = jsonDecode(res.body);
    if (decoded is! List) {
      throw const SupabaseAuthException('صيغة رد السيرفر غير صالحة.');
    }
    return decoded.whereType<Map<String, dynamic>>().toList();
  }

  /// كيجيب الاسم المسجل فالحساب (profiles.display_name).
  /// كيرجع نص خاوي إلا ما كانش الصف ولا الاسم.
  Future<String> fetchDisplayName({required SupabaseAccount account}) async {
    _requireEnabled();
    final res = await _httpFn(
      Uri.parse(
        '$_baseUrl/rest/v1/profiles?select=display_name&id=eq.${account.userId}',
      ),
      'GET',
      {..._headers, 'Authorization': 'Bearer ${account.accessToken}'},
      null,
      _timeout,
    );
    if (res.statusCode < 200 || res.statusCode >= 300) {
      return '';
    }
    final decoded = jsonDecode(res.body);
    if (decoded is! List || decoded.isEmpty) {
      return '';
    }
    final first = decoded.first;
    if (first is! Map) {
      return '';
    }
    return (first['display_name'] ?? '').toString().trim();
  }

  SupabaseAccount _parseAccount(
    ({int statusCode, String body}) res, {
    required String fallbackEmail,
  }) {
    if (res.statusCode == 400) {
      throw const SupabaseAuthException(
        'المعلومات ماشي مقبولة: تأكد من الإيميل والباسورد.',
        statusCode: 400,
      );
    }
    if (res.statusCode == 401) {
      throw const SupabaseAuthException(
        'الإيميل ولا الباسورد غالط.',
        statusCode: 401,
      );
    }
    if (res.statusCode < 200 || res.statusCode >= 300) {
      throw SupabaseAuthException(
        'تعذر إنشاء الحساب (رمز ${res.statusCode}).',
        statusCode: res.statusCode,
      );
    }

    final decoded = jsonDecode(res.body);
    if (decoded is! Map<String, dynamic>) {
      throw const SupabaseAuthException('صيغة رد السيرفر غير صالحة.');
    }
    final user = decoded['user'] as Map<String, dynamic>? ?? decoded;
    final userId = (user['id'] ?? '').toString();
    if (userId.isEmpty) {
      throw const SupabaseAuthException('السيرفر ما رجعش معرّف الحساب.');
    }
    return SupabaseAccount(
      userId: userId,
      email: (user['email'] ?? fallbackEmail).toString(),
      accessToken: (decoded['access_token'] ?? '').toString(),
      refreshToken: (decoded['refresh_token'] ?? '').toString(),
    );
  }

  void _requireEnabled() {
    if (!isEnabled) {
      throw const SupabaseAuthException(
        'الحساب السحابي غير مضبوط فهاد النسخة.',
      );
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
