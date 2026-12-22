import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../lib/core/services/reading_speech_engine.dart';
import '../../lib/core/theme/app_theme.dart';
import '../../lib/presentation/screens/reading_practice_screen.dart';

/// محرك صوت وهمي: كيرجع نص محدد (ولا ما يرجع والو) باش نصوّرو الحالتين
/// بلا ميكروفون وبلا موديل ف الاختبار.
class _FakeReadingEngine implements ReadingSpeechEngine {
  @override
  bool usedNetworkRecogniser = false;

  _FakeReadingEngine(this.transcript, {this.errorAr, this.emptyFinal = false});

  final String transcript;
  final String? errorAr;

  /// بحال الهاتف: النص كامل كاين فنتيجة مؤقتة، والنتيجة النهائية خاوية.
  final bool emptyFinal;
  bool _listening = false;
  ReadingSpeechErrorCallback? _onError;

  @override
  bool get isListening => _listening;

  @override
  bool get isAvailable => true;

  @override
  Future<bool> initialize({
    ReadingSpeechErrorCallback? onError,
    void Function(String status)? onStatus,
  }) async {
    _onError = onError;
    return true;
  }

  @override
  Future<bool> start({
    required ReadingTranscriptCallback onResult,
    ReadingLevelCallback? onLevel,
    Duration listenFor = const Duration(seconds: 30),
    Duration pauseFor = const Duration(seconds: 3),
  }) async {
    _listening = true;
    onLevel?.call(2.0);
    onLevel?.call(6.0);
    final error = errorAr;
    if (error != null) {
      _listening = false;
      _onError?.call(error);
      return true;
    }
    if (emptyFinal) {
      onResult(transcript, false, 0.3);
      onResult('', true, 0.3);
    } else {
      onResult(transcript, true, 0.78);
    }
    _listening = false;
    return true;
  }

  @override
  Future<void> stop() async {
    _listening = false;
  }

  @override
  Future<void> cancel() async {
    _listening = false;
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    await _loadFont('Tajawal', const ['assets/fonts/Tajawal-Regular.ttf', 'assets/fonts/Tajawal-Bold.ttf']);
    await _loadFont('MaterialIcons', const ['fonts/MaterialIcons-Regular.otf'], fromSdk: true);
  });

  testWidgets('reading practice: no speech state renders to a PNG', (tester) async {
    await _capture(
      tester,
      engine: _FakeReadingEngine(''),
      fileName: 'reading_practice_no_speech.png',
    );

    expect(find.byKey(const Key('reading-no-speech')), findsOneWidget);
    expect(find.text('ما سمعتش مزيان، عاود'), findsOneWidget);
    expect(find.byKey(const Key('reading-score')), findsNothing);
    expect(find.byKey(const Key('reading-retry-button')), findsOneWidget);
  });

  testWidgets('reading practice: real result renders to a PNG', (tester) async {
    await _capture(
      tester,
      engine: _FakeReadingEngine('I sleep at seven every morin'),
      fileName: 'reading_practice_result.png',
    );

    expect(find.byKey(const Key('reading-words')), findsOneWidget);
    expect(find.byKey(const Key('reading-score')), findsOneWidget);
    expect(find.textContaining('غلطة'), findsWidgets);
  });

  testWidgets('reading practice: the reported sentence scores, and renders', (tester) async {
    // تقرير 22 دجنبر: النص المسموع كان صحيح تقريباً (I'll ...) والنتيجة
    // النهائية وصلات خاوية، فالتطبيق قال «ما سمعتش». دابا خاصها تعطي 100%.
    await _capture(
      tester,
      engine: _FakeReadingEngine(
        "I'll make coffee and I eat bread with cheese",
        emptyFinal: true,
      ),
      fileName: 'reading_practice_user_sentence.png',
      skipSentences: 1,
    );

    expect(find.byKey(const Key('reading-no-speech')), findsNothing);
    expect(find.byKey(const Key('reading-score')), findsOneWidget);
    // «I'll» فبلاصة «I» كتتحسب غلطة (قرار المستعمل)، فـ8 من 9 = 89%.
    expect(find.text('89%'), findsOneWidget);
  });

  testWidgets('reading practice: recognizer error renders to a PNG', (tester) async {
    await _capture(
      tester,
      engine: _FakeReadingEngine(
        '',
        errorAr: 'ما سمعناش كلام واضح. عاود الجملة بصوت عادي وقريب من الميكروفون.',
      ),
      fileName: 'reading_practice_no_match.png',
    );

    expect(find.byKey(const Key('reading-no-speech')), findsOneWidget);
    expect(find.byKey(const Key('reading-score')), findsNothing);
  });
}

Future<void> _capture(
  WidgetTester tester, {
  required ReadingSpeechEngine engine,
  required String fileName,
  int skipSentences = 0,
}) async {
  tester.view.physicalSize = const Size(1080, 2400);
  tester.view.devicePixelRatio = 2.6;
  addTearDown(tester.view.reset);

  final boundaryKey = GlobalKey();

  await tester.runAsync(() async {
    await tester.pumpWidget(
      RepaintBoundary(
        key: boundaryKey,
        child: MaterialApp(
          debugShowCheckedModeBanner: false,
          theme: AppTheme.darkTheme,
          home: Directionality(
            textDirection: TextDirection.rtl,
            child: ReadingPracticeScreen(
              storyId: 'story_a1_01',
              speechEngine: engine,
              ensureMicPermission: () async => true,
            ),
          ),
        ),
      ),
    );
    await tester.pump();
    for (var i = 0; i < skipSentences; i++) {
      await tester.tap(find.text('تخطى'));
      await tester.pump();
    }
    await tester.tap(find.byKey(const Key('reading-record-button')));
    await tester.pump();
    await Future<void>.delayed(const Duration(milliseconds: 400));
    await tester.pump();
  });

  late Uint8List bytes;
  await tester.runAsync(() async {
    final boundary = boundaryKey.currentContext!.findRenderObject() as RenderRepaintBoundary;
    final image = await boundary.toImage(pixelRatio: 2.0);
    final data = await image.toByteData(format: ui.ImageByteFormat.png);
    bytes = Uint8List.view(data!.buffer);
  });

  final dir = Directory('build/screenshots')..createSync(recursive: true);
  File('${dir.path}/$fileName').writeAsBytesSync(bytes);
  expect(bytes.length, greaterThan(10000));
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
