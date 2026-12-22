import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../../core/config/certificate_config.dart';
import '../../core/services/certificate_service.dart';
import '../../core/theme/app_theme.dart';

/// صفحة شهادة إكمال الدورة: A4 أفقية (نسبة 1.414)، بهوية BeFahm.
///
/// نفس الـwidget كيتستعمل فالشاشة وكيتصدر كصورة (PNG) وكصفحة PDF، إذن
/// اللي كيشوفه المتعلم هو بالضبط اللي كيتشارك.
class CertificatePage extends StatelessWidget {
  const CertificatePage({
    super.key,
    required this.data,
    this.qrData,
    this.signatureName = 'mouh ait mbark',
    this.signatureRole = 'المؤسس',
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
              color: AppColors.background,
              borderRadius: BorderRadius.circular(14 * unit),
            ),
            clipBehavior: Clip.antiAlias,
            child: Stack(
              children: [
                Positioned.fill(
                  child: CustomPaint(
                    painter: _CertificateOrnamentPainter(
                      color: AppColors.primary.withValues(alpha: 0.22),
                    ),
                  ),
                ),
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 46 * unit, vertical: 34 * unit),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _header(unit),
                      const Spacer(),
                      _middleBand(unit),
                      const Spacer(),
                      _footerRow(unit, w),
                      SizedBox(height: 14 * unit),
                      _footerLine(unit),
                    ],
                  ),
                ),
                // إطار داخلي رفيع
                Positioned.fill(
                  child: IgnorePointer(
                    child: Container(
                      margin: EdgeInsets.all(14 * unit),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(10 * unit),
                        border: Border.all(
                          color: AppColors.primary.withValues(alpha: 0.35),
                          width: math.max(0.8, 1.2 * unit),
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

  Widget _header(double unit) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Center(
          child: Image.asset(
            'assets/images/befahm_logo.png',
            height: 40 * unit,
            fit: BoxFit.contain,
          ),
        ),
        SizedBox(height: 12 * unit),
        Text(
          'شهادة إتمام',
          textAlign: TextAlign.center,
          style: AppTypography.title.copyWith(
            color: AppColors.textPrimary,
            fontSize: 44 * unit,
            fontWeight: FontWeight.w900,
            letterSpacing: 1.2 * unit,
          ),
        ),
        SizedBox(height: 6 * unit),
        Text(
          'تُمنح هذه الشهادة إلى',
          textAlign: TextAlign.center,
          style: AppTypography.body.copyWith(
            color: AppColors.textSecondary,
            fontSize: 14 * unit,
          ),
        ),
        SizedBox(height: 8 * unit),
        Text(
          data.learnerName,
          textAlign: TextAlign.center,
          style: AppTypography.title.copyWith(
            color: AppColors.primary,
            fontSize: 36 * unit,
            fontWeight: FontWeight.w900,
          ),
        ),
        SizedBox(height: 14 * unit),
        // الفقرة مقسومة على 3 سطور، بخط أكبر وتهويدة مريحة.
        Text(
          'تشهد شركة $issuerName',
          textAlign: TextAlign.center,
          style: _paragraphStyle(unit),
        ),
        Text(
          'بأن السيد ${data.learnerName} قد أكمل مسار «رحلة الإنجليزية 60 يوماً» كاملاً،',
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
      color: AppColors.textSecondary,
      fontSize: 16 * unit,
      height: 1.9,
    );
  }

  /// شريط الأرقام (أيام / كلمات / مستوى) + الختم الدائري.
  Widget _middleBand(double unit) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Expanded(
          child: Container(
            padding: EdgeInsets.symmetric(vertical: 16 * unit, horizontal: 18 * unit),
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.06),
              borderRadius: BorderRadius.circular(12 * unit),
              border: Border.all(
                color: AppColors.primary.withValues(alpha: 0.28),
                width: math.max(0.8, 1.1 * unit),
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _stat('${data.completedDays}', 'يوم', unit),
                _divider(unit),
                _stat('${data.wordsMastered}', 'كلمة', unit),
                _divider(unit),
                _stat(data.levelCode, 'المستوى', unit),
              ],
            ),
          ),
        ),
        SizedBox(width: 22 * unit),
        _Seal(
          unit: unit,
          topText: 'novaPro',
          mainText: 'تم التحقق',
          bottomText: '${data.finishedAt.year}',
        ),
      ],
    );
  }

  Widget _divider(double unit) {
    return Container(
      width: 1,
      height: 46 * unit,
      color: AppColors.textMuted.withValues(alpha: 0.35),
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
            color: AppColors.primary,
            fontSize: 30 * unit,
            fontWeight: FontWeight.w900,
            fontFamily: AppTypography.fontLatin,
          ),
        ),
        SizedBox(height: 2 * unit),
        Text(
          label,
          style: AppTypography.caption.copyWith(
            color: AppColors.textSecondary,
            fontSize: 12 * unit,
          ),
        ),
      ],
    );
  }

  /// تحت: التوقيع على اليمين، الحقول فالوسط، الـQR على اليسار (ترتيب RTL).
  Widget _footerRow(double unit, double pageWidth) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        _signatureBlock(unit),
        SizedBox(width: 24 * unit),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              _field('تاريخ الإصدار', data.dateLabel, unit),
              SizedBox(height: 6 * unit),
              _field('رقم الشهادة', data.serial, unit),
              SizedBox(height: 6 * unit),
              _field('كود التحقق', _verificationCode, unit),
            ],
          ),
        ),
        SizedBox(width: 24 * unit),
        _qrBlock(unit, pageWidth),
      ],
    );
  }

  Widget _signatureBlock(double unit) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Container(
          width: 180 * unit,
          height: 1,
          color: AppColors.textSecondary.withValues(alpha: 0.6),
        ),
        SizedBox(height: 6 * unit),
        Text(
          signatureName,
          style: AppTypography.body.copyWith(
            color: AppColors.textPrimary,
            fontSize: 14 * unit,
            fontWeight: FontWeight.w800,
            fontFamily: AppTypography.fontLatin,
          ),
        ),
        Text(
          signatureRole,
          style: AppTypography.caption.copyWith(
            color: AppColors.textSecondary,
            fontSize: 11 * unit,
          ),
        ),
        SizedBox(height: 6 * unit),
        Image.asset(
          'assets/images/novapro_logo.png',
          height: 18 * unit,
          fit: BoxFit.contain,
        ),
      ],
    );
  }

  Widget _footerLine(double unit) {
    return Row(
      children: [
        Text(
          'BeFahm · رحلة الإنجليزية 60 يوماً',
          style: AppTypography.caption.copyWith(
            color: AppColors.textMuted,
            fontSize: 10.5 * unit,
          ),
        ),
        const Spacer(),
        Text(
          'شهادة صادرة من التطبيق بعد إتمام ${data.totalDays} يوم',
          style: AppTypography.caption.copyWith(
            color: AppColors.textMuted,
            fontSize: 10.5 * unit,
          ),
        ),
      ],
    );
  }

  Widget _qrBlock(double unit, double pageWidth) {
    final size = math.min(92 * unit, pageWidth * 0.1);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Container(
          padding: EdgeInsets.all(4 * unit),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(6 * unit),
          ),
          child: QrImageView(
            data: _qrPayload,
            size: size,
            backgroundColor: Colors.white,
            padding: EdgeInsets.zero,
          ),
        ),
        SizedBox(height: 4 * unit),
        Text(
          'امسح للتحقق',
          style: AppTypography.caption.copyWith(
            color: AppColors.textMuted,
            fontSize: 9.5 * unit,
          ),
        ),
      ],
    );
  }

  Widget _field(String label, String value, double unit) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          '$label:',
          style: AppTypography.caption.copyWith(
            color: AppColors.textMuted,
            fontSize: 11 * unit,
          ),
        ),
        SizedBox(width: 6 * unit),
        Text(
          value,
          textDirection: TextDirection.ltr,
          style: AppTypography.body.copyWith(
            color: AppColors.textPrimary,
            fontSize: 12.5 * unit,
            fontWeight: FontWeight.w700,
            fontFamily: AppTypography.fontLatin,
          ),
        ),
      ],
    );
  }
}

