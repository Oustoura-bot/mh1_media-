import 'dart:io' show ZLibEncoder;
import 'dart:typed_data';

/// كاتب PDF صغير: صفحة وحدة A4 أفقية فيها صورة (الشهادة) كاملة.
///
/// علاش ماشي مكتبة: `pdf` كتطلب نسخة `archive` قديمة والتطبيق كيستعمل
/// `archive ^4`. هاد الكود كيكتب الـPDF بوحدو (بلا أي مكتبة زايدة) وكيدير
/// نفس الحاجة: صورة وحدة فصفحة A4 أفقية بلا هوامش.
class CertificatePdf {
  const CertificatePdf._();

  /// A4 landscape بالنقاط (72dpi).
  static const double pageWidth = 842;
  static const double pageHeight = 595;

  /// كيبني PDF من صورة خام (RGBA) بحجم [width]×[height].
  static Uint8List fromRgba({
    required Uint8List rgba,
    required int width,
    required int height,
  }) {
    final rgb = _rgbaToRgb(rgba);
    final compressed = Uint8List.fromList(ZLibEncoder().convert(rgb));

    final builder = BytesBuilder(copy: false);
    final offsets = <int>[];

    void write(String text) => builder.add(text.codeUnits);
    void objectStart() {
      offsets.add(builder.length);
    }

    write('%PDF-1.4\n');

    objectStart();
    write('1 0 obj\n<< /Type /Catalog /Pages 2 0 R >>\nendobj\n');

    objectStart();
    write('2 0 obj\n<< /Type /Pages /Kids [3 0 R] /Count 1 >>\nendobj\n');

    objectStart();
    write(
      '3 0 obj\n<< /Type /Page /Parent 2 0 R '
      '/MediaBox [0 0 ${pageWidth.toStringAsFixed(0)} ${pageHeight.toStringAsFixed(0)}] '
      '/Resources << /XObject << /Im0 4 0 R >> >> /Contents 5 0 R >>\nendobj\n',
    );

    objectStart();
    write(
      '4 0 obj\n<< /Type /XObject /Subtype /Image '
      '/Width $width /Height $height /ColorSpace /DeviceRGB /BitsPerComponent 8 '
      '/Filter /FlateDecode /Length ${compressed.length} >>\nstream\n',
    );
    builder.add(compressed);
    write('\nendstream\nendobj\n');

    // نرسمو الصورة باش تدخل كاملة وسط الصفحة (بلا تشويه).
    final scale = _fitScale(width.toDouble(), height.toDouble());
    final drawWidth = width * scale;
    final drawHeight = height * scale;
    final x = (pageWidth - drawWidth) / 2;
    final y = (pageHeight - drawHeight) / 2;
    final content =
        'q ${drawWidth.toStringAsFixed(2)} 0 0 ${drawHeight.toStringAsFixed(2)} '
        '${x.toStringAsFixed(2)} ${y.toStringAsFixed(2)} cm /Im0 Do Q\n';

    objectStart();
    write('5 0 obj\n<< /Length ${content.length} >>\nstream\n$content endstream\nendobj\n');

    final xrefOffset = builder.length;
    final buffer = StringBuffer();
    buffer.write('xref\n0 ${offsets.length + 1}\n');
    buffer.write('0000000000 65535 f \n');
    for (final offset in offsets) {
      buffer.write('${offset.toString().padLeft(10, '0')} 00000 n \n');
    }
    buffer.write(
      'trailer\n<< /Size ${offsets.length + 1} /Root 1 0 R >>\nstartxref\n$xrefOffset\n%%EOF\n',
    );
    builder.add(buffer.toString().codeUnits);
    return builder.takeBytes();
  }

  static double _fitScale(double width, double height) {
    final byWidth = pageWidth / width;
    final byHeight = pageHeight / height;
    return byWidth < byHeight ? byWidth : byHeight;
  }

  /// PDF ما كياخدش alpha: كنحيدو القناة الرابعة وكنخليو RGB.
  static Uint8List _rgbaToRgb(Uint8List rgba) {
    final pixels = rgba.length ~/ 4;
    final rgb = Uint8List(pixels * 3);
    for (var i = 0; i < pixels; i++) {
      final src = i * 4;
      final dst = i * 3;
      rgb[dst] = rgba[src];
      rgb[dst + 1] = rgba[src + 1];
      rgb[dst + 2] = rgba[src + 2];
    }
    return rgb;
  }
}
