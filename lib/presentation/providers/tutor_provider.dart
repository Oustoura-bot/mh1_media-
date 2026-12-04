import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/services/ai_tutor_service.dart';
import '../../domain/models/ai_tutor_models.dart';
import 'network_status_provider.dart';
import 'onboarding_provider.dart';
import 'session_provider.dart';

/// رسالة محادثة في المساعد الذكي (يعمل Online اختيارياً و Offline تلقائياً)
class TutorChatMessage {
  final String id;
  final String sender; // 'user' | 'tutor'
  final String textEn;
  final String? textAr;
  final String? grammarCorrectionAr;
  final String? correctedSentenceEn;
  final String mistakeType;
  final String level;
  final List<String> quickSuggestionsEn;
  final String? encouragementAr;
  final String? bestPhraseEn;
  final String? bestPhraseAr;
  final bool isFromOnlineAi;
  final String? fallbackNoticeAr;
  final DateTime timestamp;

  const TutorChatMessage({
    required this.id,
    required this.sender,
    required this.textEn,
    this.textAr,
    this.grammarCorrectionAr,
    this.correctedSentenceEn,
    this.mistakeType = 'none',
    this.level = 'A1',
    this.quickSuggestionsEn = const [],
    this.encouragementAr,
    this.bestPhraseEn,
    this.bestPhraseAr,
    this.isFromOnlineAi = false,
    this.fallbackNoticeAr,
    required this.timestamp,
  });

  PersistedTutorMessage toPersisted() {
    return PersistedTutorMessage(
      id: id,
      sender: sender,
      textEn: textEn,
      textAr: textAr,
      correctedSentence: correctedSentenceEn,
      explanationAr: grammarCorrectionAr,
      mistakeType: mistakeType,
      level: level,
      suggestions: quickSuggestionsEn,
      encouragementAr: encouragementAr,
      bestPhraseEn: bestPhraseEn,
      bestPhraseAr: bestPhraseAr,
      isFromOnlineAi: isFromOnlineAi,
      fallbackNoticeAr: fallbackNoticeAr,
      timestamp: timestamp,
    );
  }

  factory TutorChatMessage.fromPersisted(PersistedTutorMessage p) {
    return TutorChatMessage(
      id: p.id,
      sender: p.sender,
      textEn: p.textEn,
      textAr: p.textAr,
      grammarCorrectionAr: p.explanationAr,
      correctedSentenceEn: p.correctedSentence,
      mistakeType: p.mistakeType,
      level: p.level,
      quickSuggestionsEn: p.suggestions,
      encouragementAr: p.encouragementAr,
      bestPhraseEn: p.bestPhraseEn,
      bestPhraseAr: p.bestPhraseAr,
      isFromOnlineAi: p.isFromOnlineAi,
      fallbackNoticeAr: p.fallbackNoticeAr,
      timestamp: p.timestamp,
    );
  }
}

/// سيناريو محادثة سياقي
class ChatScenario {
  final String id;
  final String titleAr;
  final String titleEn;
  final String icon;
  final String cefrLevel;
  final String initialPromptEn;
  final String initialPromptAr;

  const ChatScenario({
    required this.id,
    required this.titleAr,
    required this.titleEn,
    required this.icon,
    required this.cefrLevel,
    required this.initialPromptEn,
    required this.initialPromptAr,
  });
}

/// حالة محرك المساعد الذكي (Online + Offline)
class TutorState {
  final String activeScenarioId;
  final List<TutorChatMessage> messages;
  final bool isOfflineReady;
  final bool isLoading;
  final String? lastNoticeAr;
  final String? errorMessageAr;
  final int turnCount;

  const TutorState({
    required this.activeScenarioId,
    required this.messages,
    this.isOfflineReady = true,
    this.isLoading = false,
    this.lastNoticeAr,
    this.errorMessageAr,
    this.turnCount = 0,
  });

