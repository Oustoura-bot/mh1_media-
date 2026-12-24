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

import '../../lib/core/services/local_session_service.dart';
import '../../lib/core/theme/app_theme.dart';
import '../../lib/data/datasources/local/drift/app_database.dart';
import '../../lib/data/providers/database_provider.dart';
import '../../lib/domain/models/session_models.dart';
import '../../lib/presentation/providers/session_provider.dart';
import '../../lib/presentation/screens/profile_screen.dart';

/// جلسة مسجلة فبها الاسم اللاتيني معمور، باش الصورة توري فين كيبان الحقل.
class _SeededSession extends SessionNotifier {
  _SeededSession() : super(LocalSessionService()) {
    state = ActiveUserSession(
      status: LocalSessionStatus.localUser,
      profile: LocalUserProfile(
        userId: 'u_shot',
        displayName: 'موح ايت مبارك',
        latinName: 'mouh ait mbark',
        email: 'sidimohsidimoh855@gmail.com',
        createdAt: DateTime(2026, 1, 1),
        lastActiveAt: DateTime(2026, 12, 22),
        streakDays: 21,
        xpPoints: 1840,
        placementCompleted: true,
      ),
    );
  }

  @override
  Future<void> init() async {}
}

/// render ديال الملف الشخصي: فين كيبان حقل «الاسم باللاتينية».
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    await _loadFont('Tajawal', const ['assets/fonts/Tajawal-Regular.ttf', 'assets/fonts/Tajawal-Bold.ttf']);
    await _loadFont('MaterialIcons', const ['MaterialIcons'], fromSdk: true);
  });

  setUp(() {
    SharedPreferences.setMockInitialValues({
      'ej60_session_status': 'localUser',
      'ej60_current_user_id': 'u_shot',
      'ej60_active_user_id': 'u_shot',
    });
  });

  testWidgets('profile screen shows the Latin name field', (tester) async {
    DatabaseManager.resetForTesting();
    DatabaseManager.instance.setDatabaseForTesting(AppDatabase(NativeDatabase.memory()));

    tester.view.physicalSize = const Size(1080, 3000);
    tester.view.devicePixelRatio = 2.6;
    addTearDown(tester.view.reset);

    final boundaryKey = GlobalKey();

    await tester.runAsync(() async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [sessionProvider.overrideWith((ref) => _SeededSession())],
          child: RepaintBoundary(
            key: boundaryKey,
            child: MaterialApp(
              debugShowCheckedModeBanner: false,
              theme: AppTheme.darkTheme,
              home: const Directionality(
                textDirection: TextDirection.rtl,
                child: ProfileScreen(),
              ),
            ),
          ),
        ),
      );
      await Future<void>.delayed(const Duration(milliseconds: 400));
      await tester.pump();
    });

    expect(find.text('الاسم باللاتينية'), findsOneWidget);
    expect(find.text('mouh ait mbark'), findsOneWidget);
    expect(find.text('كيفاش يبان اسمك فالشهادة الإنجليزية'), findsOneWidget);

    late Uint8List bytes;
    await tester.runAsync(() async {
      final boundary = boundaryKey.currentContext!.findRenderObject() as RenderRepaintBoundary;
      final image = await boundary.toImage(pixelRatio: 2.0);
      final data = await image.toByteData(format: ui.ImageByteFormat.png);
      bytes = Uint8List.view(data!.buffer);
    });

    final dir = Directory('build/screenshots')..createSync(recursive: true);
    File('${dir.path}/profile_screen.png').writeAsBytesSync(bytes);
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
