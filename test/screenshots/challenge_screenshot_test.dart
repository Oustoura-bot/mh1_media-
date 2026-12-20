import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../lib/core/services/connectivity_service.dart';
import '../../lib/core/services/supabase_auth_client.dart';
import '../../lib/core/theme/app_theme.dart';
import '../../lib/data/repositories/challenge_cache.dart';
import '../../lib/data/repositories/challenge_hub.dart';
import '../../lib/data/repositories/challenge_service.dart';
import '../../lib/presentation/providers/challenge_provider.dart';
import '../../lib/presentation/providers/network_status_provider.dart';
import '../../lib/presentation/screens/challenge_screen.dart';

/// render حقيقي ديال شاشة التحدي بعد ما كيتصاوب التحدي وكتبان اللوحة.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    await _loadFont('Tajawal', const ['assets/fonts/Tajawal-Regular.ttf', 'assets/fonts/Tajawal-Bold.ttf']);
    await _loadFont('MaterialIcons', const ['fonts/MaterialIcons-Regular.otf'], fromSdk: true);
  });

  ChallengeHub buildHub() => ChallengeHub(
        service: ChallengeService(
          baseUrl: 'https://project.supabase.co',
          anonKey: 'anon',
          httpFn: (uri, method, headers, body, timeout) async {
            final url = uri.toString();
            if (url.contains('create_challenge')) {
              return (
                statusCode: 200,
                body: jsonEncode([
                  {'id': 'c1', 'code': 'QK7M2P', 'created_by': 'user-1'}
                ]),
              );
            }
            if (url.contains('set_challenge_minutes')) {
              return (statusCode: 204, body: '');
            }
            if (url.contains('/challenge_minutes')) {
              return (
                statusCode: 200,
                body: jsonEncode([
                  {'user_id': 'user-1', 'minutes': 45},
                  {'user_id': 'user-2', 'minutes': 30},
                ]),
              );
            }
            return (
              statusCode: 200,
              body: jsonEncode([
                {'user_id': 'user-1', 'display_name': 'موح'},
                {'user_id': 'user-2', 'display_name': 'صاحب'},
              ]),
            );
          },
        ),
        cache: ChallengeCache(),
        loadAccount: () async => const SupabaseAccount(
          userId: 'user-1',
          email: '',
          accessToken: 'token-1',
          refreshToken: 'refresh-1',
        ),
        saveAccount: (account) async {},
        loadDisplayName: () async => 'موح',
        loadWeekMinutes: () async => 45,
      );

  Widget wrap(ChallengeHub hub, Key key) => ProviderScope(
        overrides: [
          challengeHubProvider.overrideWithValue(hub),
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
              child: ChallengeScreen(),
            ),
          ),
        ),
      );

  testWidgets('challenge screen renders the code and the weekly board', (tester) async {
    SharedPreferences.setMockInitialValues({
      'befahm_challenge_active': jsonEncode({
        'id': 'c1',
        'code': 'QK7M2P',
        'joinedAt': '2026-12-19T10:00:00.000',
      }),
    });
    tester.view.physicalSize = const Size(1080, 3000);
    tester.view.devicePixelRatio = 2.6;
    addTearDown(tester.view.reset);

    final hub = buildHub();

    final key = GlobalKey();
    await tester.runAsync(() async {
      await tester.pumpWidget(wrap(hub, key));
      await Future<void>.delayed(const Duration(milliseconds: 400));
      await tester.pump();
    });

    expect(find.text('QK7M2P'), findsOneWidget);
    expect(find.text('45 دقيقة'), findsOneWidget);
    expect(find.text('صاحب'), findsOneWidget);
    expect(find.textContaining('خاصك تكون داخل بحساب'), findsNothing);

    late Uint8List bytes;
    await tester.runAsync(() async {
      final boundary = key.currentContext!.findRenderObject() as RenderRepaintBoundary;
      final image = await boundary.toImage(pixelRatio: 2.0);
      final data = await image.toByteData(format: ui.ImageByteFormat.png);
      bytes = Uint8List.view(data!.buffer);
    });
    final dir = Directory('build/screenshots')..createSync(recursive: true);
    File('${dir.path}/challenge.png').writeAsBytesSync(bytes);
    expect(bytes.length, greaterThan(5000));
  });

  testWidgets('tapping create makes a challenge without any signup', (tester) async {
    SharedPreferences.setMockInitialValues({});
    tester.view.physicalSize = const Size(1080, 3000);
    tester.view.devicePixelRatio = 2.6;
    addTearDown(tester.view.reset);

    final key = GlobalKey();
    await tester.pumpWidget(wrap(buildHub(), key));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));

    await tester.tap(find.text('صاوب تحدي جديد'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));
    await tester.pump(const Duration(milliseconds: 50));

    expect(find.text('QK7M2P'), findsOneWidget);
    expect(find.text('تصاوب التحدي. صيفط الكود لصاحبك.'), findsOneWidget);
    expect(find.textContaining('خاصك تكون داخل بحساب'), findsNothing);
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
    } catch (_) {}
  }
  if (loaded) {
    await loader.load();
  }
}
