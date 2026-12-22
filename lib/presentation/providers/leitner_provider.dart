import 'dart:convert';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../core/algorithms/leitner_spaced_repetition.dart';
import '../../core/enums/mastery_status.dart';
import '../../core/services/review_schedule_service.dart';
import '../../data/repositories/user_session_repository.dart';
import '../../domain/models/progress_models.dart';

/// حالة محرك التكرار المتباعد لايتنر (5 صناديق تكرار مع سقف يومي وحفظ محلي)
class LeitnerState {
  final Map<String, ReviewCard> cards; // معرف البطاقة -> بيانات البطاقة
  final int activeReviewIndex;
  final int filterBox; // 0 تعني الكل المستحق اليوم، 1 إلى 5 تعني صندوقاً محدداً
  final String selectedHobbyFilter; // 'all', 'travel', 'tech', 'football' ...
  final bool isSessionCompleted;
  final int dailyReviewCap;
  final bool isLoaded;

  /// كلمات غلط فيها فهاد الجلسة: كترجع فآخر الجلسة قبل ما تسالي.
  final List<String> retryQueue;

  const LeitnerState({
    required this.cards,
    this.activeReviewIndex = 0,
    this.filterBox = 0,
    this.selectedHobbyFilter = 'all',
    this.isSessionCompleted = false,
    this.dailyReviewCap = 10,
    this.isLoaded = false,
    this.retryQueue = const <String>[],
  });

  /// إحصائيات توزيع الصناديق الخمسة
  Map<int, int> get boxCounts {
    final counts = {1: 0, 2: 0, 3: 0, 4: 0, 5: 0};
    for (final card in cards.values) {
      final b = card.boxNumber.clamp(1, 5);
      counts[b] = (counts[b] ?? 0) + 1;
    }
    return counts;
  }

  /// عدد الكلمات المتقنة (في الصندوقين 4 و 5)
  int get masteredCount => cards.values.where((c) => c.boxNumber >= 4).length;

  /// البطاقات المستحقة للمراجعة اليوم (أو داخل الصندوق المحدد عند اختيار صندوق)
  List<ReviewCard> get dueCards {
    final now = DateTime.now();
    final endOfToday = DateTime(now.year, now.month, now.day, 23, 59, 59);

    final filtered = cards.values.where((c) {
      if (selectedHobbyFilter != 'all' && c.hobbyId != selectedHobbyFilter) {
        return false;
      }
      if (filterBox > 0 && c.boxNumber != filterBox) {
        return false;
      }
      return !c.nextReviewAt.isAfter(endOfToday);
    }).toList()
      ..sort((a, b) => a.nextReviewAt.compareTo(b.nextReviewAt));

    // الكلمات اللي غلط فيها فهاد الجلسة كترجع قبل الباقي.
    final retry = <ReviewCard>[];
    for (final id in retryQueue) {
      final card = cards[id];
      if (card != null && !retry.contains(card)) retry.add(card);
    }
    final rest = filtered.where((card) => !retryQueue.contains(card.id)).toList();
    return [...retry, ...LeitnerSpacedRepetition.applyDailyCap(dueCards: rest, cap: dailyReviewCap)];
  }

  /// كل البطاقات المستحقة **بلا حد يومي**.
  ///
  /// شاشة المراجعة كتستعملها باش المتعلم يشوف ويقدر يراجع كل اللي مستحق،
  /// ماشي غير أول 10 — الحد اليومي كيبقى للتخطيط، ماشي للعرض.
  List<ReviewCard> get allDueCards {
    final now = DateTime.now();
    final endOfToday = DateTime(now.year, now.month, now.day, 23, 59, 59);

    final filtered = cards.values.where((c) {
      if (selectedHobbyFilter != 'all' && c.hobbyId != selectedHobbyFilter) {
        return false;
      }
      if (filterBox > 0 && c.boxNumber != filterBox) {
        return false;
      }
      return !c.nextReviewAt.isAfter(endOfToday);
    }).toList()
      ..sort((a, b) => a.nextReviewAt.compareTo(b.nextReviewAt));

    final retry = <ReviewCard>[];
    for (final id in retryQueue) {
      final card = cards[id];
      if (card != null && !retry.contains(card)) retry.add(card);
    }
    final rest = filtered.where((card) => !retryQueue.contains(card.id)).toList();
    return [...retry, ...rest];
  }

