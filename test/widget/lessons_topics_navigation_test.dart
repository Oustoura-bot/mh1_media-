import 'dart:io';
import 'dart:typed_data';

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../lib/core/theme/app_theme.dart';
import '../../lib/data/datasources/local/drift/app_database.dart';
import '../../lib/data/providers/database_provider.dart';
import '../../lib/presentation/providers/navigation_provider.dart';
import '../../lib/presentation/providers/selected_lessons_topic_provider.dart';
import '../../lib/presentation/screens/lessons_topics_screen.dart';
import '../../lib/presentation/screens/main_shell_screen.dart';

/// زر «المواضيع» فشاشة الدروس كيفتح شاشة المواضيع، والاختيار كيرجع
/// لشاشة الدروس بلائحة مصفّاة.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    await _loadFont('Tajawal', const [
      'assets/fonts/Tajawal-Regular.ttf',
      'assets/fonts/Tajawal-Bold.ttf',
    ]);
    await _loadFont(
        'NotoSansIPA', const ['assets/fonts/NotoSansIPA-Regular.ttf']);
    await _loadFont('MaterialIcons', const [], fromSdk: true);
  });

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    DatabaseManager.resetForTesting();
    DatabaseManager.instance
        .setDatabaseForTesting(AppDatabase(NativeDatabase.memory()));
  });

  tearDown(() async {
    await DatabaseManager.instance.close();
    DatabaseManager.resetForTesting();
  });

  testWidgets('زر المواضيع كيوصل لشاشة المواضيع والاختيار كيرجع للدروس',
      (tester) async {
    tester.view.physicalSize = const Size(360, 640) * 2.0;
    tester.view.devicePixelRatio = 2.0;
    addTearDown(tester.view.reset);

    final router = GoRouter(
      initialLocation: '/',
      routes: [
        GoRoute(
            path: '/', builder: (context, state) => const MainShellScreen()),
        GoRoute(
          path: '/lessons-topics',
          builder: (context, state) => const LessonsTopicsScreen(),
        ),
      ],
    );

    final container = ProviderContainer(
      overrides: [activeTabProvider.overrideWith((ref) => MainTab.lessons)],
    );
    addTearDown(container.dispose);

    await tester.runAsync(() async {
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp.router(
            debugShowCheckedModeBanner: false,
            theme: AppTheme.darkTheme,
            routerConfig: router,
            builder: (context, child) =>
                Directionality(textDirection: TextDirection.rtl, child: child!),
          ),
        ),
      );
      await Future<void>.delayed(const Duration(milliseconds: 600));
      await tester.pump();
    });

    expect(find.text('المواضيع: الكل'), findsOneWidget);

    await tester.tap(find.text('المواضيع: الكل'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    // حنا دابا فشاشة المواضيع
    expect(find.text('كرة القدم والرياضة'), findsOneWidget);

    await tester.tap(find.text('كرة القدم والرياضة'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    expect(container.read(selectedLessonsTopicProvider), 'football');
    expect(find.text('المواضيع: كرة القدم والرياضة'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}

Future<void> _loadFont(String family, List<String> assets,
    {bool fromSdk = false}) async {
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
        final file = File(
            '$root/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf');
        if (file.existsSync()) {
          loader.addFont(
              Future.value(ByteData.view(file.readAsBytesSync().buffer)));
          loaded = true;
        }
      }
    } catch (_) {}
  }
  if (loaded) await loader.load();
}
