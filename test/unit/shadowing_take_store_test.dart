import 'dart:convert';
import 'dart:io';

import 'package:befahm/core/services/phrase_audio_assets.dart';
import 'package:befahm/core/services/shadowing_take_store.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Directory tempDir;
  late ShadowingTakeStore store;

  setUp(() async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    tempDir = await Directory.systemTemp.createTemp('shadowing_test_');
    store = ShadowingTakeStore(
      directoryProvider: () async => tempDir,
      prefsProvider: SharedPreferences.getInstance,
    );
  });

  tearDown(() async {
    if (tempDir.existsSync()) {
      await tempDir.delete(recursive: true);
    }
  });

  test('attempts are counted per sentence without a saved take', () async {
    final takes = await store.recordAttempt('Hello, how are you?');
    final key = PhraseAudioAssets.keyFor('Hello, how are you?');
    expect(takes[key]?.attempts, 1);
    expect(takes[key]?.hasTake, isFalse);

    final again = await store.recordAttempt('Hello, how are you?');
    expect(again[key]?.attempts, 2);
  });

  test('saving a best take copies the recording into the app folder', () async {
    final source = File('${tempDir.path}/recording.m4a');
    await source.writeAsBytes(List<int>.filled(64, 7));

    final takes = await store.saveBest(
      sentenceEn: 'Please sit down.',
      recordedPath: source.path,
    );
    final key = PhraseAudioAssets.keyFor('Please sit down.');
    final saved = takes[key];
    expect(saved, isNotNull);
    expect(saved!.hasTake, isTrue);
    expect(saved.path, endsWith('$key.m4a'));
    expect(File(saved.path!).existsSync(), isTrue);
  });

  test('saving a take for a missing file throws', () async {
    expect(
      () => store.saveBest(
        sentenceEn: 'Please sit down.',
        recordedPath: '${tempDir.path}/nope.m4a',
      ),
      throwsA(isA<StateError>()),
    );
  });

  test('removing a take deletes the file and keeps the attempt count', () async {
    final source = File('${tempDir.path}/recording.m4a');
    await source.writeAsBytes(List<int>.filled(32, 1));
    await store.recordAttempt('Please sit down.');
    final saved = await store.saveBest(
      sentenceEn: 'Please sit down.',
      recordedPath: source.path,
    );
    final key = PhraseAudioAssets.keyFor('Please sit down.');
    final path = saved[key]!.path!;

    final after = await store.removeTake('Please sit down.');
    expect(after[key]?.hasTake, isFalse);
    expect(after[key]?.attempts, 1);
    expect(File(path).existsSync(), isFalse);
  });

  test('index survives a broken JSON value', () {
    expect(ShadowingTakeStore.decodeIndex('not json'), isEmpty);
    expect(ShadowingTakeStore.decodeIndex(null), isEmpty);
    final encoded = ShadowingTakeStore.encodeIndex(<String, ShadowingTake>{
      'abc': ShadowingTake(
        sentenceKey: 'abc',
        path: '/tmp/x.m4a',
        savedAt: DateTime(2026, 12, 20),
        attempts: 3,
      ),
    });
    final decoded = jsonDecode(encoded) as Map<String, dynamic>;
    expect((decoded['abc'] as Map<String, dynamic>)['attempts'], 3);
  });
}
