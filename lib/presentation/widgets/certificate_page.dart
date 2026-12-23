import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../../core/config/certificate_config.dart';
import '../../core/services/certificate_service.dart';
import '../../core/theme/app_theme.dart';

/// لغة الشهادة: المتعلم كيختارها من بعد ما يكمل المسار.
enum CertificateLanguage {
  ar,
  en;

  bool get isArabic => this == CertificateLanguage.ar;

  TextDirection get textDirection => isArabic ? TextDirection.rtl : TextDirection.ltr;

  String get code => name;

  static CertificateLanguage fromCode(String? code) =>
      code == 'en' ? CertificateLanguage.en : CertificateLanguage.ar;
}

/// نصوص الشهادة فكل لغة.
class _Strings {
  const _Strings({
    required this.courseLine,
    required this.title,
    required this.grantedTo,
    required this.bodyLead,
    required this.bodyCourse,
    required this.bodyStats,
    required this.daysLabel,
    required this.wordsLabel,
    required this.levelLabel,
    required this.serialLabel,
    required this.issueLabel,
    required this.codeLabel,
    required this.scanHint,
    required this.sampleTitle,
    required this.sampleNote,
    required this.issuerRole,
    required this.signatureRole,
  });

  final String courseLine;
  final String title;
  final String grantedTo;
  final String bodyLead;
  final String bodyCourse;
  final String bodyStats;
  final String daysLabel;
  final String wordsLabel;
  final String levelLabel;
  final String serialLabel;
  final String issueLabel;
  final String codeLabel;
  final String scanHint;
  final String sampleTitle;
  final String sampleNote;
  final String issuerRole;
  final String signatureRole;

  static const ar = _Strings(
    courseLine: 'رحلة الإنجليزية · 60 يوماً',
    title: 'شهادة إتمام',
    grantedTo: 'تُمنح هذه الشهادة إلى',
    bodyLead: 'تشهد شركة',
    bodyCourse: 'قد أكمل مسار «رحلة الإنجليزية 60 يوماً» كاملاً،',
    bodyStats: 'كلمة، ووصل إلى مستوى',
    daysLabel: 'يوم إتمام',
    wordsLabel: 'كلمة متقنة',
    levelLabel: 'المستوى · CEFR',
    serialLabel: 'رقم الشهادة',
    issueLabel: 'تاريخ الإصدار',
    codeLabel: 'كود التحقق',
    scanHint: 'امسح للتحقق',
    sampleTitle: 'نموذج · غير موثّق',
    sampleNote: 'التحقق مازال ماشي مفعّل',
    issuerRole: 'شركة تطوير التطبيقات',
    signatureRole: 'المؤسس',
  );

  static const en = _Strings(
    courseLine: 'English Journey · 60 days',
    title: 'Certificate of Completion',
    grantedTo: 'This certificate is awarded to',
    bodyLead: 'Issued by',
    bodyCourse: 'has completed the full “60-Day English Journey”,',
    bodyStats: 'words mastered, and reached level',
    daysLabel: 'days completed',
    wordsLabel: 'words mastered',
    levelLabel: 'level · CEFR',
    serialLabel: 'Certificate no.',
    issueLabel: 'Issue date',
    codeLabel: 'Verification code',
    scanHint: 'Scan to verify',
    sampleTitle: 'Sample · unverified',
    sampleNote: 'verification is not enabled yet',
    issuerRole: 'App development company',
    signatureRole: 'Founder',
  );
}

/// صفحة شهادة إتمام المسار: A4 أفقية (نسبة 1.414)، ستايل عصري/بريميوم.
///
/// نفس الـwidget كيتستعمل فالشاشة وكيتصدر كصورة (PNG) وكصفحة PDF، إذن
/// اللي كيشوفه المتعلم هو بالضبط اللي كيتشارك.
class CertificatePage extends StatelessWidget {
  const CertificatePage({
    super.key,
    required this.data,
    this.language = CertificateLanguage.ar,
    this.qrData,
    this.signatureName = 'mouh ait mbark',
    this.issuerNameAr = 'novaPro لتطوير التطبيقات',
    this.issuerNameEn = 'novaPro App Development',
    this.verifyEnabled = CertificateConfig.verifyEnabled,
  });

  final CertificateData data;

  /// لغة الشهادة (المتعلم كيختارها).
  final CertificateLanguage language;

  /// شنو كيتحط فالـQR (افتراضيا: رابط التحقق).
  final String? qrData;
  final String signatureName;

