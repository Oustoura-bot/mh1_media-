import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

/// كلمة صعيبة عند المستخدم: كتزاد ملي يغلط فيها، وكتخرج ملي يجيبها صحيحة
/// 3 مرات متتالية.
class WeakWord {
  const WeakWord({
    required this.en,
    required this.ar,
    required this.wrongCount,
    required this.correctStreak,
  });

  final String en;
  final String ar;
  final int wrongCount;
  final int correctStreak;

  WeakWord copyWith({int? wrongCount, int? correctStreak}) => WeakWord(
        en: en,
        ar: ar,
        wrongCount: wrongCount ?? this.wrongCount,
        correctStreak: correctStreak ?? this.correctStreak,
      );

  Map<String, dynamic> toJson() => {
        'en': en,
        'ar': ar,
        'wrong': wrongCount,
        'streak': correctStreak,
      };

  static WeakWord fromJson(Map<String, dynamic> json) => WeakWord(
        en: (json['en'] ?? '').toString(),
        ar: (json['ar'] ?? '').toString(),
        wrongCount: (json['wrong'] as num?)?.toInt() ?? 0,
        correctStreak: (json['streak'] as num?)?.toInt() ?? 0,
      );
}

/// القاموس الشخصي: الكلمات اللي غلط فيها المستخدم. محلي 100% (SharedPreferences).
class PersonalDictionaryRepository {
  static const String _key = 'weak_words_v1';

  /// شحال من مرة صحيحة متتالية باش الكلمة تخرج من القائمة.
  static const int clearStreak = 3;

  Future<Map<String, WeakWord>> load() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_key);
    if (raw == null || raw.isEmpty) {
      return <String, WeakWord>{};
    }
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! List) {
        return <String, WeakWord>{};
      }
      final out = <String, WeakWord>{};
      for (final item in decoded) {
        if (item is Map<String, dynamic>) {
          final word = WeakWord.fromJson(item);
          if (word.en.trim().isNotEmpty) {
            out[word.en.trim().toLowerCase()] = word;
          }
        }
      }
      return out;
    } catch (_) {
      return <String, WeakWord>{};
    }
  }

  Future<void> _save(Map<String, WeakWord> words) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _key,
      jsonEncode(words.values.map((w) => w.toJson()).toList()),
    );
  }

  /// كتزاد الكلمة للقائمة (ولا كتزاد غلطة عليها إلا كانت).
  Future<void> recordWrong({required String en, String ar = ''}) async {
    final key = en.trim().toLowerCase();
    if (key.isEmpty) return;
    final words = await load();
    final existing = words[key];
    words[key] = WeakWord(
      en: en.trim(),
      ar: (ar.trim().isEmpty ? (existing?.ar ?? '') : ar.trim()),
      wrongCount: (existing?.wrongCount ?? 0) + 1,
      correctStreak: 0,
    );
    await _save(words);
  }

  /// جواب صحيح: كتزاد السلسلة، وملي توصل 3 الكلمة كتخرج من القائمة.
  Future<void> recordCorrect(String en) async {
    final key = en.trim().toLowerCase();
    if (key.isEmpty) return;
    final words = await load();
    final existing = words[key];
    if (existing == null) return;
    final next = existing.correctStreak + 1;
    if (next >= clearStreak) {
      words.remove(key);
    } else {
      words[key] = existing.copyWith(correctStreak: next);
    }
    await _save(words);
  }

  Future<List<WeakWord>> weakWords() async {
    final words = await load();
    final list = words.values.toList()
      ..sort((a, b) {
        final byWrong = b.wrongCount.compareTo(a.wrongCount);
        return byWrong != 0 ? byWrong : a.en.compareTo(b.en);
      });
    return list;
  }

  Future<void> clear() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_key);
  }
}
