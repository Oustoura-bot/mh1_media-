import 'package:drift/drift.dart';

import '../../core/services/supabase_auth_client.dart';
import '../datasources/local/drift/app_database.dart';

/// مزامنة التقدم بين قاعدة البيانات المحلية وحساب Supabase.
///
/// الاتجاهين:
///  - push: من الجهاز للسيرفر (بعد كل جلسة، فالخلفية).
///  - pull: من السيرفر للجهاز (ملي كيدخل المستخدم من جديد، مثلاً بعد مسح التطبيق).
///
/// القاعدة اللي كتحمي التقدم: كل سجل كيتعرف بمعرّف ثابت
/// (`progress_<lessonId>`، `progress_daily_<ymd>`، `leitner_<wordId>`)،
/// والسيرفر كيعاود يكتب فوق نفس الصف بلا ما يتكرر.
///
/// فـpull ما كنعوّضوش المحلي بالجاي من السيرفر بشكل أعمى: كنديرو دمج
/// «الأكبر كيربح» لكل خانة، باش جهاز متقدم ما يتراجعش للتقدم القديم.
class SupabaseProgressSync {
  SupabaseProgressSync(this._db, {SupabaseAuthClient? client})
      : _client = client ?? SupabaseAuthClient.instance;

  final AppDatabase _db;
  final SupabaseAuthClient _client;

  static const String entityType = 'progress';

  /// نوع سجلات بطاقات التكرار المتباعد (لايتنر).
  static const String leitnerEntityType = 'leitner';

  /// بادئة معرّف سجل اليوم الدراسي.
  static const String dailyIdPrefix = 'progress_daily_';

  /// مفتاح كيميّز سجل اليوم الدراسي داخل payload.
  static const String dailyKind = 'daily';

  /// كيرفع صفوف التقدم ديال المستخدم. كيرجع عدد السجلات المرفوعة.
  Future<int> push({
    required SupabaseAccount account,
    required String userId,
  }) async {
    final lessonRows = await (_db.select(_db.lessonProgressTable)
          ..where((t) => t.userId.equals(userId)))
        .get();
    final dailyRows = await (_db.select(_db.dailyProgressTable)
          ..where((t) => t.userId.equals(userId) & t.minutesSpent.isBiggerThanValue(0)))
        .get();
    final cardRows = await (_db.select(_db.reviewCardsTable)
          ..where((t) => t.userId.equals(userId)))
        .get();

    final records = <Map<String, dynamic>>[
      ...lessonRows.map((row) => _lessonRecord(account, row)),
      ...dailyRows.map((row) => _dailyRecord(account, row)),
      ...cardRows.map((row) => _leitnerRecord(account, row)),
    ];

    if (records.isEmpty) {
      return 0;
    }

    await _client.upsertRecords(account: account, records: records);
    return records.length;
  }

  Map<String, dynamic> _lessonRecord(
    SupabaseAccount account,
    LessonProgressTableData row,
  ) {
    return <String, dynamic>{
      'user_id': account.userId,
      'id': '${entityType}_${row.lessonId}',
      'entity_type': entityType,
      'version': 1,
      'updated_at': row.lastViewedAt.toUtc().toIso8601String(),
      'payload': <String, dynamic>{
        'lessonId': row.lessonId,
        'dayNumber': row.dayNumber,
        'mastery': row.masteryScore,
        'bestScore': row.score,
        'attempts': row.attemptsCount,
        'minutes': 0,
        'status': row.status,
        'lastViewedAt': row.lastViewedAt.toUtc().toIso8601String(),
      },
    };
  }

  /// سجل اليوم الدراسي: النسخة كتكبر مع الدقائق والدروس، فالسيرفر كيقبل التحديث
  /// والإنجازات ما كتضيعش فحالة تعارض بين جهازين.
  Map<String, dynamic> _dailyRecord(
    SupabaseAccount account,
    DailyProgressTableData row,
  ) {
    final day = _parseDay(row.dateYmd);
    return <String, dynamic>{
      'user_id': account.userId,
      'id': '$dailyIdPrefix${row.dateYmd}',
      'entity_type': entityType,
      'version': 1 + (row.minutesSpent * 10) + row.lessonsCompletedCount,
      'updated_at': DateTime.utc(day.year, day.month, day.day, 12).toIso8601String(),
      'payload': <String, dynamic>{
        'kind': dailyKind,
        'dateYmd': row.dateYmd,
        'minutesSpent': row.minutesSpent,
        'lessonsCompleted': row.lessonsCompletedCount,
        'wordsReviewed': row.wordsReviewedCount,
        'streakMaintained': row.streakMaintained,
        'masteryScoreAvg': row.masteryScoreAvg,
      },
    };
  }

