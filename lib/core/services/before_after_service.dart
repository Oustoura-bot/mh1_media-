import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

/// تسجيل واحد من «قبل/بعد»: الجملة، الملف، ووقت التسجيل.
class BeforeAfterTake {
  const BeforeAfterTake({
    required this.sentenceEn,
    required this.path,
    required this.recordedAt,
  });

  final String sentenceEn;
  final String path;
  final DateTime recordedAt;

  Map<String, dynamic> toMap() => <String, dynamic>{
        'sentence': sentenceEn,
        'path': path,
        'at': recordedAt.toIso8601String(),
      };

  static BeforeAfterTake? fromMap(Object? raw) {
    if (raw is! Map) return null;
    final sentence = (raw['sentence'] ?? '').toString().trim();
    final path = (raw['path'] ?? '').toString().trim();
    final at = DateTime.tryParse((raw['at'] ?? '').toString());
    if (sentence.isEmpty || path.isEmpty || at == null) return null;
    return BeforeAfterTake(sentenceEn: sentence, path: path, recordedAt: at);
  }
}

/// حالة «قبل/بعد»: تسجيل مرجعي + آخر تسجيل مقارن.
class BeforeAfterState {
  const BeforeAfterState({this.reference, this.after});

  final BeforeAfterTake? reference;
  final BeforeAfterTake? after;

  bool get hasReference => reference != null;
  bool get hasAfter => after != null;

  BeforeAfterState copyWith({BeforeAfterTake? reference, BeforeAfterTake? after}) =>
      BeforeAfterState(reference: reference ?? this.reference, after: after ?? this.after);
}

/// محطة فمسار «قبل/بعد»: 30 يوم و60 يوم من بعد التسجيل المرجعي.
class BeforeAfterMilestone {
  const BeforeAfterMilestone({
    required this.day,
    required this.dueAt,
    required this.done,
  });

  final int day;
  final DateTime dueAt;
  final bool done;

  bool isDue(DateTime now) => !done && !now.isBefore(dueAt);
}

/// خدمة «قبل/بعد»: تسجيل جملة مرجعية، وتذكير بعد 30 و60 يوم باش تعاودها
/// وتسمع الفرق. كلشي محلي فـSharedPreferences (بلا جدول جديد وبلا هجرة).
class BeforeAfterService {
  BeforeAfterService({Future<SharedPreferences> Function()? prefs})
      : _prefsProvider = prefs ?? SharedPreferences.getInstance;

  final Future<SharedPreferences> Function() _prefsProvider;

  static const String storageKey = 'befahm_before_after';
  static const List<int> milestoneDays = <int>[30, 60];

  Future<BeforeAfterState> load() async {
    final prefs = await _prefsProvider();
    final raw = prefs.getString(storageKey);
    if (raw == null || raw.isEmpty) return const BeforeAfterState();
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! Map) return const BeforeAfterState();
      return BeforeAfterState(
        reference: BeforeAfterTake.fromMap(decoded['reference']),
        after: BeforeAfterTake.fromMap(decoded['after']),
      );
    } catch (_) {
      return const BeforeAfterState();
    }
  }

  Future<void> saveReference(BeforeAfterTake take) async {
    final prefs = await _prefsProvider();
    final state = await load();
    await prefs.setString(
      storageKey,
      jsonEncode(<String, dynamic>{
        'reference': take.toMap(),
        if (state.after != null) 'after': state.after!.toMap(),
      }),
    );
  }

  Future<void> saveAfter(BeforeAfterTake take) async {
    final prefs = await _prefsProvider();
    final state = await load();
    if (state.reference == null) return;
    await prefs.setString(
      storageKey,
      jsonEncode(<String, dynamic>{
        'reference': state.reference!.toMap(),
        'after': take.toMap(),
      }),
    );
  }

  Future<void> clear() async {
    final prefs = await _prefsProvider();
    await prefs.remove(storageKey);
  }

  /// المحطات (30 و60 يوم) مع واش وصلو وواش تعاود التسجيل.
  static List<BeforeAfterMilestone> milestones(BeforeAfterState state, DateTime now) {
    final reference = state.reference;
    if (reference == null) return const [];
    return [
      for (final day in milestoneDays)
        BeforeAfterMilestone(
          day: day,
          dueAt: reference.recordedAt.add(Duration(days: day)),
          done: state.after != null &&
              !now.isBefore(reference.recordedAt.add(Duration(days: day))),
        ),
    ];
  }

  /// شحال من نهار من بعد التسجيل المرجعي.
  static int daysSince(BeforeAfterState state, DateTime now) {
    final reference = state.reference;
    if (reference == null) return 0;
    return now.difference(reference.recordedAt).inDays;
  }

  /// المحطة اللي وصل وقتها ومازال ما تعاودات (أول وحدة).
  static BeforeAfterMilestone? dueMilestone(BeforeAfterState state, DateTime now) {
    for (final milestone in milestones(state, now)) {
      if (milestone.isDue(now)) return milestone;
    }
    return null;
  }
}
