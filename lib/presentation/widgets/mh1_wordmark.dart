import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';

/// شعار BeFahm: "Be" بالبرتقالي و"Fahm" بالأبيض.
/// (اسم الكلاس Mh1Wordmark قديم ومحفوظ حتى لا ينكسر الاستيراد في بقية الملفات.)
class Mh1Wordmark extends StatelessWidget {
  final double fontSize;
  const Mh1Wordmark({super.key, this.fontSize = 48});

  @override
  Widget build(BuildContext context) {
    final style = TextStyle(
      fontFamily: AppTypography.fontLatin,
      fontWeight: FontWeight.w700,
      fontSize: fontSize,
      letterSpacing: -0.5,
      height: 1,
    );
    return Semantics(
      label: 'BeFahm',
      child: ExcludeSemantics(
        child: Directionality(
          textDirection: TextDirection.ltr,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Text('Be', style: style.copyWith(color: AppColors.primary)),
              Text('Fahm', style: style.copyWith(color: AppColors.textPrimary)),
            ],
          ),
        ),
      ),
    );
  }
}
