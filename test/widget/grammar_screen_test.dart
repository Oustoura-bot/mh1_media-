import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../lib/data/datasources/local/content/grammar_data.dart';
import '../../lib/presentation/screens/grammar_lesson_screen.dart';
import '../../lib/presentation/screens/grammar_screen.dart';

/// دروس القواعد: القائمة كتعرض الدروس، والدرس كيعرض الشرح والتمرين.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  /// شاشة عالية باش الدرس كامل يتبنى فالاختبار (ListView كيبني غير اللي باين).
  void useTallView(WidgetTester tester) {
    tester.view.physicalSize = const Size(800, 3000);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
  }

  testWidgets('grammar list shows the lessons and the progress line', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: GrammarScreen()));
    await tester.pump();

    expect(find.text('دروس القواعد'), findsOneWidget);
    expect(find.text(GrammarData.lessons.first.titleAr), findsOneWidget);
    expect(find.textContaining('ما زال ما كملتي'), findsOneWidget);
  });

  testWidgets('lesson screen shows explanation, examples and the exercise',
      (tester) async {
    useTallView(tester);
    await tester.pumpWidget(
      const MaterialApp(home: GrammarLessonScreen(lessonId: 'verb_to_be')),
    );
    await tester.pump();

    final lesson = GrammarData.findById('verb_to_be')!;
    expect(find.text(lesson.explanationAr.first), findsOneWidget);
    expect(find.text(lesson.examples.first.en), findsOneWidget);
    expect(find.text(lesson.examples.first.ar), findsOneWidget);
    expect(find.text('الدرس 1 من ${GrammarData.lessons.length}'), findsOneWidget);
  });

  testWidgets('answering the exercise gives a score and saves the best one',
      (tester) async {
    useTallView(tester);
    await tester.pumpWidget(
      const MaterialApp(home: GrammarLessonScreen(lessonId: 'verb_to_be')),
    );
    await tester.pump();

    final lesson = GrammarData.findById('verb_to_be')!;
    for (var i = 0; i < lesson.exercises.length; i++) {
      final correct = lesson.exercises[i].correctIndex;
      await tester.tap(find.byKey(Key('grammar-option-${i + 1}-$correct')));
      await tester.pumpAndSettle();
    }

    expect(find.text('جبت ${lesson.exercises.length} من ${lesson.exercises.length}'),
        findsOneWidget);
    expect(find.text(lesson.exercises.first.explanationAr), findsOneWidget);

    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getInt('befahm_grammar_best_verb_to_be'), lesson.exercises.length);
  });

  testWidgets('a wrong answer shows the right one and the explanation', (tester) async {
    useTallView(tester);
    await tester.pumpWidget(
      const MaterialApp(home: GrammarLessonScreen(lessonId: 'present_simple')),
    );
    await tester.pump();

    final lesson = GrammarData.findById('present_simple')!;
    final first = lesson.exercises.first;
    final wrong = first.correctIndex == 0 ? 1 : 0;
    await tester.tap(find.byKey(Key('grammar-option-1-$wrong')));
    await tester.pumpAndSettle();

    expect(find.text(first.explanationAr), findsOneWidget);
  });
}
