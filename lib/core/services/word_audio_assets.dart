import 'package:flutter/services.dart';

/// ملفات صوتية مسجلة للكلمات الأساسية، مخزنة داخل التطبيق (بلا إنترنت).
///
/// كل كلمة عندها نسختين: `_normal.mp3` و `_slow.mp3` فـ`assets/audio/words/`.
/// إلا ما كانتش النسخة المسجلة موجودة، `resolve` كترجع null والشاشة كتستعمل
/// محرك النطق المدمج (TTS) كـfallback — يعني التطبيق كيخدم حتى قبل ما تتزاد
/// التسجيلات كاملة.
class WordAudioAssets {
  static const String assetRoot = 'assets/audio/words';

  static String normalPath(String wordId) => '$assetRoot/${wordId}_normal.mp3';

  static String slowPath(String wordId) => '$assetRoot/${wordId}_slow.mp3';

  static String pathFor(String wordId, {required bool slow}) =>
      slow ? slowPath(wordId) : normalPath(wordId);

  /// كترجع مسار الملف إلا كان فعلاً داخل التطبيق، وإلا null.
  static Future<String?> resolve(
    String wordId, {
    required bool slow,
    AssetBundle? bundle,
  }) async {
    if (wordId.trim().isEmpty) return null;
    final path = pathFor(wordId, slow: slow);
    try {
      await (bundle ?? rootBundle).load(path);
      return path;
    } catch (_) {
      return null;
    }
  }

  /// كتقلب على النسخة المطلوبة، وإلا على النسخة الأخرى من نفس الكلمة.
  static Future<String?> resolveWithFallback(
    String wordId, {
    required bool slow,
    AssetBundle? bundle,
  }) async {
    final preferred = await resolve(wordId, slow: slow, bundle: bundle);
    if (preferred != null) return preferred;
    return resolve(wordId, slow: !slow, bundle: bundle);
  }

  /// اسم الكلمة من اسم الملف: `w_tr_01_slow.mp3` ← `w_tr_01`.
  static String? wordIdFromFileName(String fileName) {
    final name = fileName.split('/').last;
    final match = RegExp(r'^(.+)_(normal|slow)\.mp3$').firstMatch(name);
    return match?.group(1);
  }
}
