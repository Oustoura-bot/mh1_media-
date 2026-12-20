import 'package:befahm/core/services/audio_playback_service.dart';
import 'package:befahm/core/services/phrase_audio_assets.dart';
import 'package:flutter_test/flutter_test.dart';

/// audioplayers كيزيد `assets/` بوحدو، إذن المسار اللي كنمررو خاصو يكون
/// بلا البادئة. هاد التست كيمنع رجوع الباگ اللي كان كيخلي الصوت المرفق
/// ما كيتسمعش (كان كيرجع دايماً لـTTS).
void main() {
  test('a full asset path loses the assets/ prefix', () {
    expect(
      AudioPlaybackService.normalizeAssetPath('assets/audio/sentences/a.ogg'),
      'audio/sentences/a.ogg',
    );
  });

  test('a relative asset path stays as it is', () {
    expect(
      AudioPlaybackService.normalizeAssetPath('audio/words/w_bs_001.ogg'),
      'audio/words/w_bs_001.ogg',
    );
  });

  test('the bundled sentence path becomes a playable relative path', () {
    final full = PhraseAudioAssets.assetPathFor('Hello, how are you?');
    expect(full, startsWith('assets/'));
    expect(AudioPlaybackService.normalizeAssetPath(full), startsWith('audio/'));
  });
}
