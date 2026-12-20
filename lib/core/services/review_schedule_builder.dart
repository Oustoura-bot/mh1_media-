import '../../data/datasources/local/content/comprehensive_curriculum_data.dart';
import '../../domain/models/progress_models.dart';

/// كلمة من المنهج جاهزة باش تدخل جدول المراجعة المتباعدة.
class ReviewWordSeed {
  const ReviewWordSeed({
    required this.id,
    required this.lessonId,
    required this.topicKey,
    required this.wordEn,
    required this.meaningAr,
  });

  final String id;
  final String lessonId;
  final String topicKey;
  final String wordEn;
  final String meaningAr;
}

/// نتيجة بناء جدول المراجعة: البطاقات الجديدة + شحال من كلمة حقيقية.
class ReviewScheduleBuildResult {
  const ReviewScheduleBuildResult({
    required this.cards,
    required this.realWordCount,
    required this.newCardsCount,
    required this.removedSampleCount,
    required this.replacedSamples,
  });

  final Map<String, ReviewCard> cards;
  final int realWordCount;
  final int newCardsCount;
  final int removedSampleCount;

  /// واش تبدلو البطاقات التجريبية بكلمات حقيقية.
  final bool replacedSamples;

  bool get changed => newCardsCount > 0 || removedSampleCount > 0;
}

/// كيبني جدول المراجعة من كلمات المتعلم الحقيقية (دروس المنهج)، وكيحيد
/// البطاقات التجريبية اللي كان فيها التطبيق.
///
/// ما كيمسحش تقدم كاين: كل بطاقة حقيقية ديجا محفوظة كتبقى كيفما هي
/// (الصندوق، الفاصل، موعد المراجعة)، وغير الكلمات الجديدة كتزاد.
class ReviewScheduleBuilder {
  const ReviewScheduleBuilder._();

  /// معرفات البطاقات التجريبية اللي كانت مزروعة فالتطبيق من قبل.
  static const Set<String> sampleCardIds = <String>{
    'c_tr_1',
    'c_tr_2',
    'c_tr_3',
    'c_tr_4',
    'c_tr_5',
    'c_tc_1',
    'c_tc_2',
    'c_tc_3',
    'c_fb_1',
    'c_fb_2',
  };

  static bool isSampleCard(ReviewCard card) =>
      sampleCardIds.contains(card.id) || card.userId == 'user_1';

  /// كلمات درس واحد. [coreOnly] كتخلي غير الكلمات «الأساسية» ديال الجلسة
  /// اليومية (اللي كتبقى واجب المتعلم)، ماشي كلمات «التوسّع».
  static List<ReviewWordSeed> wordsFromLesson(
    CurriculumLessonData lesson, {
    bool coreOnly = false,
  }) {
    final vocabulary = coreOnly
        ? lesson.vocabulary.take(lesson.coreWordCount)
        : lesson.vocabulary;
    final seeds = <ReviewWordSeed>[];
    final seen = <String>{};
    for (final word in vocabulary) {
      final id = (word['id'] ?? '').trim();
      final en = (word['en'] ?? '').trim();
      if (id.isEmpty || en.isEmpty || !seen.add(id)) continue;
      seeds.add(
        ReviewWordSeed(
          id: id,
          lessonId: lesson.id,
          topicKey: lesson.topicKey,
          wordEn: en,
          meaningAr: (word['ar'] ?? '').trim(),
        ),
      );
    }
    return seeds;
  }

  /// كلمات كل درس من دروس المنهج.
  static List<ReviewWordSeed> wordsFromLessons(Iterable<CurriculumLessonData> lessons) {
    final seeds = <ReviewWordSeed>[];
    final seen = <String>{};
    for (final lesson in lessons) {
      for (final word in lesson.vocabulary) {
        final id = (word['id'] ?? '').trim();
        final en = (word['en'] ?? '').trim();
        if (id.isEmpty || en.isEmpty || !seen.add(id)) continue;
        seeds.add(
          ReviewWordSeed(
            id: id,
            lessonId: lesson.id,
            topicKey: lesson.topicKey,
            wordEn: en,
            meaningAr: (word['ar'] ?? '').trim(),
          ),
        );
      }
    }
    return seeds;
  }

  /// كيبني الجدول الجديد.
  ///
  /// [newWordsPerDay] كتحدد شحال من كلمة جديدة كتولي مستحقة فكل نهار، باش
  /// ما يتلزقش المتعلم ب 60 كلمة مرة وحدة، وتبقى الجلسة اليومية ~10 كلمات.
  static ReviewScheduleBuildResult build({
    required String userId,
    required List<ReviewWordSeed> words,
    required Iterable<ReviewCard> existing,
    DateTime? now,
    int newWordsPerDay = 10,
  }) {
    final reference = now ?? DateTime.now();
    final today = DateTime(reference.year, reference.month, reference.day);
    final perDay = newWordsPerDay < 1 ? 1 : newWordsPerDay;

    final kept = <String, ReviewCard>{};
    var removedSamples = 0;
    var realExisting = 0;
    for (final card in existing) {
      if (isSampleCard(card)) {
        removedSamples++;
        continue;
      }
      kept[card.id] = card;
      realExisting++;
    }

    final knownVocabularyIds = <String>{
      for (final card in kept.values) card.vocabularyItemId,
    };

    var added = 0;
    for (final word in words) {
      if (!knownVocabularyIds.add(word.id)) continue;
      final dueAt = today.add(Duration(days: added ~/ perDay));
      final card = ReviewCard(
        id: 'rc_${word.id}',
        userId: userId,
        vocabularyItemId: word.id,
        hobbyId: word.topicKey,
        boxNumber: 1,
        intervalDays: 1,
        easeFactor: 2.5,
        repetitionCount: 0,
        failureCount: 0,
        lastReviewedAt: reference.subtract(const Duration(days: 1)),
        nextReviewAt: dueAt,
        currentContextEn: 'definition',
        masteryStateCode: 'not_started',
      );
      kept[card.id] = card;
      added++;
    }

    return ReviewScheduleBuildResult(
      cards: kept,
      realWordCount: realExisting + added,
      newCardsCount: added,
      removedSampleCount: removedSamples,
      replacedSamples: removedSamples > 0 && realExisting == 0,
    );
  }
}
