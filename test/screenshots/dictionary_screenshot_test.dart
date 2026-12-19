import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../lib/core/services/connectivity_service.dart';
import '../../lib/core/theme/app_theme.dart';
import '../../lib/presentation/providers/network_status_provider.dart';
import '../../lib/presentation/screens/personal_dictionary_screen.dart';
import '../../lib/presentation/widgets/achievement_share_card.dart';
import '../../lib/core/services/achievements_engine.dart';

/// renders حقيقية: قاموس الكلمات الصعيبة + بطاقة المشاركة.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    await _loadFont('Tajawal', const ['assets/fonts/Tajawal-Regular.ttf', 'assets/fonts/Tajawal-Bold.ttf']);
    await _loadFont('MaterialIcons', const ['fonts/MaterialIcons-Regular.otf'], fromSdk: true);
  });

  setUp(() {
    SharedPreferences.setMockInitialValues({
      'weak_words_v1':
          '[{"en":"delay","ar":"تأخير","wrong":3,"streak":1},{"en":"boarding pass","ar":"بطاقة الصعود","wrong":2,"streak":0},{"en":"aisle seat","ar":"مقعد فالممر","wrong":1,"streak":2}]',
    });
  });

  testWidgets('personal dictionary renders', (tester) async {
    tester.view.physicalSize = const Size(1080, 3000);
    tester.view.devicePixelRatio = 2.6;
    addTearDown(tester.view.reset);

    final key = GlobalKey();
    await tester.runAsync(() async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            connectivityServiceProvider.overrideWithValue(
              ConnectivityService.withProbe(({required timeout}) async => false),
            ),
            networkStatusProvider.overrideWith(
              (ref) => NetworkStatusNotifier(
                connectivityService:
                    ConnectivityService.withProbe(({required timeout}) async => false),
                autoCheck: false,
              ),
            ),
          ],
          child: RepaintBoundary(
            key: key,
            child: MaterialApp(
              debugShowCheckedModeBanner: false,
              theme: AppTheme.darkTheme,
              home: const Directionality(
                textDirection: TextDirection.rtl,
                child: PersonalDictionaryScreen(),
              ),
            ),
          ),
        ),
      );
      await Future<void>.delayed(const Duration(milliseconds: 600));
      await tester.pump();
    });

    await _capture(tester, key, 'dictionary');
  });

  testWidgets('share card renders', (tester) async {
    tester.view.physicalSize = const Size(900, 1300);
    tester.view.devicePixelRatio = 2.6;
    addTearDown(tester.view.reset);

    final key = GlobalKey();
    const stats = AchievementStats(
      days: [],
      goalMinutes: 15,
      totalMinutes: 420,
      currentStreak: 12,
      bestStreak: 12,
      studyDaysCount: 24,
      maxMinutesInDay: 40,
      wordsMastered: 128,
      lessonsCompleted: 24,
      comebackAt: null,
    );

    await tester.runAsync(() async {
      await tester.pumpWidget(
        RepaintBoundary(
          key: key,
          child: MaterialApp(
            debugShowCheckedModeBanner: false,
            theme: AppTheme.darkTheme,
            home: const Directionality(
              textDirection: TextDirection.rtl,
              child: Scaffold(
                backgroundColor: Color(0xFF131521),
                body: Center(
                  child: AchievementShareCard(
                    displayName: 'mouh',
                    streakDays: 12,
                    days: 24,
                    wordsMastered: 128,
                    minutes: 420,
                  ),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pump();
    });

    await _capture(tester, key, 'share_card');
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
