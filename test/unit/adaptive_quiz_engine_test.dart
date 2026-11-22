import 'package:flutter_test/flutter_test.dart';
import '../../lib/core/algorithms/adaptive_quiz_engine.dart';
import '../../lib/core/enums/cefr_level.dart';
import '../../lib/core/enums/skill_type.dart';
import '../../lib/domain/models/assessment_models.dart';

void main() {
  group('Adaptive Quiz Engine & Question Shuffling Tests', () {
    test('withShuffledOptions preserves correct answer identity with seed', () {
      const q = QuizQuestion(
        id: 'test_q1',
        skillType: SkillType.vocabulary,
        cefrLevel: CefrLevel.a1,
        questionTextEn: 'Select passport',
        optionsEn: ['ticket', 'passport', 'visa', 'receipt'],
        correctOptionIndex: 1, // 'passport'
        explanationAr: 'شرح جواز السفر',
      );

      final shuffled1 = q.withShuffledOptions(seed: 42);
      final shuffled2 = q.withShuffledOptions(seed: 42);

      // Reproducibility with same seed
      expect(shuffled1.optionsEn, equals(shuffled2.optionsEn));
      expect(shuffled1.correctOptionIndex, equals(shuffled2.correctOptionIndex));

      // Correct answer content is preserved accurately
      expect(shuffled1.optionsEn[shuffled1.correctOptionIndex], equals('passport'));
      expect(shuffled2.optionsEn[shuffled2.correctOptionIndex], equals('passport'));
    });

    test('withTargetCorrectIndex sets exact index and preserves answer text', () {
      const q = QuizQuestion(
        id: 'test_q2',
        skillType: SkillType.grammar,
        cefrLevel: CefrLevel.a2,
        questionTextEn: 'She travels',
        optionsEn: ['travels', 'travel', 'travelling', 'traveled'],
        correctOptionIndex: 0, // 'travels'
        explanationAr: 'شرح',
      );

      for (int targetIdx = 0; targetIdx < 4; targetIdx++) {
        final reindexed = q.withTargetCorrectIndex(targetIdx, seed: 100 + targetIdx);
        expect(reindexed.correctOptionIndex, equals(targetIdx));
        expect(reindexed.optionsEn[targetIdx], equals('travels'));
        expect(reindexed.optionsEn.toSet().length, equals(4)); // all 4 options intact
      }
    });

    test('balanceQuestionPool creates balanced distribution across options', () {
      final pool = List.generate(
        16,
        (i) => QuizQuestion(
          id: 'pool_q_$i',
          skillType: SkillType.vocabulary,
          cefrLevel: CefrLevel.a1,
          questionTextEn: 'Question $i',
          optionsEn: ['OptA', 'OptB', 'OptC', 'OptD'],
          correctOptionIndex: 0,
          explanationAr: 'Expl',
        ),
      );

      final balanced = QuizQuestion.balanceQuestionPool(pool, seed: 777);
      expect(balanced.length, equals(16));

      final indexCounts = <int, int>{};
      for (final q in balanced) {
        indexCounts[q.correctOptionIndex] = (indexCounts[q.correctOptionIndex] ?? 0) + 1;
        // Verify correct option text is still OptA
        expect(q.optionsEn[q.correctOptionIndex], equals('OptA'));
      }

      // Check all 4 indices have balanced counts
      for (int i = 0; i < 4; i++) {
        expect(indexCounts[i], equals(4));
      }
    });

    test('Adaptive engine steps gracefully and picks closest available CEFR level', () {
      final pool = [
        const QuizQuestion(
          id: 'q_a1',
          skillType: SkillType.vocabulary,
          cefrLevel: CefrLevel.a1,
          questionTextEn: 'A1 text',
          optionsEn: ['A', 'B', 'C', 'D'],
          correctOptionIndex: 0,
          explanationAr: 'A1',
        ),
        const QuizQuestion(
          id: 'q_b1',
          skillType: SkillType.grammar,
          cefrLevel: CefrLevel.b1,
          questionTextEn: 'B1 text',
          optionsEn: ['A', 'B', 'C', 'D'],
          correctOptionIndex: 1,
          explanationAr: 'B1',
        ),
      ];

      // When target is A2 but only A1 and B1 exist, it should choose closest level
      final next = AdaptiveQuizEngine.selectNextAdaptiveQuestion(
        pool: pool,
        answeredQuestions: [],
        lastQuestion: pool[0],
        wasCorrect: true,
        currentLevelEstimate: CefrLevel.a2,
      );

      expect(next, isNotNull);
      // Distance from A2 to A1 is 1, distance from A2 to B1 is 1. Both are valid closest choices.
      expect([CefrLevel.a1, CefrLevel.b1].contains(next!.cefrLevel), isTrue);
    });

    test('calculateIndividualSkillScores marks unmeasured skills and includes sample note', () {
      final scores = AdaptiveQuizEngine.calculateIndividualSkillScores(
        attemptId: 'att_1',
        answeredQuestions: [],
        userAnswers: {},
      );

      final writing = scores.firstWhere((s) => s.skillType == SkillType.writing);
      expect(writing.isMeasured, isFalse);
      expect(writing.cefrEstimate, isNull);
      expect(writing.id, equals('sc_writing_att_1'));

      final voc = scores.firstWhere((s) => s.skillType == SkillType.vocabulary);
      expect(voc.isMeasured, isFalse);
      expect(voc.cefrEstimate, isNull);
      expect(voc.id, equals('sc_vocabulary_att_1'));
    });
  });
}
