import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'supabase_auth_client.dart';

/// كيحفظ جلسة الحساب السحابي فالجهاز باش ما نطلبوش الباسورد كل مرة.
///
/// الرموز كتمشي فـflutter_secure_storage (Android Keystore). إلا فشل
/// (جهاز قديم ولا Keystore مخرب) كنرجعو لـSharedPreferences باش التطبيق
/// ما يتحلش بالكامل — الحساب كيبقى خدام، غير الحماية كتنقص.
class SupabaseAccountStore {
  static const String _key = 'ej60_supabase_account';
  static const String _recoveryKey = 'ej60_supabase_recovery';

  static const FlutterSecureStorage _secure = FlutterSecureStorage();

  static Future<void> save(SupabaseAccount account) => _write(_key, account);

  static Future<SupabaseAccount?> load() => _read(_key);

  static Future<void> clear() => _delete(_key);

  /// جلسة إعادة الباسورد اللي جات من الرابط (بلا بريد ولا معرّف).
  static Future<void> saveRecovery(SupabaseAccount account) =>
      _write(_recoveryKey, account);

  static Future<SupabaseAccount?> loadRecovery() => _read(_recoveryKey);

  static Future<void> clearRecovery() => _delete(_recoveryKey);

  static Future<void> _write(String key, SupabaseAccount account) async {
    final payload = jsonEncode(account.toJson());
    try {
      await _secure.write(key: key, value: payload);
      return;
    } catch (_) {
      // بلا Keystore: كنكملو فالتخزين العادي.
    }
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(key, payload);
  }

  static Future<SupabaseAccount?> _read(String key) async {
    String? raw;
    try {
      raw = await _secure.read(key: key);
    } catch (_) {
      raw = null;
    }

    if (raw == null || raw.isEmpty) {
      // ترحيل من النسخ القديمة اللي كانت كتخزن فـSharedPreferences.
      final prefs = await SharedPreferences.getInstance();
      raw = prefs.getString(key);
      if (raw == null || raw.isEmpty) return null;
      try {
        await _secure.write(key: key, value: raw);
        await prefs.remove(key);
      } catch (_) {
        // ما قدرناش ننقلوه: كنخليوه فين ما كان.
      }
    }

    try {
      final map = jsonDecode(raw);
      if (map is! Map<String, dynamic>) return null;
      final account = SupabaseAccount.fromJson(map);
      if (account.userId.isEmpty && account.accessToken.isEmpty) return null;
      return account;
    } catch (_) {
      return null;
    }
  }

  static Future<void> _delete(String key) async {
    try {
      await _secure.delete(key: key);
    } catch (_) {
      // ما كاين ما نديرو.
    }
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(key);
  }
}
