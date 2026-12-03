import 'package:flutter/material.dart';

/// شعار BeFahm الرسمي (صورة): "Be" بالبرتقالي و"Fahm" بالأبيض مع المعيّن البرتقالي.
/// (اسم الكلاس Mh1Wordmark قديم ومحفوظ حتى لا ينكسر الاستيراد في بقية الملفات.)
class Mh1Wordmark extends StatelessWidget {
  /// يحافظ على نفس معنى الحجم السابق: يقابل ارتفاع النص تقريباً.
  final double fontSize;
  const Mh1Wordmark({super.key, this.fontSize = 48});

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'BeFahm',
      child: ExcludeSemantics(
        child: Image.asset(
          'assets/images/befahm_logo.png',
          height: fontSize * 1.15,
          fit: BoxFit.contain,
        ),
      ),
    );
  }
}
