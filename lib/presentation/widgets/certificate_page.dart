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
    this.verifyEnabled = CertificateConfig.verifyEnabled,
  });

  final CertificateData data;

  /// شنو كيتحط فالـQR (افتراضيا: رابط التحقق).
  final String? qrData;
  final String signatureName;
  final String signatureRole;

  /// الجهة اللي كتشهد (الشركة)، ماشي التطبيق.
  final String issuerName;

  /// واش نعرضو QR التحقق والختم «تم التحقق».
  ///
  /// ما كيتعرضوش حتى يكون التحقق خدام فعلاً (شوف CertificateConfig).
  final bool verifyEnabled;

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
                Padding(
                  // safe margin داخل الإطار: 58/1000 أفقياً و40/1000 عمودياً
                  // (≈74px × 51px فـA4 حقيقي).
                  padding: EdgeInsets.symmetric(horizontal: 58 * unit, vertical: 40 * unit),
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
                // إطار مزدوج: خط ذهبي 3px (inset 24) + خط رفيع 1px (inset 34).
                Positioned.fill(
                  child: IgnorePointer(
                    child: Container(
                      margin: EdgeInsets.all(24 * unit),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(4 * unit),
                        border: Border.all(
                          color: AppColors.primary,
                          width: math.max(1.2, 3 * unit),
                        ),
                      ),
                    ),
                  ),
                ),
                Positioned.fill(
                  child: IgnorePointer(
                    child: Container(
                      margin: EdgeInsets.all(34 * unit),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(3 * unit),
                        border: Border.all(
                          color: AppColors.primary.withValues(alpha: 0.55),
                          width: math.max(0.6, 1 * unit),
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
            width: 300 * unit,
            height: 44 * unit,
            child: CustomPaint(painter: _LaurelPainter(gold: AppColors.primary)),
          ),
        ),
        SizedBox(height: 10 * unit),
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
        if (verifyEnabled) ...[
          SizedBox(width: 26 * unit),
          _OfficialStamp(unit: unit),
        ],
        const Spacer(),
        if (verifyEnabled)
          _qrBlock(unit, pageWidth)
        else
          _sampleBlock(unit),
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

  /// بلاصة الـQR ملي التحقق مازال ماشي مفعّل: علامة «نموذج» واضحة.
  Widget _sampleBlock(double unit) {
    return Transform.rotate(
      angle: -0.06,
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 18 * unit, vertical: 10 * unit),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(6 * unit),
          border: Border.all(
            color: AppColors.certificateInkSoft.withValues(alpha: 0.55),
            width: math.max(0.6, 1 * unit),
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'نموذج',
              style: AppTypography.title.copyWith(
                color: AppColors.certificateInkSoft,
                fontSize: 20 * unit,
                fontWeight: FontWeight.w900,
                letterSpacing: 2 * unit,
              ),
            ),
            SizedBox(height: 2 * unit),
            Text(
              'غير موثّق — التحقق مازال ماشي مفعّل',
              style: AppTypography.caption.copyWith(
                color: AppColors.certificateInkSoft,
                fontSize: 9 * unit,
              ),
            ),
          ],
        ),
      ),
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

/// غار (laurel) حقيقي: جوج أغصان متناظرين، 5 ورقات لكل واحد.
class _LaurelPainter extends CustomPainter {
  const _LaurelPainter({required this.gold});

  final Color gold;

  static const int leavesPerBranch = 5;

  @override
  void paint(Canvas canvas, Size size) {
    final stem = Paint()
      ..color = gold.withValues(alpha: 0.9)
      ..style = PaintingStyle.stroke
      ..strokeWidth = math.max(0.8, size.height * 0.035)
      ..strokeCap = StrokeCap.round;

    final leaf = Paint()..color = gold.withValues(alpha: 0.85);

    final cx = size.width / 2;
    final baseY = size.height * 0.96;
    final tipY = size.height * 0.06;
    final reach = size.width * 0.46;

    Offset pointAt(Offset p0, Offset p1, Offset p2, double t) {
      final mt = 1 - t;
      return Offset(
        mt * mt * p0.dx + 2 * mt * t * p1.dx + t * t * p2.dx,
        mt * mt * p0.dy + 2 * mt * t * p1.dy + t * t * p2.dy,
      );
    }

    for (final dir in const [-1.0, 1.0]) {
      final p0 = Offset(cx + dir * size.width * 0.02, baseY);
      final p1 = Offset(cx + dir * reach * 0.42, baseY - size.height * 0.02);
      final p2 = Offset(cx + dir * reach, tipY);

      final path = Path()
        ..moveTo(p0.dx, p0.dy)
        ..quadraticBezierTo(p1.dx, p1.dy, p2.dx, p2.dy);
      canvas.drawPath(path, stem);

      for (var i = 0; i < leavesPerBranch; i++) {
        final t = 0.2 + (i / (leavesPerBranch - 1)) * 0.72;
        final p = pointAt(p0, p1, p2, t);
        final tangent = pointAt(p0, p1, p2, math.min(1.0, t + 0.02)) - p;
        final angle = math.atan2(tangent.dy, tangent.dx) - dir * 0.85;
        canvas.save();
        canvas.translate(p.dx, p.dy);
        canvas.rotate(angle);
        canvas.drawOval(
          Rect.fromCenter(
            center: Offset.zero,
            width: size.height * 0.34,
            height: size.height * 0.115,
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
