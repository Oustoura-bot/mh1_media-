import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../lib/core/services/before_after_service.dart';
import '../../lib/core/theme/app_theme.dart';
import '../../lib/presentation/screens/before_after_screen.dart';

/// render ديال «قبل/بعد»: بلا تسجيل، ومن بعد بتسجيل مرجعي.
Future<void> _loadIconFont() async {
  final root = Platform.environment['FLUTTER_ROOT'];
  if (root == null) return;
  final file = File('$root/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf');
  if (!file.existsSync()) return;
  final loader = FontLoader('MaterialIcons');
  loader.addFont(Future<ByteData>.value(ByteData.view(file.readAsBytesSync().buffer)));
  await loader.load();
}

Future<void> _loadFonts() async {
  for (final family in const ['Tajawal', 'NotoSansIPA']) {
    final loader = FontLoader(family);
    loader.addFont(rootBundle.load('assets/fonts/Tajawal-Regular.ttf'));
    loader.addFont(rootBundle.load('assets/fonts/Tajawal-Bold.ttf'));
    await loader.load();
  }
}

Future<void> _shot(WidgetTester tester, String name) async {
  final boundary =
      tester.renderObject<RenderRepaintBoundary>(find.byKey(const Key('shot')));
  await tester.runAsync(() async {
    final image = await boundary.toImage(pixelRatio: 2.0);
    final data = await image.toByteData(format: ui.ImageByteFormat.png);
    final file = File('build/screenshots/$name.png');
    file.parent.createSync(recursive: true);
    file.writeAsBytesSync(data!.buffer.asUint8List());
  });
}

Widget _frame() => RepaintBoundary(
      key: const Key('shot'),
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: AppTheme.darkTheme,
        home: const Directionality(
          textDirection: TextDirection.rtl,
          child: BeforeAfterScreen(),
        ),
      ),
    );

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('before/after renders empty and with a reference', (tester) async {
    await _loadFonts();
    await _loadIconFont();
    tester.view.physicalSize = const Size(430 * 3, 932 * 3);
    tester.view.devicePixelRatio = 3.0;
    addTearDown(tester.view.reset);

    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(_frame());
    await tester.pumpAndSettle();
    expect(find.text('سجل «قبل»'), findsOneWidget);
    await _shot(tester, 'before_after_empty');

    final reference = BeforeAfterTake(
      sentenceEn: 'Hello, how are you?',
      path: '/tmp/before.m4a',
      recordedAt: DateTime.now().subtract(const Duration(days: 32)),
    );
    SharedPreferences.setMockInitialValues({
      BeforeAfterService.storageKey: jsonEncode({'reference': reference.toMap()}),
    });
    await tester.pumpWidget(_frame());
    await tester.pumpAndSettle();
    expect(find.textContaining('30 يوم'), findsWidgets);
    await _shot(tester, 'before_after_timeline');
  });
}
