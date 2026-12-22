import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';

/// علامة "قناة واتساب" ديال BeFahm: فقاعة كلام بلون التطبيق البرتقالي، دنبها
/// فوسط التحت، وداخلها سمّاعة تيليفون واقفة ومتماثلة بلون الخلفية الكحلي.
///
/// مرسومة بالكود (CustomPainter) باش تبقى واضحة على أي مقاس: 68dp فالنافذة
/// و20dp فسطر «حول». ما كنستعملوش شعار واتساب الرسمي: هادي شكل ديالنا.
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

  /// مركز الفقاعة: فوق شوية باش الدنب اللي فالتحت ما يخليش الشكل يبان طايح.
  static const double _cx = 0.5;
  static const double _cy = 0.445;
  static const double _radius = 0.355;

  /// طرف الدنب.
  static const double _tailTipY = 0.93;

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.shortestSide;
    final center = Offset(s * _cx, s * _cy);
    final radius = s * _radius;

    final bubble = Path()
      ..addOval(Rect.fromCircle(center: center, radius: radius));

    // الدنب: مثلث فوسط المحور العمودي، طالع من داخل الفقاعة للتحت.
    final tail = Path()
      ..moveTo(center.dx - radius * 0.34, center.dy + radius * 0.80)
      ..lineTo(center.dx + radius * 0.34, center.dy + radius * 0.80)
      ..lineTo(center.dx, s * _tailTipY)
      ..close();

    canvas.drawPath(
      Path.combine(PathOperation.union, bubble, tail),
      Paint()..color = AppColors.primary,
    );

    _paintHandset(canvas, center, s);
  }

  /// السمّاعة: قضيب عمودي رفيع بجوج أطراف عراض (فوق وتحت) مايلين شوية للخارج،
  /// متماثلين على المحور العمودي، وواقفين ماشي مايلين.
  void _paintHandset(Canvas canvas, Offset center, double s) {
    final paint = Paint()..color = AppColors.background;
    final barWidth = s * 0.075;
    final barHeight = s * 0.215;
    final padWidth = s * 0.200;
    final padHeight = s * 0.082;
    final padOffsetY = s * 0.112;
    final padTilt = 12 * math.pi / 180;

    // القضيب.
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: center,
          width: barWidth,
          height: barHeight,
        ),
        Radius.circular(barWidth * 0.5),
      ),
      paint,
    );

    // جوج الأطراف: فوق وتحت، متماثلين.
    for (final direction in <double>[-1, 1]) {
      canvas.save();
      canvas.translate(center.dx, center.dy + padOffsetY * direction);
      canvas.rotate(padTilt * direction);
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(
            center: Offset.zero,
            width: padWidth,
            height: padHeight,
          ),
          Radius.circular(padHeight * 0.5),
        ),
        paint,
      );
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(covariant _BefahmWhatsappMarkPainter oldDelegate) => false;
}

/// السمّاعة وحدها، بلا فقاعة: هادي نسخة 20dp ديال السطر فـ«حول».
///
/// فالمقاس الصغير الفقاعة والسمّاعة كيدوبو فبعضهم وكيبقاو بقعة برتقالية،
/// فكنستعملو شكل واحد سميك: سمّاعة واقفة بلون التطبيق، بحجم قريب من أيقونات
/// السطر الأخرى (الكرة الأرضية، الترس، سهم المشاركة).
class BefahmWhatsappHandset extends StatelessWidget {
  const BefahmWhatsappHandset({super.key, this.size = 20, this.color});

  final double size;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: Size.square(size),
      painter: _BefahmWhatsappHandsetPainter(color ?? AppColors.primary),
    );
  }
}

class _BefahmWhatsappHandsetPainter extends CustomPainter {
  const _BefahmWhatsappHandsetPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.shortestSide;
    final center = Offset(s * 0.5, s * 0.5);
    final paint = Paint()..color = color;
    final barWidth = s * 0.220;
    final barHeight = s * 0.500;
    final padWidth = s * 0.620;
    final padHeight = s * 0.240;
    final padOffsetY = s * 0.270;
    final padTilt = 12 * math.pi / 180;

    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(center: center, width: barWidth, height: barHeight),
        Radius.circular(barWidth * 0.5),
      ),
      paint,
    );
    for (final direction in <double>[-1, 1]) {
      canvas.save();
      canvas.translate(center.dx, center.dy + padOffsetY * direction);
      canvas.rotate(padTilt * direction);
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(center: Offset.zero, width: padWidth, height: padHeight),
          Radius.circular(padHeight * 0.5),
        ),
        paint,
      );
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(covariant _BefahmWhatsappHandsetPainter oldDelegate) =>
      oldDelegate.color != color;
}
