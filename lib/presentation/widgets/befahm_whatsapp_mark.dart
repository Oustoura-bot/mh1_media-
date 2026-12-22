import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';

/// علامة "قناة واتساب" ديال BeFahm: فقاعة كلام بلون التطبيق البرتقالي، دنبها
/// فوسط التحت، وداخلها سمّاعة تيليفون بلون الخلفية الكحلي.
///
/// الفقاعة مرسومة بالكود (هي الشكل ديالنا، ماشي شعار واتساب)، والسمّاعة
/// أيقونة النظام: على 68dp كتبان سمّاعة واضحة، وعلى 20dp كتقرا بلا ما تدوب
/// فالبقعة البرتقالية.
class BefahmWhatsappMark extends StatelessWidget {
  const BefahmWhatsappMark({super.key, this.size = 68});

  final double size;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          CustomPaint(
            size: Size.square(size),
            painter: const _BefahmBubblePainter(),
          ),
          Transform.translate(
            offset: Offset(0, size * 0.012),
            child: Icon(
              Icons.call_rounded,
              size: size * 0.52,
              color: AppColors.background,
            ),
          ),
        ],
      ),
    );
  }
}

/// السمّاعة وحدها بلا فقاعة: نسخة 20dp ديال السطر فـ«حول».
///
/// فالمقاس الصغير الفقاعة والسمّاعة كيدوبو فبعضهم وكيبقاو بقعة، فكنستعملو
/// شكل واحد بلون التطبيق، بحجم ووزن قريبين من أيقونات السطر الأخرى.
class BefahmWhatsappHandset extends StatelessWidget {
  const BefahmWhatsappHandset({super.key, this.size = 20, this.color});

  final double size;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return Icon(
      Icons.call_rounded,
      size: size,
      color: color ?? AppColors.primary,
    );
  }
}

/// الفقاعة: دايرة بدنب فوسط المحور العمودي.
class _BefahmBubblePainter extends CustomPainter {
  const _BefahmBubblePainter();

  static const double _cx = 0.5;
  static const double _cy = 0.445;
  static const double _radius = 0.355;
  static const double _tailTipY = 0.93;

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.shortestSide;
    final center = Offset(s * _cx, s * _cy);
    final radius = s * _radius;

    final bubble = Path()
      ..addOval(Rect.fromCircle(center: center, radius: radius));
    final tail = Path()
      ..moveTo(center.dx - radius * 0.34, center.dy + radius * 0.80)
      ..lineTo(center.dx + radius * 0.34, center.dy + radius * 0.80)
      ..lineTo(center.dx, s * _tailTipY)
      ..close();

    canvas.drawPath(
      Path.combine(PathOperation.union, bubble, tail),
      Paint()..color = AppColors.primary,
    );
  }

  @override
  bool shouldRepaint(covariant _BefahmBubblePainter oldDelegate) => false;
}