  /// كلمات اليوم: الكلمات الجديدة اللي مستحقة اليوم (ما تعاودوش بعد).
  List<ReviewCard> todayNewWords({int limit = 8}) {
    final now = DateTime.now();
    final endOfToday = DateTime(now.year, now.month, now.day, 23, 59, 59);
    final fresh = cards.values
        .where((card) => card.repetitionCount == 0 && !card.nextReviewAt.isAfter(endOfToday))
        .toList()
      ..sort((a, b) => a.nextReviewAt.compareTo(b.nextReviewAt));
    if (fresh.length <= limit) return fresh;
    return fresh.take(limit).toList();
  }

  /// أكثر الكلمات اللي غلط فيهم المتعلم (ورقة الأسبوع).
  List<ReviewCard> mostMissed({int limit = 10}) {
    final missed = cards.values.where((card) => card.failureCount > 0).toList()
      ..sort((a, b) {
        final byFailures = b.failureCount.compareTo(a.failureCount);
        if (byFailures != 0) return byFailures;
        return a.nextReviewAt.compareTo(b.nextReviewAt);
      });
    if (missed.length <= limit) return missed;
    return missed.take(limit).toList();
  }

  /// جلب جميع البطاقات داخل صندوق معين بغض النظر عن موعد استحقاقها
  List<ReviewCard> cardsInBox(int boxNumber) {
    return cards.values.where((c) => c.boxNumber == boxNumber).toList();
  }

  /// أقرب موعد مجدول للمراجعة القادمة عند انتهاء بطاقات اليوم
  DateTime? getNextScheduledReviewDate() {
    if (cards.isEmpty) return null;
    DateTime? earliest;
    for (final card in cards.values) {
      if (earliest == null || card.nextReviewAt.isBefore(earliest)) {
        earliest = card.nextReviewAt;
      }
    }
    return earliest;
  }

  /// نسبة الحفظ في الذاكرة طويلة المدى (الصندوقين 4 و 5)
  double get longTermMasteryPercentage {
    if (cards.isEmpty) return 0.0;
    return (masteredCount / cards.length) * 100.0;
  }

  LeitnerState copyWith({
    Map<String, ReviewCard>? cards,
    int? activeReviewIndex,
    int? filterBox,
    String? selectedHobbyFilter,
    bool? isSessionCompleted,
    int? dailyReviewCap,
    bool? isLoaded,
    List<String>? retryQueue,
  }) {
    return LeitnerState(
      cards: cards ?? this.cards,
      activeReviewIndex: activeReviewIndex ?? this.activeReviewIndex,
      filterBox: filterBox ?? this.filterBox,
      selectedHobbyFilter: selectedHobbyFilter ?? this.selectedHobbyFilter,
      isSessionCompleted: isSessionCompleted ?? this.isSessionCompleted,
      dailyReviewCap: dailyReviewCap ?? this.dailyReviewCap,
      isLoaded: isLoaded ?? this.isLoaded,
      retryQueue: retryQueue ?? this.retryQueue,
    );
  }
}

class LeitnerNotifier extends StateNotifier<LeitnerState> {
  static const String _storagePrefix = 'ej60_leitner_cards_';

  final ReviewScheduleService _scheduleService;

  LeitnerNotifier({ReviewScheduleService? scheduleService})
      : _scheduleService = scheduleService ?? ReviewScheduleService(),
        super(LeitnerState(cards: _seedInitialCards())) {
    loadCardsForActiveUser();
  }

  /// تحميل جاري: كنمنعو جوج تحميلات متزامنة يمسحو على بعضهم (الكونستركتور
  /// كيبدا تحميل، وإلا طلبنا تحميل آخر كينتسنا نفس العملية بدل ما نبداو وحدة).
  Future<void>? _loadInFlight;

