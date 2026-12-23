import 'vocabulary_index.dart';

/// معنى كلمة إنجليزية كما كيبان فـ«دوس على أي كلمة».
class WordMeaning {
  const WordMeaning({
    required this.word,
    required this.meaningAr,
    this.phonetic = '',
    this.exampleEn = '',
    this.fromStoryGlossary = false,
  });

  /// الكلمة بعد التطبيع (بلا ترقيم، حروف صغيرة).
  final String word;

  /// المعنى بالعربية.
  final String meaningAr;

  /// النطق التقريبي بالحروف اللاتينية (اختياري).
  final String phonetic;

  /// مثال إنجليزي من المنهج (اختياري).
  final String exampleEn;

  /// واش المعنى جا من ترجمة القصة (ماشي من فهرس المفردات).
  final bool fromStoryGlossary;

  bool get hasPhonetic => phonetic.trim().isNotEmpty;
  bool get hasExample => exampleEn.trim().isNotEmpty;
}

/// بحث محلي على معنى كلمة: بلا إنترنت وبلا أي خدمة خارجية.
///
/// الترتيب:
/// 1. ترجمة القصة (glossary) إلا كانت الشاشة كتعرض قصة؛
/// 2. فهرس مفردات المنهج (نفس الكلمات اللي فالدروس والمراجعة).
///
/// الكلمات اللي ما كايناش فالفهرس كترجع null، والشاشة كتقول للمتعلم
/// بلي ما لقيناش المعنى، ولكن كتخلي الصوت يخدم (TTS محلي).
class WordLookupService {
  const WordLookupService._();

  static final RegExp _punctuation = RegExp(r"^[^A-Za-z]+|[^A-Za-z]+$");

  /// تنقية الكلمة من الترقيم: «Passport,» كتولي «passport».
  static String normalize(String raw) {
    var word = raw.trim();
    if (word.isEmpty) return '';
    word = word.replaceAll(RegExp(r'[’‘]'), "'");
    word = word.replaceAll(_punctuation, '');
    return word.toLowerCase();
  }

  static WordMeaning? lookup(
    String rawWord, {
    Map<String, String>? glossary,
  }) {
    final word = normalize(rawWord);
    if (word.isEmpty) return null;

    final story = glossary?[word];
    if (story != null && story.trim().isNotEmpty) {
      return WordMeaning(
        word: word,
        meaningAr: story.trim(),
        fromStoryGlossary: true,
      );
    }

    final entry = VocabularyIndex.byEn[word];
    if (entry == null) return null;
    final meaning = (entry['ar'] ?? '').trim();
    if (meaning.isEmpty) return null;
    return WordMeaning(
      word: (entry['en'] ?? word).trim(),
      meaningAr: meaning,
      phonetic: (entry['phonetic'] ?? '').trim(),
      exampleEn: (entry['example'] ?? '').trim(),
    );
  }
}
