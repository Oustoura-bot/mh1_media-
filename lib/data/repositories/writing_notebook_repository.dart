import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

/// فقرة محفوظة فالدفتر.
class WritingNotebookEntry {
  final String id;
  final String taskId;
  final String level;

  /// نوع الفقرة (argumentative، descriptive…) إلا كان التمرين عندو نوع.
  final String type;

  /// النص اللي كتبو المتعلم (بحال ما كتبو).
  final String text;
  final int wordCount;
  final int sentenceCount;

  /// نتيجة التصحيح من 0 حتى 1.
  final double score;
  final DateTime createdAt;

  const WritingNotebookEntry({
    required this.id,
    required this.taskId,
    required this.level,
    this.type = '',
    required this.text,
    required this.wordCount,
    required this.sentenceCount,
    required this.score,
    required this.createdAt,
  });

  int get percent => (score * 100).round();

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'taskId': taskId,
      'level': level,
      'type': type,
      'text': text,
      'wordCount': wordCount,
      'sentenceCount': sentenceCount,
      'score': score,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  /// قراءة متسامحة: أي صف خايب كيتخطى بلا ما يطيح الدفتر كامل.
  static WritingNotebookEntry? fromMap(Map<String, dynamic> map) {
    final id = (map['id'] as String?)?.trim() ?? '';
    final text = (map['text'] as String?) ?? '';
    if (id.isEmpty || text.trim().isEmpty) return null;
    final rawScore = map['score'];
    return WritingNotebookEntry(
      id: id,
      taskId: (map['taskId'] as String?) ?? '',
      level: (map['level'] as String?) ?? '',
      type: (map['type'] as String?) ?? '',
      text: text,
      wordCount: (map['wordCount'] as num?)?.toInt() ?? 0,
      sentenceCount: (map['sentenceCount'] as num?)?.toInt() ?? 0,
      score: rawScore is num ? rawScore.toDouble().clamp(0.0, 1.0) : 0.0,
      createdAt: DateTime.tryParse((map['createdAt'] as String?) ?? '') ??
          DateTime.now(),
    );
  }
}

/// دفتر الفقرات: كل فقرة كيتكتبها المتعلم كتتسجل محلياً (SharedPreferences).
///
/// بلا إنترنت وبلا خادم: الدفتر كيبقى فالهاتف، وكل حساب عندو دفترو (المفتاح
/// فيه الـuserId). الجديد كيتزاد فالبداية باش يبان الأول.
class WritingNotebookRepository {
  static const String storagePrefix = 'ej60_writing_notebook_';

  /// سقف الدفتر: كنحافظو على آخر 120 فقرة باش ما يكبرش التخزين بلا فايدة.
  static const int maxEntries = 120;

  String _key(String userId) => '$storagePrefix${userId.trim()}';

  Future<List<WritingNotebookEntry>> entries(String userId) async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getStringList(_key(userId)) ?? const <String>[];
    final result = <WritingNotebookEntry>[];
    for (final row in raw) {
      if (row.trim().isEmpty) continue;
      try {
        final map = jsonDecode(row);
        if (map is! Map<String, dynamic>) continue;
        final entry = WritingNotebookEntry.fromMap(map);
        if (entry != null) result.add(entry);
      } catch (_) {
        // صف خايب: كيتخطى، الدفتر كيبقى مقروء.
      }
    }
    return result;
  }

  Future<List<WritingNotebookEntry>> add({
    required String userId,
    required WritingNotebookEntry entry,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    final current = await entries(userId);
    final updated = <WritingNotebookEntry>[entry, ...current];
    final capped = updated.length > maxEntries
        ? updated.sublist(0, maxEntries)
        : updated;
    await prefs.setStringList(
      _key(userId),
      capped.map((item) => jsonEncode(item.toMap())).toList(),
    );
    return capped;
  }

  Future<void> clear(String userId) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_key(userId));
  }
}
