import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../core/theme/app_theme.dart';
import '../../core/services/offline_tts_service.dart';
import '../widgets/custom_top_bar.dart';

/// الشاشة 9: شاشة الدرس التفاعلي (Lesson Screen)
/// تعرض المفردات الصوتية، العبارات السياقية، والمحادثة الثنائية
class LessonScreen extends StatefulWidget {
  final String titleAr;
  final String titleEn;
  final String level;
  final String hobby;

  const LessonScreen({
    super.key,
    this.titleAr = 'الوحدة 1: في المطار وإنهاء إجراءات السفر',
    this.titleEn = 'Unit 1: At the Airport & Check-in',
    this.level = 'A1',
    this.hobby = 'سفر وسياحة',
  });

  @override
  State<LessonScreen> createState() => _LessonScreenState();
}

class _LessonScreenState extends State<LessonScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  int _currentTabIndex = 0;

  final List<Map<String, String>> _vocabList = [
    {
      'word': 'Passport',
      'phonetic': '/ˈpɑːspɔːt/',
      'partOfSpeech': 'اسم (Noun)',
      'arabic': 'جواز السفر',
      'sentence': 'Please have your passport and boarding pass ready.',
      'sentenceAr': 'يرجى تجهيز جواز سفرك وبطاقة الصعود.',
    },
    {
      'word': 'Boarding Pass',
      'phonetic': '/ˈbɔːdɪŋ pɑːs/',
      'partOfSpeech': 'اسم مركب (Noun)',
      'arabic': 'بطاقة صعود الطائرة',
      'sentence': 'You need your boarding pass to pass through security.',
      'sentenceAr': 'تحتاج بطاقة الصعود للمرور عبر التفتيش الأمني.',
    },
    {
      'word': 'Luggage',
      'phonetic': '/ˈlʌɡɪdʒ/',
      'partOfSpeech': 'اسم غير معدود (Noun)',
      'arabic': 'أمتعة / حقائب السفر',
      'sentence': 'How many pieces of luggage do you want to check in?',
      'sentenceAr': 'كم قطعة أمتعة تود شحنها؟',
    },
    {
      'word': 'Gate',
      'phonetic': '/ɡeɪt/',
      'partOfSpeech': 'اسم (Noun)',
      'arabic': 'بوابة الصعود للطائرة',
      'sentence': 'Your flight departs from Gate 14 at 10:30.',
      'sentenceAr': 'رحلتك تغادر من البوابة رقم 14 في العاشرة والنصف.',
    },
  ];

  final List<Map<String, String>> _phrasesList = [
    {
      'phraseEn': 'Could I have a window seat, please?',
      'phraseAr': 'هل يمكنني الحصول على مقعد بجانب النافذة من فضلك؟',
      'tip': 'استخدم Could I have كأسلوب مؤدب لطلب ما ترغب به.',
    },
    {
      'phraseEn': 'Where is the baggage claim area?',
      'phraseAr': 'أين توجد منطقة استلام الأمتعة؟',
      'tip': 'Baggage claim هي المنطقة المخصصة لاستلام الحقائب بعد الهبوط.',
    },
  ];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _tabController.addListener(() {
      setState(() {
        _currentTabIndex = _tabController.index;
      });
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: CustomTopBar(
        onMenuPressed: () => Navigator.of(context).pop(),
        onRefreshPressed: () {},
      ),
      body: Column(
        children: [
          // رأس الدرس
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
            decoration: const BoxDecoration(
              color: AppColors.surface,
              border: Border(bottom: BorderSide(color: AppColors.border)),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                            decoration: BoxDecoration(
                              color: AppColors.primaryTurquoiseGlow,
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              '${widget.level} • ${widget.hobby}',
                              style: const TextStyle(
                                color: AppColors.primaryTurquoise,
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          const Text(
                            '15 دقيقة • يعمل دون إنترنت',
                            style: TextStyle(color: AppColors.textMuted, fontSize: 11),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(
                        widget.titleAr,
                        style: const TextStyle(
                          color: AppColors.textWhite,
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        widget.titleEn,
                        style: const TextStyle(
                          color: AppColors.textMuted,
                          fontSize: 12,
                          fontFamily: 'Roboto',
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // شريط التبويب الفرعي
          Container(
            color: AppColors.background,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: TabBar(
              controller: _tabController,
              indicatorColor: AppColors.primaryTurquoise,
              indicatorWeight: 3,
              labelColor: AppColors.primaryTurquoise,
              unselectedLabelColor: AppColors.textMuted,
              labelStyle: const TextStyle(fontWeight: FontWeight.bold, fontFamily: 'Cairo', fontSize: 13),
              tabs: const [
                Tab(text: 'المفردات (Vocab)'),
                Tab(text: 'العبارات (Phrases)'),
                Tab(text: 'المحادثة (Dialogue)'),
              ],
            ),
          ),

          // المحتوى المتغير للتبويب
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                _buildVocabTab(),
                _buildPhrasesTab(),
                _buildDialogueTab(),
              ],
            ),
          ),

          // زر الانتقال لاختبار الإتقان في الأسفل
          Container(
            padding: const EdgeInsets.all(16),
            decoration: const BoxDecoration(
              color: AppColors.surface,
              border: Border(top: BorderSide(color: AppColors.border)),
            ),
            child: SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primaryTurquoise,
                  foregroundColor: const Color(0xFF090D16),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                ),
                onPressed: () {
                  context.push('/mastery-quiz');
                },
                icon: const Icon(Icons.arrow_forward_rounded, size: 18),
                label: const Text(
                  'بدء اختبار إتقان الدرس',
                  style: TextStyle(fontWeight: FontWeight.w900, fontSize: 13),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildVocabTab() {
    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: _vocabList.length,
      separatorBuilder: (_, __) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        final item = _vocabList[index];
        return Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: AppColors.border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text(
                            item['word']!,
                            style: const TextStyle(
                              color: AppColors.textWhite,
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              fontFamily: 'Roboto',
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            item['partOfSpeech']!,
                            style: const TextStyle(color: AppColors.primaryTurquoise, fontSize: 10),
                          ),
                        ],
                      ),
                      Text(
                        item['phonetic']!,
                        style: const TextStyle(color: AppColors.textMuted, fontSize: 11, fontFamily: 'Roboto'),
                      ),
                    ],
                  ),
                  IconButton(
                    onPressed: () {
                      OfflineTtsService().speak(item['word']!);
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text('نطق "${item['word']}" أوفلاين'),
                          duration: const Duration(milliseconds: 1000),
                        ),
                      );
                    },
                    icon: const Icon(Icons.volume_up_rounded, color: AppColors.primaryTurquoise),
                    style: IconButton.styleFrom(backgroundColor: AppColors.background),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.background,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  item['arabic']!,
                  style: const TextStyle(color: AppColors.primaryTurquoise, fontWeight: FontWeight.bold, fontSize: 13),
                ),
              ),
              const SizedBox(height: 8),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: const Color(0xFF0E1624),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '"${item['sentence']!}"',
                      style: const TextStyle(color: AppColors.textWhite, fontSize: 12, fontFamily: 'Roboto'),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      item['sentenceAr']!,
                      style: const TextStyle(color: AppColors.textMuted, fontSize: 11),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildPhrasesTab() {
    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: _phrasesList.length,
      separatorBuilder: (_, __) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        final item = _phrasesList[index];
        return Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: AppColors.border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      item['phraseEn']!,
                      style: const TextStyle(
                        color: AppColors.textWhite,
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        fontFamily: 'Roboto',
                      ),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.volume_up_rounded, color: AppColors.primaryTurquoise, size: 20),
                    onPressed: () {
                      OfflineTtsService().speak(item['phraseEn']!);
                    },
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                item['phraseAr']!,
                style: const TextStyle(color: AppColors.primaryTurquoise, fontSize: 13, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: AppColors.background,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('💡 ', style: TextStyle(fontSize: 12)),
                    Expanded(
                      child: Text(
                        item['tip']!,
                        style: const TextStyle(color: AppColors.textMuted, fontSize: 11),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildDialogueTab() {
    final List<Map<String, String>> dialogLines = [
      {
        'speaker': 'Agent',
        'en': 'Good morning! Where are you flying today?',
        'ar': 'صباح الخير! إلى أين تسافر اليوم؟',
      },
      {
        'speaker': 'You',
        'en': 'Good morning! I am flying to London Heathrow.',
        'ar': 'صباح الخير! أنا مسافر إلى مطار هيثرو بلندن.',
      },
      {
        'speaker': 'Agent',
        'en': 'May I please have your passport and ticket?',
        'ar': 'هل يمكنني الحصول على جواز سفرك وتذكرتك من فضلك؟',
      },
      {
        'speaker': 'You',
        'en': 'Here you go. Could I have a window seat, please?',
        'ar': 'تفضل. هل يمكنني الحصول على مقعد بجوار النافذة من فضلك؟',
      },
      {
        'speaker': 'Agent',
        'en': 'Certainly! You are in seat 14A. Here is your boarding pass.',
        'ar': 'بكل تأكيد! مقعدك هو 14A. إليك بطاقة صعود الطائرة.',
      },
    ];

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: AppColors.primaryTurquoiseGlow,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppColors.borderTurquoise),
          ),
          child: const Row(
            children: [
              Icon(Icons.record_voice_over_rounded, color: AppColors.primaryTurquoise, size: 20),
              SizedBox(width: 8),
              Expanded(
                child: Text(
                  'استمع للمحادثة كاملة بصوت نقي يعمل محلياً دون اتصال',
                  style: TextStyle(color: AppColors.textWhite, fontSize: 11, fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        ...dialogLines.map((line) {
          final isUser = line['speaker'] == 'You';
          return Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: isUser ? const Color(0xFF142436) : AppColors.surface,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: isUser ? AppColors.primaryTurquoise.withOpacity(0.4) : AppColors.border,
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        isUser ? 'أنت (You)' : 'موظف الطيران (Airport Agent)',
                        style: TextStyle(
                          color: isUser ? AppColors.primaryTurquoise : AppColors.textMuted,
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.volume_up_rounded, color: AppColors.primaryTurquoise, size: 18),
                        onPressed: () {
                          OfflineTtsService().speak(line['en']!);
                        },
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    line['en']!,
                    style: const TextStyle(
                      color: AppColors.textWhite,
                      fontSize: 13,
                      fontFamily: 'Roboto',
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    line['ar']!,
                    style: const TextStyle(color: AppColors.textMuted, fontSize: 11),
                  ),
                ],
              ),
            ),
          );
        }),
      ],
    );
  }
}
