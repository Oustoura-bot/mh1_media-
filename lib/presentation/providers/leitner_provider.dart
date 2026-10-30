import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/algorithms/leitner_spaced_repetition.dart';
import '../../domain/models/progress_models.dart';
import '../providers/adaptive_quiz_provider.dart';

/// حالة محرك التكرار المتباعد لايتنر (5 صناديق)
class LeitnerState {
  final Map<String, ReviewCard> cards; // معرف البطاقة -> بيانات البطاقة
  final int activeReviewIndex;
  final int filterBox; // 0 تعني الكل، 1 إلى 5 تعني صندوق محدد
  final String selectedHobbyFilter; // 'all', 'travel', 'tech', 'football'
  final bool isSessionCompleted;

  const LeitnerState({
    required this.cards,
    this.activeReviewIndex = 0,
    this.filterBox = 0,
    this.selectedHobbyFilter = 'all',
    this.isSessionCompleted = false,
  });

  /// إحصائيات توزيع الصناديق الخمسة
  Map<int, int> get boxCounts {
    final counts = {1: 0, 2: 0, 3: 0, 4: 0, 5: 0};
    for (final card in cards.values) {
      final b = card.currentBox.clamp(1, 5);
      counts[b] = (counts[b] ?? 0) + 1;
    }
    return counts;
  }

  /// البطاقات المستحقة للمراجعة اليوم
  List<ReviewCard> get dueCards {
    final now = DateTime.now();
    return cards.values.where((c) {
      if (selectedHobbyFilter != 'all' && c.cardType != selectedHobbyFilter) {
        return false;
      }
      return c.nextReviewDate.isBefore(now) || c.nextReviewDate.day == now.day;
    }).toList();
  }

  /// نسبة الحفظ في الذاكرة طويلة المدى (الصندوقين 4 و 5)
  double get longTermMasteryPercentage {
    if (cards.isEmpty) return 0.0;
    final masteredCount = cards.values.where((c) => c.currentBox >= 4).length;
    return (masteredCount / cards.length) * 100.0;
  }

  LeitnerState copyWith({
    Map<String, ReviewCard>? cards,
    int? activeReviewIndex,
    int? filterBox,
    String? selectedHobbyFilter,
    bool? isSessionCompleted,
  }) {
    return LeitnerState(
      cards: cards ?? this.cards,
      activeReviewIndex: activeReviewIndex ?? this.activeReviewIndex,
      filterBox: filterBox ?? this.filterBox,
      selectedHobbyFilter: selectedHobbyFilter ?? this.selectedHobbyFilter,
      isSessionCompleted: isSessionCompleted ?? this.isSessionCompleted,
    );
  }
}

class LeitnerNotifier extends StateNotifier<LeitnerState> {
  LeitnerNotifier() : super(LeitnerState(cards: _seedInitialCards()));

  /// إنشاء بطاقات أولية موزعة استناداً لمنطق التكرار المتباعد
  static Map<String, ReviewCard> _seedInitialCards() {
    final now = DateTime.now();
    final initialList = [
      // السفر
      ReviewCard(id: 'c_tr_1', userId: 'user_1', lessonId: 'travel_1', cardType: 'travel', currentBox: 1, easeFactor: 2.5, consecutiveSuccess: 0, failureCount: 0, lastReviewDate: now, nextReviewDate: now),
      ReviewCard(id: 'c_tr_2', userId: 'user_1', lessonId: 'travel_1', cardType: 'travel', currentBox: 2, easeFactor: 2.5, consecutiveSuccess: 1, failureCount: 0, lastReviewDate: now, nextReviewDate: now.add(const Duration(days: 3))),
      ReviewCard(id: 'c_tr_3', userId: 'user_1', lessonId: 'travel_2', cardType: 'travel', currentBox: 3, easeFactor: 2.6, consecutiveSuccess: 2, failureCount: 0, lastReviewDate: now, nextReviewDate: now.add(const Duration(days: 7))),
      ReviewCard(id: 'c_tr_4', userId: 'user_1', lessonId: 'travel_3', cardType: 'travel', currentBox: 4, easeFactor: 2.7, consecutiveSuccess: 3, failureCount: 0, lastReviewDate: now, nextReviewDate: now.add(const Duration(days: 14))),
      ReviewCard(id: 'c_tr_5', userId: 'user_1', lessonId: 'travel_4', cardType: 'travel', currentBox: 5, easeFactor: 2.8, consecutiveSuccess: 4, failureCount: 0, lastReviewDate: now, nextReviewDate: now.add(const Duration(days: 30))),
      // التقنية
      ReviewCard(id: 'c_tc_1', userId: 'user_1', lessonId: 'tech_1', cardType: 'tech', currentBox: 1, easeFactor: 2.5, consecutiveSuccess: 0, failureCount: 0, lastReviewDate: now, nextReviewDate: now),
      ReviewCard(id: 'c_tc_2', userId: 'user_1', lessonId: 'tech_2', cardType: 'tech', currentBox: 3, easeFactor: 2.6, consecutiveSuccess: 2, failureCount: 0, lastReviewDate: now, nextReviewDate: now.add(const Duration(days: 7))),
      ReviewCard(id: 'c_tc_3', userId: 'user_1', lessonId: 'tech_3', cardType: 'tech', currentBox: 5, easeFactor: 2.9, consecutiveSuccess: 5, failureCount: 0, lastReviewDate: now, nextReviewDate: now.add(const Duration(days: 30))),
      // كرة القدم
      ReviewCard(id: 'c_fb_1', userId: 'user_1', lessonId: 'fb_1', cardType: 'football', currentBox: 2, easeFactor: 2.5, consecutiveSuccess: 1, failureCount: 0, lastReviewDate: now, nextReviewDate: now.add(const Duration(days: 3))),
      ReviewCard(id: 'c_fb_2', userId: 'user_1', lessonId: 'fb_2', cardType: 'football', currentBox: 4, easeFactor: 2.7, consecutiveSuccess: 3, failureCount: 0, lastReviewDate: now, nextReviewDate: now.add(const Duration(days: 14))),
    ];

    return {for (var card in initialList) card.id: card};
  }

