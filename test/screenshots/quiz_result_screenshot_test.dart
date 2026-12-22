import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../lib/core/enums/cefr_level.dart';
import '../../lib/core/enums/skill_type.dart';
import '../../lib/core/theme/app_theme.dart';
import '../../lib/domain/models/assessment_models.dart';
import '../../lib/presentation/providers/adaptive_quiz_provider.dart';
import '../../lib/presentation/screens/quiz_result_screen.dart';

/// render حقيقي لشاشة نتيجة تحديد المستوى: الحالة اللي فيها المدى (جواب واحد
/// كيبدل المستوى) والحالة الثابتة، على 411x891 و360x800.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    await _loadFont('Tajawal', const ['assets/fonts/Tajawal-Regular.ttf', 'assets/fonts/Tajawal-Bold.ttf']);
    await _loadFont('MaterialIcons', const ['fonts/MaterialIcons-Regular.otf'], fromSdk: true);
  });

  final screens = <String, Size>{
    '411x891': const Size(411, 891),
    '360x800': const Size(360, 800),
  };

  for (final entry in screens.entries) {
    testWidgets('quiz result boundary case renders on ${entry.key}', (tester) async {
      await _pumpResult(tester, entry.value, _session(correct: 11, answered: 12));
      await _capture(tester, 'quiz_result_band_${entry.key}');
    });

    testWidgets('quiz result stable case renders on ${entry.key}', (tester) async {
      await _pumpResult(tester, entry.value, _session(correct: 9, answered: 12));
      await _capture(tester, 'quiz_result_stable_${entry.key}');
    });
  }
}

AdaptiveQuizSessionState _session({required int correct, required int answered}) {
  final questions = <QuizQuestion>[
    for (var i = 0; i < answered; i++)
      QuizQuestion(
        id: 'q$i',
        skillType: SkillType.values[i % SkillType.values.length],
        cefrLevel: CefrLevel.a2,
        questionTextEn: 'Question $i',
        optionsEn: const ['a', 'b', 'c', 'd'],
        correctOptionIndex: 0,
        explanationAr: 'شرح',
      ),
  ];
  final answers = <String, int>{
    for (var i = 0; i < answered; i++) 'q$i': i < correct ? 0 : 1,
  };
  return AdaptiveQuizSessionState(
    pool: questions,
    answeredQuestions: questions,
    userAnswers: answers,
    isCompleted: true,
    currentLevelEstimate: CefrLevel.b1,
    finalOverallLevel: CefrLevel.b1,
    finalSkillScores: const [
      SkillScore(id: 's1', attemptId: 'a1', skillType: SkillType.vocabulary, scorePercentage: 82, cefrEstimate: CefrLevel.b1, isMeasured: true),
      SkillScore(id: 's2', attemptId: 'a1', skillType: SkillType.grammar, scorePercentage: 74, cefrEstimate: CefrLevel.b1, isMeasured: true),
      SkillScore(id: 's3', attemptId: 'a1', skillType: SkillType.reading, scorePercentage: 58, cefrEstimate: CefrLevel.a2, isMeasured: true),
      SkillScore(id: 's4', attemptId: 'a1', skillType: SkillType.speaking, scorePercentage: 0, isMeasured: false, notesAr: 'غير مقاس دون اتصال'),
    ],
  );
}

Future<void> _pumpResult(WidgetTester tester, Size size, AdaptiveQuizSessionState session) async {
  tester.view.physicalSize = size * 2.0;
  tester.view.devicePixelRatio = 2.0;
  addTearDown(tester.view.reset);
  await tester.runAsync(() async {
    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          debugShowCheckedModeBanner: false,
          theme: AppTheme.darkTheme,
          builder: (context, child) => RepaintBoundary(
            key: _boundaryKey,
            child: child!,
          ),
          home: Directionality(
            textDirection: TextDirection.rtl,
            child: QuizResultView(session: session),
          ),
        ),
      ),
    );
    await Future<void>.delayed(const Duration(milliseconds: 400));
    await tester.pump();
  });
}

final GlobalKey _boundaryKey = GlobalKey();

Future<void> _capture(WidgetTester tester, String name) async {
  late Uint8List bytes;
  await tester.runAsync(() async {
    final boundary = _boundaryKey.currentContext!.findRenderObject() as RenderRepaintBoundary;
    final image = await boundary.toImage(pixelRatio: 2.0);
    final data = await image.toByteData(format: ui.ImageByteFormat.png);
    bytes = Uint8List.view(data!.buffer);
  });
  final dir = Directory('build/screenshots')..createSync(recursive: true);
  File('${dir.path}/$name.png').writeAsBytesSync(bytes);
  expect(bytes.length, greaterThan(5000));
}

Future<void> _loadFont(String family, List<String> assets, {bool fromSdk = false}) async {
  final loader = FontLoader(family);
  var loaded = false;
  for (final asset in assets) {
    try {
      if (fromSdk) {
        final root = Platform.environment['FLUTTER_ROOT'];
        if (root == null) continue;
        final file = File('$root/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf');
        if (!file.existsSync()) continue;
        loader.addFont(Future.value(ByteData.view(file.readAsBytesSync().buffer)));
      } else {
        loader.addFont(rootBundle.load(asset));
      }
      loaded = true;
    } catch (_) {}
  }
  if (loaded) {
    await loader.load();
  }
}
