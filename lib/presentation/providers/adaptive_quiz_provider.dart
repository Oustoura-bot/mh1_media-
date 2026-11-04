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
    bool clearSelectedOption = false,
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
      selectedOptionIndex: clearSelectedOption
          ? null
          : (selectedOptionIndex ?? this.selectedOptionIndex),
      showFeedback: showFeedback ?? this.showFeedback,
      isCompleted: isCompleted ?? this.isCompleted,
      finalSkillScores: finalSkillScores ?? this.finalSkillScores,
      finalOverallLevel: finalOverallLevel ?? this.finalOverallLevel,
    );
  }
}

class AdaptiveQuizNotifier extends StateNotifier<AdaptiveQuizSessionState> {
  AdaptiveQuizNotifier() : super(AdaptiveQuizSessionState(pool: _getFallbackQuestions())) {
    final initialPool = _getFallbackQuestions();
    state = state.copyWith(
      pool: initialPool,
      currentQuestion: AdaptiveQuizEngine.getInitialAnchorQuestion(initialPool),
      currentLevelEstimate: CefrLevel.a1,
    );
    loadQuestionsFromAsset();
  }

  Future<void> loadQuestionsFromAsset() async {
    try {
      final jsonString = await rootBundle.loadString('assets/data/placement_quiz_30.json');
      final data = json.decode(jsonString) as Map<String, dynamic>;
      final rawList = data['questions'] as List<dynamic>;

      final questions = rawList.map((item) {
        final map = item as Map<String, dynamic>;
        final q = QuizQuestion(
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
        return q.withShuffledOptions();
      }).toList();

      if (questions.isNotEmpty) {
        final firstQuestion = AdaptiveQuizEngine.getInitialAnchorQuestion(questions);
        state = state.copyWith(
          pool: questions,
          currentQuestion: firstQuestion,
          currentLevelEstimate: CefrLevel.a1,
        );
      }
    } catch (_) {
      // In-memory fallback already populated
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
      selectedOptionIndex: selectedIdx, // الحفاظ على الخيار المحدد لعرض النتيجة
    );
  }

  void nextQuestion() {
    final current = state.currentQuestion;
    if (current == null) return;

    final wasCorrect = state.selectedOptionIndex == current.correctOptionIndex;

    // شرط التوقف: إذا تمت الإجابة على 12 سؤالاً أو اقترب نفاد بنك الأسئلة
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
      clearSelectedOption: true, // تصفير الاختيار لتمكين الإجابة على السؤال التالي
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

  static List<QuizQuestion> _getFallbackQuestions() {
    return [
      const QuizQuestion(
        id: 'q_voc_01',
        skillType: SkillType.vocabulary,
        cefrLevel: CefrLevel.a1,
        questionTextEn: "At the airport counter: 'Excuse me, could you please show me your ________ and boarding pass?'",
        optionsEn: ["passport", "receipt", "remote", "blanket"],
        correctOptionIndex: 0,
        explanationAr: "الكلمة المناسبة لسياق المطار ومكتب الصعود للطائرة هي passport (جواز السفر).",
        isAdaptiveAnchor: true,
      ),
      const QuizQuestion(
        id: 'q_voc_02',
        skillType: SkillType.vocabulary,
        cefrLevel: CefrLevel.a1,
        questionTextEn: "After the football match: 'Our team worked hard and managed to ________ the opening goal in the final minute.'",
        optionsEn: ["score", "borrow", "download", "repair"],
        correctOptionIndex: 0,
        explanationAr: "في سياق كرة القدم، نستخدم الفعل score مع goal (يسجل هدفاً).",
      ),
      const QuizQuestion(
        id: 'q_voc_03',
        skillType: SkillType.vocabulary,
        cefrLevel: CefrLevel.a1,
        questionTextEn: "At the hotel reception: 'I have a ________ under the name of Omar for two nights.'",
        optionsEn: ["reservation", "prescription", "device", "penalty"],
        correctOptionIndex: 0,
        explanationAr: "في الفندق، نستخدم كلمة reservation (حجز مسبق).",
      ),
      const QuizQuestion(
        id: 'q_voc_04',
        skillType: SkillType.vocabulary,
        cefrLevel: CefrLevel.a2,
        questionTextEn: "Working on a laptop: 'Make sure to save your work frequently so you do not ________ important project files.'",
        optionsEn: ["lose", "postpone", "lend", "spill"],
        correctOptionIndex: 0,
        explanationAr: "في سياق الحاسوب، نتجنب lose files (فقدان الملفات).",
      ),
      const QuizQuestion(
        id: 'q_voc_05',
        skillType: SkillType.vocabulary,
        cefrLevel: CefrLevel.a2,
        questionTextEn: "Before traveling abroad: 'It is always a good idea to ________ foreign currency before you land.'",
        optionsEn: ["exchange", "delete", "whistle", "refuse"],
        correctOptionIndex: 0,
        explanationAr: "نستخدم exchange currency (تصريف أو استبدال العملة).",
      ),
      const QuizQuestion(
        id: 'q_voc_06',
        skillType: SkillType.vocabulary,
        cefrLevel: CefrLevel.b1,
        questionTextEn: "Software development team: 'Before releasing the new update, we must conduct a thorough security ________ of the codebase.'",
        optionsEn: ["audit", "stadium", "receptionist", "luggage"],
        correctOptionIndex: 0,
        explanationAr: "security audit تعني تدقيق أمني للشيفرة المصدرية.",
      ),
      const QuizQuestion(
        id: 'q_voc_07',
        skillType: SkillType.vocabulary,
        cefrLevel: CefrLevel.b1,
        questionTextEn: "Tactical post-match review: 'The coach praised the defenders for maintaining a high defensive ________ throughout the second half.'",
        optionsEn: ["line", "luggage", "passport", "wifi"],
        correctOptionIndex: 0,
        explanationAr: "defensive line تعني الخط الدفاعي المنظم في كرة القدم.",
      ),
      const QuizQuestion(
        id: 'q_voc_08',
        skillType: SkillType.vocabulary,
        cefrLevel: CefrLevel.b2,
        questionTextEn: "International business trip: 'The flight was canceled due to adverse weather, so the airline had to ________ all stranded passengers.'",
        optionsEn: ["accommodate", "offside", "reboot", "dribble"],
        correctOptionIndex: 0,
        explanationAr: "accommodate تعني توفير السكن والإيواء للمسافرين العالقين.",
      ),
      const QuizQuestion(
        id: 'q_grm_01',
        skillType: SkillType.grammar,
        cefrLevel: CefrLevel.a1,
        questionTextEn: "She ________ to London every summer for her annual training course.",
        optionsEn: ["travels", "travel", "travelling", "traveled"],
        correctOptionIndex: 0,
        explanationAr: "مع الضمير المفرد الغائب (She) في المضارع البسيط نستخدم travels.",
      ),
      const QuizQuestion(
        id: 'q_grm_02',
        skillType: SkillType.grammar,
        cefrLevel: CefrLevel.a1,
        questionTextEn: "They ________ already finished their luggage check at terminal 2.",
        optionsEn: ["have", "has", "is", "was"],
        correctOptionIndex: 0,
        explanationAr: "مع الضمير They في زمن المضارع التام نستخدم have.",
      ),
      const QuizQuestion(
        id: 'q_grm_03',
        skillType: SkillType.grammar,
        cefrLevel: CefrLevel.a2,
        questionTextEn: "While the players ________ on the pitch, the referee inspected the goals.",
        optionsEn: ["were warming up", "warm up", "is warming", "was warmed"],
        correctOptionIndex: 0,
        explanationAr: "بعد while مع الفاعل الجمع players نستخدم الماضي المستمر were warming up.",
      ),
      const QuizQuestion(
        id: 'q_grm_04',
        skillType: SkillType.grammar,
        cefrLevel: CefrLevel.a2,
        questionTextEn: "If the flight ________ delayed, we will notify you immediately by SMS.",
        optionsEn: ["is", "will be", "were", "are"],
        correctOptionIndex: 0,
        explanationAr: "في الجملة الشرطية الأولى First Conditional نستخدم مضارع بسيط بعد if.",
      ),
      const QuizQuestion(
        id: 'q_grm_05',
        skillType: SkillType.grammar,
        cefrLevel: CefrLevel.b1,
        questionTextEn: "The software application ________ by our senior engineering team last year.",
        optionsEn: ["was developed", "developed", "is developing", "were develop"],
        correctOptionIndex: 0,
        explanationAr: "مبني للمجهول في زمن الماضي البسيط المفرد: was + verb3.",
      ),
      const QuizQuestion(
        id: 'q_grm_06',
        skillType: SkillType.grammar,
        cefrLevel: CefrLevel.b2,
        questionTextEn: "Had the team capitalized on their early chances, they ________ the championship match.",
        optionsEn: ["would have won", "will win", "won", "have won"],
        correctOptionIndex: 0,
        explanationAr: "صيغة الشرط الثالث المقلوبة Inverted Third Conditional تعبر عن نتيجة مستحيلة في الماضي: would have + verb3.",
      ),
      const QuizQuestion(
        id: 'q_read_01',
        skillType: SkillType.reading,
        cefrLevel: CefrLevel.a2,
        contextParagraphEn: "Boarding announcement: 'Flight EK204 to New York is now boarding at Gate 14. All passengers holding priority boarding passes are invited to proceed first.'",
        questionTextEn: "Who is invited to board the plane first?",
        optionsEn: [
          "Passengers with priority boarding passes",
          "All passengers at once",
          "Only flight crew members",
          "Passengers going to London"
        ],
        correctOptionIndex: 0,
        explanationAr: "النص يوضح صراحة دعوة حاملي بطاقات الصعود ذات الأولوية (priority boarding passes) أولاً.",
      ),
      const QuizQuestion(
        id: 'q_read_02',
        skillType: SkillType.reading,
        cefrLevel: CefrLevel.b1,
        contextParagraphEn: "Match analysis report: 'Although the away team dominated ball possession with 64%, they failed to convert their territorial advantage into clear scoring opportunities due to the compact low block deployed by the hosts.'",
        questionTextEn: "Why did the away team fail to score despite high possession?",
        optionsEn: [
          "Because the hosts deployed a compact low block defense",
          "Because the referee stopped the game early",
          "Because the weather was too hot",
          "Because they had fewer players on the pitch"
        ],
        correctOptionIndex: 0,
        explanationAr: "النص يشير بوضوح إلى أن الدفاع المنخفض المتماسك (compact low block) منع تحويل الاستحواذ إلى أهداف.",
      ),
      const QuizQuestion(
        id: 'q_lis_01',
        skillType: SkillType.listening,
        cefrLevel: CefrLevel.a1,
        contextParagraphEn: "Audio message: 'Please keep your hand luggage beneath the seat in front of you.'",
        questionTextEn: "Where should the passenger store their small bag?",
        optionsEn: [
          "Beneath the seat in front of them",
          "In the lavatory",
          "On the airplane floor aisle",
          "At the check-in desk"
        ],
        correctOptionIndex: 0,
        explanationAr: "Beneath the seat in front of you تعني أسفل المقعد الذي أمامك مباشرة.",
      ),
      const QuizQuestion(
        id: 'q_lis_02',
        skillType: SkillType.listening,
        cefrLevel: CefrLevel.b1,
        contextParagraphEn: "Audio interview: 'We migrated the entire application database to local SQLite storage to guarantee zero-latency offline access for every learner.'",
        questionTextEn: "What was the main reason for migrating the database?",
        optionsEn: [
          "To guarantee zero-latency offline access for every learner",
          "To increase monthly cloud subscription costs",
          "To force users to connect to the internet daily",
          "To delete previous progress data"
        ],
        correctOptionIndex: 0,
        explanationAr: "الهدف كان ضمان الوصول دون أي تأخير ودون الحاجة للإنترنت (zero-latency offline access).",
      ),
    ];
  }
}

final adaptiveQuizProvider =
    StateNotifierProvider<AdaptiveQuizNotifier, AdaptiveQuizSessionState>((ref) {
  return AdaptiveQuizNotifier();
});
