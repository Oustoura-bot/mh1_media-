import 'dart:convert';
import 'dart:io';

import 'package:drift/drift.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../datasources/local/drift/app_database.dart';

/// نتيجة تصدير نسخة احتياطية فملف.
class BackupExportResult {
  const BackupExportResult({
    required this.json,
    required this.fileName,
    required this.lessons,
    required this.days,
    required this.reviewCards,
    required this.words,
  });

  final String json;
  final String fileName;
  final int lessons;
  final int days;
  final int reviewCards;
  final int words;
}

/// نتيجة استيراد نسخة احتياطية.
class BackupImportResult {
  const BackupImportResult({
    required this.ok,
    required this.lessonsRestored,
    required this.daysRestored,
    required this.reviewCardsRestored,
    required this.wordsRestored,
    required this.messageAr,
  });

  final bool ok;
  final int lessonsRestored;
  final int daysRestored;
  final int reviewCardsRestored;
  final int wordsRestored;
  final String messageAr;

  static BackupImportResult failure(String messageAr) => BackupImportResult(
        ok: false,
        lessonsRestored: 0,
        daysRestored: 0,
        reviewCardsRestored: 0,
        wordsRestored: 0,
        messageAr: messageAr,
      );
}

/// نسخة احتياطية كاملة للتقدم والحساب المحلي فملف JSON واحد.
///
/// الهدف: إلا تمسح التطبيق ولا بدّل التيليفون، التقدم ما يضيعش. الملف
/// كيتصدّر ويتستورد بلا سيرفر، والتحقق من الصيغة كيتم قبل أي كتابة،
/// والكتابة فقاعدة البيانات كتوقع فتراكنز واحدة (إلا طاح شي، ما كيتبدل والو).
class BackupService {
  BackupService(this._db);

  final AppDatabase _db;

  static const String formatName = 'befahm-backup';
  static const int formatVersion = 2;

  /// المفاتيح المحلية (SharedPreferences) اللي فيها تقدم المتعلم.
  ///
  /// ما كناخدوش مفاتيح الدخول ولا التوكن ولا الكاش ديال السيرفر: النسخة
  /// الاحتياطية ديال التقدم، ماشي ديال الأسرار.
  static const List<String> prefsKeyPrefixes = [
    'ej60_leitner_cards_', // صناديق المراجعة وجدولتها
    'ej60_completed_lessons_',
    'ej60_encountered_words_',
    'ej60_learning_state_',
    'ej60_user_profile_',
    'ej60_user_settings_',
    'ej60_weekly_quiz_attempt_',
    'ej60_tutor_history_',
    'ej60_favorite_words_',
  ];

  static const List<String> prefsExactKeys = [
    'weak_words_v1', // القاموس الشخصي
    'stories_read_v1',
    'ej60_placement_attempts',
    'ej60_placement_status',
    'ej60_last_placement_completed_date',
    'ej60_weekly_goal_days',
  ];

  static const List<String> _neverCopyPrefixes = [
    'ej60_session_',
    'ej60_active_user_id',
    'ej60_supabase_',
    'ej60_sync_',
    'ej60_remote_',
    'ej60_local_profile_',
    'ej60_saved_profiles_list',
    'ej60_local_profiles_list',
    'ej60_auth_',
    'ej60_tutor_api_',
  ];

  // ===================== التصدير =====================

