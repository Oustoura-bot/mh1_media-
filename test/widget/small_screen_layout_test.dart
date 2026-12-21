import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../lib/core/services/review_schedule_service.dart';
import '../../lib/core/theme/app_theme.dart';
import '../../lib/presentation/providers/leitner_provider.dart';
import '../../lib/presentation/screens/about_screen.dart';
import '../../lib/presentation/screens/spaced_repetition_screen.dart';
import '../../lib/presentation/widgets/today_words_card.dart';

/// شاشات ضيقة (360x640 و 320x568): ما خاص حتى RenderFlex overflow يطيح.
///
/// هاد الاختبارات كتحمي الإصلاحات اللي تدارو على الشاشات اللي كانت كتقطع
/// المحتوى فالهواتف الصغيرة.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  Future<void> pumpAt(
    WidgetTester tester,
    Size size,
    Widget child, {
    List<Override> overrides = const [],
  }) async {
    tester.view.physicalSize = size * 2.0;
    tester.view.devicePixelRatio = 2.0;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        overrides: overrides,
        child: MaterialApp(
          debugShowCheckedModeBanner: false,
          theme: AppTheme.darkTheme,
          home: Directionality(textDirection: TextDirection.rtl, child: child),
        ),
      ),
    );
    await tester.pump();
  }

  testWidgets('بطاقة المراجعة كتبان كاملة فـ360x640 بلا overflow', (tester) async {
    await tester.runAsync(() async {
      await pumpAt(
        tester,
        const Size(360, 640),
        const SpacedRepetitionScreen(),
        overrides: [
          reviewScheduleServiceProvider.overrideWithValue(
            ReviewScheduleService(studiedLessons: (_) async => <String>{}),
          ),
        ],
      );
      for (var i = 0; i < 6; i++) {
        await Future<void>.delayed(const Duration(milliseconds: 120));
        await tester.pump();
      }
    });

    // وضع «الفراغ» فيه أطول محتوى فالبطاقة.
    final cloze = find.text('فراغ');
    if (cloze.evaluate().isNotEmpty) {
      await tester.tap(cloze);
      await tester.pump();
    }

    expect(tester.takeException(), isNull);
  });

  testWidgets('كلمات اليوم ما كتفضش فـ320x568', (tester) async {
    await pumpAt(
      tester,
      const Size(320, 568),
      const Padding(
        padding: EdgeInsets.all(12),
        child: TodayWordsCard(
          words: [
            TodayWordEntry(
              word: 'accommodation',
              meaningAr: 'الإقامة، المكان اللي كتنعس فيه',
            ),
            TodayWordEntry(
              word: 'international',
              meaningAr: 'دولي، خاص بالعلاقات بين الدول',
            ),
          ],
        ),
      ),
    );

    expect(tester.takeException(), isNull);
  });

  testWidgets('شاشة حول ما كتفضش فـ320x568', (tester) async {
    await pumpAt(tester, const Size(320, 568), const AboutScreen());

    expect(tester.takeException(), isNull);
  });
}
