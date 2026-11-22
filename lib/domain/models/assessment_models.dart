import 'dart:math';
import '../../core/enums/cefr_level.dart';
import '../../core/enums/mastery_status.dart';
import '../../core/enums/skill_type.dart';

/// سؤال الاختبار (اختبار تحديد المستوى الأولي والتراكمي الأسبوعي)
class QuizQuestion {
  final String id;
  final SkillType skillType;
  final CefrLevel cefrLevel;
  final String questionTextEn;
  final String? contextParagraphEn;
  final List<String> optionsEn;
  final int correctOptionIndex;
  final String explanationAr;
  final String? audioAssetId;
  final bool isAdaptiveAnchor; // سؤال ارتكازي لتحديد الاتجاه في الاختبار التكيفي

  const QuizQuestion({
    required this.id,
    required this.skillType,
    required this.cefrLevel,
    required this.questionTextEn,
    this.contextParagraphEn,
    required this.optionsEn,
    required this.correctOptionIndex,
    required this.explanationAr,
    this.audioAssetId,
    this.isAdaptiveAnchor = false,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'skill_type': skillType.code,
      'cefr_level': cefrLevel.code,
      'question_text_en': questionTextEn,
      'context_paragraph_en': contextParagraphEn,
      'options_json': optionsEn.join('|||'), // تخزين بسيط أو JSON
      'correct_option_index': correctOptionIndex,
      'explanation_ar': explanationAr,
      'audio_asset_id': audioAssetId,
      'is_adaptive_anchor': isAdaptiveAnchor ? 1 : 0,
    };
  }

  factory QuizQuestion.fromMap(Map<String, dynamic> map) {
    final rawOptions = map['options_json'] as String? ?? '';
    final optionsList = rawOptions.contains('|||')
        ? rawOptions.split('|||')
        : (rawOptions.isNotEmpty ? [rawOptions] : <String>[]);

    return QuizQuestion(
      id: map['id'] as String,
      skillType: SkillType.fromString(map['skill_type'] as String? ?? 'vocabulary'),
      cefrLevel: CefrLevel.fromString(map['cefr_level'] as String? ?? 'a1'),
      questionTextEn: map['question_text_en'] as String,
      contextParagraphEn: map['context_paragraph_en'] as String?,
      optionsEn: optionsList,
      correctOptionIndex: (map['correct_option_index'] as int?) ?? 0,
      explanationAr: map['explanation_ar'] as String? ?? '',
      audioAssetId: map['audio_asset_id'] as String?,
      isAdaptiveAnchor: (map['is_adaptive_anchor'] as int? ?? 0) == 1,
    );
  }

  /// خلط الخيارات عشوائياً مع الحفاظ الدقيق على مؤشر الإجابة الصحيحة
  /// يتيح تمرير seed لضمان نتائج قابلة للتكرار في اختبارات الوحدة
  QuizQuestion withShuffledOptions({int? seed}) {
    if (optionsEn.length <= 1) return this;
    final correctText = optionsEn[correctOptionIndex];
    final shuffled = List<String>.from(optionsEn);
    final rng = seed != null ? Random(seed) : Random();
    shuffled.shuffle(rng);
    final newCorrectIndex = shuffled.indexOf(correctText);

    return QuizQuestion(
      id: id,
      skillType: skillType,
      cefrLevel: cefrLevel,
      questionTextEn: questionTextEn,
      contextParagraphEn: contextParagraphEn,
      optionsEn: shuffled,
      correctOptionIndex: newCorrectIndex,
      explanationAr: explanationAr,
      audioAssetId: audioAssetId,
      isAdaptiveAnchor: isAdaptiveAnchor,
    );
  }

  /// إعادة ترتيب الخيارات لوضع الإجابة الصحيحة في فهرس محدد [targetIndex]
  /// وتوزيع المشتتات المتبقية عشوائياً، لضمان عدالة تامة وتوازن إحصائي للجلسة
  QuizQuestion withTargetCorrectIndex(int targetIndex, {int? seed}) {
    if (optionsEn.length <= 1 || targetIndex < 0 || targetIndex >= optionsEn.length) {
      return this;
    }
    final correctText = optionsEn[correctOptionIndex];
    final distractors = optionsEn.where((opt) => opt != correctText).toList();
    final rng = seed != null ? Random(seed) : Random();
    distractors.shuffle(rng);

    final newOptions = List<String>.filled(optionsEn.length, '');
    newOptions[targetIndex] = correctText;
    int distractorIdx = 0;
    for (int i = 0; i < newOptions.length; i++) {
      if (i != targetIndex) {
        newOptions[i] = distractors[distractorIdx++];
      }
    }

    return QuizQuestion(
      id: id,
      skillType: skillType,
      cefrLevel: cefrLevel,
      questionTextEn: questionTextEn,
      contextParagraphEn: contextParagraphEn,
      optionsEn: newOptions,
      correctOptionIndex: targetIndex,
      explanationAr: explanationAr,
      audioAssetId: audioAssetId,
      isAdaptiveAnchor: isAdaptiveAnchor,
    );
  }