  /// كيصنع نص JSON فيه الحساب المحلي والتقدم كامل.
  Future<String> exportToJson({required String userId}) async {
    final profile = await (_db.select(_db.userProfilesTable)
          ..where((t) => t.id.equals(userId)))
        .getSingleOrNull();
    final lessons = await (_db.select(_db.lessonProgressTable)
          ..where((t) => t.userId.equals(userId)))
        .get();
    final days = await (_db.select(_db.dailyProgressTable)
          ..where((t) => t.userId.equals(userId)))
        .get();
    final mastery = await (_db.select(_db.masteryResultsTable)
          ..where((t) => t.userId.equals(userId)))
        .get();
    final cards = await (_db.select(_db.reviewCardsTable)
          ..where((t) => t.userId.equals(userId)))
        .get();
    final exposure = await (_db.select(_db.vocabularyExposureTable)
          ..where((t) => t.userId.equals(userId)))
        .get();
    final attempts = await (_db.select(_db.quizAttemptsTable)
          ..where((t) => t.userId.equals(userId)))
        .get();
    final attemptIds = attempts.map((a) => a.id).toSet();
    final scores = attemptIds.isEmpty
        ? <SkillScoresTableData>[]
        : await (_db.select(_db.skillScoresTable)
              ..where((t) => t.attemptId.isIn(attemptIds)))
            .get();

    final payload = <String, dynamic>{
      'format': formatName,
      'version': formatVersion,
      'exportedAt': DateTime.now().toUtc().toIso8601String(),
      'userId': userId,
      'profile': profile == null ? null : _profileToJson(profile),
      'lessonProgress': lessons.map(_lessonToJson).toList(),
      'dailyProgress': days.map(_dayToJson).toList(),
      'masteryResults': mastery.map(_masteryToJson).toList(),
      'reviewCards': cards.map(_cardToJson).toList(),
      'vocabularyExposure': exposure.map(_exposureToJson).toList(),
      'quizAttempts': attempts.map(_attemptToJson).toList(),
      'skillScores': scores.map(_scoreToJson).toList(),
      'prefs': await _prefsSnapshot(userId),
    };

    return const JsonEncoder.withIndent('  ').convert(payload);
  }

  /// كيكتب النسخة فملف مؤقت فالتخزين ديال التطبيق، وكيرجع مسارو باش يتشارك.
  Future<BackupExportResult> exportToFile({required String userId}) async {
    final json = await exportToJson(userId: userId);
    final decoded = jsonDecode(json) as Map<String, dynamic>;
    final stamp = DateTime.now()
        .toIso8601String()
        .substring(0, 19)
        .replaceAll(':', '-');
    final fileName = 'befahm-backup-$stamp.json';
    final dir = await getTemporaryDirectory();
    final file = File(p.join(dir.path, fileName));
    await file.writeAsString(json, flush: true);
    return BackupExportResult(
      json: json,
      fileName: fileName,
      lessons: (decoded['lessonProgress'] as List?)?.length ?? 0,
      days: (decoded['dailyProgress'] as List?)?.length ?? 0,
      reviewCards: (decoded['reviewCards'] as List?)?.length ?? 0,
      words: ((decoded['prefs'] as Map?)?['weak_words_v1'] == null)
          ? 0
          : _countDictionary(decoded['prefs'] as Map),
    );
  }

  static int _countDictionary(Map prefs) {
    final raw = prefs['weak_words_v1'];
    if (raw is! String || raw.isEmpty) return 0;
    try {
      final decoded = jsonDecode(raw);
      return decoded is List ? decoded.length : 0;
    } catch (_) {
      return 0;
    }
  }

  // ===================== التحقق =====================

