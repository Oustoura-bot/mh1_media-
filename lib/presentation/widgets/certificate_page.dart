import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../../core/config/certificate_config.dart';
import '../../core/services/certificate_service.dart';
import '../../core/theme/app_theme.dart';

/// صفحة شهادة إكمال الدورة: A4 أفقية (نسبة 1.414)، ورق فاتح بحال المرجع.
///
/// نفس الـwidget كيتستعمل فالشاشة وكيتصدر كصورة (PNG) وكصفحة PDF، إذن
/// اللي كيشوفه المتعلم هو بالضبط اللي كيتشارك.
class CertificatePage extends StatelessWidget {
  const CertificatePage({
    super.key,
    required this.data,
    this.qrData,
    this.signatureName = 'mouh ait mbark',
    this.signatureRole = 'المؤسس، novaPro لتطوير التطبيقات',
    this.issuerName = 'novaPro لتطوير التطبيقات',
  });

  final CertificateData data;

  /// شنو كيتحط فالـQR (افتراضيا: رابط التحقق).
  final String? qrData;
  final String signatureName;
  final String signatureRole;

  /// الجهة اللي كتشهد (الشركة)، ماشي التطبيق.
  final String issuerName;

  static const double aspectRatio = 1.4142; // A4 landscape

  String get _qrPayload => qrData ?? CertificateConfig.verifyUrl(_verificationCode);
  String get _verificationCode => CertificateService.verificationCodeFor(data.serial);