  /// تحميل البطاقات المحفوظة من SharedPreferences للمستخدم النشط
  Future<void> loadCardsForActiveUser() {
    final inFlight = _loadInFlight;
    if (inFlight != null) return inFlight;
    final future = _loadCardsForActiveUser();
    _loadInFlight = future;
    return future.whenComplete(() {
      if (identical(_loadInFlight, future)) _loadInFlight = null;
    });
  }

  Future<void> _loadCardsForActiveUser() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final userId = await UserSessionRepository().getActiveUserId();
      final raw = prefs.getString('$_storagePrefix$userId');
      final loadedMap = <String, ReviewCard>{};
      if (raw != null && raw.isNotEmpty) {
        final decoded = jsonDecode(raw) as List<dynamic>;
        for (final item in decoded) {
          final card = ReviewCard.fromMap(item as Map<String, dynamic>);
          loadedMap[card.id] = card;
        }
      }

      // تعمير الجدول بكلمات المتعلم الحقيقية: كتزاد كلمات دروسه، وكتحيد
      // البطاقات التجريبية، وباقي التقدم (الصندوق والمواعيد) كيبقى كيفما هو.
      final sync = await _scheduleService.ensureRealCards(userId: userId);
      if (sync.changed) {
        state = state.copyWith(cards: sync.cards, isLoaded: true);
        return;
      }