  /// كيتحقق من النص قبل أي كتابة. كيرجع رسالة عربية واضحة إلا كان غلط.
  static String? validate(String raw) {
    if (raw.trim().isEmpty) {
      return 'الملف خاوي.';
    }
    Object? decoded;
    try {
      decoded = jsonDecode(raw);
    } catch (_) {
      return 'الملف ماشي JSON صالح.';
    }
    if (decoded is! Map<String, dynamic>) {
      return 'بنية الملف ماشي صحيحة.';
    }
    if (decoded['format'] != formatName) {
      return 'هاد الملف ماشي نسخة احتياطية ديال BeFahm.';
    }
    final version = decoded['version'];
    if (version is! int || version < 1 || version > formatVersion) {
      return 'النسخة ديال الملف ($version) ماشي مدعومة.';
    }

    final lessons = decoded['lessonProgress'];
    if (lessons is! List) {
      return 'الملف ما فيهش تقدم الدروس.';
    }
    for (final item in lessons) {
      if (item is! Map || _str(item['lessonId']).isEmpty) {
        return 'فيه سطر تقدم بلا معرّف درس.';
      }
    }

    final days = decoded['dailyProgress'];
    if (days != null) {
      if (days is! List) return 'جدول الأيام فالملف ماشي صحيح.';
      for (final item in days) {
        if (item is! Map) return 'فيه سطر يوم ماشي صحيح.';
        final ymd = _str(item['dateYmd']);
        if (ymd.isEmpty || _date(item['dateYmd']) == null) {
          return 'فيه يوم بتاريخ ماشي صحيح ($ymd).';
        }
      }
    }

    for (final section in const [
      'masteryResults',
      'reviewCards',
      'vocabularyExposure',
      'quizAttempts',
      'skillScores',
    ]) {
      final list = decoded[section];
      if (list == null) continue;
      if (list is! List) return 'القسم $section فالملف ماشي صحيح.';
      for (final item in list) {
        if (item is! Map) return 'فيه سطر ماشي صحيح فـ$section.';
      }
    }

    final prefs = decoded['prefs'];
    if (prefs != null) {
      if (prefs is! Map) return 'إعدادات النسخة ماشي صحيحة.';
      for (final entry in prefs.entries) {
        final key = entry.key.toString();
        if (!_allowedPrefKey(key)) {
          return 'الملف فيه إعداد غير متوقع: $key.';
        }
      }
    }
    return null;
  }

  // ===================== الاستيراد =====================