  /// بطاقة تكرار متباعد: الصندوق (box) هو أهم خانة، والنسخة كتكبر معاه
  /// باش السيرفر يحتفظ بالتقدم الأبعد.
  Map<String, dynamic> _leitnerRecord(
    SupabaseAccount account,
    ReviewCardsTableData row,
  ) {
    return <String, dynamic>{
      'user_id': account.userId,
      'id': '${leitnerEntityType}_${row.vocabularyItemId}',
      'entity_type': leitnerEntityType,
      'version': (row.boxNumber * 1000) + row.repetitionCount,
      'updated_at': row.lastReviewedAt.toUtc().toIso8601String(),
      'payload': <String, dynamic>{
        'vocabularyItemId': row.vocabularyItemId,
        'hobbyId': row.hobbyId,
        'boxNumber': row.boxNumber,
        'intervalDays': row.intervalDays,
        'easeFactor': row.easeFactor,
        'repetitionCount': row.repetitionCount,
        'failureCount': row.failureCount,
        'lastReviewedAt': row.lastReviewedAt.toUtc().toIso8601String(),
        'nextReviewAt': row.nextReviewAt.toUtc().toIso8601String(),
        'currentContextEn': row.currentContextEn,
      },
    };
  }

  /// كيجيب سجلات التقدم من السيرفر ويكتبهم محلياً. كيرجع عدد الصفوف المحدّثة.
  Future<int> pull({
    required SupabaseAccount account,
    required String userId,
  }) async {
    final records = await _client.fetchRecords(account: account);
    var applied = 0;

    for (final record in records) {
      final entityTypeValue = (record['entity_type'] ?? '').toString();
      final payload = record['payload'];
      if (payload is! Map) {
        continue;
      }

      if (entityTypeValue == leitnerEntityType) {
        final changed = await _applyLeitner(payload: payload, userId: userId);
        if (changed) applied++;
        continue;
      }

      if (entityTypeValue != entityType) {
        continue;
      }

      if ((payload['kind'] ?? '').toString() == dailyKind) {
        final changed = await _applyDaily(payload: payload, userId: userId);
        if (changed) applied++;
        continue;
      }

      final changed = await _applyLesson(payload: payload, userId: userId);
      if (changed) applied++;
    }

    return applied;
  }

  /// دمج درس واحد: كل خانة كتاخد الأكبر (المستوى، أحسن نقطة، عدد المحاولات)،
  /// والتاريخ كياخد الأحدث. هكذا جهاز فيه تقدم أكبر ما كيتراجعش.
  Future<bool> _applyLesson({
    required Map<dynamic, dynamic> payload,
    required String userId,
  }) async {
    final lessonId = (payload['lessonId'] ?? '').toString();
    if (lessonId.isEmpty) {
      return false;
    }

    final incomingMastery = _num(payload['mastery']);
    final incomingScore = _num(payload['bestScore']);
    final incomingAttempts = _int(payload['attempts']);
    final incomingDay = _int(payload['dayNumber']);
    final incomingViewedAt =
        DateTime.tryParse((payload['lastViewedAt'] ?? '').toString()) ??
            DateTime.now();
    final incomingStatus = (payload['status'] ?? '').toString();

    final existing = await (_db.select(_db.lessonProgressTable)
          ..where((t) => t.userId.equals(userId) & t.lessonId.equals(lessonId)))
        .getSingleOrNull();

    if (existing == null) {
      await _db.into(_db.lessonProgressTable).insertOnConflictUpdate(
            LessonProgressTableCompanion.insert(
              id: 'lp_${userId}_$lessonId',
              userId: userId,
              lessonId: lessonId,
              dayNumber: incomingDay < 1 ? 1 : incomingDay,
              startedAt: incomingViewedAt,
              lastViewedAt: incomingViewedAt,
              status: Value(incomingStatus.isEmpty ? 'in_progress' : incomingStatus),
              score: Value(incomingScore),
              masteryScore: Value(incomingMastery),
              attemptsCount: Value(incomingAttempts),
              isNew: const Value(false),
            ),
          );
      return true;
    }

    final mastery = incomingMastery > existing.masteryScore
        ? incomingMastery
        : existing.masteryScore;
    final score = incomingScore > existing.score ? incomingScore : existing.score;
    final attempts = _max(incomingAttempts, existing.attemptsCount);
    final day = incomingDay > existing.dayNumber ? incomingDay : existing.dayNumber;
    final viewedAt = incomingViewedAt.isAfter(existing.lastViewedAt)
        ? incomingViewedAt
        : existing.lastViewedAt;
    final status = _pickLessonStatus(existing.status, incomingStatus);

    final unchanged = mastery == existing.masteryScore &&
        score == existing.score &&
        attempts == existing.attemptsCount &&
        day == existing.dayNumber &&
        !viewedAt.isAfter(existing.lastViewedAt) &&
        status == existing.status;
    if (unchanged) {
      return false;
    }

    await _db.into(_db.lessonProgressTable).insertOnConflictUpdate(
          LessonProgressTableCompanion.insert(
            id: existing.id,
            userId: userId,
            lessonId: lessonId,
            dayNumber: day,
            startedAt: existing.startedAt,
            lastViewedAt: viewedAt,
            status: Value(status),
            score: Value(score),
            masteryScore: Value(mastery),
            attemptsCount: Value(attempts),
            isNew: Value(existing.isNew),
            isReview: Value(existing.isReview),
            completedAt: Value(existing.completedAt),
          ),
        );
    return true;
  }

