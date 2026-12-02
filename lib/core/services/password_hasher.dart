import 'dart:convert';
import 'dart:math';
import 'package:crypto/crypto.dart';

/// تجزئة كلمات المرور بـ PBKDF2-HMAC-SHA256 مع salt عشوائي لكل مستخدم.
/// الصيغة المخزنة: pbkdf2_sha256$iterations$saltBase64$hashBase64
class PasswordHasher {
  PasswordHasher._();

  static const String _prefix = 'pbkdf2_sha256';
  static const int _iterations = 100000;
  static const int _saltLength = 16;
  static const int _keyLength = 32;

  /// هل القيمة المخزنة بالصيغة الحديثة؟
  static bool isModern(String stored) => stored.startsWith('$_prefix\$');

  static String hash(String password) {
    final random = Random.secure();
    final salt = List<int>.generate(_saltLength, (_) => random.nextInt(256));
    final key = _pbkdf2(utf8.encode(password), salt, _iterations, _keyLength);
    return '$_prefix\$$_iterations\$${base64.encode(salt)}\$${base64.encode(key)}';
  }

  /// يتحقق من كلمة المرور مقابل قيمة بالصيغة الحديثة فقط.
  static bool verify(String password, String stored) {
    final parts = stored.split('\$');
    if (parts.length != 4 || parts[0] != _prefix) return false;
    final iterations = int.tryParse(parts[1]);
    if (iterations == null || iterations <= 0) return false;
    try {
      final salt = base64.decode(parts[2]);
      final expected = base64.decode(parts[3]);
      final actual =
          _pbkdf2(utf8.encode(password), salt, iterations, expected.length);
      return _constantTimeEquals(actual, expected);
    } on FormatException {
      return false;
    }
  }

  static bool _constantTimeEquals(List<int> a, List<int> b) {
    if (a.length != b.length) return false;
    var diff = 0;
    for (var i = 0; i < a.length; i++) {
      diff |= a[i] ^ b[i];
    }
    return diff == 0;
  }

  static List<int> _pbkdf2(
    List<int> password,
    List<int> salt,
    int iterations,
    int length,
  ) {
    final hmac = Hmac(sha256, password);
    final blocks = (length / 32).ceil();
    final output = <int>[];
    for (var block = 1; block <= blocks; block++) {
      var u = hmac
          .convert([...salt, (block >> 24) & 0xff, (block >> 16) & 0xff, (block >> 8) & 0xff, block & 0xff])
          .bytes;
      final t = List<int>.from(u);
      for (var i = 1; i < iterations; i++) {
        u = hmac.convert(u).bytes;
        for (var j = 0; j < t.length; j++) {
          t[j] ^= u[j];
        }
      }
      output.addAll(t);
    }
    return output.sublist(0, length);
  }
}