  /// كيستورد النسخة فالحساب المحلي الحالي.
  ///
  /// كل شي كيتكتب فتراكنز واحدة: إلا طاح شي، ما كيتبدل والو. الإعدادات
  /// المحلية كتتكتب من بعد ما تنجح قاعدة البيانات.
  Future<BackupImportResult> importFromJson({
    required String raw,
    required String userId,
  }) async {
    final error = validate(raw);
    if (error != null) {
      return BackupImportResult.failure(error);
    }

    final decoded = jsonDecode(raw) as Map<String, dynamic>;
    final oldUserId = _str(decoded['userId']);
    final lessons = (decoded['lessonProgress'] as List).cast<Map>();
    final days = ((decoded['dailyProgress'] as List?) ?? const []).cast<Map>();
    final mastery = ((decoded['masteryResults'] as List?) ?? const []).cast<Map>();
    final cards = ((decoded['reviewCards'] as List?) ?? const []).cast<Map>();
    final exposure =
        ((decoded['vocabularyExposure'] as List?) ?? const []).cast<Map>();
    final attempts = ((decoded['quizAttempts'] as List?) ?? const []).cast<Map>();
    final scores = ((decoded['skillScores'] as List?) ?? const []).cast<Map>();

    var lessonsRestored = 0;
    var daysRestored = 0;
    var cardsRestored = 0;
    var skippedNoContent = 0;

    try {
      await _db.transaction(() async {
        // المحتوى (الدروس والكلمات) كيجي مع التطبيق، ماشي مع النسخة: إلا كان
        // درس ولا كلمة ما كايناش فهاد الجهاز، كنقصو السطر بلا ما نطيحو الاستيراد.
        final knownLessons =
            (await _db.select(_db.lessonsTable).get()).map((r) => r.id).toSet();
        final knownWords = (await _db.select(_db.vocabularyItemsTable).get())
            .map((r) => r.id)
            .toSet();

        final profile = decoded['profile'];
        if (profile is Map) {
          await _applyProfile(profile, userId);
        }

        for (final item in lessons) {
          final lessonId = _str(item['lessonId']);
          if (lessonId.isEmpty) continue;
          final lastViewed =
              _date(item['lastViewedAt']) ?? DateTime.now();
          final completed = _date(item['completedAt']);
          await _db.into(_db.lessonProgressTable).insertOnConflictUpdate(
                LessonProgressTableCompanion.insert(
                  id: 'lp_${userId}_$lessonId',
                  userId: userId,
                  lessonId: lessonId,
                  dayNumber: _int(item['dayNumber'], fallback: 1),
                  startedAt: _date(item['startedAt']) ?? lastViewed,
                  lastViewedAt: lastViewed,
                  completedAt: Value(completed),
                  status: Value(_str(item['status'], fallback: 'in_progress')),
                  score: Value(_double(item['score'])),
                  masteryScore: Value(_double(item['masteryScore'])),
                  attemptsCount: Value(_int(item['attemptsCount'])),
                  isNew: const Value(false),
                ),
              );
          lessonsRestored++;
        }

        for (final item in days) {
          final dateYmd = _str(item['dateYmd']);
          if (dateYmd.isEmpty) continue;
          await _db.into(_db.dailyProgressTable).insertOnConflictUpdate(
                DailyProgressTableCompanion.insert(
                  id: 'dp_${userId}_$dateYmd',
                  userId: userId,
                  dateYmd: dateYmd,
                  minutesSpent: Value(_int(item['minutesSpent'])),
                  lessonsCompletedCount: Value(_int(item['lessonsCompletedCount'])),
                  wordsReviewedCount: Value(_int(item['wordsReviewedCount'])),
                  masteryScoreAvg: Value(_double(item['masteryScoreAvg'])),
                  streakMaintained: Value(item['streakMaintained'] == true),
                ),
              );
          daysRestored++;
        }

        for (final item in mastery) {
          final lessonId = _str(item['lessonId']);
          final wordId = _str(item['vocabularyItemId']);
          if (lessonId.isEmpty || wordId.isEmpty) continue;
          if (!knownLessons.contains(lessonId) || !knownWords.contains(wordId)) {
            skippedNoContent++;
            continue;
          }
          await _db.into(_db.masteryResultsTable).insertOnConflictUpdate(
                MasteryResultsTableCompanion.insert(
                  id: _remapId(item['id'], oldUserId, userId, 'mr'),
                  userId: userId,
                  lessonId: lessonId,
                  vocabularyItemId: wordId,
                  lastTestedAt: _date(item['lastTestedAt']) ?? DateTime.now(),
                  status: Value(_str(item['status'], fallback: 'not_started')),
                  successfulDaysCount: Value(_int(item['successfulDaysCount'])),
                  distinctContextsCount:
                      Value(_int(item['distinctContextsCount'])),
                  attemptsCount: Value(_int(item['attemptsCount'])),
                ),
              );
        }

        for (final item in cards) {
          final wordId = _str(item['vocabularyItemId']);
          if (wordId.isEmpty) continue;
          if (!knownWords.contains(wordId)) {
            skippedNoContent++;
            continue;
          }
          await _db.into(_db.reviewCardsTable).insertOnConflictUpdate(
                ReviewCardsTableCompanion.insert(
                  id: _remapId(item['id'], oldUserId, userId, 'rc'),
                  userId: userId,
                  vocabularyItemId: wordId,
                  hobbyId: _str(item['hobbyId'], fallback: 'general'),
                  lastReviewedAt: _date(item['lastReviewedAt']) ?? DateTime.now(),
                  nextReviewAt: _date(item['nextReviewAt']) ?? DateTime.now(),
                  boxNumber: Value(_int(item['boxNumber'], fallback: 1)),
                  intervalDays: Value(_int(item['intervalDays'], fallback: 1)),
                  easeFactor: Value(_double(item['easeFactor'], fallback: 2.5)),
                  repetitionCount: Value(_int(item['repetitionCount'])),
                  failureCount: Value(_int(item['failureCount'])),
                  currentContextEn: Value(_str(item['currentContextEn'])),
                ),
              );
          cardsRestored++;
        }

        for (final item in exposure) {
          final wordId = _str(item['vocabularyItemId']);
          if (wordId.isEmpty) continue;
          await _db.into(_db.vocabularyExposureTable).insertOnConflictUpdate(
                VocabularyExposureTableCompanion.insert(
                  id: _remapId(item['id'], oldUserId, userId, 've'),
                  userId: userId,
                  vocabularyItemId: wordId,
                  firstSeenAt: _date(item['firstSeenAt']) ?? DateTime.now(),
                  lastSeenAt: _date(item['lastSeenAt']) ?? DateTime.now(),
                  exposureCount: Value(_int(item['exposureCount'], fallback: 1)),
                  firstLessonId: Value(_str(item['firstLessonId'])),
                  lastLessonId: Value(_str(item['lastLessonId'])),
                  timesCorrect: Value(_int(item['timesCorrect'])),
                  timesIncorrect: Value(_int(item['timesIncorrect'])),
                  status: Value(_str(item['status'], fallback: 'new')),
                ),
              );
        }

        for (final item in attempts) {
          final quizType = _str(item['quizType']);
          if (quizType.isEmpty) continue;
          await _db.into(_db.quizAttemptsTable).insertOnConflictUpdate(
                QuizAttemptsTableCompanion.insert(
                  id: _remapId(item['id'], oldUserId, userId, 'qa'),
                  userId: userId,
                  quizType: quizType,
                  startTime: _date(item['startTime']) ?? DateTime.now(),
                  endTime: _date(item['endTime']) ?? DateTime.now(),
                  totalScorePercentage: _double(item['totalScorePercentage']),
                  isPassed: Value(item['isPassed'] == true),
                ),
              );
        }

        for (final item in scores) {
          final attemptId = _remapId(item['attemptId'], oldUserId, userId, 'qa');
          final skillType = _str(item['skillType']);
          if (skillType.isEmpty) continue;
          await _db.into(_db.skillScoresTable).insertOnConflictUpdate(
                SkillScoresTableCompanion.insert(
                  id: _remapId(item['id'], oldUserId, userId, 'ss'),
                  attemptId: attemptId,
                  skillType: skillType,
                  scorePercentage: _double(item['scorePercentage']),
                  cefrEstimate: Value(
                    _str(item['cefrEstimate']).isEmpty
                        ? null
                        : _str(item['cefrEstimate']),
                  ),
                  isMeasured: Value(item['isMeasured'] != false),
                  notesAr: Value(_str(item['notesAr'])),
                ),
              );
        }
      });
    } catch (error) {
      return BackupImportResult.failure(
        'ما تبدّل حتى شي: وقع خطأ وأنا كنكتب فالملف. عاود جرّب بالملف نفسه.',
      );
    }

    final wordsRestored = await _applyPrefs(
      decoded['prefs'],
      oldUserId: oldUserId,
      userId: userId,
    );

    return BackupImportResult(
      ok: true,
      lessonsRestored: lessonsRestored,
      daysRestored: daysRestored,
      reviewCardsRestored: cardsRestored,
      wordsRestored: wordsRestored,
      messageAr: 'ترجع التقدم: $lessonsRestored درس، $daysRestored يوم، '
          '$cardsRestored بطاقة مراجعة، $wordsRestored كلمة فالقاموس.'
          '${skippedNoContent > 0 ? ' وقفت $skippedNoContent سطر بلا المحتوى اللي كاين فهاد الجهاز.' : ''}',
    );
  }

