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
import '../../lib/core/services/local_session_service.dart';
import '../../lib/core/theme/app_theme.dart';
import '../../lib/data/datasources/local/drift/app_database.dart';
import '../../lib/data/providers/database_provider.dart';
import '../../lib/domain/models/session_models.dart';
import '../../lib/presentation/providers/network_status_provider.dart';
import '../../lib/presentation/providers/session_provider.dart';
import '../../lib/presentation/screens/settings_privacy_screen.dart';

/// شاشة الإعدادات على مقاس حقيقي (411x891): صورة قبل، وصور من بعد ما
/// نضغطو 3 أزرار مختلفة ونسدّو النوافذ. الهدف: نشوفو الفراغ اللي فالأسفل.
class _SeededSession extends SessionNotifier {
  _SeededSession() : super(LocalSessionService()) {
    state = ActiveUserSession(
      status: LocalSessionStatus.localUser,
      profile: LocalUserProfile(
        userId: 'u_shot',
        displayName: 'mouh',
        email: 'sidimohsidimoh855@gmail.com',
        createdAt: DateTime(2026, 1, 1),
        lastActiveAt: DateTime(2026, 12, 19),
        placementCompleted: true,
      ),
    );
  }

  @override
  Future<void> init() async {}
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    await _loadFont('Tajawal', const ['assets/fonts/Tajawal-Regular.ttf', 'assets/fonts/Tajawal-Bold.ttf']);
    await _loadFont('MaterialIcons', const ['fonts/MaterialIcons-Regular.otf'], fromSdk: true);
  });

  setUp(() {
    SharedPreferences.setMockInitialValues({
      'ej60_session_status': 'localUser',
      'ej60_current_user_id': 'u_shot',
      'ej60_active_user_id': 'u_shot',
    });
  });

  testWidgets('settings spacing after tapping buttons', (tester) async {
    DatabaseManager.resetForTesting();
    DatabaseManager.instance.setDatabaseForTesting(AppDatabase(NativeDatabase.memory()));

    tester.view.physicalSize = const Size(411, 891) * 2.0;
    tester.view.devicePixelRatio = 2.0;
    addTearDown(tester.view.reset);

    final boundaryKey = GlobalKey();

    await tester.runAsync(() async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            sessionProvider.overrideWith((ref) => _SeededSession()),
            connectivityServiceProvider.overrideWithValue(
              ConnectivityService.withProbe(({required timeout}) async => true),
            ),
            networkStatusProvider.overrideWith(
              (ref) => NetworkStatusNotifier(
                connectivityService:
                    ConnectivityService.withProbe(({required timeout}) async => true),
                autoCheck: false,
              ),
            ),
          ],
          child: RepaintBoundary(
            key: boundaryKey,
            child: MaterialApp(
              debugShowCheckedModeBanner: false,
              theme: AppTheme.darkTheme,
              home: const Directionality(
                textDirection: TextDirection.rtl,
                child: SettingsPrivacyScreen(),
              ),
            ),
          ),
        ),
      );
      // أول فريم: قبل ما توصل الداتا من التخزين.
      await tester.pump();
      _logSections(tester, 'first_frame');
      await _capture(tester, boundaryKey, 'settings_spacing_00_first_frame');
      await Future<void>.delayed(const Duration(milliseconds: 1200));
      await tester.pump();
      await Future<void>.delayed(const Duration(milliseconds: 600));
      await tester.pump();
    });

    await _capture(tester, boundaryKey, 'settings_spacing_00_before');
    _logPosition(tester, 'before');
    _logSections(tester, 'loaded');

    // 1) إعادة اختبار تحديد المستوى
    await _tapAndClose(tester, boundaryKey, 'إعادة اختبار تحديد المستوى', 'settings_spacing_01_level');
    // 2) حذف جلسات الصوت
    await _tapAndClose(tester, boundaryKey, 'حذف جلسات الصوت', 'settings_spacing_02_voice');
    // 3) حذف محاولات النطق
    await _tapAndClose(tester, boundaryKey, 'حذف محاولات النطق', 'settings_spacing_03_attempts');

    // لتحت بزاف: واش كيبقى فراغ من بعد آخر كارت؟
    await tester.drag(find.byType(Scrollable).first, const Offset(0, -3000));
    await tester.pumpAndSettle();
    _logPosition(tester, 'after_drag_bottom');
    await _capture(tester, boundaryKey, 'settings_spacing_04_bottom');
  });
}

Future<void> _tapAndClose(
  WidgetTester tester,
  GlobalKey boundaryKey,
  String label,
  String name,
) async {
  final finder = find.text(label);
  await tester.scrollUntilVisible(finder, 200, scrollable: find.byType(Scrollable).first);
  await tester.pumpAndSettle();
  await tester.tap(finder, warnIfMissed: false);
  await tester.pumpAndSettle();
  await _capture(tester, boundaryKey, '${name}_open');
  // سدّ النافذة من الحاجز
  await tester.tapAt(const Offset(6, 6));
  await tester.pumpAndSettle();
  await _capture(tester, boundaryKey, '${name}_closed');
  _logPosition(tester, name);
}

/// وين كتوقع كل كارط: الفرق بين أول فريم وبعد التحميل كيبين أي كارط كتكبر.
void _logSections(WidgetTester tester, String label) {
  for (final title in <String>[
    'خطتك',
    'الصوت والعرض',
    'اختبار تحديد المستوى',
    'المزامنة والخصوصية',
    'الميكروفون وصوتك',
    'الحساب والتطبيق',
    'تسجيل الخروج',
  ]) {
    final finder = find.text(title);
    if (finder.evaluate().isEmpty) {
      // ignore: avoid_print
      print('section[$label] $title: absent');
      continue;
    }
    // ignore: avoid_print
    print('section[$label] $title: y=${tester.getTopLeft(finder.first).dy.toStringAsFixed(1)}');
  }
}

/// كنطبعو موضع السكرول والحد الأقصى: باش نشوفو واش الضغط كيخليها كتقلب
/// ولا كتخلق مساحة زايدة فالأسفل.
void _logPosition(WidgetTester tester, String label) {
  final finder = find.byType(Scrollable);
  if (finder.evaluate().isEmpty) {
    // ignore: avoid_print
    print('scroll[$label]: no scrollable');
    return;
  }
  final state = tester.state<ScrollableState>(finder.first);
  final position = state.position;
  // ignore: avoid_print
  print('scroll[$label]: pixels=${position.pixels} max=${position.maxScrollExtent} '
      'viewport=${position.viewportDimension}');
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
