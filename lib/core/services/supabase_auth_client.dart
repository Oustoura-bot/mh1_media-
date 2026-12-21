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
    this.needsEmailConfirmation = false,
  });

  final String userId;
  final String email;
  final String accessToken;
  final String refreshToken;

  /// true ملي كيتسجل حساب جديد و«تأكيد الإيميل» مفعّل: السيرفر كيرجع المستخدم
  /// بلا جلسة حتى يتأكد الإيميل.
  final bool needsEmailConfirmation;

  bool get isSignedIn => accessToken.isNotEmpty;

  Map<String, dynamic> toJson() => {
        'userId': userId,
        'email': email,
        'accessToken': accessToken,
        'refreshToken': refreshToken,
        'needsEmailConfirmation': needsEmailConfirmation,
      };

  factory SupabaseAccount.fromJson(Map<String, dynamic> map) => SupabaseAccount(
        userId: (map['userId'] ?? '').toString(),
        email: (map['email'] ?? '').toString(),
        accessToken: (map['accessToken'] ?? '').toString(),
        refreshToken: (map['refreshToken'] ?? '').toString(),
        needsEmailConfirmation: map['needsEmailConfirmation'] == true,
      );
}

/// استثناء واضح لأخطاء الحساب السحابي، بالعربية.
class SupabaseAuthException implements Exception {
  const SupabaseAuthException(this.messageAr, {this.statusCode, this.code});

  final String messageAr;
  final int? statusCode;

  /// رمز الخطأ من Supabase، مثل `email_not_confirmed` ولا `over_email_send_rate_limit`.
  final String? code;

