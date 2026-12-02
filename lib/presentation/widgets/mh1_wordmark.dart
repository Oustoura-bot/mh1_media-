import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';

/// شعار mh1·learn: كلمة بلونين مع معين صغير بينهما.
class Mh1Wordmark extends StatelessWidget {
  final double fontSize;
  const Mh1Wordmark({super.key, this.fontSize = 48});

  static const Color _teal = Color(0xFF1FA68E);
  static const Color _gray = Color(0xFF8A8D99);

  @override
  Widget build(BuildContext context) {
    final style = TextStyle(
      fontFamily: AppTypography.fontLatin,
      fontWeight: FontWeight.w700,
      fontSize: fontSize,
      letterSpacing: -0.5,
      height: 1,
    );
    final diamond = fontSize * 0.2;
    return Semantics(
      label: 'mh1_learn',
      child: ExcludeSemantics(
        child: Directionality(
          textDirection: TextDirection.ltr,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Text('mh1', style: style.copyWith(color: _teal)),
              Padding(
                padding: EdgeInsets.symmetric(horizontal: fontSize * 0.12),
                child: Transform.rotate(
                  angle: 0.7853981633974483,
                  child: Container(
                    width: diamond,
                    height: diamond,
                    decoration: BoxDecoration(
                      color: AppColors.primary,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
              ),
              Text('learn', style: style.copyWith(color: _gray)),
            ],
          ),
        ),
      ),
    );
  }
}