  @override
  Widget build(BuildContext context) {
    return AspectRatio(
      aspectRatio: aspectRatio,
      child: LayoutBuilder(
        builder: (context, constraints) {
          // كل القياسات نسبية من عرض الصفحة، باش نفس الشكل يبان فالهاتف
          // وفالصورة المصدرة.
          final w = constraints.maxWidth;
          final unit = w / 1000; // 1000 = العرض المرجعي
          return Container(
            decoration: BoxDecoration(
              color: AppColors.certificatePaper,
              borderRadius: BorderRadius.circular(6 * unit),
            ),
            clipBehavior: Clip.antiAlias,
            child: Stack(
              children: [
                Positioned.fill(
                  child: CustomPaint(
                    painter: _PaperOrnamentPainter(gold: AppColors.primary),
                  ),
                ),
                Padding(
                  // safe margin: 44/1000 من العرض (~62px فـA4 حقيقي).
                  padding: EdgeInsets.symmetric(horizontal: 44 * unit, vertical: 34 * unit),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          _header(unit),
                          SizedBox(height: 18 * unit),
                          _titleBlock(unit),
                        ],
                      ),
                      _middleBand(unit),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          _bottomRow(unit, w),
                          SizedBox(height: 16 * unit),
                          _footerLine(unit),
                        ],
                      ),
                    ],
                  ),
                ),
                // إطار مزدوج خفيف.
                Positioned.fill(
                  child: IgnorePointer(
                    child: Container(
                      margin: EdgeInsets.all(16 * unit),
                      decoration: BoxDecoration(
                        border: Border.all(
                          color: AppColors.primary.withValues(alpha: 0.75),
                          width: math.max(0.9, 1.6 * unit),
                        ),
                      ),
                      child: Container(
                        margin: EdgeInsets.all(4 * unit),
                        decoration: BoxDecoration(
                          border: Border.all(
                            color: AppColors.primary.withValues(alpha: 0.35),
                            width: math.max(0.5, 0.7 * unit),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  /// هيدر: BeFahm (يمين) + novaPro مع سطر صغير (يسار).
  Widget _header(double unit) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Image.asset(
          'assets/images/befahm_logo.png',
          height: 46 * unit,
          fit: BoxFit.contain,
        ),
        const Spacer(),
        Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Image.asset(
              'assets/images/novapro_logo.png',
              height: 24 * unit,
              fit: BoxFit.contain,
            ),
            SizedBox(height: 3 * unit),
            Text(
              'novaPro لتطوير التطبيقات',
              style: AppTypography.caption.copyWith(
                color: AppColors.certificateInkSoft,
                fontSize: 10.5 * unit,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _titleBlock(double unit) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'شهادة إتمام',
          textAlign: TextAlign.center,
          style: AppTypography.title.copyWith(
            color: AppColors.certificateInk,
            fontSize: 42 * unit,
            fontWeight: FontWeight.w900,
            letterSpacing: 2.4 * unit,
          ),
        ),
        SizedBox(height: 6 * unit),
        Center(
          child: SizedBox(
            width: 240 * unit,
            height: 34 * unit,
            child: CustomPaint(painter: _LaurelPainter(gold: AppColors.primary)),
          ),
        ),
        SizedBox(height: 4 * unit),
        Text(
          'تُمنح هذه الشهادة إلى',
          textAlign: TextAlign.center,
          style: AppTypography.body.copyWith(
            color: AppColors.certificateInkSoft,
            fontSize: 13 * unit,
          ),
        ),
        SizedBox(height: 8 * unit),
        Text(
          data.learnerName,
          textAlign: TextAlign.center,
          style: AppTypography.title.copyWith(
            color: AppColors.primary,
            fontSize: 34 * unit,
            fontWeight: FontWeight.w900,
          ),
        ),
        SizedBox(height: 10 * unit),
        Center(
          child: Container(
            width: 220 * unit,
            height: math.max(1, 1.4 * unit),
            color: AppColors.primary.withValues(alpha: 0.55),
          ),
        ),
        SizedBox(height: 16 * unit),
        // فقرة الشهادة: 3 سطور مركزية، خط أكبر وتهويدة مريحة.
        Text(
          'تشهد شركة $issuerName',
          textAlign: TextAlign.center,
          style: _paragraphStyle(unit),
        ),
        Text(
          'بأن السيد ${data.learnerName} قد أكمل مسار «رحلة الإنجليزية 60 يوماً»،',
          textAlign: TextAlign.center,
          style: _paragraphStyle(unit),
        ),
        Text(
          'وأتقن ${data.wordsMastered} كلمة، ووصل إلى مستوى ${data.levelCode} حسب تقييم المنصة.',
          textAlign: TextAlign.center,
          style: _paragraphStyle(unit),
        ),
      ],
    );
  }

  TextStyle _paragraphStyle(double unit) {
    return AppTypography.body.copyWith(
      color: AppColors.certificateInkSoft,
      fontSize: 15 * unit,
      height: 1.9,
    );
  }

  /// شريط الأرقام (وسط) + الختم الدائري (يمين).
  Widget _middleBand(double unit) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Transform.rotate(
          angle: -0.1,
          child: _Seal(unit: unit, text: 'BeFahm · ${data.finishedAt.year}'),
        ),
        SizedBox(width: 26 * unit),
        Expanded(
          child: Container(
          padding: EdgeInsets.symmetric(vertical: 14 * unit, horizontal: 26 * unit),
          decoration: BoxDecoration(
            color: AppColors.primary.withValues(alpha: 0.06),
            borderRadius: BorderRadius.circular(10 * unit),
            border: Border.all(
              color: AppColors.primary.withValues(alpha: 0.3),
              width: math.max(0.6, 0.9 * unit),
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _stat('${data.completedDays}', 'يوم إتمام', unit),
              _divider(unit),
              _stat('${data.wordsMastered}', 'كلمة', unit),
              _divider(unit),
              _stat(data.levelCode, 'مستوى', unit),
            ],
          ),
          ),
        ),
      ],
    );
  }

  Widget _divider(double unit) {
    return Container(
      width: math.max(0.6, 0.8 * unit),
      height: 42 * unit,
      margin: EdgeInsets.symmetric(horizontal: 22 * unit),
      color: AppColors.primary.withValues(alpha: 0.35),
    );
  }

  Widget _stat(String value, String label, double unit) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          value,
          textDirection: TextDirection.ltr,
          style: AppTypography.title.copyWith(
            color: AppColors.certificateInk,
            fontSize: 26 * unit,
            fontWeight: FontWeight.w900,
            fontFamily: AppTypography.fontLatin,
          ),
        ),
        SizedBox(height: 2 * unit),
        Text(
          label,
          style: AppTypography.caption.copyWith(
            color: AppColors.certificateInkSoft,
            fontSize: 11 * unit,
          ),
        ),
      ],
    );
  }

  /// تحت: التوقيع على اليمين، الـQR على اليسار (ترتيب RTL).
  Widget _bottomRow(double unit, double pageWidth) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        _signatureBlock(unit),
        SizedBox(width: 26 * unit),
        _OfficialStamp(unit: unit),
        const Spacer(),
        _qrBlock(unit, pageWidth),
      ],
    );
  }

  Widget _signatureBlock(double unit) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Container(
          width: 200 * unit,
          height: math.max(1, 1.2 * unit),
          color: AppColors.certificateInk.withValues(alpha: 0.55),
        ),
        SizedBox(height: 7 * unit),
        Text(
          signatureName,
          style: AppTypography.body.copyWith(
            color: AppColors.certificateInk,
            fontSize: 15 * unit,
            fontWeight: FontWeight.w800,
            fontFamily: AppTypography.fontLatin,
          ),
        ),
        SizedBox(height: 1 * unit),
        Text(
          signatureRole,
          style: AppTypography.caption.copyWith(
            color: AppColors.certificateInkSoft,
            fontSize: 10.5 * unit,
          ),
        ),
      ],
    );
  }

  Widget _footerLine(double unit) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          height: math.max(0.6, 0.8 * unit),
          color: AppColors.certificateInk.withValues(alpha: 0.18),
        ),
        SizedBox(height: 8 * unit),
        Text(
          'رقم الشهادة ${data.serial}   ·   تاريخ الإصدار ${data.dateLabel}   ·   رحلة الإنجليزية 60 يوماً',
          textAlign: TextAlign.center,
          textDirection: TextDirection.rtl,
          style: AppTypography.caption.copyWith(
            color: AppColors.certificateInkSoft,
            fontSize: 10.5 * unit,
          ),
        ),
      ],
    );
  }

  Widget _qrBlock(double unit, double pageWidth) {
    final size = math.min(84 * unit, pageWidth * 0.09);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Container(
          padding: EdgeInsets.all(4 * unit),
          decoration: BoxDecoration(
            color: Colors.white,
            border: Border.all(
              color: AppColors.certificateInk.withValues(alpha: 0.25),
              width: math.max(0.5, 0.7 * unit),
            ),
          ),
          child: QrImageView(
            data: _qrPayload,
            size: size,
            backgroundColor: Colors.white,
            padding: EdgeInsets.zero,
          ),
        ),
        SizedBox(height: 5 * unit),
        Text(
          'امسح للتحقق · $_verificationCode',
          textDirection: TextDirection.rtl,
          style: AppTypography.caption.copyWith(
            color: AppColors.certificateInkSoft,
            fontSize: 9.5 * unit,
          ),
        ),
      ],
    );
  }
}