/// الختم الدائري: إطار مزدوج + نقط، وفالنص «تم التحقق» (بلا أي ادعاء اعتماد).
class _Seal extends StatelessWidget {
  const _Seal({
    required this.unit,
    required this.topText,
    required this.mainText,
    required this.bottomText,
  });

  final double unit;
  final String topText;
  final String mainText;
  final String bottomText;

  @override
  Widget build(BuildContext context) {
    final size = 118 * unit;
    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Positioned.fill(
            child: CustomPaint(
              painter: _SealPainter(color: AppColors.primary.withValues(alpha: 0.75)),
            ),
          ),
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                topText,
                textDirection: TextDirection.ltr,
                style: AppTypography.caption.copyWith(
                  color: AppColors.textSecondary,
                  fontSize: 11 * unit,
                  fontWeight: FontWeight.w800,
                  fontFamily: AppTypography.fontLatin,
                  letterSpacing: 0.6 * unit,
                ),
              ),
              SizedBox(height: 2 * unit),
              Text(
                mainText,
                style: AppTypography.title.copyWith(
                  color: AppColors.primary,
                  fontSize: 17 * unit,
                  fontWeight: FontWeight.w900,
                ),
              ),
              SizedBox(height: 2 * unit),
              Text(
                bottomText,
                textDirection: TextDirection.ltr,
                style: AppTypography.caption.copyWith(
                  color: AppColors.textMuted,
                  fontSize: 11 * unit,
                  fontWeight: FontWeight.w700,
                  fontFamily: AppTypography.fontLatin,
                ),
              ),
            ],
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
    final stroke = math.max(0.8, size.width * 0.012);

    final ring = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke;
    canvas.drawCircle(center, outer - stroke / 2, ring);

    final innerRing = Paint()
      ..color = color.withValues(alpha: 0.55)
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke * 0.7;
    canvas.drawCircle(center, outer - size.width * 0.14, innerRing);

    // نقط صغيرة بين الخيطين، بحال ختم ورقي.
    final dot = Paint()..color = color.withValues(alpha: 0.7);
    const dots = 24;
    final dotRadius = outer - size.width * 0.075;
    for (var i = 0; i < dots; i++) {
      final angle = 2 * math.pi * i / dots;
      canvas.drawCircle(
        Offset(
          center.dx + dotRadius * math.cos(angle),
          center.dy + dotRadius * math.sin(angle),
        ),
        math.max(0.6, size.width * 0.008),
        dot,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _SealPainter oldDelegate) => oldDelegate.color != color;
}

