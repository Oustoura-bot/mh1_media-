import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/algorithms/offline_nlp_tutor_engine.dart';

/// رسالة محادثة في المساعد الذكي أوفلاين
/// التطوير بواسطة: mouh ait mbark
class TutorChatMessage {
  final String id;
  final String sender; // 'user' | 'tutor'
  final String textEn;
  final String? textAr;
  final String? grammarCorrectionAr;
  final String? correctedSentenceEn;
  final List<String> quickSuggestionsEn;
  final String? encouragementAr;
  final DateTime timestamp;

  const TutorChatMessage({
    required this.id,
    required this.sender,
    required this.textEn,
    this.textAr,
    this.grammarCorrectionAr,
    this.correctedSentenceEn,
    this.quickSuggestionsEn = const [],
    this.encouragementAr,
    required this.timestamp,
  });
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

/// حالة محرك المساعد الذكي
class TutorState {
  final String activeScenarioId;
  final List<TutorChatMessage> messages;
  final bool isOfflineReady;
  final int turnCount;

  const TutorState({
    required this.activeScenarioId,
    required this.messages,
    this.isOfflineReady = true,
    this.turnCount = 0,
  });

  TutorState copyWith({
    String? activeScenarioId,
    List<TutorChatMessage>? messages,
    bool? isOfflineReady,
    int? turnCount,
  }) {
    return TutorState(
      activeScenarioId: activeScenarioId ?? this.activeScenarioId,
      messages: messages ?? this.messages,
      isOfflineReady: isOfflineReady ?? this.isOfflineReady,
      turnCount: turnCount ?? this.turnCount,
    );
  }
}

/// قائمة السيناريوهات المتاحة في التطبيق (المرحلة 11)
const List<ChatScenario> availableScenarios = [
  ChatScenario(
    id: 'airport',
    titleAr: 'مكتب تسجيل المطار (Airport Check-in)',
    titleEn: 'Airport Check-in & Gate Procedures',
    icon: 'plane',
    cefrLevel: 'A1 - A2',
    initialPromptEn: 'Good morning! Welcome to the airline check-in counter. May I please see your passport and ticket?',
    initialPromptAr: 'صباح الخير! مرحباً بك في مكتب تسجيل الرحلات. هل يمكنني رؤية جواز سفرك وتذكرتك؟',
  ),
  ChatScenario(
    id: 'hotel',
    titleAr: 'استقبال الفندق (Hotel Reception)',
    titleEn: 'Hotel Reception & Room Services',
    icon: 'hotel',
    cefrLevel: 'A2 - B1',
    initialPromptEn: 'Welcome to Grand Plaza Hotel! How may I assist you with your stay today?',
    initialPromptAr: 'أهلاً بك في فندق غراند بلازا! كيف يمكنني مساعدتك في إقامتك اليوم؟',
  ),
  ChatScenario(
    id: 'tech_review',
    titleAr: 'مراجعة كود برمجي (Tech Code Review)',
    titleEn: 'Pull Request & Architecture Review',
    icon: 'cpu',
    cefrLevel: 'B1 - B2',
    initialPromptEn: 'Hey there! I just reviewed your latest pull request on GitHub. Would you like to discuss the API architecture?',
    initialPromptAr: 'مرحباً! لقد راجعت للتو طلب السحب الأخير الخاص بك على غيت هاب. هل ترغب بمناقشة معمارية الـ API؟',
  ),
  ChatScenario(
    id: 'football_tactics',
    titleAr: 'غرفة التكتيك الكروي (Football Tactics)',
    titleEn: 'Tactical Briefing & Match Strategy',
    icon: 'trophy',
    cefrLevel: 'A2 - B1',
    initialPromptEn: 'Coach here! Halftime tactical briefing: we are dominating possession, but need sharper finishing. What is your take?',
    initialPromptAr: 'المدرب معك! توجيهات تكتيكية بين الشوطين: نحن نسيطر على الاستحواذ لكن نحتاج إنهاءً أدق للهجمات. ما رأيك؟',
  ),
  ChatScenario(
    id: 'general_coach',
    titleAr: 'المدرب اللغوي العام (General English Coach)',
    titleEn: 'Free Conversational Practice Partner',
    icon: 'message-circle',
    cefrLevel: 'All Levels',
    initialPromptEn: 'Hello! I am your offline language practice partner. Tell me about your day or ask me about any English phrase.',
    initialPromptAr: 'مرحباً! أنا شريكك المحلي لممارسة الإنجليزية دون إنترنت. أخبرني عن يومك أو اسألني عن أي عبارة ترغب بإتقانها.',
  ),
];

/// مدير حالة المحادثة الذكية أوفلاين
class TutorNotifier extends StateNotifier<TutorState> {
  TutorNotifier()
      : super(
          TutorState(
            activeScenarioId: 'airport',
            messages: [
              TutorChatMessage(
                id: 'init_msg',
                sender: 'tutor',
                textEn: availableScenarios.first.initialPromptEn,
                textAr: availableScenarios.first.initialPromptAr,
                quickSuggestionsEn: [
                  'Good morning! Here is my passport and e-ticket.',
                  'I would like to check in for my flight, please.',
                  'Can I request a window seat, please?',
                ],
                encouragementAr: 'المحادثة تعمل محلياً 100% دون أي اتصال خارجي.',
                timestamp: DateTime.now(),
              ),
            ],
          ),
        );