  TutorState copyWith({
    String? activeScenarioId,
    List<TutorChatMessage>? messages,
    bool? isOfflineReady,
    bool? isLoading,
    String? lastNoticeAr,
    String? errorMessageAr,
    int? turnCount,
  }) {
    return TutorState(
      activeScenarioId: activeScenarioId ?? this.activeScenarioId,
      messages: messages ?? this.messages,
      isOfflineReady: isOfflineReady ?? this.isOfflineReady,
      isLoading: isLoading ?? this.isLoading,
      lastNoticeAr: lastNoticeAr,
      errorMessageAr: errorMessageAr,
      turnCount: turnCount ?? this.turnCount,
    );
  }
}

/// قائمة السيناريوهات العشرة المتاحة في التطبيق (العمل، السفر، الدراسة، الصحة، التسوق، الحياة اليومية...)
const List<ChatScenario> availableScenarios = [
  ChatScenario(
    id: 'airport',
    titleAr: 'المطار والسفر (Airport & Travel)',
    titleEn: 'Airport Check-in & Travel Procedures',
    icon: 'plane',
    cefrLevel: 'A1 - A2',
    initialPromptEn:
        'Good morning! Welcome to the airline check-in counter. May I please see your passport and ticket?',
    initialPromptAr:
        'صباح الخير! مرحباً بك في مكتب تسجيل الرحلات. هل يمكنني رؤية جواز سفرك وتذكرتك؟',
  ),
  ChatScenario(
    id: 'hotel',
    titleAr: 'استقبال الفندق (Hotel Reception)',
    titleEn: 'Hotel Reception & Room Services',
    icon: 'hotel',
    cefrLevel: 'A2 - B1',
    initialPromptEn:
        'Welcome to Grand Plaza Hotel! How may I assist you with your stay today?',
    initialPromptAr:
        'أهلاً بك في فندق غراند بلازا! كيف يمكنني مساعدتك في إقامتك اليوم؟',
  ),
  ChatScenario(
    id: 'restaurant',
    titleAr: 'المطعم وطلب الطعام (Restaurant)',
    titleEn: 'Ordering Food at a Restaurant',
    icon: 'utensils',
    cefrLevel: 'A1 - A2',
    initialPromptEn:
        'Good evening! Welcome to Olive Bistro. A table for one or two?',
    initialPromptAr:
        'مساء الخير! أهلاً بك في مطعم أوليف. هل الطاولة لشخص أم لاثنين؟',
  ),
  ChatScenario(
    id: 'business',
    titleAr: 'العمل والمقابلات (Work & Interviews)',
    titleEn: 'Workplace & Job Interviews',
    icon: 'briefcase',
    cefrLevel: 'A2 - B1',
    initialPromptEn:
        'Good morning! Thank you for joining today. Could you briefly introduce yourself and your experience?',
    initialPromptAr:
        'صباح الخير! شكراً لحضورك اليوم. هل يمكنك تقديم نفسك بإيجاز وذكر خبرتك؟',
  ),
  ChatScenario(
    id: 'study',
    titleAr: 'الدراسة والجامعة (Study & Campus)',
    titleEn: 'University, Lectures & Assignments',
    icon: 'graduation-cap',
    cefrLevel: 'A2 - B1',
    initialPromptEn:
        'Hello! Welcome to the study center. What subject or assignment are you preparing for today?',
    initialPromptAr:
        'مرحباً! أهلاً بك في مركز الدراسة. ما المادة أو البحث الذي تستعد له اليوم؟',
  ),
  ChatScenario(
    id: 'shopping',
    titleAr: 'المتجر والتسوق (Shopping)',
    titleEn: 'Shopping & Asking Prices',
    icon: 'shopping-bag',
    cefrLevel: 'A1 - A2',
    initialPromptEn:
        'Hello and welcome! Are you looking for anything specific today, or just browsing?',
    initialPromptAr:
        'مرحباً بك! هل تبحث عن شيء محدد اليوم أم تتصفح فقط؟',
  ),
  ChatScenario(
    id: 'health',
    titleAr: 'العيادة والصحة (Health & Doctor)',
    titleEn: 'Doctor Appointment & Symptoms',
    icon: 'heart-pulse',
    cefrLevel: 'A2 - B1',
    initialPromptEn:
        'Hello! Please have a seat. What symptoms are you experiencing today?',
    initialPromptAr:
        'مرحباً! تفضل بالجلوس. ما الأعراض التي تشعر بها اليوم؟',
  ),
  ChatScenario(
    id: 'tech_review',
    titleAr: 'التقنية والبرمجة (Technology)',
    titleEn: 'Pull Request & Tech Discussion',
    icon: 'cpu',
    cefrLevel: 'B1 - B2',
    initialPromptEn:
        'Hey there! I just reviewed your latest pull request. Would you like to discuss the offline architecture?',
    initialPromptAr:
        'مرحباً! لقد راجعت للتو طلب التعديل الأخير. هل ترغب بمناقشة معمارية العمل دون إنترنت؟',
  ),
  ChatScenario(
    id: 'football_tactics',
    titleAr: 'كرة القدم والرياضة (Football)',
    titleEn: 'Tactical Briefing & Match Strategy',
    icon: 'trophy',
    cefrLevel: 'A2 - B1',
    initialPromptEn:
        'Coach here! Halftime tactical briefing: we are dominating possession, but need sharper finishing. What is your take?',
    initialPromptAr:
        'المدرب معك! توجيهات بين الشوطين: نحن نسيطر على الاستحواذ لكن نحتاج إنهاءً أدق للهجمات. ما رأيك؟',
  ),
  ChatScenario(
    id: 'practice',
    titleAr: 'جلسة تدريب 15 دقيقة (Practice Quiz)',
    titleEn: '15-Minute Practice Session',
    icon: 'message-circle',
    cefrLevel: 'A1 - B2',
    initialPromptEn:
        "Let's practice for about 15 minutes! I will ask you short questions. You can also ask me anything. Ready? Question 1: What does 'borrow' mean?",
    initialPromptAr:
        'هيا نتدرب حوالي 15 دقيقة! غنسولك أسئلة قصيرة، وتقدر تسولني شنو بغيتي. واجد؟ السؤال 1: شنو كتعني كلمة borrow؟',
  ),
  ChatScenario(
    id: 'writing',
    titleAr: 'وضع الكتابة (Writing Check)',
    titleEn: 'Writing Check & Corrections',
    icon: 'message-circle',
    cefrLevel: 'A1 - B2',
    initialPromptEn:
        'Write one or two sentences in English about your day. I will check them and explain any mistakes.',
    initialPromptAr:
        'كتب جملة ولا جملتين بالإنجليزية على نهارك. غنشوفهم ونشرح ليك الأخطاء.',
  ),
  ChatScenario(
    id: 'introductions',
    titleAr: 'الحياة اليومية والتعارف (Daily Life)',
    titleEn: 'Daily Life, Introductions & Small Talk',
    icon: 'message-circle',
    cefrLevel: 'A1 - B1',
    initialPromptEn:
        'Hi there! Nice to meet you. Tell me about your daily routine or your favorite hobbies!',
    initialPromptAr:
        'أهلاً بك! سعيد بلقائك. أخبرني عن روتينك اليومي أو هواياتك المفضلة!',
  ),
];

