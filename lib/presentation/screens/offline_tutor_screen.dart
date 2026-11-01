import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';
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

    // فحص تصحيح نحوي محلي (Rule-based grammar detection)
    Map<String, String>? correction;
    if (trimmed.toLowerCase().contains('i have 25 years') || trimmed.toLowerCase().contains('i have 20 years')) {
      correction = {
        'original': trimmed,
        'corrected': 'I am 25 years old.',
        'note': 'في الإنجليزية نستخدم فعل الكينونة (am) للعمر وليس فعل التملك (have).',
      };
    } else if (trimmed.toLowerCase().contains('he go to')) {
      correction = {
        'original': trimmed,
        'corrected': 'He goes to...',
        'note': 'مع الضمائر المفردة الغائبة (He/She/It) في المضارع البسيط يضاف s للفعل.',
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

      // رد محلي ذكي بحسب السياق
      String botEn = 'Thank you! I have checked your flight details. Would you like to check any bags today?';
      String botAr = 'شكراً لك! لقد تحققت من تفاصيل رحلتك. هل ترغب في شحن أي حقائب اليوم؟';
      List<String> nextSuggestions = [
        'Yes, I have one suitcase to check in.',
        'No, only this carry-on backpack.',
        'How much does extra luggage cost?',
      ];

      if (_messages.length > 3) {
        botEn = 'Everything is set! Here is your boarding pass. Gate 14 opens in 45 minutes. Have a pleasant flight!';
        botAr = 'كل شيء جاهز! إليك بطاقة صعود الطائرة. البوابة 14 تفتح خلال 45 دقيقة. رحلة ممتعة!';
        nextSuggestions = ['Thank you very much for your help!', 'Have a wonderful day!'];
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
            // شريط اختيار السيناريو
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              color: AppColors.surface,
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    _buildScenarioChip('airport', '✈️ في المطار'),
                    const SizedBox(width: 8),
                    _buildScenarioChip('hotel', '🏨 في الفندق'),
                    const SizedBox(width: 8),
                    _buildScenarioChip('restaurant', '🍽️ في المطعم'),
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
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(content: Text('تشغيل النطق الصوتي للرسالة أوفلاين')),
                                  );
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
