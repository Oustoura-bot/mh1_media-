import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import 'supabase_auth_client.dart';

/// كيحفظ جلسة الحساب السحابي فالجهاز باش ما نطلبوش الباسورد كل مرة.
///
/// الرموز كتبقى فـSharedPreferences ديال التطبيق.
class SupabaseAccountStore {
  static const String _key = 'ej60_supabase_account';

  static Future<void> save(SupabaseAccount account) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _key,
      jsonEncode({
        'userId': account.userId,
        'email': account.email,
        'accessToken': account.accessToken,
        'refreshToken': account.refreshToken,
      }),
    );
  }

  static Future<SupabaseAccount?> load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_key);
      if (raw == null || raw.isEmpty) {
        return null;
      }
      final map = jsonDecode(raw);
      if (map is! Map<String, dynamic>) {
        return null;
      }
      final userId = (map['userId'] ?? '').toString();
      if (userId.isEmpty) {
        return null;
      }
      return SupabaseAccount(
        userId: userId,
        email: (map['email'] ?? '').toString(),
        accessToken: (map['accessToken'] ?? '').toString(),
        refreshToken: (map['refreshToken'] ?? '').toString(),
      );
    } catch (_) {
      return null;
    }
  }

  static Future<void> clear() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_key);
  }
}
