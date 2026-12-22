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

  /// شنو كيتحط فالـQR (افتراضيا: رقم الشهادة).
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
          final h = constraints.maxHeight;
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
                  padding: EdgeInsets.symmetric(horizontal: 34 * unit, vertical: 26 * unit),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Image.asset(
                            'assets/images/befahm_logo.png',
                            height: 34 * unit,
                            fit: BoxFit.contain,
                          ),
                        ],
                      ),
                      SizedBox(height: 14 * unit),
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
                      SizedBox(height: 10 * unit),
                      Text(
                        'تشهد شركة $issuerName بأن السيد ${data.learnerName} قد أكمل مسار '
                        '«رحلة الإنجليزية 60 يوماً» (${data.completedDays} يوماً)، '
                        'وأتقن ${data.wordsMastered} كلمة، ووصل إلى مستوى ${data.levelCode} '
                        'حسب تقييم المنصة.',
                        textAlign: TextAlign.center,
                        style: AppTypography.body.copyWith(
                          color: AppColors.textSecondary,
                          fontSize: 14 * unit,
                          height: 1.7,
                        ),
                      ),
                      const Spacer(),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          _qrBlock(unit, w),
                          SizedBox(width: 18 * unit),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                _field('تاريخ الإصدار', data.dateLabel, unit),
                                SizedBox(height: 6 * unit),
                                _field('رقم الشهادة', data.serial, unit),
                                SizedBox(height: 6 * unit),
                                _field('كود التحقق', _verificationCode, unit),
                              ],
                            ),
                          ),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              Container(
                                width: 170 * unit,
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
                                ),
                              ),
                              Text(
                                signatureRole,
                                style: AppTypography.caption.copyWith(
                                  color: AppColors.textSecondary,
                                  fontSize: 11 * unit,
                                ),
                              ),
                              SizedBox(height: 4 * unit),
                              Image.asset(
                                'assets/images/novapro_logo.png',
                                height: 16 * unit,
                                fit: BoxFit.contain,
                              ),
                            ],
                          ),
                        ],
                      ),
                      SizedBox(height: 10 * unit),
                      Row(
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
                            'شهادة صادرة من التطبيق · ${data.totalDays} يوم',
                            style: AppTypography.caption.copyWith(
                              color: AppColors.textMuted,
                              fontSize: 10.5 * unit,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                // إطار داخلي رفيع
                Positioned.fill(
                  child: IgnorePointer(
                    child: Container(
                      margin: EdgeInsets.all(12 * unit),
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

  Widget _qrBlock(double unit, double pageWidth) {
    final size = math.min(96 * unit, pageWidth * 0.1);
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
