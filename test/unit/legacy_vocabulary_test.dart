import 'package:flutter_test/flutter_test.dart';
import 'package:befahm/core/services/vocabulary_index.dart';
import 'package:befahm/data/datasources/local/content/comprehensive_curriculum_data.dart';
import 'package:befahm/data/datasources/local/content/legacy_vocabulary_data.dart';

/// الكلمات اللي تحيدو من المنهج (تكرار) خاصهم يبقاو معروفين، حيت بطاقات
/// المراجعة ديال المستخدم القديم مازال كتشير ليهم بالمعرف.
void main() {
  test('كل كلمة قديمة عندها الإنجليزية والعربية', () {
    expect(LegacyVocabularyData.removedWords, isNotEmpty);
    LegacyVocabularyData.removedWords.forEach((id, word) {
      expect(id.startsWith('w_'), isTrue, reason: id);
      expect((word['en'] ?? '').trim().isNotEmpty, isTrue, reason: id);
      expect((word['ar'] ?? '').trim().isNotEmpty, isTrue, reason: id);
    });
  });

  test('ما كايناش كلمة قديمة مازال فالمنهج', () {
    final liveIds = <String>{};
    for (final lesson in ComprehensiveCurriculumData.allLessons) {
      for (final word in lesson.vocabulary) {
        final id = word['id'] ?? '';
        if (id.isNotEmpty) liveIds.add(id);
      }
    }
    for (final id in LegacyVocabularyData.removedWords.keys) {
      expect(liveIds.contains(id), isFalse, reason: '$id مازال فالمنهج');
    }
  });

  test('فهرس المفردات كيلقى الكلمة القديمة بلاصة المعرف الخام', () {
    final id = LegacyVocabularyData.removedWords.keys.first;
    final word = VocabularyIndex.find(id);
    expect(word, isNotNull, reason: id);
    expect((word!['en'] ?? '').trim().isNotEmpty, isTrue);
    expect(word['id'], id);
  });
}
