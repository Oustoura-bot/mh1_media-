/// نتيجة قراءة رابط التحقق اللي كيرجع من Supabase: `befahm://auth-callback#...`
///
/// Supabase كيرجع الرموز فـfragment (`#access_token=...`) ماشي فـquery،
/// وهاد الصنف هو اللي كيفكّها بلا ما يحتاج Flutter ولا شبكة، باش يتستّى بوحدو.
class AuthLinkPayload {
  const AuthLinkPayload({
    this.type = '',
    this.accessToken = '',
    this.refreshToken = '',
    this.expiresIn = 0,
    this.errorCode = '',
    this.errorDescription = '',
  });

  /// `signup` ملي كيتأكد الحساب، `recovery` ملي كيطلب المستخدم كلمة مرور جديدة.
  final String type;
  final String accessToken;
  final String refreshToken;
  final int expiresIn;

  /// كيتعمر غير ملي الرابط طايح (مثلاً `otp_expired`).
  final String errorCode;
  final String errorDescription;

  bool get isRecovery => type == 'recovery';
  bool get isSignup => type == 'signup';
  bool get hasError => errorCode.isNotEmpty;
  bool get hasSession => accessToken.isNotEmpty;

  /// كيقرا الرابط. كيرجع `null` إلا ما كانش رابط ديال التطبيق أصلاً.
  static AuthLinkPayload? parse(String? raw) {
    final trimmed = (raw ?? '').trim();
    if (trimmed.isEmpty) return null;

    final uri = Uri.tryParse(trimmed);
    if (uri == null) return null;
    if (uri.scheme.toLowerCase() != 'befahm') return null;

    var params = _decode(uri.fragment);
    if (params.isEmpty) {
      params = _decode(uri.query);
    }
    if (params.isEmpty) return null;

    final type = (params['type'] ?? '').trim();
    final errorCode = (params['error_code'] ?? params['error'] ?? '').trim();
    if (type.isEmpty && errorCode.isEmpty) return null;

    return AuthLinkPayload(
      type: type,
      accessToken: (params['access_token'] ?? '').trim(),
      refreshToken: (params['refresh_token'] ?? '').trim(),
      expiresIn: int.tryParse((params['expires_in'] ?? '').trim()) ?? 0,
      errorCode: errorCode,
      errorDescription: (params['error_description'] ?? '').trim(),
    );
  }

  static Map<String, String> _decode(String raw) {
    if (raw.isEmpty) return const {};
    try {
      return Uri.splitQueryString(raw);
    } catch (_) {
      return const {};
    }
  }
}
