import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../lib/core/services/shadowing_score_service.dart';
import '../../lib/core/theme/app_theme.dart';
import '../../lib/presentation/widgets/shadowing_score_card.dart';

/// render ديال كارت «الدرجة التقريبية» فالظل الصوتي (قريب / متوسط / بعيد).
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

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('shadowing score card renders all three bands', (tester) async {
    await _loadFonts();
    await _loadIconFont();
    tester.view.physicalSize = const Size(430 * 3, 932 * 3);
    tester.view.devicePixelRatio = 3.0;
    addTearDown(tester.view.reset);

    ShadowingScore make(Duration speech, Duration model, int words) =>
        ShadowingScoreService.evaluate(
          wordCount: words,
          speechDuration: speech,
          modelDuration: model,
          hasVoice: true,
        );

    await tester.pumpWidget(
      RepaintBoundary(
        key: const Key('shot'),
        child: MaterialApp(
          debugShowCheckedModeBanner: false,
          theme: AppTheme.darkTheme,
          home: Directionality(
            textDirection: TextDirection.rtl,
            child: Scaffold(
              backgroundColor: AppColors.background,
              body: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    ShadowingScoreCard(
                      score: make(
                        const Duration(seconds: 4),
                        const Duration(seconds: 4),
                        10,
                      ),
                    ),
                    const SizedBox(height: 12),
                    ShadowingScoreCard(
                      score: make(
                        const Duration(milliseconds: 2800),
                        const Duration(seconds: 4),
                        10,
                      ),
                    ),
                    const SizedBox(height: 12),
                    ShadowingScoreCard(
                      score: make(
                        const Duration(seconds: 9),
                        const Duration(seconds: 4),
                        10,
                      ),
                    ),
                    const SizedBox(height: 12),
                    const ShadowingScoreCard(score: ShadowingScore.noVoice),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('إيقاعك: قريب'), findsOneWidget);
    expect(find.text('إيقاعك: متوسط'), findsOneWidget);
    expect(find.text('إيقاعك: بعيد'), findsOneWidget);
    expect(find.text('ما سمعتش صوت'), findsOneWidget);
    await _shot(tester, 'shadowing_score_cards');
  });
}
