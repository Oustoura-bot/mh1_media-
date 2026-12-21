import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../lib/core/theme/app_theme.dart';
import '../../lib/presentation/screens/splash_screen.dart';

/// render حقيقي لهندسة السبلاش على المقاسين 360x800 و411x891، بنفس الأرقام
/// اللي كتخدم بيها الشاشة: شعار 33% فـ45% من الارتفاع، ومجموعة
/// novaPro + الأعمدة كتوقف على 5% من أسفل الشاشة.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    await _loadFont('Tajawal', const ['assets/fonts/Tajawal-Regular.ttf', 'assets/fonts/Tajawal-Bold.ttf']);
    await _loadFont('MaterialIcons', const ['fonts/MaterialIcons-Regular.otf'], fromSdk: true);
  });

  final screens = <String, Size>{
    '360x800': const Size(360, 800),
    '411x891': const Size(411, 891),
  };

  for (final entry in screens.entries) {
    testWidgets('splash renders on ${entry.key}', (tester) async {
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
            home: Scaffold(
              backgroundColor: AppColors.background,
              body: SplashLayout(
                // fade كامل، والأعمدة فوقفتين باش تبان فالصورة
                fade: const AlwaysStoppedAnimation<double>(1.0),
                bars: const AlwaysStoppedAnimation<double>(0.5),
              ),
            ),
          ),
        );
        await Future<void>.delayed(const Duration(milliseconds: 600));
        await tester.pump();
      });

      await _capture(tester, key, 'splash_${entry.key}');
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
