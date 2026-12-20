import 'package:flutter/material.dart';
import '../../data/datasources/local/content/comprehensive_curriculum_data.dart';

/// نموذج بيانات الدرس المخصص وفق الهواية
class HobbyLessonContent {
  final String hobbyKey;
  final String hobbyTitleAr;
  final String hobbyTitleEn;
  final IconData hobbyIcon;
  final String unitTitleAr;
  final String unitTitleEn;
  final String summaryAr;

  /// هدف الدرس: شنو خاص المتعلم يولي قادر يدير من بعد الدرس.
  final String objectiveAr;

  /// ملاحظة على المستوى: مثلا C1 فهاد التطبيق تمهيدي ماشي تغطية كاملة.
  final String levelNoteAr;

  /// المفردات الأساسية اللي كتتعلم فالجلسة.
  final List<Map<String, String>> vocabList;

  /// كلمات زايدة على الدرس: ما كيتفرضش حفظها دابا.
  final List<Map<String, String>> expansionVocabList;
  final List<Map<String, String>> phrasesList;
  final List<Map<String, String>> dialogueLines;
  final List<Map<String, String>> flashcards;
  final List<Map<String, String>> listeningSamples;
  final List<Map<String, dynamic>> masteryQuestions;
  final String tutorScenarioId;
  final String tutorScenarioTitleAr;
  final String tutorGreetingEn;
  final String tutorGreetingAr;
  final List<String> tutorSuggestions;

  const HobbyLessonContent({
    required this.hobbyKey,
    required this.hobbyTitleAr,
    required this.hobbyTitleEn,
    required this.hobbyIcon,
    required this.unitTitleAr,
    required this.unitTitleEn,
    required this.summaryAr,
    this.objectiveAr = '',
    this.levelNoteAr = '',
    required this.vocabList,
    this.expansionVocabList = const [],
    required this.phrasesList,
    required this.dialogueLines,
    required this.flashcards,
    required this.listeningSamples,
    required this.masteryQuestions,
    required this.tutorScenarioId,
    required this.tutorScenarioTitleAr,
    required this.tutorGreetingEn,
    required this.tutorGreetingAr,
    required this.tutorSuggestions,
  });
}

/// خدمة توليد المنهج المخصص للهوايات (Curriculum Service)
/// تضمن عمل التطبيق بنسبة 100% بالهواية التي يختارها المستخدم أوفلاين
class CurriculumService {
  /// قائمة الهوايات الشاملة المتاحة في التطبيق
  static final List<Map<String, dynamic>> allAvailableHobbies = [
    {
      'key': 'travel',
      'title': 'السفر والسياحة',
      'sub': 'المطار، الفندق، التذاكر، والمدن العالمية',
      'icon': Icons.flight_rounded,
    },
    {
      'key': 'football',
      'title': 'كرة القدم والرياضة',
      'sub': 'الملعب، التكتيك، أهداف المباريات، وتحليل الفرق',
      'icon': Icons.sports_soccer_rounded,
    },
    {
      'key': 'technology',
      'title': 'التقنية والبرمجة والذكاء الاصطناعي',
      'sub': 'الأكواد، هندسة البرمجيات، التطبيقات، والإنترنت',
      'icon': Icons.terminal_rounded,
    },
    {
      'key': 'cooking',
      'title': 'الطبخ والمأكولات والمطاعم',
      'sub': 'الوصفات، المكونات، أدوات المطبخ، وطلب الطعام في المطعم',
      'icon': Icons.restaurant_menu_rounded,
    },
    {
      'key': 'cinema',
      'title': 'السينما والأفلام والمسلسلات',
      'sub': 'الحبكة، الممثلون، السيناريو، مراجعة وتقييم الأفلام العالمية',
      'icon': Icons.movie_filter_rounded,
    },
    {
      'key': 'gaming',
      'title': 'ألعاب الفيديو والجيمينج',
      'sub': 'الاستراتيجية، بطولات الإي سبورتس، الشخصيات، والبث المباشر',
      'icon': Icons.sports_esports_rounded,
    },
    {
      'key': 'business',
      'title': 'ريادة الأعمال والوظيفة والعمل الحر',
      'sub': 'المفاوضات، الاجتماعات، العقود، والفرص المهنية',
      'icon': Icons.business_center_rounded,
    },
    {
      'key': 'fitness',
      'title': 'اللياقة البدنية والجيم والصحة',
      'sub': 'التمارين، التغذية الرياضية، العضلات، وبناء العادات الصحية',
      'icon': Icons.fitness_center_rounded,
    },
  ];

  /// تحويل درس من المنهج الشامل (ComprehensiveCurriculumData) إلى نموذج
  /// المحتوى الذي تعرضه شاشة الدرس، حتى يعرض الدرس المختار عنوانه ومحتواه
  /// الحقيقيين بدل وحدة الهواية الافتراضية.
  static Map<String, String> _vocabMap(Map<String, String> w, String topicKey) => {
        'id': w['id'] ?? '',
        'topicKey': topicKey,
        'word': w['en'] ?? '',
        'arabic': w['ar'] ?? '',
        'phonetic': w['phonetic'] ?? '',
        'partOfSpeech': w['partOfSpeech'] ?? '',
        'sentence': w['example'] ?? '',
        'sentenceAr': w['exampleAr'] ?? '',
      };

  static HobbyLessonContent contentFromLesson(CurriculumLessonData lesson) {
    const topicIcons = <String, IconData>{
      'travel': Icons.flight_rounded,
      'football': Icons.sports_soccer_rounded,
      'tech': Icons.code_rounded,
      'work': Icons.business_center_rounded,
      'study': Icons.school_rounded,
      'restaurant': Icons.restaurant_rounded,
      'hotel': Icons.hotel_rounded,
      'shopping': Icons.shopping_bag_rounded,
      'health': Icons.fitness_center_rounded,
      'daily_life': Icons.home_rounded,
      'basics': Icons.auto_stories_rounded,
    };
    return HobbyLessonContent(
      hobbyKey: lesson.topicKey,
      hobbyTitleAr: lesson.topicNameAr,
      hobbyTitleEn: lesson.topicNameEn,
      hobbyIcon: topicIcons[lesson.topicKey] ?? Icons.menu_book_rounded,
      unitTitleAr: lesson.titleAr,
      unitTitleEn: lesson.titleEn,
      summaryAr: lesson.summaryAr,
      objectiveAr: lesson.objectiveAr,
      levelNoteAr: lesson.cefrLevel == 'C1'
          ? 'C1 فهاد التطبيق تمهيدي: 4 دروس فقط باش تدي فكرة على المستوى، ماشي تغطية كاملة.'
          : '',
      vocabList: [
        for (final w in lesson.vocabulary.take(lesson.coreWordCount))
          _vocabMap(w, lesson.topicKey),
      ],
      expansionVocabList: [
        for (final w in lesson.vocabulary.skip(lesson.coreWordCount))
          _vocabMap(w, lesson.topicKey),
      ],
      phrasesList: [
        for (final p in lesson.phrases)
          {
            'phraseEn': p['en'] ?? '',
            'phraseAr': p['ar'] ?? '',
            'tip': p['tip'] ?? '',
          },
      ],
      dialogueLines: lesson.dialogue,
      flashcards: const [],
      listeningSamples: const [],
      masteryQuestions: lesson.exercises,
      tutorScenarioId: lesson.topicKey,
      tutorScenarioTitleAr: lesson.topicNameAr,
      tutorGreetingEn: '',
      tutorGreetingAr: '',
      tutorSuggestions: const [],
    );
  }

  /// جلب المحتوى التعليمي الكامل المخصص للهواية المختارة
  static HobbyLessonContent getContentForHobby(String hobbyKey, {String customHobbyText = ''}) {
    switch (hobbyKey.toLowerCase()) {
      case 'football':
        return _getFootballContent();
      case 'technology':
      case 'tech':
        return _getTechnologyContent();
      case 'cooking':
        return _getCookingContent();
      case 'cinema':
      case 'movies':
        return _getCinemaContent();
      case 'gaming':
        return _getGamingContent();
      case 'business':
        return _getBusinessContent();
      case 'fitness':
      case 'gym':
        return _getFitnessContent();
      case 'custom':
        return _getCustomContent(customHobbyText);
      case 'travel':
      default:
        return _getTravelContent();
    }
  }

