import 'package:drift/drift.dart';

/// جداول قاعدة بيانات Drift لجميع كيانات English Journey 60
/// تضمن أمان الأنواع (Type-Safety)، القيود، والفهارس، والحذف المتتالي (CASCADE)

// 1. جدول المستخدم
class UserProfilesTable extends Table {
  TextColumn get id => text()();
  TextColumn get displayName => text().withDefault(const Constant('المتعلم'))();
  TextColumn get currentCefr => text().withDefault(const Constant('preA1'))();
  TextColumn get targetCefr => text().withDefault(const Constant('b1'))();
  IntColumn get dailyMinutes => integer().withDefault(const Constant(15))();
  IntColumn get totalDays => integer().withDefault(const Constant(60))();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get lastActiveAt => dateTime()();
  IntColumn get streakDays => integer().withDefault(const Constant(0))();
  IntColumn get xpPoints => integer().withDefault(const Constant(0))();
  BoolColumn get isOfflineOnlyAccepted => boolean().withDefault(const Constant(true))();

  @override
  Set<Column> get primaryKey => {id};
}

// 2. جدول أهداف التعلم
class LearningGoalsTable extends Table {
  TextColumn get id => text()();
  TextColumn get userId => text().references(UserProfilesTable, #id, onDelete: KeyAction.cascade)();
  TextColumn get goalType => text()();
  TextColumn get customGoalText => text().nullable()();
  DateTimeColumn get targetDate => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}

// 3. جدول الخطة الزمنية
class StudyPlansTable extends Table {
  TextColumn get id => text()();
  TextColumn get userId => text().references(UserProfilesTable, #id, onDelete: KeyAction.cascade)();
  DateTimeColumn get startDate => dateTime()();
  DateTimeColumn get endDate => dateTime()();
  IntColumn get totalDays => integer()();
  IntColumn get dailyMinutes => integer()();
  TextColumn get conservativeExpectedCefr => text()();
  TextColumn get optimisticExpectedCefr => text()();
  TextColumn get targetCefr => text()();
  DateTimeColumn get lastRecalculatedAt => dateTime()();
  BoolColumn get isActive => boolean().withDefault(const Constant(true))();
  TextColumn get recalculationReasonAr => text()();

  @override
  Set<Column> get primaryKey => {id};
}

// 4. جدول الهوايات والاهتمامات
class HobbiesTable extends Table {
  TextColumn get id => text()();
  TextColumn get key => text().unique()();
  TextColumn get nameAr => text()();
  TextColumn get nameEn => text()();
  TextColumn get icon => text()();
  BoolColumn get isDefault => boolean().withDefault(const Constant(true))();
  BoolColumn get isCustom => boolean().withDefault(const Constant(false))();