  @override
  String toString() => 'SupabaseAuthException($statusCode/$code): $messageAr';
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
/// كنستعملو غير الـpublishable key (الـanon)، والـRLS هو اللي كيحمي البيانات.
/// إلا ما كانش الرابط والمفتاح مضبوطين، كل شي كيبقى محلي (isEnabled = false).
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
  ///
  /// مع «تأكيد الإيميل» مفعّل، السيرفر كيرجع المستخدم بلا access_token:
  /// الحساب كيتصاوب ولكن ما كيدخلش حتى يتأكد الإيميل.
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
    final account = _parseAccount(res, fallbackEmail: email);
    if (!account.isSignedIn) {
      throw const SupabaseAuthException(
        'خاصك تأكد الإيميل ديالك الأول، ومن بعد سجل الدخول.',
        statusCode: 400,
        code: 'email_not_confirmed',
      );
    }
    return account;
  }

  /// تجديد الجلسة بالـrefresh token (الرمز ديال الوصول كيعيش ساعة وحدة).
  Future<SupabaseAccount> refreshSession(String refreshToken) async {
    _requireEnabled();
    if (refreshToken.trim().isEmpty) {
      throw const SupabaseAuthException(
        'الجلسة سالات، سجل الدخول من جديد.',
        statusCode: 401,
        code: 'refresh_missing',
      );
    }
    final res = await _httpFn(
      Uri.parse('$_baseUrl/auth/v1/token?grant_type=refresh_token'),
      'POST',
      _headers,
      {'refresh_token': refreshToken.trim()},
      _timeout,
    );
    final account = _parseAccount(res, fallbackEmail: '');
    if (!account.isSignedIn) {
      throw const SupabaseAuthException(
        'الجلسة سالات، سجل الدخول من جديد.',
        statusCode: 401,
        code: 'refresh_failed',
      );
    }
    return account;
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

  /// طلب إيميل إعادة تعيين كلمة المرور.
  ///
  /// السيرفر كيرجع 200 حتى إلا ما كانش الحساب (ما كنكشفوش واش الإيميل مسجل)،
  /// ولكن كيرجع 429 إلا تجاوزنا الحد: إيميلين فالساعة للمشروع كامل،
  /// ودقيقة وحدة بين جوج طلبات لنفس الإيميل.
  Future<void> recover({required String email}) async {
    _requireEnabled();
    final res = await _httpFn(
      Uri.parse('$_baseUrl/auth/v1/recover'),
      'POST',
      _headers,
      {'email': email.trim()},
      _timeout,
    );
    if (res.statusCode < 200 || res.statusCode >= 300) {
      throw _error(res.statusCode, res.body);
    }
  }

  /// إعادة إرسال إيميل تأكيد الحساب.
  Future<void> resendConfirmation({required String email}) async {
    _requireEnabled();
    final res = await _httpFn(
      Uri.parse('$_baseUrl/auth/v1/resend'),
      'POST',
      _headers,
      {'type': 'signup', 'email': email.trim()},
      _timeout,
    );
    if (res.statusCode < 200 || res.statusCode >= 300) {
      throw _error(res.statusCode, res.body);
    }
  }

  /// تغيير كلمة المرور بالجلسة اللي جات من رابط الإيميل.
  Future<void> updatePassword({
    required SupabaseAccount account,
    required String newPassword,
  }) async {
    _requireEnabled();
    if (account.accessToken.isEmpty) {
      throw const SupabaseAuthException(
        'الرابط ماشي صالح، عاود طلب إعادة تعيين كلمة المرور.',
        statusCode: 401,
        code: 'missing_session',
      );
    }
    final res = await _httpFn(
      Uri.parse('$_baseUrl/auth/v1/user'),
      'PUT',
      {..._headers, 'Authorization': 'Bearer ${account.accessToken}'},
      {'password': newPassword},
      _timeout,
    );
    if (res.statusCode < 200 || res.statusCode >= 300) {
      throw _error(res.statusCode, res.body);
    }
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

  /// كيجيب بريد الحساب من الجلسة (مثلاً جلسة إعادة الباسورد اللي جات من الرابط).
  Future<String> fetchUserEmail({required SupabaseAccount account}) async {
    _requireEnabled();
    if (account.accessToken.isEmpty) return '';
    final res = await _httpFn(
      Uri.parse('$_baseUrl/auth/v1/user'),
      'GET',
      {..._headers, 'Authorization': 'Bearer ${account.accessToken}'},
      null,
      _timeout,
    );
    if (res.statusCode < 200 || res.statusCode >= 300) return '';
    try {
      final decoded = jsonDecode(res.body);
      if (decoded is Map) {
        return (decoded['email'] ?? '').toString().trim();
      }
    } catch (_) {
      // ما كاين ما نديرو.
    }
    return '';
  }

  /// كيجيب الاسم المسجل فالحساب (profiles.display_name).
  /// كيرجع نص خاوي إلا ما كانش الصف ولا الاسم.
  Future<String> fetchDisplayName({required SupabaseAccount account}) async {
    _requireEnabled();
    if (account.userId.isEmpty) return '';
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
    if (res.statusCode < 200 || res.statusCode >= 300) {
      throw _error(res.statusCode, res.body);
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
    final accessToken = (decoded['access_token'] ?? '').toString();
    return SupabaseAccount(
      userId: userId,
      email: (user['email'] ?? fallbackEmail).toString(),
      accessToken: accessToken,
      refreshToken: (decoded['refresh_token'] ?? '').toString(),
      needsEmailConfirmation: accessToken.isEmpty,
    );
  }

  /// كيترجم خطأ Supabase لعبارة عربية واضحة.
  SupabaseAuthException _error(int status, String body) {
    var code = '';
    var message = '';
    try {
      final decoded = jsonDecode(body);
      if (decoded is Map) {
        code = (decoded['error_code'] ?? '').toString().trim();
        message = (decoded['msg'] ??
                decoded['error_description'] ??
                decoded['message'] ??
                '')
            .toString();
      }
    } catch (_) {
      // ماشي JSON: كنعتمدو على رمز HTTP.
    }

    if (status == 429) {
      if (message.toLowerCase().contains('after')) {
        return SupabaseAuthException(
          'تسنى شي دقيقة وعاود المحاولة.',
          statusCode: status,
          code: code.isEmpty ? 'over_request_rate_limit' : code,
        );
      }
      return SupabaseAuthException(
        'ما قدرناش نصيفطو الإيميل دابا: الحد هو إيميلين فالساعة. عاود من بعد شي ساعة.',
        statusCode: status,
        code: code.isEmpty ? 'over_email_send_rate_limit' : code,
      );
    }

    switch (code) {
      case 'email_not_confirmed':
        return SupabaseAuthException(
          'خاصك تأكد الإيميل ديالك الأول، ومن بعد سجل الدخول.',
          statusCode: status,
          code: code,
        );
      case 'email_address_invalid':
      case 'email_address_not_authorized':
        return SupabaseAuthException(
          'الإيميل ماشي صحيح.',
          statusCode: status,
          code: code,
        );
      case 'weak_password':
        return SupabaseAuthException(
          'كلمة المرور ضعيفة، استعمل 6 حروف على الأقل.',
          statusCode: status,
          code: code,
        );
      case 'invalid_credentials':
      case 'invalid_grant':
        return SupabaseAuthException(
          'الإيميل ولا الباسورد غالط.',
          statusCode: status,
          code: code,
        );
      case 'user_not_found':
        return SupabaseAuthException(
          'ما لقيناش حساب بهاد الإيميل.',
          statusCode: status,
          code: code,
        );
      case 'user_already_exists':
      case 'email_exists':
        return SupabaseAuthException(
          'هاد الإيميل مسجل من قبل، سجل الدخول.',
          statusCode: status,
          code: code,
        );
      case 'same_password':
        return SupabaseAuthException(
          'كلمة المرور الجديدة بحال القديمة، بدلها.',
          statusCode: status,
          code: code,
        );
    }

    if (status == 401) {
      return SupabaseAuthException(
        'الإيميل ولا الباسورد غالط.',
        statusCode: status,
        code: code.isEmpty ? null : code,
      );
    }
    if (status >= 500) {
      return SupabaseAuthException(
        'السيرفر ما جاوبش مزيان، عاود من بعد شوية.',
        statusCode: status,
        code: code.isEmpty ? null : code,
      );
    }
    return SupabaseAuthException(
      'المعلومات ماشي مقبولة: تأكد من الإيميل والباسورد.',
      statusCode: status,
      code: code.isEmpty ? null : code,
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
