import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../../core/config/certificate_config.dart';
import '../../core/services/certificate_service.dart';
import '../../core/theme/app_theme.dart';

/// صفحة شهادة إتمام المسار: A4 أفقية (نسبة 1.414)، ستايل عصري/بريميوم.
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
              borderRadius: BorderRadius.circular(4 * unit),
            ),
            clipBehavior: Clip.antiAlias,
            child: Stack(
              children: [
                // زاوية كحلية كبيرة (طابع عصري بحال المرجع).
                Positioned(
                  left: 0,
                  top: 0,
                  child: SizedBox(
                    width: 310 * unit,
                    height: 210 * unit,
                    child: CustomPaint(
                      painter: _CornerWedgePainter(color: AppColors.certificateInk),
                    ),
                  ),
                ),
                // شريط ذهبي رفيع فالأسفل.
                Positioned(
                  left: 0,
                  right: 0,
                  bottom: 0,
                  child: Container(height: 9 * unit, color: AppColors.primary),
                ),
                Padding(
                  padding: EdgeInsets.fromLTRB(64 * unit, 52 * unit, 64 * unit, 62 * unit),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      _header(unit),
                      _titleBlock(unit),
                      _statsRow(unit),
                      _bottomRow(unit, w),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  /// هيدر: BeFahm فوق اليمين + سطر صغير ديال المسار.
  Widget _header(double unit) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Image.asset(
              'assets/images/befahm_logo.png',
              height: 52 * unit,
              fit: BoxFit.contain,
            ),
            SizedBox(height: 8 * unit),
            Text(
              'رحلة الإنجليزية · 60 يوماً',
              style: AppTypography.caption.copyWith(
                color: AppColors.certificateInkSoft,
                fontSize: 11 * unit,
                letterSpacing: 0.4 * unit,
              ),
            ),
          ],
        ),
        const Spacer(),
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
            fontSize: 56 * unit,
            fontWeight: FontWeight.w900,
            height: 1.05,
            letterSpacing: -1.2 * unit,
          ),
        ),
        SizedBox(height: 14 * unit),
        Center(
          child: Container(
            width: 74 * unit,
            height: math.max(1.4, 3 * unit),
            color: AppColors.primary,
          ),
        ),
        SizedBox(height: 18 * unit),
        Text(
          'تُمنح هذه الشهادة إلى',
          textAlign: TextAlign.center,
          style: AppTypography.body.copyWith(
            color: AppColors.certificateInkSoft,
            fontSize: 13.5 * unit,
          ),
        ),
        SizedBox(height: 6 * unit),
        Text(
          data.learnerName,
          textAlign: TextAlign.center,
          style: AppTypography.title.copyWith(
            color: AppColors.primary,
            fontSize: 38 * unit,
            fontWeight: FontWeight.w900,
          ),
        ),
        SizedBox(height: 6 * unit),
        // سطر منقط تحت الاسم، بحال المرجع.
        Center(
          child: SizedBox(
            width: 420 * unit,
            height: 10 * unit,
            child: CustomPaint(painter: _DottedRulePainter(color: AppColors.certificateInkSoft)),
          ),
        ),
        SizedBox(height: 14 * unit),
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
          'وأتقن ${data.wordsMastered} كلمة، ووصل إلى مستوى ${data.levelCode} حسب تقييم المنصة، متوافق مع CEFR.',
          textAlign: TextAlign.center,
          style: _paragraphStyle(unit),
        ),
      ],
    );
  }

  TextStyle _paragraphStyle(double unit) {
    return AppTypography.body.copyWith(
      color: AppColors.certificateInkSoft,
      fontSize: 14.5 * unit,
      height: 1.85,
    );
  }

  /// شريط الأرقام: أرقام كبيرة بفواصل رفيعة، بلا صندوق (ستايل عصري).
  Widget _statsRow(double unit) {
    return Container(
      padding: EdgeInsets.symmetric(vertical: 14 * unit),
      decoration: BoxDecoration(
        border: Border(
          top: BorderSide(
            color: AppColors.certificateInk.withValues(alpha: 0.14),
            width: math.max(0.5, 0.8 * unit),
          ),
          bottom: BorderSide(
            color: AppColors.certificateInk.withValues(alpha: 0.14),
            width: math.max(0.5, 0.8 * unit),
          ),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          _stat('${data.completedDays}', 'يوم إتمام', unit),
          _statDivider(unit),
          _stat('${data.wordsMastered}', 'كلمة متقنة', unit),
          _statDivider(unit),
          _stat(data.levelCode, 'المستوى · CEFR', unit),
        ],
      ),
    );
  }

  Widget _statDivider(double unit) {
    return Container(
      width: math.max(0.5, 0.8 * unit),
      height: 40 * unit,
      color: AppColors.certificateInk.withValues(alpha: 0.18),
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
            fontSize: 30 * unit,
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

  /// تحت: التوقيع على اليمين (مع novaPro)، الحقول فالوسط، الـQR على اليسار.
  Widget _bottomRow(double unit, double pageWidth) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        _signatureBlock(unit),
        const Spacer(),
        _fieldsColumn(unit),
        const Spacer(),
        if (verifyEnabled) _qrBlock(unit, pageWidth) else _sampleBlock(unit),
      ],
    );
  }

  Widget _signatureBlock(double unit) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Container(
          padding: EdgeInsets.symmetric(horizontal: 10 * unit, vertical: 5 * unit),
          decoration: BoxDecoration(
            color: AppColors.certificateInk,
            borderRadius: BorderRadius.circular(4 * unit),
          ),
          child: Image.asset(
            'assets/images/novapro_logo.png',
            height: 22 * unit,
            fit: BoxFit.contain,
          ),
        ),
        SizedBox(height: 14 * unit),
        Text(
          'شركة تطوير التطبيقات',
          style: AppTypography.caption.copyWith(
            color: AppColors.certificateInkSoft,
            fontSize: 10 * unit,
          ),
        ),
        SizedBox(height: 12 * unit),
        Container(
          width: 210 * unit,
          height: math.max(0.8, 1 * unit),
          color: AppColors.certificateInk.withValues(alpha: 0.6),
        ),
        SizedBox(height: 8 * unit),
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

  Widget _fieldsColumn(double unit) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _field('رقم الشهادة', data.serial, unit),
        SizedBox(height: 6 * unit),
        _field('تاريخ الإصدار', data.dateLabel, unit),
        if (verifyEnabled) ...[
          SizedBox(height: 6 * unit),
          _field('كود التحقق', _verificationCode, unit),
        ],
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
            color: AppColors.certificateInkSoft,
            fontSize: 11 * unit,
          ),
        ),
        SizedBox(width: 6 * unit),
        Text(
          value,
          textDirection: TextDirection.ltr,
          style: AppTypography.body.copyWith(
            color: AppColors.certificateInk,
            fontSize: 12.5 * unit,
            fontWeight: FontWeight.w700,
            fontFamily: AppTypography.fontLatin,
          ),
        ),
      ],
    );
  }

  /// بلاصة الـQR ملي التحقق مازال ماشي مفعّل: علامة «نموذج» واضحة.
  Widget _sampleBlock(double unit) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 128 * unit,
          height: math.max(0.6, 0.8 * unit),
          color: AppColors.certificateInkSoft.withValues(alpha: 0.4),
        ),
        SizedBox(height: 8 * unit),
        Text(
          'نموذج · غير موثّق',
          style: AppTypography.caption.copyWith(
            color: AppColors.certificateInkSoft,
            fontSize: 10 * unit,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.6 * unit,
          ),
        ),
        SizedBox(height: 2 * unit),
        Text(
          'التحقق مازال ماشي مفعّل',
          style: AppTypography.caption.copyWith(
            color: AppColors.certificateInkSoft,
            fontSize: 9 * unit,
          ),
        ),
      ],
    );
  }

  Widget _qrBlock(double unit, double pageWidth) {
    final size = math.min(88 * unit, pageWidth * 0.095);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Container(
          padding: EdgeInsets.all(4 * unit),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(4 * unit),
            border: Border.all(
              color: AppColors.certificateInk.withValues(alpha: 0.2),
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
        SizedBox(height: 6 * unit),
        Text(
          'امسح للتحقق',
          style: AppTypography.caption.copyWith(
            color: AppColors.certificateInkSoft,
            fontSize: 9.5 * unit,
          ),
        ),
        Text(
          _verificationCode,
          textDirection: TextDirection.ltr,
          style: AppTypography.caption.copyWith(
            color: AppColors.certificateInkSoft,
            fontSize: 9.5 * unit,
            fontWeight: FontWeight.w800,
            fontFamily: AppTypography.fontLatin,
          ),
        ),
      ],
    );
  }
}

/// مثلث كحلي فالزاوية (طابع عصري).
class _CornerWedgePainter extends CustomPainter {
  const _CornerWedgePainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final path = Path()
      ..moveTo(0, 0)
      ..lineTo(size.width, 0)
      ..lineTo(0, size.height)
      ..close();
    canvas.drawPath(path, Paint()..color = color);
  }

  @override
  bool shouldRepaint(covariant _CornerWedgePainter oldDelegate) => oldDelegate.color != color;
}

/// سطر منقط رفيع (بحال المرجع).
class _DottedRulePainter extends CustomPainter {
  const _DottedRulePainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = color.withValues(alpha: 0.45);
    final dot = math.max(1.0, size.height * 0.28);
    final gap = dot * 2.2;
    for (var x = 0.0; x < size.width; x += gap) {
      canvas.drawCircle(Offset(x, size.height / 2), dot / 2, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _DottedRulePainter oldDelegate) => oldDelegate.color != color;
}
