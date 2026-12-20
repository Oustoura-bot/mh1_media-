import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../lib/core/theme/app_theme.dart';
import '../../lib/presentation/widgets/today_words_card.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    await _loadFont('Tajawal', const ['assets/fonts/Tajawal-Regular.ttf', 'assets/fonts/Tajawal-Bold.ttf']);
    await _loadFont('MaterialIcons', const ['fonts/MaterialIcons-Regular.otf'], fromSdk: true);
  });

  testWidgets('today words card renders to a PNG', (tester) async {
    tester.view.physicalSize = const Size(900, 800);
    tester.view.devicePixelRatio = 2.0;
    addTearDown(tester.view.reset);

    final boundaryKey = GlobalKey();
    const words = [
      TodayWordEntry(word: 'passport', meaningAr: 'جواز سفر'),
      TodayWordEntry(word: 'ticket', meaningAr: 'تذكرة'),
      TodayWordEntry(word: 'luggage', meaningAr: 'الأمتعة'),
      TodayWordEntry(word: 'gate', meaningAr: 'بوابة'),
      TodayWordEntry(word: 'boarding pass', meaningAr: 'بطاقة الصعود'),
      TodayWordEntry(word: 'delay', meaningAr: 'تأخير'),
    ];

    await tester.runAsync(() async {
      await tester.pumpWidget(
        RepaintBoundary(
          key: boundaryKey,
          child: MaterialApp(
            debugShowCheckedModeBanner: false,
            theme: AppTheme.darkTheme,
            home: Directionality(
              textDirection: TextDirection.rtl,
              child: Scaffold(
                backgroundColor: AppColors.background,
                body: Center(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: const TodayWordsCard(words: words),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pump();
    });

    expect(find.text('كلمات اليوم'), findsOneWidget);
    expect(find.text('passport'), findsOneWidget);

    late Uint8List bytes;
    await tester.runAsync(() async {
      final boundary = boundaryKey.currentContext!.findRenderObject() as RenderRepaintBoundary;
      final image = await boundary.toImage(pixelRatio: 2.0);
      final data = await image.toByteData(format: ui.ImageByteFormat.png);
      bytes = Uint8List.view(data!.buffer);
    });

    final dir = Directory('build/screenshots')..createSync(recursive: true);
    File('${dir.path}/today_words_card.png').writeAsBytesSync(bytes);
    expect(bytes.length, greaterThan(10000));
  });
}

Future<void> _loadFont(String family, List<String> assets, {bool fromSdk = false}) async {
  final loader = FontLoader(family);
  var loaded = false;
  for (final asset in assets) {
    try {
      if (fromSdk) {
        final root = Platform.environment['FLUTTER_ROOT'];
        if (root == null) continue;
        final file = File('$root/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf');
        if (!file.existsSync()) continue;
        loader.addFont(Future.value(ByteData.view(file.readAsBytesSync().buffer)));
      } else {
        loader.addFont(rootBundle.load(asset));
      }
      loaded = true;
    } catch (_) {}
  }
  if (loaded) {
    await loader.load();
  }
}