  /// كيدمج يوم دراسي جاي من السيرفر: كياخد الأكبر دائماً حتى ما يضيعش تقدم.
  Future<bool> _applyDaily({
    required Map<dynamic, dynamic> payload,
    required String userId,
  }) async {
    final dateYmd = (payload['dateYmd'] ?? '').toString();
    if (dateYmd.isEmpty) {
      return false;
    }

    final incomingMinutes = _int(payload['minutesSpent']);
    final incomingLessons = _int(payload['lessonsCompleted']);
    final incomingWords = _int(payload['wordsReviewed']);
    final incomingMastery = _num(payload['masteryScoreAvg']);
    final incomingStreak = payload['streakMaintained'] == true;

    final existing = await (_db.select(_db.dailyProgressTable)
          ..where((t) => t.userId.equals(userId) & t.dateYmd.equals(dateYmd)))
        .getSingleOrNull();

    final minutes = _max(existing?.minutesSpent ?? 0, incomingMinutes);
    final lessons = _max(existing?.lessonsCompletedCount ?? 0, incomingLessons);
    final words = _max(existing?.wordsReviewedCount ?? 0, incomingWords);
    final mastery = (existing?.masteryScoreAvg ?? 0.0) > incomingMastery
        ? existing!.masteryScoreAvg
        : incomingMastery;
    final streak = (existing?.streakMaintained ?? false) || incomingStreak;

    final unchanged = existing != null &&
        existing.minutesSpent == minutes &&
        existing.lessonsCompletedCount == lessons &&
        existing.wordsReviewedCount == words &&
        existing.masteryScoreAvg == mastery &&
        existing.streakMaintained == streak;
    if (unchanged) {
      return false;
    }

    await _db.into(_db.dailyProgressTable).insertOnConflictUpdate(
          DailyProgressTableCompanion.insert(
            id: existing?.id ?? 'dp_${userId}_$dateYmd',
            userId: userId,
            dateYmd: dateYmd,
            minutesSpent: Value(minutes),
            lessonsCompletedCount: Value(lessons),
            wordsReviewedCount: Value(words),
            masteryScoreAvg: Value(mastery),
            streakMaintained: Value(streak),
          ),
        );
    return true;
  }

