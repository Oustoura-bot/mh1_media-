import 'package:flutter_test/flutter_test.dart';
import 'package:english_journey_60/core/content/phonics_data.dart';

void main() {
  test('44 sounds: 12 vowels, 8 diphthongs, 24 consonants, each with words and a tip', () {
    int c(String k) => PhonicsData.sounds.where((s) => s.kind == k).length;
    expect(PhonicsData.sounds.length, 44);
    expect(c('vowel'), 12);
    expect(c('diphthong'), 8);
    expect(c('consonant'), 24);
    for (final s in PhonicsData.sounds) {
      expect(s.words.length, 3);
      expect(s.tipAr.isNotEmpty, true);
    }
    expect(PhonicsData.pairs.isNotEmpty, true);
  });
}
