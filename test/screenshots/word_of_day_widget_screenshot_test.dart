import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../lib/core/theme/app_theme.dart';

/// render حقيقي لتصميم ودجت «كلمة اليوم» بنفس القياسات والألوان اللي
/// فـ`android/app/src/main/res/layout/word_of_day_widget.xml`
/// (12dp padding، 10/19/11/12sp، ألوان التطبيق، خط Cairo).
///
/// هاد الملف كيخلي التصميم يبان فـCI كصورة (artifact: ui-screenshots) باش
/// نتحققو من التباعد والقراءة قبل ما يتجرب فالهاتف.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    await _loadFont('Cairo', const [
      'assets/fonts/Cairo-Regular.ttf',
      'assets/fonts/Cairo-Bold.ttf',
    ]);
  });

  testWidgets('word of the day widget layout renders to a PNG', (tester) async {
    tester.view.physicalSize = const Size(250 * 3, 140 * 3);
    tester.view.devicePixelRatio = 3.0;
    addTearDown(tester.view.reset);

    final boundaryKey = GlobalKey();
    await tester.runAsync(() async {
      await tester.pumpWidget(
        RepaintBoundary(
          key: boundaryKey,
          child: MaterialApp(
            debugShowCheckedModeBanner: false,
            theme: AppTheme.darkTheme,
            home: const Directionality(
              textDirection: TextDirection.rtl,
              child: Scaffold(
                backgroundColor: Color(0xFF3A3F4B),
                body: Center(
                  child: SizedBox(
                    width: 250,
                    height: 140,
                    child: _WordOfDayWidgetPreview(
                      title: 'كلمة اليوم · 3 مستحقة',
                      word: 'passport',
                      meaning: 'جواز سفر',
                      example: 'Please keep your passport in your hand.',
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
      await Future<void>.delayed(const Duration(milliseconds: 200));
      await tester.pump();
    });

    expect(find.text('passport'), findsOneWidget);
    expect(find.text('راجع دابا'), findsOneWidget);
    expect(find.textContaining('passport in your hand'), findsOneWidget);

    late Uint8List bytes;
    await tester.runAsync(() async {
      final boundary =
          boundaryKey.currentContext!.findRenderObject() as RenderRepaintBoundary;
      final image = await boundary.toImage(pixelRatio: 3.0);
      final data = await image.toByteData(format: ui.ImageByteFormat.png);
      bytes = Uint8List.view(data!.buffer);
    });

    final dir = Directory('build/screenshots')..createSync(recursive: true);
    File('${dir.path}/word_of_day_widget.png').writeAsBytesSync(bytes);
    expect(bytes.length, greaterThan(8000));
  });
}

/// نسخة Flutter مطابقة للـRemoteViews layout (غير للعرض فالاختبار).
class _WordOfDayWidgetPreview extends StatelessWidget {
  const _WordOfDayWidgetPreview({
    required this.title,
    required this.word,
    required this.meaning,
    required this.example,
  });

  final String title;
  final String word;
  final String meaning;
  final String example;

  @override
  Widget build(BuildContext context) {
    return Container(
      // Cairo أعلى شوية من Tajawal: padding 10 باش المحتوى يدخل فـ250x110.
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFF2E3342)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              color: AppColors.textSecondary,
              fontSize: 10,
              fontWeight: FontWeight.bold,
              height: 1.1,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            word,
            textDirection: TextDirection.ltr,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: AppColors.textPrimary,
              fontSize: 19,
              fontWeight: FontWeight.bold,
              height: 1.15,
            ),
          ),
          const SizedBox(height: 1),
          Text(
            meaning,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: AppColors.textSecondary,
              fontSize: 11,
              height: 1.15,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            example,
            textDirection: TextDirection.ltr,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: AppColors.textSecondary,
              fontSize: 10.5,
              height: 1.25,
            ),
          ),
          const SizedBox(height: 8),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
            decoration: BoxDecoration(
              color: AppColors.primary,
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Text(
              'راجع دابا',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: AppColors.background,
                fontSize: 12,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

Future<void> _loadFont(String family, List<String> assets) async {
  final loader = FontLoader(family);
  var loaded = false;
  for (final asset in assets) {
    try {
      loader.addFont(rootBundle.load(asset));
      loaded = true;
    } catch (_) {}
  }
  if (loaded) {
    await loader.load();
  }
}