  /// الجهة اللي كتشهد (الشركة)، ماشي التطبيق.
  final String issuerNameAr;
  final String issuerNameEn;

  /// واش نعرضو QR التحقق والختم «تم التحقق».
  ///
  /// ما كيتعرضوش حتى يكون التحقق خدام فعلاً (شوف CertificateConfig).
  final bool verifyEnabled;

  static const double aspectRatio = 1.4142; // A4 landscape

  String get _qrPayload => qrData ?? CertificateConfig.verifyUrl(_verificationCode);
  String get _verificationCode => CertificateService.verificationCodeFor(data.serial);

  bool get _isArabic => language.isArabic;

  /// السمية حسب لغة الشهادة: العربية من الحساب، الإنجليزية بالحروف اللاتينية.
  String get _learnerName =>
      _isArabic ? data.learnerName : data.learnerNameLatin;
  _Strings get _t => _isArabic ? _Strings.ar : _Strings.en;
  String get _issuer => _isArabic ? issuerNameAr : issuerNameEn;
  String get _fontFamily => AppTypography.fontLatin;

  TextStyle _style(
    TextStyle base, {
    required Color color,
    required double size,
    FontWeight? weight,
    double? height,
    double? letterSpacing,
  }) {
    return base.copyWith(
      color: color,
      fontSize: size,
      fontWeight: weight,
      // ارتفاع السطر صريح: الشهادة ما كتاخدش metrics ديال ثيم التطبيق
      // (Cairo أعرض/أطول)، وإلا المحتوى كيتجاوز A4.
      height: height ?? 1.2,
      letterSpacing: letterSpacing ?? 0,
      fontFamily: _fontFamily,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: language.textDirection,
      child: AspectRatio(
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
                  PositionedDirectional(
                    // الزاوية كتكون فالمقابل ديال اللوجو: يسار بالعربية، يمين
                    // بالإنجليزية.
                    end: 0,
                    top: 0,
                    child: SizedBox(
                      width: 310 * unit,
                      height: 210 * unit,
                      child: CustomPaint(
                        painter: _CornerWedgePainter(
                          color: AppColors.certificateInk,
                          mirrored: !_isArabic,
                        ),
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
                    padding: EdgeInsetsDirectional.fromSTEB(
                      64 * unit,
                      52 * unit,
                      64 * unit,
                      62 * unit,
                    ),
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
      ),
    );
  }

  /// هيدر: BeFahm فوق فالبداية (يمين بالعربية / يسار بالإنجليزية).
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
              _t.courseLine,
              style: _style(
                AppTypography.caption,
                color: AppColors.certificateInkSoft,
                size: 11 * unit,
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
        // سطر واحد دايماً: إلا كان الخط أعرض من المساحة كيتصغّر بدل ما يتقسم.
        FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.center,
          child: Text(
            _t.title,
            maxLines: 1,
            textAlign: TextAlign.center,
            style: _style(
              AppTypography.title,
              color: AppColors.certificateInk,
              size: _isArabic ? 56 * unit : 46 * unit,
              weight: FontWeight.w900,
              height: 1.05,
              letterSpacing: _isArabic ? -1.2 * unit : -0.6 * unit,
            ),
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
          _t.grantedTo,
          textAlign: TextAlign.center,
          style: _style(
            AppTypography.body,
            color: AppColors.certificateInkSoft,
            size: 13.5 * unit,
          ),
        ),
        SizedBox(height: 6 * unit),
        FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.center,
          child: Text(
            _learnerName,
            maxLines: 1,
            textAlign: TextAlign.center,
            style: _style(
              AppTypography.title,
              color: AppColors.primary,
              size: 38 * unit,
              weight: FontWeight.w900,
            ),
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
        if (_isArabic) ...[
          Text('${_t.bodyLead} $_issuer', textAlign: TextAlign.center, style: _paragraphStyle(unit)),
          Text('بأن السيد $_learnerName ${_t.bodyCourse}', textAlign: TextAlign.center, style: _paragraphStyle(unit)),
          Text(
            'وأتقن ${data.wordsMastered} ${_t.bodyStats} ${data.levelCode} حسب تقييم المنصة، متوافق مع CEFR.',
            textAlign: TextAlign.center,
            style: _paragraphStyle(unit),
          ),
        ] else ...[
          Text('${_t.bodyLead} $_issuer', textAlign: TextAlign.center, style: _paragraphStyle(unit)),
          Text('$_learnerName ${_t.bodyCourse}', textAlign: TextAlign.center, style: _paragraphStyle(unit)),
          Text(
            '${data.wordsMastered} ${_t.bodyStats} ${data.levelCode} according to the platform’s assessment, aligned with CEFR.',
            textAlign: TextAlign.center,
            style: _paragraphStyle(unit),
          ),
        ],
      ],
    );
  }

  TextStyle _paragraphStyle(double unit) {
    return _style(
      AppTypography.body,
      color: AppColors.certificateInkSoft,
      size: 14 * unit,
      height: 1.65,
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
          _stat('${data.completedDays}', _t.daysLabel, unit),
          _statDivider(unit),
          _stat('${data.wordsMastered}', _t.wordsLabel, unit),
          _statDivider(unit),
          _stat(data.levelCode, _t.levelLabel, unit),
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
          style: _style(
            AppTypography.title,
            color: AppColors.certificateInk,
            size: 30 * unit,
            weight: FontWeight.w900,
          ),
        ),
        SizedBox(height: 2 * unit),
        Text(
          label,
          style: _style(
            AppTypography.caption,
            color: AppColors.certificateInkSoft,
            size: 11 * unit,
          ),
        ),
      ],
    );
  }