/// مدير حالة المحادثة الذكية عبر الإنترنت أو أوفلاين مع حفظ السجل محلياً
class TutorNotifier extends StateNotifier<TutorState> {
  final AiTutorRepository _repository;
  final Ref _ref;
  String? _lastUserTextForRetry;

  TutorNotifier(this._ref, {AiTutorRepository? repository})
      : _repository = repository ?? AiTutorRepository(),
        super(
          TutorState(
            activeScenarioId: 'airport',
            messages: [
              TutorChatMessage(
                id: 'init_msg',
                sender: 'tutor',
                textEn: availableScenarios.first.initialPromptEn,
                textAr: availableScenarios.first.initialPromptAr,
                quickSuggestionsEn: const [
                  'Good morning! Here is my passport and e-ticket.',
                  'I would like to check in for my flight, please.',
                  'Can I request a window seat, please?',
                ],
                encouragementAr: 'المحادثة تعمل تلقائياً سواء أونلاين أو أوفلاين.',
                timestamp: DateTime.now(),
              ),
            ],
          ),
        );

  String _resolveUserId() {
    return _ref.read(sessionProvider).profile?.userId ?? 'user_guest_01';
  }

  String _resolveCefrLevel() {
    final profileLevel = _ref.read(sessionProvider).profile?.currentCefrLevel;
    final onboardingLevel = _ref.read(onboardingProvider).currentLevel;
    return (profileLevel ?? onboardingLevel).code;
  }

