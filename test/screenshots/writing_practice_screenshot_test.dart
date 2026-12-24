import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../lib/core/theme/app_theme.dart';
import '../../lib/data/datasources/local/content/paragraph_types_data.dart';
import '../../lib/presentation/screens/writing_practice_screen.dart';

/// render حقيقي لشاشة «كتابة فقرة»: درس النوع (البنية، الروابط، النموذج،
/// الأخطاء الشائعة)، التصحيح بفحوصات النوع، والدفتر.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    await _loadFont('Tajawal', const [
      'assets/fonts/Tajawal-Regular.ttf',
      'assets/fonts/Tajawal-Bold.ttf',
    ]);
    await _loadFont('MaterialIcons', const ['fonts/MaterialIcons-Regular.otf'],
        fromSdk: true);
  });

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('the paragraph types screen renders to PNGs', (tester) async {
    tester.view.physicalSize = const Size(1080, 9200);
    tester.view.devicePixelRatio = 2.6;
    addTearDown(tester.view.reset);

    final key = GlobalKey();
    await tester.runAsync(() async {
      await tester.pumpWidget(
        RepaintBoundary(
          key: key,
          child: MaterialApp(
            debugShowCheckedModeBanner: false,
            theme: AppTheme.darkTheme,
            home: const Directionality(
              textDirection: TextDirection.rtl,
              child: WritingPracticeScreen(),
            ),
          ),
        ),
      );
      await Future<void>.delayed(const Duration(milliseconds: 400));
      await tester.pump();
    });

    // 1) الدرس: البنية، الروابط، الفقرة النموذجية، والأخطاء الشائعة.
    await _capture(tester, key, 'writing_types_lesson.png');

    // 2) كتبنا فقرة حجاجية كاملة وصححناها: فحوصات النوع كلها خضراء.
    final type = ParagraphTypesData.defaultType;
    await tester.enterText(
      find.byKey(const Key('writing-input')),
      type.modelParagraphText,
    );
    await tester.pump(const Duration(milliseconds: 300));
    await tester.ensureVisible(find.byKey(const Key('writing-correct')));
    await tester.pump();
    await tester.tap(find.byKey(const Key('writing-correct')));
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('ملاحظات على البنية والروابط'), findsOneWidget);
    await _capture(tester, key, 'writing_types_correction.png');

    // 3) تسجيل الفقرة فالدفتر، ومن بعد الدفتر بالنوع والنتيجة.
    await tester.ensureVisible(find.byKey(const Key('writing-save')));
    await tester.pump();
    await tester.runAsync(() async {
      await tester.tap(find.byKey(const Key('writing-save')));
      await Future<void>.delayed(const Duration(milliseconds: 300));
      await tester.pump();
    });
    await tester.scrollUntilVisible(
      find.text('الدفتر'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pump(const Duration(milliseconds: 300));
    await _capture(tester, key, 'writing_types_notebook.png');

    // 4) وضع «مواضيع بالمستوى» (بحال قبل) — شاشة جديدة باش نرجعو للفوق.
    await tester.runAsync(() async {
      await tester.pumpWidget(
        RepaintBoundary(
          key: key,
          child: MaterialApp(
            debugShowCheckedModeBanner: false,
            theme: AppTheme.darkTheme,
            home: const Directionality(
              textDirection: TextDirection.rtl,
              child: WritingPracticeScreen(key: ValueKey('levels')),
            ),
          ),
        ),
      );
      await Future<void>.delayed(const Duration(milliseconds: 400));
      await tester.pump();
    });
    await tester.tap(find.byKey(const Key('writing-mode-levels')));
    await tester.pump(const Duration(milliseconds: 300));
    await _capture(tester, key, 'writing_levels.png');
  });
}

Future<void> _capture(WidgetTester tester, GlobalKey key, String name) async {
  late Uint8List bytes;
  await tester.runAsync(() async {
    final boundary =
        key.currentContext!.findRenderObject() as RenderRepaintBoundary;
    final image = await boundary.toImage(pixelRatio: 1.6);
    final data = await image.toByteData(format: ui.ImageByteFormat.png);
    bytes = Uint8List.view(data!.buffer);
  });
  final dir = Directory('build/screenshots')..createSync(recursive: true);
  File('${dir.path}/$name').writeAsBytesSync(bytes);
  expect(bytes.length, greaterThan(10000), reason: name);
}

Future<void> _loadFont(String family, List<String> assets,
    {bool fromSdk = false}) async {
  final loader = FontLoader(family);
  var loaded = false;
  for (final asset in assets) {
    try {
      if (fromSdk) {
        final root = Platform.environment['FLUTTER_ROOT'];
        if (root == null) continue;
        final file = File(
            '$root/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf');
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
