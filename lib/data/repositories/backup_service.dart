import 'dart:convert';

import 'package:drift/drift.dart';

import '../datasources/local/drift/app_database.dart';

/// نتيجة استيراد نسخة احتياطية.
class BackupImportResult {
  const BackupImportResult({
    required this.ok,
    required this.lessonsRestored,
    required this.daysRestored,
    required this.messageAr,
  });

  final bool ok;
  final int lessonsRestored;
  final int daysRestored;
  final String messageAr;
}

/// نسخة احتياطية كاملة للتقدم والحساب المحلي فملف JSON.
///
/// الهدف: إلا تمسح التطبيق ولا تبدل التيليفون، التقدم ما يضيعش. الملف
/// كيتصدّر ويتستورد بلا سيرفر، والتحقق من الصيغة كيتم قبل أي كتابة.
class BackupService {
  BackupService(this._db);

  final AppDatabase _db;

  static const String formatName = 'befahm-backup';
  static const int formatVersion = 1;

  /// كيصنع نص JSON فيه الحساب المحلي والتقدم.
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

    final payload = <String, dynamic>{
      'format': formatName,
      'version': formatVersion,
      'exportedAt': DateTime.now().toUtc().toIso8601String(),
      'profile': profile == null
          ? null
          : {
              'displayName': profile.displayName,
              'currentCefr': profile.currentCefr,
              'targetCefr': profile.targetCefr,
              'dailyMinutes': profile.dailyMinutes,
              'totalDays': profile.totalDays,
              'streakDays': profile.streakDays,
              'xpPoints': profile.xpPoints,
            },
      'lessonProgress': lessons
          .map(
            (row) => {
              'lessonId': row.lessonId,
              'dayNumber': row.dayNumber,
              'status': row.status,
              'score': row.score,
              'masteryScore': row.masteryScore,
              'attemptsCount': row.attemptsCount,
              'lastViewedAt': row.lastViewedAt.toUtc().toIso8601String(),
            },
          )
          .toList(),
      'dailyProgress': days
          .map(
            (row) => {
              'dateYmd': row.dateYmd,
              'minutesSpent': row.minutesSpent,
              'lessonsCompletedCount': row.lessonsCompletedCount,
              'wordsReviewedCount': row.wordsReviewedCount,
              'masteryScoreAvg': row.masteryScoreAvg,
            },
          )
          .toList(),
    };

    return const JsonEncoder.withIndent('  ').convert(payload);
  }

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
    if (version is! int || version > formatVersion) {
      return 'النسخة ديال الملف ($version) ماشي مدعومة.';
    }
    final lessons = decoded['lessonProgress'];
    if (lessons is! List) {
      return 'الملف ما فيهش تقدم الدروس.';
    }
    for (final item in lessons) {
      if (item is! Map || (item['lessonId'] ?? '').toString().isEmpty) {
        return 'فيه سطر تقدم بلا معرّف درس.';
      }
    }
    return null;
  }

  /// كيستورد نسخة فحساب محلي. كيرجع عدد الصفوف اللي تصلحو.
  Future<BackupImportResult> importFromJson({
    required String raw,
    required String userId,
  }) async {
    final error = validate(raw);
    if (error != null) {
      return BackupImportResult(
        ok: false,
        lessonsRestored: 0,
        daysRestored: 0,
        messageAr: error,
      );
    }

    final decoded = jsonDecode(raw) as Map<String, dynamic>;
    final lessons = (decoded['lessonProgress'] as List).cast<Map>();
    final days = (decoded['dailyProgress'] as List?) ?? const [];

    var lessonCount = 0;
    for (final item in lessons) {
      final lessonId = (item['lessonId'] ?? '').toString();
      if (lessonId.isEmpty) {
        continue;
      }
      final lastViewedAt =
          DateTime.tryParse((item['lastViewedAt'] ?? '').toString()) ??
              DateTime.now();
      await _db.into(_db.lessonProgressTable).insertOnConflictUpdate(
            LessonProgressTableCompanion.insert(
              id: 'lp_${userId}_$lessonId',
              userId: userId,
              lessonId: lessonId,
              dayNumber: _int(item['dayNumber'], fallback: 1),
              startedAt: lastViewedAt,
              lastViewedAt: lastViewedAt,
              status: Value((item['status'] ?? 'in_progress').toString()),
              score: Value(_double(item['score'])),
              masteryScore: Value(_double(item['masteryScore'])),
              attemptsCount: Value(_int(item['attemptsCount'])),
              isNew: const Value(false),
            ),
          );
      lessonCount++;
    }

    var dayCount = 0;
    for (final item in days) {
      if (item is! Map) {
        continue;
      }
      final dateYmd = (item['dateYmd'] ?? '').toString();
      if (dateYmd.isEmpty) {
        continue;
      }
      await _db.into(_db.dailyProgressTable).insertOnConflictUpdate(
            DailyProgressTableCompanion.insert(
              id: 'dp_${userId}_$dateYmd',
              userId: userId,
              dateYmd: dateYmd,
              minutesSpent: Value(_int(item['minutesSpent'])),
              lessonsCompletedCount: Value(_int(item['lessonsCompletedCount'])),
              wordsReviewedCount: Value(_int(item['wordsReviewedCount'])),
              masteryScoreAvg: Value(_double(item['masteryScoreAvg'])),
            ),
          );
      dayCount++;
    }

    return BackupImportResult(
      ok: true,
      lessonsRestored: lessonCount,
      daysRestored: dayCount,
      messageAr: 'ترجع التقدم: $lessonCount درس و$dayCount يوم.',
    );
  }

  static int _int(Object? value, {int fallback = 0}) {
    if (value is int) return value;
    if (value is num) return value.toInt();
    return int.tryParse('$value') ?? fallback;
  }

  static double _double(Object? value) {
    final parsed = value is num ? value.toDouble() : double.tryParse('$value');
    if (parsed == null || parsed.isNaN) return 0;
    return parsed.clamp(0.0, 1.0).toDouble();
  }
}
