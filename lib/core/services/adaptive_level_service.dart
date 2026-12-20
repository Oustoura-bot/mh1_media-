import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../enums/cefr_level.dart';
import 'content_selection_service.dart';

/// مستوى المتعلم الفعّال فهاد اللحظة + ملاحظة للمتعلم.
class AdaptiveLevelSnapshot {
  const AdaptiveLevelSnapshot({
    required this.level,
    required this.baseLevel,
    required this.noteAr,
    required this.changed,
  });

  /// المستوى اللي غادي تتختار بيه دروس اليوم.
  final CefrLevel level;

  /// مستوى اختبار تحديد المستوى (الأساس اللي كننطلقو منو).
  final CefrLevel baseLevel;

  final String noteAr;

  /// واش المستوى تبدل فهاد الحساب (ترقية ولا تيسير).
  final bool changed;
}

/// كيحفظ تقدم مستوى المتعلم بين الجلسات.
///
/// قبل هادشي `ContentSelectionService.adaptDifficultyLevel` كانت كتحسب
/// المستوى من مستوى التحديد فكل مرة وما كانتش كتحفظو، فالمستوى كان كيبقى
/// واقف: المتعلم A1 كان كيبقى A1 حتى فاليوم 60، والتيسير/الترقية اللي
/// كيحسبهم المحرك كانو كيتنساو من بعد كل شاشة.
class AdaptiveLevelService {
  static const String storagePrefix = 'ej60_adaptive_level_';

  /// شحال من نهار بين كل ترقية فالمستوى. بلا هادشي المستوى كان كيطلع
  /// درجة كل نهار (A1 → B2 ف 4 أيام) حيت الترقية كتتطبق على المستوى
  /// المحفوظ فكل مرة.
  static const int daysBetweenRaises = 7;

  /// كيقرا المستوى المحفوظ، كيطبق عليه التكيّف ديال اليوم، وكيحفظ النتيجة
  /// إلا تبدلت. إلا تبدل مستوى التحديد (إعادة اختبار) كنبداو من الجديد.
  Future<AdaptiveLevelSnapshot> resolve({
    required String userId,
    required CefrLevel baseLevel,
    required int dayNumber,
    int recentMistakesCount = 0,
    double? pronunciationAvgRatio,
    int masteredCount = 0,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    final key = '$storagePrefix$userId';

    var current = baseLevel;
    var lastChangeDay = 0;
    final raw = prefs.getString(key);
    if (raw != null && raw.isNotEmpty) {
      try {
        final map = jsonDecode(raw) as Map<String, dynamic>;
        final storedBase = CefrLevel.fromString(map['baseLevel'] as String?);
        final storedLevelRaw = (map['level'] as String?)?.trim() ?? '';
        if (storedBase == baseLevel && storedLevelRaw.isNotEmpty) {
          current = CefrLevel.fromString(storedLevelRaw);
          lastChangeDay = (map['lastChangeDay'] as num?)?.toInt() ?? 0;
        }
      } catch (_) {
        // مستوى محفوظ تالف: كنبداو من مستوى التحديد.
      }
    }

    // الترقية مرة وحدة كل [daysBetweenRaises] نهار. التيسير (نقص المستوى
    // على أخطاء متكررة) كيبقى مسموح دغيا.
    final allowRaise =
        lastChangeDay <= 0 || (dayNumber - lastChangeDay) >= daysBetweenRaises;

    final result = ContentSelectionService.adaptDifficultyLevel(
      baseLevel: current,
      dayNumber: dayNumber,
      recentMistakesCount: recentMistakesCount,
      pronunciationAvgRatio: pronunciationAvgRatio,
      masteredCount: masteredCount,
      allowRaise: allowRaise,
    );

    final changed = result.level != current;
    if (changed || raw == null) {
      await prefs.setString(
        key,
        jsonEncode({
          'level': result.level.code,
          'baseLevel': baseLevel.code,
          'lastChangeDay': changed ? dayNumber : lastChangeDay,
          'updatedAt': DateTime.now().toIso8601String(),
        }),
      );
    }

    return AdaptiveLevelSnapshot(
      level: result.level,
      baseLevel: baseLevel,
      noteAr: result.noteAr,
      changed: changed,
    );
  }

  /// المستوى المحفوظ بلا ما نطبقو التكيّف (للقراءة فقط).
  Future<CefrLevel> storedLevel({
    required String userId,
    required CefrLevel fallback,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString('$storagePrefix$userId');
    if (raw == null || raw.isEmpty) return fallback;
    try {
      final map = jsonDecode(raw) as Map<String, dynamic>;
      final storedBase = CefrLevel.fromString(map['baseLevel'] as String?);
      final storedLevelRaw = (map['level'] as String?)?.trim() ?? '';
      if (storedBase != fallback || storedLevelRaw.isEmpty) return fallback;
      return CefrLevel.fromString(storedLevelRaw);
    } catch (_) {
      return fallback;
    }
  }
}
