import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../lib/core/theme/app_theme.dart';
import '../../lib/data/datasources/local/content/paragraph_writing_data.dart';
import '../../lib/presentation/screens/writing_practice_screen.dart';

/// render حقيقي لشاشة «كتابة فقرة»: الموضوع، القالب، الكلمات، التصحيح،
/// والفقرة النموذجية.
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

  testWidgets('the writing screen renders to a PNG', (tester) async {
    tester.view.physicalSize = const Size(1080, 4600);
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

    final task = ParagraphWritingData.forLevel(
      ParagraphWritingData.levels.first,
    )!;
    await tester.enterText(
      find.byKey(const Key('writing-input')),
      task.modelParagraphText,
    );
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pump(const Duration(milliseconds: 400));

    await tester.ensureVisible(find.byKey(const Key('writing-correct')));
    await tester.pump();
    await tester.tap(find.byKey(const Key('writing-correct')));
    await tester.pump();

    expect(find.text('التصحيح'), findsOneWidget);

    late Uint8List bytes;
    await tester.runAsync(() async {
      final boundary =
          key.currentContext!.findRenderObject() as RenderRepaintBoundary;
      final image = await boundary.toImage(pixelRatio: 2.0);
      final data = await image.toByteData(format: ui.ImageByteFormat.png);
      bytes = Uint8List.view(data!.buffer);
    });

    final dir = Directory('build/screenshots')..createSync(recursive: true);
    File('${dir.path}/writing_practice.png').writeAsBytesSync(bytes);
    expect(bytes.length, greaterThan(10000));

    // صورة ثانية: الفقرة النموذجية والدفتر، بعد ما تتسجل الفقرة.
    await tester.ensureVisible(find.byKey(const Key('writing-save')));
    await tester.pump();
    await tester.tap(find.byKey(const Key('writing-save')));
    await tester.pump();
    await tester.scrollUntilVisible(
      find.text('الدفتر'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pump(const Duration(milliseconds: 300));

    late Uint8List notebookBytes;
    await tester.runAsync(() async {
      final boundary =
          key.currentContext!.findRenderObject() as RenderRepaintBoundary;
      final image = await boundary.toImage(pixelRatio: 2.0);
      final data = await image.toByteData(format: ui.ImageByteFormat.png);
      notebookBytes = Uint8List.view(data!.buffer);
    });
    File('${dir.path}/writing_practice_notebook.png')
        .writeAsBytesSync(notebookBytes);
    expect(notebookBytes.length, greaterThan(10000));
  });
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