  /// تغيير السيناريو مع استرجاع المحادثة المحفوظة محلياً أو بدء حوار جديد
  Future<void> switchScenario(
    String scenarioId, {
    bool resetSaved = false,
  }) async {
    final normalized = _normalizeScenario(scenarioId);
    final scenario = availableScenarios.firstWhere(
      (s) => s.id == normalized,
      orElse: () => availableScenarios.first,
    );

    final userId = _resolveUserId();
    if (!resetSaved) {
      final saved = await _repository.loadChatHistory(
        userId: userId,
        scenarioId: scenario.id,
      );
      if (saved.isNotEmpty) {
        state = TutorState(
          activeScenarioId: scenario.id,
          turnCount: saved.where((m) => m.sender == 'user').length,
          messages: saved.map(TutorChatMessage.fromPersisted).toList(),
          lastNoticeAr: 'تم استرجاع محادثتك السابقة المحفوظة محلياً.',
        );
        return;
      }
    } else {
      await _repository.clearChatHistory(
        userId: userId,
        scenarioId: scenario.id,
      );
    }

    final initialMsg = TutorChatMessage(
      id: 'welcome_${DateTime.now().millisecondsSinceEpoch}',
      sender: 'tutor',
      textEn: scenario.initialPromptEn,
      textAr: scenario.initialPromptAr,
      level: _resolveCefrLevel(),
      quickSuggestionsEn: _getInitialSuggestions(scenario.id),
      encouragementAr: 'تم بدء جلسة محادثة جديدة: ${scenario.titleAr}',
      timestamp: DateTime.now(),
    );

    state = TutorState(
      activeScenarioId: scenario.id,
      turnCount: 0,
      messages: [initialMsg],
    );

    await _repository.saveChatHistory(
      userId: userId,
      scenarioId: scenario.id,
      messages: state.messages.map((m) => m.toPersisted()).toList(),
    );
  }

  /// إرسال رسالة من المستخدم ومعالجتها ذكياً (Online AI عند التوفر أو Fallback فوري Offline)
  Future<void> sendMessage(
    String userText, {
    bool forceOffline = false,
  }) async {
    final trimmed = userText.trim();
    if (trimmed.isEmpty || state.isLoading) return;
    _lastUserTextForRetry = trimmed;

    final cefrCode = _resolveCefrLevel();
    final userMsg = TutorChatMessage(
      id: 'usr_${DateTime.now().millisecondsSinceEpoch}',
      sender: 'user',
      textEn: trimmed,
      level: cefrCode,
      timestamp: DateTime.now(),
    );

    final recentReplies = state.messages
        .where((m) => m.sender == 'tutor')
        .map((m) => m.textEn)
        .toList();

    state = state.copyWith(
      isLoading: true,
      errorMessageAr: null,
      messages: [...state.messages, userMsg],
    );

    final networkState = _ref.read(networkStatusProvider);
    final response = await _repository.getTutorReply(
      userText: trimmed,
      scenarioId: state.activeScenarioId,
      cefrLevel: cefrCode,
      turnCount: state.turnCount + 1,
      onlineAiEnabled: networkState.onlineAiOptIn,
      forceOffline: forceOffline,
      recentTutorReplies: recentReplies,
      history: [
        for (final m in state.messages.where((m) => m.id != userMsg.id).toList().reversed.take(12).toList().reversed)
          TutorHistoryTurn(
            role: m.sender == 'user' ? 'user' : 'model',
            text: m.textEn,
          ),
      ],
    );

    final tutorMsg = TutorChatMessage(
      id: 'tut_${DateTime.now().millisecondsSinceEpoch + 1}',
      sender: 'tutor',
      textEn: response.replyEn,
      textAr: response.replyAr,
      grammarCorrectionAr: response.explanationAr,
      correctedSentenceEn: response.correctedSentence,
      mistakeType: response.mistakeType,
      level: response.level,
      quickSuggestionsEn: response.suggestions,
      encouragementAr: response.encouragementAr,
      bestPhraseEn: response.bestPhraseEn,
      bestPhraseAr: response.bestPhraseAr,
      isFromOnlineAi: response.isFromOnlineAi,
      fallbackNoticeAr: response.fallbackNoticeAr,
      timestamp: DateTime.now(),
    );

    final updatedMessages = [...state.messages, tutorMsg];
    state = state.copyWith(
      turnCount: state.turnCount + 1,
      isLoading: false,
      lastNoticeAr: response.fallbackNoticeAr,
      errorMessageAr: null,
      messages: updatedMessages,
    );

    await _repository.saveChatHistory(
      userId: _resolveUserId(),
      scenarioId: state.activeScenarioId,
      messages: updatedMessages.map((m) => m.toPersisted()).toList(),
    );
  }