  /// تحت: التوقيع فالبداية (يمين بالعربية)، الحقول فالوسط، الـQR فالنهاية.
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
          _t.issuerRole,
          style: _style(
            AppTypography.caption,
            color: AppColors.certificateInkSoft,
            size: 10 * unit,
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
          style: _style(
            AppTypography.body,
            color: AppColors.certificateInk,
            size: 15 * unit,
            weight: FontWeight.w800,
          ),
        ),
        SizedBox(height: 1 * unit),
        Text(
          _t.signatureRole,
          style: _style(
            AppTypography.caption,
            color: AppColors.certificateInkSoft,
            size: 10.5 * unit,
          ),
        ),
      ],
    );
  }

  Widget _fieldsColumn(double unit) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _field(_t.serialLabel, data.serial, unit),
        SizedBox(height: 6 * unit),
        _field(_t.issueLabel, data.dateLabel, unit),
        if (verifyEnabled) ...[
          SizedBox(height: 6 * unit),
          _field(_t.codeLabel, _verificationCode, unit),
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
          style: _style(
            AppTypography.caption,
            color: AppColors.certificateInkSoft,
            size: 11 * unit,
          ),
        ),
        SizedBox(width: 6 * unit),
        Text(
          value,
          textDirection: TextDirection.ltr,
          style: _style(
            AppTypography.body,
            color: AppColors.certificateInk,
            size: 12.5 * unit,
            weight: FontWeight.w700,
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
          _t.sampleTitle,
          style: _style(
            AppTypography.caption,
            color: AppColors.certificateInkSoft,
            size: 10 * unit,
            weight: FontWeight.w700,
            letterSpacing: 0.6 * unit,
          ),
        ),
        SizedBox(height: 2 * unit),
        Text(
          _t.sampleNote,
          style: _style(
            AppTypography.caption,
            color: AppColors.certificateInkSoft,
            size: 9 * unit,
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
          _t.scanHint,
          style: _style(
            AppTypography.caption,
            color: AppColors.certificateInkSoft,
            size: 9.5 * unit,
          ),
        ),
        Text(
          _verificationCode,
          textDirection: TextDirection.ltr,
          style: _style(
            AppTypography.caption,
            color: AppColors.certificateInkSoft,
            size: 9.5 * unit,
            weight: FontWeight.w800,
          ),
        ),
      ],
    );
  }
}

/// مثلث كحلي فالزاوية (طابع عصري).
class _CornerWedgePainter extends CustomPainter {
  const _CornerWedgePainter({required this.color, this.mirrored = false});

  final Color color;
  final bool mirrored;

  @override
  void paint(Canvas canvas, Size size) {
    final path = Path();
    if (mirrored) {
      path
        ..moveTo(size.width, 0)
        ..lineTo(0, 0)
        ..lineTo(size.width, size.height);
    } else {
      path
        ..moveTo(0, 0)
        ..lineTo(size.width, 0)
        ..lineTo(0, size.height);
    }
    path.close();
    canvas.drawPath(path, Paint()..color = color);
  }

  @override
  bool shouldRepaint(covariant _CornerWedgePainter oldDelegate) =>
      oldDelegate.color != color || oldDelegate.mirrored != mirrored;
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
