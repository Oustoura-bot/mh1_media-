import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../lib/core/enums/cefr_level.dart';
import '../../lib/core/services/connectivity_service.dart';
import '../../lib/core/services/content_selection_service.dart';
import '../../lib/data/datasources/local/content/comprehensive_curriculum_data.dart';
import '../../lib/data/repositories/content_repository.dart';
import '../../lib/data/repositories/remote_content_repository.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('Strict Remote Lesson Validation & Offline Caching Tests', () {
    test('Rejects remote lessons with missing Arabic meaning, duplicate words, excessive CEFR, high similarity, or unsafe payloads',
        () {
      final existingLessonIds = {'lsn_tr_01', 'rem_existing'};
      final encounteredWords = {'w_tr_01'};
      final existingWordsLower = {'passport', 'boarding pass'};

      // 1. ترجمة عربية مفقودة
      final missingArabic = RemoteLessonModel(
        id: 'rem_bad_ar',
        topicKey: 'travel',
        cefrLevel: 'A2',
        titleAr: 'عنوان',
        titleEn: 'Custom Transit',
        summaryAr: 'ملخص',
        vocabulary: [
          {'id': 'v1', 'en': 'valise', 'ar': '', 'example': 'Carry your valise.'},
          {'id': 'v2', 'en': 'concourse', 'ar': 'بهو', 'example': 'Meet at concourse B.'},
          {'id': 'v3', 'en': 'shuttle', 'ar': 'حافلة مكوكية', 'example': 'Take the shuttle.'},
        ],
        phrases: const [],
        dialogue: const [],
        exercises: const [],
        createdAt: DateTime.now(),
      );
      expect(
        RemoteContentRepository.validateRemoteLesson(
          lesson: missingArabic,
          userLevel: CefrLevel.a2,
          existingLessonIds: existingLessonIds,
          encounteredWordIds: encounteredWords,
          existingWordsLower: existingWordsLower,
        ).isValid,
        isFalse,
      );

      // 2. كلمات مكررة مع المنهج المحلي
      final duplicateWord = RemoteLessonModel(
        id: 'rem_dup_word',
        topicKey: 'travel',
        cefrLevel: 'A2',
        titleAr: 'عنوان',
        titleEn: 'New Travel Vocab',
        summaryAr: 'ملخص',
        vocabulary: [
          {'id': 'v10', 'en': 'Passport', 'ar': 'جواز سفر', 'example': 'Show your passport.'},
          {'id': 'v11', 'en': 'valet', 'ar': 'خدمة صف السيارات', 'example': 'Use valet parking.'},
          {'id': 'v12', 'en': 'berth', 'ar': 'سرير مقصورة', 'example': 'Book a sleeper berth.'},
        ],
        phrases: const [],
        dialogue: const [],
        exercises: const [],
        createdAt: DateTime.now(),
      );
      expect(
        RemoteContentRepository.validateRemoteLesson(
          lesson: duplicateWord,
          userLevel: CefrLevel.a2,
          existingLessonIds: existingLessonIds,
          encounteredWordIds: encounteredWords,
          existingWordsLower: existingWordsLower,
        ).isValid,
        isFalse,
      );

      // 3. مستوى أعلى بكثير من مستوى المتعلم
      final tooHard = RemoteLessonModel(
        id: 'rem_hard',
        topicKey: 'tech',
        cefrLevel: 'C1',
        titleAr: 'معمارية متقدمة',
        titleEn: 'System Design',
        summaryAr: 'ملخص',
        vocabulary: [
          {'id': 'vh1', 'en': 'sharding', 'ar': 'تجزئة قاعدة البيانات', 'example': 'Sharding scales writes.'},
          {'id': 'vh2', 'en': 'quorum', 'ar': 'نصاب التوافق', 'example': 'Reach quorum safely.'},
          {'id': 'vh3', 'en': 'gossip', 'ar': 'بروتوكول النشر', 'example': 'Nodes exchange state.'},
        ],
        phrases: const [],
        dialogue: const [],
        exercises: const [],
        createdAt: DateTime.now(),
      );
      expect(
        RemoteContentRepository.validateRemoteLesson(
          lesson: tooHard,
          userLevel: CefrLevel.a1,
          existingLessonIds: existingLessonIds,
          encounteredWordIds: encounteredWords,
          existingWordsLower: existingWordsLower,
        ).isValid,
        isFalse,
      );

      // 4. محتوى غير آمن أو ترويجي غير تعليمي
      final unsafe = RemoteLessonModel(
        id: 'rem_unsafe',
        topicKey: 'daily_life',
        cefrLevel: 'A2',
        titleAr: 'اختبار',
        titleEn: 'Special Offer <script>alert(1)</script>',
        summaryAr: 'ملخص',
        vocabulary: [
          {'id': 'vu1', 'en': 'lantern', 'ar': 'فانوس', 'example': 'Light the lantern.'},
          {'id': 'vu2', 'en': 'meadow', 'ar': 'مرج عشبي', 'example': 'Walk across the meadow.'},
          {'id': 'vu3', 'en': 'breeze', 'ar': 'نسيم لطيف', 'example': 'Feel the evening breeze.'},
        ],
        phrases: const [],
        dialogue: const [],
        exercises: const [],
        createdAt: DateTime.now(),
      );
      expect(
        RemoteContentRepository.validateRemoteLesson(
          lesson: unsafe,
          userLevel: CefrLevel.a2,
          existingLessonIds: existingLessonIds,
          encounteredWordIds: encounteredWords,
          existingWordsLower: existingWordsLower,
        ).isValid,
        isFalse,
      );
    });

    test('Caches valid remote lesson offline and integrates cleanly into ContentRepository without duplicating',
        () async {
      final remoteRepo = RemoteContentRepository(
        connectivityService: ConnectivityService.withProbe(
          ({required timeout}) async => true,
        ),
        contentUrl: 'https://example.com/api/lessons',
        httpGet: (uri, timeout) async {
          return (
            statusCode: 200,
            body: jsonEncode({
              'lessons': [
                {
                  'id': 'rem_lsn_tr_99',
                  'topicKey': 'travel',
                  'cefrLevel': 'B1',
                  'titleAr': 'السفر بالقطار فائق السرعة',
                  'titleEn': 'High-Speed Rail Etiquette',
                  'summaryAr': 'مفردات حجز القطارات الأوروبية السريعة.',
                  'vocabulary': [
                    {
                      'id': 'w_rem_rail_1',
                      'en': 'couchette',
                      'ar': 'مقصورة نوم بالقطار',
                      'example': 'We reserved a quiet couchette.'
                    },
                    {
                      'id': 'w_rem_rail_2',
                      'en': 'turnstile',
                      'ar': 'بوابة إلكترونية دوارة',
                      'example': 'Scan your QR ticket at the turnstile.'
                    },
                    {
                      'id': 'w_rem_rail_3',
                      'en': 'derailment',
                      'ar': 'خروج القطار عن المسار',
                      'example': 'Regular inspection prevents derailment.'
                    },
                  ],
                  'phrases': [
                    {
                      'en': 'Is the quiet carriage at the front of the train?',
                      'ar': 'هل عربة الهدوء في مقدمة القطار؟'
                    }
                  ],
                  'dialogue': [],
                  'exercises': [],
                },
              ],
            }),
          );
        },
      );

      final result1 = await remoteRepo.fetchAndCacheLessons(userLevel: CefrLevel.a2);
      expect(result1.success, isTrue);
      expect(result1.newlyCachedLessonsCount, 1);

      // جلب مرة ثانية للدرس نفسه يُرفض تلقائياً لمنع التكرار
      final result2 = await remoteRepo.fetchAndCacheLessons(userLevel: CefrLevel.a2);
      expect(result2.newlyCachedLessonsCount, 0);

      // الدروس الأساسية ثابتة لا تُمس ويُتاح الدرس الجديد لاحقاً دون اتصال
      final cachedLessons = await remoteRepo.getCachedRemoteLessons();
      expect(cachedLessons.length, 1);
      expect(ComprehensiveCurriculumData.getLessonById('lsn_tr_01')?.id, 'lsn_tr_01');
    });
  });

  group('Adaptive Content Selection & Separation Tests', () {
    test('Separates New Content, Review Content, Weak Words, and excludes Mastered Words from New Content',
        () {
      final firstLesson = ComprehensiveCurriculumData.getLessonsByTopic('travel').first;
      final masteredId = firstLesson.vocabulary[0]['id']!;
      final encounteredReviewId = firstLesson.vocabulary[1]['id']!;
      final weakId = firstLesson.vocabulary[2]['id']!;

      final bundle = ContentSelectionService.buildDailyBundle(
        dayNumber: 1,
        primaryHobbyKey: 'travel',
        userLevel: CefrLevel.a1,
        encounteredWordIds: {masteredId, encounteredReviewId, weakId},
        weakWordIds: {weakId},
        masteredWordIds: {masteredId},
      );

      final newIds = bundle.newVocabulary.map((w) => w['id']).toSet();
      final reviewIds = bundle.reviewVocabulary.map((w) => w['id']).toSet();
      final weakIds = bundle.weakWordsToPractice.map((w) => w['id']).toSet();

      expect(newIds.contains(masteredId), isFalse);
      expect(newIds.contains(encounteredReviewId), isFalse);
      expect(reviewIds.contains(encounteredReviewId), isTrue);
      expect(weakIds.contains(weakId), isTrue);
      expect(bundle.masteredWordsCount, 1);
    });

    test('Adapts CEFR difficulty up on strong mastery and down on repeated mistakes, including C1 lessons',
        () {
      final lowered = ContentSelectionService.adaptDifficultyLevel(
        baseLevel: CefrLevel.b1,
        dayNumber: 10,
        recentMistakesCount: 5,
      );
      expect(lowered.level, CefrLevel.a2);

      final raisedToC1 = ContentSelectionService.adaptDifficultyLevel(
        baseLevel: CefrLevel.b2,
        dayNumber: 45,
        masteredCount: 30,
        recentMistakesCount: 0,
        pronunciationAvgRatio: 0.90,
      );
      expect(raisedToC1.level, CefrLevel.c1);

      final c1Travel = ContentSelectionService.selectLessonForDay(
        dayNumber: 46,
        primaryHobbyKey: 'travel',
        userLevel: CefrLevel.c1,
        encounteredWordIds: {},
      );
      expect(c1Travel.cefrLevel, 'C1');
    });

    test('Prevents selecting already completed lessons across consecutive days', () async {
      final repo = ContentRepository();
      final day1 = await repo.getDailyContentBundle(
        userId: 'u_prog',
        dayNumber: 1,
        hobbyKey: 'work',
        level: CefrLevel.a2,
      );
      await repo.markLessonCompleted('u_prog', day1.lesson.id);

      final day2 = await repo.getDailyContentBundle(
        userId: 'u_prog',
        dayNumber: 2,
        hobbyKey: 'work',
        level: CefrLevel.a2,
      );
      expect(day2.lesson.id, isNot(equals(day1.lesson.id)));
    });
  });
}
