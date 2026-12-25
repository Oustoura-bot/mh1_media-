import 'package:befahm/core/services/coach_voice_service.dart';
import 'package:befahm/core/services/tts_router.dart';
import 'package:flutter_test/flutter_test.dart';

/// توجيه النطق: النص الإنجليزي دايماً للمحرك الإنجليزي، والعربي للمحرك العربي.
/// هاد التيست كيمنع أن تتقرا جملة إنجليزية بصوت عربي (ولا العكس).
void main() {
  group('كشف لغة النص', () {
    test('النص العربي كيتعرف عليه', () {
      expect(CoachVoiceService.containsArabic('الآن. أنا جوعان'), isTrue);
      expect(CoachVoiceService.containsArabic('صحيح، أحسنت.'), isTrue);
      expect(TtsRouter.languageFor('أعد المحاولة.'), CoachVoiceLanguage.arabic);
    });

    test('النص الإنجليزي ماشي عربي', () {
      expect(CoachVoiceService.containsArabic('Say this sentence in English.'), isFalse);
      expect(CoachVoiceService.containsArabic('Please show me your passport.'), isFalse);
      expect(TtsRouter.languageFor('The airport is far from here.'), CoachVoiceLanguage.english);
    });

    test('أرقام ورموز بلا حروف = إنجليزي', () {
      expect(TtsRouter.languageFor('12345 ?!'), CoachVoiceLanguage.english);
      expect(TtsRouter.languageFor(''), CoachVoiceLanguage.english);
    });

    test('نص مختلط فيه عربية = عربي', () {
      expect(TtsRouter.languageFor('قل: I am hungry'), CoachVoiceLanguage.arabic);
    });
  });

  group('التوجيه للمحرك المناسب', () {
    test('النص الإنجليزي كيمشي غير للمحرك الإنجليزي', () async {
      final arabic = <String>[];
      final english = <String>[];
      final router = TtsRouter(
        speakArabic: (text, {rate}) async {
          arabic.add(text);
          return true;
        },
        speakEnglish: (text, {rate}) async {
          english.add(text);
          return true;
        },
      );

      expect(await router.speak('Please show me your passport.'), isTrue);
      expect(english, ['Please show me your passport.']);
      expect(arabic, isEmpty);
    });

    test('النص العربي كيمشي غير للمحرك العربي', () async {
      final arabic = <String>[];
      final english = <String>[];
      final router = TtsRouter(
        speakArabic: (text, {rate}) async {
          arabic.add(text);
          return true;
        },
        speakEnglish: (text, {rate}) async {
          english.add(text);
          return true;
        },
      );

      expect(await router.speak('قل هذه الجملة بالإنجليزية. أنا جوعان'), isTrue);
      expect(arabic, ['قل هذه الجملة بالإنجليزية. أنا جوعان']);
      expect(english, isEmpty);
    });

    test('الجمل الثابتة ديال المدرب كلها عربية', () {
      const lines = [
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
      for (final line in lines) {
        expect(TtsRouter.languageFor(line), CoachVoiceLanguage.arabic,
            reason: 'جملة المفروض تتقرا بالعربي: $line');
      }
    });

    test('جمل say-it الإنجليزية كلها كتمشي للإنجليزي', () {
      const prompts = [
        'Could you please show me your passport?',
        'I would like a window seat, please.',
        'Where is the boarding gate?',
      ];
      for (final prompt in prompts) {
        expect(TtsRouter.languageFor(prompt), CoachVoiceLanguage.english,
            reason: 'جملة المفروض تتقرا بالإنجليزي: $prompt');
      }
    });

    test('جملة إنجليزية فيها كلمة عربية كتتقرا بالعربي (ما تتخلطش)', () async {
      final arabic = <String>[];
      final english = <String>[];
      final router = TtsRouter(
        speakArabic: (text, {rate}) async {
          arabic.add(text);
          return true;
        },
        speakEnglish: (text, {rate}) async {
          english.add(text);
          return true;
        },
      );
      await router.speak('قل: passport');
      expect(arabic.length, 1);
      expect(english, isEmpty);
    });

    test('نص خاوي ما كيتنطقش', () async {
      final router = TtsRouter(
        speakArabic: (text, {rate}) async => true,
        speakEnglish: (text, {rate}) async => true,
      );
      expect(await router.speak('   '), isFalse);
    });
  });
}
