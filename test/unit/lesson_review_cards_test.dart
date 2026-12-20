import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:befahm/core/services/review_schedule_service.dart';
import 'package:befahm/data/datasources/local/content/comprehensive_curriculum_data.dart';
import 'package:befahm/domain/models/progress_models.dart';

List<ReviewCard> _storedCards(String userId) {
  final raw = _prefs.getString('${ReviewScheduleService.storagePrefix}$userId');
  if (raw == null || raw.isEmpty) return const <ReviewCard>[];
  return (jsonDecode(raw) as List<dynamic>)
      .map((item) => ReviewCard.fromMap(Map<String, dynamic>.from(item as Map)))
      .toList();
}

late SharedPreferences _prefs;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    _prefs = await SharedPreferences.getInstance();
  });

  final lesson = ComprehensiveCurriculumData.getLessonById('lsn_tr_01')!;
  final coreWordIds = lesson.vocabulary
      .take(lesson.coreWordCount)
      .map((w) => w['id']!)
      .toList();

  test('كلمات الدرس كدخل لجدول المراجعة فالصندوق 1 ومستحقة اليوم', () async {
    final service = ReviewScheduleService();
    final added = await service.addLessonWords(
      lessonId: lesson.id,
      userId: 'u_review',
      now: DateTime(2026, 12, 20, 10),
    );

    expect(added, coreWordIds.length);

    final cards = _storedCards('u_review');
    expect(cards.length, coreWordIds.length);
    for (final id in coreWordIds) {
      final card = cards.firstWhere((c) => c.vocabularyItemId == id);
      expect(card.boxNumber, 1);
      expect(card.repetitionCount, 0);
      expect(
        card.nextReviewAt.isAfter(DateTime(2026, 12, 20, 23, 59)),
        isFalse,
        reason: 'كلمات درس داره اليوم خاصها تكون مستحقة اليوم',
      );
    }
  });

  test('الكلمة اللي ديجا فالجدول كتبقى بتقدمها (ما كتترجعش للصندوق 1)', () async {
    final existing = ReviewCard(
      id: 'rc_${coreWordIds.first}',
      userId: 'u_review',
      vocabularyItemId: coreWordIds.first,
      hobbyId: 'travel',
      boxNumber: 4,
      intervalDays: 14,
      easeFactor: 2.7,
      repetitionCount: 3,
      failureCount: 0,
      lastReviewedAt: DateTime(2026, 12, 1),
      nextReviewAt: DateTime(2026, 12, 28),
      currentContextEn: 'pronunciation',
      masteryStateCode: 'written_mastery',
    );
    await _prefs.setString(
      '${ReviewScheduleService.storagePrefix}u_review',
      jsonEncode([existing.toMap()]),
    );

    final added = await ReviewScheduleService().addLessonWords(
      lessonId: lesson.id,
      userId: 'u_review',
      now: DateTime(2026, 12, 20, 10),
    );

    expect(added, coreWordIds.length - 1);

    final kept = _storedCards('u_review')
        .firstWhere((c) => c.vocabularyItemId == coreWordIds.first);
    expect(kept.boxNumber, 4);
    expect(kept.intervalDays, 14);
    expect(kept.nextReviewAt, DateTime(2026, 12, 28));
  });

  test('إعادة تسجيل نفس الدرس ما كتزيدش بطاقات مكررة', () async {
    final service = ReviewScheduleService();
    final first = await service.addLessonWords(lessonId: lesson.id, userId: 'u_twice');
    final second = await service.addLessonWords(lessonId: lesson.id, userId: 'u_twice');

    expect(first, greaterThan(0));
    expect(second, 0);
    expect(_storedCards('u_twice').length, first);
  });

  test('درس ما كاينش فالتطبيق ما كيزيدش حتى بطاقة', () async {
    final added = await ReviewScheduleService()
        .addLessonWords(lessonId: 'lsn_not_real', userId: 'u_missing');
    expect(added, 0);
    expect(_storedCards('u_missing'), isEmpty);
  });
}
