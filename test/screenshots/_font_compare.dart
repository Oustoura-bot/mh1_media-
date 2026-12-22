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
import '../../lib/core/services/local_session_service.dart';
import '../../lib/core/theme/app_theme.dart';
import '../../lib/data/datasources/local/drift/app_database.dart';
import '../../lib/data/providers/database_provider.dart';
import '../../lib/domain/models/session_models.dart';
import '../../lib/presentation/providers/navigation_provider.dart';
import '../../lib/presentation/providers/network_status_provider.dart';
import '../../lib/presentation/providers/session_provider.dart';
import '../../lib/presentation/screens/main_shell_screen.dart';
import '../../lib/presentation/screens/settings_privacy_screen.dart';

/// مقارنة الفونتات: كنحمّلو كل فونت تحت سميّة العائلة اللي كيستعملها التطبيق
/// ('Tajawal')، ومن بعد كنرندرو نفس ثلاث الشاشات بنفس المقاس ونفس التخطيط.
/// هاد الملف ما كيبدلش حتى شي حاجة فالكود — غير رندر.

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

/// كيحمّل ملفات الفونت من المستودع (dart:io) تحت سميّة عائلة التطبيق.
Future<void> loadCandidateFont(List<String> files) async {
  final loader = FontLoader('Tajawal');
  var loaded = false;
  for (final f in files) {
    final file = File(f);
    if (!file.existsSync()) continue;
    loader.addFont(Future.value(ByteData.view(file.readAsBytesSync().buffer)));
    loaded = true;
  }
  if (loaded) await loader.load();
}

Future<void> loadIcons() async {
  final root = Platform.environment['FLUTTER_ROOT'];
  if (root == null) return;
  final file = File('$root/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf');
  if (!file.existsSync()) return;
  final loader = FontLoader('MaterialIcons')
    ..addFont(Future.value(ByteData.view(file.readAsBytesSync().buffer)));
  await loader.load();
}

/// الرئيسية (تبويب الخطة) + بطاقة درس (تبويب الدروس) + الإعدادات.
Future<void> renderFontComparison(WidgetTester tester, String tag) async {
  await _renderShell(tester, tag, 'home', MainTab.plan);
  await _renderShell(tester, tag, 'lesson_card', MainTab.lessons);
  await _renderSettings(tester, tag);
}

Future<void> _renderShell(WidgetTester tester, String tag, String name, MainTab tab) async {
  DatabaseManager.resetForTesting();
  DatabaseManager.instance.setDatabaseForTesting(AppDatabase(NativeDatabase.memory()));
  tester.view.physicalSize = const Size(411, 891) * 2.0;
  tester.view.devicePixelRatio = 2.0;
  addTearDown(tester.view.reset);

  final key = GlobalKey();
  await tester.runAsync(() async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [activeTabProvider.overrideWith((ref) => tab)],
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
  await _capture(tester, key, 'font_${tag}_$name');
  await DatabaseManager.instance.close();
  DatabaseManager.resetForTesting();
}

Future<void> _renderSettings(WidgetTester tester, String tag) async {
  SharedPreferences.setMockInitialValues({
    'ej60_session_status': 'localUser',
    'ej60_current_user_id': 'u_shot',
    'ej60_active_user_id': 'u_shot',
  });
  tester.view.physicalSize = const Size(411, 891) * 2.0;
  tester.view.devicePixelRatio = 2.0;
  addTearDown(tester.view.reset);

  final key = GlobalKey();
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
        child: MaterialApp(
          debugShowCheckedModeBanner: false,
          theme: AppTheme.darkTheme,
          builder: (context, child) => RepaintBoundary(key: key, child: child!),
          home: const Directionality(
            textDirection: TextDirection.rtl,
            child: SettingsPrivacyScreen(),
          ),
        ),
      ),
    );
    await Future<void>.delayed(const Duration(milliseconds: 1200));
    await tester.pump();
    await Future<void>.delayed(const Duration(milliseconds: 600));
    await tester.pump();
  });
  await _capture(tester, key, 'font_${tag}_settings');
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
