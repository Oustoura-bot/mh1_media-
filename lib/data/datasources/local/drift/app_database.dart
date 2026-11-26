import 'dart:io';
import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;
import 'tables.dart';

part 'app_database.g.dart';

/// قاعدة بيانات التطبيق المحلية المبنية على Drift لضمان Type-Safety كامل
@DriftDatabase(tables: [
  UserProfilesTable,
  LearningGoalsTable,
  StudyPlansTable,
  HobbiesTable,
  UserHobbiesTable,
  AudioAssetsTable,
  LessonsTable,
  VocabularyItemsTable,
  PhrasesTable,
  DialoguesTable,
  DialogueLinesTable,
  ExercisesTable,
  QuizQuestionsTable,
  QuizAttemptsTable,
  SkillScoresTable,
  ReviewCardsTable,
  DailyProgressTable,
  MasteryResultsTable,
  ConversationSessionsTable,
  TutorMessagesTable,
  AppSettingsTable,
  PlacementSessionsTable,
  PlacementAnswersTable,
  DailyActivityProgressTable,
  LessonProgressTable,
  VocabularyExposureTable,
  VoiceSessionsTable,
  VoiceTurnsTable,
  PronunciationAttemptsTable,
  RemoteLessonsTable,
  ContentGenerationHistoryTable,
  MicrophoneSettingsTable,
])
class AppDatabase extends _$AppDatabase {
  AppDatabase([QueryExecutor? e]) : super(e ?? _openConnection());

  @override
  int get schemaVersion => 3;

  @override
  MigrationStrategy get migration => MigrationStrategy(
        onCreate: (Migrator m) async {
          await m.createAll();
        },
        onUpgrade: (Migrator m, int from, int to) async {
          if (from < 2) {
            await m.createTable(placementSessionsTable);
            await m.createTable(placementAnswersTable);
            await m.createTable(dailyActivityProgressTable);
            await m.createTable(lessonProgressTable);
            await m.createTable(vocabularyExposureTable);
          }
          if (from < 3) {
            await m.createTable(voiceSessionsTable);
            await m.createTable(voiceTurnsTable);
            await m.createTable(pronunciationAttemptsTable);
            await m.createTable(remoteLessonsTable);
            await m.createTable(contentGenerationHistoryTable);
            await m.createTable(microphoneSettingsTable);
          }
        },
        beforeOpen: (details) async {
          // تفعيل القيود والمفاتيح الأجنبية في SQLite
          await customStatement('PRAGMA foreign_keys = ON');
        },
      );

  // =================== عمليات المستخدم والخطة (User Queries) ===================

  Future<UserProfilesTableData?> getUserProfile(String userId) =>
      (select(userProfilesTable)..where((t) => t.id.equals(userId))).getSingleOrNull();

  Future<int> insertOrUpdateUserProfile(UserProfilesTableCompanion entry) =>
      into(userProfilesTable).insertOnConflictUpdate(entry);

  Future<StudyPlansTableData?> getActiveStudyPlan(String userId) => (select(studyPlansTable)
        ..where((t) => t.userId.equals(userId) & t.isActive.equals(true)))
      .getSingleOrNull();

  Future<int> insertStudyPlan(StudyPlansTableCompanion entry) =>
      into(studyPlansTable).insert(entry);

  // =================== عمليات الدروس والمحتوى (Content Queries) ===================

  Future<List<LessonsTableData>> getLessonsForHobby(String hobbyId) =>
      (select(lessonsTable)..where((t) => t.hobbyId.equals(hobbyId))).get();

  Future<List<VocabularyItemsTableData>> getVocabularyForLesson(String lessonId) =>
      (select(vocabularyItemsTable)..where((t) => t.lessonId.equals(lessonId))).get();

  Future<List<PhrasesTableData>> getPhrasesForLesson(String lessonId) =>
      (select(phrasesTable)..where((t) => t.lessonId.equals(lessonId))).get();

  Future<DialoguesTableData?> getDialogueForLesson(String lessonId) =>
      (select(dialoguesTable)..where((t) => t.lessonId.equals(lessonId))).getSingleOrNull();

  Future<List<DialogueLinesTableData>> getDialogueLines(String dialogueId) =>
      (select(dialogueLinesTable)
            ..where((t) => t.dialogueId.equals(dialogueId))
            ..orderBy([(t) => OrderingTerm(expression: t.lineOrder)]))
          .get();

