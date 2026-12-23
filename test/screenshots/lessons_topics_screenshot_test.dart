import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../lib/data/datasources/local/drift/app_database.dart';
import '../../lib/data/providers/database_provider.dart';

import '../../lib/core/theme/app_theme.dart';
import '../../lib/presentation/providers/navigation_provider.dart';
import '../../lib/presentation/screens/lessons_topics_screen.dart';
import '../../lib/presentation/screens/main_shell_screen.dart';

/// render ديال «مسار الدروس اليومية» بلا شيبات المواضيع + شاشة المواضيع
/// الجديدة، فشاشة طويلة وفشاشة قصيرة (باش نتأكدو ما كاين حتى تقصان).
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    await _loadFont('Cairo', const ['assets/fonts/Cairo-Regular.ttf', 'assets/fonts/Cairo-Bold.ttf']);
    await _loadFont('NotoSansIPA', const ['assets/fonts/NotoSansIPA-Regular.ttf']);
    await _loadFont('MaterialIcons', const [], fromSdk: true);
  });

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    // قاعدة بيانات فالميموري: بلا path_provider وبلا شي ملف على الديسك.
    DatabaseManager.resetForTesting();
    DatabaseManager.instance.setDatabaseForTesting(AppDatabase(NativeDatabase.memory()));
  });

  tearDown(() async {
    await DatabaseManager.instance.close();
    DatabaseManager.resetForTesting();
  });

  testWidgets('lessons tab on a tall phone', (tester) async {
    await _pumpAt(tester, const Size(411, 891));
    final key = await _pumpShell(tester);
    await _capture(tester, key, 'lessons_tab_tall');
  });

  testWidgets('plan tab (home) on a phone', (tester) async {
    await _pumpAt(tester, const Size(411, 891));
    final key = await _pumpShell(tester, tab: MainTab.plan);
    expect(tester.takeException(), isNull);
    await _capture(tester, key, 'home_plan_tab');
  });

  testWidgets('lessons tab on a short phone — no overflow', (tester) async {
    await _pumpAt(tester, const Size(360, 640));
    final key = await _pumpShell(tester);
    // overflow كيرمي exception فاش كيترسم — هاد السطر كيتأكد ما كاين والو.
    expect(tester.takeException(), isNull);
    await _capture(tester, key, 'lessons_tab_short');
  });

  testWidgets('topics screen on a short phone', (tester) async {
    await _pumpAt(tester, const Size(360, 640));
    final key = GlobalKey();
    await tester.runAsync(() async {
      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            debugShowCheckedModeBanner: false,
            theme: AppTheme.darkTheme,
            builder: (context, child) => RepaintBoundary(key: key, child: child!),
            home: const Directionality(
              textDirection: TextDirection.rtl,
              child: LessonsTopicsScreen(),
            ),
          ),
        ),
      );
      await Future<void>.delayed(const Duration(milliseconds: 400));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 200));
    });
    expect(tester.takeException(), isNull);
    await _capture(tester, key, 'lessons_topics_short');
  });
}

Future<void> _pumpAt(WidgetTester tester, Size logicalSize) async {
  tester.view.physicalSize = logicalSize * 2.0;
  tester.view.devicePixelRatio = 2.0;
  addTearDown(tester.view.reset);
}

Future<GlobalKey> _pumpShell(WidgetTester tester, {MainTab tab = MainTab.lessons}) async {
  final key = GlobalKey();
  await tester.runAsync(() async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          activeTabProvider.overrideWith((ref) => tab),
        ],
        child: MaterialApp(
          debugShowCheckedModeBanner: false,
          theme: AppTheme.darkTheme,
          builder: (context, child) => RepaintBoundary(key: key, child: child!),
          home: const Directionality(
            textDirection: TextDirection.rtl,
            child: MainShellScreen(),
          ),
        ),
      ),
    );
    await Future<void>.delayed(const Duration(milliseconds: 900));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
  });
  return key;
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