  /// تغيير السيناريو وإعادة ضبط المحادثة
  void switchScenario(String scenarioId) {
    final scenario = availableScenarios.firstWhere(
      (s) => s.id == scenarioId,
      orElse: () => availableScenarios.first,
    );

    final initialSuggestions = _getInitialSuggestions(scenarioId);

    state = TutorState(
      activeScenarioId: scenarioId,
      turnCount: 0,
      messages: [
        TutorChatMessage(
          id: 'welcome_${DateTime.now().millisecondsSinceEpoch}',
          sender: 'tutor',
          textEn: scenario.initialPromptEn,
          textAr: scenario.initialPromptAr,
          quickSuggestionsEn: initialSuggestions,
          encouragementAr: 'تم بدء جلسة محادثة جديدة لهواية: ${scenario.titleAr}',
          timestamp: DateTime.now(),
        ),
      ],
    );
  }

  /// إرسال رسالة من المستخدم ومعالجتها محلياً بالقواعد البرمجية
  void sendMessage(String userText) {
    if (userText.trim().isEmpty) return;

    final userMsg = TutorChatMessage(
      id: 'usr_${DateTime.now().millisecondsSinceEpoch}',
      sender: 'user',
      textEn: userText.trim(),
      timestamp: DateTime.now(),
    );

    // معالجة فورية عبر محرك Rule-Based NLP المحلي
    final nlpResult = OfflineNlpTutorEngine.processUserInput(
      text: userText,
      activeScenarioId: state.activeScenarioId,
      currentTurn: state.turnCount + 1,
    );

    final tutorMsg = TutorChatMessage(
      id: 'tut_${DateTime.now().millisecondsSinceEpoch + 1}',
      sender: 'tutor',
      textEn: nlpResult.responseTextEn,
      textAr: nlpResult.responseTextAr,
      grammarCorrectionAr: nlpResult.grammarCorrectionAr,
      correctedSentenceEn: nlpResult.correctedSentenceEn,
      quickSuggestionsEn: nlpResult.quickSuggestionsEn,
      encouragementAr: nlpResult.encouragementAr,
      timestamp: DateTime.now(),
    );

    state = state.copyWith(
      turnCount: state.turnCount + 1,
      messages: [...state.messages, userMsg, tutorMsg],
    );
  }

  List<String> _getInitialSuggestions(String scenarioId) {
    switch (scenarioId) {
      case 'airport':
        return [
          'Good morning! Here is my passport and e-ticket.',
          'I would like to check in for my flight, please.',
          'Can I request a window seat, please?',
        ];
      case 'hotel':
        return [
          'Hello! I have a reservation under the name Tariq.',
          'Do you have any available rooms for two nights?',
          'What time does check-in start?',
        ];
      case 'tech_review':
        return [
          'Yes, I refactored the database query to reduce latency.',
          'Did you notice any syntax errors in the controller?',
          'The CI/CD pipeline deployed the changes to staging.',
        ];
      case 'football_tactics':
        return [
          'We need to increase our counter-pressing on their midfield.',
          'Their full-back is tired, let us attack the left flank.',
          'Let us keep a clean sheet and secure the three points.',
        ];
      default:
        return [
          'How can I improve my English speaking confidence?',
          'What is the difference between "arrive in" and "arrive at"?',
          'Could we practice ordering food at an English café?',
        ];
    }
  }
}

/// موفر Riverpod للمساعد الذكي
final tutorProvider = StateNotifierProvider<TutorNotifier, TutorState>((ref) {
  return TutorNotifier();
});
