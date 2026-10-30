import 'dart:convert';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/algorithms/adaptive_quiz_engine.dart';
import '../../core/enums/cefr_level.dart';
import '../../core/enums/skill_type.dart';
import '../../domain/models/assessment_models.dart';

class AdaptiveQuizSessionState {
  final List<QuizQuestion> pool;
  final List<QuizQuestion> answeredQuestions;
  final Map<String, int> userAnswers;
  final QuizQuestion? currentQuestion;
  final CefrLevel currentLevelEstimate;
  final int? selectedOptionIndex;
  final bool showFeedback;
  final bool isCompleted;
  final List<SkillScore> finalSkillScores;
  final CefrLevel finalOverallLevel;

  const AdaptiveQuizSessionState({
    required this.pool,
    this.answeredQuestions = const [],
    this.userAnswers = const {},
    this.currentQuestion,
    this.currentLevelEstimate = CefrLevel.a1,
    this.selectedOptionIndex,
    this.showFeedback = false,
    this.isCompleted = false,
    this.finalSkillScores = const [],
    this.finalOverallLevel = CefrLevel.a1,
  });

  AdaptiveQuizSessionState copyWith({
    List<QuizQuestion>? pool,
    List<QuizQuestion>? answeredQuestions,
    Map<String, int>? userAnswers,
    QuizQuestion? currentQuestion,
    CefrLevel? currentLevelEstimate,
    int? selectedOptionIndex,
    bool? showFeedback,
    bool? isCompleted,
    List<SkillScore>? finalSkillScores,
    CefrLevel? finalOverallLevel,
  }) {
    return AdaptiveQuizSessionState(
      pool: pool ?? this.pool,
      answeredQuestions: answeredQuestions ?? this.answeredQuestions,
      userAnswers: userAnswers ?? this.userAnswers,
      currentQuestion: currentQuestion ?? this.currentQuestion,
      currentLevelEstimate: currentLevelEstimate ?? this.currentLevelEstimate,
      selectedOptionIndex: selectedOptionIndex,
      showFeedback: showFeedback ?? this.showFeedback,
      isCompleted: isCompleted ?? this.isCompleted,
      finalSkillScores: finalSkillScores ?? this.finalSkillScores,
      finalOverallLevel: finalOverallLevel ?? this.finalOverallLevel,
    );
  }
}

class AdaptiveQuizNotifier extends StateNotifier<AdaptiveQuizSessionState> {
  AdaptiveQuizNotifier() : super(const AdaptiveQuizSessionState(pool: [])) {
    loadQuestionsFromAsset();
  }

  Future<void> loadQuestionsFromAsset() async {
    try {
      final jsonString = await rootBundle.loadString('assets/data/placement_quiz_30.json');
      final data = json.decode(jsonString) as Map<String, dynamic>;
      final rawList = data['questions'] as List<dynamic>;

      final questions = rawList.map((item) {
        final map = item as Map<String, dynamic>;
        return QuizQuestion(
          id: map['id'] as String,
          skillType: SkillType.fromString(map['skill'] as String),
          cefrLevel: CefrLevel.fromString(map['level'] as String),
          questionTextEn: map['question'] as String,
          contextParagraphEn: map['context'] as String?,
          optionsEn: (map['options'] as List<dynamic>).map((e) => e.toString()).toList(),
          correctOptionIndex: map['correct_index'] as int,
          explanationAr: map['explanation_ar'] as String,
          isAdaptiveAnchor: (map['level'] as String) == 'A1',
        );
      }).toList();

      final firstQuestion = AdaptiveQuizEngine.getInitialAnchorQuestion(questions);

      state = state.copyWith(
        pool: questions,
        currentQuestion: firstQuestion,
        currentLevelEstimate: CefrLevel.a1,
      );
    } catch (e) {
      // Fallback pool in case asset loading is delayed
    }
  }

  void selectOption(int index) {
    if (state.showFeedback) return;
    state = state.copyWith(selectedOptionIndex: index);
  }

  void submitAnswer() {
    final current = state.currentQuestion;
    final selectedIdx = state.selectedOptionIndex;
    if (current == null || selectedIdx == null || state.showFeedback) return;

    final isCorrect = selectedIdx == current.correctOptionIndex;
    final newAnswers = Map<String, int>.from(state.userAnswers);
    newAnswers[current.id] = selectedIdx;

    final newAnswered = List<QuizQuestion>.from(state.answeredQuestions)..add(current);

    // تحديث تقدير المستوى التكيفي
    final nextLevel = isCorrect
        ? (state.currentLevelEstimate.orderIndex < CefrLevel.b2.orderIndex
            ? CefrLevel.values[state.currentLevelEstimate.orderIndex + 1]
            : state.currentLevelEstimate)
        : (state.currentLevelEstimate.orderIndex > CefrLevel.preA1.orderIndex
            ? CefrLevel.values[state.currentLevelEstimate.orderIndex - 1]
            : state.currentLevelEstimate);

    state = state.copyWith(
      userAnswers: newAnswers,
      answeredQuestions: newAnswered,
      showFeedback: true,
      currentLevelEstimate: nextLevel,
    );
  }

  void nextQuestion() {
    final current = state.currentQuestion;
    if (current == null) return;

    final wasCorrect = state.selectedOptionIndex == current.correctOptionIndex;

    // شرط التوقف: إذا تمت الإجابة على 12 سؤالاً أو نفد بنك الأسئلة
    if (state.answeredQuestions.length >= 12) {
      _finishQuiz();
      return;
    }

    final next = AdaptiveQuizEngine.selectNextAdaptiveQuestion(
      pool: state.pool,
      answeredQuestions: state.answeredQuestions,
      lastQuestion: current,
      wasCorrect: wasCorrect,
      currentLevelEstimate: state.currentLevelEstimate,
    );

    if (next == null) {
      _finishQuiz();
      return;
    }

    state = state.copyWith(
      currentQuestion: next,
      selectedOptionIndex: null,
      showFeedback: false,
    );
  }

  void _finishQuiz() {
    final scores = AdaptiveQuizEngine.calculateIndividualSkillScores(
      attemptId: 'attempt_init',
      answeredQuestions: state.answeredQuestions,
      userAnswers: state.userAnswers,
    );

    state = state.copyWith(
      isCompleted: true,
      finalSkillScores: scores,
      finalOverallLevel: state.currentLevelEstimate,
      showFeedback: false,
    );
  }

  void resetQuiz() {
    if (state.pool.isNotEmpty) {
      final first = AdaptiveQuizEngine.getInitialAnchorQuestion(state.pool);
      state = AdaptiveQuizSessionState(
        pool: state.pool,
        currentQuestion: first,
        currentLevelEstimate: CefrLevel.a1,
      );
    }
  }
}

final adaptiveQuizProvider =
    StateNotifierProvider<AdaptiveQuizNotifier, AdaptiveQuizSessionState>((ref) {
  return AdaptiveQuizNotifier();
});
