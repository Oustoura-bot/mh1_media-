import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';

/// ويدجت الرسم ثلاثي الأبعاد الآيزومتري (3D Isometric Pitch & Flame Ball)
/// مطابق للرسم التوضيحي في شاشة BeOut المرفقة في الصورة 1
class IsometricPitchWidget extends StatefulWidget {
  final String titleAr;
  final String titleEn;
  final VoidCallback? onActionPressed;
  final String? actionButtonText;
  final double? ballAnimValue;
  final bool showText;

  const IsometricPitchWidget({
    super.key,
    this.titleAr = 'ليس هناك أي مباريات متوفرة الأن',
    this.titleEn = 'No matches are available right now',
    this.onActionPressed,
    this.actionButtonText,
    this.ballAnimValue,
    this.showText = true,
  });

  @override
  State<IsometricPitchWidget> createState() => _IsometricPitchWidgetState();
}

class _IsometricPitchWidgetState extends State<IsometricPitchWidget>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 3),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        final currentAnim = widget.ballAnimValue ?? _controller.value;
        final floatOffset = math.sin(currentAnim * math.pi) * 8.0;

        return Column(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // الرسم ثلاثي الأبعاد العائم
            Transform.translate(
              offset: Offset(0, floatOffset),
              child: SizedBox(
                width: 220,
                height: 190,
                child: CustomPaint(
                  painter: _PitchAndFlamesPainter(animationValue: currentAnim),
                ),
              ),
            ),
            if (widget.showText && widget.titleAr.isNotEmpty) ...[
              const SizedBox(height: 24),
              // العنوان العربي بالخط العريض
              Text(
                widget.titleAr,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: AppColors.textWhite,
                  fontSize: 18,
                  fontWeight: FontWeight.w900,
                  fontFamily: 'Cairo',
                ),
              ),
              const SizedBox(height: 6),

              // العنوان الإنجليزي الرمادي
              Text(
                widget.titleEn,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: AppColors.textMuted,
                  fontSize: 13,
                  fontFamily: 'Roboto',
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],

            if (widget.actionButtonText != null) ...[
              const SizedBox(height: 20),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primaryTurquoise,
                  foregroundColor: const Color(0xFF0B0F19),
                  elevation: 0,
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
                onPressed: widget.onActionPressed,
                child: Text(
                  widget.actionButtonText!,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    fontFamily: 'Cairo',
                  ),
                ),
              ),
            ],
          ],
        );
      },
    );
  }
}

class _PitchAndFlamesPainter extends CustomPainter {
  final double animationValue;

  _PitchAndFlamesPainter({required this.animationValue});

  @override
  void paint(Canvas canvas, Size size) {
    final centerX = size.width / 2;
    final pitchCenterY = size.height * 0.72;

    // 1. رسم الملعب الأخضر الآيزومتري المائل
    final pitchPath = Path()
      ..moveTo(centerX, pitchCenterY - 45) // الرأس العلوي
      ..lineTo(centerX + 85, pitchCenterY) // الرأس الأيمن
      ..lineTo(centerX, pitchCenterY + 45) // الرأس السفلي
      ..lineTo(centerX - 85, pitchCenterY) // الرأس الأيسر
      ..close();

    // تدرج أخضر عالي الدقة للملعب
    final pitchPaint = Paint()
      ..shader = const LinearGradient(
        colors: [Color(0xFF88D840), Color(0xFF5BA828)],
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
      ).createShader(Rect.fromLTWH(centerX - 85, pitchCenterY - 45, 170, 90));
    canvas.drawPath(pitchPath, pitchPaint);

    // خطوط الملعب البيضاء
    final linesPaint = Paint()
      ..color = Colors.white.withOpacity(0.85)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0;

    // خط المنتصف
    canvas.drawLine(
      Offset(centerX - 42.5, pitchCenterY - 22.5),
      Offset(centerX + 42.5, pitchCenterY + 22.5),
      linesPaint,
    );

    // دائرة المنتصف البيضاوية
    canvas.drawOval(
      Rect.fromCenter(center: Offset(centerX, pitchCenterY), width: 34, height: 18),
      linesPaint,
    );

    // حدود الملعب
    final borderPath = Path()
      ..moveTo(centerX, pitchCenterY - 40)
      ..lineTo(centerX + 76, pitchCenterY)
      ..lineTo(centerX, pitchCenterY + 40)
      ..lineTo(centerX - 76, pitchCenterY)
      ..close();
    canvas.drawPath(borderPath, linesPaint);

    // 2. ألسنة اللهب الفيروزية الصاعدة
    final flamePulse = math.sin(animationValue * math.pi * 2) * 4;
    final flamePath = Path()
      ..moveTo(centerX - 18, pitchCenterY - 25)
      ..quadraticBezierTo(centerX - 35, pitchCenterY - 60 - flamePulse, centerX - 10, pitchCenterY - 90)
      ..quadraticBezierTo(centerX + 5, pitchCenterY - 65, centerX + 18, pitchCenterY - 80 - flamePulse)
      ..quadraticBezierTo(centerX + 32, pitchCenterY - 50, centerX + 18, pitchCenterY - 25)
      ..close();

    final flamePaint = Paint()
      ..shader = const LinearGradient(
        colors: [Color(0xFF00E5B0), Color(0xFF05B38B), Color(0xFFFF5252)],
        stops: [0.0, 0.7, 1.0],
        begin: Alignment.bottomCenter,
        end: Alignment.topCenter,
      ).createShader(Rect.fromLTWH(centerX - 35, pitchCenterY - 95, 70, 75));
    canvas.drawPath(flamePath, flamePaint);

    // 3. الكرة ثلاثية الأبعاد العائمة فوق اللهب
    final ballCenter = Offset(centerX + 16, pitchCenterY - 76 - (flamePulse * 0.5));
    const ballRadius = 24.0;

    // ظل الكرة
    canvas.drawCircle(
      ballCenter,
      ballRadius,
      Paint()
        ..color = const Color(0xFF0E1A2E).withOpacity(0.4)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6),
    );

    // جسم الكرة
    canvas.drawCircle(ballCenter, ballRadius, Paint()..color = Colors.white);

    // خماسيات الكرة الكلاسيكية بالأزرق الداكن/الأسود
    final pentagonPaint = Paint()..color = const Color(0xFF1E293B);
    canvas.drawCircle(ballCenter, 8.5, pentagonPaint);
    canvas.drawCircle(Offset(ballCenter.dx - 14, ballCenter.dy - 6), 5.5, pentagonPaint);
    canvas.drawCircle(Offset(ballCenter.dx + 13, ballCenter.dy - 8), 5.5, pentagonPaint);
    canvas.drawCircle(Offset(ballCenter.dx - 8, ballCenter.dy + 14), 5.5, pentagonPaint);
    canvas.drawCircle(Offset(ballCenter.dx + 12, ballCenter.dy + 12), 5.5, pentagonPaint);

    // لمعان الكرة ثلاثي الأبعاد
    final highlightPaint = Paint()
      ..color = Colors.white.withOpacity(0.6)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3);
    canvas.drawCircle(Offset(ballCenter.dx - 6, ballCenter.dy - 6), 5, highlightPaint);
  }

  @override
  bool shouldRepaint(covariant _PitchAndFlamesPainter oldDelegate) {
    return oldDelegate.animationValue != animationValue;
  }
}