  Future<List<ExercisesTableData>> getExercisesForLesson(String lessonId) =>
      (select(exercisesTable)
            ..where((t) => t.lessonId.equals(lessonId))
            ..orderBy([(t) => OrderingTerm(expression: t.orderIndex)]))
          .get();

  // =================== عمليات المراجعة المتباعدة (Spaced Repetition) ===================

  Future<List<ReviewCardsTableData>> getDueReviewCards(String userId, DateTime cutoffDate) =>
      (select(reviewCardsTable)
            ..where((t) => t.userId.equals(userId) & t.nextReviewAt.isSmallerOrEqualValue(cutoffDate))
            ..orderBy([(t) => OrderingTerm(expression: t.nextReviewAt)]))
          .get();

  Future<int> updateReviewCard(ReviewCardsTableCompanion card) =>
      (update(reviewCardsTable)..where((t) => t.id.equals(card.id.value))).write(card);

  // =================== عمليات الاختبارات وتحديد المستوى (Quizzes) ===================

  Future<List<QuizQuestionsTableData>> getAllQuizQuestions() =>
      select(quizQuestionsTable).get();

  Future<List<QuizQuestionsTableData>> getQuizQuestionsBySkill(String skillType) =>
      (select(quizQuestionsTable)..where((t) => t.skillType.equals(skillType))).get();

  Future<int> insertQuizAttempt(QuizAttemptsTableCompanion attempt) =>
      into(quizAttemptsTable).insert(attempt);

  Future<void> insertSkillScores(List<SkillScoresTableCompanion> scores) async {
    await batch((batch) {
      batch.insertAll(skillScoresTable, scores);
    });
  }

  // =================== عمليات الصوت والدروس السحابية (Voice & Remote Content) ===================

  Future<List<VoiceSessionsTableData>> getVoiceSessionsForUser(String userId) =>
      (select(voiceSessionsTable)
            ..where((t) => t.userId.equals(userId))
            ..orderBy([(t) => OrderingTerm.desc(t.startedAt)]))
          .get();

  Future<int> insertOrUpdateVoiceSession(VoiceSessionsTableCompanion entry) =>
      into(voiceSessionsTable).insertOnConflictUpdate(entry);

  Future<int> insertVoiceTurn(VoiceTurnsTableCompanion entry) =>
      into(voiceTurnsTable).insertOnConflictUpdate(entry);

  Future<int> deleteVoiceSessionsForUser(String userId) =>
      (delete(voiceSessionsTable)..where((t) => t.userId.equals(userId))).go();

  Future<List<PronunciationAttemptsTableData>> getPronunciationAttemptsForUser(
          String userId) =>
      (select(pronunciationAttemptsTable)
            ..where((t) => t.userId.equals(userId))
            ..orderBy([(t) => OrderingTerm.desc(t.attemptedAt)]))
          .get();

  Future<int> insertPronunciationAttempt(PronunciationAttemptsTableCompanion entry) =>
      into(pronunciationAttemptsTable).insertOnConflictUpdate(entry);

  Future<int> deletePronunciationAttemptsForUser(String userId) =>
      (delete(pronunciationAttemptsTable)..where((t) => t.userId.equals(userId))).go();

  Future<List<RemoteLessonsTableData>> getRemoteLessons() =>
      select(remoteLessonsTable).get();

  Future<int> insertRemoteLesson(RemoteLessonsTableCompanion entry) =>
      into(remoteLessonsTable).insertOnConflictUpdate(entry);

  Future<int> insertContentHistory(ContentGenerationHistoryTableCompanion entry) =>
      into(contentGenerationHistoryTable).insertOnConflictUpdate(entry);

  Future<int> upsertMicrophoneSettings(MicrophoneSettingsTableCompanion entry) =>
      into(microphoneSettingsTable).insertOnConflictUpdate(entry);
}

LazyDatabase _openConnection() {
  return LazyDatabase(() async {
    final dbFolder = await getApplicationDocumentsDirectory();
    final file = File(p.join(dbFolder.path, 'english_journey_60_drift.sqlite'));
    return NativeDatabase.createInBackground(file);
  });
}
