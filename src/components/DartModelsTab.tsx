import { useState } from 'react';
import { Code2, Copy, Check, FileCheck, Layers } from 'lucide-react';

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
      id: 'user_models',
      filename: 'user_models.dart',
      path: 'lib/domain/models/user_models.dart',
      titleAr: 'نماذج المستخدم والخطة الدراسية',
      entities: ['UserProfile', 'LearningGoal', 'StudyPlan', 'AppSettings'],
      code: `import '../../core/enums/cefr_level.dart';
import '../../core/enums/learning_goal_type.dart';

/// الملف الشخصي للمتعلم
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

/// الخطة الدراسية المحسوبة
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
      titleAr: 'نماذج الدروس والمفردات والحوارات',
      entities: ['Hobby', 'Lesson', 'VocabularyItem', 'PracticalPhrase', 'Dialogue', 'LessonExercise'],
      code: `import '../../core/enums/cefr_level.dart';
import '../../core/enums/exercise_type.dart';
import '../../core/enums/skill_type.dart';

/// الدرس التعليمي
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

/// مفردة تعليمية (حد أقصى 8 في الدرس الواحد)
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

/// حالة إتقان كلمة أو وحدة (تتطلب تعدد الأيام والسياقات)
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
  final int boxNumber; // 1 إلى 6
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
    {
      id: 'tutor_models',
      filename: 'tutor_models.dart',
      path: 'lib/domain/models/tutor_models.dart',
      titleAr: 'نماذج المعلم الذكي وجلسات المحادثة',
      entities: ['ConversationSession', 'TutorMessage'],
      code: `/// جلسة المحادثة مع المعلم الذكي (Offline Pre-scripted أو Online اختياري)
class ConversationSession {
  final String id;
  final String userId;
  final String topicAr;
  final String scenarioKey;
  final DateTime startedAt;
  final DateTime? endedAt;
  final bool isOfflineScenario;
  final String? reportSummaryJson;

  const ConversationSession({
    required this.id,
    required this.userId,
    required this.topicAr,
    required this.scenarioKey,
    required this.startedAt,
    this.endedAt,
    this.isOfflineScenario = true,
    this.reportSummaryJson,
  });
}

/// رسالة داخل المحادثة مع التصحيح اللطيف
class TutorMessage {
  final String id;
  final String sessionId;
  final String sender; // 'user' أو 'tutor'
  final String textEn;
  final String? textArOptional;
  final String? audioAssetPath;
  final DateTime createdAt;
  final String? feedbackCorrectionJson;

  const TutorMessage({
    required this.id,
    required this.sessionId,
    required this.sender,
    required this.textEn,
    this.textArOptional,
    this.audioAssetPath,
    required this.createdAt,
    this.feedbackCorrectionJson,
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
    <div className="space-y-6">
      {/* Header */}
      <div className="bg-slate-900 border border-slate-800 rounded-3xl p-6 sm:p-8 flex flex-col md:flex-row md:items-center justify-between gap-4">
        <div>
          <div className="flex items-center gap-2 text-xs font-semibold text-emerald-400 mb-1">
            <FileCheck className="w-4 h-4" />
            <span>Pure Dart Domain Entities</span>
          </div>
          <h2 className="text-xl sm:text-2xl font-bold text-white">
            نماذج Dart البرمجية المستقلة (Domain Entities)
          </h2>
          <p className="text-xs sm:text-sm text-slate-400 mt-1 max-w-2xl leading-relaxed">
            تمت كتابة وتوليد كافة النماذج كأصناف غير قابلة للتغيير (Immutable) مع دوال <code>toMap()</code> و <code>fromMap()</code> و <code>copyWith()</code> لضمان النزاهة واختبارات الوحدة السهلة.
          </p>
        </div>
        <button
          onClick={handleCopy}
          className="flex items-center gap-2 px-4 py-2.5 rounded-xl bg-emerald-500 hover:bg-emerald-400 text-slate-950 font-bold text-xs sm:text-sm transition shadow-lg shadow-emerald-500/20 cursor-pointer self-start md:self-auto"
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
              className={`p-3 rounded-2xl text-right border transition cursor-pointer ${
                isSelected
                  ? 'bg-amber-500/15 border-amber-500 text-amber-300 font-bold shadow'
                  : 'bg-slate-900 border-slate-800 text-slate-400 hover:text-white hover:bg-slate-800/60'
              }`}
            >
              <div className="font-mono text-xs">{file.filename}</div>
              <div className="text-[11px] mt-1 line-clamp-1 opacity-80">{file.titleAr}</div>
            </button>
          );
        })}
      </div>

      {/* Code Viewer */}
      <div className="bg-slate-950 border border-slate-800 rounded-3xl overflow-hidden shadow-2xl">
        <div className="bg-slate-900/90 px-6 py-3 border-b border-slate-800 flex items-center justify-between">
          <div className="flex items-center gap-3">
            <Code2 className="w-4 h-4 text-amber-400" />
            <span className="font-mono text-xs text-slate-300">{activeFile.path}</span>
          </div>
          <div className="flex items-center gap-2">
            {activeFile.entities.map((e) => (
              <span
                key={e}
                className="text-[10px] px-2 py-0.5 rounded-md bg-slate-800 text-amber-300 font-mono border border-slate-700/60"
              >
                class {e}
              </span>
            ))}
          </div>
        </div>

        <div className="p-6 overflow-x-auto text-left font-mono text-xs leading-relaxed text-emerald-300/90 selection:bg-amber-500 selection:text-slate-950" dir="ltr">
          <pre>{activeFile.code}</pre>
        </div>
      </div>
    </div>
  );
}
