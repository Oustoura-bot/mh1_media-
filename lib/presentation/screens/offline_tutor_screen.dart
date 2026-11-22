import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/theme/app_theme.dart';
import '../../core/services/speech_service.dart';
import '../../core/algorithms/offline_nlp_tutor_engine.dart';
import '../providers/onboarding_provider.dart';
import '../widgets/custom_top_bar.dart';

/// شاشة المساعد التفاعلي للمحادثة الإنجليزية (Offline AI Tutor)
/// تعمل أوفلاين 100% وتغطي 7+ سيناريوهات حياتية وهوايات مع تصحيح لطيف وأفضل عبارة مقترحة
class OfflineTutorScreen extends ConsumerStatefulWidget {
  final String? initialScenario;

  const OfflineTutorScreen({
    super.key,
    this.initialScenario,
  });

  @override
  ConsumerState<OfflineTutorScreen> createState() => _OfflineTutorScreenState();
}

class _OfflineTutorScreenState extends ConsumerState<OfflineTutorScreen> {
  final TextEditingController _textController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final SpeechService _speechService = SpeechService();

  String? _selectedScenario;
  final List<Map<String, dynamic>> _messages = [];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _initDefaultScenario();
    });
  }

  @override
  void didUpdateWidget(covariant OfflineTutorScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.initialScenario != null &&
        widget.initialScenario!.isNotEmpty &&
        widget.initialScenario != oldWidget.initialScenario) {
      final onboarding = ref.read(onboardingProvider);
      _setScenario(widget.initialScenario!, customHobby: onboarding.customHobbyText);
    }
  }

  void _initDefaultScenario() {
    final onboarding = ref.read(onboardingProvider);
    final scenario = (widget.initialScenario != null && widget.initialScenario!.isNotEmpty)
        ? widget.initialScenario!
        : onboarding.primaryHobby;
    _setScenario(scenario, customHobby: onboarding.customHobbyText);
  }

  void _setScenario(String scenarioId, {String customHobby = ''}) {
    setState(() {
      _selectedScenario = scenarioId;
      _messages.clear();

      Map<String, dynamic> initialMessage;
      switch (scenarioId) {
        case 'hotel':
          initialMessage = {
            'sender': 'tutor',
            'textEn': 'Hotel Reception: Welcome to Grand Plaza Hotel! How may I assist you with your reservation today?',
            'textAr': 'استقبال الفندق: أهلاً بك في فندق غراند بلازا! كيف يمكنني مساعدتك في حجزك اليوم؟',
            'correction': null,
            'bestPhrase': {
              'en': 'Hello! I have a reservation under my name.',
              'ar': 'مرحباً! لدي حجز مسجل باسمي.',
            },
            'suggestions': [
              'Hello! I have a reservation under the name Tariq.',
              'Is breakfast included in my booking?',
              'Could I have the Wi-Fi password, please?',
            ],
          };
          break;
        case 'cooking':
        case 'restaurant':
          initialMessage = {
            'sender': 'tutor',
            'textEn': 'Waiter: Good evening and welcome! A table for one or two? Would you like to see the menu?',
            'textAr': 'النادل: مساء الخير وأهلاً بك! طاولة لشخص أم لاثنين؟ هل تود رؤية قائمة الطعام؟',
            'correction': null,
            'bestPhrase': {
              'en': 'A table for two, please. Could we see the menu?',
              'ar': 'طاولة لشخصين من فضلك. هل يمكننا رؤية القائمة؟',
            },
            'suggestions': [
              'A table for two, please. Could we see the menu?',
              'I would like grilled chicken with rice, please.',
              'Could we have the bill, please?',
            ],
          };
          break;
        case 'shopping':
          initialMessage = {
            'sender': 'tutor',
            'textEn': 'Store Assistant: Hello and welcome! Are you looking for anything specific today?',
            'textAr': 'مساعد المتجر: مرحباً بك! هل تبحث عن شيء محدد اليوم؟',
            'correction': null,
            'bestPhrase': {
              'en': 'I am looking for a jacket in medium size.',
              'ar': 'أبحث عن سترة بمقاس متوسط.',
            },
            'suggestions': [
              'I am looking for a jacket in medium size.',
              'How much does this jacket cost?',
              'Can I try it on in the fitting room?',
            ],
          };
          break;
        case 'business':
        case 'work':
          initialMessage = {
            'sender': 'tutor',
            'textEn': 'Interviewer: Good morning! Thank you for joining today. Could you briefly introduce yourself and your experience?',
            'textAr': 'المُحاور: صباح الخير! شكراً لحضورك اليوم. هل يمكنك تقديم نفسك بإيجاز وذكر خبرتك؟',
            'correction': null,
            'bestPhrase': {
              'en': 'I have three years of experience working with digital projects.',
              'ar': 'لدي ثلاث سنوات خبرة في العمل على المشاريع الرقمية.',
            },
            'suggestions': [
              'I have three years of experience leading project teams.',
              'I prioritize critical tasks and meet deadlines.',
              'Could you tell me more about the team culture?',
            ],
          };
          break;
        case 'introductions':
          initialMessage = {
            'sender': 'tutor',
            'textEn': 'Alex: Hi there! I do not think we have met yet. What is your name and where are you from?',
            'textAr': 'أليكس: أهلاً! لا أعتقد أننا التقينا من قبل. ما اسمك ومن أين أنت؟',
            'correction': null,
            'bestPhrase': {
              'en': 'Nice to meet you! My name is Tariq, and I am from Morocco.',
              'ar': 'سعيد بلقائك! اسمي طارق وأنا من المغرب.',
            },
            'suggestions': [
              'Nice to meet you! My name is Tariq.',
              'In my free time, I enjoy reading and traveling.',
              'What do you do for a living?',
            ],
          };
          break;
        case 'directions':
          initialMessage = {
            'sender': 'tutor',
            'textEn': 'Local Resident: Sure, I know this neighborhood well! Where are you trying to get to?',
            'textAr': 'أحد السكان: بالتأكيد، أعرف هذا الحي جيداً! إلى أين تحاول الوصول؟',
            'correction': null,
            'bestPhrase': {
              'en': 'Excuse me, could you tell me the way to the train station?',
              'ar': 'عفواً، هل يمكنك إخباري بالطريق إلى محطة القطار؟',
            },
            'suggestions': [
              'Excuse me, where is the nearest train station?',
              'How far is the National Museum from here?',
              'How long does it take to walk there?',
            ],
          };
          break;
        case 'football':
          initialMessage = {
            'sender': 'tutor',
            'textEn': 'Coach: Great tactical performance in the first half! What strategy should we focus on to win?',
            'textAr': 'المدرب: أداء تكتيكي رائع في الشوط الأول! ما الاستراتيجية التي يجب أن نركز عليها للفوز؟',
            'correction': null,
            'bestPhrase': {
              'en': 'We should press higher and control the midfield tempo.',
              'ar': 'يجب أن نضغط أعلى ونسيطر على إيقاع وسط الملعب.',
            },
            'suggestions': [
              'We should press higher on their defense.',
              'Let us exploit the space behind their line.',
              'Let us rely on quick counter-attacks.',
            ],
          };
          break;
        case 'technology':
        case 'tech':
          initialMessage = {
            'sender': 'tutor',
            'textEn': 'Lead Architect: Welcome to the code review! How should we improve the offline database reliability?',
            'textAr': 'كبير المهندسين: مرحباً بك في مراجعة الكود! كيف نحسّن موثوقية قاعدة البيانات دون إنترنت؟',
            'correction': null,
            'bestPhrase': {
              'en': 'Let us add unit tests for edge cases and safe transactions.',
              'ar': 'لنضف اختبارات وحدة للحالات الحرجة ومعاملات آمنة.',
            },
            'suggestions': [
              'We can use an offline SQLite lock transaction.',
              'Let us write unit tests for edge cases first.',
              'I fixed the bug with a null check.',
            ],
          };
          break;
        case 'custom':
          initialMessage = {
            'sender': 'tutor',
            'textEn':
                'Tutor: Welcome! Let us practice English about ${customHobby.isNotEmpty ? customHobby : "your favorite topic"}. What would you like to talk about?',
            'textAr': 'المعلم: مرحباً بك! لنتدرب على الإنجليزية حول اهتمامك المفضل. عمّ تود التحدث اليوم؟',
            'correction': null,
            'bestPhrase': null,
            'suggestions': [
              'I want to practice a realistic daily conversation.',
              'Can you ask me a question about my hobby?',
              'How can I express my ideas more naturally?',
            ],
          };
          break;
        case 'travel':
        default:
          initialMessage = {
            'sender': 'tutor',
            'textEn': 'Airline Agent: Good morning! Welcome to check-in. May I please see your passport and booking reference?',
            'textAr': 'موظف الطيران: صباح الخير! مرحباً بك في تسجيل الرحلات. هل يمكنني رؤية جواز سفرك ومرجع الحجز؟',
            'correction': null,
            'bestPhrase': {
              'en': 'Good morning! Here is my passport and e-ticket.',
              'ar': 'صباح الخير! تفضل جواز سفري والتذكرة الإلكترونية.',
            },
            'suggestions': [
              'Good morning! Here is my passport and e-ticket.',
              'I would like to check in for my flight, please.',
              'Can I request a window seat, please?',
            ],
          };
          break;
      }
      _messages.add(initialMessage);
    });
  }

  @override
  void dispose() {
    _textController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _speakSafely(String text) async {
    final ok = await _speechService.playOrSpeak(text);
    if (!ok && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(SpeechService.getOfflineTtsGuidanceAr()),
          backgroundColor: AppColors.surface,
        ),
      );
    }
  }

  void _sendMessage(String text) {
    if (text.trim().isEmpty) return;

    final trimmed = text.trim();
    _textController.clear();

    final scenario = _selectedScenario ?? 'travel';
    String nlpScenarioId = scenario;
    if (scenario == 'football') nlpScenarioId = 'football_tactics';
    if (scenario == 'technology' || scenario == 'tech') nlpScenarioId = 'tech_review';

    final nlpResult = OfflineNlpTutorEngine.processUserInput(
      text: trimmed,
      activeScenarioId: nlpScenarioId,
      currentTurn: _messages.length + 1,
    );

    Map<String, String>? correction;
    if (nlpResult.grammarCorrectionAr != null && nlpResult.correctedSentenceEn != null) {
      correction = {
        'original': trimmed,
        'corrected': nlpResult.correctedSentenceEn!,
        'note': nlpResult.grammarCorrectionAr!,
      };
    }

    Map<String, String>? bestPhrase;
    if (nlpResult.bestPhraseEn != null) {
      bestPhrase = {
        'en': nlpResult.bestPhraseEn!,
        'ar': nlpResult.bestPhraseAr ?? 'عبارة مقترحة للاستخدام الطبيعي.',
      };
    }

    setState(() {
      _messages.add({
        'sender': 'user',
        'textEn': trimmed,
        'textAr': null,
        'correction': null,
        'bestPhrase': null,
        'suggestions': null,
      });

      _messages.add({
        'sender': 'tutor',
        'textEn': nlpResult.responseTextEn,
        'textAr': nlpResult.responseTextAr,
        'correction': correction,
        'bestPhrase': bestPhrase,
        'suggestions': nlpResult.quickSuggestionsEn,
      });
    });

    Future.delayed(const Duration(milliseconds: 100), () {
      if (mounted && _scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final onboarding = ref.watch(onboardingProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: CustomTopBar(
        onMenuPressed: () {
          if (Navigator.of(context).canPop()) {
            Navigator.of(context).pop();
          } else {
            context.go('/home');
          }
        },
        onRefreshPressed: () {
          final current = _selectedScenario ?? onboarding.primaryHobby;
          _setScenario(current, customHobby: onboarding.customHobbyText);
        },
      ),
      body: SafeArea(
        child: Column(
          children: [
            // شريط المعلومات وإعادة المحادثة والتقرير
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              decoration: const BoxDecoration(
                color: AppColors.surface,
                border: Border(bottom: BorderSide(color: AppColors.border)),
              ),
              child: Row(
                children: [
                  const Icon(Icons.smart_toy_rounded, color: AppColors.primary, size: 20),
                  const SizedBox(width: 8),
                  const Expanded(
                    child: Text(
                      'المساعد الذكي للمحادثة (أوفلاين 100%)',
                      style: TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  TextButton.icon(
                    onPressed: () {
                      final current = _selectedScenario ?? onboarding.primaryHobby;
                      _setScenario(current, customHobby: onboarding.customHobbyText);
                    },
                    icon: const Icon(Icons.restart_alt_rounded, size: 16, color: AppColors.textSecondary),
                    label: const Text(
                      'إعادة',
                      style: TextStyle(fontSize: 11, color: AppColors.textSecondary),
                    ),
                  ),
                  const SizedBox(width: 4),
                  ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primaryTurquoiseGlow,
                      foregroundColor: AppColors.primary,
                      elevation: 0,
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                      minimumSize: Size.zero,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                        side: const BorderSide(color: AppColors.borderTurquoise),
                      ),
                    ),
                    onPressed: () => context.push('/report'),
                    icon: const Icon(Icons.analytics_rounded, size: 15),
                    label: const Text(
                      'التقرير',
                      style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold),
                    ),
                  ),
                ],
              ),
            ),

            // شريط السيناريوهات السبعة الأساسية + الهوايات
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              color: AppColors.background,
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    _buildScenarioChip('travel', '✈️ المطار والسفر'),
                    const SizedBox(width: 6),
                    _buildScenarioChip('hotel', '🏨 الفندق'),
                    const SizedBox(width: 6),
                    _buildScenarioChip('restaurant', '🍽️ المطعم'),
                    const SizedBox(width: 6),
                    _buildScenarioChip('shopping', '🛍️ التسوق'),
                    const SizedBox(width: 6),
                    _buildScenarioChip('business', '💼 مقابلة العمل'),
                    const SizedBox(width: 6),
                    _buildScenarioChip('introductions', '👋 التعارف'),
                    const SizedBox(width: 6),
                    _buildScenarioChip('directions', '🗺️ الاتجاهات'),
                    const SizedBox(width: 6),
                    _buildScenarioChip('football', '⚽ كرة القدم'),
                    const SizedBox(width: 6),
                    _buildScenarioChip('technology', '💻 التقنية'),
                  ],
                ),
              ),
            ),

            // قائمة رسائل المحادثة
            Expanded(
              child: ListView.separated(
                controller: _scrollController,
                padding: const EdgeInsets.all(16),
                itemCount: _messages.length,
                separatorBuilder: (_, __) => const SizedBox(height: 12),
                itemBuilder: (context, index) {
                  final msg = _messages[index];
                  final isUser = msg['sender'] == 'user';
                  final bestPhrase = msg['bestPhrase'] as Map<String, String>?;

                  return Align(
                    alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
                    child: Container(
                      constraints: BoxConstraints(
                        maxWidth: MediaQuery.of(context).size.width * 0.86,
                      ),
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: isUser ? AppColors.primaryTurquoiseGlow : AppColors.surface,
                        borderRadius: BorderRadius.only(
                          topLeft: const Radius.circular(18),
                          topRight: const Radius.circular(18),
                          bottomLeft: Radius.circular(isUser ? 18 : 4),
                          bottomRight: Radius.circular(isUser ? 4 : 18),
                        ),
                        border: Border.all(
                          color: isUser ? AppColors.primary : AppColors.border,
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(
                                isUser ? Icons.person_rounded : Icons.smart_toy_rounded,
                                color: AppColors.primary,
                                size: 15,
                              ),
                              const SizedBox(width: 6),
                              Text(
                                isUser ? 'أنت' : 'المساعد اللغوي',
                                style: const TextStyle(
                                  color: AppColors.primary,
                                  fontSize: 11,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const Spacer(),
                              if (!isUser && msg['textEn'] != null)
                                InkWell(
                                  onTap: () => _speakSafely(msg['textEn'] as String),
                                  borderRadius: BorderRadius.circular(12),
                                  child: const Padding(
                                    padding: EdgeInsets.all(4.0),
                                    child: Icon(Icons.volume_up_rounded, color: AppColors.primary, size: 18),
                                  ),
                                ),
                            ],
                          ),
                          const SizedBox(height: 6),

                          Directionality(
                            textDirection: TextDirection.ltr,
                            child: Text(
                              msg['textEn'] as String,
                              style: const TextStyle(
                                color: AppColors.textPrimary,
                                fontSize: 14,
                                fontFamily: AppTheme.fontFamilyEn,
                                fontWeight: FontWeight.w600,
                                height: 1.4,
                              ),
                            ),
                          ),

                          if (msg['textAr'] != null) ...[
                            const SizedBox(height: 6),
                            Text(
                              msg['textAr'] as String,
                              style: const TextStyle(
                                color: AppColors.textSecondary,
                                fontSize: 12,
                                height: 1.35,
                              ),
                            ),
                          ],

                          // تصحيح نحوي لطيف
                          if (msg['correction'] != null) ...[
                            const SizedBox(height: 10),
                            Container(
                              width: double.infinity,
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: AppColors.background,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(color: AppColors.accentAmber),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text(
                                    'ملاحظة نحوية لطيفة:',
                                    style: TextStyle(
                                      color: AppColors.accentAmber,
                                      fontSize: 11,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Directionality(
                                    textDirection: TextDirection.ltr,
                                    child: Text(
                                      'الصحيح: ${(msg['correction'] as Map)['corrected']}',
                                      style: const TextStyle(
                                        color: AppColors.primary,
                                        fontSize: 12,
                                        fontWeight: FontWeight.bold,
                                        fontFamily: AppTheme.fontFamilyEn,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    (msg['correction'] as Map)['note'] as String,
                                    style: const TextStyle(color: AppColors.textPrimary, fontSize: 11),
                                  ),
                                ],
                              ),
                            ),
                          ],

                          // اقتراح أفضل عبارة طبيعية
                          if (bestPhrase != null) ...[
                            const SizedBox(height: 8),
                            Container(
                              width: double.infinity,
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: AppColors.background,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(color: AppColors.borderTurquoise),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text(
                                    'أفضل عبارة مقترحة:',
                                    style: TextStyle(
                                      color: AppColors.primary,
                                      fontSize: 10,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Directionality(
                                    textDirection: TextDirection.ltr,
                                    child: Text(
                                      bestPhrase['en'] ?? '',
                                      style: const TextStyle(
                                        color: AppColors.textPrimary,
                                        fontSize: 12,
                                        fontWeight: FontWeight.bold,
                                        fontFamily: AppTheme.fontFamilyEn,
                                      ),
                                    ),
                                  ),
                                  Text(
                                    bestPhrase['ar'] ?? '',
                                    style: const TextStyle(color: AppColors.textSecondary, fontSize: 10),
                                  ),
                                ],
                              ),
                            ),
                          ],

                          // مقترحات الرد السريعة
                          if (msg['suggestions'] != null) ...[
                            const SizedBox(height: 10),
                            Wrap(
                              spacing: 6,
                              runSpacing: 6,
                              children: (msg['suggestions'] as List<String>).map((sug) {
                                return InkWell(
                                  onTap: () => _sendMessage(sug),
                                  borderRadius: BorderRadius.circular(10),
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                                    decoration: BoxDecoration(
                                      color: AppColors.background,
                                      borderRadius: BorderRadius.circular(10),
                                      border: Border.all(color: AppColors.border),
                                    ),
                                    child: Text(
                                      sug,
                                      style: const TextStyle(
                                        color: AppColors.textPrimary,
                                        fontSize: 11,
                                        fontFamily: AppTheme.fontFamilyEn,
                                      ),
                                    ),
                                  ),
                                );
                              }).toList(),
                            ),
                          ],
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),

            // حقل الإدخال الحر وإرسال الرسالة
            Container(
              padding: const EdgeInsets.all(12),
              decoration: const BoxDecoration(
                color: AppColors.surface,
                border: Border(top: BorderSide(color: AppColors.border)),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _textController,
                      style: const TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: 13,
                        fontFamily: AppTheme.fontFamilyEn,
                      ),
                      decoration: InputDecoration(
                        hintText: 'اكتب ردك بالإنجليزية أو اختر اقتراحاً...',
                        hintStyle: const TextStyle(color: AppColors.textSecondary, fontSize: 12),
                        filled: true,
                        fillColor: AppColors.background,
                        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                          borderSide: const BorderSide(color: AppColors.border),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                          borderSide: const BorderSide(color: AppColors.primary),
                        ),
                      ),
                      onSubmitted: _sendMessage,
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton(
                    onPressed: () => _sendMessage(_textController.text),
                    icon: const Icon(Icons.send_rounded, color: AppColors.background),
                    style: IconButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      padding: const EdgeInsets.all(12),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildScenarioChip(String id, String label) {
    final isSelected = _selectedScenario == id ||
        (_selectedScenario == 'cooking' && id == 'restaurant') ||
        (_selectedScenario == 'work' && id == 'business') ||
        (_selectedScenario == 'tech' && id == 'technology');
    return InkWell(
      onTap: () {
        final onboarding = ref.read(onboardingProvider);
        _setScenario(id, customHobby: onboarding.customHobbyText);
      },
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primary : AppColors.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: isSelected ? AppColors.primary : AppColors.border),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isSelected ? AppColors.background : AppColors.textPrimary,
            fontWeight: FontWeight.bold,
            fontSize: 11,
          ),
        ),
      ),
    );
  }
}