      if (loadedMap.isNotEmpty) {
        state = state.copyWith(cards: loadedMap, isLoaded: true);
        return;
      }
      state = state.copyWith(isLoaded: true);
    } catch (_) {
      state = state.copyWith(isLoaded: true);
    }
  }

  Future<void> _persistCards(Map<String, ReviewCard> cards) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final userId = await UserSessionRepository().getActiveUserId();
      final serialized = jsonEncode(cards.values.map((c) => c.toMap()).toList());
      await prefs.setString('$_storagePrefix$userId', serialized);

      // تحديث عدد الكلمات المتقنة والمراجعة في UserLearningState أيضاً
      final repo = UserSessionRepository();
      final learningState = await repo.getUserLearningState();
      final mastered = cards.values.where((c) => c.boxNumber >= 4).length;
      final inReview = cards.values.where((c) => c.boxNumber < 4).length;
      await repo.saveUserLearningState(
        learningState.copyWith(
          wordsMasteredCount: mastered,
          wordsInReviewCount: inReview,
        ),
      );
    } catch (_) {}
  }

  /// إنشاء بطاقات أولية واقعية موزعة على الصناديق الخمسة وترتبط بمفردات المنهج الفعلية
  static Map<String, ReviewCard> _seedInitialCards() {
    final now = DateTime.now();
    final initialList = [
      // مستحقة اليوم في الصندوق 1 و 2 و 3
      ReviewCard(
        id: 'c_tr_1',
        userId: 'user_1',
        vocabularyItemId: 'w_tr_01',
        hobbyId: 'travel',
        boxNumber: 1,
        intervalDays: 1,
        easeFactor: 2.5,
        repetitionCount: 0,
        failureCount: 0,
        lastReviewedAt: now.subtract(const Duration(days: 1)),
        nextReviewAt: now,
        currentContextEn: 'definition',
        masteryStateCode: 'recognizes',
      ),
      ReviewCard(
        id: 'c_tr_2',
        userId: 'user_1',
        vocabularyItemId: 'w_tr_02',
        hobbyId: 'travel',
        boxNumber: 2,
        intervalDays: 3,
        easeFactor: 2.5,
        repetitionCount: 1,
        failureCount: 0,
        lastReviewedAt: now.subtract(const Duration(days: 3)),
        nextReviewAt: now,
        currentContextEn: 'cloze',
        masteryStateCode: 'uses_with_help',
      ),
      ReviewCard(
        id: 'c_tr_3',
        userId: 'user_1',
        vocabularyItemId: 'w_tr_03',
        hobbyId: 'travel',
        boxNumber: 3,
        intervalDays: 7,
        easeFactor: 2.6,
        repetitionCount: 2,
        failureCount: 0,
        lastReviewedAt: now,
        nextReviewAt: now.add(const Duration(days: 7)),
        currentContextEn: 'dialogue',
        masteryStateCode: 'uses_with_help',
      ),
      ReviewCard(
        id: 'c_tr_4',
        userId: 'user_1',
        vocabularyItemId: 'w_tr_04',
        hobbyId: 'travel',
        boxNumber: 4,
        intervalDays: 14,
        easeFactor: 2.7,
        repetitionCount: 3,
        failureCount: 0,
        lastReviewedAt: now,
        nextReviewAt: now.add(const Duration(days: 14)),
        currentContextEn: 'pronunciation',
        masteryStateCode: 'written_mastery',
      ),
      ReviewCard(
        id: 'c_tr_5',
        userId: 'user_1',
        vocabularyItemId: 'w_tr_05',
        hobbyId: 'travel',
        boxNumber: 5,
        intervalDays: 30,
        easeFactor: 2.8,
        repetitionCount: 4,
        failureCount: 0,
        lastReviewedAt: now,
        nextReviewAt: now.add(const Duration(days: 30)),
        currentContextEn: 'transfer_mastery',
        masteryStateCode: 'transfer_mastery',
      ),
      // التقنية
      ReviewCard(
        id: 'c_tc_1',
        userId: 'user_1',
        vocabularyItemId: 'w_tc_01',
        hobbyId: 'tech',
        boxNumber: 1,
        intervalDays: 1,
        easeFactor: 2.5,
        repetitionCount: 0,
        failureCount: 0,
        lastReviewedAt: now.subtract(const Duration(days: 1)),
        nextReviewAt: now,
        currentContextEn: 'definition',
        masteryStateCode: 'recognizes',
      ),
      ReviewCard(
        id: 'c_tc_2',
        userId: 'user_1',
        vocabularyItemId: 'w_tc_02',
        hobbyId: 'tech',
        boxNumber: 3,
        intervalDays: 7,
        easeFactor: 2.6,
        repetitionCount: 2,
        failureCount: 0,
        lastReviewedAt: now,
        nextReviewAt: now.add(const Duration(days: 7)),
        currentContextEn: 'cloze',
        masteryStateCode: 'uses_with_help',
      ),
      ReviewCard(
        id: 'c_tc_3',
        userId: 'user_1',
        vocabularyItemId: 'w_tc_03',
        hobbyId: 'tech',
        boxNumber: 5,
        intervalDays: 30,
        easeFactor: 2.9,
        repetitionCount: 5,
        failureCount: 0,
        lastReviewedAt: now,
        nextReviewAt: now.add(const Duration(days: 30)),
        currentContextEn: 'dialogue',
        masteryStateCode: 'transfer_mastery',
      ),
      // كرة القدم
      ReviewCard(
        id: 'c_fb_1',
        userId: 'user_1',
        vocabularyItemId: 'w_fb_01',
        hobbyId: 'football',
        boxNumber: 1,
        intervalDays: 1,
        easeFactor: 2.5,
        repetitionCount: 0,
        failureCount: 0,
        lastReviewedAt: now.subtract(const Duration(days: 1)),
        nextReviewAt: now,
        currentContextEn: 'definition',
        masteryStateCode: 'recognizes',
      ),
      ReviewCard(
        id: 'c_fb_2',
        userId: 'user_1',
        vocabularyItemId: 'w_fb_02',
        hobbyId: 'football',
        boxNumber: 4,
        intervalDays: 14,
        easeFactor: 2.7,
        repetitionCount: 3,
        failureCount: 0,
        lastReviewedAt: now,
        nextReviewAt: now.add(const Duration(days: 14)),
        currentContextEn: 'cloze',
        masteryStateCode: 'written_mastery',
      ),
    ];

    return {for (final card in initialList) card.id: card};
  }

  /// مزامنة الصناديق وتصنيف البطاقات وفق نتائج الاختبار التكيفي
  Future<void> syncWithAdaptiveQuizResults(Map<String, double> skillScores) async {
    final updated = Map<String, ReviewCard>.from(state.cards);
    final now = DateTime.now();

    updated.forEach((key, card) {
      final score = skillScores[card.hobbyId] ?? 60.0;
      int targetBox;
      int interval;

      if (score >= 90.0) {
        targetBox = 5;
        interval = 30;
      } else if (score >= 75.0) {
        targetBox = 4;
        interval = 14;
      } else if (score >= 60.0) {
        targetBox = 3;
        interval = 7;
      } else if (score >= 40.0) {
        targetBox = 2;
        interval = 3;
      } else {
        targetBox = 1;
        interval = 1;
      }

      updated[key] = ReviewCard(
        id: card.id,
        userId: card.userId,
        vocabularyItemId: card.vocabularyItemId,
        hobbyId: card.hobbyId,
        boxNumber: targetBox,
        intervalDays: interval,
        easeFactor: card.easeFactor,
        repetitionCount: card.repetitionCount,
        failureCount: card.failureCount,
        lastReviewedAt: now,
        nextReviewAt: targetBox == 1 ? now : now.add(Duration(days: interval)),
        currentContextEn: card.currentContextEn,
        masteryStateCode: targetBox >= 4 ? 'written_mastery' : 'uses_with_help',
      );
    });

    state = state.copyWith(cards: updated);
    await _persistCards(updated);
  }

  /// تسجيل مراجعة بطاقة (ترقية أو خفض الصندوق مع حفظ فوري)
  Future<void> recordReview(String cardId, bool isSuccess) async {
    final card = state.cards[cardId];
    if (card == null) return;

    final currentMastery = MasteryStatus.fromString(card.masteryStateCode);

    final result = LeitnerSpacedRepetition.calculateNextReview(
      isSuccess: isSuccess,
      currentBox: card.boxNumber,
      currentEaseFactor: card.easeFactor,
      consecutiveSuccess: card.repetitionCount,
      failureCount: card.failureCount,
      lastReviewDate: DateTime.now(),
      currentContext: card.currentContextEn,
      testedContexts: card.testedContexts,
      currentMasteryStatus: currentMastery,
    );

    final updatedCard = ReviewCard(
      id: card.id,
      userId: card.userId,
      vocabularyItemId: card.vocabularyItemId,
      hobbyId: card.hobbyId,
      boxNumber: result.nextBox,
      intervalDays: result.intervalDays,
      easeFactor: result.easeFactor,
      repetitionCount: result.consecutiveSuccess,
      failureCount: result.failureCount,
      lastReviewedAt: DateTime.now(),
      nextReviewAt: result.nextReviewDate,
      currentContextEn: result.nextContext,
      masteryStateCode: result.masteryStatus.code,
      testedContexts: result.testedContexts,
    );

    final updatedMap = Map<String, ReviewCard>.from(state.cards);
    updatedMap[cardId] = updatedCard;

    // الغلط كيرجع فآخر نفس الجلسة، والصحيح كيخرج من قائمة الإعادة.
    final retryQueue = List<String>.from(state.retryQueue);
    if (isSuccess) {
      retryQueue.remove(cardId);
    } else if (!retryQueue.contains(cardId)) {
      retryQueue.add(cardId);
    }

    state = state.copyWith(cards: updatedMap, retryQueue: retryQueue);
    await _persistCards(updatedMap);
  }

  void setHobbyFilter(String hobby) {
    state = state.copyWith(selectedHobbyFilter: hobby);
  }

  void setBoxFilter(int box) {
    state = state.copyWith(filterBox: box);
  }

  void setDailyReviewCap(int cap) {
    state = state.copyWith(dailyReviewCap: cap);
  }
}

/// خدمة تعمير جدول المراجعة: كتتبدل فالاختبارات باش ما نقربوش لقاعدة البيانات.
final reviewScheduleServiceProvider = Provider<ReviewScheduleService>((ref) {
  return ReviewScheduleService();
});

final leitnerProvider = StateNotifierProvider<LeitnerNotifier, LeitnerState>((ref) {
  return LeitnerNotifier(scheduleService: ref.watch(reviewScheduleServiceProvider));
});
