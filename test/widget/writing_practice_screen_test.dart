import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../lib/core/theme/app_theme.dart';
import '../../lib/data/repositories/writing_notebook_repository.dart';
import '../../lib/presentation/screens/writing_practice_screen.dart';

/// شاشة «كتابة فقرة»: كتبدا بلا أخطاء، التصحيح كيبان، والفقرة كتتسجل فالدفتر.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  Future<void> pumpScreen(WidgetTester tester, Size logical) async {
    tester.view.physicalSize = logical * 2.0;
    tester.view.devicePixelRatio = 2.0;
    addTearDown(tester.view.reset);
    await tester.runAsync(() async {
      await tester.pumpWidget(
        MaterialApp(
          debugShowCheckedModeBanner: false,
          theme: AppTheme.darkTheme,
          home: const Directionality(
            textDirection: TextDirection.rtl,
            child: WritingPracticeScreen(),
          ),
        ),
      );
      await Future<void>.delayed(const Duration(milliseconds: 200));
      await tester.pump();
    });
  }

  testWidgets('the screen opens with the level chips and the topic',
      (tester) async {
    await pumpScreen(tester, const Size(360, 640));

    expect(find.text('كتابة فقرة'), findsOneWidget);
    for (final level in ['A1', 'A2', 'B1', 'B2', 'C1']) {
      expect(find.byKey(Key('writing-level-$level')), findsOneWidget);
    }
    expect(find.text('القالب ديال الفقرة'), findsOneWidget);
    // ليستة المواضيع كتبدا من الموضوع الأول (الباقي كيتسكرولو).
    for (var i = 0; i < 3; i++) {
      expect(find.byKey(Key('writing-topic-$i')), findsOneWidget);
    }
    expect(tester.takeException(), isNull);
  });

  testWidgets('writing a paragraph shows the correction and saves it',
      (tester) async {
    await pumpScreen(tester, const Size(540, 1700));

    // مستوى A1: الموضوع هو العائلة.
    await tester.tap(find.byKey(const Key('writing-level-A1')));
    await tester.pump();
    expect(find.text('كتب فقرة على عائلتك'), findsOneWidget);

    // موضوع آخر فنفس المستوى: الموضوع كيتبدل مع الليستة.
    await tester.tap(find.byKey(const Key('writing-topic-1')));
    await tester.pump();
    expect(find.text('كتب فقرة على ماتش شفتيه البارح'), findsOneWidget);
    await tester.tap(find.byKey(const Key('writing-topic-0')));
    await tester.pump();

    await tester.enterText(
      find.byKey(const Key('writing-input')),
      'My family is small. My mother works in a school and my father works in '
          'a shop, but he cooks dinner every Friday. Finally, I am happy in my '
          'house because we talk every evening.',
    );
    await tester.pump();

    await tester.ensureVisible(find.byKey(const Key('writing-correct')));
    await tester.pump();
    await tester.tap(find.byKey(const Key('writing-correct')));
    await tester.pump();

    expect(find.text('التصحيح'), findsOneWidget);
    expect(find.textContaining('كلمة'), findsWidgets);
    // الفقرة النموذجية كتبان غير من بعد التصحيح (وهي تحت التصحيح فاللائحة).
    await tester.scrollUntilVisible(
      find.text('فقرة نموذجية'),
      250,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('فقرة نموذجية'), findsOneWidget);

    await tester.ensureVisible(find.byKey(const Key('writing-save')));
    await tester.pump();
    await tester.runAsync(() async {
      await tester.tap(find.byKey(const Key('writing-save')));
      await Future<void>.delayed(const Duration(milliseconds: 200));
      await tester.pump();
    });

    expect(find.text('تسجلت فالدفتر ✓'), findsOneWidget);
    final saved = await WritingNotebookRepository().entries('user_guest_01');
    expect(saved.length, 1);
    expect(saved.first.level, 'A1');
    expect(saved.first.wordCount, greaterThan(0));
    expect(tester.takeException(), isNull);
  });

  testWidgets('an empty paragraph cannot be saved', (tester) async {
    await pumpScreen(tester, const Size(540, 1700));

    await tester.ensureVisible(find.byKey(const Key('writing-correct')));
    await tester.pump();
    await tester.tap(find.byKey(const Key('writing-correct')));
    await tester.pump();

    final save = tester.widget<ElevatedButton>(
      find.byKey(const Key('writing-save')),
    );
    expect(save.onPressed, isNull);
  });
}