  /// دمج بطاقة تكرار: الصندوق الأبعد كيربح، وإلا التاريخ الأحدث.
  /// إلا كانت الكلمة ما كايناش فالمحتوى المحلي كنعبروها (ما نقدرش نخزّنوها).
  Future<bool> _applyLeitner({
    required Map<dynamic, dynamic> payload,
    required String userId,
  }) async {
    final vocabId = (payload['vocabularyItemId'] ?? '').toString();
    if (vocabId.isEmpty) {
      return false;
    }

    final vocab = await (_db.select(_db.vocabularyItemsTable)
          ..where((t) => t.id.equals(vocabId)))
        .getSingleOrNull();
    if (vocab == null) {
      return false;
    }

    final incomingBox = _int(payload['boxNumber']);
    final incomingInterval = _int(payload['intervalDays']);
    final incomingEase = _numOr(payload['easeFactor'], 2.5);
    final incomingReps = _int(payload['repetitionCount']);
    final incomingFailures = _int(payload['failureCount']);
    final incomingLast =
        DateTime.tryParse((payload['lastReviewedAt'] ?? '').toString()) ??
            DateTime.now();
    final incomingNext =
        DateTime.tryParse((payload['nextReviewAt'] ?? '').toString()) ??
            incomingLast;
    final hobbyId = (payload['hobbyId'] ?? '').toString();
    final context = (payload['currentContextEn'] ?? '').toString();

    final existing = await (_db.select(_db.reviewCardsTable)
          ..where((t) => t.userId.equals(userId) & t.vocabularyItemId.equals(vocabId)))
        .getSingleOrNull();

    if (existing == null) {
      await _db.into(_db.reviewCardsTable).insertOnConflictUpdate(
            ReviewCardsTableCompanion.insert(
              id: 'rc_${userId}_$vocabId',
              userId: userId,
              vocabularyItemId: vocabId,
              hobbyId: hobbyId.isEmpty ? 'general' : hobbyId,
              lastReviewedAt: incomingLast,
              nextReviewAt: incomingNext,
              boxNumber: Value(incomingBox < 1 ? 1 : incomingBox),
              intervalDays: Value(incomingInterval < 1 ? 1 : incomingInterval),
              easeFactor: Value(incomingEase),
              repetitionCount: Value(incomingReps),
              failureCount: Value(incomingFailures),
              currentContextEn: Value(context),
            ),
          );
      return true;
    }

    final incomingWins = incomingBox > existing.boxNumber ||
        (incomingBox == existing.boxNumber &&
            incomingLast.isAfter(existing.lastReviewedAt));
    if (!incomingWins) {
      return false;
    }

    await _db.into(_db.reviewCardsTable).insertOnConflictUpdate(
          ReviewCardsTableCompanion.insert(
            id: existing.id,
            userId: userId,
            vocabularyItemId: vocabId,
            hobbyId: hobbyId.isEmpty ? existing.hobbyId : hobbyId,
            lastReviewedAt: incomingLast,
            nextReviewAt: incomingNext,
            boxNumber: Value(incomingBox < 1 ? 1 : incomingBox),
            intervalDays: Value(incomingInterval < 1 ? 1 : incomingInterval),
            easeFactor: Value(incomingEase),
            repetitionCount: Value(_max(incomingReps, existing.repetitionCount)),
            failureCount: Value(_max(incomingFailures, existing.failureCount)),
            currentContextEn: Value(context.isEmpty ? existing.currentContextEn : context),
          ),
        );
    return true;
  }

  /// حالة الدرس: «متقن» أقوى من «مراجعة» أقوى من «مكتمل» أقوى من «قيد الإنجاز».
  static String _pickLessonStatus(String current, String incoming) {
    const order = ['new', 'in_progress', 'completed', 'review', 'mastered'];
    final a = order.indexOf(current);
    final b = order.indexOf(incoming);
    if (b < 0) return current;
    if (a < 0) return incoming;
    return b > a ? incoming : current;
  }

  static int _max(int a, int b) => a > b ? a : b;

  static DateTime _parseDay(String value) {
    final parts = value.split('-');
    if (parts.length == 3) {
      final year = int.tryParse(parts[0]);
      final month = int.tryParse(parts[1]);
      final day = int.tryParse(parts[2]);
      if (year != null && month != null && day != null) {
        return DateTime(year, month, day);
      }
    }
    final now = DateTime.now();
    return DateTime(now.year, now.month, now.day);
  }

  static double _num(Object? value) {
    final parsed = value is num ? value.toDouble() : double.tryParse('$value');
    if (parsed == null || parsed.isNaN) {
      return 0;
    }
    return parsed.clamp(0.0, 1.0).toDouble();
  }

  static double _numOr(Object? value, double fallback) {
    final parsed = value is num ? value.toDouble() : double.tryParse('$value');
    if (parsed == null || parsed.isNaN) {
      return fallback;
    }
    return parsed;
  }

  static int _int(Object? value) {
    if (value is int) return value;
    if (value is num) return value.toInt();
    return int.tryParse('$value') ?? 0;
  }
}
