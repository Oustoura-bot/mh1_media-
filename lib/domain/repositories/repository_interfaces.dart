import '../models/user_models.dart';
import '../models/content_models.dart';
import '../models/assessment_models.dart';
import '../models/progress_models.dart';
import '../models/tutor_models.dart';
import '../../core/enums/cefr_level.dart';
import '../../core/enums/skill_type.dart';

/// واجهة مستودع المستخدم والخطط
abstract class IUserRepository {
  Future<UserProfile?> getUserProfile();
  Future<void> saveUserProfile(UserProfile profile);
  Future<StudyPlan?> getActiveStudyPlan();
  Future<void> saveStudyPlan(StudyPlan plan);
  Future<List<Hobby>> getAllHobbies();
  Future<List<Hobby>> getUserSelectedHobbies(String userId);
  Future<void> setUserHobbies(String userId, List<String> hobbyIds);
  Future<String?> getSetting(String key);
  Future<void> setSetting(String key, String value);
}

/// واجهة مستودع المحتوى والدروس دون إنترنت
abstract class ILessonRepository {
  Future<List<Lesson>> getLessonsForHobby(String hobbyId, {CefrLevel? level});
  Future<Lesson?> getLessonById(String lessonId);
  Future<List<VocabularyItem>> getVocabularyForLesson(String lessonId);
  Future<List<PracticalPhrase>> getPhrasesForLesson(String lessonId);
  Future<Dialogue?> getDialogueForLesson(String lessonId);
  Future<List<DialogueLine>> getDialogueLines(String dialogueId);
  Future<List<LessonExercise>> getExercisesForLesson(String lessonId);
}

/// واجهة مستودع المراجعة المتباعدة والتقدم
abstract class IReviewRepository {
  Future<List<ReviewCard>> getDueReviewCards(String userId, {int limit = 20});
  Future<void> updateReviewCard(ReviewCard card);
  Future<void> addVocabularyToReview(String userId, String vocabularyItemId, String hobbyId);
  Future<DailyProgress?> getDailyProgress(String userId, String dateYmd);
  Future<void> recordProgress({
    required String userId,
    required int additionalMinutes,
    int? completedLessonCount,
    int? wordsReviewedCount,
    double? masteryScore,
  });
  Future<MasteryResult?> getMasteryResult(String userId, String vocabularyItemId);
  Future<void> updateMasteryResult(MasteryResult result);
}

/// واجهة مستودع الاختبارات وتحديد المستوى
abstract class IQuizRepository {
  Future<List<QuizQuestion>> getPlacementQuestions();
  Future<List<QuizQuestion>> getAdaptiveNextQuestions({
    required CefrLevel currentEstimate,
    required SkillType skillType,
    required bool lastAnswerWasCorrect,
  });
  Future<void> recordQuizAttempt(QuizAttempt attempt, List<SkillScore> skillScores);
  Future<List<QuizAttempt>> getUserAttempts(String userId);
}

/// واجهة مستودع المعلم الذكي (Offline First)
abstract class ITutorRepository {
  Future<ConversationSession> createSession({
    required String userId,
    required String topicAr,
    required String scenarioKey,
    required bool isOfflineScenario,
  });
  Future<List<TutorMessage>> getSessionMessages(String sessionId);
  Future<void> saveMessage(TutorMessage message);
  Future<void> completeSession(String sessionId, String reportSummaryJson);
}
