import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../lib/data/datasources/local/content/podcast_data.dart';
import '../../lib/data/datasources/local/content/podcast_quiz_data.dart';
import '../../lib/presentation/screens/podcast_episode_screen.dart';

/// أسئلة الفهم بعد الاستماع: كتبان، كتتصحح، والنتيجة كتتحفظ.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    final previousOnError = FlutterError.onError;
    FlutterError.onError = (details) {
      if (details.exception is MissingPluginException) return;
      previousOnError?.call(details);
    };
    addTearDown(() => FlutterError.onError = previousOnError);
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(
        const MethodChannel('com.ryanheise.just_audio.methods'), (call) async {
      if (call.method == 'disposeAllPlayers') return <String, dynamic>{};
      return null;
    });
    messenger.setMockMethodCallHandler(
        const MethodChannel('plugins.flutter.io/path_provider'),
        (call) async => Directory.systemTemp.path);
  });

  void useTallView(WidgetTester tester) {
    tester.view.physicalSize = const Size(800, 4000);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
  }

  testWidgets('the quiz stays hidden until the episode was listened to',
      (tester) async {
    useTallView(tester);
    await tester.pumpWidget(
      const MaterialApp(home: PodcastEpisodeScreen(episodeId: 'a1_07')),
    );
    await tester.pump();

    expect(find.text('أسئلة الفهم'), findsOneWidget);
    expect(find.text('سمعت الحلقة، وريني الأسئلة'), findsOneWidget);
    expect(find.text(PodcastQuizData.forEpisode('a1_07').first.questionAr),
        findsNothing);
  });

  testWidgets('answering all three questions gives a score and saves it',
      (tester) async {
    useTallView(tester);
    await tester.pumpWidget(
      const MaterialApp(home: PodcastEpisodeScreen(episodeId: 'a1_07')),
    );
    await tester.pump();

    await tester.tap(find.text('سمعت الحلقة، وريني الأسئلة'));
    await tester.pumpAndSettle();

    final questions = PodcastQuizData.forEpisode('a1_07');
    for (var i = 0; i < questions.length; i++) {
      final correct = questions[i].correctIndex;
      final option = find.byKey(Key('podcast-option-${i + 1}-$correct'));
      await tester.ensureVisible(option);
      await tester.pump();
      await tester.tap(option);
      await tester.pumpAndSettle();
    }

    expect(find.text('جبت 3 من 3'), findsOneWidget);
    expect(find.text(questions.first.explanationAr), findsOneWidget);
    expect(find.text('أعد الاستماع'), findsOneWidget);

    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getInt('befahm_podcast_best_a1_07'), 3);
  });

  testWidgets('a wrong answer is corrected with the explanation', (tester) async {
    useTallView(tester);
    await tester.pumpWidget(
      const MaterialApp(home: PodcastEpisodeScreen(episodeId: 'b1_kickoff')),
    );
    await tester.pump();

    await tester.tap(find.text('سمعت الحلقة، وريني الأسئلة'));
    await tester.pumpAndSettle();

    final question = PodcastQuizData.forEpisode('b1_kickoff').first;
    final wrong = question.correctIndex == 0 ? 1 : 0;
    final option = find.byKey(Key('podcast-option-1-$wrong'));
    await tester.ensureVisible(option);
    await tester.pump();
    await tester.tap(option);
    await tester.pumpAndSettle();

    expect(find.text(question.explanationAr), findsOneWidget);
  });

  testWidgets('every episode with questions can be opened', (tester) async {
    useTallView(tester);
    for (final episode in PodcastData.episodes) {
      await tester.pumpWidget(
        MaterialApp(home: PodcastEpisodeScreen(episodeId: episode.id)),
      );
      await tester.pump();
      expect(find.text('أسئلة الفهم'), findsOneWidget, reason: episode.id);
    }
  });
}
