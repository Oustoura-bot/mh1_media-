import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:shared_preferences/shared_preferences.dart';
import '../algorithms/offline_nlp_tutor_engine.dart';
import '../config/app_config.dart';
import '../../domain/models/ai_tutor_models.dart';
import 'connectivity_service.dart';
import 'gemini_tutor_service.dart';

/// رسالة سابقة في المحادثة (role: 'user' أو 'model') لإعطاء Gemini سياق الحوار
class TutorHistoryTurn {
  final String role;
  final String text;
  const TutorHistoryTurn({required this.role, required this.text});
}

typedef HttpPostJsonFn = Future<({int statusCode, String body})> Function(
  Uri uri,
  Map<String, dynamic> payload,
  Duration timeout,
);

/// استثناء منظم لتعذر خدمة الذكاء الاصطناعي عبر الإنترنت
class AiTutorUnavailableException implements Exception {
  final String messageAr;
  const AiTutorUnavailableException(this.messageAr);

  @override
  String toString() => messageAr;
}

/// العقد التجريدي الموحد لمحرك المساعد التعليمي (سحابي أو محلي)
abstract class AiTutorService {
  Future<AiTutorResponse> analyzeAndReply({
    required String userText,
    required String scenarioId,
    required String cefrLevel,
    required int turnCount,
    List<String> recentTutorReplies = const [],
    List<TutorHistoryTurn> history = const [],
  });
}

/// المساعد المحلي Offline المبني على قواعد NLP دون إنترنت
class OfflineAiTutorService implements AiTutorService {
  @override
  Future<AiTutorResponse> analyzeAndReply({
    required String userText,
    required String scenarioId,
    required String cefrLevel,
    required int turnCount,
    List<String> recentTutorReplies = const [],
    List<TutorHistoryTurn> history = const [],
  }) async {
    final trimmed = userText.trim();
    final nlpResult = OfflineNlpTutorEngine.processUserInput(
      text: trimmed,
      activeScenarioId: _normalizeScenarioId(scenarioId),
      currentTurn: turnCount,
      cefrLevel: cefrLevel,
      recentReplies: recentTutorReplies,
    );

    final mistakeType = nlpResult.correctedSentenceEn != null
        ? 'grammar'
        : 'none';

    return AiTutorResponse(
      replyEn: nlpResult.responseTextEn,
      replyAr: nlpResult.responseTextAr,
      originalSentence: trimmed,
      correctedSentence: nlpResult.correctedSentenceEn,
      explanationAr: nlpResult.grammarCorrectionAr,
      mistakeType: mistakeType,
      level: cefrLevel,
      suggestions: nlpResult.quickSuggestionsEn,
      encouragementAr: nlpResult.encouragementAr,
      bestPhraseEn: nlpResult.bestPhraseEn,
      bestPhraseAr: nlpResult.bestPhraseAr,
      isFromOnlineAi: false,
    );
  }

  static String _normalizeScenarioId(String raw) {
    switch (raw) {
      case 'travel':
        return 'airport';
      case 'cooking':
        return 'restaurant';
      case 'work':
        return 'business';
      case 'technology':
      case 'tech':
        return 'tech_review';
      case 'football':
        return 'football_tactics';
      case 'daily_life':
      case 'practice':
      case 'writing':
        return 'introductions';
      default:
        return raw;
    }
  }
}

/// المساعد الذكي عبر الإنترنت الذي يتصل بخادم/وكيل HTTPS آمن بدون مفاتيح داخل التطبيق
class OnlineAiTutorService implements AiTutorService {
  final String _endpointUrl;
  final Duration _timeout;
  final HttpPostJsonFn _httpPost;

  OnlineAiTutorService({
    String? endpointUrl,
    Duration? timeout,
    HttpPostJsonFn? httpPost,
  })  : _endpointUrl = (endpointUrl ?? AppConfig.aiProxyUrl).trim(),
        _timeout = timeout ?? AppConfig.networkTimeout,
        _httpPost = httpPost ?? _defaultHttpPost;

