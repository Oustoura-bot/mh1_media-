import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../lib/core/theme/app_theme.dart';
import '../../lib/data/repositories/writing_notebook_repository.dart';
import '../../lib/presentation/screens/writing_practice_screen.dart';

/// شاشة «كتابة فقرة»: كتبدا بأنواع الفقرات، التصحيح كيوري بنية النوع،
/// والفقرة كتتسجل فالدفتر بالنوع ديالها.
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

  /// الشاشة طويلة (الدرس كامل فوق المحرر)، فكنسكروليو حتى المحرر.
  Future<void> revealEditor(WidgetTester tester) async {
    await tester.scrollUntilVisible(
      find.byKey(const Key('writing-correct')),
      400,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pump();
  }

  const argumentativeParagraph =
      'In my opinion, students should not use mobile phones during school '
      'hours. First, phones take the attention of students away from the '
      'lesson. For example, in my school, many students play games in class '
      'instead of listening to the teacher. Moreover, phones can cause '
      'problems with other students, because some of them take photos without '
      'permission. In conclusion, for all these reasons, students should keep '
      'their phones in their bags during the lesson.';

  testWidgets('the screen opens on the paragraph types with the lesson',
      (tester) async {
    await pumpScreen(tester, const Size(700, 3400));

    expect(find.text('كتابة فقرة'), findsOneWidget);
    expect(find.byKey(const Key('writing-mode-types')), findsOneWidget);
    expect(find.byKey(const Key('writing-mode-levels')), findsOneWidget);
    for (final code in [
      'argumentative',
      'descriptive',
      'narrative',
      'expository',
      'opinion',
    ]) {
      expect(find.byKey(Key('writing-type-$code')), findsOneWidget);
    }
    expect(find.byKey(const Key('writing-type-card')), findsOneWidget);
    expect(find.text('كيفاش تكتب فقرة حجاجية'), findsOneWidget);
    expect(find.text('البنية'), findsOneWidget);
    expect(find.text('الروابط'), findsOneWidget);
    expect(find.text('أخطاء شائعة'), findsOneWidget);
    expect(find.byKey(const Key('writing-exercise-0')), findsOneWidget);
    expect(find.byKey(const Key('writing-input')), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('another type shows its own structure and exercises',
      (tester) async {
    await pumpScreen(tester, const Size(420, 3400));

    await tester.tap(find.byKey(const Key('writing-type-narrative')));
    await tester.pump();

    expect(find.text('كيفاش تكتب فقرة سردية'), findsOneWidget);
    expect(find.text('البداية: الزمان والمكان'), findsOneWidget);
    expect(find.text('تسلسل الأحداث'), findsOneWidget);
    // التمارين كتبدل مع النوع.
    expect(find.text('نهار ما ننساهش'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('a typed paragraph is corrected on its structure and saved',
      (tester) async {
    await pumpScreen(tester, const Size(420, 3400));

    await revealEditor(tester);
    await tester.enterText(
      find.byKey(const Key('writing-input')),
      argumentativeParagraph,
    );
    await tester.pump();

    await tester.ensureVisible(find.byKey(const Key('writing-correct')));
    await tester.pump();
    await tester.tap(find.byKey(const Key('writing-correct')));
    await tester.pump();

    expect(find.text('ملاحظات على البنية والروابط'), findsOneWidget);
    // فحوصات النوع كيبانو، ماشي غير عدد الكلمات.
    expect(find.text('الأطروحة (جملة الرأي)'), findsOneWidget);
    expect(find.text('الحجة الأولى'), findsWidgets);
    expect(find.text('مثال ولا دليل'), findsOneWidget);
    expect(find.text('الحجة الثانية'), findsWidgets);
    expect(find.text('الخاتمة'), findsWidgets);
    // بنية النوع كاملة: 6 من 6 (وماشي نقطة على المقال).
    expect(find.text('6/6'), findsWidgets);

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
    expect(saved.first.type, 'argumentative');
    expect(saved.first.level, 'B1');
    expect(saved.first.percent, 100);
    expect(tester.takeException(), isNull);
  });

  testWidgets('the level topics mode still works like before', (tester) async {
    await pumpScreen(tester, const Size(540, 2600));

    await tester.tap(find.byKey(const Key('writing-mode-levels')));
    await tester.pump();

    for (final level in ['A1', 'A2', 'B1', 'B2', 'C1']) {
      expect(find.byKey(Key('writing-level-$level')), findsOneWidget);
    }
    expect(find.text('القالب ديال الفقرة'), findsOneWidget);
    for (var i = 0; i < 3; i++) {
      expect(find.byKey(Key('writing-topic-$i')), findsOneWidget);
    }

    // مستوى A1: الموضوع هو العائلة.
    await tester.tap(find.byKey(const Key('writing-level-A1')));
    await tester.pump();
    expect(find.text('كتب فقرة على عائلتك'), findsOneWidget);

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
    // فقرة نموذجية كتبان غير من بعد التصحيح فهاد الوضع.
    await tester.scrollUntilVisible(
      find.text('فقرة نموذجية'),
      250,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('فقرة نموذجية'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('an empty paragraph cannot be saved', (tester) async {
    await pumpScreen(tester, const Size(540, 2600));

    await revealEditor(tester);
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
