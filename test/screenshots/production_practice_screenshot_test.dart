import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../lib/core/theme/app_theme.dart';
import '../../lib/data/datasources/local/content/production_exercise_bank.dart';
import '../../lib/presentation/screens/production_practice_screen.dart';

/// render حقيقي لشاشة «تدريب الإنتاج»: الفلاتر، العداد، التمرين، والتصحيح.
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

  Future<GlobalKey> pumpScreen(WidgetTester tester) async {
    tester.view.physicalSize = const Size(1080, 3400);
    tester.view.devicePixelRatio = 2.6;
    addTearDown(tester.view.reset);

    final key = GlobalKey();
    await tester.runAsync(() async {
      await tester.pumpWidget(
        RepaintBoundary(
          key: key,
          child: ProviderScope(
            child: MaterialApp(
              debugShowCheckedModeBanner: false,
              theme: AppTheme.darkTheme,
              home: const Directionality(
                textDirection: TextDirection.rtl,
                child: ProductionPracticeScreen(),
              ),
            ),
          ),
        ),
      );
      await Future<void>.delayed(const Duration(milliseconds: 400));
      await tester.pump();
    });
    return key;
  }

  testWidgets('the screen shows the bank size and the level filters',
      (tester) async {
    await pumpScreen(tester);

    final total = ProductionExerciseBank.exercises.length;
    expect(find.textContaining('تمرين 1 من $total'), findsOneWidget);
    expect(find.byKey(const Key('production-level-all')), findsOneWidget);
    for (final level in ProductionExerciseBank.levels) {
      expect(find.byKey(Key('production-level-$level')), findsOneWidget);
    }

    // فلتر B2 كيخلي غير تمارين B2.
    await tester.tap(find.byKey(const Key('production-level-B2')));
    await tester.pump();

    final b2Count = ProductionExerciseBank.byLevel('B2').length;
    expect(b2Count, greaterThanOrEqualTo(10));
    expect(find.textContaining('تمرين 1 من $b2Count'), findsOneWidget);
    expect(find.textContaining('B2'), findsWidgets);

    // «تمرين آخر» كيدور داخل نفس المستوى.
    await tester.tap(find.text('تمرين آخر'));
    await tester.pump();
    expect(find.textContaining('تمرين 2 من $b2Count'), findsOneWidget);
  });

  testWidgets('an answer is corrected and the screen renders to a PNG',
      (tester) async {
    final key = await pumpScreen(tester);

    // A1: نبداو من المستوى الأول باش تكون الصورة واضحة.
    await tester.tap(find.byKey(const Key('production-level-A1')));
    await tester.pump();

    await tester.enterText(
      find.byType(TextField),
      'i has my passport and boarding pass',
    );
    // جوج pump: الأول كيبدا فيه fade الـhint، والثاني كيكملو، باش الصورة
    // تبان فيها الجملة اللي كتبها المتعلم بلا نص الـhint فوقها.
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pump(const Duration(milliseconds: 400));

    await tester.tap(find.text('صحّح جملتي'));
    await tester.pump();

    expect(find.text('ملاحظات تدريبية تقريبية'), findsOneWidget);
    // الجملة بعد التصحيح ولّات كلمات قابلة للضغط (دوس على كلمة = معنى + صوت)،
    // إذن كنأكدو أن أول كلمة ديالها كاينة بدل نص واحد.
    expect(find.byKey(const Key('correction-word-0')), findsOneWidget);

    late Uint8List bytes;
    await tester.runAsync(() async {
      final boundary =
          key.currentContext!.findRenderObject() as RenderRepaintBoundary;
      final image = await boundary.toImage(pixelRatio: 2.0);
      final data = await image.toByteData(format: ui.ImageByteFormat.png);
      bytes = Uint8List.view(data!.buffer);
    });

    final dir = Directory('build/screenshots')..createSync(recursive: true);
    File('${dir.path}/production_practice.png').writeAsBytesSync(bytes);
    expect(bytes.length, greaterThan(10000));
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
        loader.addFont(
            Future.value(ByteData.view(file.readAsBytesSync().buffer)));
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