  Future<void> _applyProfile(Map profile, String userId) async {
    final existing = await (_db.select(_db.userProfilesTable)
          ..where((t) => t.id.equals(userId)))
        .getSingleOrNull();
    await _db.into(_db.userProfilesTable).insertOnConflictUpdate(
          UserProfilesTableCompanion.insert(
            id: userId,
            createdAt: existing?.createdAt ?? DateTime.now(),
            lastActiveAt: DateTime.now(),
            displayName: Value(
              _str(profile['displayName'],
                  fallback: existing?.displayName ?? 'المتعلم'),
            ),
            currentCefr: Value(
              _str(profile['currentCefr'],
                  fallback: existing?.currentCefr ?? 'preA1'),
            ),
            targetCefr: Value(
              _str(profile['targetCefr'], fallback: existing?.targetCefr ?? 'b1'),
            ),
            dailyMinutes: Value(_int(profile['dailyMinutes'], fallback: 15)),
            totalDays: Value(_int(profile['totalDays'], fallback: 60)),
            streakDays: Value(_int(profile['streakDays'])),
            xpPoints: Value(_int(profile['xpPoints'])),
            isOfflineOnlyAccepted: Value(
              profile['isOfflineOnlyAccepted'] != false,
            ),
          ),
        );
  }

  // ===================== الإعدادات المحلية =====================

