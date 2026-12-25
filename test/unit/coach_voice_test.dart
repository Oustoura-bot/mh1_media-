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
      expect(line, startsWith('ما هي هذه الجملة بالإنجليزية؟'));
      expect(line, contains('أنا جوعان'));
      expect(
        CoachVoiceService.announceLine(
          CoachVoiceLanguage.arabic,
          'أنا جوعان',
          isNext: true,
        ),
        startsWith('الآن.'),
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
      expect(correct, startsWith('أحسنت.'));
      expect(
        CoachVoiceService.verdictLine(
          CoachVoiceLanguage.arabic,
          SayItVerdict.wrong,
          correctCount: 0,
        ),
        'أعد المحاولة مرة أخرى.',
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

  group('الفصحى فالجمل المنطوقة', () {
    test('ما كايناش كلمات دارجة', () {
      const darija = [
        'دابا',
        'مزيان',
        'عاود',
        'كمّل',
        'هكا',
        'زوينة',
        'برافو',
        'بزاف',
        'دغيا',
        'شنو',
        'ديال',
        'كيدير',
      ];
      final spoken = <String>[];
      for (var i = 0; i < 6; i++) {
        for (final isNext in [true, false]) {
          spoken.add(
            CoachVoiceService.announceLine(
              CoachVoiceLanguage.arabic,
              'أنا جوعان',
              isNext: isNext,
            ),
          );
        }
        for (final verdict in SayItVerdict.values) {
          spoken.add(
            CoachVoiceService.verdictLine(
              CoachVoiceLanguage.arabic,
              verdict,
              correctCount: i,
            ),
          );
        }
      }
      for (final line in spoken) {
        for (final word in darija) {
          expect(line.contains(word), isFalse,
              reason: 'جملة منطوقة فيها دارجة («$word»): $line');
        }
      }
    });

    test('الجمل المنطوقة فصحى وواضحة', () {
      expect(
        CoachVoiceService.announceLine(
          CoachVoiceLanguage.arabic,
          'أنا جوعان',
          isNext: true,
        ),
        startsWith('الآن.'),
      );
      expect(
        CoachVoiceService.announceLine(
          CoachVoiceLanguage.arabic,
          'أنا جوعان',
          isNext: false,
        ),
        startsWith('ما هي هذه الجملة بالإنجليزية؟'),
      );
      expect(
        CoachVoiceService.verdictLine(
          CoachVoiceLanguage.arabic,
          SayItVerdict.correct,
          correctCount: 0,
        ),
        startsWith('أحسنت.'),
      );
      expect(
        CoachVoiceService.verdictLine(
          CoachVoiceLanguage.arabic,
          SayItVerdict.close,
          correctCount: 0,
        ),
        'قريب جدًا.',
      );
      expect(
        CoachVoiceService.verdictLine(
          CoachVoiceLanguage.arabic,
          SayItVerdict.wrong,
          correctCount: 0,
        ),
        'أعد المحاولة مرة أخرى.',
      );
      expect(
        CoachVoiceService.verdictLine(
          CoachVoiceLanguage.arabic,
          SayItVerdict.noSpeech,
          correctCount: 0,
        ),
        'حاول مجددًا.',
      );
    });

    test('الإنجليزي ما تبدلش', () {
      expect(
        CoachVoiceService.announceLine(
          CoachVoiceLanguage.english,
          'أنا جوعان',
          isNext: true,
        ),
        'Now. Say it in English.',
      );
      expect(
        CoachVoiceService.verdictLine(
          CoachVoiceLanguage.english,
          SayItVerdict.correct,
          correctCount: 0,
        ),
        startsWith('Correct. Well done!'),
      );
    });
  });
}
