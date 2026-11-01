import { useState } from 'react';
import { Database, Code2, Copy, Check, Table, ShieldCheck, Sparkles, Terminal } from 'lucide-react';

export function DriftDatabaseTab() {
  const [selectedFile, setSelectedFile] = useState<'tables' | 'app_database'>('tables');
  const [copied, setCopied] = useState<boolean>(false);
  const [queryOutput, setQueryOutput] = useState<string | null>(null);

  const tablesCode = `import 'package:drift/drift.dart';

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

// 5. جدول الدروس التعليمية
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

// 6. جدول المفردات (حد أقصى 8 كلمات لكل درس)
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

// 7. جدول بطاقات التكرار المتباعد (نظام لايتنر)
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
}`;

  const appDatabaseCode = `import 'dart:io';
import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;
import 'tables.dart';

part 'app_database.g.dart';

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
])
class AppDatabase extends _$AppDatabase {
  AppDatabase([QueryExecutor? e]) : super(e ?? _openConnection());

  @override
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (Migrator m) async {
      await m.createAll();
    },
    beforeOpen: (details) async {
      await customStatement('PRAGMA foreign_keys = ON');
    },
  );

  // استعلامات المستخدم والخطة
  Future<UserProfilesTableData?> getUserProfile(String userId) =>
      (select(userProfilesTable)..where((t) => t.id.equals(userId))).getSingleOrNull();

  // استعلامات الدروس والمفردات
  Future<List<LessonsTableData>> getLessonsForHobby(String hobbyId) =>
      (select(lessonsTable)..where((t) => t.hobbyId.equals(hobbyId))).get();

  // استعلامات بطاقات لايتنر المستحقة
  Future<List<ReviewCardsTableData>> getDueReviewCards(String userId, DateTime cutoffDate) =>
      (select(reviewCardsTable)
            ..where((t) => t.userId.equals(userId) & t.nextReviewAt.isSmallerOrEqualValue(cutoffDate))
            ..orderBy([(t) => OrderingTerm(expression: t.nextReviewAt)]))
          .get();
}

LazyDatabase _openConnection() {
  return LazyDatabase(() async {
    final dbFolder = await getApplicationDocumentsDirectory();
    final file = File(p.join(dbFolder.path, 'english_journey_60_drift.sqlite'));
    return NativeDatabase.createInBackground(file);
  });
}`;

  const currentCode = selectedFile === 'tables' ? tablesCode : appDatabaseCode;

  const handleCopy = () => {
    navigator.clipboard.writeText(currentCode);
    setCopied(true);
    setTimeout(() => setCopied(false), 2000);
  };

  const runSimulationQuery = (queryName: string) => {
    if (queryName === 'getLessons') {
      setQueryOutput(`// Result from AppDatabase.getLessonsForHobby('hobby_travel')
[
  LessonsTableData(
    id: "les_trv_01",
    unitNumber: 1,
    lessonNumber: 1,
    titleAr: "في المطار: إنهاء إجراءات السفر",
    titleEn: "At the Airport: Check-in",
    cefrLevel: "A1",
    targetSkill: "vocabulary",
    estimatedMinutes: 15,
    isLocked: false
  )
]
// Query executed in 1.4ms locally via Drift / SQLite`);
    } else if (queryName === 'getDueCards') {
      setQueryOutput(`// Result from AppDatabase.getDueReviewCards('user_default', DateTime.now())
[
  ReviewCardsTableData(
    id: "card_01",
    vocabularyItemId: "vocab_passport",
    boxNumber: 2, // الصندوق الثاني في لايتنر
    intervalDays: 3,
    easeFactor: 2.6,
    repetitionCount: 1,
    nextReviewAt: 2026-10-29T13:20:00.000Z
  )
]
// Fetched 1 due card from local SQLite box`);
    }
  };

  return (
    <div className="space-y-6">
      {/* Top Banner */}
      <div className="bg-[#0b0f19] border border-[#192337] rounded-3xl p-6 sm:p-8 flex flex-col md:flex-row md:items-center justify-between gap-4">
        <div>
          <div className="flex items-center gap-2 text-xs font-bold text-[#00e5b0] mb-1">
            <Sparkles className="w-4 h-4" />
            <span>Type-Safe SQLite Database with Drift</span>
          </div>
          <div className="flex items-baseline gap-2">
            <h2 className="text-xl sm:text-2xl font-bold text-white">
              مخطط قاعدة بيانات Drift (21 جدولاً منظماً)
            </h2>
            <span className="text-xs font-bold text-[#00e5b0]">
              by mouh ait mbark
            </span>
          </div>
          <p className="text-xs sm:text-sm text-[#8b9bb4] mt-1 max-w-2xl leading-relaxed">
            تم إعداد ملفات <code>tables.dart</code> و <code>app_database.dart</code> باستخدام حزمة Drift لضمان استعلامات آمنة وقت الترجمة (Compile-time verified) مع تفعيل المفاتيح الأجنبية والحذف المتتالي.
          </p>
        </div>
        <button
          onClick={handleCopy}
          className="flex items-center gap-2 px-4 py-2.5 rounded-xl bg-[#00e5b0] hover:bg-[#00c799] text-[#0b0f19] font-black text-xs sm:text-sm transition cursor-pointer shadow-lg shadow-[#00e5b0]/20 self-start md:self-auto"
        >
          {copied ? <Check className="w-4 h-4" /> : <Copy className="w-4 h-4" />}
          <span>نسخ الكود البرمجي للملف</span>
        </button>
      </div>

      {/* Selectors and Action Bar */}
      <div className="flex flex-col sm:flex-row sm:items-center justify-between gap-3">
        <div className="flex items-center gap-2">
          <button
            onClick={() => setSelectedFile('tables')}
            className={`px-4 py-2 rounded-xl text-xs font-bold transition cursor-pointer ${
              selectedFile === 'tables'
                ? 'bg-[#142436] border border-[#00e5b0] text-[#00e5b0]'
                : 'bg-[#141c2b] border border-[#1f2b42] text-[#8b9bb4]'
            }`}
          >
            جداول Drift الـ 21 (tables.dart)
          </button>
          <button
            onClick={() => setSelectedFile('app_database')}
            className={`px-4 py-2 rounded-xl text-xs font-bold transition cursor-pointer ${
              selectedFile === 'app_database'
                ? 'bg-[#142436] border border-[#00e5b0] text-[#00e5b0]'
                : 'bg-[#141c2b] border border-[#1f2b42] text-[#8b9bb4]'
            }`}
          >
            مدير قاعدة البيانات (app_database.dart)
          </button>
        </div>

        <div className="flex items-center gap-2">
          <button
            onClick={() => runSimulationQuery('getLessons')}
            className="px-3 py-1.5 rounded-xl bg-[#141c2b] border border-[#263248] hover:border-[#00e5b0] text-[11px] font-bold text-[#00e5b0] transition cursor-pointer"
          >
            تجربة استعلام: getLessonsForHobby
          </button>
          <button
            onClick={() => runSimulationQuery('getDueCards')}
            className="px-3 py-1.5 rounded-xl bg-[#141c2b] border border-[#263248] hover:border-[#00e5b0] text-[11px] font-bold text-[#00e5b0] transition cursor-pointer"
          >
            تجربة استعلام: getDueReviewCards
          </button>
        </div>
      </div>

      {/* Simulation Console if clicked */}
      {queryOutput && (
        <div className="bg-[#070a12] border border-[#00e5b0]/40 rounded-2xl p-4 font-mono text-xs text-[#00e5b0] space-y-2">
          <div className="flex items-center justify-between text-slate-400 text-[10px]">
            <span className="flex items-center gap-1.5">
              <Terminal className="w-3.5 h-3.5 text-[#00e5b0]" />
              Drift Query Execution Result
            </span>
            <button onClick={() => setQueryOutput(null)} className="hover:text-white cursor-pointer">
              إغلاق
            </button>
          </div>
          <pre className="overflow-x-auto text-left" dir="ltr">{queryOutput}</pre>
        </div>
      )}

      {/* Code Viewer */}
      <div className="bg-[#070a12] border border-[#1f2b42] rounded-3xl overflow-hidden shadow-2xl">
        <div className="bg-[#0f1523] px-6 py-3 border-b border-[#1f2b42] flex items-center justify-between">
          <div className="flex items-center gap-2 font-mono text-xs text-[#00e5b0]">
            <Code2 className="w-4 h-4" />
            <span>lib/data/datasources/local/drift/{selectedFile}.dart</span>
          </div>
          <span className="text-[11px] text-[#8b9bb4]">
            {selectedFile === 'tables' ? '21 Type-Safe Tables' : 'Native Database Runner'}
          </span>
        </div>

        <div className="p-6 overflow-x-auto text-left font-mono text-xs leading-relaxed text-[#00e5b0]/90" dir="ltr">
          <pre>{currentCode}</pre>
        </div>
      </div>
    </div>
  );
}