  Future<Map<String, dynamic>> _prefsSnapshot(String userId) async {
    final prefs = await SharedPreferences.getInstance();
    final out = <String, dynamic>{};
    for (final key in prefs.getKeys()) {
      if (!_allowedPrefKey(key)) continue;
      if (key.endsWith('_$userId') || !key.startsWith('ej60_')) {
        final value = prefs.get(key);
        if (value is String || value is bool || value is int || value is double) {
          out[key] = value;
        } else if (value is List) {
          out[key] = value.map((e) => e.toString()).toList();
        }
      }
    }
    return out;
  }

  /// كيرجع عدد كلمات القاموس اللي ترجعو.
  Future<int> _applyPrefs(
    Object? rawPrefs, {
    required String oldUserId,
    required String userId,
  }) async {
    if (rawPrefs is! Map) return 0;
    final prefs = await SharedPreferences.getInstance();
    var words = 0;
    try {
      for (final entry in rawPrefs.entries) {
        final originalKey = entry.key.toString();
        if (!_allowedPrefKey(originalKey)) continue;
        var key = originalKey;
        if (oldUserId.isNotEmpty && key.endsWith('_$oldUserId')) {
          key = '${key.substring(0, key.length - oldUserId.length)}$userId';
        }
        var value = entry.value;
        if (oldUserId.isNotEmpty && oldUserId != userId) {
          if (value is String) {
            value = value.replaceAll(oldUserId, userId);
          } else if (value is List) {
            value = value
                .map((e) => e is String ? e.replaceAll(oldUserId, userId) : e)
                .toList();
          }
        }
        if (value is String) {
          await prefs.setString(key, value);
        } else if (value is bool) {
          await prefs.setBool(key, value);
        } else if (value is int) {
          await prefs.setInt(key, value);
        } else if (value is double) {
          await prefs.setDouble(key, value);
        } else if (value is List) {
          await prefs.setStringList(key, value.map((e) => e.toString()).toList());
        }
        if (key == 'weak_words_v1' && value is String) {
          words = _countDictionary({'weak_words_v1': value});
        }
      }
    } catch (_) {
      // الإعدادات ماشي حرجة بحال التقدم: إلا طاحت، التقدم باقي ترجع.
    }
    return words;
  }

  static bool _allowedPrefKey(String key) {
    for (final prefix in _neverCopyPrefixes) {
      if (key == prefix || key.startsWith(prefix)) return false;
    }
    if (prefsExactKeys.contains(key)) return true;
    for (final prefix in prefsKeyPrefixes) {
      if (key.startsWith(prefix)) return true;
    }
    return false;
  }

  // ===================== أدوات =====================

  static String _remapId(Object? id, String oldUserId, String userId, String prefix) {
    final raw = _str(id);
    if (raw.isEmpty) return '${prefix}_${userId}_${DateTime.now().microsecondsSinceEpoch}';
    if (oldUserId.isNotEmpty && oldUserId != userId) {
      return raw.replaceAll(oldUserId, userId);
    }
    return raw;
  }

  static Map<String, dynamic> _profileToJson(UserProfilesTableData row) => {
        'displayName': row.displayName,
        'currentCefr': row.currentCefr,
        'targetCefr': row.targetCefr,
        'dailyMinutes': row.dailyMinutes,
        'totalDays': row.totalDays,
        'streakDays': row.streakDays,
        'xpPoints': row.xpPoints,
        'isOfflineOnlyAccepted': row.isOfflineOnlyAccepted,
      };