/// ختم بيضاوي صغير (official stamp) حد التوقيع، بلون كحلي فاتح.
class _OfficialStamp extends StatelessWidget {
  const _OfficialStamp({required this.unit});

  final double unit;

  @override
  Widget build(BuildContext context) {
    return Transform.rotate(
      angle: -0.08,
      child: Container(
        width: 104 * unit,
        height: 58 * unit,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.all(Radius.elliptical(52 * unit, 29 * unit)),
          border: Border.all(
            color: AppColors.certificateInk.withValues(alpha: 0.45),
            width: math.max(0.7, 1.4 * unit),
          ),
        ),
        padding: EdgeInsets.all(2.4 * unit),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.all(Radius.elliptical(50 * unit, 27 * unit)),
            border: Border.all(
              color: AppColors.certificateInk.withValues(alpha: 0.3),
              width: math.max(0.4, 0.7 * unit),
            ),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                'BeFahm',
                textDirection: TextDirection.ltr,
                style: AppTypography.caption.copyWith(
                  color: AppColors.certificateInk.withValues(alpha: 0.75),
                  fontSize: 11 * unit,
                  fontWeight: FontWeight.w900,
                  fontFamily: AppTypography.fontLatin,
                ),
              ),
              SizedBox(height: 1 * unit),
              Text(
                'تم التحقق',
                style: AppTypography.caption.copyWith(
                  color: AppColors.certificateInk.withValues(alpha: 0.7),
                  fontSize: 8.5 * unit,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// الختم الدائري: حلقة مزدوجة + نقط، وفالنص «BeFahm · السنة».
class _Seal extends StatelessWidget {
  const _Seal({required this.unit, required this.text});

  final double unit;
  final String text;

  @override
  Widget build(BuildContext context) {
    final size = 104 * unit;
    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Positioned.fill(
            child: CustomPaint(
              painter: _SealPainter(color: AppColors.primary.withValues(alpha: 0.9)),
            ),
          ),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 12 * unit),
            child: Text(
              text,
              textAlign: TextAlign.center,
              textDirection: TextDirection.ltr,
              style: AppTypography.caption.copyWith(
                color: AppColors.primary,
                fontSize: 11 * unit,
                fontWeight: FontWeight.w900,
                fontFamily: AppTypography.fontLatin,
                letterSpacing: 0.3 * unit,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SealPainter extends CustomPainter {
  const _SealPainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final outer = size.width / 2;
    final stroke = math.max(0.8, size.width * 0.016);

    final ring = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke;
    canvas.drawCircle(center, outer - stroke / 2, ring);

    final innerRing = Paint()
      ..color = color.withValues(alpha: 0.6)
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke * 0.65;
    canvas.drawCircle(center, outer - size.width * 0.14, innerRing);

    final dot = Paint()..color = color.withValues(alpha: 0.75);
    const dots = 28;
    final dotRadius = outer - size.width * 0.075;
    for (var i = 0; i < dots; i++) {
      final angle = 2 * math.pi * i / dots;
      canvas.drawCircle(
        Offset(
          center.dx + dotRadius * math.cos(angle),
          center.dy + dotRadius * math.sin(angle),
        ),
        math.max(0.5, size.width * 0.007),
        dot,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _SealPainter oldDelegate) => oldDelegate.color != color;
}

/// زخرفة الورقة: خطوط شعاعية ذهبية خفيفة من الزاوية اليسرى السفلى + قوس
/// رفيع فوق على اليمين. ما كتغطيش النص.
class _PaperOrnamentPainter extends CustomPainter {
  const _PaperOrnamentPainter({required this.gold});

  final Color gold;

  @override
  void paint(Canvas canvas, Size size) {
    final unit = size.width / 1000;
    _cornerArabesques(canvas, size, unit);

    final paint = Paint()
      ..color = gold.withValues(alpha: 0.13)
      ..style = PaintingStyle.stroke
      ..strokeWidth = math.max(0.6, size.width * 0.0011);

    final origin = Offset(0, size.height);
    final radius = size.width * 0.5;
    for (var i = 0; i <= 22; i++) {
      final angle = -math.pi / 2 * (i / 22) - 0.06;
      canvas.drawLine(
        origin,
        Offset(
          origin.dx + radius * math.cos(angle),
          origin.dy + radius * math.sin(angle),
        ),
        paint,
      );
    }

    final arcPaint = Paint()
      ..color = gold.withValues(alpha: 0.2)
      ..style = PaintingStyle.stroke
      ..strokeWidth = math.max(0.7, size.width * 0.0014);
    canvas.drawArc(
      Rect.fromCircle(center: Offset(size.width, 0), radius: size.width * 0.3),
      math.pi * 0.55,
      math.pi * 0.7,
      false,
      arcPaint,
    );
  }

  /// أرابيسك خفيف فالزوايا الأربعة: خطين + قوس صغير، بحال الشهادات الكلاسيكية.
  void _cornerArabesques(Canvas canvas, Size size, double unit) {
    final paint = Paint()
      ..color = gold.withValues(alpha: 0.55)
      ..style = PaintingStyle.stroke
      ..strokeWidth = math.max(0.8, 1.1 * unit)
      ..strokeCap = StrokeCap.round;

    final inset = 26 * unit;
    final len = 74 * unit;
    final arcR = 22 * unit;

    void corner(Offset origin, double dx, double dy) {
      // خطين على شكل زاوية.
      canvas.drawLine(origin, origin + Offset(dx * len, 0), paint);
      canvas.drawLine(origin, origin + Offset(0, dy * len), paint);
      // قوس رفيع كيدور مع الزاوية من الداخل.
      final arcPaint = Paint()
        ..color = gold.withValues(alpha: 0.4)
        ..style = PaintingStyle.stroke
        ..strokeWidth = math.max(0.6, 0.8 * unit);
      final cornerCenter = origin + Offset(dx * len * 0.9, dy * len * 0.9);
      final rect = Rect.fromCircle(center: cornerCenter, radius: arcR * 1.6);
      final double startAngle = dx > 0
          ? (dy > 0 ? math.pi : math.pi * 1.5)
          : (dy > 0 ? math.pi * 0.5 : 0.0);
      canvas.drawArc(rect, startAngle, math.pi * 0.5, false, arcPaint);
    }

    corner(Offset(inset, inset), 1, 1);
    corner(Offset(size.width - inset, inset), -1, 1);
    corner(Offset(inset, size.height - inset), 1, -1);
    corner(Offset(size.width - inset, size.height - inset), -1, -1);
  }

  @override
  bool shouldRepaint(covariant _PaperOrnamentPainter oldDelegate) => oldDelegate.gold != gold;
}

/// غار (laurel) رفيع تحت العنوان: فرعين متناظرين بوريقات صغيرة.
class _LaurelPainter extends CustomPainter {
  const _LaurelPainter({required this.gold});

  final Color gold;

  @override
  void paint(Canvas canvas, Size size) {
    final branch = Paint()
      ..color = gold.withValues(alpha: 0.85)
      ..style = PaintingStyle.stroke
      ..strokeWidth = math.max(0.7, size.height * 0.045)
      ..strokeCap = StrokeCap.round;

    final leaf = Paint()..color = gold.withValues(alpha: 0.85);

    final center = Offset(size.width / 2, size.height);
    final reach = size.width * 0.42;

    for (final dir in const [-1.0, 1.0]) {
      final path = Path()
        ..moveTo(center.dx, center.dy)
        ..cubicTo(
          center.dx + dir * reach * 0.45,
          center.dy - size.height * 0.25,
          center.dx + dir * reach * 0.85,
          center.dy - size.height * 0.6,
          center.dx + dir * reach,
          center.dy - size.height * 0.95,
        );
      canvas.drawPath(path, branch);

      // وريقات على طول الفرع.
      for (var i = 1; i <= 4; i++) {
        final t = i / 4.5;
        final p = Offset(
          center.dx + dir * reach * t,
          center.dy - size.height * (0.55 * t + 0.15 * t * t),
        );
        canvas.save();
        canvas.translate(p.dx, p.dy);
        canvas.rotate(dir * (0.6 + t));
        canvas.drawOval(
          Rect.fromCenter(
            center: Offset.zero,
            width: size.height * 0.34,
            height: size.height * 0.14,
          ),
          leaf,
        );
        canvas.restore();
      }
    }

  }

  @override
  bool shouldRepaint(covariant _LaurelPainter oldDelegate) => oldDelegate.gold != gold;
}
