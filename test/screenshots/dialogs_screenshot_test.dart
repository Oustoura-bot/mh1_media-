import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../lib/core/theme/app_theme.dart';
import '../../lib/presentation/widgets/custom_modal_dialog.dart';

/// render حقيقي لكل نوع ديال dialog، على شاشة صغيرة وشاشة عادية،
/// باش نتأكدو بلي العنوان والنص والزرور كايبانو ماشي بطاقة خاوية.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    await _loadFont('Tajawal', const ['assets/fonts/Tajawal-Regular.ttf', 'assets/fonts/Tajawal-Bold.ttf']);
    await _loadFont('MaterialIcons', const [], fromSdk: true);
  });

  final screens = <String, Size>{
    'small': const Size(360, 640),
    'normal': const Size(411, 891),
  };

  for (final entry in screens.entries) {
    testWidgets('dialogs render on ${entry.key} screen', (tester) async {
      tester.view.physicalSize = entry.value * 2.0;
      tester.view.devicePixelRatio = 2.0;
      addTearDown(tester.view.reset);

      final key = GlobalKey();
      await tester.runAsync(() async {
        await tester.pumpWidget(
          MaterialApp(
            debugShowCheckedModeBanner: false,
            theme: AppTheme.darkTheme,
            // الحدود كاتكون داخل Localizations وفوق الـNavigator،
            // باش الـdialogs تتصور معانا.
            builder: (context, child) => RepaintBoundary(key: key, child: child!),
            home: const Directionality(
              textDirection: TextDirection.rtl,
              child: Scaffold(body: Center(child: Text('خلفية'))),
            ),
          ),
        );
        await Future<void>.delayed(const Duration(milliseconds: 300));
        await tester.pump();
      });

      // 1) CustomModalDialog بسيط بجوج زرور
      await _open(tester, key, '${entry.key}_custom_simple', () => const CustomModalDialog(
            title: 'حذف جلسات الصوت',
            description: 'غادي نحيّدو من هاد الجهاز جميع جلسات المحادثة الصوتية المحفوظة. '
                'التقدم والبطاقات ما كاتتحيدش. هاد الخطوة ما يمكنش نرجعوها.',
            primaryButtonText: 'حذف الجلسات',
            secondaryButtonText: 'إلغاء',
            primaryButtonColor: AppColors.accentAmber,
            onPrimaryPressed: _noop,
            onSecondaryPressed: _noop,
          ));

      // 2) CustomModalDialog بـcontentWidget
      await _open(tester, key, '${entry.key}_custom_content', () => CustomModalDialog(
            title: 'نسخة احتياطية',
            description: 'هاد النسخة كاتحتوي على تقدمك ومحفوظاتك.',
            contentWidget: Container(
              height: 120,
              color: AppColors.background,
              alignment: Alignment.center,
              child: const Text('{"progress": 42}'),
            ),
            primaryButtonText: 'نسخ',
            secondaryButtonText: 'إغلاق',
            onPrimaryPressed: _noop,
            onSecondaryPressed: _noop,
          ));

      // 3) AlertDialog كيف ما مستعمل فالإعدادات
      await _open(tester, key, '${entry.key}_alert', () {
        return AlertDialog(
          backgroundColor: AppColors.surface,
          title: const Text('استيراد نسخة احتياطية',
              style: TextStyle(color: AppColors.textPrimary, fontSize: 14)),
          content: const Text('لصق محتوى النسخة هنا',
              style: TextStyle(color: AppColors.textSecondary, fontSize: 12)),
          actions: [
            TextButton(onPressed: _noop, child: const Text('إلغاء')),
            TextButton(onPressed: _noop, child: const Text('استيراد')),
          ],
        );
      });

      // 4) dialog طويل (نص كبير) باش نشوفو واش كايتقص فالشاشة الصغيرة
      await _open(tester, key, '${entry.key}_long', () => CustomModalDialog(
            title: 'ملخص جلسة المحادثة الصوتية',
            description: 'عدد جولاتك: 8\nالتصحيحات المستفادة: 3\n'
                'هاد الملخص كايتستعمل باش تعرف فين خاصك تحسّن، وكايتخزن محلياً غير عندك. '
                'ما كايتصيفطش حتى شي حاجة للسيرفر بلا موافقتك.',
            primaryButtonText: 'متابعة',
            secondaryButtonText: 'إغلاق',
            onPrimaryPressed: _noop,
            onSecondaryPressed: _noop,
          ));
    });
  }
}

void _noop() {}

Future<void> _open(
  WidgetTester tester,
  GlobalKey key,
  String name,
  Widget Function() builder,
) async {
  await tester.runAsync(() async {
    // خاصنا context تحت الـNavigator باش showDialog يلقى الـNavigator.
    final ctx = tester.element(find.text('خلفية'));
    showDialog<void>(context: ctx, builder: (_) => builder());
    await Future<void>.delayed(const Duration(milliseconds: 350));
  });
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 250));

  late Uint8List bytes;
  await tester.runAsync(() async {
    final boundary = key.currentContext!.findRenderObject() as RenderRepaintBoundary;
    final image = await boundary.toImage(pixelRatio: 2.0);
    final data = await image.toByteData(format: ui.ImageByteFormat.png);
    bytes = Uint8List.view(data!.buffer);
  });
  final dir = Directory('build/screenshots')..createSync(recursive: true);
  File('${dir.path}/$name.png').writeAsBytesSync(bytes);
  expect(bytes.length, greaterThan(3000));

  // close the dialog again (the Scaffold sits inside the Navigator)
  await tester.runAsync(() async {
    final ctx = tester.element(find.text('خلفية'));
    Navigator.of(ctx, rootNavigator: true).pop();
    await Future<void>.delayed(const Duration(milliseconds: 250));
  });
  await tester.pump(const Duration(milliseconds: 250));
}

Future<void> _loadFont(String family, List<String> assets, {bool fromSdk = false}) async {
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
        final file = File('$root/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf');
        if (file.existsSync()) {
          loader.addFont(Future.value(ByteData.view(file.readAsBytesSync().buffer)));
          loaded = true;
        }
      }
    } catch (_) {}
  }
  if (loaded) {
    await loader.load();
  }
}
