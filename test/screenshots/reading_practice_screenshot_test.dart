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

/// محرك صوت وهمي: كيرجع جملة فيها غلطة وحدة وكلمة قريبة، باش التلوين يبان
/// فالتصويرة (بلا ميكروفون وبلا موديل ف الاختبار).
class _FakeReadingEngine implements ReadingSpeechEngine {
  _FakeReadingEngine(this.transcript);

  final String transcript;
  bool _listening = false;

  @override
  bool get isListening => _listening;

  @override
  bool get isAvailable => true;

  @override
  Future<bool> initialize({
    ReadingSpeechErrorCallback? onError,
    void Function(String status)? onStatus,
  }) async =>
      true;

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
    onResult(transcript, true, 0.78);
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

  testWidgets('reading practice screen colors words and renders to a PNG', (tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.6;
    addTearDown(tester.view.reset);

    final boundaryKey = GlobalKey();
    final engine = _FakeReadingEngine('I wake up at seven every morin');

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
      await tester.tap(find.byKey(const Key('reading-record-button')));
      await tester.pump();
      await Future<void>.delayed(const Duration(milliseconds: 400));
      await tester.pump();
    });

    expect(find.byKey(const Key('reading-words')), findsOneWidget);
    expect(find.byKey(const Key('reading-score')), findsOneWidget);
    expect(find.textContaining('غلطة'), findsWidgets);

    late Uint8List bytes;
    await tester.runAsync(() async {
      final boundary = boundaryKey.currentContext!.findRenderObject() as RenderRepaintBoundary;
      final image = await boundary.toImage(pixelRatio: 2.0);
      final data = await image.toByteData(format: ui.ImageByteFormat.png);
      bytes = Uint8List.view(data!.buffer);
    });

    final dir = Directory('build/screenshots')..createSync(recursive: true);
    File('${dir.path}/reading_practice.png').writeAsBytesSync(bytes);
    expect(bytes.length, greaterThan(10000));
  });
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
