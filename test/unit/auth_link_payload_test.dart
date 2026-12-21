import 'package:flutter_test/flutter_test.dart';

import 'package:befahm/core/models/auth_link_payload.dart';

/// قراءة رابط الإيميل (`befahm://auth-callback#...`) بلا Flutter ولا شبكة.
void main() {
  test('recovery link: tokens are read from the fragment', () {
    final payload = AuthLinkPayload.parse(
      'befahm://auth-callback#access_token=abc.def.ghi&expires_in=3600'
      '&refresh_token=r-1&token_type=bearer&type=recovery',
    );

    expect(payload, isNotNull);
    expect(payload!.isRecovery, isTrue);
    expect(payload.isSignup, isFalse);
    expect(payload.hasSession, isTrue);
    expect(payload.accessToken, 'abc.def.ghi');
    expect(payload.refreshToken, 'r-1');
    expect(payload.expiresIn, 3600);
    expect(payload.hasError, isFalse);
  });

  test('signup confirmation link is recognised', () {
    final payload = AuthLinkPayload.parse(
      'befahm://auth-callback#access_token=t&refresh_token=r&type=signup',
    );

    expect(payload, isNotNull);
    expect(payload!.isSignup, isTrue);
    expect(payload.isRecovery, isFalse);
  });

  test('expired link carries the error code', () {
    final payload = AuthLinkPayload.parse(
      'befahm://auth-callback#error=access_denied&error_code=otp_expired'
      '&error_description=Email+link+is+invalid+or+has+expired&sb=',
    );

    expect(payload, isNotNull);
    expect(payload!.hasError, isTrue);
    expect(payload.errorCode, 'otp_expired');
    expect(payload.errorDescription, 'Email link is invalid or has expired');
    expect(payload.type, isEmpty);
    expect(payload.hasSession, isFalse);
  });

  test('parameters in the query string are accepted too', () {
    final payload = AuthLinkPayload.parse(
      'befahm://auth-callback?access_token=q&type=recovery',
    );

    expect(payload, isNotNull);
    expect(payload!.isRecovery, isTrue);
    expect(payload.accessToken, 'q');
  });

  test('other schemes, empty and unrelated links are ignored', () {
    expect(
      AuthLinkPayload.parse('https://example.com/#access_token=x&type=recovery'),
      isNull,
    );
    expect(AuthLinkPayload.parse('befahm://auth-callback'), isNull);
    expect(AuthLinkPayload.parse(''), isNull);
    expect(AuthLinkPayload.parse(null), isNull);
  });
}