  bool get isConfigured => AppConfig.isValidSecureEndpoint(_endpointUrl);

  static Future<({int statusCode, String body})> _defaultHttpPost(
    Uri uri,
    Map<String, dynamic> payload,
    Duration timeout,
  ) async {
    final client = HttpClient()..connectionTimeout = timeout;
    try {
      final request = await client.postUrl(uri).timeout(timeout);
      request.headers.set(HttpHeaders.contentTypeHeader, 'application/json; charset=utf-8');
      request.headers.set(HttpHeaders.acceptHeader, 'application/json');
      request.add(utf8.encode(jsonEncode(payload)));
      final response = await request.close().timeout(timeout);
      final body = await response.transform(utf8.decoder).join().timeout(timeout);
      return (statusCode: response.statusCode, body: body);
    } finally {
      client.close(force: true);
    }
  }

  @override
  Future<AiTutorResponse> analyzeAndReply({
    required String userText,
    required String scenarioId,
    required String cefrLevel,
    required int turnCount,
    List<String> recentTutorReplies = const [],
    List<TutorHistoryTurn> history = const [],
  }) async {
    if (!isConfigured) {
      throw const AiTutorUnavailableException(
        'خدمة الذكاء الاصطناعي السحابية غير مفعلة حالياً.',
      );
    }

    final uri = Uri.parse(_endpointUrl);
    final payload = <String, dynamic>{
      'text': userText.trim(),
      'scenario': scenarioId,
      'cefrLevel': cefrLevel,
      'turnCount': turnCount,
      'recentRepliesCount': recentTutorReplies.length,
    };

    final res = await _httpPost(uri, payload, _timeout).timeout(
      _timeout,
      onTimeout: () => throw TimeoutException('انتهت مهلة الاتصال بالمساعد الذكي'),
    );

    if (res.statusCode < 200 || res.statusCode >= 300) {
      throw AiTutorUnavailableException(
        'تعذر الحصول على رد من الخادم (رمز ${res.statusCode}).',
      );
    }

    final parsed = AiTutorResponse.tryParseJson(
      res.body,
      originalSentence: userText.trim(),
      defaultLevel: cefrLevel,
    );

    if (parsed == null) {
      throw const FormatException('صيغة استجابة JSON غير صالحة من الخادم.');
    }

    return parsed;
  }
}

/// المستودع الذكي للتبديل السلس والآمن بين Online AI و Offline NLP وحفظ سجل المحادثات
class AiTutorRepository {
  static const String _historyKeyPrefix = 'ej60_tutor_history_';
  static const int _maxSavedMessages = 40;

  final ConnectivityService _connectivityService;
  final OnlineAiTutorService _onlineService;
  final GeminiTutorService _geminiService;
  final OfflineAiTutorService _offlineService;

  AiTutorRepository({
    ConnectivityService? connectivityService,
    OnlineAiTutorService? onlineService,
    GeminiTutorService? geminiService,
    OfflineAiTutorService? offlineService,
  })  : _connectivityService = connectivityService ?? ConnectivityService(),
        _onlineService = onlineService ?? OnlineAiTutorService(),
        _geminiService = geminiService ?? GeminiTutorService(),
        _offlineService = offlineService ?? OfflineAiTutorService();

  bool get isCloudConfigured =>
      _geminiService.isConfigured || _onlineService.isConfigured;

  /// Gemini أولاً إن وُجد المفتاح، وإلا الوكيل HTTPS، وإلا المساعد المحلي
  AiTutorService get _cloud =>
      _geminiService.isConfigured ? _geminiService : _onlineService;

