import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../lib/core/theme/app_theme.dart';
import '../../lib/domain/models/progress_models.dart';
import '../../lib/presentation/providers/leitner_provider.dart';
import '../../lib/presentation/screens/mistakes_screen.dart';

/// render ديال صفحة «شنو كنغلط فيه».
class _FakeLeitner extends LeitnerNotifier {
  _FakeLeitner(LeitnerState value) {
    state = value;
  }

  /// بلا قاعدة بيانات فهاد الاختبار: ما كنقراوش من الديسك.
  @override
  Future<void> loadCardsForActiveUser() async {}
}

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

ReviewCard _card(String id, String wordId, int failures, int box) => ReviewCard(
      id: id,
      userId: 'u1',
      vocabularyItemId: wordId,
      hobbyId: 'travel',
      boxNumber: box,
      intervalDays: 1,
      easeFactor: 2.5,
      repetitionCount: 0,
      failureCount: failures,
      lastReviewedAt: DateTime(2026, 12, 1),
      nextReviewAt: DateTime(2026, 12, 2),
    );

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('mistakes page renders list and practice', (tester) async {
    SharedPreferences.setMockInitialValues({});
    await _loadFonts();
    await _loadIconFont();
    tester.view.physicalSize = const Size(430 * 3, 932 * 3);
    tester.view.devicePixelRatio = 3.0;
    addTearDown(tester.view.reset);

    final state = LeitnerState(
      cards: {
        'c1': _card('c1', 'w_tr_01', 4, 1),
        'c2': _card('c2', 'w_tr_02', 2, 2),
        'c3': _card('c3', 'w_tr_03', 1, 3),
      },
      isLoaded: true,
    );

    await tester.pumpWidget(
      RepaintBoundary(
        key: const Key('shot'),
        child: ProviderScope(
          overrides: [leitnerProvider.overrideWith((ref) => _FakeLeitner(state))],
          child: MaterialApp(
            debugShowCheckedModeBanner: false,
            theme: AppTheme.darkTheme,
            home: const Directionality(
              textDirection: TextDirection.rtl,
              child: MistakesScreen(),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.textContaining('كلمة غلطت فيها'), findsOneWidget);
    await _shot(tester, 'mistakes_list');

    await tester.tap(find.text('درس تدريب على الأخطاء'));
    await tester.pumpAndSettle();
    expect(find.textContaining('شنو معنى'), findsOneWidget);
    await _shot(tester, 'mistakes_practice');
  });
}
