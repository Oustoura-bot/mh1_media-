import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

/// تحدي محفوظ فالجهاز: الكود والمعرّف، باش الشاشة تلقاه من بعد بلا ما تعاود.
class CachedChallenge {
  const CachedChallenge({
    required this.id,
    required this.code,
    required this.joinedAt,
  });

  final String id;
  final String code;
  final DateTime joinedAt;

  Map<String, dynamic> toJson() => {
        'id': id,
        'code': code,
        'joinedAt': joinedAt.toIso8601String(),
      };

  static CachedChallenge? fromJson(Map<String, dynamic> map) {
    final id = (map['id'] ?? '').toString();
    final code = (map['code'] ?? '').toString();
    if (id.isEmpty || code.isEmpty) {
      return null;
    }
    return CachedChallenge(
      id: id,
      code: code,
      joinedAt: DateTime.tryParse((map['joinedAt'] ?? '').toString()) ?? DateTime.now(),
    );
  }
}

/// تخزين التحدي الحالي فـSharedPreferences (بلا أي حزمة زايدة).
class ChallengeCache {
  static const String _key = 'befahm_challenge_active';

  Future<CachedChallenge?> load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_key);
      if (raw == null || raw.isEmpty) {
        return null;
      }
      final decoded = jsonDecode(raw);
      if (decoded is! Map<String, dynamic>) {
        return null;
      }
      return CachedChallenge.fromJson(decoded);
    } catch (_) {
      return null;
    }
  }

  Future<void> save(CachedChallenge challenge) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_key, jsonEncode(challenge.toJson()));
  }

  Future<void> clear() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_key);
  }
}
