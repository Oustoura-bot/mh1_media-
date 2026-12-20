import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../lib/presentation/screens/podcast_episode_screen.dart';
import '../../lib/presentation/screens/podcast_screen.dart';

/// صور الشاشات: كتولّد PNG فـbuild/screenshots باش نراجعو التصميم قبل الإطلاق.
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
  for (final family in const ['Tajawal', 'Roboto']) {
    final loader = FontLoader(family);
    loader.addFont(rootBundle.load('assets/fonts/Tajawal-Regular.ttf'));
    loader.addFont(rootBundle.load('assets/fonts/Tajawal-Bold.ttf'));
    await loader.load();
  }
}

void _mockAudioChannels() {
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

Widget _frame(Widget child) => RepaintBoundary(
      key: const Key('shot'),
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: ThemeData(fontFamily: 'Tajawal'),
        home: child,
      ),
    );

void main() {
  testWidgets('podcast list and episode player render', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final previousOnError = FlutterError.onError;
    FlutterError.onError = (details) {
      if (details.exception is MissingPluginException) return;
      previousOnError?.call(details);
    };
    addTearDown(() => FlutterError.onError = previousOnError);

    await _loadFonts();
    await _loadIconFont();
    _mockAudioChannels();
    tester.view.physicalSize = const Size(430 * 3, 932 * 3);
    tester.view.devicePixelRatio = 3.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(_frame(const PodcastScreen()));
    await tester.pump();
    await _shot(tester, 'podcast_list_a1');

    await tester.pumpWidget(_frame(const PodcastEpisodeScreen(episodeId: 'b1_spreadthin')));
    await tester.pump();
    await tester.tap(find.text('بين النص'));
    await tester.pump(const Duration(milliseconds: 400));
    await _shot(tester, 'podcast_episode_transcript');

    // أسئلة الفهم: كتبان من بعد الاستماع.
    await tester.pumpWidget(
        _frame(const PodcastEpisodeScreen(episodeId: 'a2_13')));
    await tester.pump();
    await tester.tap(find.text('سمعت الحلقة، وريني الأسئلة'));
    await tester.pump(const Duration(milliseconds: 300));
    await _shot(tester, 'podcast_quiz');
  });
}