  Future<void> retryConnectionAndLastMessage() async {
    await _ref.read(networkStatusProvider.notifier).checkConnectivity();
    if (_lastUserTextForRetry != null && _lastUserTextForRetry!.isNotEmpty) {
      await sendMessage(_lastUserTextForRetry!);
    }
  }

  /// يحوّل مجال المستخدم (مثل technology) إلى معرّف سيناريو المحادثة المحلية
  static String scenarioForHobby(String raw) => _normalizeScenario(raw);

  static String _normalizeScenario(String raw) {
    switch (raw) {
      case 'cinema':
      case 'movies':
      case 'gaming':
      case 'custom':
        return 'introductions';
      case 'fitness':
      case 'gym':
        return 'health';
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
        return 'introductions';
      default:
        return raw;
    }
  }

  List<String> _getInitialSuggestions(String scenarioId) {
    switch (scenarioId) {
      case 'airport':
        return const [
          'Good morning! Here is my passport and e-ticket.',
          'I would like to check in for my flight, please.',
          'Can I request a window seat, please?',
        ];
      case 'hotel':
        return const [
          'Hello! I have a reservation under the name Tariq.',
          'Is breakfast included in my booking?',
          'Could I have the Wi-Fi password, please?',
        ];
      case 'restaurant':
        return const [
          'A table for two, please. Could we see the menu?',
          'I would like grilled chicken with rice, please.',
          'Could we have the bill, please?',
        ];
      case 'business':
        return const [
          'I have three years of experience leading project teams.',
          'I prioritize critical tasks and meet deadlines.',
          'Could you tell me more about the team culture?',
        ];
      case 'study':
        return const [
          'I am studying computer science at university.',
          'Could you explain this assignment topic again?',
          'When is the deadline for the research paper?',
        ];
      case 'shopping':
        return const [
          'I am looking for a jacket in medium size.',
          'How much does this shirt cost?',
          'Can I try it on in the fitting room?',
        ];
      case 'health':
        return const [
          'I have had a headache and a sore throat since yesterday.',
          'I need to see a doctor for a quick check-up.',
          'How often should I take this medicine?',
        ];
      case 'tech_review':
        return const [
          'Yes, I refactored the database query to reduce latency.',
          'Did you notice any issues in the controller?',
          'Let us add unit tests for edge cases.',
        ];
      case 'football_tactics':
        return const [
          'We need to increase our counter-pressing on midfield.',
          'Let us exploit the space behind their defensive line.',
          'Let us keep a clean sheet and win the three points.',
        ];
      default:
        return const [
          'Nice to meet you! My name is Tariq.',
          'In my free time, I enjoy reading and practicing English.',
          'How can I speak English more naturally every day?',
        ];
    }
  }
}

final aiTutorRepositoryProvider = Provider<AiTutorRepository>((ref) {
  return AiTutorRepository();
});

/// موفر Riverpod للمساعد الذكي
final tutorProvider = StateNotifierProvider<TutorNotifier, TutorState>((ref) {
  return TutorNotifier(
    ref,
    repository: ref.watch(aiTutorRepositoryProvider),
  );
});
