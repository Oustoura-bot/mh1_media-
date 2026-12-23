import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../../lib/core/services/certificate_service.dart';
import '../../lib/core/theme/app_theme.dart';
import '../../lib/presentation/widgets/certificate_page.dart';

/// render ديال شهادة الإكمال (نفس اللي كتتصدر كصورة).
Future<void> _loadIconFont() async {
  final root = Platform.environment['FLUTTER_ROOT'];
  if (root == null) return;
  final file = File('$root/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf');
  if (!file.existsSync()) return;
  final loader = FontLoader('MaterialIcons');
  loader.addFont(Future<ByteData>.value(ByteData.view(file.readAsBytesSync().buffer)));
  await loader.load();
}

Future<void> _loadFonts() async {
  // الخط الحالي ديال التطبيق هو Cairo (التصميم B). الشهادة كتستعملو، إذن
  // خاصو يكون محمّل فالتست وإلا النص كيبان مربعات.
  final loader = FontLoader('Cairo');
  loader.addFont(rootBundle.load('assets/fonts/Cairo-Regular.ttf'));
  loader.addFont(rootBundle.load('assets/fonts/Cairo-Bold.ttf'));
  await loader.load();
}

Future<void> _shot(WidgetTester tester, String name) async {
  final boundary =
      tester.renderObject<RenderRepaintBoundary>(find.byKey(const Key('shot')));
  await tester.runAsync(() async {
    final image = await boundary.toImage(pixelRatio: 2.0);
    final data = await image.toByteData(format: ui.ImageByteFormat.png);
    final file = File('build/screenshots/$name.png');
    file.parent.createSync(recursive: true);
    file.writeAsBytesSync(data!.buffer.asUint8List());
  });
}

Future<void> _pumpCertificate(
  WidgetTester tester,
  CertificateData data, {
  required bool verifyEnabled,
  CertificateLanguage language = CertificateLanguage.ar,
}) async {
  tester.view.physicalSize = const Size(1414, 1000);
  tester.view.devicePixelRatio = 1.0;
  await tester.pumpWidget(
    RepaintBoundary(
      key: const Key('shot'),
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: AppTheme.darkTheme,
        home: Directionality(
          textDirection: TextDirection.rtl,
          child: Scaffold(
            backgroundColor: AppColors.background,
            body: Padding(
              padding: const EdgeInsets.all(16),
              child: Center(
                child: CertificatePage(
                  data: data,
                  verifyEnabled: verifyEnabled,
                  language: language,
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );
  await tester.runAsync(() async {
    final ctx = tester.element(find.byType(CertificatePage));
    await precacheImage(const AssetImage('assets/images/befahm_logo.png'), ctx);
    await precacheImage(const AssetImage('assets/images/novapro_logo.png'), ctx);
  });
  await tester.pumpAndSettle();
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('certificate page renders landscape', (tester) async {
    await _loadFonts();
    await _loadIconFont();
    // صفحة A4 أفقية: 1414x1000 (نسبة 1.414) بدقة 1x.
    tester.view.physicalSize = const Size(1414, 1000);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final data = CertificateService.build(
      learnerName: 'موح ايت مبارك',
      levelCode: 'A2',
      completedDays: 60,
      totalDays: 60,
      streakDays: 21,
      wordsMastered: 340,
      finishedAt: DateTime(2026, 12, 22),
    );

    await tester.pumpWidget(
      RepaintBoundary(
        key: const Key('shot'),
        child: MaterialApp(
          debugShowCheckedModeBanner: false,
          theme: AppTheme.darkTheme,
          home: Directionality(
            textDirection: TextDirection.rtl,
            child: Scaffold(
              backgroundColor: AppColors.background,
              body: Padding(
                padding: const EdgeInsets.all(16),
                child: Center(child: CertificatePage(data: data)),
              ),
            ),
          ),
        ),
      ),
    );
    // اللوجوهات: خاصنا نحملوهم بيدينا داخل runAsync، وإلا كيبانو خاويين
    // فالصورة (فبيئة الاختبار ما كاينش decoder خدام فالتزامن).
    await tester.runAsync(() async {
      final ctx = tester.element(find.byType(CertificatePage));
      await precacheImage(const AssetImage('assets/images/befahm_logo.png'), ctx);
      await precacheImage(const AssetImage('assets/images/novapro_logo.png'), ctx);
    });
    await tester.pumpAndSettle();
    expect(find.text('موح ايت مبارك'), findsOneWidget);
    expect(find.textContaining('BE-2026-'), findsOneWidget);
    expect(find.text('شهادة إتمام'), findsOneWidget);
    // شريط الأرقام + الختم.
    expect(find.text('60'), findsOneWidget);
    expect(find.text('340'), findsOneWidget);
    expect(find.text('A2'), findsOneWidget);
    expect(find.byType(Image), findsNWidgets(2));
    // بوابة التحقق: الافتراضي نموذج — بلا QR وبلا «تم التحقق».
    expect(find.text('نموذج · غير موثّق'), findsOneWidget);
    expect(find.text('امسح للتحقق'), findsNothing);
    expect(find.byType(QrImageView), findsNothing);
    await _shot(tester, 'certificate_page');
  });

  testWidgets('certificate page verified variant shows QR + stamp', (tester) async {
    await _loadFonts();
    await _loadIconFont();
    addTearDown(tester.view.reset);

    final data = CertificateService.build(
      learnerName: 'موح ايت مبارك',
      levelCode: 'A2',
      completedDays: 60,
      totalDays: 60,
      streakDays: 21,
      wordsMastered: 340,
      finishedAt: DateTime(2026, 12, 22),
    );

    await _pumpCertificate(tester, data, verifyEnabled: true);
    expect(find.byType(QrImageView), findsOneWidget);
    expect(find.text('امسح للتحقق'), findsOneWidget);
    expect(find.textContaining('نموذج'), findsNothing);
    await _shot(tester, 'certificate_page_verified');
  });

  testWidgets('certificate page renders in English (LTR)', (tester) async {
    await _loadFonts();
    await _loadIconFont();
    addTearDown(tester.view.reset);

    final data = CertificateService.build(
      learnerName: 'موح ايت مبارك',
      latinName: 'mouh ait mbark',
      levelCode: 'A2',
      completedDays: 60,
      totalDays: 60,
      streakDays: 21,
      wordsMastered: 340,
      finishedAt: DateTime(2026, 12, 22),
    );

    await _pumpCertificate(
      tester,
      data,
      verifyEnabled: false,
      language: CertificateLanguage.en,
    );
    expect(find.text('Certificate of Completion'), findsOneWidget);
    expect(find.text('days completed'), findsOneWidget);
    expect(find.text('words mastered'), findsOneWidget);
    expect(find.text('Founder'), findsOneWidget);
    // السمية باللاتينية وسط الجملة الإنجليزية، ماشي بالعربية (كتطلع جوج مرات:
    // السمية الكبيرة + وسط الجملة).
    expect(find.text('mouh ait mbark'), findsNWidgets(2));
    expect(find.textContaining('موح'), findsNothing);
    await _shot(tester, 'certificate_page_en');
  });
}
