import 'package:drift/drift.dart';

/// جداول قاعدة بيانات Drift لجميع كيانات mh1_learn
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

// 22. جدول جلسات اختبار تحديد المستوى التكيفي (PlacementSessionsTable)
class PlacementSessionsTable extends Table {
  TextColumn get id => text()();
  TextColumn get userId => text().references(UserProfilesTable, #id, onDelete: KeyAction.cascade)();
  TextColumn get status => text().withDefault(const Constant('in_progress'))(); // not_started, in_progress, completed
  DateTimeColumn get startedAt => dateTime()();
  DateTimeColumn get lastSavedAt => dateTime()();
  DateTimeColumn get completedAt => dateTime().nullable()();
  IntColumn get currentQuestionIndex => integer().withDefault(const Constant(0))();
  TextColumn get currentLevelEstimate => text().withDefault(const Constant('A1'))();
  TextColumn get poolVersion => text().withDefault(const Constant('1.0.0'))();
  TextColumn get answeredQuestionsJson => text().withDefault(const Constant('[]'))();
  TextColumn get userAnswersJson => text().withDefault(const Constant('{}'))();
  IntColumn get selectedOptionIndex => integer().nullable()();
  TextColumn get finalLevel => text().nullable()();
  RealColumn get totalScore => real().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

// 23. جدول تفاصيل إجابات أسئلة تحديد المستوى (PlacementAnswersTable)
class PlacementAnswersTable extends Table {
  TextColumn get id => text()();
  TextColumn get sessionId => text().references(PlacementSessionsTable, #id, onDelete: KeyAction.cascade)();
  TextColumn get questionId => text()();
  IntColumn get selectedOptionIndex => integer()();
  BoolColumn get isCorrect => boolean()();
  DateTimeColumn get answeredAt => dateTime()();
  TextColumn get skillType => text()();
  TextColumn get cefrLevel => text()();

  @override
  Set<Column> get primaryKey => {id};
}

// 24. جدول تقدم الأنشطة اليومية الفردية (DailyActivityProgressTable)
class DailyActivityProgressTable extends Table {
  TextColumn get id => text()();
  TextColumn get userId => text().references(UserProfilesTable, #id, onDelete: KeyAction.cascade)();
  TextColumn get planId => text().references(StudyPlansTable, #id, onDelete: KeyAction.cascade)();
  IntColumn get dayNumber => integer()();
  TextColumn get activityId => text()();
  TextColumn get activityType => text()(); // lesson, vocab, quiz, review, listening
  TextColumn get status => text().withDefault(const Constant('not_started'))(); // not_started, in_progress, completed, review, locked
  DateTimeColumn get startedAt => dateTime()();
  DateTimeColumn get completedAt => dateTime().nullable()();
  RealColumn get score => real().withDefault(const Constant(0.0))();
  RealColumn get masteryScore => real().withDefault(const Constant(0.0))();
  IntColumn get attemptsCount => integer().withDefault(const Constant(0))();

  @override
  Set<Column> get primaryKey => {id};
}

// 25. جدول تقدم الدروس التفصيلي (LessonProgressTable)
class LessonProgressTable extends Table {
  TextColumn get id => text()();
  TextColumn get userId => text().references(UserProfilesTable, #id, onDelete: KeyAction.cascade)();
  TextColumn get lessonId => text()();
  IntColumn get dayNumber => integer()();
  TextColumn get status => text().withDefault(const Constant('new'))(); // new, in_progress, completed, review, mastered
  DateTimeColumn get startedAt => dateTime()();
  DateTimeColumn get completedAt => dateTime().nullable()();
  RealColumn get score => real().withDefault(const Constant(0.0))();
  RealColumn get masteryScore => real().withDefault(const Constant(0.0))();
  IntColumn get attemptsCount => integer().withDefault(const Constant(0))();
  DateTimeColumn get lastViewedAt => dateTime()();
  BoolColumn get isNew => boolean().withDefault(const Constant(true))();
  BoolColumn get isReview => boolean().withDefault(const Constant(false))();

  @override
  Set<Column> get primaryKey => {id};
}

// 26. جدول سجل وتكرار ظهور المفردات (VocabularyExposureTable)
class VocabularyExposureTable extends Table {
  TextColumn get id => text()();
  TextColumn get userId => text().references(UserProfilesTable, #id, onDelete: KeyAction.cascade)();
  TextColumn get vocabularyItemId => text()();
  DateTimeColumn get firstSeenAt => dateTime()();
  DateTimeColumn get lastSeenAt => dateTime()();
  IntColumn get exposureCount => integer().withDefault(const Constant(1))();
  TextColumn get firstLessonId => text().withDefault(const Constant(''))();
  TextColumn get lastLessonId => text().withDefault(const Constant(''))();
  IntColumn get timesCorrect => integer().withDefault(const Constant(0))();
  IntColumn get timesIncorrect => integer().withDefault(const Constant(0))();
  TextColumn get status => text().withDefault(const Constant('new'))(); // new, learning, review, mastered

  @override
  Set<Column> get primaryKey => {id};
}

// 27. جدول جلسات المحادثة الصوتية (VoiceSessionsTable)
class VoiceSessionsTable extends Table {
  @override
  String get tableName => 'voice_sessions';

  TextColumn get id => text()();
  TextColumn get userId => text().references(UserProfilesTable, #id, onDelete: KeyAction.cascade)();
  TextColumn get scenarioId => text()();
  TextColumn get cefrLevel => text().withDefault(const Constant('A1'))();
  DateTimeColumn get startedAt => dateTime()();
  DateTimeColumn get endedAt => dateTime().nullable()();
  IntColumn get turnsCount => integer().withDefault(const Constant(0))();
  IntColumn get correctionsCount => integer().withDefault(const Constant(0))();
  IntColumn get newWordsCount => integer().withDefault(const Constant(0))();
  RealColumn get pronunciationScore => real().nullable()();
  BoolColumn get usedOnlineAi => boolean().withDefault(const Constant(false))();
  TextColumn get summaryJson => text().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

// 28. جدول جولات المحادثة الصوتية (VoiceTurnsTable)
class VoiceTurnsTable extends Table {
  @override
  String get tableName => 'voice_turns';

  TextColumn get id => text()();
  TextColumn get sessionId => text().references(VoiceSessionsTable, #id, onDelete: KeyAction.cascade)();
  TextColumn get speaker => text()();
  TextColumn get transcript => text()();
  TextColumn get correctedSentence => text().nullable()();
  TextColumn get explanationAr => text().nullable()();
  TextColumn get replyAr => text().nullable()();
  RealColumn get pronunciationScore => real().nullable()();
  DateTimeColumn get createdAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}

// 29. جدول محاولات تدريب النطق (PronunciationAttemptsTable)
class PronunciationAttemptsTable extends Table {
  @override
  String get tableName => 'pronunciation_attempts';

  TextColumn get id => text()();
  TextColumn get userId => text().references(UserProfilesTable, #id, onDelete: KeyAction.cascade)();
  TextColumn get targetSentence => text()();
  TextColumn get spokenTranscript => text()();
  TextColumn get cefrLevel => text().withDefault(const Constant('A1'))();
  RealColumn get approximateRatio => real().withDefault(const Constant(0.0))();
  TextColumn get missingWordsJson => text().withDefault(const Constant('[]'))();
  TextColumn get extraWordsJson => text().withDefault(const Constant('[]'))();
  TextColumn get feedbackAr => text()();
  TextColumn get practicedPhoneme => text().nullable()();
  DateTimeColumn get attemptedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}

// 30. جدول الدروس السحابية المحققة والمخزنة محلياً (RemoteLessonsTable)
class RemoteLessonsTable extends Table {
  @override
  String get tableName => 'remote_lessons';

  TextColumn get id => text()();
  TextColumn get topicKey => text()();
  TextColumn get cefrLevel => text()();
  TextColumn get titleAr => text()();
  TextColumn get titleEn => text()();
  TextColumn get summaryAr => text()();
  TextColumn get payloadJson => text()();
  TextColumn get validationStatus => text().withDefault(const Constant('accepted'))();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get cachedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}

// 31. جدول سجل توليد وجلب المحتوى لمنع التكرار (ContentGenerationHistoryTable)
class ContentGenerationHistoryTable extends Table {
  @override
  String get tableName => 'content_generation_history';

  TextColumn get id => text()();
  TextColumn get lessonId => text()();
  TextColumn get topicKey => text()();
  TextColumn get cefrLevel => text()();
  TextColumn get status => text()(); // accepted, rejected, duplicate
  TextColumn get rejectionReasonAr => text().nullable()();
  DateTimeColumn get recordedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}

// 32. جدول إعدادات الميكروفون والصوت (MicrophoneSettingsTable)
class MicrophoneSettingsTable extends Table {
  @override
  String get tableName => 'microphone_settings';

  TextColumn get userId => text().references(UserProfilesTable, #id, onDelete: KeyAction.cascade)();
  TextColumn get localeId => text().withDefault(const Constant('en_US'))();
  BoolColumn get autoSendAfterSilence => boolean().withDefault(const Constant(true))();
  BoolColumn get autoSpeakAiReplies => boolean().withDefault(const Constant(true))();
  BoolColumn get voiceConsentAccepted => boolean().withDefault(const Constant(false))();
  RealColumn get ttsRate => real().withDefault(const Constant(1.0))();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {userId};
}


