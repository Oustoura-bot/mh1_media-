import 'package:drift/drift.dart';

import '../datasources/local/drift/app_database.dart';

/// كيسجل أول مرة كيشوف فيها المتعلم كلمة (ولا كيعاود يشوفها)، فجدول
/// `vocabulary_exposure` اللي كان خاوي.
///
/// بهاد السجل نقدر نقولو بصدق: «هاد الأسبوع تعلمت X كلمة جديدة»، بلا ما
/// نخترعو أرقام.
class WordExposureRepository {
  WordExposureRepository(this._db);

  final AppDatabase _db;

  /// كيسجل مشاهدة ديال كلمة. `firstSeenAt` كيبقى أول مرة، و`lastSeenAt`
  /// كيتحدث، والعدادات كتزيد.
  Future<void> recordSeen({
    required String userId,
    required String vocabularyItemId,
    String lessonId = '',
    bool? correct,
    DateTime? at,
  }) async {
    final wordId = vocabularyItemId.trim();
    if (userId.trim().isEmpty || wordId.isEmpty) return;
    final now = at ?? DateTime.now();

    final existing = await (_db.select(_db.vocabularyExposureTable)
          ..where((t) =>
              t.userId.equals(userId) & t.vocabularyItemId.equals(wordId)))
        .getSingleOrNull();

    if (existing == null) {
      await _db.into(_db.vocabularyExposureTable).insert(
            VocabularyExposureTableCompanion.insert(
              id: 've_${userId}_$wordId',
              userId: userId,
              vocabularyItemId: wordId,
              firstSeenAt: now,
              lastSeenAt: now,
              firstLessonId: Value(lessonId),
              lastLessonId: Value(lessonId),
              timesCorrect: Value(correct == true ? 1 : 0),
              timesIncorrect: Value(correct == false ? 1 : 0),
              status: const Value('learning'),
            ),
            mode: InsertMode.insertOrIgnore,
          );
      return;
    }

    await _db.into(_db.vocabularyExposureTable).insertOnConflictUpdate(
          VocabularyExposureTableCompanion.insert(
            id: existing.id,
            userId: userId,
            vocabularyItemId: wordId,
            firstSeenAt: existing.firstSeenAt,
            lastSeenAt: now,
            exposureCount: Value(existing.exposureCount + 1),
            firstLessonId: Value(existing.firstLessonId),
            lastLessonId: Value(
              lessonId.isEmpty ? existing.lastLessonId : lessonId,
            ),
            timesCorrect:
                Value(existing.timesCorrect + (correct == true ? 1 : 0)),
            timesIncorrect:
                Value(existing.timesIncorrect + (correct == false ? 1 : 0)),
            status: Value(existing.status == 'new' ? 'learning' : existing.status),
          ),
        );
  }

  /// شحال من كلمة جديدة (أول مرة) بين تاريخين.
  Future<int> newWordsBetween({
    required String userId,
    required DateTime from,
    required DateTime to,
  }) async {
    final rows = await (_db.select(_db.vocabularyExposureTable)
          ..where((t) => t.userId.equals(userId)))
        .get();
    return rows
        .where((row) =>
            !row.firstSeenAt.isBefore(from) && row.firstSeenAt.isBefore(to))
        .length;
  }
}
