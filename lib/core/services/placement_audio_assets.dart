import 'package:flutter/services.dart';

/// ملفات صوت أسئلة الاستماع فاختبار تحديد المستوى.
///
/// كل سؤال عندو ملف سميتو `<question_id>.ogg` فـ`assets/audio/placement/`.
/// إلا ما كانش الملف مرفق مع التطبيق، `resolve` كترجع null والشاشة كتستعمل
/// محرك النطق المدمج فالهاتف كـfallback — يعني الشاشة كتخدم حتى قبل ما
/// تتزاد التسجيلات كاملة.
class PlacementAudioAssets {
  static const String assetRoot = 'assets/audio/placement';

  static String pathFor(String questionId) => '$assetRoot/$questionId.ogg';

  /// كترجع مسار الملف إلا كان فعلاً داخل التطبيق، وإلا null.
  static Future<String?> resolve(String questionId, {AssetBundle? bundle}) async {
    if (questionId.trim().isEmpty) return null;
    final path = pathFor(questionId);
    try {
      await (bundle ?? rootBundle).load(path);
      return path;
    } catch (_) {
      return null;
    }
  }
}
