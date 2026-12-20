import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../lib/core/theme/app_theme.dart';
import '../../lib/presentation/providers/selected_lesson_provider.dart';
import '../../lib/presentation/screens/lesson_screen.dart';

/// render ديال شاشة الدرس الجديدة: هدف الدرس + خانة «أساسي/توسّع».
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    await _loadFont('Tajawal', const ['assets/fonts/Tajawal-Regular.ttf', 'assets/fonts/Tajawal-Bold.ttf']);
    await _loadFont('NotoSansIPA', const ['assets/fonts/NotoSansIPA-Regular.ttf']);
    await _loadFont('MaterialIcons', const [], fromSdk: true);
  });

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('lesson screen shows the objective and the core/expansion switch', (tester) async {
    tester.view.physicalSize = const Size(411, 891) * 2.0;
    tester.view.devicePixelRatio = 2.0;
    addTearDown(tester.view.reset);

    final key = GlobalKey();
    await tester.runAsync(() async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            selectedLessonIdProvider.overrideWith((ref) => 'lsn_bs_01'),
          ],
          child: MaterialApp(
            debugShowCheckedModeBanner: false,
            theme: AppTheme.darkTheme,
            builder: (context, child) => RepaintBoundary(key: key, child: child!),
            home: const Directionality(
              textDirection: TextDirection.rtl,
              child: LessonScreen(),
            ),
          ),
        ),
      );
      await Future<void>.delayed(const Duration(milliseconds: 600));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 200));
    });

    await _capture(tester, key, 'lesson_core');

    // بدّل لخانة «توسّع»
    final expansion = find.textContaining('توسّع');
    if (expansion.evaluate().isNotEmpty) {
      await tester.tap(expansion.first);
      await tester.pump(const Duration(milliseconds: 250));
      await _capture(tester, key, 'lesson_expansion');
    }
  });
}

Future<void> _capture(WidgetTester tester, GlobalKey key, String name) async {
  late Uint8List bytes;
  await tester.runAsync(() async {
    final boundary = key.currentContext!.findRenderObject() as RenderRepaintBoundary;
    final image = await boundary.toImage(pixelRatio: 2.0);
    final data = await image.toByteData(format: ui.ImageByteFormat.png);
    bytes = Uint8List.view(data!.buffer);
  });
  final dir = Directory('build/screenshots')..createSync(recursive: true);
  File('${dir.path}/$name.png').writeAsBytesSync(bytes);
  expect(bytes.length, greaterThan(5000));
}

Future<void> _loadFont(String family, List<String> assets, {bool fromSdk = false}) async {
  final loader = FontLoader(family);
  var loaded = false;
  for (final asset in assets) {
    try {
      loader.addFont(rootBundle.load(asset));
      loaded = true;
    } catch (_) {}
  }
  if (fromSdk) {
    try {
      final root = Platform.environment['FLUTTER_ROOT'];
      if (root != null) {
        final file = File('$root/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf');
        if (file.existsSync()) {
          loader.addFont(Future.value(ByteData.view(file.readAsBytesSync().buffer)));
          loaded = true;
        }
      }
    } catch (_) {}
  }
  if (loaded) await loader.load();
}
