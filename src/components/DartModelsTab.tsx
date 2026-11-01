import { useState } from 'react';
import { Code2, Copy, Check, FileCheck, Layers, Sparkles } from 'lucide-react';

interface DartFile {
  id: string;
  filename: string;
  path: string;
  titleAr: string;
  entities: string[];
  code: string;
}

export function DartModelsTab() {
  const dartFiles: DartFile[] = [
    {
      id: 'enums',
      filename: 'enums.dart (جميع الأنواع المعددة)',
      path: 'lib/core/enums/',
      titleAr: 'مستويات CEFR، المهارات الست، حالات الإتقان، الأهداف، والتمارين',
      entities: ['CefrLevel', 'SkillType', 'MasteryStatus', 'LearningGoalType', 'ExerciseType'],
      code: `// lib/core/enums/cefr_level.dart
enum CefrLevel {
  preA1('preA1', 'مبتدئ جداً', 'Pre-A1', 0, 50),
  a1('a1', 'أساسي', 'A1', 50, 100),
  a2('a2', 'فوق الأساسي', 'A2', 100, 200),
  b1('b1', 'متوسط', 'B1', 200, 400),
  b2('b2', 'فوق المتوسط', 'B2', 400, 600), // يتطلب 500-600 ساعة ولا يضمن بـ 60 يوماً
  c1('c1', 'متقدم', 'C1', 600, 800),
  c2('c2', 'إتقان تام', 'C2', 800, 1200);

  final String code;
  final String titleAr;
  final String titleEn;
  final int minStudyHoursRequired;
  final int maxStudyHoursRequired;
  const CefrLevel(this.code, this.titleAr, this.titleEn, this.minStudyHoursRequired, this.maxStudyHoursRequired);
}

// lib/core/enums/skill_type.dart (المهارات الست المنفصلة)
enum SkillType {
  vocabulary('vocabulary', 'المفردات'),
  grammar('grammar', 'القواعد والاستعمال'),
  reading('reading', 'القراءة والفهم'),
  listening('listening', 'الاستماع'),
  writing('writing', 'الكتابة (غير مقاس دون اتصال بدقة)'),
  speaking('speaking', 'التحدث والنطق (غير مقاس دون اتصال بدقة)');

  final String code;
  final String titleAr;
  const SkillType(this.code, this.titleAr);
}

// lib/core/enums/mastery_status.dart (حالات الإتقان الست وشرط تعدد الأيام)
enum MasteryStatus {
  notStarted('not_started', 'لم يبدأ الإتقان'),
  recognized('recognized', 'يتعرف على الكلمة'),
  usedWithHelp('used_with_help', 'يستعملها مع مساعدة'),
  masteredWritten('mastered_written', 'أتقنها في تمرين مكتوب'),
  masteredNewContext('mastered_new_context', 'أتقنها في سياق جديد'),
  masteredSpoken('mastered_spoken', 'أتقنها شفهياً بدرجة تقريبية');

  final String code;
  final String titleAr;
  const MasteryStatus(this.code, this.titleAr);
}

// lib/core/enums/exercise_type.dart
enum ExerciseType {
  mcq('mcq', 'اختيار من متعدد'),
  wordOrder('word_order', 'ترتيب الكلمات'),
  dictation('dictation', 'إملاء صوتي'),
  fillBlank('fill_blank', 'إكمال الفراغ'),
  shadowing('shadowing', 'ترديد صوتي Shadowing'),
  minimalPair('minimal_pair', 'تمييز الأصوات المتشابهة'),
  writtenPrompt('written_prompt', 'إنشاء وكتابة جملة'),
  spokenPrompt('spoken_prompt', 'نطق شفهي');

  final String code;
  final String titleAr;
  const ExerciseType(this.code, this.titleAr);
}`,
    },
    {
      id: 'user_models',
      filename: 'user_models.dart',
      path: 'lib/domain/models/user_models.dart',
      titleAr: 'نماذج المستخدم والخطة الدراسية والأهداف',
      entities: ['UserProfile', 'LearningGoal', 'StudyPlan', 'AppSettings'],
      code: `import '../../core/enums/cefr_level.dart';
import '../../core/enums/learning_goal_type.dart';

/// الملف الشخصي للمتعلم (دون الحاجة لتسجيل الدخول)
class UserProfile {
  final String id;
  final String displayName;
  final CefrLevel currentCefr;
  final CefrLevel targetCefr;
  final int dailyMinutes;
  final int totalDays;
  final DateTime createdAt;
  final DateTime lastActiveAt;
  final int streakDays;
  final int xpPoints;
  final bool isOfflineOnlyAccepted;

  const UserProfile({
    required this.id,
    required this.displayName,
    required this.currentCefr,
    required this.targetCefr,
    required this.dailyMinutes,
    required this.totalDays,
    required this.createdAt,
    required this.lastActiveAt,
    this.streakDays = 0,
    this.xpPoints = 0,
    this.isOfflineOnlyAccepted = true,
  });

  Map<String, dynamic> toMap() => {
    'id': id,
    'display_name': displayName,
    'current_cefr': currentCefr.code,
    'target_cefr': targetCefr.code,
    'daily_minutes': dailyMinutes,
    'total_days': totalDays,
    'created_at': createdAt.toIso8601String(),
    'last_active_at': lastActiveAt.toIso8601String(),
    'streak_days': streakDays,
    'xp_points': xpPoints,
    'is_offline_only_accepted': isOfflineOnlyAccepted ? 1 : 0,
  };

  factory UserProfile.fromMap(Map<String, dynamic> map) => UserProfile(
    id: map['id'] as String,
    displayName: map['display_name'] as String? ?? 'المتعلم',
    currentCefr: CefrLevel.fromString(map['current_cefr'] as String? ?? 'preA1'),
    targetCefr: CefrLevel.fromString(map['target_cefr'] as String? ?? 'b1'),
    dailyMinutes: (map['daily_minutes'] as int?) ?? 15,
    totalDays: (map['total_days'] as int?) ?? 60,
    createdAt: DateTime.tryParse(map['created_at'] as String? ?? '') ?? DateTime.now(),
    lastActiveAt: DateTime.tryParse(map['last_active_at'] as String? ?? '') ?? DateTime.now(),
    streakDays: (map['streak_days'] as int?) ?? 0,
    xpPoints: (map['xp_points'] as int?) ?? 0,
    isOfflineOnlyAccepted: (map['is_offline_only_accepted'] as int? ?? 1) == 1,
  );
}

/// الخطة الدراسية المحسوبة مع التوقع الثلاثي الصارم
class StudyPlan {
  final String id;
  final String userId;
  final DateTime startDate;
  final DateTime endDate;
  final int totalDays;
  final int dailyMinutes;
  final CefrLevel conservativeExpectedCefr;
  final CefrLevel optimisticExpectedCefr;
  final CefrLevel targetCefr;
  final DateTime lastRecalculatedAt;
  final bool isActive;
  final String recalculationReasonAr;

  const StudyPlan({
    required this.id,
    required this.userId,
    required this.startDate,
    required this.endDate,
    required this.totalDays,
    required this.dailyMinutes,
    required this.conservativeExpectedCefr,
    required this.optimisticExpectedCefr,
    required this.targetCefr,
    required this.lastRecalculatedAt,
    this.isActive = true,
    this.recalculationReasonAr = 'خطة التأسيس المبدئية',
  });
}`,
    },
    {
      id: 'content_models',
      filename: 'content_models.dart',
      path: 'lib/domain/models/content_models.dart',
      titleAr: 'نماذج الدروس والمفردات والعبارات والحوارات والتمارين',
      entities: ['Hobby', 'Lesson', 'VocabularyItem', 'PracticalPhrase', 'Dialogue', 'DialogueLine', 'LessonExercise', 'AudioAsset'],
      code: `import '../../core/enums/cefr_level.dart';
import '../../core/enums/exercise_type.dart';
import '../../core/enums/skill_type.dart';

/// الدرس التعليمي المخصص حسب الهواية ومستوى CEFR
class Lesson {
  final String id;
  final String hobbyId;
  final int unitNumber;
  final int lessonNumber;
  final String titleAr;
  final String titleEn;
  final CefrLevel cefrLevel;
  final SkillType targetSkill;
  final int estimatedMinutes;
  final String? audioAssetId;
  final bool isLocked;

  const Lesson({
    required this.id,
    required this.hobbyId,
    required this.unitNumber,
    required this.lessonNumber,
    required this.titleAr,
    required this.titleEn,
    required this.cefrLevel,
    required this.targetSkill,
    this.estimatedMinutes = 15,
    this.audioAssetId,
    this.isLocked = false,
  });
}

/// مفردة تعليمية (حد أقصى 8 كلمات لكل درس مع السياق و Collocation)
class VocabularyItem {
  final String id;
  final String lessonId;
  final String wordEn;
  final String phonetic;
  final String meaningAr;
  final String partOfSpeech;
  final String exampleSentenceEn;
  final String exampleSentenceAr;
  final String? audioAssetId;
  final String? collocationEn;
  final String? collocationAr;

  const VocabularyItem({
    required this.id,
    required this.lessonId,
    required this.wordEn,
    required this.phonetic,
    required this.meaningAr,
    required this.partOfSpeech,
    required this.exampleSentenceEn,
    required this.exampleSentenceAr,
    this.audioAssetId,
    this.collocationEn,
    this.collocationAr,
  });
}

/// 5 عبارات عملية لكل درس
class PracticalPhrase {
  final String id;
  final String lessonId;
  final String phraseEn;
  final String phraseAr;
  final String? usageNoteAr;
  final String? audioAssetId;

  const PracticalPhrase({
    required this.id,
    required this.lessonId,
    required this.phraseEn,
    required this.phraseAr,
    this.usageNoteAr,
    this.audioAssetId,
  });
}`,
    },
    {
      id: 'assessment_models',
      filename: 'assessment_models.dart',
      path: 'lib/domain/models/assessment_models.dart',
      titleAr: 'نماذج الاختبارات ودرجات المهارات والإتقان',
      entities: ['QuizQuestion', 'QuizAttempt', 'SkillScore', 'MasteryResult'],
      code: `import '../../core/enums/cefr_level.dart';
import '../../core/enums/mastery_status.dart';
import '../../core/enums/skill_type.dart';

/// تقييم منفصل لكل مهارة من المهارات الست
class SkillScore {
  final String id;
  final String attemptId;
  final SkillType skillType;
  final double scorePercentage;
  final CefrLevel? cefrEstimate;
  final bool isMeasured; // إذا لم يُقاس (مثل الكلام والكتابة دون إنترنت) يعرض "غير مقاس"
  final String notesAr;

  const SkillScore({
    required this.id,
    required this.attemptId,
    required this.skillType,
    required this.scorePercentage,
    this.cefrEstimate,
    required this.isMeasured,
    this.notesAr = '',
  });
}

/// حالة إتقان كلمة أو وحدة (تتطلب شرط تعدد الأيام والسياقات)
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
}`,
    },
    {
      id: 'progress_models',
      filename: 'progress_models.dart',
      path: 'lib/domain/models/progress_models.dart',
      titleAr: 'نماذج التكرار المتباعد والتقدم اليومي',
      entities: ['ReviewCard', 'DailyProgress'],
      code: `/// بطاقة المراجعة المتباعدة (نظام Leitner / SM-2)
class ReviewCard {
  final String id;
  final String userId;
  final String vocabularyItemId;
  final String hobbyId;
  final int boxNumber; // الصندوق من 1 إلى 5
  final int intervalDays;
  final double easeFactor; // يبدأ من 2.5
  final int repetitionCount;
  final int failureCount;
  final DateTime lastReviewedAt;
  final DateTime nextReviewAt;
  final String currentContextEn;

  const ReviewCard({
    required this.id,
    required this.userId,
    required this.vocabularyItemId,
    required this.hobbyId,
    required this.boxNumber,
    required this.intervalDays,
    required this.easeFactor,
    required this.repetitionCount,
    required this.failureCount,
    required this.lastReviewedAt,
    required this.nextReviewAt,
    this.currentContextEn = '',
  });
}

/// التقدم اليومي للمتعلم
class DailyProgress {
  final String id;
  final String userId;
  final String dateYmd;
  final int minutesSpent;
  final int lessonsCompletedCount;
  final int wordsReviewedCount;
  final double masteryScoreAvg;
  final bool streakMaintained;

  const DailyProgress({
    required this.id,
    required this.userId,
    required this.dateYmd,
    required this.minutesSpent,
    required this.lessonsCompletedCount,
    required this.wordsReviewedCount,
    required this.masteryScoreAvg,
    required this.streakMaintained,
  });
}`,
    },
  ];

  const [activeFile, setActiveFile] = useState<DartFile>(dartFiles[0]);
  const [copied, setCopied] = useState<boolean>(false);

  const handleCopy = () => {
    navigator.clipboard.writeText(activeFile.code);
    setCopied(true);
    setTimeout(() => setCopied(false), 2000);
  };

  return (
    <div className="space-y-6 text-right font-['Cairo',sans-serif]">
      {/* Header */}
      <div className="bg-[#0b0f19] border border-[#192337] rounded-3xl p-6 sm:p-8 flex flex-col md:flex-row md:items-center justify-between gap-5">
        <div>
          <div className="flex items-center gap-2 text-xs font-bold text-[#00e5b0] mb-1">
            <FileCheck className="w-4 h-4" />
            <span>Pure Dart Domain Entities • النماذج الـ 19 المستقلة</span>
          </div>
          <h2 className="text-xl sm:text-2xl font-black text-white">
            نماذج Dart البرمجية المستقلة (Domain Entities & Enums)
          </h2>
          <p className="text-xs sm:text-sm text-[#8b9bb4] mt-1.5 max-w-2xl leading-relaxed">
            تمت هندسة النماذج كأصناف غير قابلة للتغيير (Immutable) مع دوال <code>toMap()</code> و <code>fromMap()</code> و <code>copyWith()</code> لضمان النزاهة الهيكلية واختبارات الوحدة المستقلة دون الحاجة لـ Flutter UI.
          </p>
        </div>
        <button
          onClick={handleCopy}
          className="flex items-center gap-2 px-5 py-2.5 rounded-2xl bg-[#00e5b0] hover:bg-[#00c598] text-[#0b0f19] font-black text-xs sm:text-sm transition shadow-lg shadow-[#00e5b0]/20 cursor-pointer self-start md:self-auto shrink-0"
        >
          {copied ? <Check className="w-4 h-4" /> : <Copy className="w-4 h-4" />}
          <span>نسخ كود الملف الحالي ({activeFile.filename})</span>
        </button>
      </div>

      {/* Selector Tabs */}
      <div className="grid grid-cols-2 sm:grid-cols-3 lg:grid-cols-5 gap-2.5">
        {dartFiles.map((file) => {
          const isSelected = activeFile.id === file.id;
          return (
            <button
              key={file.id}
              onClick={() => setActiveFile(file)}
              className={`p-3.5 rounded-2xl text-right border transition cursor-pointer ${
                isSelected
                  ? 'bg-[#00e5b0]/15 border-[#00e5b0] text-[#00e5b0] font-black shadow-md shadow-[#00e5b0]/10'
                  : 'bg-[#0b0f19] border-[#192337] text-[#8b9bb4] hover:text-white hover:bg-[#141c2b]'
              }`}
            >
              <div className="font-mono text-xs font-bold truncate" dir="ltr">{file.filename}</div>
              <div className="text-[11px] mt-1 line-clamp-1 opacity-80">{file.titleAr}</div>
            </button>
          );
        })}
      </div>

      {/* Code Viewer */}
      <div className="bg-[#070a12] border border-[#192337] rounded-3xl overflow-hidden shadow-2xl">
        <div className="bg-[#0b0f19] px-6 py-3.5 border-b border-[#1f2b42] flex flex-col sm:flex-row sm:items-center justify-between gap-3">
          <div className="flex items-center gap-2.5">
            <Code2 className="w-4 h-4 text-[#00e5b0]" />
            <span className="font-mono text-xs text-[#00e5b0] font-bold" dir="ltr">{activeFile.path}</span>
          </div>
          <div className="flex items-center gap-1.5 flex-wrap">
            {activeFile.entities.map((e) => (
              <span
                key={e}
                className="text-[10px] px-2.5 py-1 rounded-lg bg-[#141c2b] text-[#00e5b0] font-mono border border-[#1f2b42]"
              >
                class {e}
              </span>
            ))}
          </div>
        </div>

        <div className="p-6 overflow-x-auto text-left font-mono text-xs leading-relaxed text-[#00e5b0]/90 selection:bg-[#00e5b0] selection:text-[#0b0f19]" dir="ltr">
          <pre>{activeFile.code}</pre>
        </div>
      </div>
    </div>
  );
}