  /// إرسال نص المتعلم واختيار المحرك الأنسب مع Fallback صامت عند أي تعطل
  Future<AiTutorResponse> getTutorReply({
    required String userText,
    required String scenarioId,
    required String cefrLevel,
    required int turnCount,
    bool onlineAiEnabled = true,
    bool forceOffline = false,
    List<String> recentTutorReplies = const [],
    List<TutorHistoryTurn> history = const [],
  }) async {
    if (forceOffline || !onlineAiEnabled) {
      final local = await _offlineService.analyzeAndReply(
        userText: userText,
        scenarioId: scenarioId,
        cefrLevel: cefrLevel,
        turnCount: turnCount,
        recentTutorReplies: recentTutorReplies,
      );
      return local.copyWith(
        fallbackNoticeAr: !onlineAiEnabled
            ? 'يعمل بالمساعد المحلي حسب تفضيلاتك.'
            : 'تم استخدام المساعد المحلي.',
      );
    }

    if (!isCloudConfigured) {
      final isOnline = await _connectivityService.hasInternetConnection();
      final local = await _offlineService.analyzeAndReply(
        userText: userText,
        scenarioId: scenarioId,
        cefrLevel: cefrLevel,
        turnCount: turnCount,
        recentTutorReplies: recentTutorReplies,
      );
      return local.copyWith(
        fallbackNoticeAr: isOnline
            ? 'المساعد السحابي غير مفعّل في هذه النسخة، ونستخدم المساعد المحلي السريع.'
            : 'تم استخدام المساعد المحلي لأن الاتصال بالإنترنت غير متاح.',
      );
    }

    final hasInternet = await _connectivityService.hasInternetConnection();
    if (!hasInternet) {
      final local = await _offlineService.analyzeAndReply(
        userText: userText,
        scenarioId: scenarioId,
        cefrLevel: cefrLevel,
        turnCount: turnCount,
        recentTutorReplies: recentTutorReplies,
      );
      return local.copyWith(
        fallbackNoticeAr: 'تم استخدام المساعد المحلي لأن الاتصال بالإنترنت غير متاح.',
      );
    }

    try {
      return await _cloud.analyzeAndReply(
        userText: userText,
        scenarioId: scenarioId,
        cefrLevel: cefrLevel,
        turnCount: turnCount,
        recentTutorReplies: recentTutorReplies,
        history: history,
      );
    } catch (_) {
      final local = await _offlineService.analyzeAndReply(
        userText: userText,
        scenarioId: scenarioId,
        cefrLevel: cefrLevel,
        turnCount: turnCount,
        recentTutorReplies: recentTutorReplies,
      );
      return local.copyWith(
        fallbackNoticeAr:
            'تعذر الاتصال بخدمة الذكاء الاصطناعي، وسنستخدم المساعد المحلي الآن.',
      );
    }
  }

  /// حفظ آخر محادثات المستخدم محلياً لكل سيناريو
  Future<void> saveChatHistory({
    required String userId,
    required String scenarioId,
    required List<PersistedTutorMessage> messages,
  }) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final trimmed = messages.length > _maxSavedMessages
          ? messages.sublist(messages.length - _maxSavedMessages)
          : messages;
      final encoded = jsonEncode(trimmed.map((m) => m.toMap()).toList());
      await prefs.setString('$_historyKeyPrefix${userId}_$scenarioId', encoded);
    } catch (_) {}
  }

  /// استرجاع المحادثة المحفوظة محلياً عند العودة للسيناريو دون إنترنت
  Future<List<PersistedTutorMessage>> loadChatHistory({
    required String userId,
    required String scenarioId,
  }) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString('$_historyKeyPrefix${userId}_$scenarioId');
      if (raw == null || raw.isEmpty) return const [];
      final decoded = jsonDecode(raw);
      if (decoded is! List) return const [];
      return decoded
          .whereType<Map<String, dynamic>>()
          .map(PersistedTutorMessage.fromMap)
          .toList();
    } catch (_) {
      return const [];
    }
  }

  Future<void> clearChatHistory({
    required String userId,
    required String scenarioId,
  }) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove('$_historyKeyPrefix${userId}_$scenarioId');
    } catch (_) {}
  }
}
