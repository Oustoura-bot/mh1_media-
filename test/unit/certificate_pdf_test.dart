import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';

import '../../lib/core/services/certificate_pdf.dart';
import '../../lib/core/services/certificate_service.dart';

void main() {
  test('PDF: كيتكتب بترويسة صحيحة وصفحة وحدة A4 أفقية', () {
    const width = 4;
    const height = 2;
    final rgba = Uint8List(width * height * 4);
    for (var i = 0; i < width * height; i++) {
      rgba[i * 4] = 248;
      rgba[i * 4 + 1] = 152;
      rgba[i * 4 + 2] = 8;
      rgba[i * 4 + 3] = 255;
    }

    final pdf = CertificatePdf.fromRgba(rgba: rgba, width: width, height: height);
    final text = String.fromCharCodes(pdf);

    expect(text.startsWith('%PDF-1.4'), isTrue);
    expect(text.contains('/Type /Catalog'), isTrue);
    expect(text.contains('/Type /Page '), isTrue);
    expect(text.contains('/MediaBox [0 0 842 595]'), isTrue);
    expect(text.contains('/Width 4 /Height 2'), isTrue);
    expect(text.trimRight().endsWith('%%EOF'), isTrue);
    expect(text.contains('startxref'), isTrue);
    // الصورة بلا alpha: 4×2 بكسل × 3 قنوات.
    expect(text.contains('/DeviceRGB'), isTrue);
  });

  test('كود التحقق: 6 حروف/أرقام وثابت لنفس الرقم التسلسلي', () {
    final a = CertificateService.verificationCodeFor('BE-2026-1519');
    final b = CertificateService.verificationCodeFor('BE-2026-1519');
    final c = CertificateService.verificationCodeFor('BE-2026-1520');
    expect(a.length, 6);
    expect(a, b);
    expect(a == c, isFalse);
    expect(RegExp(r'^[A-Z0-9]{6}$').hasMatch(a), isTrue);
  });
}