/// زخرفة الشهادة: خطوط شعاعية هادية من الزاوية اليسرى + هلال خفيف،
/// بحال المرجع، بلا ما تغطي النص.
class _CertificateOrnamentPainter extends CustomPainter {
  const _CertificateOrnamentPainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = math.max(0.6, size.width * 0.0012);

    final origin = Offset(0, size.height);
    final radius = size.width * 0.55;
    for (var i = 0; i <= 26; i++) {
      final angle = -math.pi / 2 * (i / 26) - 0.05;
      final end = Offset(
        origin.dx + radius * math.cos(angle),
        origin.dy + radius * math.sin(angle),
      );
      canvas.drawLine(origin, end, paint);
    }

    final haloPaint = Paint()
      ..color = color.withValues(alpha: 0.35)
      ..style = PaintingStyle.stroke
      ..strokeWidth = math.max(0.8, size.width * 0.0015);
    canvas.drawArc(
      Rect.fromCircle(
        center: Offset(size.width, 0),
        radius: size.width * 0.32,
      ),
      math.pi * 0.55,
      math.pi * 0.7,
      false,
      haloPaint,
    );
  }

  @override
  bool shouldRepaint(covariant _CertificateOrnamentPainter oldDelegate) =>
      oldDelegate.color != color;
}