  static Map<String, dynamic> _lessonToJson(LessonProgressTableData row) => {
        'id': row.id,
        'lessonId': row.lessonId,
        'dayNumber': row.dayNumber,
        'status': row.status,
        'score': row.score,
        'masteryScore': row.masteryScore,
        'attemptsCount': row.attemptsCount,
        'startedAt': row.startedAt.toUtc().toIso8601String(),
        'completedAt': row.completedAt?.toUtc().toIso8601String(),
        'lastViewedAt': row.lastViewedAt.toUtc().toIso8601String(),
      };

  static Map<String, dynamic> _dayToJson(DailyProgressTableData row) => {
        'dateYmd': row.dateYmd,
        'minutesSpent': row.minutesSpent,
        'lessonsCompletedCount': row.lessonsCompletedCount,
        'wordsReviewedCount': row.wordsReviewedCount,
        'masteryScoreAvg': row.masteryScoreAvg,
        'streakMaintained': row.streakMaintained,
      };

  static Map<String, dynamic> _masteryToJson(MasteryResultsTableData row) => {
        'id': row.id,
        'lessonId': row.lessonId,
        'vocabularyItemId': row.vocabularyItemId,
        'status': row.status,
        'successfulDaysCount': row.successfulDaysCount,
        'distinctContextsCount': row.distinctContextsCount,
        'attemptsCount': row.attemptsCount,
        'lastTestedAt': row.lastTestedAt.toUtc().toIso8601String(),
      };

  static Map<String, dynamic> _cardToJson(ReviewCardsTableData row) => {
        'id': row.id,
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
      };

  static Map<String, dynamic> _exposureToJson(VocabularyExposureTableData row) => {
        'id': row.id,
        'vocabularyItemId': row.vocabularyItemId,
        'firstSeenAt': row.firstSeenAt.toUtc().toIso8601String(),
        'lastSeenAt': row.lastSeenAt.toUtc().toIso8601String(),
        'exposureCount': row.exposureCount,
        'firstLessonId': row.firstLessonId,
        'lastLessonId': row.lastLessonId,
        'timesCorrect': row.timesCorrect,
        'timesIncorrect': row.timesIncorrect,
        'status': row.status,
      };

  static Map<String, dynamic> _attemptToJson(QuizAttemptsTableData row) => {
        'id': row.id,
        'quizType': row.quizType,
        'startTime': row.startTime.toUtc().toIso8601String(),
        'endTime': row.endTime.toUtc().toIso8601String(),
        'totalScorePercentage': row.totalScorePercentage,
        'isPassed': row.isPassed,
      };

  static Map<String, dynamic> _scoreToJson(SkillScoresTableData row) => {
        'id': row.id,
        'attemptId': row.attemptId,
        'skillType': row.skillType,
        'scorePercentage': row.scorePercentage,
        'cefrEstimate': row.cefrEstimate,
        'isMeasured': row.isMeasured,
        'notesAr': row.notesAr,
      };

  static String _str(Object? value, {String fallback = ''}) {
    if (value == null) return fallback;
    final text = value.toString().trim();
    return text.isEmpty ? fallback : text;
  }

  static int _int(Object? value, {int fallback = 0}) {
    if (value is int) return value;
    if (value is num) return value.toInt();
    return int.tryParse('$value') ?? fallback;
  }

  static double _double(Object? value, {double fallback = 0}) {
    final parsed = value is num ? value.toDouble() : double.tryParse('$value');
    if (parsed == null || parsed.isNaN) return fallback;
    return parsed;
  }

  static DateTime? _date(Object? value) {
    if (value is DateTime) return value;
    final text = _str(value);
    if (text.isEmpty) return null;
    return DateTime.tryParse(text);
  }
}
