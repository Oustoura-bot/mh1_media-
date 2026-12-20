import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../lib/core/services/review_schedule_service.dart';
import '../../lib/core/theme/app_theme.dart';
import '../../lib/presentation/providers/leitner_provider.dart';
import '../../lib/presentation/screens/spaced_repetition_screen.dart';

/// render ديال بطاقة النطق: تقول الكلمة، والتعرف على الجهاز كيقيّمها.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    await _loadFont('Tajawal', const ['assets/fonts/Tajawal-Regular.ttf', 'assets/fonts/Tajawal-Bold.ttf']);
    await _loadFont('MaterialIcons', const ['fonts/MaterialIcons-Regular.otf'], fromSdk: true);
  });

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('pronunciation card renders to a PNG', (tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.6;
    addTearDown(tester.view.reset);

    final boundaryKey = GlobalKey();

    await tester.runAsync(() async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            reviewScheduleServiceProvider.overrideWithValue(
              ReviewScheduleService(studiedLessons: (_) async => <String>{}),
            ),
          ],
          child: RepaintBoundary(
            key: boundaryKey,
            child: MaterialApp(
              debugShowCheckedModeBanner: false,
              theme: AppTheme.darkTheme,
              home: const Directionality(
                textDirection: TextDirection.rtl,
                child: SpacedRepetitionScreen(),
              ),
            ),
          ),
        ),
      );
      for (var i = 0; i < 8; i++) {
        await Future<void>.delayed(const Duration(milliseconds: 120));
        await tester.pump();
      }
    });

    // تشغيل وضع النطق
    final toggle = find.text('نطق');
    expect(toggle, findsOneWidget);
    await tester.tap(toggle);
    await tester.pump();

    expect(find.text('دوس على الميكروفون وقول الكلمة'), findsOneWidget);
    expect(find.textContaining('سمعنا'), findsNothing);

    late Uint8List bytes;
    await tester.runAsync(() async {
      final boundary = boundaryKey.currentContext!.findRenderObject() as RenderRepaintBoundary;
      final image = await boundary.toImage(pixelRatio: 2.0);
      final data = await image.toByteData(format: ui.ImageByteFormat.png);
      bytes = Uint8List.view(data!.buffer);
    });

    final dir = Directory('build/screenshots')..createSync(recursive: true);
    File('${dir.path}/review_pronunciation_card.png').writeAsBytesSync(bytes);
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