  /// مزامنة الصناديق وتصنيف البطاقات وفق نتائج الاختبار التكيفي
  /// نسبة إتقان المهارة ترفع البطاقة إلى الصندوق المناسب
  void syncWithAdaptiveQuizResults(Map<String, double> skillScores) {
    final updated = Map<String, ReviewCard>.from(state.cards);
    final now = DateTime.now();

    updated.forEach((key, card) {
      double score = skillScores[card.cardType] ?? 60.0;
      int targetBox;
      int interval;

      if (score >= 90.0) {
        targetBox = 5; // إتقان كامل
        interval = 30;
      } else if (score >= 75.0) {
        targetBox = 4; // مستوى عالي
        interval = 14;
      } else if (score >= 60.0) {
        targetBox = 3; // مستوى متوسط
        interval = 7;
      } else if (score >= 40.0) {
        targetBox = 2; // مستوى أولي
        interval = 3;
      } else {
        targetBox = 1; // بحاجة لمراجعة يومية
        interval = 1;
      }

      updated[key] = ReviewCard(
        id: card.id,
        userId: card.userId,
        lessonId: card.lessonId,
        cardType: card.cardType,
        currentBox: targetBox,
        easeFactor: card.easeFactor,
        consecutiveSuccess: card.consecutiveSuccess,
        failureCount: card.failureCount,
        lastReviewDate: now,
        nextReviewDate: now.add(Duration(days: interval)),
      );
    });

    state = state.copyWith(cards: updated);
  }

  /// تسجيل مراجعة بطاقة (نجاح أو إخفاق) وتحديث الصندوق
  void recordReview(String cardId, bool isSuccess) {
    final card = state.cards[cardId];
    if (card == null) return;

    final result = LeitnerSpacedRepetition.calculateNextReview(
      isSuccess: isSuccess,
      currentBox: card.currentBox,
      currentEaseFactor: card.easeFactor,
      consecutiveSuccess: card.consecutiveSuccess,
      failureCount: card.failureCount,
      lastReviewDate: DateTime.now(),
    );

    final updatedCard = ReviewCard(
      id: card.id,
      userId: card.userId,
      lessonId: card.lessonId,
      cardType: card.cardType,
      currentBox: result.nextBox.clamp(1, 5),
      easeFactor: result.easeFactor,
      consecutiveSuccess: result.consecutiveSuccess,
      failureCount: result.failureCount,
      lastReviewDate: DateTime.now(),
      nextReviewDate: result.nextReviewDate,
    );

    final updatedMap = Map<String, ReviewCard>.from(state.cards);
    updatedMap[cardId] = updatedCard;

    state = state.copyWith(cards: updatedMap);
  }

  void setHobbyFilter(String hobby) {
    state = state.copyWith(selectedHobbyFilter: hobby);
  }

  void setBoxFilter(int box) {
    state = state.copyWith(filterBox: box);
  }
}

final leitnerProvider = StateNotifierProvider<LeitnerNotifier, LeitnerState>((ref) {
  return LeitnerNotifier();
});
