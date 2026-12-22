import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../lib/core/theme/app_theme.dart';
import '../../lib/presentation/widgets/tappable_english_text.dart';

/// render ديال «دوس على أي كلمة»: النص القابل للضغط + النافذة السفلية.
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

Widget _frame(Widget child) => RepaintBoundary(
      key: const Key('shot'),
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: AppTheme.darkTheme,
        home: Directionality(
          textDirection: TextDirection.rtl,
          child: child,
        ),
      ),
    );

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('tap a word and the meaning sheet shows', (tester) async {
    SharedPreferences.setMockInitialValues({});
    await _loadFonts();
    await _loadIconFont();
    tester.view.physicalSize = const Size(430 * 3, 932 * 3);
    tester.view.devicePixelRatio = 3.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      _frame(
        Scaffold(
          backgroundColor: AppColors.background,
          body: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(AppDimens.radiusCard),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: const TappableEnglishText(
                    text: 'Keep your passport in your hand at the gate quantum.',
                    tapKeyPrefix: 'demo-word',
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await _shot(tester, 'tap_word_text');

    // «passport» هي الكلمة رقم 2 (0: Keep, 1: your, 2: passport).
    await tester.tap(find.byKey(const Key('demo-word-2')));
    await tester.pumpAndSettle();
    expect(find.text('passport'), findsOneWidget);
    await _shot(tester, 'tap_word_sheet');

    // كلمة ما كايناش فالقاموس: النافذة كتقول بصراحة ما لقيناش.
    await tester.tapAt(const Offset(210, 100));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('demo-word-9')));
    await tester.pumpAndSettle();
    expect(find.textContaining('ما لقيناش'), findsOneWidget);
    await _shot(tester, 'tap_word_sheet_unknown');
  });
}
