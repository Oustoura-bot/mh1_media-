import '../../data/datasources/local/content/comprehensive_curriculum_data.dart';
import '../../data/datasources/local/content/extra_practice_data.dart';
import '../../data/datasources/local/content/legacy_vocabulary_data.dart';

/// فهرس المفردات: من `vocabularyItemId` (اللي كيتخزن فبطاقات المراجعة)
/// لكلمة إنجليزية ومعناها بالعربية.
///
/// كيتبنى مرة وحدة وكيتعاود يستعمل (الودجت، ومستقبلاً أي شاشة أخرى).
class VocabularyIndex {
  const VocabularyIndex._();

  static Map<String, Map<String, String>>? _byId;
  static Map<String, Map<String, String>>? _byEn;
  static List<Map<String, String>>? _ordered;

  static List<Map<String, String>> get _allWords {
    final cached = _ordered;
    if (cached != null) return cached;
    final words = <Map<String, String>>[];
    for (final lesson in ComprehensiveCurriculumData.allLessons) {
      for (final word in lesson.vocabulary) {
        final en = (word['en'] ?? '').trim();
        if (en.isEmpty) continue;
        words.add(<String, String>{
          'id': (word['id'] ?? '').trim(),
          'en': en,
          'ar': (word['ar'] ?? '').trim(),
          'phonetic': (word['phonetic'] ?? '').trim(),
          'example': (word['example'] ?? '').trim(),
        });
      }
    }
    for (final lesson in ExtraPracticeData.lessons) {
      for (final word in lesson.vocabulary) {
        final en = (word['en'] ?? '').trim();
        if (en.isEmpty) continue;
        words.add(<String, String>{
          'id': (word['id'] ?? '').trim(),
          'en': en,
          'ar': (word['ar'] ?? '').trim(),
          'phonetic': (word['phonetic'] ?? '').trim(),
          'example': (word['example'] ?? '').trim(),
        });
      }
    }
    _ordered = words;
    return words;
  }

  /// id → {id, en, ar}
  static Map<String, Map<String, String>> get byId {
    final cached = _byId;
    if (cached != null) return cached;
    final map = <String, Map<String, String>>{};
    for (final word in _allWords) {
      final id = word['id'] ?? '';
      if (id.isEmpty) continue;
      map.putIfAbsent(id, () => word);
    }
    // كلمات تحيدو من المنهج حيت كانو مكررين: بطاقات المراجعة القديمة
    // مازال كتشير ليهم، فكنعرضو الكلمة الحقيقية بلاصة المعرف.
    LegacyVocabularyData.removedWords.forEach((id, word) {
      map.putIfAbsent(id, () => {
            'id': id,
            'en': word['en'] ?? '',
            'ar': word['ar'] ?? '',
          });
    });
    _byId = map;
    return map;
  }

  /// الكلمة (بحروف صغيرة) → {id, en, ar, phonetic, example}.
  ///
  /// كتستعمل فـ«دوس على أي كلمة»: المتعلم كيدوس على كلمة فقصة ولا فبودكاست
  /// وكنلقاو معناها من نفس مفردات المنهج. أول ظهور للكلمة كيربح.
  static Map<String, Map<String, String>> get byEn {
    final cached = _byEn;
    if (cached != null) return cached;
    final map = <String, Map<String, String>>{};
    for (final word in _allWords) {
      final en = (word['en'] ?? '').trim().toLowerCase();
      if (en.isEmpty) continue;
      map.putIfAbsent(en, () => word);
    }
    _byEn = map;
    return map;
  }

  static Map<String, String>? find(String? id) {
    if (id == null || id.isEmpty) return null;
    return byId[id];
  }

  /// أول كلمات المنهج: كتستعمل كـfallback فودجت «كلمة اليوم» قبل ما يكون
  /// عند المستخدم بطاقات مراجعة.
  static List<Map<String, String>> firstWords(int count) {
    final result = <Map<String, String>>[];
    final seen = <String>{};
    for (final word in _allWords) {
      final en = word['en'] ?? '';
      if (en.isEmpty || !seen.add(en)) continue;
      result.add(word);
      if (result.length >= count) break;
    }
    return result;
  }
}
