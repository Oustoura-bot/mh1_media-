import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/theme/app_theme.dart';
import '../../core/services/offline_tts_service.dart';
import '../providers/onboarding_provider.dart';
import '../widgets/custom_top_bar.dart';

/// الشاشة 13: شاشة AI English Tutor
/// محاكي محادثات إنجليزية تفاعلية يعمل أوفلاين 100% متكيف مع هواية المستخدم
class OfflineTutorScreen extends ConsumerStatefulWidget {
  const OfflineTutorScreen({super.key});

  @override
  ConsumerState<OfflineTutorScreen> createState() => _OfflineTutorScreenState();
}

class _OfflineTutorScreenState extends ConsumerState<OfflineTutorScreen> {
  final TextEditingController _textController = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  String? _selectedScenario;
  final List<Map<String, dynamic>> _messages = [];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _initDefaultScenario();
    });
  }

  void _initDefaultScenario() {
    final onboarding = ref.read(onboardingProvider);
    final hobby = onboarding.primaryHobby;
    _setScenario(hobby, customHobby: onboarding.customHobbyText);
  }

  void _setScenario(String scenarioId, {String customHobby = ''}) {
    setState(() {
      _selectedScenario = scenarioId;
      _messages.clear();

      Map<String, dynamic> initialMessage;
      switch (scenarioId) {
        case 'football':
          initialMessage = {
            'sender': 'tutor',
            'textEn': 'Coach says: Great tactical performance in the first half! What strategy should we focus on to secure the three points?',
            'textAr': 'يقول المدرب: أداء تكتيكي رائع في الشوط الأول! ما هي الاستراتيجية التي يجب التركيز عليها لضمان النقاط الثلاث؟',
            'correction': null,
            'suggestions': [
              'We should press higher on their defense.',
              'Our midfielders need to control the tempo.',
              'Let us rely on quick counter-attacks.',
            ],
          };
          break;
        case 'technology':
          initialMessage = {
            'sender': 'tutor',
            'textEn': 'Lead Architect: Welcome to the code review! We found an issue with database concurrency in the offline cache. How should we refactor it?',
            'textAr': 'كبير المهندسين: مرحباً بك في مراجعة الكود! وجدنا مشكلة في التزامن بقاعدة البيانات المؤقتة دون إنترنت. كيف ينبغي إعادة هيكلتها؟',
            'correction': null,
            'suggestions': [
              'We can use an offline SQLite lock transaction.',
              'Let us write unit tests for edge cases first.',
              'I will optimize the asynchronous queries.',
            ],
          };
          break;
        case 'cooking':
          initialMessage = {
            'sender': 'tutor',
            'textEn': 'Head Chef: Welcome to the kitchen! We are preparing the signature dish for tonight. How should we season the ingredients?',
            'textAr': 'كبير الطهاة: مرحباً بك في المطبخ! نحن نعد الطبق الرئيسي الليلة. كيف ينبغي تتبيل المكونات؟',
            'correction': null,
            'suggestions': [
              'We should add a pinch of sea salt and black pepper.',
              'Let us marinate the meat for two hours first.',
              'I will simmer the sauce on low heat.',
            ],
          };
          break;
        case 'cinema':
          initialMessage = {
            'sender': 'tutor',
            'textEn': 'Film Critic: Welcome to our movie podcast! What did you think of the director’s visual storytelling and the cinematography in that film?',
            'textAr': 'ناقد سينمائي: مرحباً بك في بودكاست السينما! ما رأيك في السرد البصري للمخرج والتصوير السينمائي في هذا الفيلم؟',
            'correction': null,
            'suggestions': [
              'The cinematography and lighting were breathtaking.',
              'The plot twist at the climax was totally unexpected.',
              'The lead actor gave an Oscar-worthy performance.',
            ],
          };
          break;
        case 'gaming':
          initialMessage = {
            'sender': 'tutor',
            'textEn': 'Squad Leader: Team, the championship finals match starts in 2 minutes! Are your keybinds ready and what is our drop zone?',
            'textAr': 'قائد الفريق: يا شباب، نهائي البطولة يبدأ خلال دقيقتين! هل أزرار التحكم جاهزة وما هي منطقة هبوطنا؟',
            'correction': null,
            'suggestions': [
              'My ping is low and my headset is ready.',
              'Let us take high ground and secure loot early.',
              'Watch my back while I heal!',
            ],
          };
          break;
        case 'business':
          initialMessage = {
            'sender': 'tutor',
            'textEn': 'Managing Partner: Good morning! We are pitching our project to international investors this afternoon. How should we present our value proposition?',
            'textAr': 'الشريك الإداري: صباح الخير! سنعرض مشروعنا على مستثمرين دوليين هذا المساء. كيف ينبغي أن نقدم القيمة الفريدة للمشروع؟',
            'correction': null,
            'suggestions': [
              'We should highlight our solid return on investment.',
              'Let us demonstrate our scalable offline architecture.',
              'I have prepared a concise 5-minute presentation.',
            ],
          };
          break;
        case 'fitness':
          initialMessage = {
            'sender': 'tutor',
            'textEn': 'Fitness Coach: Good morning! Today is high-intensity strength day. Have you stretched properly and how many reps are we aiming for?',
            'textAr': 'مدرب اللياقة: صباح الخير! اليوم مخصص لتمارين القوة عالية الشدة. هل قمت بالإحماء وكم تكراراً نستهدف؟',
            'correction': null,
            'suggestions': [
              'I am warmed up and ready for 4 sets of 12 reps.',
              'Let us focus on proper lifting form and posture.',
              'I will track my protein and hydration today.',
            ],
          };
          break;
        case 'custom':
          initialMessage = {
            'sender': 'tutor',
            'textEn': 'Tutor: Welcome! I am excited to practice English with you in your passion: ${customHobby.isNotEmpty ? customHobby : "your favorite interest"}. What would you like to discuss today?',
            'textAr': 'المعلم: مرحباً بك! أنا متحمس لممارسة الإنجليزية معك في شغفك المفضل. ما الذي ترغب بالتحدث عنه اليوم؟',
            'correction': null,
            'suggestions': [
              'I want to learn essential vocabulary for my hobby.',
              'Can you ask me a question about this topic?',
              'Let us practice a realistic conversation.',
            ],
          };
          break;
        case 'travel':
        default:
          initialMessage = {
            'sender': 'tutor',
            'textEn': 'Airline Agent: Good morning! Welcome to the airport check-in counter. May I please inspect your passport and booking reference?',
            'textAr': 'موظف الطيران: صباح الخير! مرحباً بك في مكتب تسجيل الرحلات. هل يمكنني فحص جواز سفرك ورمز الحجز؟',
            'correction': null,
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

      // ردود محلية غنية وفورية حسب الهواية والسيناريو دون إنترنت
      String botEn;
      String botAr;
      List<String> nextSuggestions;

      final scenario = _selectedScenario ?? 'travel';
      if (scenario == 'football') {
        if (_messages.length <= 3) {
          botEn = 'Spot on analysis! If our wingers deliver accurate crosses into the penalty box, our striker will score for sure.';
          botAr = 'تحليل دقيق في الصميم! إذا أرسل الأجنحة عرضيات دقيقة داخل منطقة الجزاء سيسجل مهاجمنا حتماً.';
          nextSuggestions = [
            'Let us defend with high intensity!',
            'What about substitutions for the second half?',
          ];
        } else {
          botEn = 'Final whistle blows! That was a 2-1 victory. Fantastic teamwork and tactical discipline today!';
          botAr = 'صافرة النهاية تنطلق! فوز ثمين 2-1. عمل جماعي وانضباط تكتيكي رائع اليوم!';
          nextSuggestions = ['Three points secured!', 'Onto the next match!'];
        }
      } else if (scenario == 'technology') {
        if (_messages.length <= 3) {
          botEn = 'Excellent approach. Applying atomic transactions in SQLite prevents race conditions during offline data sync.';
          botAr = 'نهج ممتاز. تطبيق المعاملات الذرية في SQLite يمنع تعارض البيانات أثناء المزامنة أوفلاين.';
          nextSuggestions = [
            'We will run benchmark tests.',
            'The code is clean and passes all linter checks.',
          ];
        } else {
          botEn = 'All tests passed with 100% coverage. Pull request merged to main branch. Great engineering collaboration!';
          botAr = 'اجتازت جميع الاختبارات بنسبة تغطية 100%. تم دمج طلب السحب في الفرع الرئيسي بنجاح!';
          nextSuggestions = ['Deployment completed!', 'Ready for production!'];
        }
      } else if (scenario == 'cooking') {
        if (_messages.length <= 3) {
          botEn = 'Perfect technique! Letting the flavors blend slowly enhances the aroma and texture of the dish.';
          botAr = 'تقنية مثالية! ترك النكهات تمتزج ببطء يعزز الرائحة وقوام الطبق.';
          nextSuggestions = [
            'Garnish with fresh herbs before serving.',
            'The presentation looks mouth-watering!',
          ];
        } else {
          botEn = 'The customers loved the meal! Five-star reviews across the board. You have genuine culinary talent!';
          botAr = 'نال الطبق إعجاب الزبائن بشدة! تقييمات 5 نجوم. لديك موهبة طهي أصيلة!';
          nextSuggestions = ['Bon appétit!', 'Ready for the next recipe!'];
        }
      } else if (scenario == 'cinema') {
        if (_messages.length <= 3) {
          botEn = 'I completely agree. The director’s use of natural lighting created an immersive and emotional atmosphere.';
          botAr = 'أتفق معك تماماً. استخدام المخرج للإضاءة الطبيعية خلق أجواء غامرة ومؤثرة عاطفياً.';
          nextSuggestions = [
            'The musical score added so much tension.',
            'The climax left everyone speechless.',
          ];
        } else {
          botEn = 'This film will certainly go down as a modern classic. Outstanding critique and conversation!';
          botAr = 'هذا العمل سيُصنف بالتأكيد كأحد الكلاسيكيات الحديثة. نقاش ونقد سينمائي راقٍ جداً!';
          nextSuggestions = ['Can not wait for the sequel!', 'Great cinematic discussion!'];
        }
      } else if (scenario == 'gaming') {
        if (_messages.length <= 3) {
          botEn = 'Enemy squad spotted at 180 degrees south! Maintain cover and synchronize your abilities now!';
          botAr = 'تم رصد فرقة العدو عند زاوية 180 جنوباً! حافظ على الساتر ونسق قدراتك الآن!';
          nextSuggestions = [
            'I am reloading and providing cover fire!',
            'Flanking them from the left flank!',
          ];
        } else {
          botEn = 'Victory Royale! Champion title secured! That was incredible coordination under pressure!';
          botAr = 'انتصار ساحق! تم حسم لقب البطولة! كان تنسيقاً رائعاً تحت الضغط!';
          nextSuggestions = ['GG well played!', 'Rank up achieved!'];
        }
      } else if (scenario == 'business') {
        if (_messages.length <= 3) {
          botEn = 'The investors are nodding in agreement. Emphasizing predictable unit economics and market growth was key.';
          botAr = 'المستثمرون يومئون بالموافقة. التركيز على اقتصاديات الوحدة ونمو السوق كان عاملاً حاسماً.';
          nextSuggestions = [
            'Our competitive advantage is unique.',
            'We are ready to execute our roadmap.',
          ];
        } else {
          botEn = 'Term sheet signed! They committed full seed funding. Congratulations on closing the strategic deal!';
          botAr = 'تم توقيع وثيقة الشروط! التزموا بتمويل الجولة كاملة. تهانينا على إتمام الصفقة الاستراتيجية!';
          nextSuggestions = ['Onward and upward!', 'Excited for next quarter!'];
        }
      } else if (scenario == 'fitness') {
        if (_messages.length <= 3) {
          botEn = 'Keep your back straight and breathe out during the contraction. Consistent form builds strength safely.';
          botAr = 'حافظ على استقامة ظهرك وازفر أثناء الانقباض العضلي. الأداء السليم يبني القوة بأمان.';
          nextSuggestions = [
            'Last rep was clean and strong!',
            'Taking a 60-second rest before set two.',
          ];
        } else {
          botEn = 'Workout crushed! You burned 450 calories and set a new personal record. Don’t forget post-workout protein!';
          botAr = 'أكملت التمرين بنجاح باهر! حرقت 450 سعرة وحققت رقماً قياسياً جديداً. لا تنسَ بروتين الاستشفاء!';
          nextSuggestions = ['Feeling energized!', 'Rest and recover for tomorrow!'];
        }
      } else {
        // travel
        if (_messages.length <= 3) {
          botEn = 'Everything checks out! Would you prefer an aisle seat or a window seat near the front of the plane?';
          botAr = 'كل البيانات سليمة! هل تفضل مقعداً بجانب الممر أم مقعداً بجانب النافذة قرب مقدمة الطائرة؟';
          nextSuggestions = [
            'A window seat, please.',
            'An aisle seat would be ideal.',
            'Is there any extra legroom available?',
          ];
        } else {
          botEn = 'Here is your boarding pass. Gate 18 is now boarding. Have a pleasant flight and enjoy your trip!';
          botAr = 'إليك بطاقة الصعود للطائرة. الصعود جارٍ الآن عند البوابة 18. رحلة سعيدة واستمتع برحلتك!';
          nextSuggestions = ['Thank you so much!', 'Have a great day!'];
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

    // تمرير القائمة لأسفل تلقائياً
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
    final onboarding = ref.watch(onboardingProvider);
    final activeHobbyKey = _selectedScenario ?? onboarding.primaryHobby;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: CustomTopBar(
        onMenuPressed: () => Navigator.of(context).pop(),
        onRefreshPressed: () {
          _initDefaultScenario();
        },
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

            // شريط اختيار السيناريو متكيف مع جميع الهوايات
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              color: AppColors.surfaceLight,
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    _buildScenarioChip('travel', '✈️ السفر والمطارات'),
                    const SizedBox(width: 6),
                    _buildScenarioChip('football', '⚽ كرة القدم والتكتيك'),
                    const SizedBox(width: 6),
                    _buildScenarioChip('technology', '💻 التقنية والبرمجة'),
                    const SizedBox(width: 6),
                    _buildScenarioChip('cooking', '🍳 الطبخ والمأكولات'),
                    const SizedBox(width: 6),
                    _buildScenarioChip('cinema', '🎬 السينما والأفلام'),
                    const SizedBox(width: 6),
                    _buildScenarioChip('gaming', '🎮 ألعاب الفيديو'),
                    const SizedBox(width: 6),
                    _buildScenarioChip('business', '💼 الأعمال والوظيفة'),
                    const SizedBox(width: 6),
                    _buildScenarioChip('fitness', '🏋️‍♂️ اللياقة والجيم'),
                    const SizedBox(width: 6),
                    _buildScenarioChip('custom', '✨ هواية خاصة'),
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

                  return Align(
                    alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
                    child: Container(
                      constraints: BoxConstraints(
                        maxWidth: MediaQuery.of(context).size.width * 0.85,
                      ),
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: isUser ? const Color(0xFF142436) : AppColors.surface,
                        borderRadius: BorderRadius.only(
                          topLeft: const Radius.circular(16),
                          topRight: const Radius.circular(16),
                          bottomLeft: Radius.circular(isUser ? 16 : 4),
                          bottomRight: Radius.circular(isUser ? 4 : 16),
                        ),
                        border: Border.all(
                          color: isUser ? AppColors.primaryTurquoise : AppColors.border,
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // صف رأس الفقاعة
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                isUser ? Icons.person_rounded : Icons.smart_toy_rounded,
                                color: isUser ? AppColors.primaryTurquoise : AppColors.accentTeal,
                                size: 14,
                              ),
                              const SizedBox(width: 6),
                              Text(
                                isUser ? 'أنت' : 'AI Tutor',
                                style: TextStyle(
                                  color: isUser ? AppColors.primaryTurquoise : AppColors.accentTeal,
                                  fontSize: 10,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const Spacer(),
                              if (!isUser && msg['textEn'] != null)
                                InkWell(
                                  onTap: () => OfflineTtsService().speak(msg['textEn'] as String),
                                  borderRadius: BorderRadius.circular(12),
                                  child: const Padding(
                                    padding: EdgeInsets.all(4.0),
                                    child: Icon(Icons.volume_up_rounded, color: AppColors.primaryTurquoise, size: 16),
                                  ),
                                ),
                            ],
                          ),
                          const SizedBox(height: 6),

                          // النص الإنجليزي
                          Text(
                            msg['textEn'] as String,
                            style: const TextStyle(
                              color: AppColors.textWhite,
                              fontSize: 14,
                              fontFamily: 'Roboto',
                              fontWeight: FontWeight.w500,
                              height: 1.4,
                            ),
                          ),

                          // الترجمة العربية للـ Tutor
                          if (msg['textAr'] != null) ...[
                            const SizedBox(height: 4),
                            Text(
                              msg['textAr'] as String,
                              style: const TextStyle(
                                color: AppColors.textMuted,
                                fontSize: 11,
                                height: 1.3,
                              ),
                            ),
                          ],

                          // التنبيه النحوي الذكي الفوري إن وجد خطأ
                          if (msg['correction'] != null) ...[
                            const SizedBox(height: 8),
                            Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: const Color(0xFF23180D),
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
                  const SizedBox(width: 6),
                  IconButton(
                    onPressed: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('الميكروفون الصوتي نشط: تحدث بالإنجليزية بوضوح أو اختر من الاقتراحات السريعة.'),
                          backgroundColor: AppColors.surfaceModal,
                          duration: Duration(seconds: 2),
                        ),
                      );
                    },
                    icon: const Icon(Icons.mic_rounded, color: AppColors.primaryTurquoise),
                    style: IconButton.styleFrom(
                      backgroundColor: AppColors.background,
                      padding: const EdgeInsets.all(10),
                    ),
                  ),
                  const SizedBox(width: 6),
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
        final onboarding = ref.read(onboardingProvider);
        _setScenario(id, customHobby: onboarding.customHobbyText);
      },
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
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