  /// خلط عادل وشامل على مستوى الجلسة (Session-Level Balanced Shuffling)
  /// يضمن أن الإجابات الصحيحة موزعة بالتساوي تماماً بين الخيارات الأربعة (A, B, C, D)
  /// مع عدم تكرار نفس الموضع لأكثر من مرتين متتاليتين
  static List<QuizQuestion> balanceQuestionPool(List<QuizQuestion> pool, {int? seed}) {
    if (pool.isEmpty) return pool;
    final rng = seed != null ? Random(seed) : Random();
    final shuffledPool = List<QuizQuestion>.from(pool)..shuffle(rng);

    final List<QuizQuestion> balanced = [];
    int lastPos = -1;
    int consecutiveCount = 0;

    for (int i = 0; i < shuffledPool.length; i++) {
      // تدوير دوري متوازن عبر المواضع الأربعة [0, 1, 2, 3]
      int targetPos = (i + (seed ?? rng.nextInt(4))) % 4;
      if (targetPos == lastPos) {
        consecutiveCount++;
        if (consecutiveCount >= 2) {
          targetPos = (targetPos + 1) % 4;
          consecutiveCount = 1;
        }
      } else {
        consecutiveCount = 1;
      }
      lastPos = targetPos;

      final q = shuffledPool[i];
      balanced.add(q.withTargetCorrectIndex(targetPos, seed: rng.nextInt(100000)));
    }

    return balanced;
  }
}

/// محاولة اختبار للمتعلم
class QuizAttempt {
  final String id;
  final String userId;
  final String quizType; // placement, weekly, unit_mastery
  final DateTime startTime;
  final DateTime endTime;
  final double totalScorePercentage;
  final bool isPassed;

  const QuizAttempt({
    required this.id,
    required this.userId,
    required this.quizType,
    required this.startTime,
    required this.endTime,
    required this.totalScorePercentage,
    required this.isPassed,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'user_id': userId,
      'quiz_type': quizType,
      'start_time': startTime.toIso8601String(),
      'end_time': endTime.toIso8601String(),
      'total_score_percentage': totalScorePercentage,
      'is_passed': isPassed ? 1 : 0,
    };
  }

  factory QuizAttempt.fromMap(Map<String, dynamic> map) {
    return QuizAttempt(
      id: map['id'] as String,
      userId: map['user_id'] as String,
      quizType: map['quiz_type'] as String? ?? 'placement',
      startTime: DateTime.tryParse(map['start_time'] as String? ?? '') ?? DateTime.now(),
      endTime: DateTime.tryParse(map['end_time'] as String? ?? '') ?? DateTime.now(),
      totalScorePercentage: (map['total_score_percentage'] as num?)?.toDouble() ?? 0.0,
      isPassed: (map['is_passed'] as int? ?? 0) == 1,
    );
  }
}

/// تقييم منفصل لكل مهارة من المهارات الست
class SkillScore {
  final String id;
  final String attemptId;
  final SkillType skillType;
  final double scorePercentage;
  final CefrLevel? cefrEstimate;
  final bool isMeasured; // إذا لم يُقاس (مثل الكلام والكتابة دون إنترنت) يعرض "غير مقاس"
  final String notesAr;
  final double maxScore;

  const SkillScore({
    String? id,
    String? attemptId,
    this.skillType = SkillType.vocabulary,
    double? scorePercentage,
    Object? skill,
    double? score,
    this.cefrEstimate,
    this.isMeasured = true,
    this.notesAr = '',
    double? maxScore,
  })  : id = id ?? 'skill_score',
        attemptId = attemptId ?? 'attempt',
        scorePercentage = scorePercentage ?? score ?? 0.0,
        maxScore = maxScore ?? 100.0;

  SkillType get skill => skillType;
  double get score => scorePercentage;

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'attempt_id': attemptId,
      'skill_type': skillType.code,
      'score_percentage': scorePercentage,
      'cefr_estimate': cefrEstimate?.code,
      'is_measured': isMeasured ? 1 : 0,
      'notes_ar': notesAr,
    };
  }

  factory SkillScore.fromMap(Map<String, dynamic> map) {
    return SkillScore(
      id: map['id'] as String,
      attemptId: map['attempt_id'] as String,
      skillType: SkillType.fromString(map['skill_type'] as String? ?? 'vocabulary'),
      scorePercentage: (map['score_percentage'] as num?)?.toDouble() ?? 0.0,
      cefrEstimate: map['cefr_estimate'] != null ? CefrLevel.fromString(map['cefr_estimate'] as String) : null,
      isMeasured: (map['is_measured'] as int? ?? 1) == 1,
      notesAr: map['notes_ar'] as String? ?? '',
    );
  }
}

/// حالة إتقان كلمة أو وحدة
class MasteryResult {
  final String id;
  final String userId;
  final String lessonId;
  final String vocabularyItemId;
  final MasteryStatus status;
  final int successfulDaysCount;
  final int distinctContextsCount;
  final int attemptsCount;
  final DateTime lastTestedAt;

  const MasteryResult({
    required this.id,
    required this.userId,
    required this.lessonId,
    required this.vocabularyItemId,
    required this.status,
    this.successfulDaysCount = 0,
    this.distinctContextsCount = 0,
    this.attemptsCount = 0,
    required this.lastTestedAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'user_id': userId,
      'lesson_id': lessonId,
      'vocabulary_item_id': vocabularyItemId,
      'status': status.code,
      'successful_days_count': successfulDaysCount,
      'distinct_contexts_count': distinctContextsCount,
      'attempts_count': attemptsCount,
      'last_tested_at': lastTestedAt.toIso8601String(),
    };
  }

  factory MasteryResult.fromMap(Map<String, dynamic> map) {
    return MasteryResult(
      id: map['id'] as String,
      userId: map['user_id'] as String,
      lessonId: map['lesson_id'] as String,
      vocabularyItemId: map['vocabulary_item_id'] as String,
      status: MasteryStatus.fromString(map['status'] as String? ?? 'not_started'),
      successfulDaysCount: (map['successful_days_count'] as int?) ?? 0,
      distinctContextsCount: (map['distinct_contexts_count'] as int?) ?? 0,
      attemptsCount: (map['attempts_count'] as int?) ?? 0,
      lastTestedAt: DateTime.tryParse(map['last_tested_at'] as String? ?? '') ?? DateTime.now(),
    );
  }
}
