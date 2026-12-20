import 'package:flutter_test/flutter_test.dart';
import 'package:befahm/core/services/phrase_audio_assets.dart';
import 'package:befahm/core/services/voice_pack_service.dart';

/// الجمل المولّدة: المفتاح ديال الملف ثابت، والتطبيع كيوحّد الفراغات.
void main() {
  test('the same sentence always maps to the same file key', () {
    final a = PhraseAudioAssets.keyFor('Hello, how are you?');
    final b = PhraseAudioAssets.keyFor('  Hello,   how are you?  ');
    expect(a, b);
    expect(a.length, 16);
    expect(PhraseAudioAssets.assetPathFor('Hello, how are you?'),
        'assets/audio/sentences/$a.ogg');
  });

  test('different sentences get different keys', () {
    expect(PhraseAudioAssets.keyFor('I wake up at seven.'),
        isNot(PhraseAudioAssets.keyFor('I go to work by bus.')));
  });

  test('normalize collapses whitespace and trims', () {
    expect(PhraseAudioAssets.normalize('  a   b \n c '), 'a b c');
  });

  test('an empty sentence resolves to null', () async {
    expect(await PhraseAudioAssets.resolveBundled('   '), isNull);
  });

  test('the pack is inert until a url and checksum are configured', () {
    expect(VoicePackService.isConfigured, isFalse);
    expect(VoicePackService.packUrl, isEmpty);
  });
}
