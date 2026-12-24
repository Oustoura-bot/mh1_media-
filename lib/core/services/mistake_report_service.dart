import '../../domain/models/progress_models.dart';
import 'vocabulary_index.dart';

/// سطر فصفحة «شنو كنغلط فيه»: كلمة غلط فيها المتعلم، شحال من مرة، وشنو معناها.
class MistakeEntry {
  const MistakeEntry({
    required this.cardId,
    required this.wordEn,
    required this.meaningAr,
    required this.failures,
    required this.boxNumber,
    this.phonetic = '',
  });

  final String cardId;
  final String wordEn;
  final String meaningAr;
  final int failures;

  /// الصندوق اللي فيه الكلمة دابا (1 = مازال ما تثبتاتش).
  final int boxNumber;
  final String phonetic;

  /// كلمة محتاجة تركيز بزاف: غلطات كثيرة ولا مازال فالصندوق 1.
  bool get needsFocus => failures >= 2 || boxNumber <= 1;
}

/// تقرير الأخطاء: من بطاقات المراجعة (اللي فيها فشل) لفهرس واضح.
///
/// ما كنخترعوش أخطاء: كل سطر كيجي من `failureCount` مسجل فبطاقة حقيقية،
/// والكلمة كتترجم من فهرس مفردات المنهج.
class MistakeReportService {
  const MistakeReportService._();

  /// أقصى عدد سطور فالصفحة.
  static const int defaultLimit = 20;

  static List<MistakeEntry> build(
    Iterable<ReviewCard> cards, {
    int limit = defaultLimit,
  }) {
    final entries = <MistakeEntry>[];
    for (final card in cards) {
      if (card.failureCount <= 0) continue;
      final word = VocabularyIndex.find(card.vocabularyItemId);
      final en = (word?['en'] ?? '').trim();
      final ar = (word?['ar'] ?? '').trim();
      if (en.isEmpty || ar.isEmpty) continue;
      entries.add(
        MistakeEntry(
          cardId: card.id,
          wordEn: en,
          meaningAr: ar,
          failures: card.failureCount,
          boxNumber: card.boxNumber,
          phonetic: (word?['phonetic'] ?? '').trim(),
        ),
      );
    }
    entries.sort((a, b) {
      final byFailures = b.failures.compareTo(a.failures);
      if (byFailures != 0) return byFailures;
      return a.boxNumber.compareTo(b.boxNumber);
    });
    return entries.length <= limit ? entries : entries.sublist(0, limit);
  }

  /// شحال من كلمة محتاجة تركيز (غلطات كثيرة ولا مازال فالصندوق 1).
  static int focusCount(Iterable<MistakeEntry> entries) =>
      entries.where((entry) => entry.needsFocus).length;
}
