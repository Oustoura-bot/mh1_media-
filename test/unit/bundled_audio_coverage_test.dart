import 'dart:io';

import 'package:befahm/core/services/coach_voice_service.dart';
import 'package:befahm/core/services/phrase_audio_assets.dart';
import 'package:befahm/data/datasources/local/content/grammar_data.dart';
import 'package:befahm/data/datasources/local/content/shadowing_sentences_data.dart';
import 'package:befahm/data/datasources/local/content/say_it_bank.dart';
import 'package:flutter_test/flutter_test.dart';

/// كل نص كيتنطق خاصو يكون عندو ملف صوت مرفق، وإلا التطبيق كيرجع لـTTS
/// (وهادشي هو اللي كان كيخلي النطق ضعيف).
void main() {
  test('جمل المدرب الثابتة عندها ملف صوت فـassets/audio/coach', () {
    const fixed = [
      'الآن.',
      'ما هي هذه الجملة بالإنجليزية؟',
      'أحسنت.',
      'ممتاز!',
      'عمل جيد!',
      'واصل!',
      'رائع!',
      'قريب جدًا.',
      'أعد المحاولة مرة أخرى.',
      'حاول مجددًا.',
    ];
    final missing = fixed
        .where((t) => !File(CoachVoiceService.audioPathFor(t)).existsSync())
        .toList();
    expect(missing, isEmpty, reason: 'جمل بلا ملف صوت: $missing');
  });

  test('جمل الظل الصوتي العربية (60) عندها ملف صوت', () {
    // هاد الـ60 بقاو فالمشروع كمرجع (الشاشة ما كتستعملش الصوت العربي دابا)،
    // والجمل الـ50 الجديدة عندها صوت إنجليزي فقط.
    final prompts = ShadowingSentencesData.sentences;
    expect(prompts.length, greaterThanOrEqualTo(50));
    final missing = prompts
        .where((s) => !File(CoachVoiceService.audioPathFor(s.ar)).existsSync())
        .map((s) => s.ar)
        .toList();
    expect(missing, isEmpty, reason: 'جمل عربية بلا ملف صوت: $missing');
  });

  test('جمل الدرس وأمثلة القواعد عندها ملف صوت فـassets/audio/sentences', () {
    final texts = <String>{};
    for (final lesson in GrammarData.lessons) {
      for (final example in lesson.examples) {
        if (example.en.trim().isNotEmpty) texts.add(example.en);
      }
    }
    expect(texts.length, greaterThanOrEqualTo(100));
    final missing = texts
        .where((t) => !File(PhraseAudioAssets.assetPathFor(t)).existsSync())
        .toList();
    expect(missing, isEmpty, reason: 'أمثلة بلا ملف صوت: $missing');
  });

  test('مفاتيح الصوت مستقرة (نفس النص = نفس المفتاح)', () {
    expect(CoachVoiceService.audioPathFor('الآن.'),
        CoachVoiceService.audioPathFor('  الآن.  '));
    expect(PhraseAudioAssets.keyFor('The airport is far.').length, 16);
  });
}
