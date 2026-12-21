import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../lib/core/theme/app_theme.dart';
import '../../lib/presentation/screens/about_screen.dart';

/// render حقيقي لصفحة «حول التطبيق» على المقاسين 360x800 و411x891:
/// 1) القائمة، 2) نافذة المطورين محلولة، 3) الحالة بعد ما كتسدّ النافذة.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    await _loadFont('Tajawal', const ['assets/fonts/Tajawal-Regular.ttf', 'assets/fonts/Tajawal-Bold.ttf']);
    await _loadFont('MaterialIcons', const ['fonts/MaterialIcons-Regular.otf'], fromSdk: true);
  });

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  final screens = <String, Size>{
    '360x800': const Size(360, 800),
    '411x891': const Size(411, 891),
  };

  for (final entry in screens.entries) {
    testWidgets('about renders on ${entry.key}', (tester) async {
      tester.view.physicalSize = entry.value * 2.0;
      tester.view.devicePixelRatio = 2.0;
      addTearDown(tester.view.reset);

      final key = GlobalKey();
      await tester.runAsync(() async {
        await tester.pumpWidget(
          MaterialApp(
            debugShowCheckedModeBanner: false,
            theme: AppTheme.darkTheme,
            builder: (context, child) => RepaintBoundary(key: key, child: child!),
            home: const Directionality(
              textDirection: TextDirection.rtl,
              child: AboutScreen(),
            ),
          ),
        );
        await Future<void>.delayed(const Duration(milliseconds: 400));
        await tester.pump();
      });

      // 1) القائمة وحدها
      await _capture(tester, key, 'about_${entry.key}');

      // 2) نافذة معلومات المطورين محلولة فوق شاشة خاوية (بلا تراكم)
      await tester.tap(find.text('معلومات جميع مطورين التطبيق'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      await _capture(tester, key, 'developers_${entry.key}');

      // 3) بعد ما كتسدّ النافذة: القائمة كترجع
      await tester.tapAt(const Offset(6, 6));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      await _capture(tester, key, 'about_after_close_${entry.key}');
    });
  }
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
