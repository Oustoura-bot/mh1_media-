import 'package:flutter_test/flutter_test.dart';

import '../../lib/core/services/vocabulary_index.dart';
import '../../lib/core/services/word_lookup_service.dart';

void main() {
  group('تنقية الكلمة', () {
    test('كتحيد الترقيم والفراغات وكتصغر الحروف', () {
      expect(WordLookupService.normalize(' Passport, '), 'passport');
      expect(WordLookupService.normalize('"gate".'), 'gate');
      expect(WordLookupService.normalize('don’t'), "don't");
      expect(WordLookupService.normalize('   '), '');
      expect(WordLookupService.normalize('...'), '');
    });
  });

  group('البحث على المعنى', () {
    test('كيلقى الكلمة من فهرس المنهج مع النطق والمثال', () {
      final word = VocabularyIndex.byEn['passport'];
      expect(word, isNotNull);
      final meaning = WordLookupService.lookup('Passport,');
      expect(meaning, isNotNull);
      expect(meaning!.meaningAr.isNotEmpty, isTrue);
      expect(meaning.word.toLowerCase(), 'passport');
    });

    test('ترجمة القصة كتاخد الأولوية على فهرس المنهج', () {
      final meaning = WordLookupService.lookup(
        'gate',
        glossary: const {'gate': 'بوابة الطيارة (فهاد القصة)'},
      );
      expect(meaning, isNotNull);
      expect(meaning!.meaningAr, 'بوابة الطيارة (فهاد القصة)');
      expect(meaning.fromStoryGlossary, isTrue);
    });

    test('كلمة ما كايناش فالفهرس كترجع null (بلا معنى مخترع)', () {
      expect(WordLookupService.lookup('zzzqqq'), isNull);
      expect(WordLookupService.lookup(''), isNull);
      expect(WordLookupService.lookup('،'), isNull);
    });

    test('فهرس byEn ما كاينش فيه مداخل خاوية', () {
      for (final entry in VocabularyIndex.byEn.entries) {
        expect(entry.key.trim(), entry.key, reason: entry.key);
        expect(entry.key, entry.key.toLowerCase());
        expect((entry.value['en'] ?? '').trim().isNotEmpty, isTrue);
      }
    });
  });
}
