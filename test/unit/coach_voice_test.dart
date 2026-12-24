import 'package:befahm/core/services/coach_voice_service.dart';
import 'package:befahm/core/services/say_it_engine.dart';
import 'package:flutter_test/flutter_test.dart';

/// صوت المدرب: اختيار لغة العربية والـfallback للإنجليزية.
void main() {
  group('اختيار لغة عربية', () {
    test('كيفضّل المغربية على الفصحى', () {
      expect(
        CoachVoiceService.pickArabicLocale(['en-US', 'ar-SA', 'ar-MA']),
        'ar-MA',
      );
    });

    test('كيقبل الشرطة التحتية', () {
      expect(CoachVoiceService.pickArabicLocale(['en_US', 'ar_SA']), 'ar-SA');
    });

    test('إلا ما كانتش لغة من اللائحة، كياخد أي عربية متوفرة', () {
      expect(CoachVoiceService.pickArabicLocale(['en-US', 'ar-IQ']), 'ar-IQ');
    });

    test('بلا عربية كيرجع null (يعني fallback إنجليزي)', () {
      expect(CoachVoiceService.pickArabicLocale(['en-US', 'en-GB', 'fr-FR']), isNull);
      expect(CoachVoiceService.pickArabicLocale(const []), isNull);
    });
  });

  group('جمل المدرب', () {
    test('بالعربية', () {
      final line = CoachVoiceService.announceLine(
        CoachVoiceLanguage.arabic,
        'أنا جوعان',
        isNext: false,
      );
      expect(line, contains('قول'));
      expect(line, contains('أنا جوعان'));
      expect(
        CoachVoiceService.announceLine(
          CoachVoiceLanguage.arabic,
          'أنا جوعان',
          isNext: true,
        ),
        contains('دابا'),
      );
    });

    test('بالإنجليزية إلا ما كانش صوت عربي (المدرب ما كيسكتش)', () {
      final line = CoachVoiceService.announceLine(
        CoachVoiceLanguage.english,
        'أنا جوعان',
        isNext: false,
      );
      expect(line.toLowerCase(), contains('say'));
      expect(line, isNot(contains('أنا جوعان')));
    });

    test('جواب صحيح: تشجيع، وجواب غالط: عاود', () {
      final correct = CoachVoiceService.verdictLine(
        CoachVoiceLanguage.arabic,
        SayItVerdict.correct,
        correctCount: 0,
      );
      expect(correct, contains('صحيحة'));
      expect(
        CoachVoiceService.verdictLine(
          CoachVoiceLanguage.arabic,
          SayItVerdict.wrong,
          correctCount: 0,
        ),
        'عاود.',
      );
      expect(
        CoachVoiceService.verdictLine(
          CoachVoiceLanguage.english,
          SayItVerdict.wrong,
          correctCount: 0,
        ),
        'Try again.',
      );
    });
  });
}
