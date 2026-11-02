import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../core/theme/app_theme.dart';
import '../../core/services/offline_tts_service.dart';
import '../widgets/custom_top_bar.dart';

/// الشاشة 13: شاشة AI English Tutor
/// محاكي محادثات إنجليزية تفاعلية يعمل أوفلاين 100% بقواعد نحوية محلية
class OfflineTutorScreen extends StatefulWidget {
  const OfflineTutorScreen({super.key});

  @override
  State<OfflineTutorScreen> createState() => _OfflineTutorScreenState();
}

class _OfflineTutorScreenState extends State<OfflineTutorScreen> {
  final TextEditingController _textController = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  String _selectedScenario = 'airport';

  final List<Map<String, dynamic>> _messages = [
    {
      'sender': 'tutor',
      'textEn': 'Good morning! Welcome to the airline check-in counter. May I please see your passport and booking reference?',
      'textAr': 'صباح الخير! مرحباً بك في مكتب تسجيل الرحلات. هل يمكنني رؤية جواز سفرك ورمز الحجز؟',
      'correction': null,
      'suggestions': [
        'Good morning! Here is my passport and e-ticket.',
        'I would like to check in for my flight, please.',
        'Can I request a window seat, please?',
      ],
    },
  ];

  @override
  void dispose() {
    _textController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _sendMessage(String text) {
    if (text.trim().isEmpty) return;

    final trimmed = text.trim();
    _textController.clear();

    // فحص تصحيح نحوي محلي ذكي (Rule-based offline grammar detection)
    Map<String, String>? correction;
    final lower = trimmed.toLowerCase();
    if (lower.contains('i have 25 years') || lower.contains('i have 20 years') || lower.contains('i have 30 years')) {
      correction = {
        'original': trimmed,
        'corrected': 'I am ${RegExp(r'\d+').stringMatch(trimmed) ?? "25"} years old.',
        'note': 'في الإنجليزية نستخدم فعل الكينونة (am) للتعبير عن العمر وليس فعل التملك (have).',
      };
    } else if (lower.contains('he go to') || lower.contains('she go to')) {
      correction = {
        'original': trimmed,
        'corrected': trimmed.replaceAll(RegExp(r'go to', caseSensitive: false), 'goes to'),
        'note': 'مع الضمائر المفردة الغائبة (He/She/It) في زمن المضارع البسيط يضاف (es) للفعل go.',
      };
    } else if (lower.contains('i am agree') || lower.contains('i am agree with you')) {
      correction = {
        'original': trimmed,
        'corrected': trimmed.replaceAll(RegExp(r'i am agree', caseSensitive: false), 'I agree'),
        'note': 'agree فعل بحد ذاته، لذا نقول I agree مباشرة دون الحاجة لـ am.',
      };
    } else if (lower.contains('people is')) {
      correction = {
        'original': trimmed,
        'corrected': trimmed.replaceAll(RegExp(r'people is', caseSensitive: false), 'people are'),
        'note': 'people اسم جمع شاذ، فيأخذ فعل الجمع are وليس is.',
      };
    } else if (lower.contains('informations') || lower.contains('advices')) {
      correction = {
        'original': trimmed,
        'corrected': trimmed.replaceAll('informations', 'information').replaceAll('advices', 'advice'),
        'note': 'information و advice أسماء غير معدودة (Uncountable) لا تجمع بإضافة s.',
      };
    }

    setState(() {
      _messages.add({
        'sender': 'user',
        'textEn': trimmed,
        'textAr': null,
        'correction': null,
        'suggestions': null,
      });

      // ردود محلية غنية حسب السيناريو النشط
      String botEn = 'Thank you! I have checked your request.';
      String botAr = 'شكراً لك! لقد تحققت من طلبك.';
      List<String> nextSuggestions = [
        'Could you tell me more about this?',
        'Thank you for your assistance!',
      ];

      if (_selectedScenario == 'airport') {
        if (_messages.length <= 3) {
          botEn = 'I found your booking. Would you like to check any luggage today or only hand carry?';
          botAr = 'وجدت حجزك. هل ترغب في شحن أي حقائب سفر اليوم أم أمتعة يدوية فقط؟';
          nextSuggestions = [
            'Yes, I have one suitcase to check in.',
            'Only this backpack, please.',
            'Can I take a laptop bag inside the cabin?',
          ];
        } else {
          botEn = 'Everything is confirmed! Here is your boarding pass. Gate 18 opens at 14:30. Have a safe flight!';
          botAr = 'تم تأكيد كل شيء! إليك بطاقة صعود الطائرة. البوابة 18 تفتح عند الساعة 14:30. رحلة آمنة!';
          nextSuggestions = ['Thank you very much!', 'Have a nice day!'];
        }
      } else if (_selectedScenario == 'hotel') {
        if (_messages.length <= 3) {
          botEn = 'Welcome to the Grand Horizon Hotel. We have a deluxe double room reserved under your name. Breakfast is served from 7 to 10 AM.';
          botAr = 'مرحباً بك في فندق جراند هورايزون. لدينا غرفة مزدوجة فاخرة محجوزة باسمك. الإفطار يُقدم من 7 إلى 10 صباحاً.';
          nextSuggestions = [
            'What time is checkout tomorrow?',
            'Could I get the Wi-Fi password, please?',
            'Is room service available 24 hours?',
          ];
        } else {
          botEn = 'Here is your electronic room key for room 402 on the fourth floor. Elevators are to your right. Enjoy your stay!';
          botAr = 'إليك مفتاح غرفتك الإلكتروني للغرفة 402 في الطابق الرابع. المصاعد على يمينك. إقامة ممتعة!';
          nextSuggestions = ['Thank you, that is very helpful!', 'See you later!'];
        }
      } else if (_selectedScenario == 'football') {
        if (_messages.length <= 3) {
          botEn = 'Great match today! Our defense played very solid, but what do you think we need to improve for the next half?';
          botAr = 'مباراة رائعة اليوم! خط دفاعنا كان متماسكاً جداً، لكن ما الذي تعتقد أننا بحاجة لتحسينه في الشوط الثاني؟';
          nextSuggestions = [
            'We need to create more counter-attack chances.',
            'Our striker needs better passing from the midfield.',
            'We should press higher on their wingers.',
          ];
        } else {
          botEn = 'Agreed! If the midfielders keep possession and supply crosses to the penalty box, we will score for sure!';
          botAr = 'متفق تماماً! إذا حافظ لاعبو الوسط على الاستحواذ وأرسلوا عرضيات لمنطقة الجزاء سنسجل حتماً!';
          nextSuggestions = ['Let us win the three points!', 'Great tactical analysis!'];
        }
      } else if (_selectedScenario == 'tech') {
        if (_messages.length <= 3) {
          botEn = 'Hello engineer! I noticed a null pointer exception in the repository layer. How should we refactor the data flow?';
          botAr = 'أهلاً يا مهندس! لاحظت استثناء مؤشر فارغ في طبقة المستودع. كيف ينبغي أن نعيد هيكلة تدفق البيانات؟';
          nextSuggestions = [
            'We should add null safety checks and default fallbacks.',
            'Let us write unit tests for the edge cases first.',
            'We can cache the offline database queries.',
          ];
        } else {
          botEn = 'Spot on! Adding strict null checks and unit tests will make our offline database rock solid. Let us commit the code!';
          botAr = 'بالضبط! إضافة فحوصات الأمان واختبارات الوحدة ستجعل قاعدة البيانات المحلية متينة جداً. دعنا نعتمد الكود!';
          nextSuggestions = ['Commit and push changes!', 'Code review is approved.'];
        }
      } else {
        // interview
        if (_messages.length <= 3) {
          botEn = 'Welcome to the interview. Could you please briefly tell me about your background and strongest skills?';
          botAr = 'مرحباً بك في المقابلة. هل يمكنك إخباري باختصار عن خلفيتك وأقوى مهاراتك؟';
          nextSuggestions = [
            'I have three years of experience building reliable software.',
            'My greatest strength is problem-solving and self-learning.',
            'I am very committed to writing clean and maintainable code.',
          ];
        } else {
          botEn = 'Impressive! You articulate your strengths clearly. Do you have any questions for us regarding the position?';
          botAr = 'مبهر! أنت تعبر عن نقاط قوتك بوضوح. هل لديك أي أسئلة لنا بخصوص المنصب؟';
          nextSuggestions = [
            'What does a typical day look like in this role?',
            'What are the main growth opportunities in the team?',
          ];
        }
      }

      _messages.add({
        'sender': 'tutor',
        'textEn': botEn,
        'textAr': botAr,
        'correction': correction,
        'suggestions': nextSuggestions,
      });
    });

    Future.delayed(const Duration(milliseconds: 100), () {
      if (_scrollController.hasClients) {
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
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: CustomTopBar(
        onMenuPressed: () => Navigator.of(context).pop(),
        onRefreshPressed: () {},
      ),
      body: SafeArea(
        child: Column(
          children: [
            // شريط علوي مع زر عرض التقرير
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: const BoxDecoration(
                color: AppColors.surface,
                border: Border(bottom: BorderSide(color: AppColors.border)),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Row(
                    children: [
                      Icon(Icons.smart_toy_rounded, color: AppColors.primaryTurquoise, size: 20),
                      SizedBox(width: 8),
                      Text(
                        'المعلم الذكي (أوفلاين 100%)',
                        style: TextStyle(
                          color: AppColors.textWhite,
                          fontSize: 13,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primaryTurquoiseGlow,
                      foregroundColor: AppColors.primaryTurquoise,
                      elevation: 0,
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                        side: const BorderSide(color: AppColors.borderTurquoise),
                      ),
                    ),
                    onPressed: () {
                      context.push('/report');
                    },
                    icon: const Icon(Icons.analytics_rounded, size: 16),
                    label: const Text(
                      'عرض التقرير',
                      style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold),
                    ),
                  ),
                ],
              ),
            ),

            // شريط اختيار السيناريو
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              color: AppColors.surfaceLight,
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    _buildScenarioChip('airport', '✈️ في المطار'),
                    const SizedBox(width: 8),
                    _buildScenarioChip('hotel', '🏨 في الفندق'),
                    const SizedBox(width: 8),
                    _buildScenarioChip('football', '⚽ كرة القدم والتكتيك'),
                    const SizedBox(width: 8),
                    _buildScenarioChip('tech', '💻 التقنية والبرمجة'),
                    const SizedBox(width: 8),
                    _buildScenarioChip('interview', '💼 مقابلة عمل'),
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
                  final isTutor = msg['sender'] == 'tutor';

                  return Align(
                    alignment: isTutor ? Alignment.centerRight : Alignment.centerLeft,
                    child: Container(
                      constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.84),
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: isTutor ? AppColors.surface : AppColors.primaryTurquoiseGlow,
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(
                          color: isTutor ? AppColors.border : AppColors.primaryTurquoise.withOpacity(0.4),
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                isTutor ? '🤖 المعلم الذكي أوفلاين' : '👤 أنت',
                                style: TextStyle(
                                  color: isTutor ? AppColors.primaryTurquoise : AppColors.textWhite,
                                  fontSize: 11,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              IconButton(
                                constraints: const BoxConstraints(),
                                padding: EdgeInsets.zero,
                                onPressed: () {
                                  OfflineTtsService().speak(msg['textEn'] as String);
                                },
                                icon: const Icon(Icons.volume_up_rounded, color: AppColors.primaryTurquoise, size: 16),
                              ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          Text(
                            msg['textEn'] as String,
                            style: const TextStyle(
                              color: AppColors.textWhite,
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              fontFamily: 'Roboto',
                            ),
                          ),
                          if (msg['textAr'] != null) ...[
                            const SizedBox(height: 4),
                            Text(
                              msg['textAr'] as String,
                              style: const TextStyle(color: AppColors.textMuted, fontSize: 11),
                            ),
                          ],

                          // تنبيه التصحيح النحوي الفوري
                          if (msg['correction'] != null) ...[
                            const SizedBox(height: 8),
                            Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: const Color(0x22FFB703),
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(color: AppColors.accentAmber),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text('⚠️ تصحيح نحوي فوري:', style: TextStyle(color: AppColors.accentAmber, fontSize: 10, fontWeight: FontWeight.bold)),
                                  Text('الصحيح: ${(msg['correction'] as Map)['corrected']}', style: const TextStyle(color: AppColors.primaryTurquoise, fontSize: 11, fontWeight: FontWeight.bold, fontFamily: 'Roboto')),
                                  Text((msg['correction'] as Map)['note'], style: const TextStyle(color: AppColors.textWhite, fontSize: 10)),
                                ],
                              ),
                            ),
                          ],

                          // المقترحات السريعة
                          if (msg['suggestions'] != null) ...[
                            const SizedBox(height: 10),
                            Wrap(
                              spacing: 6,
                              runSpacing: 6,
                              children: (msg['suggestions'] as List<String>).map((sug) {
                                return InkWell(
                                  onTap: () => _sendMessage(sug),
                                  borderRadius: BorderRadius.circular(8),
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                    decoration: BoxDecoration(
                                      color: AppColors.background,
                                      borderRadius: BorderRadius.circular(8),
                                      border: Border.all(color: AppColors.border),
                                    ),
                                    child: Text(
                                      '"$sug"',
                                      style: const TextStyle(color: AppColors.textWhite, fontSize: 10, fontFamily: 'Roboto'),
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

            // حقل إدخال الرسالة
            Container(
              padding: const EdgeInsets.all(12),
              color: AppColors.surface,
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _textController,
                      style: const TextStyle(color: AppColors.textWhite, fontSize: 13, fontFamily: 'Roboto'),
                      decoration: InputDecoration(
                        hintText: 'اكتب بالإنجليزية أو اختر من الاقتراحات أعلاه...',
                        hintStyle: const TextStyle(color: AppColors.textSubtle, fontSize: 11),
                        filled: true,
                        fillColor: AppColors.background,
                        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                          borderSide: const BorderSide(color: AppColors.border),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                          borderSide: const BorderSide(color: AppColors.primaryTurquoise),
                        ),
                      ),
                      onSubmitted: _sendMessage,
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton(
                    onPressed: () => _sendMessage(_textController.text),
                    icon: const Icon(Icons.send_rounded, color: AppColors.primaryTurquoise),
                    style: IconButton.styleFrom(
                      backgroundColor: AppColors.background,
                      padding: const EdgeInsets.all(10),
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
    final isSelected = _selectedScenario == id;
    return InkWell(
      onTap: () {
        setState(() {
          _selectedScenario = id;
          _messages.clear();
          _messages.add({
            'sender': 'tutor',
            'textEn': 'Hello! Let us begin our role-play conversation in $label. How can I help you today?',
            'textAr': 'مرحباً! لنبدأ محادثة لعب الأدوار في $label. كيف يمكنني مساعدتك اليوم؟',
            'correction': null,
            'suggestions': ['Good day! Nice to meet you.', 'I am ready to practice!'],
          });
        });
      },
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primaryTurquoise : AppColors.background,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: isSelected ? AppColors.primaryTurquoise : AppColors.border),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isSelected ? const Color(0xFF090D16) : AppColors.textWhite,
            fontWeight: FontWeight.bold,
            fontSize: 11,
          ),
        ),
      ),
    );
  }
}
