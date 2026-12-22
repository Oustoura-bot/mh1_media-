import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../lib/core/services/study_time_history.dart';
import '../../lib/core/theme/app_theme.dart';
import '../../lib/presentation/widgets/study_time_suggestion_card.dart';

/// render ديال كارت «الوقت المقترح» فشاشة وقيتة الدراسة.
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

  testWidgets('study time suggestion card renders', (tester) async {
    await _loadFonts();
    await _loadIconFont();
    tester.view.physicalSize = const Size(430 * 3, 500 * 3);
    tester.view.devicePixelRatio = 3.0;
    addTearDown(tester.view.reset);

    const suggestion = StudyTimeSuggestion(hour: 20, minute: 30, sessions: 9, days: 7);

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
                    StudyTimeSuggestionCard(
                      suggestion: suggestion,
                      alreadySelected: false,
                      onApply: () {},
                    ),
                    const SizedBox(height: 14),
                    StudyTimeSuggestionCard(
                      suggestion: suggestion,
                      alreadySelected: true,
                      onApply: () {},
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('الوقت المقترح: 20:30'), findsNWidgets(2));
    await _shot(tester, 'study_time_suggestion');
  });
}
