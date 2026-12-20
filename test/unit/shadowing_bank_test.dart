import 'dart:io';

import 'package:befahm/core/services/phrase_audio_assets.dart';
import 'package:befahm/data/datasources/local/content/shadowing_sentences_data.dart';
import 'package:flutter_test/flutter_test.dart';

/// بنك جمل «الظل الصوتي»: كل جملة خاص يكون عندها ملف صوت مرفق، ومعنى عربي،
/// ومجال معروف — وإلا الشاشة كتوعد بحاجة ما كايناش.
void main() {
  test('every sentence has the bundled clear-voice audio file', () {
    final missing = <String>[];
    for (final sentence in ShadowingSentencesData.sentences) {
      final file = File(PhraseAudioAssets.assetPathFor(sentence.en));
      if (!file.existsSync()) missing.add(sentence.en);
    }
    expect(missing, isEmpty, reason: 'جمل بلا ملف صوت: $missing');
  });

  test('bank has no duplicates and every field is filled', () {
    final seen = <String>{};
    for (final sentence in ShadowingSentencesData.sentences) {
      expect(seen.add(sentence.en), isTrue, reason: 'جملة مكررة: ${sentence.en}');
      expect(sentence.ar.trim(), isNotEmpty);
      expect(sentence.word.trim(), isNotEmpty);
      expect(sentence.level, anyOf('A1', 'A2', 'B1'));
    }
    expect(ShadowingSentencesData.sentences.length, greaterThanOrEqualTo(50));
  });

  test('topics cover every sentence and have Arabic labels', () {
    for (final sentence in ShadowingSentencesData.sentences) {
      expect(ShadowingSentencesData.topics, contains(sentence.topic));
      expect(ShadowingSentencesData.topicNamesAr[sentence.topic], isNotNull);
    }
  });

  test('filtering by topic returns only that topic', () {
    final travel = ShadowingSentencesData.byTopic('travel');
    expect(travel, isNotEmpty);
    expect(travel.every((s) => s.topic == 'travel'), isTrue);
    expect(ShadowingSentencesData.byTopic('all').length,
        ShadowingSentencesData.sentences.length);
  });
}