  @override
  Set<Column> get primaryKey => {id};
}

// 5. جدول ربط هوايات المستخدم
class UserHobbiesTable extends Table {
  TextColumn get userId => text().references(UserProfilesTable, #id, onDelete: KeyAction.cascade)();
  TextColumn get hobbyId => text().references(HobbiesTable, #id, onDelete: KeyAction.cascade)();

  @override
  Set<Column> get primaryKey => {userId, hobbyId};
}

// 6. جدول ملفات الصوت المحلية
class AudioAssetsTable extends Table {
  TextColumn get id => text()();
  TextColumn get localFilePath => text()();
  IntColumn get fileSizeBytes => integer().withDefault(const Constant(0))();
  IntColumn get durationMs => integer().withDefault(const Constant(0))();
  BoolColumn get isBundled => boolean().withDefault(const Constant(true))();
  TextColumn get licenseType => text().withDefault(const Constant('Original / CC0'))();

  @override
  Set<Column> get primaryKey => {id};
}

// 7. جدول الدروس التعليمية
class LessonsTable extends Table {
  TextColumn get id => text()();
  TextColumn get hobbyId => text().references(HobbiesTable, #id, onDelete: KeyAction.cascade)();
  IntColumn get unitNumber => integer()();
  IntColumn get lessonNumber => integer()();
  TextColumn get titleAr => text()();
  TextColumn get titleEn => text()();
  TextColumn get cefrLevel => text()();
  TextColumn get targetSkill => text()();
  IntColumn get estimatedMinutes => integer().withDefault(const Constant(15))();
  TextColumn get audioAssetId => text().nullable().references(AudioAssetsTable, #id, onDelete: KeyAction.setNull)();
  BoolColumn get isLocked => boolean().withDefault(const Constant(false))();

  @override
  Set<Column> get primaryKey => {id};
}

// 8. جدول المفردات (حد أقصى 8 كلمات لكل درس)
class VocabularyItemsTable extends Table {
  TextColumn get id => text()();
  TextColumn get lessonId => text().references(LessonsTable, #id, onDelete: KeyAction.cascade)();
  TextColumn get wordEn => text()();
  TextColumn get phonetic => text().nullable()();
  TextColumn get meaningAr => text()();
  TextColumn get partOfSpeech => text().withDefault(const Constant('noun'))();
  TextColumn get exampleSentenceEn => text()();
  TextColumn get exampleSentenceAr => text()();
  TextColumn get audioAssetId => text().nullable().references(AudioAssetsTable, #id, onDelete: KeyAction.setNull)();
  TextColumn get collocationEn => text().nullable()();
  TextColumn get collocationAr => text().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

// 9. جدول العبارات العملية (5 عبارات لكل درس)
class PhrasesTable extends Table {
  TextColumn get id => text()();
  TextColumn get lessonId => text().references(LessonsTable, #id, onDelete: KeyAction.cascade)();
  TextColumn get phraseEn => text()();
  TextColumn get phraseAr => text()();
  TextColumn get usageNoteAr => text().nullable()();
  TextColumn get audioAssetId => text().nullable().references(AudioAssetsTable, #id, onDelete: KeyAction.setNull)();

  @override
  Set<Column> get primaryKey => {id};
}

// 10. جدول حوارات الدروس
class DialoguesTable extends Table {
  TextColumn get id => text()();
  TextColumn get lessonId => text().references(LessonsTable, #id, onDelete: KeyAction.cascade)();
  TextColumn get titleAr => text()();
  TextColumn get audioAssetId => text().nullable().references(AudioAssetsTable, #id, onDelete: KeyAction.setNull)();

  @override
  Set<Column> get primaryKey => {id};
}

// 11. جدول أسطر الحوار (6 أسطر)
class DialogueLinesTable extends Table {
  TextColumn get id => text()();
  TextColumn get dialogueId => text().references(DialoguesTable, #id, onDelete: KeyAction.cascade)();
  TextColumn get speakerName => text()();
  IntColumn get lineOrder => integer()();
  TextColumn get textEn => text()();
  TextColumn get textAr => text()();
  TextColumn get audioAssetId => text().nullable().references(AudioAssetsTable, #id, onDelete: KeyAction.setNull)();

  @override
  Set<Column> get primaryKey => {id};
}

// 12. جدول تمارين الدرس
class ExercisesTable extends Table {
  TextColumn get id => text()();
  TextColumn get lessonId => text().references(LessonsTable, #id, onDelete: KeyAction.cascade)();
  TextColumn get type => text()();
  TextColumn get questionPromptAr => text()();
  TextColumn get payloadJson => text()();
  TextColumn get correctAnswerJson => text()();
  TextColumn get explanationAr => text()();
  IntColumn get orderIndex => integer()();

  @override
  Set<Column> get primaryKey => {id};
}

// 13. جدول بنك أسئلة الاختبار التكيفي
class QuizQuestionsTable extends Table {
  TextColumn get id => text()();
  TextColumn get skillType => text()();
  TextColumn get cefrLevel => text()();
  TextColumn get questionTextEn => text()();
  TextColumn get contextParagraphEn => text().nullable()();
  TextColumn get optionsJson => text()();
  IntColumn get correctOptionIndex => integer()();
  TextColumn get explanationAr => text()();
  TextColumn get audioAssetId => text().nullable().references(AudioAssetsTable, #id, onDelete: KeyAction.setNull)();
  BoolColumn get isAdaptiveAnchor => boolean().withDefault(const Constant(false))();

  @override
  Set<Column> get primaryKey => {id};
}

// 14. جدول محاولات الاختبارات
class QuizAttemptsTable extends Table {
  TextColumn get id => text()();
  TextColumn get userId => text().references(UserProfilesTable, #id, onDelete: KeyAction.cascade)();
  TextColumn get quizType => text()();
  DateTimeColumn get startTime => dateTime()();
  DateTimeColumn get endTime => dateTime()();
  RealColumn get totalScorePercentage => real()();
  BoolColumn get isPassed => boolean().withDefault(const Constant(false))();

  @override
  Set<Column> get primaryKey => {id};
}

// 15. جدول درجات المهارات المنفصلة
class SkillScoresTable extends Table {
  TextColumn get id => text()();
  TextColumn get attemptId => text().references(QuizAttemptsTable, #id, onDelete: KeyAction.cascade)();
  TextColumn get skillType => text()();
  RealColumn get scorePercentage => real()();
  TextColumn get cefrEstimate => text().nullable()();
  BoolColumn get isMeasured => boolean().withDefault(const Constant(true))();
  TextColumn get notesAr => text().withDefault(const Constant(''))();

  @override
  Set<Column> get primaryKey => {id};
}

// 16. جدول بطاقات التكرار المتباعد (نظام لايتنر)
class ReviewCardsTable extends Table {
  TextColumn get id => text()();
  TextColumn get userId => text().references(UserProfilesTable, #id, onDelete: KeyAction.cascade)();
  TextColumn get vocabularyItemId => text().references(VocabularyItemsTable, #id, onDelete: KeyAction.cascade)();
  TextColumn get hobbyId => text()();
  IntColumn get boxNumber => integer().withDefault(const Constant(1))();
  IntColumn get intervalDays => integer().withDefault(const Constant(1))();
  RealColumn get easeFactor => real().withDefault(const Constant(2.5))();
  IntColumn get repetitionCount => integer().withDefault(const Constant(0))();
  IntColumn get failureCount => integer().withDefault(const Constant(0))();
  DateTimeColumn get lastReviewedAt => dateTime()();
  DateTimeColumn get nextReviewAt => dateTime()();
  TextColumn get currentContextEn => text().withDefault(const Constant(''))();

  @override
  Set<Column> get primaryKey => {id};
}

// 17. جدول التقدم اليومي والسلسلة
class DailyProgressTable extends Table {
  TextColumn get id => text()();
  TextColumn get userId => text().references(UserProfilesTable, #id, onDelete: KeyAction.cascade)();
  TextColumn get dateYmd => text()();
  IntColumn get minutesSpent => integer().withDefault(const Constant(0))();
  IntColumn get lessonsCompletedCount => integer().withDefault(const Constant(0))();
  IntColumn get wordsReviewedCount => integer().withDefault(const Constant(0))();
  RealColumn get masteryScoreAvg => real().withDefault(const Constant(0.0))();
  BoolColumn get streakMaintained => boolean().withDefault(const Constant(false))();

  @override
  Set<Column> get primaryKey => {id};
}

// 18. جدول نتائج إتقان المفردات
class MasteryResultsTable extends Table {
  TextColumn get id => text()();
  TextColumn get userId => text().references(UserProfilesTable, #id, onDelete: KeyAction.cascade)();
  TextColumn get lessonId => text().references(LessonsTable, #id, onDelete: KeyAction.cascade)();
  TextColumn get vocabularyItemId => text().references(VocabularyItemsTable, #id, onDelete: KeyAction.cascade)();
  TextColumn get status => text().withDefault(const Constant('not_started'))();
  IntColumn get successfulDaysCount => integer().withDefault(const Constant(0))();
  IntColumn get distinctContextsCount => integer().withDefault(const Constant(0))();
  IntColumn get attemptsCount => integer().withDefault(const Constant(0))();
  DateTimeColumn get lastTestedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}

// 19. جدول جلسات محادثة المعلم الذكي
class ConversationSessionsTable extends Table {
  TextColumn get id => text()();
  TextColumn get userId => text().references(UserProfilesTable, #id, onDelete: KeyAction.cascade)();
  TextColumn get topicAr => text()();
  TextColumn get scenarioKey => text()();
  DateTimeColumn get startedAt => dateTime()();
  DateTimeColumn get endedAt => dateTime().nullable()();
  BoolColumn get isOfflineScenario => boolean().withDefault(const Constant(true))();
  TextColumn get reportSummaryJson => text().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

// 20. جدول رسائل وتصحيحات المعلم
class TutorMessagesTable extends Table {
  TextColumn get id => text()();
  TextColumn get sessionId => text().references(ConversationSessionsTable, #id, onDelete: KeyAction.cascade)();
  TextColumn get sender => text()();
  TextColumn get textEn => text()();
  TextColumn get textArOptional => text().nullable()();
  TextColumn get audioAssetPath => text().nullable()();
  DateTimeColumn get createdAt => dateTime()();
  TextColumn get feedbackCorrectionJson => text().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

// 21. جدول الإعدادات والخصوصية
class AppSettingsTable extends Table {
  TextColumn get key => text()();
  TextColumn get value => text()();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {key};
}
