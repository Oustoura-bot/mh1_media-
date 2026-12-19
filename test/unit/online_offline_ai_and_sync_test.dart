import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../lib/core/algorithms/offline_nlp_tutor_engine.dart';
import '../../lib/core/config/app_config.dart';
import '../../lib/core/enums/cefr_level.dart';
import '../../lib/core/services/ai_tutor_service.dart';
import '../../lib/core/services/connectivity_service.dart';
import '../../lib/core/services/sync_service.dart';
import '../../lib/data/repositories/content_repository.dart';
import '../../lib/data/repositories/remote_content_repository.dart';
import '../../lib/domain/models/ai_tutor_models.dart';
import '../../lib/presentation/providers/network_status_provider.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('Connectivity & Network Status Tests', () {
    test('App starts safely in offline mode and transitions between online/offline',
        () async {
      bool isOnline = false;
      final connectivity = ConnectivityService.withProbe(
        ({required timeout}) async => isOnline,
      );
      final notifier = NetworkStatusNotifier(
        connectivityService: connectivity,
        hasCloudEndpoint: true,
        autoCheck: false,
      );

      expect(notifier.state.isOffline, isTrue);

      // المساعد السحابي مطفي افتراضياً: المستخدم كيمفعّلو بنفسو.
      await notifier.setOnlineAiOptIn(true);

      isOnline = true;
      final status1 = await notifier.checkConnectivity();
      expect(status1, AppConnectionStatus.online);
      expect(notifier.state.canUseOnlineAi, isTrue);

      isOnline = false;
      final status2 = await notifier.checkConnectivity();
      expect(status2, AppConnectionStatus.offline);
      expect(notifier.state.canUseOnlineAi, isFalse);
    });
  });

  group('Online AI Tutor & Seamless Offline Fallback Tests', () {
    test('Online AI parses valid structured JSON response accurately', () async {
      final onlineService = OnlineAiTutorService(
        endpointUrl: 'https://example.com/api/tutor',
        httpPost: (uri, payload, timeout) async {
          return (
            statusCode: 200,
            body: jsonEncode({
              'replyEn': 'Great job! Let us book a room for two nights.',
              'replyAr': 'عمل رائع! لنحجز غرفة لليلتين.',
              'originalSentence': 'He go to hotel yesterday',
              'correctedSentence': 'He went to the hotel yesterday.',
              'explanationAr': 'نستخدم الفعل الماضي went بدلاً من go مع أمس.',
              'mistakeType': 'tense',
              'level': 'A2',
              'suggestions': [
                'I would like to book a double room.',
                'Does the room include breakfast?',
              ],
              'encouragementAr': 'تقدم ملحوظ في استخدام الأزمنة!',
            }),
          );
        },
      );

      final repo = AiTutorRepository(
        connectivityService: ConnectivityService.withProbe(
          ({required timeout}) async => true,
        ),
        onlineService: onlineService,
      );

      final response = await repo.getTutorReply(
        userText: 'He go to hotel yesterday',
        scenarioId: 'hotel',
        cefrLevel: 'A2',
        turnCount: 1,
      );

      expect(response.isFromOnlineAi, isTrue);
      expect(response.correctedSentence, 'He went to the hotel yesterday.');
      expect(response.mistakeType, 'tense');
      expect(response.level, 'A2');
      expect(response.suggestions.length, 2);
      expect(response.fallbackNoticeAr, isNull);
    });

    test('Falls back automatically to Offline NLP when internet is unavailable',
        () async {
      final onlineService = OnlineAiTutorService(
        endpointUrl: 'https://example.com/api/tutor',
        httpPost: (uri, payload, timeout) async {
          fail('Online service should not be called while offline');
        },
      );

      final repo = AiTutorRepository(
        connectivityService: ConnectivityService.withProbe(
          ({required timeout}) async => false,
        ),
        onlineService: onlineService,
      );

      final response = await repo.getTutorReply(
        userText: 'He go to school',
        scenarioId: 'study',
        cefrLevel: 'A1',
        turnCount: 1,
      );

      expect(response.isFromOnlineAi, isFalse);
      expect(response.correctedSentence, 'He goes to school');
      expect(
        response.fallbackNoticeAr,
        'تم استخدام المساعد المحلي لأن الاتصال بالإنترنت غير متاح.',
      );
    });

    test('Falls back gracefully on HTTP 500 error from AI backend', () async {
      final onlineService = OnlineAiTutorService(
        endpointUrl: 'https://example.com/api/tutor',
        httpPost: (uri, payload, timeout) async {
          return (statusCode: 500, body: 'Internal Server Error');
        },
      );

      final repo = AiTutorRepository(
        connectivityService: ConnectivityService.withProbe(
          ({required timeout}) async => true,
        ),
        onlineService: onlineService,
      );

      final response = await repo.getTutorReply(
        userText: 'I have a headache since yesterday',
        scenarioId: 'health',
        cefrLevel: 'A2',
        turnCount: 1,
      );

      expect(response.isFromOnlineAi, isFalse);
      expect(response.replyEn, isNotEmpty);
      expect(
        response.fallbackNoticeAr,
        'تعذر الاتصال بخدمة الذكاء الاصطناعي، وسنستخدم المساعد المحلي الآن.',
      );
    });

    test('Falls back gracefully on network TimeoutException', () async {
      final onlineService = OnlineAiTutorService(
        endpointUrl: 'https://example.com/api/tutor',
        timeout: const Duration(milliseconds: 50),
        httpPost: (uri, payload, timeout) async {
          throw TimeoutException('Request timed out');
        },
      );

      final repo = AiTutorRepository(
        connectivityService: ConnectivityService.withProbe(
          ({required timeout}) async => true,
        ),
        onlineService: onlineService,
      );

      final response = await repo.getTutorReply(
        userText: 'Could I have the menu?',
        scenarioId: 'restaurant',
        cefrLevel: 'A1',
        turnCount: 1,
      );

      expect(response.isFromOnlineAi, isFalse);
      expect(response.replyEn, isNotEmpty);
      expect(response.fallbackNoticeAr, contains('المساعد المحلي'));
    });

    test('Falls back gracefully on malformed JSON response', () async {
      final onlineService = OnlineAiTutorService(
        endpointUrl: 'https://example.com/api/tutor',
        httpPost: (uri, payload, timeout) async {
          return (statusCode: 200, body: '{not_valid_json');
        },
      );

      final repo = AiTutorRepository(
        connectivityService: ConnectivityService.withProbe(
          ({required timeout}) async => true,
        ),
        onlineService: onlineService,
      );

      final response = await repo.getTutorReply(
        userText: 'I am agree with this plan',
        scenarioId: 'work',
        cefrLevel: 'B1',
        turnCount: 1,
      );

      expect(response.isFromOnlineAi, isFalse);
      expect(response.correctedSentence, 'I agree with this plan');
      expect(response.fallbackNoticeAr, contains('المساعد المحلي'));
    });

    test('Offline NLP supports study & health scenarios, adapts CEFR, and prevents repetition',
        () {
      final first = OfflineNlpTutorEngine.processUserInput(
        text: 'Hello doctor',
        activeScenarioId: 'health',
        currentTurn: 1,
        cefrLevel: 'A1',
      );
      expect(first.encouragementAr, contains('A1'));

      final second = OfflineNlpTutorEngine.processUserInput(
        text: 'Hello doctor',
        activeScenarioId: 'health',
        currentTurn: 2,
        cefrLevel: 'B1',
        recentReplies: [first.responseTextEn],
      );
      expect(second.responseTextEn, isNot(equals(first.responseTextEn)));
      expect(second.encouragementAr, contains('B1'));
    });

    test('Persists and restores tutor chat history locally across restarts',
        () async {
      final repo = AiTutorRepository();
      final messages = [
        PersistedTutorMessage(
          id: 'm1',
          sender: 'user',
          textEn: 'Here is my passport.',
          level: 'A2',
          timestamp: DateTime(2026, 1, 1, 10, 0),
        ),
        PersistedTutorMessage(
          id: 'm2',
          sender: 'tutor',
          textEn: 'Thank you! Your boarding pass is ready.',
          textAr: 'شكراً لك! بطاقة الصعود جاهزة.',
          level: 'A2',
          timestamp: DateTime(2026, 1, 1, 10, 1),
        ),
      ];

      await repo.saveChatHistory(
        userId: 'usr_test',
        scenarioId: 'airport',
        messages: messages,
      );

      final loaded = await repo.loadChatHistory(
        userId: 'usr_test',
        scenarioId: 'airport',
      );

      expect(loaded.length, 2);
      expect(loaded.first.textEn, 'Here is my passport.');
      expect(loaded.last.textAr, 'شكراً لك! بطاقة الصعود جاهزة.');
    });
  });

  group('Local-First SyncService & Remote Content Caching Tests', () {
    test('SyncService prevents losing progress on offline disconnect and resolves conflicts',
        () async {
      final earlier = DateTime(2026, 5, 1, 8, 0);
      final later = DateTime(2026, 5, 1, 12, 0);

      final local = SyncRecord(
        id: 'progress_u1',
        userId: 'u1',
        entityType: 'progress',
        payload: {'completedDaysCount': 5, 'xpPoints': 500},
        version: 2,
        updatedAt: earlier,
      );
      final remote = SyncRecord(
        id: 'progress_u1',
        userId: 'u1',
        entityType: 'progress',
        payload: {'completedDaysCount': 7, 'xpPoints': 450},
        version: 3,
        updatedAt: later,
      );

      final resolved = SyncService.resolveConflict(local, remote);
      // الأحدث زمنياً يفوز، والعدادات التراكمية تحتفظ بأعلى قيمة (500 XP)
      expect(resolved.payload['completedDaysCount'], 7);
      expect(resolved.payload['xpPoints'], 500);

      final offlineSync = SyncService(
        connectivityService: ConnectivityService.withProbe(
          ({required timeout}) async => false,
        ),
        syncUrl: 'https://example.com/api/sync',
      );
      await offlineSync.enqueueMutation(local);
      final offlineResult = await offlineSync.syncNow();
      expect(offlineResult.syncedToCloud, isFalse);
      expect(offlineResult.pendingCount, 1);

      final onlineSync = SyncService(
        connectivityService: ConnectivityService.withProbe(
          ({required timeout}) async => true,
        ),
        syncUrl: 'https://example.com/api/sync',
        deviceRegister: (uri, payload, timeout, {headers}) async => (
          statusCode: 201,
          body: jsonEncode({
            'success': true,
            'deviceId': 'dev-1',
            'deviceToken': 'token-0123456789abcdef',
          }),
        ),
        syncPost: (uri, payload, timeout, {headers}) async => (
          statusCode: 200,
          body: jsonEncode({'success': true, 'applied': 1, 'records': <dynamic>[], 'conflicts': <dynamic>[]}),
        ),
      );
      final onlineResult = await onlineSync.syncNow();
      expect(onlineResult.syncedToCloud, isTrue);
      expect(onlineResult.pendingCount, 0);
      expect(onlineResult.lastSyncedAt, isNotNull);
    });

    test('RemoteContentRepository caches downloaded vocab offline and avoids duplicates',
        () async {
      final remoteRepo = RemoteContentRepository(
        connectivityService: ConnectivityService.withProbe(
          ({required timeout}) async => true,
        ),
        contentUrl: 'https://example.com/api/content',
        httpGet: (uri, timeout) async {
          return (
            statusCode: 200,
            body: jsonEncode({
              'vocabulary': [
                {
                  'id': 'rem_01',
                  'en': 'itinerary',
                  'ar': 'خط سير الرحلة',
                  'level': 'B1',
                },
                {
                  'id': 'rem_02',
                  'en': 'diagnosis',
                  'ar': 'تشخيص طبي',
                  'level': 'B1',
                },
              ],
            }),
          );
        },
      );

      final fetchResult = await remoteRepo.fetchAndCacheLessons();
      expect(fetchResult.success, isTrue);
      expect(fetchResult.newlyCachedCount, 2);

      // جلب الكلمات لاحقاً بدون الحاجة للاتصال مع استبعاد الكلمات المدروسة
      final newWords = await remoteRepo.getAvailableNewRemoteWords({'rem_01'});
      expect(newWords.length, 1);
      expect(newWords.first['id'], 'rem_02');

      // التحقق من تكامل ContentRepository وعدم تكرار الكلمات المسجلة
      final contentRepo = ContentRepository();
      await contentRepo.markWordsAsEncountered('u_remote', ['rem_01']);
      final lesson = await contentRepo.getDailyLesson(
        userId: 'u_remote',
        dayNumber: 1,
        hobbyKey: 'travel',
        level: CefrLevel.a2,
        remoteRepo: remoteRepo,
      );
      final lessonWordIds = lesson.vocabulary.map((w) => w['id']).toSet();
      expect(lessonWordIds.contains('rem_01'), isFalse);
    });
  });

  group('Branding & Security Integrity Tests', () {
    test('AppConfig uses BeFahm branding and zero hardcoded secrets', () {
      expect(AppConfig.appName, 'BeFahm');
      expect(AppConfig.aiProxyUrl, isEmpty);
      expect(AppConfig.isValidSecureEndpoint('http://insecure.example.com'), isFalse);
      expect(AppConfig.isValidSecureEndpoint('https://secure.example.com/tutor'), isTrue);
    });

    test('AndroidManifest specifies BeFahm launcher label', () {
      final manifestFile = File('android/app/src/main/AndroidManifest.xml');
      if (manifestFile.existsSync()) {
        final content = manifestFile.readAsStringSync();
        expect(content.contains('android:label="BeFahm"'), isTrue);
      }
    });
  });
}
