import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';

/// علامة "قناة واتساب" ديال BeFahm: فقاعة كلام بلون التطبيق البرتقالي، وداخلها
/// سمّاعة تيليفون بلون الخلفية الكحلي. مرسومة بالكود (CustomPainter) فكتبان
/// واضحة على أي مقاس (68dp فالنافذة، 20dp فالسطر) بلا ما نستعملو شعار واتساب.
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

  static const double _centerX = 0.5;
  static const double _centerY = 0.46;
  static const double _bubbleRadius = 0.44;

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.shortestSide;
    final center = Offset(s * _centerX, s * _centerY);
    final radius = s * _bubbleRadius;

    // 1) فقاعة الكلام: دايرة + دنب صغير فالأسفل على اليسار.
    final bubble = Path()
      ..addOval(Rect.fromCircle(center: center, radius: radius));
    final tailStart = Offset(
      center.dx + radius * math.cos(math.pi * 155 / 180),
      center.dy + radius * math.sin(math.pi * 155 / 180),
    );
    final tailEnd = Offset(
      center.dx + radius * math.cos(math.pi * 112 / 180),
      center.dy + radius * math.sin(math.pi * 112 / 180),
    );
    final tail = Path()
      ..moveTo(tailStart.dx, tailStart.dy)
      ..lineTo(s * 0.10, s * 0.96)
      ..lineTo(s * 0.20, s * 0.87)
      ..lineTo(tailEnd.dx, tailEnd.dy)
      ..close();
    canvas.drawPath(
      Path.combine(PathOperation.union, bubble, tail),
      Paint()..color = AppColors.primary,
    );

    // 2) السمّاعة: قوس سميك + ودنين قصيرين على الجناب، مايلة شوية.
    const startAngle = -2.35;
    const sweep = 1.95;
    const rotation = -0.42;
    final handsetRadius = s * 0.165;
    final strokeWidth = s * 0.105;
    final ear = s * 0.085;

    final handset = Paint()
      ..color = AppColors.background
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.rotate(rotation);
    canvas.drawArc(
      Rect.fromCircle(center: Offset.zero, radius: handsetRadius),
      startAngle,
      sweep,
      false,
      handset,
    );
    for (final angle in <double>[startAngle, startAngle + sweep]) {
      final cosA = math.cos(angle);
      final sinA = math.sin(angle);
      canvas.drawLine(
        Offset(cosA * (handsetRadius - ear * 0.4), sinA * (handsetRadius - ear * 0.4)),
        Offset(cosA * (handsetRadius + ear), sinA * (handsetRadius + ear)),
        handset,
      );
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _BefahmWhatsappMarkPainter oldDelegate) => false;
}
