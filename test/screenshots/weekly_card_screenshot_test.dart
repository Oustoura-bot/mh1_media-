import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../lib/core/theme/app_theme.dart';
import '../../lib/presentation/widgets/weekly_missed_words_card.dart';

/// render ديال ورقة الأسبوع: 10 كلمات غلط فيهم المتعلم.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    await _loadFont('Tajawal', const ['assets/fonts/Tajawal-Regular.ttf', 'assets/fonts/Tajawal-Bold.ttf']);
    await _loadFont('MaterialIcons', const ['fonts/MaterialIcons-Regular.otf'], fromSdk: true);
  });

  testWidgets('weekly missed words card renders to a PNG', (tester) async {
    tester.view.physicalSize = const Size(900, 1300);
    tester.view.devicePixelRatio = 2.0;
    addTearDown(tester.view.reset);

    final boundaryKey = GlobalKey();
    final words = <MissedWordEntry>[
      const MissedWordEntry(word: 'passport', meaningAr: 'جواز سفر', misses: 4),
      const MissedWordEntry(word: 'boarding pass', meaningAr: 'بطاقة الصعود', misses: 3),
      const MissedWordEntry(word: 'luggage', meaningAr: 'الأمتعة', misses: 3),
      const MissedWordEntry(word: 'delayed', meaningAr: 'متأخر', misses: 2),
      const MissedWordEntry(word: 'aisle seat', meaningAr: 'كرسي الممر', misses: 2),
      const MissedWordEntry(word: 'customs', meaningAr: 'الجمارك', misses: 2),
      const MissedWordEntry(word: 'refund', meaningAr: 'استرجاع', misses: 1),
      const MissedWordEntry(word: 'transfer', meaningAr: 'تحويل', misses: 1),
      const MissedWordEntry(word: 'terminal', meaningAr: 'المحطة', misses: 1),
      const MissedWordEntry(word: 'departure', meaningAr: 'المغادرة', misses: 1),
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
                  child: SingleChildScrollView(
                    child: WeeklyMissedWordsCard(words: words),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pump();
    });

    expect(find.text('passport'), findsOneWidget);
    expect(find.text('×4'), findsOneWidget);

    late Uint8List bytes;
    await tester.runAsync(() async {
      final boundary = boundaryKey.currentContext!.findRenderObject() as RenderRepaintBoundary;
      final image = await boundary.toImage(pixelRatio: 2.0);
      final data = await image.toByteData(format: ui.ImageByteFormat.png);
      bytes = Uint8List.view(data!.buffer);
    });

    final dir = Directory('build/screenshots')..createSync(recursive: true);
    File('${dir.path}/weekly_missed_card.png').writeAsBytesSync(bytes);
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
