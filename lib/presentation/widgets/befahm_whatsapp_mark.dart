import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';

/// علامة "قناة واتساب" ديال BeFahm: فقاعة كلام بلون التطبيق البرتقالي، وداخلها
/// سمّاعة تيليفون بلون الخلفية الكحلي. مرسومة بالكود (CustomPainter) فكتبان
/// واضحة على أي مقاس بلا ما نستعملو شعار واتساب الرسمي.
class BefahmWhatsappMark extends StatelessWidget {
  const BefahmWhatsappMark({super.key, this.size = 68});

  final double size;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: Size.square(size),
      painter: const _BefahmWhatsappMarkPainter(),
    );
  }
}

class _BefahmWhatsappMarkPainter extends CustomPainter {
  const _BefahmWhatsappMarkPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.shortestSide;
    final center = Offset(s * 0.5, s * 0.46);
    final radius = s * 0.44;

    // 1) فقاعة الكلام: دايرة + دنب صغير فالأسفل على اليسار.
    final bubble = Path()
      ..addOval(Rect.fromCircle(center: center, radius: radius));
    final tailStart = Offset(
      center.dx + radius * math.cos(math.pi * 150 / 180),
      center.dy + radius * math.sin(math.pi * 150 / 180),
    );
    final tailEnd = Offset(
      center.dx + radius * math.cos(math.pi * 105 / 180),
      center.dy + radius * math.sin(math.pi * 105 / 180),
    );
    final tail = Path()
      ..moveTo(tailStart.dx, tailStart.dy)
      ..quadraticBezierTo(s * 0.04, s * 0.99, s * 0.07, s * 0.93)
      ..quadraticBezierTo(s * 0.16, s * 0.86, tailEnd.dx, tailEnd.dy)
      ..close();
    final shape = Path.combine(PathOperation.union, bubble, tail);
    canvas.drawPath(shape, Paint()..color = AppColors.primary);

    // 2) السمّاعة: قوس سميك برؤوس مدوّرة، مايل شوية.
    final handset = Paint()
      ..color = AppColors.background
      ..style = PaintingStyle.stroke
      ..strokeWidth = s * 0.125
      ..strokeCap = StrokeCap.round;
    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.rotate(-0.35);
    canvas.drawArc(
      Rect.fromCircle(center: Offset.zero, radius: s * 0.155),
      -2.15,
      2.35,
      false,
      handset,
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _BefahmWhatsappMarkPainter oldDelegate) => false;
}
