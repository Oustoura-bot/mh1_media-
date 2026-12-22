import 'dart:io';
import 'dart:ui' as ui;

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../lib/core/services/connectivity_service.dart';
import '../../lib/core/theme/app_theme.dart';
import '../../lib/data/datasources/local/drift/app_database.dart';
import '../../lib/data/providers/database_provider.dart';
import '../../lib/presentation/providers/network_status_provider.dart';
import '../../lib/presentation/screens/main_shell_screen.dart';
import '../../lib/presentation/widgets/whatsapp_channel_dialog.dart';

/// render حقيقي لنافذة قناة واتساب فوق الشاشة الرئيسية الحقيقية (MainShellScreen)
/// على 360x800 و411x891. قاعدة البيانات كتبدّل بواحدة فالميموري (نفس طريقة باقي
/// اختبارات الصور)، فالشاشة كتخدم بلا path_provider.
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
    testWidgets('whatsapp channel dialog over home on ${entry.key}', (tester) async {
      DatabaseManager.resetForTesting();
      DatabaseManager.instance.setDatabaseForTesting(AppDatabase(NativeDatabase.memory()));

      tester.view.physicalSize = entry.value * 2.0;
      tester.view.devicePixelRatio = 2.0;
      addTearDown(tester.view.reset);

      final key = GlobalKey();
      final navKey = GlobalKey<NavigatorState>();

      await tester.runAsync(() async {
        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              connectivityServiceProvider.overrideWithValue(
                ConnectivityService.withProbe(({required timeout}) async => false),
              ),
              networkStatusProvider.overrideWith(
                (ref) => NetworkStatusNotifier(
                  connectivityService: ConnectivityService.withProbe(
                    ({required timeout}) async => false,
                  ),
                  autoCheck: false,
                ),
              ),
            ],
            child: MaterialApp(
              debugShowCheckedModeBanner: false,
              theme: AppTheme.darkTheme,
              navigatorKey: navKey,
              builder: (context, child) => RepaintBoundary(key: key, child: child!),
              home: const Directionality(
                textDirection: TextDirection.rtl,
                child: MainShellScreen(),
              ),
            ),
          ),
        );
        await Future<void>.delayed(const Duration(milliseconds: 900));
      });
      await tester.pumpAndSettle();

      // 1) الشاشة الرئيسية الحقيقية
      await _capture(tester, key, 'home_${entry.key}');

      // 2) النافذة فوقها
      showWhatsappChannelDialog(navKey.currentContext!);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      await _capture(tester, key, 'whatsapp_dialog_${entry.key}');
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
