import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../lib/presentation/screens/grammar_lesson_screen.dart';
import '../../lib/presentation/screens/grammar_screen.dart';

/// صور شاشات القواعد: كتولّد PNG فـbuild/screenshots باش نراجعو التصميم.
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
  for (final family in const ['Tajawal', 'Roboto']) {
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
        theme: ThemeData(fontFamily: 'Tajawal'),
        home: child,
      ),
    );

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('grammar list and lesson render', (tester) async {
    SharedPreferences.setMockInitialValues({});
    await _loadFonts();
    await _loadIconFont();
    tester.view.physicalSize = const Size(430 * 3, 932 * 3);
    tester.view.devicePixelRatio = 3.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(_frame(const GrammarScreen()));
    await tester.pump();
    await _shot(tester, 'grammar_list');

    await tester.pumpWidget(_frame(const GrammarLessonScreen(lessonId: 'present_simple')));
    await tester.pump();
    await _shot(tester, 'grammar_lesson');

    // التمرين بعد ما تجاوب: باش نشوفو التصحيح والنتيجة.
    tester.view.physicalSize = const Size(430 * 3, 2400 * 3);
    await tester.pumpWidget(_frame(const GrammarLessonScreen(lessonId: 'articles')));
    await tester.pump();
    for (var i = 1; i <= 4; i++) {
      final finder = find.byKey(Key('grammar-option-$i-1'));
      if (finder.evaluate().isEmpty) continue;
      await tester.ensureVisible(finder);
      await tester.pump();
      await tester.tap(finder);
      await tester.pumpAndSettle();
    }
    await _shot(tester, 'grammar_exercise_result');
  });
}
