import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../lib/core/theme/app_theme.dart';
import '../../lib/data/datasources/local/content/comprehensive_curriculum_data.dart';
import '../../lib/presentation/screens/quick_session_screen.dart';

/// render ديال جلسة «5 دقايق»: البداية، كلمة، سؤال، وسؤال متجاوب.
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
      child: ProviderScope(
        child: MaterialApp(
          debugShowCheckedModeBanner: false,
          theme: AppTheme.darkTheme,
          home: child,
        ),
      ),
    );

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('quick 5-minute session renders', (tester) async {
    SharedPreferences.setMockInitialValues({});
    await _loadFonts();
    await _loadIconFont();
    tester.view.physicalSize = const Size(430 * 3, 932 * 3);
    tester.view.devicePixelRatio = 3.0;
    addTearDown(tester.view.reset);

    final lessonId = ComprehensiveCurriculumData.allLessons.first.id;
    await tester.pumpWidget(_frame(QuickSessionScreen(lessonId: lessonId)));
    await tester.pumpAndSettle();
    expect(find.textContaining('5 دقايق'), findsWidgets);
    await _shot(tester, 'quick_session_intro');

    await tester.tap(find.text('يلا نبداو'));
    await tester.pumpAndSettle();
    await _shot(tester, 'quick_session_word');

    await tester.tap(find.text('بيّن المعنى'));
    await tester.pumpAndSettle();
    await _shot(tester, 'quick_session_word_meaning');

    // كنعديو الكلمات حتى يوصلو الأسئلة.
    for (var i = 0; i < 4; i++) {
      final next = find.text('الكلمة اللي بعدها');
      if (next.evaluate().isEmpty) break;
      await tester.tap(next);
      await tester.pumpAndSettle();
    }
    final toQuestions = find.text('دوز للأسئلة');
    if (toQuestions.evaluate().isNotEmpty) {
      await tester.tap(toQuestions);
      await tester.pumpAndSettle();
    }
    expect(find.textContaining('شنو معنى'), findsOneWidget);
    await _shot(tester, 'quick_session_question');

    // نجاوبو على أول اختيار ونشوفو التصحيح.
    final firstOption = find.byKey(const Key('quick-option-0'));
    if (firstOption.evaluate().isNotEmpty) {
      await tester.tap(firstOption);
      await tester.pumpAndSettle();
    }
    await _shot(tester, 'quick_session_answered');
  });
}
