import 'dart:io';
import 'dart:typed_data';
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
import '../../lib/core/services/local_session_service.dart';
import '../../lib/domain/models/session_models.dart';
import '../../lib/presentation/providers/session_provider.dart';
import '../../lib/presentation/screens/settings_privacy_screen.dart';

/// جلسة مسجلة (بحال حساب المستخدم) باش الصورة تعرض الاسم والإيميل الحقيقيين.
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

  /// الجلسة الحقيقية كتعاود تحمّل من التخزين فـinit() وكتبدل الحالة؛ هنا كنمنعوها.
  @override
  Future<void> init() async {}
}

/// render حقيقي ديال شاشة الإعدادات من التطبيق نفسه (Flutter widget test).
///
/// كيكتب الصورة فـbuild/screenshots/settings_screen.png، وCI كيرفعها كـartifact
/// باش نقدر نشوف الشكل بلا ما نبني APK.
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

  testWidgets('settings screen renders to a PNG', (tester) async {
    DatabaseManager.resetForTesting();
    DatabaseManager.instance.setDatabaseForTesting(AppDatabase(NativeDatabase.memory()));

    tester.view.physicalSize = const Size(1080, 8200);
    tester.view.devicePixelRatio = 2.6;
    addTearDown(tester.view.reset);

    final boundaryKey = GlobalKey();

    // runAsync: خلّي الـI/O الحقيقي (prefs + drift) يكمل بلا fake-async.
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

      // نخليو الشاشة تحمل الإعدادات من التخزين المحلي (prefs + DB فالميموري).
      await Future<void>.delayed(const Duration(milliseconds: 1200));
      await tester.pump();
      await Future<void>.delayed(const Duration(milliseconds: 600));
      await tester.pump();
    });

    late Uint8List bytes;
    await tester.runAsync(() async {
      final boundary =
          boundaryKey.currentContext!.findRenderObject() as RenderRepaintBoundary;
      final image = await boundary.toImage(pixelRatio: 2.0);
      final data = await image.toByteData(format: ui.ImageByteFormat.png);
      bytes = Uint8List.view(data!.buffer);
    });

    final dir = Directory('build/screenshots')..createSync(recursive: true);
    File('${dir.path}/settings_screen.png').writeAsBytesSync(bytes);
    // ignore: avoid_print
    print('screenshot written: ${dir.path}/settings_screen.png (${bytes.length} bytes)');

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
    } catch (_) {
      // خط اختياري: إلا ما كانش كنكملو بلاستو.
    }
  }
  if (loaded) {
    await loader.load();
  }
}
