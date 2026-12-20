import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:flutter/services.dart';

/// ملفات صوت الجمل المولّدة بنفس الصوت المرفق مع التطبيق.
///
/// كل جملة عندها ملف سميتو أول 16 حرف من SHA-1 ديال النص بعد التطبيع،
/// فـ`assets/audio/sentences/<key>.ogg`. هاد الطريقة كتخلي الشاشات
/// تسول على الصوت بالنص بلا ما تحتاج جدول كبير فالكود.
class PhraseAudioAssets {
  static const String assetRoot = 'assets/audio/sentences';

  /// تطبيع النص: نحيدو الفراغات الزايدة باش يكون نفس المفتاح فكل مكان.
  static String normalize(String text) =>
      text.trim().replaceAll(RegExp(r'\s+'), ' ');

  static String keyFor(String text) =>
      sha1.convert(utf8.encode(normalize(text))).toString().substring(0, 16);

  static String assetPathFor(String text) => '$assetRoot/${keyFor(text)}.ogg';

  /// كترجع مسار الملف إلا كان مرفق مع التطبيق، وإلا null.
  static Future<String?> resolveBundled(
    String text, {
    AssetBundle? bundle,
  }) async {
    if (text.trim().isEmpty) return null;
    final path = assetPathFor(text);
    try {
      await (bundle ?? rootBundle).load(path);
      return path;
    } catch (_) {
      return null;
    }
  }
}