  // -----------------------------------------------------------------
  // 1. محتوى السفر والسياحة (Travel & Tourism)
  // -----------------------------------------------------------------
  static HobbyLessonContent _getTravelContent() {
    return const HobbyLessonContent(
      hobbyKey: 'travel',
      hobbyTitleAr: 'السفر والسياحة',
      hobbyTitleEn: 'Travel & Tourism',
      hobbyIcon: Icons.flight_rounded,
      unitTitleAr: 'في المطار: إنهاء إجراءات السفر والصعود',
      unitTitleEn: 'At the Airport: Check-in & Boarding Pass',
      summaryAr: 'تعلم أهم 8 كلمات سياحية وعبارات الطيران للتعامل بثقة داخل المطارات الدولية ومكاتب الحجز.',
      vocabList: [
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
        {
          'word': 'Flight',
          'phonetic': '/flaɪt/',
          'partOfSpeech': 'اسم (Noun)',
          'arabic': 'رحلة جوية',
          'sentence': 'Have a safe flight to London!',
          'sentenceAr': 'أتمنى لك رحلة طيران آمنة إلى لندن!',
        },
        {
          'word': 'Window Seat',
          'phonetic': '/ˈwɪndəʊ siːt/',
          'partOfSpeech': 'اسم مركب (Noun)',
          'arabic': 'مقعد بجانب النافذة',
          'sentence': 'I always prefer a window seat to enjoy the view.',
          'sentenceAr': 'أفضل دائماً مقعد النافذة للاستمتاع بالمنظر.',
        },
        {
          'word': 'Customs',
          'phonetic': '/ˈkʌstəmz/',
          'partOfSpeech': 'اسم (Noun)',
          'arabic': 'الجمارك وتفتيش الحدود',
          'sentence': 'We had to declare our items at airport customs.',
          'sentenceAr': 'كان علينا الإفصاح عن مقتنياتنا في جمارك المطار.',
        },
        {
          'word': 'Departure',
          'phonetic': '/dɪˈpɑːtʃə/',
          'partOfSpeech': 'اسم (Noun)',
          'arabic': 'المغادرة والإقلاع',
          'sentence': 'The departure lounge is located on the second floor.',
          'sentenceAr': 'صالة المغادرة تقع في الطابق الثاني.',
        },
      ],
      phrasesList: [
        {
          'phraseEn': 'Could I have a window seat, please?',
          'phraseAr': 'هل يمكنني الحصول على مقعد بجانب النافذة من فضلك؟',
          'tip': 'استخدم Could I have كأسلوب مؤدب لطلب ما ترغب به في الطيران.',
        },
        {
          'phraseEn': 'Where is the baggage claim area?',
          'phraseAr': 'أين توجد منطقة استلام الأمتعة؟',
          'tip': 'baggage claim تعني مكان استلام الحقائب بعد هبوط الطائرة.',
        },
        {
          'phraseEn': 'Is this the final boarding call for flight BA102?',
          'phraseAr': 'هل هذا هو النداء الأخير لصعود الرحلة BA102؟',
          'tip': 'final boarding call هو النداء التحذيري الأخير قبل إغلاق بوابة الطائرة.',
        },
        {
          'phraseEn': 'I have a connecting flight to Frankfurt.',
          'phraseAr': 'لدي رحلة مواصلة (ترانزيت) إلى فرانكفورت.',
          'tip': 'connecting flight تعني رحلة الترانزيت المحطة التالية.',
        },
        {
          'phraseEn': 'How much is the fee for excess baggage?',
          'phraseAr': 'كم تبلغ رسوم الوزن الزائد للحقائب؟',
          'tip': 'excess baggage تعني الوزن الزائد عن الحد المسموح به مجاناً.',
        },
      ],
      dialogueLines: [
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
          'en': 'May I please have your passport and ticket reference?',
          'ar': 'هل يمكنني الحصول على جواز سفرك ورقم الحجز من فضلك؟',
        },
        {
          'speaker': 'You',
          'en': 'Here you go. Could I have a window seat, please?',
          'ar': 'تفضل. هل يمكنني الحصول على مقعد بجوار النافذة من فضلك؟',
        },
        {
          'speaker': 'Agent',
          'en': 'Certainly! You are in seat 14A. Do you have any bags to check in?',
          'ar': 'بكل تأكيد! مقعدك هو 14A. هل لديك أي حقائب تود شحنها؟',
        },
        {
          'speaker': 'You',
          'en': 'Just this one suitcase, and one carry-on backpack.',
          'ar': 'حقيبة سفر واحدة فقط، وحقيبة ظهر محمولة.',
        },
      ],
      flashcards: [
        {
          'word': 'Boarding Pass',
          'phonetic': '/ˈbɔːdɪŋ pɑːs/',
          'meaningAr': 'بطاقة صعود الطائرة',
          'sentenceEn': 'Show your boarding pass at the departure gate.',
          'sentenceAr': 'أظهر بطاقة الصعود عند بوابة المغادرة.',
          'box': 'الصندوق 1 • مراجعة يومية',
        },
        {
          'word': 'Baggage Claim',
          'phonetic': '/ˈbæɡɪdʒ kleɪm/',
          'meaningAr': 'منطقة استلام الأمتعة',
          'sentenceEn': 'Where is the baggage claim area located?',
          'sentenceAr': 'أين تقع منطقة استلام الأمتعة؟',
          'box': 'الصندوق 2 • كل 3 أيام',
        },
        {
          'word': 'Customs',
          'phonetic': '/ˈkʌstəmz/',
          'meaningAr': 'الجمارك وتفتيش الحدود',
          'sentenceEn': 'You must declare foreign goods at customs.',
          'sentenceAr': 'يجب أن تفصح عن البضائع الأجنبية في الجمارك.',
          'box': 'الصندوق 3 • كل 7 أيام',
        },
      ],
      listeningSamples: [
        {
          'sentenceEn': 'Could you please direct me to the departure lounge?',
          'sentenceAr': 'هل يمكنك توجيهي إلى صالة المغادرة من فضلك؟',
          'phonetic': '/kʊd juː pliːz daɪˈrɛkt miː tuː ðə dɪˈpɑːtʃə laʊndʒ/',
          'context': 'السفر • السؤال عن الاتجاهات بالمطار',
        },
        {
          'sentenceEn': 'I have a connecting flight with a two-hour layover.',
          'sentenceAr': 'لدي رحلة مواصلة مع توقف لمدة ساعتين.',
          'phonetic': '/aɪ hæv ə kəˈnɛktɪŋ flaɪt wɪð ə tuː ˈaʊə ˈleɪˌoʊvə/',
          'context': 'السفر • رحلات الترانزيت الدولية',
        },
      ],
      masteryQuestions: [
        {
          'questionEn': 'What document do you show to board the airplane?',
          'questionAr': 'ما هي الوثيقة التي تبرزها للصعود إلى الطائرة؟',
          'options': ['Hotel reservation', 'Boarding pass', 'Driver license', 'Luggage receipt'],
          'correctIndex': 1,
          'explanation': 'Boarding pass تعني بطاقة صعود الطائرة.',
        },
        {
          'questionEn': 'Which word means "أمتعة / حقائب السفر"?',
          'questionAr': 'أي الكلمات التالية تعني أمتعة أو حقائب السفر؟',
          'options': ['Flight', 'Window', 'Luggage', 'Departure'],
          'correctIndex': 2,
          'explanation': 'Luggage هي الكلمة الإنجليزية للأمتعة والحقائب.',
        },
      ],
      tutorScenarioId: 'airport',
      tutorScenarioTitleAr: '✈️ كاونتر المطار وإنهاء إجراءات السفر',
      tutorGreetingEn: 'Good day! Welcome to the airline check-in counter. May I please see your passport and booking reference?',
      tutorGreetingAr: 'يوم سعيد! مرحباً بك في مكتب تسجيل الرحلات. هل يمكنني رؤية جواز سفرك ورمز الحجز؟',
      tutorSuggestions: [
        'Good day! Here is my passport and e-ticket.',
        'I would like to check in for my flight, please.',
        'Can I request a window seat, please?',
      ],
    );
  }

  // -----------------------------------------------------------------
  // 2. محتوى كرة القدم والرياضة (Football / Soccer)
  // -----------------------------------------------------------------
  static HobbyLessonContent _getFootballContent() {
    return const HobbyLessonContent(
      hobbyKey: 'football',
      hobbyTitleAr: 'كرة القدم والرياضة',
      hobbyTitleEn: 'Football (Soccer) & Sports',
      hobbyIcon: Icons.sports_soccer_rounded,
      unitTitleAr: 'الملعب، مراكز اللاعبين، والمعدات الأساسية',
      unitTitleEn: 'The Pitch, Player Positions & Match Gear',
      summaryAr: 'تعلم أهم مصطلحات الملاعب، مراكز اللاعبين (مدافع، مهاجم، حارس)، وأفعال التمرير والتسجيل الإنجليزية.',
      vocabList: [
        {
          'word': 'Pitch',
          'phonetic': '/pɪtʃ/',
          'partOfSpeech': 'اسم (Noun)',
          'arabic': 'أرضية الملعب العشبية',
          'sentence': 'The players stepped onto the grass pitch before kick-off.',
          'sentenceAr': 'نزل اللاعبون إلى أرضية الملعب العشبية قبل ضربة البداية.',
        },
        {
          'word': 'Striker',
          'phonetic': '/ˈstraɪkə/',
          'partOfSpeech': 'اسم (Noun)',
          'arabic': 'المهاجم الهداف (رأس الحربة)',
          'sentence': 'Our striker scored a fantastic hat-trick in the derby.',
          'sentenceAr': 'سجل مهاجمنا ثلاثية رائعة (هاتريك) في مباراة الديربي.',
        },
        {
          'word': 'Goalkeeper',
          'phonetic': '/ˈɡəʊlˌkiːpə/',
          'partOfSpeech': 'اسم (Noun)',
          'arabic': 'حارس المرمى',
          'sentence': 'The goalkeeper made an impossible diving save.',
          'sentenceAr': 'قام حارس المرمى بإنقاذ إعجازي بارتماءة سريعة.',
        },
        {
          'word': 'Defender',
          'phonetic': '/dɪˈfɛndə/',
          'partOfSpeech': 'اسم (Noun)',
          'arabic': 'المدافع (قلب الدفاع)',
          'sentence': 'A disciplined defender rarely commits unnecessary fouls.',
          'sentenceAr': 'المدافع المنضبط نادراً ما يرتكب أخطاء غير مبررة.',
        },
        {
          'word': 'Midfielder',
          'phonetic': '/ˈmɪdˌfiːldə/',
          'partOfSpeech': 'اسم (Noun)',
          'arabic': 'لاعب خط الوسط',
          'sentence': 'The midfielder controlled the tempo of the entire match.',
          'sentenceAr': 'تحكم لاعب الوسط في وتيرة وإيقاع المباراة بأكملها.',
        },
        {
          'word': 'Pass',
          'phonetic': '/pɑːs/',
          'partOfSpeech': 'فعل / اسم (Verb/Noun)',
          'arabic': 'يمرر الكرة / تمريرة',
          'sentence': 'He gave a brilliant through pass behind the defense.',
          'sentenceAr': 'مرر تمريرة بينية بارعة خلف خط الدفاع.',
        },
        {
          'word': 'Cross',
          'phonetic': '/krɒs/',
          'partOfSpeech': 'فعل / اسم (Verb/Noun)',
          'arabic': 'كرة عرضية داخل الصندوق',
          'sentence': 'The winger crossed the ball precisely into the penalty box.',
          'sentenceAr': 'أرسل الجناح كرة عرضية دقيقة إلى داخل منطقة الجزاء.',
        },
        {
          'word': 'Referee',
          'phonetic': '/ˌrɛfəˈriː/',
          'partOfSpeech': 'اسم (Noun)',
          'arabic': 'حكم المباراة',
          'sentence': 'The referee blew the whistle for half-time.',
          'sentenceAr': 'أطلق الحكم صافرته معلناً نهاية الشوط الأول.',
        },
      ],
      phrasesList: [
        {
          'phraseEn': 'Our team managed to score the winning goal!',
          'phraseAr': 'استطاع فريقنا تسجيل هدف الفوز!',
          'tip': 'نستخدم score a goal للتعبير عن تسجيل الأهداف.',
        },
        {
          'phraseEn': 'The winger delivered an accurate cross into the box.',
          'phraseAr': 'أرسل الجناح عرضية دقيقة إلى منطقة الجزاء.',
          'tip': 'deliver a cross تعني إرسال كرة عرضية من الأطراف.',
        },
        {
          'phraseEn': 'He was caught in an offside position.',
          'phraseAr': 'وقع في مصيدة التسلل.',
          'tip': 'offside تعني حالة التسلل الكروية.',
        },
        {
          'phraseEn': 'We need to maintain a compact defensive shape.',
          'phraseAr': 'علينا الحفاظ على تماسك الخطوط الدفاعية.',
          'tip': 'defensive shape تعني التمركز والتنظيم الدفاعي.',
        },
        {
          'phraseEn': 'The manager decided to make a tactical substitution.',
          'phraseAr': 'قرر المدرب إجراء تبديل تكتيكي في التشكيل.',
          'tip': 'tactical substitution تعني تبديل لاعب لتغيير الخطة.',
        },
      ],
      dialogueLines: [
        {
          'speaker': 'Coach',
          'en': 'Focus guys! We are one goal down, but there is plenty of time.',
          'ar': 'ركزوا يا شباب! نحن متأخرون بهدف، لكن ما زال هناك متسع من الوقت.',
        },
        {
          'speaker': 'You',
          'en': 'Coach, should we press higher on their center-backs?',
          'ar': 'كوتش، هل ينبغي أن نضغط بشكل متقدم على قلبي دفاعهم؟',
        },
        {
          'speaker': 'Coach',
          'en': 'Yes! Force them to make mistakes and pass quickly to our striker.',
          'ar': 'نعم! أجبروهم على ارتكاب الأخطاء ومرروا بسرعة لمهاجمنا.',
        },
        {
          'speaker': 'You',
          'en': 'Understood. The midfielders will close down the passing lanes.',
          'ar': 'مفهوم. لاعبو الوسط سيغلقون زوايا ومسارات التمرير.',
        },
        {
          'speaker': 'Coach',
          'en': 'Great spirit! When we get the ball, look for the quick counter-attack.',
          'ar': 'روح رائعة! عندما نستعيد الكرة، ابحثوا عن الهجمة المرتدة السريعة.',
        },
        {
          'speaker': 'You',
          'en': 'Let us go out there and win the three points!',
          'ar': 'دعونا ننزل للملعب ونحسم النقاط الثلاث!',
        },
      ],
      flashcards: [
        {
          'word': 'Pitch',
          'phonetic': '/pɪtʃ/',
          'meaningAr': 'أرضية الملعب العشبية',
          'sentenceEn': 'The pitch is in perfect condition for the final.',
          'sentenceAr': 'الملعب في حالة مثالية لخوض النهائي.',
          'box': 'الصندوق 1 • مراجعة يومية',
        },
        {
          'word': 'Striker',
          'phonetic': '/ˈstraɪkə/',
          'meaningAr': 'المهاجم الهداف',
          'sentenceEn': 'The striker converted the penalty kick cleanly.',
          'sentenceAr': 'حول المهاجم ركلة الجزاء إلى هدف بنجاح.',
          'box': 'الصندوق 2 • كل 3 أيام',
        },
        {
          'word': 'Offside',
          'phonetic': '/ˈɒfsaɪd/',
          'meaningAr': 'التسلل الكروي',
          'sentenceEn': 'The assistant referee raised the flag for offside.',
          'sentenceAr': 'رفع الحكم المساعد الراية معلناً التسلل.',
          'box': 'الصندوق 3 • كل 7 أيام',
        },
      ],
      listeningSamples: [
        {
          'sentenceEn': 'The winger crossed the ball cleanly into the penalty box.',
          'sentenceAr': 'أرسل الجناح كرة عرضية متقنة إلى داخل منطقة الجزاء.',
          'phonetic': '/ðə ˈwɪŋə krɒst ðə bɔːl ˈkliːnli ˈɪntuː ðə ˈpɛnlti bɒks/',
          'context': 'كرة القدم • التكتيك والتمريرات العرضية',
        },
        {
          'sentenceEn': 'Our goalkeeper made an incredible diving save in extra time.',
          'sentenceAr': 'قام حارس مرمانا بإنقاذ إعجازي بارتماءة في الوقت الإضافي.',
          'phonetic': '/ˈaʊə ˈɡəʊlˌkiːpə meɪd ən ɪnˈkrɛdəbl ˈdaɪvɪŋ seɪv/',
          'context': 'كرة القدم • حراسة المرمى ونهاية المباراة',
        },
      ],
      masteryQuestions: [
        {
          'questionEn': 'Which word refers to the grass playing field in football?',
          'questionAr': 'أي الكلمات التالية تشير إلى أرضية ملعب كرة القدم العشبية؟',
          'options': ['Pitch', 'Airport', 'Kitchen', 'Keyboard'],
          'correctIndex': 0,
          'explanation': 'Pitch هي الكلمة الإنجليزية لأرضية ملعب كرة القدم.',
        },
        {
          'questionEn': 'What is the role of a "Striker"?',
          'questionAr': 'ما هو دور المهاجم (Striker) في الفريق؟',
          'options': ['Defend goals', 'Score goals', 'Blow the whistle', 'Sell tickets'],
          'correctIndex': 1,
          'explanation': 'دور الـ Striker الأساسي هو تسجيل الأهداف (Score goals).',
        },
      ],
      tutorScenarioId: 'football',
      tutorScenarioTitleAr: '⚽ التكتيك الرياضي وتحليل مجريات المباراة',
      tutorGreetingEn: 'Welcome back to the locker room! Our defense looks solid, but we need more creativity in the final third. What tactical adjustments should we make?',
      tutorGreetingAr: 'أهلاً بك في غرفة الملابس! دفاعنا يبدو متماسكاً، لكننا بحاجة للمزيد من الإبداع الهجومي. ما التعديل التكتيكي الذي تقترحه؟',
      tutorSuggestions: [
        'We need to create more counter-attack chances on the wings.',
        'Our striker needs better passing from the central midfield.',
        'We should press higher to win back possession quickly.',
      ],
    );
  }

  // -----------------------------------------------------------------
  // 3. محتوى التقنية والبرمجة (Technology & Coding)
  // -----------------------------------------------------------------
  static HobbyLessonContent _getTechnologyContent() {
    return const HobbyLessonContent(
      hobbyKey: 'technology',
      hobbyTitleAr: 'التقنية والبرمجة',
      hobbyTitleEn: 'Technology, Coding & AI',
      hobbyIcon: Icons.terminal_rounded,
      unitTitleAr: 'أساسيات هندسة البرمجيات وبيئة التطوير',
      unitTitleEn: 'Software Engineering & Local Dev Environment',
      summaryAr: 'تعلم أهم مصطلحات المطورين، إدارة الشيفرة، قواعد البيانات المحلية، وفحص الأخطاء البرمجية بالإنجليزية.',
      vocabList: [
        {
          'word': 'Database',
          'phonetic': '/ˈdeɪtəbeɪs/',
          'partOfSpeech': 'اسم (Noun)',
          'arabic': 'قاعدة البيانات',
          'sentence': 'All user progress is stored locally in an SQLite database.',
          'sentenceAr': 'يتم تخزين كل تقدم المستخدم محلياً في قاعدة بيانات SQLite.',
        },
        {
          'word': 'Bug',
          'phonetic': '/bʌɡ/',
          'partOfSpeech': 'اسم (Noun)',
          'arabic': 'خطأ أو عيب برمجي',
          'sentence': 'We resolved the critical navigation bug before release.',
          'sentenceAr': 'قضينا على خطأ التنقل الحرج قبل إطلاق التحديث.',
        },
        {
          'word': 'Deploy',
          'phonetic': '/dɪˈplɔɪ/',
          'partOfSpeech': 'فعل (Verb)',
          'arabic': 'ينشر / يثبّت التطبيق للإنتاج',
          'sentence': 'The CI/CD pipeline deploys the release APK to GitHub.',
          'sentenceAr': 'يقوم مسار البناء التلقائي بنشر حزمة الـ APK على GitHub.',
        },
        {
          'word': 'Repository',
          'phonetic': '/rɪˈpɒzɪtəri/',
          'partOfSpeech': 'اسم (Noun)',
          'arabic': 'مستودع الأكواد (Repo)',
          'sentence': 'Clone the Git repository to start contributing.',
          'sentenceAr': 'قم باستنساخ مستودع Git لتبدأ في المساهمة بالكود.',
        },
        {
          'word': 'Offline',
          'phonetic': '/ˌɒfˈlaɪn/',
          'partOfSpeech': 'صفة / ظرف (Adj/Adv)',
          'arabic': 'دون اتصال بالإنترنت',
          'sentence': 'This application works 100% offline with zero external APIs.',
          'sentenceAr': 'هذا التطبيق يعمل 100% دون إنترنت ودون أي واجهات خارجية.',
        },
        {
          'word': 'Refactor',
          'phonetic': '/riːˈfæktə/',
          'partOfSpeech': 'فعل (Verb)',
          'arabic': 'إعادة هيكلة وتحسين الكود دون تغيير سلوكه',
          'sentence': 'We need to refactor the state management logic with Riverpod.',
          'sentenceAr': 'علينا إعادة هيكلة منطق إدارة الحالة باستخدام Riverpod.',
        },
        {
          'word': 'Framework',
          'phonetic': '/ˈfreɪmwɜːk/',
          'partOfSpeech': 'اسم (Noun)',
          'arabic': 'إطار عمل برمجي',
          'sentence': 'Flutter is a cross-platform framework created by Google.',
          'sentenceAr': 'فلاتر هو إطار عمل متعدد المنصات من تطوير جوجل.',
        },
        {
          'word': 'Performance',
          'phonetic': '/pəˈfɔːməns/',
          'partOfSpeech': 'اسم (Noun)',
          'arabic': 'كفاءة وسرعة الأداء',
          'sentence': 'We optimized app performance to run smoothly on low-end devices.',
          'sentenceAr': 'حسّنا كفاءة التطبيق ليعمل بسلاسة على الأجهزة الضعيفة.',
        },
      ],
      phrasesList: [
        {
          'phraseEn': 'Let us commit our changes and push to origin main.',
          'phraseAr': 'دعنا نعتمد التغييرات ونرفعها إلى الفرع الرئيسي.',
          'tip': 'commit and push هما أمران أساسيان في Git لحفظ ومشاركة الأكواد.',
        },
        {
          'phraseEn': 'We need to write unit tests for the core algorithm.',
          'phraseAr': 'يجب أن نكتب اختبارات وحدة للخوارزمية الأساسية.',
          'tip': 'unit test تعني اختبار جزء محدد من الشيفرة البرمجية للتأكد من دقته.',
        },
        {
          'phraseEn': 'The app caches data locally for instant response.',
          'phraseAr': 'يقوم التطبيق بتخزين البيانات محلياً للاستجابة اللحظية.',
          'tip': 'cache data تعني حفظ البيانات مؤقتاً لتسريع الوصول إليها.',
        },
        {
          'phraseEn': 'Did you check the compiler error logs in the terminal?',
          'phraseAr': 'هل تحققت من سجلات أخطاء المترجم في الطرفية؟',
          'tip': 'error logs هي الرسائل المفصلة التي توضح سبب المشكلة البرمجية.',
        },
        {
          'phraseEn': 'This function handles null safety properly.',
          'phraseAr': 'هذه الدالة تعالج أمان القيم الفارغة بطريقة صحيحة.',
          'tip': 'null safety تمنع انهيار التطبيق بسبب المتغيرات غير المحددة.',
        },
      ],
      dialogueLines: [
        {
          'speaker': 'Senior Dev',
          'en': 'Good morning! Did the CI build pass on GitHub Actions?',
          'ar': 'صباح الخير! هل نجح بناء التكامل المستمر في جيت هب أكشنز؟',
        },
        {
          'speaker': 'You',
          'en': 'Yes, the release APK was generated successfully with SDK 35.',
          'ar': 'نعم، تم توليد حزمة الـ APK للإنتاج بنجاح مع SDK 35.',
        },
        {
          'speaker': 'Senior Dev',
          'en': 'Great news! How is the offline SQLite database performing?',
          'ar': 'أخبار ممتازة! كيف هو أداء قاعدة بيانات SQLite المحلية؟',
        },
        {
          'speaker': 'You',
          'en': 'It queries thousands of words in less than 2 milliseconds.',
          'ar': 'تستعلم عن آلاف الكلمات في أقل من جزأين من الألف من الثانية.',
        },
        {
          'speaker': 'Senior Dev',
          'en': 'Impressive optimization. Let us merge the branch now.',
          'ar': 'تحسين مبهر. دعنا ندمج الفرع البرمجي الآن.',
        },
        {
          'speaker': 'You',
          'en': 'Done! Pull request merged and changes are live.',
          'ar': 'تم! تم دمج طلب السحب وأصبحت التغييرات معتمدة.',
        },
      ],
      flashcards: [
        {
          'word': 'Repository',
          'phonetic': '/rɪˈpɒzɪtəri/',
          'meaningAr': 'مستودع الأكواد البرمجية',
          'sentenceEn': 'Commit your code to the Git repository.',
          'sentenceAr': 'اعتمد شيفرتك في مستودع جيت.',
          'box': 'الصندوق 1 • مراجعة يومية',
        },
        {
          'word': 'Refactor',
          'phonetic': '/riːˈfæktə/',
          'meaningAr': 'إعادة هيكلة وتحسين الكود',
          'sentenceEn': 'Refactor clean architecture layers for better testing.',
          'sentenceAr': 'أعد هيكلة طبقات المعمارية النظيفة لاختبارات أفضل.',
          'box': 'الصندوق 2 • كل 3 أيام',
        },
      ],
      listeningSamples: [
        {
          'sentenceEn': 'You should commit the branch and write tests for edge cases.',
          'sentenceAr': 'يجب عليك اعتماد الفرع البرمجي وكتابة اختبارات للحالات الخاصة.',
          'phonetic': '/juː ʃʊd kəˈmɪt ðə brɑːntʃ ænd raɪt tɛsts/',
          'context': 'التقنية • إدارة الشيفرة وضبط الجودة',
        },
      ],
      masteryQuestions: [
        {
          'questionEn': 'Which word describes fixing and restructuring code without changing its behavior?',
          'questionAr': 'أي الكلمات تصف إعادة تنظيم وهيكلة الكود دون تغيير وظيفته؟',
          'options': ['Refactor', 'Airport', 'Offside', 'Ticket'],
          'correctIndex': 0,
          'explanation': 'Refactor تعني تحسين الشيفرة البرمجية وإعادة تنظيمها.',
        },
      ],
      tutorScenarioId: 'tech',
      tutorScenarioTitleAr: '💻 مراجعة الأكواد وحل المشكلات البرمجية',
      tutorGreetingEn: 'Hello engineer! I noticed an architectural improvement in the repository layer. How should we refactor the offline caching mechanism?',
      tutorGreetingAr: 'أهلاً يا مهندس! لاحظت إمكانية تحسين معماري في طبقة المستودع. كيف ينبغي أن نعيد هيكلة آلية التخزين المؤقت دون إنترنت؟',
      tutorSuggestions: [
        'We should add strict null safety checks and local fallbacks.',
        'Let us write unit tests for the core algorithms first.',
        'We can cache the offline database queries with Riverpod.',
      ],
    );
  }

  // -----------------------------------------------------------------
  // 4. محتوى الطبخ والمأكولات (Cooking & Food)
  // -----------------------------------------------------------------
  static HobbyLessonContent _getCookingContent() {
    return const HobbyLessonContent(
      hobbyKey: 'cooking',
      hobbyTitleAr: 'الطبخ والمأكولات والمطاعم',
      hobbyTitleEn: 'Cooking, Food & Dining',
      hobbyIcon: Icons.restaurant_menu_rounded,
      unitTitleAr: 'في المطبخ: المكونات، الوصفات، وتحضير الوجبات',
      unitTitleEn: 'In the Kitchen: Ingredients & Recipes',
      summaryAr: 'تعلم أسماء الأطعمة، المكونات، أساليب الطهي، وطريقة طلب الوجبات في المطاعم العالمية بالإنجليزية.',
      vocabList: [
        {
          'word': 'Recipe',
          'phonetic': '/ˈrɛsɪpi/',
          'partOfSpeech': 'اسم (Noun)',
          'arabic': 'وصفة طهي / طريقة تحضير',
          'sentence': 'Follow this traditional recipe to make delicious pasta.',
          'sentenceAr': 'اتبع هذه الوصفة التقليدية لتحضير مكرونة شهية.',
        },
        {
          'word': 'Ingredients',
          'phonetic': '/ɪnˈɡriːdiənts/',
          'partOfSpeech': 'اسم جمع (Noun)',
          'arabic': 'المكونات والمقادير',
          'sentence': 'Make sure you have all fresh ingredients before cooking.',
          'sentenceAr': 'تأكد من توفر جميع المكونات الطازجة قبل البدء بالطهي.',
        },
        {
          'word': 'Delicious',
          'phonetic': '/dɪˈlɪʃəs/',
          'partOfSpeech': 'صفة (Adjective)',
          'arabic': 'لذيذ / شهي المذاق',
          'sentence': 'The soup is warm and absolutely delicious.',
          'sentenceAr': 'الحساء ساخن ولذيذ المذاق للغاية.',
        },
        {
          'word': 'Grill',
          'phonetic': '/ɡrɪl/',
          'partOfSpeech': 'فعل / اسم (Verb/Noun)',
          'arabic': 'يشوي / شواية',
          'sentence': 'We like to grill fresh fish on the weekends.',
          'sentenceAr': 'نحب شوي الأسماك الطازجة في عطلات نهاية الأسبوع.',
        },
        {
          'word': 'Bake',
          'phonetic': '/beɪk/',
          'partOfSpeech': 'فعل (Verb)',
          'arabic': 'يخبز في الفرن',
          'sentence': 'She bakes homemade bread every Sunday morning.',
          'sentenceAr': 'تخبز خبزاً منزلياً كل صباح أحد.',
        },
        {
          'word': 'Spices',
          'phonetic': '/ˈspaɪsɪz/',
          'partOfSpeech': 'اسم جمع (Noun)',
          'arabic': 'البهارات والتوابل',
          'sentence': 'Aromatic spices give Arabic cuisine its rich flavor.',
          'sentenceAr': 'التوابل العطرية تمنح المطبخ العربي نكهته الغنية.',
        },
        {
          'word': 'Appetizer',
          'phonetic': '/ˈæpɪtaɪzə/',
          'partOfSpeech': 'اسم (Noun)',
          'arabic': 'المقبلات (فاتح الشهية)',
          'sentence': 'We ordered garlic bread as an appetizer.',
          'sentenceAr': 'طلبنا خبز الثوم كطبق مقبلات خفيف.',
        },
        {
          'word': 'Dessert',
          'phonetic': '/dɪˈzɜːt/',
          'partOfSpeech': 'اسم (Noun)',
          'arabic': 'الحلوى بعد الوجبة',
          'sentence': 'Would you like some chocolate cake for dessert?',
          'sentenceAr': 'هل تود بعض كعكة الشوكولاتة كحلوى؟',
        },
      ],
      phrasesList: [
        {
          'phraseEn': 'Could we see the menu, please?',
          'phraseAr': 'هل يمكننا الاطلاع على قائمة الطعام من فضلك؟',
          'tip': 'menu هي قائمة المأكولات والأسعار في أي مطعم.',
        },
        {
          'phraseEn': 'What do you recommend for today?',
          'phraseAr': 'بماذا تنصحنا من أطباق اليوم؟',
          'tip': 'recommend تعني تزكية أو اقتراح طبق مميز.',
        },
        {
          'phraseEn': 'Could I have the check, please?',
          'phraseAr': 'هل يمكنني الحصول على فاتورة الحساب من فضلك؟',
          'tip': 'the check أو the bill تعني فاتورة المطعم.',
        },
        {
          'phraseEn': 'Is this dish spicy or mild?',
          'phraseAr': 'هل هذا الطبق حار أم معتدل النكهة؟',
          'tip': 'spicy تعني حار، و mild تعني خفيف التوابل.',
        },
        {
          'phraseEn': 'Everything tasted wonderful, compliments to the chef!',
          'phraseAr': 'كان مذاق كل شيء رائعاً، تحياتي للشيف!',
          'tip': 'compliments to the chef عبارة مجاملة راقية لمدح جودة الطعام.',
        },
      ],
      dialogueLines: [
        {
          'speaker': 'Waiter',
          'en': 'Good evening! Welcome to La Trattoria. Table for two?',
          'ar': 'مساء الخير! مرحباً بكم في المطعم. طاولة لشخصين؟',
        },
        {
          'speaker': 'You',
          'en': 'Good evening! Yes, please. Could we sit by the terrace?',
          'ar': 'مساء الخير! نعم من فضلك. هل يمكننا الجلوس قرب الشرفة؟',
        },
        {
          'speaker': 'Waiter',
          'en': 'Right this way! Here are your menus. Can I start you with drinks?',
          'ar': 'من هذا الاتجاه! إليكم قوائم الطعام. هل أبدأ بتقديم المشروبات؟',
        },
        {
          'speaker': 'You',
          'en': 'Two sparkling waters, please. What is your special dish tonight?',
          'ar': 'مياهان فوارة من فضلك. ما هو طبقكم المميز لهذه الليلة؟',
        },
        {
          'speaker': 'Waiter',
          'en': 'Our specialty tonight is grilled sea bass with lemon herbs.',
          'ar': 'طبقنا المميز الليلة هو سمك القاروص المشوي بأعشاب الليمون.',
        },
        {
          'speaker': 'You',
          'en': 'That sounds absolutely delicious! We will have two orders.',
          'ar': 'يبدو ذلك شهياً للغاية! سنأخذ طلبين من فضلك.',
        },
      ],
      flashcards: [
        {
          'word': 'Recipe',
          'phonetic': '/ˈrɛsɪpi/',
          'meaningAr': 'وصفة طهي',
          'sentenceEn': 'This recipe was passed down from my grandmother.',
          'sentenceAr': 'هذه الوصفة موروثة عن جدتي.',
          'box': 'الصندوق 1 • مراجعة يومية',
        },
        {
          'word': 'Ingredients',
          'phonetic': '/ɪnˈɡriːdiənts/',
          'meaningAr': 'المكونات والمقادير',
          'sentenceEn': 'Always choose fresh organic ingredients.',
          'sentenceAr': 'اختر دائماً مكونات عضوية طازجة.',
          'box': 'الصندوق 2 • كل 3 أيام',
        },
      ],
      listeningSamples: [
        {
          'sentenceEn': 'Could we have the dessert menu and the bill, please?',
          'sentenceAr': 'هل يمكننا الحصول على قائمة الحلويات والفاتورة من فضلك؟',
          'phonetic': '/kʊd wiː hæv ðə dɪˈzɜːt ˈmɛnjuː ænd ðə bɪl/',
          'context': 'المطاعم • طلب الحساب والحلوى',
        },
      ],
      masteryQuestions: [
        {
          'questionEn': 'Which word refers to the list of instructions for cooking a dish?',
          'questionAr': 'أي الكلمات تشير إلى قائمة خطوات إعداد الوجبة؟',
          'options': ['Recipe', 'Passport', 'Striker', 'Deploy'],
          'correctIndex': 0,
          'explanation': 'Recipe تعني وصفة الطهي.',
        },
      ],
      tutorScenarioId: 'restaurant',
      tutorScenarioTitleAr: '🍽️ في المطعم الفاخر وتجربة الأطباق العالمية',
      tutorGreetingEn: 'Good evening and welcome to our restaurant! Would you like to hear about our chef recommendations for dinner tonight?',
      tutorGreetingAr: 'مساء الخير وأهلاً بكم في مطعمنا! هل تودون الاستماع إلى ترشيحات الشيف لعشاء هذه الليلة؟',
      tutorSuggestions: [
        'Yes, please! What are the chef specials tonight?',
        'Could you tell me if you have vegetarian options?',
        'We would like a table for two near the window.',
      ],
    );
  }

  // -----------------------------------------------------------------
  // 5. محتوى السينما والأفلام (Cinema & Movies)
  // -----------------------------------------------------------------
  static HobbyLessonContent _getCinemaContent() {
    return const HobbyLessonContent(
      hobbyKey: 'cinema',
      hobbyTitleAr: 'السينما والأفلام والمسلسلات',
      hobbyTitleEn: 'Cinema, Movies & Television',
      hobbyIcon: Icons.movie_filter_rounded,
      unitTitleAr: 'مشاهدة الأفلام: الحبكة، الإخراج، وتقييم الأعمال',
      unitTitleEn: 'At the Cinema: Plots, Cast & Reviews',
      summaryAr: 'تعلم مصطلحات الفن السابع، مناقشة سيناريوهات الأفلام، وأساليب التعبير عن إعجابك أو نقدك للأعمال الدرامية.',
      vocabList: [
        {
          'word': 'Plot',
          'phonetic': '/plɒt/',
          'partOfSpeech': 'اسم (Noun)',
          'arabic': 'حبكة الفيلم / القصة',
          'sentence': 'The movie had an unpredictable plot twist at the end.',
          'sentenceAr': 'كان للفيلم حبكة مفاجئة وغير متوقعة في نهايته.',
        },
        {
          'word': 'Director',
          'phonetic': '/daɪˈrɛktə/',
          'partOfSpeech': 'اسم (Noun)',
          'arabic': 'مخرج العمل',
          'sentence': 'The director won an Oscar for this cinematic masterpiece.',
          'sentenceAr': 'فاز المخرج بجائزة الأوسكار عن هذه التحفة السينمائية.',
        },
        {
          'word': 'Cast',
          'phonetic': '/kɑːst/',
          'partOfSpeech': 'اسم (Noun)',
          'arabic': 'طاقم التمثيل والممثلون',
          'sentence': 'The star-studded cast delivered unforgettable performances.',
          'sentenceAr': 'قدم طاقم التمثيل المليء بالنجوم أداءً لا يُنسى.',
        },
        {
          'word': 'Soundtrack',
          'phonetic': '/ˈsaʊndtræk/',
          'partOfSpeech': 'اسم (Noun)',
          'arabic': 'الموسيقى التصويرية للفيلم',
          'sentence': 'The orchestral soundtrack enhanced every emotional scene.',
          'sentenceAr': 'عززت الموسيقى التصويرية الأوركسترالية كل مشهد عاطفي.',
        },
        {
          'word': 'Subtitle',
          'phonetic': '/ˈsʌbˌtaɪtl/',
          'partOfSpeech': 'اسم (Noun)',
          'arabic': 'الترجمة المكتوبة على الشاشة',
          'sentence': 'Watching foreign films with English subtitles expands your vocabulary.',
          'sentenceAr': 'مشاهدة الأفلام الأجنبية بترجمة إنجليزية يوسع حصيلتك اللغوية.',
        },
        {
          'word': 'Genre',
          'phonetic': '/ˈʒɒnrə/',
          'partOfSpeech': 'اسم (Noun)',
          'arabic': 'نوع العمل (أكشن، كوميدي، خيال علمي)',
          'sentence': 'Science fiction is my all-time favorite movie genre.',
          'sentenceAr': 'الخيال العلمي هو نوع الأفلام المفضل لدي على الإطلاق.',
        },
        {
          'word': 'Scene',
          'phonetic': '/siːn/',
          'partOfSpeech': 'اسم (Noun)',
          'arabic': 'مشهد سينمائي',
          'sentence': 'The opening car chase scene was filmed in Rome.',
          'sentenceAr': 'تم تصوير مشهد مطاردة السيارات الافتتاحي في روما.',
        },
        {
          'word': 'Premiere',
          'phonetic': '/ˈprɛmɪeə/',
          'partOfSpeech': 'اسم (Noun)',
          'arabic': 'العرض الأول للفيلم',
          'sentence': 'Thousands of fans attended the world premiere in London.',
          'sentenceAr': 'حضر آلاف المعجبين العرض الأول العالمي في لندن.',
        },
      ],
      phrasesList: [
        {
          'phraseEn': 'No spoilers, please! I have not watched it yet.',
          'phraseAr': 'رجاءً بدون حرق للأحداث! لم أشاهده بعد.',
          'tip': 'spoiler تعني إفساد أو حرق أحداث القصة.',
        },
        {
          'phraseEn': 'The cinematography in this film was breathtaking.',
          'phraseAr': 'كان التصوير السينمائي في هذا العمل مبهراً للغاية.',
          'tip': 'cinematography هي جمالية زوايا التصوير والإضاءة في السينما.',
        },
        {
          'phraseEn': 'It kept me on the edge of my seat throughout.',
          'phraseAr': 'جعلني مشدوداً ومتحمساً من فرط الإثارة طوال الوقت.',
          'tip': 'on the edge of my seat تعبير مجازي يصف شدة التشويق.',
        },
      ],
      dialogueLines: [
        {
          'speaker': 'Friend',
          'en': 'Have you seen the new blockbuster thriller movie?',
          'ar': 'هل شاهدت فيلم الإثارة السينمائي الجديد؟',
        },
        {
          'speaker': 'You',
          'en': 'Yes! I watched it yesterday. The plot twist blew my mind!',
          'ar': 'نعم! شاهدته بالأمس. المفاجأة في القصة أذهلتني تماماً!',
        },
        {
          'speaker': 'Friend',
          'en': 'How was the performance of the lead actor?',
          'ar': 'كيف كان أداء الممثل الرئيسي في دور البطولة؟',
        },
        {
          'speaker': 'You',
          'en': 'Brilliant! He completely immersed himself in the character.',
          'ar': 'بارع! تقمص الشخصية بكل جوارحه واحترافية.',
        },
      ],
      flashcards: [
        {
          'word': 'Plot Twist',
          'phonetic': '/plɒt twɪst/',
          'meaningAr': 'منعطف مفاجئ في أحداث القصة',
          'sentenceEn': 'A good plot twist completely changes your perspective.',
          'sentenceAr': 'المنعطف المفاجئ الجيد يغير نظرتك للأحداث تماماً.',
          'box': 'الصندوق 1 • مراجعة يومية',
        },
      ],
      listeningSamples: [
        {
          'sentenceEn': 'The director delivered an inspiring speech during the movie premiere.',
          'sentenceAr': 'ألقى المخرج خطاباً ملهماً خلال العرض الأول للفيلم.',
          'phonetic': '/ðə daɪˈrɛktə dɪˈlɪvəd ən ɪnˈspaɪərɪŋ spiːtʃ/',
          'context': 'السينما • عروض الأفلام والجوائز',
        },
      ],
      masteryQuestions: [
        {
          'questionEn': 'What word refers to the storyline and events of a film?',
          'questionAr': 'ما هي الكلمة التي تشير إلى قصة وأحداث الفيلم؟',
          'options': ['Plot', 'Gate', 'Luggage', 'Goalkeeper'],
          'correctIndex': 0,
          'explanation': 'Plot تعني الحبكة الدرامية وقصة الفيلم.',
        },
      ],
      tutorScenarioId: 'cinema',
      tutorScenarioTitleAr: '🎬 نقاش السينما والتحليل الفني للأفلام',
      tutorGreetingEn: 'Hello film lover! What genre of movies do you enjoy most, and what is the last film you watched?',
      tutorGreetingAr: 'أهلاً بعاشق السينما! ما نوع الأفلام الذي تستمتع به أكثر، وما هو آخر فيلم شاهدته؟',
      tutorSuggestions: [
        'I love science fiction and psychological thrillers.',
        'I recently watched a fantastic historical drama.',
        'The cinematography and musical score were truly breathtaking.',
      ],
    );
  }

  // -----------------------------------------------------------------
  // 6. محتوى ألعاب الفيديو (Gaming & Esports)
  // -----------------------------------------------------------------
  static HobbyLessonContent _getGamingContent() {
    return const HobbyLessonContent(
      hobbyKey: 'gaming',
      hobbyTitleAr: 'ألعاب الفيديو والجيمينج',
      hobbyTitleEn: 'Gaming, Esports & Streaming',
      hobbyIcon: Icons.sports_esports_rounded,
      unitTitleAr: 'عالم الألعاب: الاستراتيجية، الأجهزة، واللعب الجماعي',
      unitTitleEn: 'Gaming World: Strategy, Hardware & Multiplayer',
      summaryAr: 'تعلم أهم مصطلحات التواصل مع اللاعبين بالإنجليزية، أسماء العتاد، الاستراتيجيات، والبطولات التنافسية.',
      vocabList: [
        {
          'word': 'Gameplay',
          'phonetic': '/ˈɡeɪmpleɪ/',
          'partOfSpeech': 'اسم (Noun)',
          'arabic': 'أسلوب وتجربة اللعب',
          'sentence': 'The new patch improved the gameplay mechanics significantly.',
          'sentenceAr': 'التحديث الجديد حسّن ميكانيكا وأسلوب اللعب بشكل ملحوظ.',
        },
        {
          'word': 'Multiplayer',
          'phonetic': '/ˈmʌltiˌpleɪə/',
          'partOfSpeech': 'صفة / اسم (Adj/Noun)',
          'arabic': 'لعب جماعي متعدد اللاعبين',
          'sentence': 'We play online multiplayer matches every weekend.',
          'sentenceAr': 'نلعب مباريات جماعية عبر الإنترنت في كل عطلة أسبوع.',
        },
        {
          'word': 'Strategy',
          'phonetic': '/ˈstrætədʒi/',
          'partOfSpeech': 'اسم (Noun)',
          'arabic': 'خطة استراتيجية للفوز',
          'sentence': 'A solid team strategy beats pure mechanical skill.',
          'sentenceAr': 'استراتيجية الفريق المتماسكة تتفوق على المهارة الفردية المجردة.',
        },
        {
          'word': 'Graphics',
          'phonetic': '/ˈɡræfɪks/',
          'partOfSpeech': 'اسم جمع (Noun)',
          'arabic': 'الرسوميات والجرافيكس',
          'sentence': 'The ray-tracing graphics look realistic and stunning.',
          'sentenceAr': 'رسوميات تتبع الأشعة تبدو واقعية ومبهرة للعين.',
        },
        {
          'word': 'Quest',
          'phonetic': '/kwɛst/',
          'partOfSpeech': 'اسم (Noun)',
          'arabic': 'مهمة أو مغامرة داخل اللعبة',
          'sentence': 'We completed the legendary main quest together.',
          'sentenceAr': 'أكملنا المهمة الرئيسية الأسطورية معاً.',
        },
        {
          'word': 'Lag',
          'phonetic': '/læɡ/',
          'partOfSpeech': 'اسم / فعل (Noun/Verb)',
          'arabic': 'تأخر الاستجابة (البطء)',
          'sentence': 'Low ping guarantees smooth gameplay without any lag.',
          'sentenceAr': 'زمن الاستجابة المنخفض يضمن لعباً سلساً دون أي تقطيع.',
        },
        {
          'word': 'Tournament',
          'phonetic': '/ˈtʊənəmənt/',
          'partOfSpeech': 'اسم (Noun)',
          'arabic': 'بطولة تنافسية (إي سبورتس)',
          'sentence': 'The global esports tournament has a massive prize pool.',
          'sentenceAr': 'البطولة العالمية للألعاب الإلكترونية تضم جوائز ضخمة.',
        },
        {
          'word': 'Inventory',
          'phonetic': '/ˈɪnvəntri/',
          'partOfSpeech': 'اسم (Noun)',
          'arabic': 'حقيبة الأدوات والمخزون',
          'sentence': 'Manage your inventory carefully before entering the dungeon.',
          'sentenceAr': 'نظم حقيبة مقتنياتك بعناية قبل دخول المنطقة المحظورة.',
        },
      ],
      phrasesList: [
        {
          'phraseEn': 'Good game, well played!',
          'phraseAr': 'مباراة رائعة، لعبتم ببراعة (GG WP)!',
          'tip': 'GG WP هي أشهر عبارة روح رياضية بين مجتمع اللاعبين عالمياً.',
        },
        {
          'phraseEn': 'Cover my back while I reload.',
          'phraseAr': 'قم بحمايتي ريثما أعيد شحن الذخيرة.',
          'tip': 'cover my back تعني توفير الحماية والتغطية لزميلك.',
        },
      ],
      dialogueLines: [
        {
          'speaker': 'Teammate',
          'en': 'Are you ready for the ranked tournament match?',
          'ar': 'هل أنت مستعد لمباراة البطولة المصنفة؟',
        },
        {
          'speaker': 'You',
          'en': 'Yes, my headset is connected and ping is very low.',
          'ar': 'نعم، سماعتي متصلة والـ ping منخفض جداً ومثالي.',
        },
        {
          'speaker': 'Teammate',
          'en': 'Great! Let us coordinate our positions and communicate clearly.',
          'ar': 'رائع! دعنا ننسق مراكزنا ونتواصل بوضوح عبر الصوت.',
        },
        {
          'speaker': 'You',
          'en': 'Understood. We will secure the objective together!',
          'ar': 'مفهوم. سنؤمن الهدف ونفوز معاً!',
        },
      ],
      flashcards: [
        {
          'word': 'Gameplay',
          'phonetic': '/ˈɡeɪmpleɪ/',
          'meaningAr': 'أسلوب وتجربة اللعب',
          'sentenceEn': 'The gameplay requires quick tactical reflexes.',
          'sentenceAr': 'يتطلب أسلوب اللعب ردود أفعال تكتيكية سريعة.',
          'box': 'الصندوق 1 • مراجعة يومية',
        },
      ],
      listeningSamples: [
        {
          'sentenceEn': 'Our squad communicated effectively to win the esports championship.',
          'sentenceAr': 'تواصل فريقنا بكفاءة عالية للتتويج ببطولة الألعاب الإلكترونية.',
          'phonetic': '/ˈaʊə skwɒd kəˈmjuːnɪkeɪtɪd ɪˈfɛktɪvli/',
          'context': 'الألعاب • البطولات والعمل الجماعي',
        },
      ],
      masteryQuestions: [
        {
          'questionEn': 'What phrase do gamers say to show respect after a match?',
          'questionAr': 'ما العبارة الشهيرة التي يقولها اللاعبون للتعبير عن الاحترام بعد المباراة؟',
          'options': ['Good game (GG)', 'Baggage claim', 'Boarding pass', 'Offside'],
          'correctIndex': 0,
          'explanation': 'Good game (GG) هي التحية الرياضية الأكثر انتشاراً.',
        },
      ],
      tutorScenarioId: 'gaming',
      tutorScenarioTitleAr: '🎮 استراتيجيات الألعاب والتعاون التنافسي',
      tutorGreetingEn: 'Hey there gamer! What platforms do you play on, and what is your favorite competitive title?',
      tutorGreetingAr: 'أهلاً يا بطل! على أي منصة تلعب عادة، وما هي لعبتك التنافسية المفضلة؟',
      tutorSuggestions: [
        'I mostly play tactical shooters on PC.',
        'I enjoy open-world RPG adventures with rich lore.',
        'Teamwork and clear communication are essential for victory.',
      ],
    );
  }

  // -----------------------------------------------------------------
  // 7. محتوى ريادة الأعمال والوظيفة (Business & Career)
  // -----------------------------------------------------------------
  static HobbyLessonContent _getBusinessContent() {
    return const HobbyLessonContent(
      hobbyKey: 'business',
      hobbyTitleAr: 'ريادة الأعمال والوظيفة والعمل الحر',
      hobbyTitleEn: 'Business, Career & Freelancing',
      hobbyIcon: Icons.business_center_rounded,
      unitTitleAr: 'بيئة الأعمال: المقابلات، الاجتماعات، والعقود',
      unitTitleEn: 'Business World: Meetings & Negotiations',
      summaryAr: 'تعلم أهم مصطلحات لغة الأعمال الإنجليزية الرسمية لإجراء المقابلات، التفاوض، وصياغة العقود باحترافية.',
      vocabList: [
        {
          'word': 'Deadline',
          'phonetic': '/ˈdɛdlaɪn/',
          'partOfSpeech': 'اسم (Noun)',
          'arabic': 'الموعد النهائي لتسليم العمل',
          'sentence': 'We must complete the project deliverables before the deadline.',
          'sentenceAr': 'يجب أن ننهي مخرجات المشروع قبل حلول الموعد النهائي.',
        },
        {
          'word': 'Negotiate',
          'phonetic': '/nɪˈɡəʊʃieɪt/',
          'partOfSpeech': 'فعل (Verb)',
          'arabic': 'يتفاوض على الشروط والأسعار',
          'sentence': 'Both companies met to negotiate a multi-year partnership contract.',
          'sentenceAr': 'اجتمعت الشركتان للتفاوض على عقد شراكة متعدد السنوات.',
        },
        {
          'word': 'Revenue',
          'phonetic': '/ˈrɛvənjuː/',
          'partOfSpeech': 'اسم (Noun)',
          'arabic': 'العائدات والأرباح المالية',
          'sentence': 'The company reported a 20% increase in quarterly revenue.',
          'sentenceAr': 'أعلنت الشركة عن زيادة بنسبة 20% في العائدات الفصلية.',
        },
        {
          'word': 'Client',
          'phonetic': '/ˈklaɪənt/',
          'partOfSpeech': 'اسم (Noun)',
          'arabic': 'العميل أو الزبون التجاري',
          'sentence': 'Client satisfaction is our highest organizational priority.',
          'sentenceAr': 'رضا العميل هو أولويتنا التنظيمية القصوى.',
        },
        {
          'word': 'Proposal',
          'phonetic': '/prəˈpəʊzl/',
          'partOfSpeech': 'اسم (Noun)',
          'arabic': 'عرض عمل / مقترح مشروع',
          'sentence': 'I will send you the finalized business proposal by Monday.',
          'sentenceAr': 'سأرسل لك مقترح العمل النهائي بحلول يوم الإثنين.',
        },
        {
          'word': 'Agreement',
          'phonetic': '/əˈɡriːmənt/',
          'partOfSpeech': 'اسم (Noun)',
          'arabic': 'اتفاقية أو عقد رسمي',
          'sentence': 'Both parties signed the confidentiality agreement.',
          'sentenceAr': 'وقع الطرفان على اتفاقية سرية المعلومات.',
        },
        {
          'word': 'Interview',
          'phonetic': '/ˈɪntəvjuː/',
          'partOfSpeech': 'اسم (Noun)',
          'arabic': 'مقابلة عمل رسمية',
          'sentence': 'Prepare well for your job interview tomorrow.',
          'sentenceAr': 'استعد جيداً لمقابلة عملك غداً.',
        },
        {
          'word': 'Budget',
          'phonetic': '/ˈbʌdʒɪt/',
          'partOfSpeech': 'اسم (Noun)',
          'arabic': 'الميزانية المخصصة',
          'sentence': 'We must stay strictly within the allocated quarterly budget.',
          'sentenceAr': 'يجب أن نلتزم تماماً بالميزانية الربع سنوية المحددة.',
        },
      ],
      phrasesList: [
        {
          'phraseEn': 'I look forward to collaborating with your esteemed organization.',
          'phraseAr': 'أتطلع للتعاون المثمر مع مؤسستكم الكريمة.',
          'tip': 'عبارة ختامية مهنية راقية جداً في المراسلات الإدارية.',
        },
        {
          'phraseEn': 'Could we schedule a follow-up meeting next week?',
          'phraseAr': 'هل يمكننا جدولة اجتماع متابعة الأسبوع القادم؟',
          'tip': 'follow-up meeting تعني اجتماع متابعة ما تم إنجازه.',
        },
      ],
      dialogueLines: [
        {
          'speaker': 'Interviewer',
          'en': 'Welcome to our office. Could you describe your professional background?',
          'ar': 'مرحباً بك في مكتبنا. هل يمكنك أن تصف خلفيتك المهنية؟',
        },
        {
          'speaker': 'You',
          'en': 'Certainly. I have five years of experience in project management and operations.',
          'ar': 'بكل تأكيد. لدي خمس سنوات من الخبرة في إدارة المشاريع والعمليات.',
        },
        {
          'speaker': 'Interviewer',
          'en': 'What is your approach when dealing with tight deadlines?',
          'ar': 'ما هو أسلوبك عند التعامل مع مواعيد التسليم الضيقة والحرجة؟',
        },
        {
          'speaker': 'You',
          'en': 'I prioritize high-impact tasks and maintain open communication with the team.',
          'ar': 'أرتب المهام ذات الأثر الأكبر أولاً وأحافظ على تواصل شفاف مع الفريق.',
        },
      ],
      flashcards: [
        {
          'word': 'Deadline',
          'phonetic': '/ˈdɛdlaɪn/',
          'meaningAr': 'الموعد النهائي للتسليم',
          'sentenceEn': 'Meeting the deadline is critical for client trust.',
          'sentenceAr': 'الالتزام بموعد التسليم أمر جوهري لبناء ثقة العميل.',
          'box': 'الصندوق 1 • مراجعة يومية',
        },
      ],
      listeningSamples: [
        {
          'sentenceEn': 'We reached a mutually beneficial agreement during the negotiations.',
          'sentenceAr': 'توصلنا إلى اتفاق متبادل المنفعة خلال المفاوضات التجارية.',
          'phonetic': '/wiː riːtʃt ə ˈmjuːtʃuəli ˌbɛnɪˈfɪʃl əˈɡriːmənt/',
          'context': 'الأعمال • المفاوضات والاتفاقيات الدولية',
        },
      ],
      masteryQuestions: [
        {
          'questionEn': 'Which word refers to the final date or time by which a project must be completed?',
          'questionAr': 'أي الكلمات تشير إلى التاريخ النهائي لتسليم العمل؟',
          'options': ['Deadline', 'Pitch', 'Striker', 'Dessert'],
          'correctIndex': 0,
          'explanation': 'Deadline هي الموعد النهائي لتسليم المهام.',
        },
      ],
      tutorScenarioId: 'interview',
      tutorScenarioTitleAr: '💼 مقابلات العمل واجتماعات الأعمال الاحترافية',
      tutorGreetingEn: 'Welcome to our international firm! We are interviewing candidates for our new role. Could you briefly introduce your top professional strengths?',
      tutorGreetingAr: 'مرحباً بك في شركتنا الدولية! نحن نجري مقابلات للمنصب الجديد. هل يمكنك باختصار تقديم أقوى نقاطك ومهاراتك المهنية؟',
      tutorSuggestions: [
        'I have a strong track record of delivering projects on time.',
        'My greatest strength is strategic problem solving and collaboration.',
        'I am adaptable, proactive, and committed to continuous learning.',
      ],
    );
  }

  // -----------------------------------------------------------------
  // 8. محتوى اللياقة البدنية والجيم (Fitness & Health)
  // -----------------------------------------------------------------
  static HobbyLessonContent _getFitnessContent() {
    return const HobbyLessonContent(
      hobbyKey: 'fitness',
      hobbyTitleAr: 'اللياقة البدنية والجيم والصحة',
      hobbyTitleEn: 'Fitness, Gym & Healthy Lifestyle',
      hobbyIcon: Icons.fitness_center_rounded,
      unitTitleAr: 'في الجيم: التمارين، التغذية، وبناء القوة',
      unitTitleEn: 'At the Gym: Workouts, Nutrition & Form',
      summaryAr: 'تعلم أسماء التمارين الرياضية، المجموعات العضلية، التغذية الصحية، والتوجيهات الصحيحة داخل الصالات الرياضية.',
      vocabList: [
        {
          'word': 'Workout',
          'phonetic': '/ˈwɜːkaʊt/',
          'partOfSpeech': 'اسم (Noun)',
          'arabic': 'حصة التمارين الرياضية',
          'sentence': 'I completed an intense 45-minute strength workout this morning.',
          'sentenceAr': 'أكملت حصة تمارين قوة مكثفة لمدة 45 دقيقة هذا الصباح.',
        },
        {
          'word': 'Muscle',
          'phonetic': '/ˈmʌsl/',
          'partOfSpeech': 'اسم (Noun)',
          'arabic': 'العضلة',
          'sentence': 'Adequate protein intake helps repair and build muscle tissue.',
          'sentenceAr': 'تناول كمية كافية من البروتين يساعد في استشفاء وبناء الأنسجة العضلية.',
        },
        {
          'word': 'Cardio',
          'phonetic': '/ˈkɑːdiəʊ/',
          'partOfSpeech': 'اسم (Noun)',
          'arabic': 'تمارين القلب واللياقة (كارديو)',
          'sentence': 'Running on the treadmill is great cardio for heart health.',
          'sentenceAr': 'الركض على جهاز المشي تمرين كارديو رائع لصحة القلب.',
        },
        {
          'word': 'Repetition',
          'phonetic': '/ˌrɛpɪˈtɪʃn/',
          'partOfSpeech': 'اسم (Noun)',
          'arabic': 'تكرار الحركة في التمرين (Rep)',
          'sentence': 'Perform three sets of twelve repetitions for each exercise.',
          'sentenceAr': 'قم بأداء ثلاث مجموعات بكل منها اثنا عشر تكراراً لكل تمرين.',
        },
        {
          'word': 'Hydrate',
          'phonetic': '/ˈhaɪdreɪt/',
          'partOfSpeech': 'فعل (Verb)',
          'arabic': 'يرطب الجسم بشرب الماء',
          'sentence': 'Always hydrate well before, during, and after your session.',
          'sentenceAr': 'احرص دائماً على شرب الماء الكافي قبل وأثناء وبعد تمرينك.',
        },
        {
          'word': 'Stretching',
          'phonetic': '/ˈstrɛtʃɪŋ/',
          'partOfSpeech': 'اسم (Noun)',
          'arabic': 'تمارين الإطالة والمرونة',
          'sentence': 'Post-workout stretching prevents stiffness and soreness.',
          'sentenceAr': 'تمارين الإطالة بعد الحصة تمنع الشد والتصلب العضلي.',
        },
        {
          'word': 'Protein',
          'phonetic': '/ˈprəʊtiːn/',
          'partOfSpeech': 'اسم (Noun)',
          'arabic': 'البروتين الغذائي',
          'sentence': 'Eggs, chicken breast, and lentils are rich sources of protein.',
          'sentenceAr': 'البيض وصدور الدجاج والعدس مصادر غنية بالبروتين.',
        },
        {
          'word': 'Dumbbell',
          'phonetic': '/ˈdʌmbɛl/',
          'partOfSpeech': 'اسم (Noun)',
          'arabic': 'أثقال اليد (الدمبل)',
          'sentence': 'He grabbed a pair of dumbbells to do bicep curls.',
          'sentenceAr': 'أمسك بزوج من أثقال الدمبل لأداء تمرين البايسبس.',
        },
      ],
      phrasesList: [
        {
          'phraseEn': 'How many sets do you have left on this machine?',
          'phraseAr': 'كم مجموعة متبقية لك على هذا الجهاز الرياضي؟',
          'tip': 'السؤال الأكثر استخداماً في الجيم لمعرفة إمكانية مشاركة الجهاز.',
        },
        {
          'phraseEn': 'Make sure you maintain proper form to avoid injury.',
          'phraseAr': 'تأكد من الحفاظ على الأداء الصحيح للحركة لتجنب الإصابة.',
          'tip': 'proper form تعني الطريقة السليمة ميكانيكياً لأداء التمرين.',
        },
      ],
      dialogueLines: [
        {
          'speaker': 'Trainer',
          'en': 'Good morning! What muscle group are we training today?',
          'ar': 'صباح الخير! أي مجموعة عضلية سنمرنها اليوم؟',
        },
        {
          'speaker': 'You',
          'en': 'Today is upper body and core day, focused on chest and back.',
          'ar': 'اليوم مخصص للجزء العلوي من الجسم، بالتركيز على الصدر والظهر.',
        },
        {
          'speaker': 'Trainer',
          'en': 'Excellent. Remember to warm up for five minutes before lifting heavy.',
          'ar': 'ممتاز. تذكر الإحماء لمدة خمس دقائق قبل رفع الأوزان الثقيلة.',
        },
        {
          'speaker': 'You',
          'en': 'Will do! I will do some light cardio on the rowing machine.',
          'ar': 'سأفعل ذلك حتماً! سأقوم ببعض الكارديو الخفيف على جهاز التجديف.',
        },
      ],
      flashcards: [
        {
          'word': 'Workout',
          'phonetic': '/ˈwɜːkaʊt/',
          'meaningAr': 'حصة التمرين الرياضي',
          'sentenceEn': 'Consistency in workout routines brings real results.',
          'sentenceAr': 'الاستمرار في جدول التمارين يصنع النتائج الحقيقية.',
          'box': 'الصندوق 1 • مراجعة يومية',
        },
      ],
      listeningSamples: [
        {
          'sentenceEn': 'Consistent training and balanced nutrition lead to lifelong health.',
          'sentenceAr': 'التدريب المنتظم والتغذية المتوازنة يقودان إلى صحة مستدامة مدى الحياة.',
          'phonetic': '/kənˈsɪstənt ˈtreɪnɪŋ ænd ˈbælənst njuːˈtrɪʃn/',
          'context': 'اللياقة • الصحة والتغذية السليمة',
        },
      ],
      masteryQuestions: [
        {
          'questionEn': 'Which word means the physical exercise session at the gym?',
          'questionAr': 'أي الكلمات تعني الحصة التدريبية الرياضية في الجيم؟',
          'options': ['Workout', 'Boarding pass', 'Repository', 'Recipe'],
          'correctIndex': 0,
          'explanation': 'Workout هي حصة التمارين الرياضية.',
        },
      ],
      tutorScenarioId: 'fitness',
      tutorScenarioTitleAr: '🏋️ مدرب اللياقة البدنية والتمارين الرياضية',
      tutorGreetingEn: 'Welcome to the gym! I am your personal fitness coach. What is your main health and training goal for this season?',
      tutorGreetingAr: 'مرحباً بك في الجيم! أنا مدرب لياقتك البدنية. ما هو هدفك الصحي والرياضي الأساسي لهذا الموسم؟',
      tutorSuggestions: [
        'I want to build lean muscle and increase overall endurance.',
        'My goal is to stay active, improve mobility, and lose weight.',
        'Could you advise me on the best nutrition plan for recovery?',
      ],
    );
  }

  // -----------------------------------------------------------------
  // 9. محتوى مخصص عند كتابة المستخدم لهواية خاصة (Custom Hobby)
  // -----------------------------------------------------------------
  static HobbyLessonContent _getCustomContent(String customText) {
    final title = customText.trim().isNotEmpty ? customText.trim() : 'هوايتك واهتمامك الخاص';
    return HobbyLessonContent(
      hobbyKey: 'custom',
      hobbyTitleAr: title,
      hobbyTitleEn: 'Personal Hobby & Passion',
      hobbyIcon: Icons.auto_awesome_rounded,
      unitTitleAr: 'محادثات ومفردات مخصصة في: $title',
      unitTitleEn: 'Customized Vocabulary & Everyday Practice',
      summaryAr: 'محتوى تم تخصيصه وتكييفه ليتناسب مع اهتمامك في "$title"، لممارسة الإنجليزية في مجالك المفضل.',
      vocabList: const [
        {
          'word': 'Passion',
          'phonetic': '/ˈpæʃn/',
          'partOfSpeech': 'اسم (Noun)',
          'arabic': 'الشغف والاهتمام العميق',
          'sentence': 'When you learn through your passion, you master the language faster.',
          'sentenceAr': 'عندما تتعلم عبر شغفك واهتمامك، تتقن اللغة بشكل أسرع.',
        },
        {
          'word': 'Practice',
          'phonetic': '/ˈpræktɪs/',
          'partOfSpeech': 'فعل / اسم (Verb/Noun)',
          'arabic': 'يمارس / ممارسة مستمرة',
          'sentence': 'Daily practice turns words into permanent memory.',
          'sentenceAr': 'الممارسة اليومية تحول الكلمات إلى ذاكرة دائمة.',
        },
        {
          'word': 'Improve',
          'phonetic': '/ɪmˈpruːv/',
          'partOfSpeech': 'فعل (Verb)',
          'arabic': 'يطور ويحسن',
          'sentence': 'You will improve step by step every single day.',
          'sentenceAr': 'سوف تتحسن خطوة بخطوة في كل يوم جديد.',
        },
        {
          'word': 'Skill',
          'phonetic': '/skɪl/',
          'partOfSpeech': 'اسم (Noun)',
          'arabic': 'المهارة والبراعة',
          'sentence': 'Fluency in English is a life-changing practical skill.',
          'sentenceAr': 'الطلاقة في الإنجليزية مهارة عملية تغير مجرى حياتك.',
        },
      ],
      phrasesList: const [
        {
          'phraseEn': 'I am truly passionate about learning and developing my skills.',
          'phraseAr': 'أنا شغوف حقاً بالتعلم وتطوير مهاراتي المستمرة.',
          'tip': 'passionate about تعبير رائع لإظهار الحماس لأي مجال.',
        },
      ],
      dialogueLines: const [
        {
          'speaker': 'Tutor',
          'en': 'Welcome! What inspires you most about your favorite hobby?',
          'ar': 'مرحباً بك! ما أكثر ما يلهمك في هوايتك واهتمامك المفضل؟',
        },
        {
          'speaker': 'You',
          'en': 'It gives me joy and allows me to express myself with creative freedom.',
          'ar': 'تمنحني السعادة وتتيح لي التعبير عن نفسي بحرية وإبداع.',
        },
      ],
      flashcards: const [
        {
          'word': 'Passion',
          'phonetic': '/ˈpæʃn/',
          'meaningAr': 'الشغف والاهتمام العميق',
          'sentenceEn': 'Follow your passion with daily dedication.',
          'sentenceAr': 'اتبع شغفك بالتزام يومي.',
          'box': 'الصندوق 1 • مراجعة يومية',
        },
      ],
      listeningSamples: const [
        {
          'sentenceEn': 'Dedication to your true passion unlocks new opportunities worldwide.',
          'sentenceAr': 'التفاني في شغفك الحقيقي يفتح أمامك آفاقاً جديدة حول العالم.',
          'phonetic': '/ˌdɛdɪˈkeɪʃn tuː jɔː truː ˈpæʃn ʌnˈlɒks njuː ˌɒpəˈtjuːnətiz/',
          'context': 'الشغف • الطموح والإنجاز الذاتي',
        },
      ],
      masteryQuestions: const [
        {
          'questionEn': 'Which word means deep enthusiasm and love for an activity?',
          'questionAr': 'أي الكلمات تعني الحماس والشغف العميق بنشاط معين؟',
          'options': ['Passion', 'Luggage', 'Delay', 'Offside'],
          'correctIndex': 0,
          'explanation': 'Passion تعني الشغف والحب العميق لمجال ما.',
        },
      ],
      tutorScenarioId: 'custom',
      tutorScenarioTitleAr: '🌟 محادثة خاصة حول شغفك واهتمامك الشخصي',
      tutorGreetingEn: 'Hello! I am excited to practice English with you in your favorite field. Tell me, what started your interest in this hobby?',
      tutorGreetingAr: 'أهلاً بك! أنا متحمس جداً لممارسة الإنجليزية معك في مجالك المفضل. أخبرني، كيف بدأت اهتمامك بهذه الهواية؟',
      tutorSuggestions: const [
        'I have been fascinated by this field since childhood.',
        'It helps me relax and think creatively after work.',
        'I want to learn English to connect with global communities.',
      ],
    );
  }
}
