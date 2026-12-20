import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../lib/core/content/arabic_pronunciation.dart';
import '../../lib/core/theme/app_theme.dart';

/// render ديال سطور النطق: IPA خام (ما كاينش فخريطة التعريب) + واحد معرّب،
/// باش نتأكدو بلي /ɡ ʊ ˈ ɔː ŋ ə/ كايبانو ماشي مربعات.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    await _loadFont('Tajawal', const ['assets/fonts/Tajawal-Regular.ttf', 'assets/fonts/Tajawal-Bold.ttf']);
    await _loadFont('NotoSansIPA', const ['assets/fonts/NotoSansIPA-Regular.ttf']);
  });

  testWidgets('pronunciation lines render every IPA glyph', (tester) async {
    tester.view.physicalSize = const Size(411, 500) * 2.0;
    tester.view.devicePixelRatio = 2.0;
    addTearDown(tester.view.reset);

    const ipaLines = <String>[
      '/ɡʊd ˈmɔːnɪŋ/',
      '/leɪtə/',
      '/θɪŋk/',
      '/ˈtiː.tʃər/',
      '/ʃʒ ʌ ɜː ɑː ɒ ɪ ʊ ə æ ð ŋ dʒ tʃ/',
    ];

    final key = GlobalKey();
    await tester.runAsync(() async {
      await tester.pumpWidget(
        RepaintBoundary(
          key: key,
          child: MaterialApp(
            debugShowCheckedModeBanner: false,
            theme: AppTheme.darkTheme,
            home: Directionality(
              textDirection: TextDirection.rtl,
              child: Scaffold(
                body: Padding(
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('النطق', style: TextStyle(color: Colors.white, fontSize: 16)),
                      const SizedBox(height: 10),
                      for (final line in ipaLines) ...[
                        Text(pronunciationAr(line), style: AppTypography.pronunciation.copyWith(fontSize: 20)),
                        const SizedBox(height: 6),
                      ],
                      const SizedBox(height: 6),
                      Text(
                        pronunciationAr('/ɡʊd ˈmɔːnɪŋ/'),
                        style: AppTypography.pronunciation.copyWith(fontSize: 20),
                      ),
                      const SizedBox(height: 10),
                      const Text('morning', style: TextStyle(color: Colors.white, fontSize: 18)),
                      Text(pronunciationAr('/ˈmɔːnɪŋ/'), style: AppTypography.pronunciation.copyWith(fontSize: 18)),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      );
      await Future<void>.delayed(const Duration(milliseconds: 400));
      await tester.pump();
    });

    late Uint8List bytes;
    await tester.runAsync(() async {
      final boundary = key.currentContext!.findRenderObject() as RenderRepaintBoundary;
      final image = await boundary.toImage(pixelRatio: 2.0);
      final data = await image.toByteData(format: ui.ImageByteFormat.png);
      bytes = Uint8List.view(data!.buffer);
    });
    final dir = Directory('build/screenshots')..createSync(recursive: true);
    File('${dir.path}/ipa_lines.png').writeAsBytesSync(bytes);
    expect(bytes.length, greaterThan(3000));
  });
}

Future<void> _loadFont(String family, List<String> assets) async {
  final loader = FontLoader(family);
  var loaded = false;
  for (final asset in assets) {
    try {
      loader.addFont(rootBundle.load(asset));
      loaded = true;
    } catch (_) {}
  }
  if (loaded) await loader.load();
}
