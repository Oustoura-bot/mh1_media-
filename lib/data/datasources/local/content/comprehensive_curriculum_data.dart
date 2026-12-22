/// مكتبة المنهج التعليمي الشاملة لـ BeFahm
///
/// الأعداد ما كتكتبش هنا بشكل ثابت: كتتحسب من المحتوى وكيتحقق منها
/// فـ`test/unit/lesson_catalog_test.dart` (عدد الدروس، عدد مستويات CEFR،
/// وعدد أيام المسار). هاد التعليق كان كيقول 30 درساً و«أكثر من 100 عبارة»
/// و«من Pre-A1 إلى B2» حتى بقا المحتوى 100 درس ووصل حتى C1، فولى كيكذب.
///
/// تعمل 100% بدون اتصال بالإنترنت (Offline First) ومصممة للتخزين المباشر في Drift SQLite.

import '../../../../core/enums/cefr_level.dart';
import 'advanced_curriculum_data.dart';
import 'basics_curriculum_data.dart';

class CurriculumLessonData {
  final String id;
  final String topicKey;
  final String topicNameAr;
  final String topicNameEn;
  final int lessonNumber;
  final String cefrLevel;
  final String titleAr;
  final String titleEn;
  final String summaryAr;

  /// هدف تعليمي واضح للدرس: شنو خاص المتعلم يعرف يدير من بعد الدرس.
  /// اختياري حتى لا نغيّر الدروس الموجودة؛ إلا كان خاوي كيتعرض summaryAr.
  final String objectiveAr;
  final List<Map<String, String>> vocabulary; // 10+ words
  final List<Map<String, String>> phrases;    // 4+ phrases
  final List<Map<String, String>> dialogue;   // 6 lines
  final List<Map<String, dynamic>> exercises; // Mastery quiz questions

  /// شحال من كلمة من المفردات هي «أساسية» فالجلسة اليومية.
  /// الباقي كيتعرض فخانة «توسّع» وكيدخل للمراجعة من بعد، باش المبتدئ
  /// ما يحسش بواجب يحفظ 14 كلمة مرة وحدة.
  final int coreWordCount;

  /// ملاحظات استعمال: متى كنستعملو هاد التعبيرات، وشنو الفرق بيناتهم.
  /// اختيارية باش الدروس القديمة ما تتبدلش.
  final List<String> usageNotesAr;

  /// أخطاء شائعة: الغلط، الصح، وعلاش.
  final List<Map<String, String>> commonMistakes;

  const CurriculumLessonData({
    required this.id,
    required this.topicKey,
    required this.topicNameAr,
    required this.topicNameEn,
    required this.lessonNumber,
    required this.cefrLevel,
    required this.titleAr,
    required this.titleEn,
    required this.summaryAr,
    this.objectiveAr = '',
    required this.vocabulary,
    required this.phrases,
    required this.dialogue,
    required this.exercises,
    this.usageNotesAr = const [],
    this.commonMistakes = const [],
    this.coreWordCount = 8,
  });
}

class ComprehensiveCurriculumData {
  static const List<Map<String, String>> topics = [
    {'key': 'travel', 'nameAr': 'السفر والسياحة', 'nameEn': 'Travel & Tourism'},
    {'key': 'football', 'nameAr': 'كرة القدم والرياضة', 'nameEn': 'Football & Sports'},
    {'key': 'tech', 'nameAr': 'التقنية والبرمجة', 'nameEn': 'Technology & Coding'},
    {'key': 'work', 'nameAr': 'العمل والوظيفة', 'nameEn': 'Work & Business'},
    {'key': 'study', 'nameAr': 'الدراسة والتعليم', 'nameEn': 'Education & Study'},
    {'key': 'restaurant', 'nameAr': 'المطاعم وتناول الطعام', 'nameEn': 'Restaurant & Dining'},
    {'key': 'hotel', 'nameAr': 'الفنادق والإقامة', 'nameEn': 'Hotel & Accommodation'},
    {'key': 'shopping', 'nameAr': 'التسوق والمتاجر', 'nameEn': 'Shopping & Stores'},
    {'key': 'health', 'nameAr': 'الصحة والعيادة', 'nameEn': 'Health & Fitness'},
    {'key': 'daily_life', 'nameAr': 'الحياة اليومية', 'nameEn': 'Daily Life & Routines'},
    {'key': 'basics', 'nameAr': 'الأساسيات', 'nameEn': 'Everyday Basics'},
  ];

  /// كل الدروس: 44 درس مواضيع + 22 درس B1/B2 زايدين + 26 درس أساسيات = 92.
  ///
  /// الرحلة نفسها 60 يوماً (يوم لكل درس). الدروس الزايدين على الستين
  /// كيبقاو bonus، ولكن الهدف من التوسيع: المتعلم اللي عندو B1 يلقى
  /// 60 درساً فمستواه (A2–B2) بلا ما يعاود نفس الدروس.
  static List<CurriculumLessonData> get allLessons => [
        ..._topicLessons,
        ...AdvancedCurriculumData.lessons,
        ...BasicsCurriculumData.lessons,
      ];

  static final List<CurriculumLessonData> _topicLessons = [
    // ==========================================
    // 1. TRAVEL & TOURISM (3 الدروس)
    // ==========================================
    const CurriculumLessonData(
      id: 'lsn_tr_01',
      topicKey: 'travel',
      topicNameAr: 'السفر والسياحة',
      topicNameEn: 'Travel & Tourism',
      lessonNumber: 1,
      cefrLevel: 'A1',
      titleAr: 'في المطار: إنهاء إجراءات الصعود والأمتعة',
      titleEn: 'At the Airport: Check-in & Boarding Pass',
      summaryAr: 'المفردات الأساسية للتعامل مع موظف الطيران، استلام بطاقة الصعود وتحديد وزن الحقائب.',
      objectiveAr: 'هدف الدرس: بعد هذا الدرس تقدر تسجل فالمطار، تعطي جوازك وبطاقة الصعود، وتسول على البوابة ووزن الأمتعة.',
      vocabulary: [
        {'id': 'w_tr_01', 'en': 'passport', 'ar': 'جواز سفر', 'phonetic': '/ˈpɑːs.pɔːt/', 'example': 'Please keep your passport in your hand.'},
        {'id': 'w_tr_02', 'en': 'boarding pass', 'ar': 'بطاقة صعود الطائرة', 'phonetic': '/ˈbɔː.dɪŋ ˌpɑːs/', 'example': 'Scan your boarding pass at the gate.'},
        {'id': 'w_tr_03', 'en': 'luggage', 'ar': 'أمتعة / حقائب', 'phonetic': '/ˈlʌɡ.ɪdʒ/', 'example': 'Drop your luggage at counter number four.'},
        {'id': 'w_tr_04', 'en': 'departure gate', 'ar': 'بوابة المغادرة', 'phonetic': '/dɪˈpɑː.tʃər ɡeɪt/', 'example': 'Our departure gate is B12, next to the coffee shop.'},
        {'id': 'w_tr_05', 'en': 'flight', 'ar': 'رحلة طيران', 'phonetic': '/flaɪt/', 'example': 'Our flight is on time today.'},
        {'id': 'w_tr_06', 'en': 'customs', 'ar': 'الجمارك', 'phonetic': '/ˈkʌs.təmz/', 'example': 'You must declare valuables at customs.'},
        {'id': 'w_tr_07', 'en': 'terminal', 'ar': 'صالة المطار', 'phonetic': '/ˈtɜː.mɪ.nəl/', 'example': 'International flights depart from Terminal 2.'},
        {'id': 'w_tr_08', 'en': 'carry-on', 'ar': 'حقيبة يد للمقصورة', 'phonetic': '/ˈkæri ɒn/', 'example': 'Only one carry-on bag is permitted.'},
        {'id': 'w_tr_09', 'en': 'delay', 'ar': 'تأخير', 'phonetic': '/dɪˈleɪ/', 'example': 'There is a short delay due to fog.'},
        {'id': 'w_tr_10', 'en': 'destination', 'ar': 'الوجهة المقصودة', 'phonetic': '/ˌdes.tɪˈneɪ.ʃən/', 'example': 'Our final destination is London.'},
        {'id': 'w_cx_9001', 'en': 'baggage claim', 'ar': 'استلام الأمتعة', 'phonetic': '/ˈbæɡɪdʒ kleɪm/', 'example': 'Our bags are at baggage claim number three. Go to baggage claim after passport control.'},
        {'id': 'w_cx_9002', 'en': 'aisle seat', 'ar': 'مقعد فالممر', 'phonetic': '/aɪl siːt/', 'example': 'I asked for an aisle seat because I walk a lot. The aisle seat makes it easier to stand up.'},
        {'id': 'w_cx_9003', 'en': 'boarding time', 'ar': 'وقت الصعود', 'phonetic': '/ˈbɔːrdɪŋ taɪm/', 'example': 'Boarding time is printed on the boarding pass. Check the boarding time before you leave the lounge.'},
        {'id': 'w_cx_9004', 'en': 'immigration', 'ar': 'مراقبة الجوازات', 'phonetic': '/ˌɪmɪˈɡreɪʃən/', 'example': 'The queue at immigration was long. Immigration officers checked our documents carefully.'},
      ],
      phrases: [
        {'en': 'Could you please check my bags?', 'ar': 'هل يمكنك فحص حقائبي من فضلك؟'},
        {'en': 'Where is the security checkpoint?', 'ar': 'أين نقطة التفتيش الأمني؟'},
        {'en': 'Is this seat next to the window?', 'ar': 'هل هذا المقعد بجانب النافذة؟'},
        {'en': 'How long is the layover?', 'ar': 'كم مدة التوقف بين الرحلتين؟'},
      ],
      dialogue: [
        {'speaker': 'Agent', 'en': 'Good morning. May I see your passport and ticket?', 'ar': 'صباح الخير. هل يمكنني رؤية جواز سفرك وتذكرتك؟'},
        {'speaker': 'Traveler', 'en': 'Here they are. I have one suitcase to check in.', 'ar': 'تفضل. لدي حقيبة واحدة للشحن.'},
        {'speaker': 'Agent', 'en': 'Please place it on the scale. Perfect, twenty kilograms.', 'ar': 'يرجى وضعها على الميزان. ممتاز، عشرون كيلوغراماً.'},
        {'speaker': 'Traveler', 'en': 'Do you have an aisle seat available?', 'ar': 'هل يتوفر لديكم مقعد على الممر؟'},
        {'speaker': 'Agent', 'en': 'Yes, seat 14C. Here is your boarding pass.', 'ar': 'نعم، مقعد 14C. ها هي بطاقة صعودك.'},
        {'speaker': 'Traveler', 'en': 'Thank you so much. Have a great day!', 'ar': 'شكراً جزيلاً لك. يوماً سعيداً!'},
        {'speaker': 'Agent', 'en': 'Your flight departs from gate B12 at nine forty, and boarding closes twenty minutes before departure.', 'ar': 'رحلتك تنطلق من البوابة B12 على الساعة التاسعة وأربعين، ويُغلق الصعود عشرين دقيقة قبل الإقلاع.'},
        {'speaker': 'Traveler', 'en': 'How far is the gate from the security checkpoint?', 'ar': 'كم تبعد البوابة عن نقطة التفتيش الأمني؟'},
        {'speaker': 'Agent', 'en': 'About twelve minutes on foot, and a shuttle train runs every four minutes.', 'ar': 'حوالي اثنتي عشرة دقيقة سيراً على الأقدام، وهناك قطار مكوكي كل أربع دقائق.'},
        {'speaker': 'Traveler', 'en': 'My suitcase is two kilograms over the limit. What is the extra fee?', 'ar': 'حقيبتي تزيد كيلوغرامين عن الحد المسموح. كم تبلغ رسوم الوزن الزائد؟'},
        {'speaker': 'Agent', 'en': 'Twelve euros per extra kilogram, so twenty four euros in total. You can also move items into your hand luggage.', 'ar': 'اثنا عشر يورو لكل كيلوغرام زائد، أي أربعة وعشرون يورو في المجموع. يمكنك أيضاً نقل بعض الأشياء إلى حقيبتك اليدوية.'},
      ],
      exercises: [
        {
          'question': 'Which item is required to enter the airplane?',
          'options': ['Boarding pass', 'Receipt', 'Menu', 'Gym card'],
          'correctIndex': 0,
          'explanation': 'Boarding pass هي بطاقة صعود الطائرة المطلوبة للدخول.'
        },
      ],
      usageNotesAr: [
        '"May I see..." هي الصيغة المهذبة فالمطار، و"Can I see..." مقبولة ولكن أقل رسمية.',
        '"aisle seat" = مقعد على الممر، "window seat" = حدا الشرجم، و"middle seat" = فالنص.',
        'الوزن كيتقال "twenty kilograms" بلا "of"؛ و"two kilograms over the limit" = زايد جوج كيلو.',
      ],
      commonMistakes: [
        {'wrong': 'I have 20 kilograms luggage.', 'right': 'My luggage is 20 kilograms.', 'whyAr': 'الوزن كيتعطى كصفة للوزن نفسو، ماشي مفعول.'},
        {'wrong': 'I want a seat near window.', 'right': 'I want a window seat.', 'whyAr': 'التعبير الثابت هو "window seat" بلا "near".'},
      ],
    ),

    const CurriculumLessonData(
      id: 'lsn_tr_02',
      topicKey: 'travel',
      topicNameAr: 'السفر والسياحة',
      topicNameEn: 'Travel & Tourism',
      lessonNumber: 2,
      cefrLevel: 'A2',
      titleAr: 'المواصلات في المدينة: القطارات وسيارات الأجرة',
      titleEn: 'City Transit: Subways, Trains & Taxis',
      summaryAr: 'كيفية شراء تذاكر المترو، الاستفسار عن المحطات، وتوجيه سائق التاكسي.',
      objectiveAr: 'هدف الدرس: بعد هذا الدرس تقدر تشري تذكرة المترو، تسول على المحطة، وتعطي العنوان للسائق.',
      vocabulary: [
        {'id': 'w_tr_11', 'en': 'subway', 'ar': 'قطار الأنفاق / المترو', 'phonetic': '/ˈsʌb.weɪ/', 'example': 'Take the blue line on the subway.'},
        {'id': 'w_tr_12', 'en': 'ticket machine', 'ar': 'آلة شراء التذاكر', 'phonetic': '/ˈtɪk.ɪt məˌʃiːn/', 'example': 'You can pay by card at the ticket machine.'},
        {'id': 'w_tr_13', 'en': 'fare', 'ar': 'أجرة الركوب', 'phonetic': '/feər/', 'example': 'The standard bus fare is two dollars.'},
        {'id': 'w_tr_14', 'en': 'platform', 'ar': 'رصيف القطار', 'phonetic': '/ˈplæt.fɔːm/', 'example': 'The train arrives on platform three.'},
        {'id': 'w_tr_15', 'en': 'transfer', 'ar': 'تبديل الخط / تحويل', 'phonetic': '/trænsˈfɜːr/', 'example': 'Transfer to the red line at Central Station.'},
        {'id': 'w_tr_16', 'en': 'cab / taxi', 'ar': 'سيارة أجرة', 'phonetic': '/kæb/', 'example': 'We can hail a cab outside the hotel.'},
        {'id': 'w_tr_17', 'en': 'meter', 'ar': 'عداد التاكسي', 'phonetic': '/ˈmiː.tər/', 'example': 'Please turn on the meter.'},
        {'id': 'w_tr_18', 'en': 'commute', 'ar': 'التنقل اليومي للعمل', 'phonetic': '/kəˈmjuːt/', 'example': 'The morning commute takes thirty minutes.'},
        {'id': 'w_tr_19', 'en': 'schedule', 'ar': 'جدول المواعيد', 'phonetic': '/ˈʃedʒ.uːl/', 'example': 'Check the weekend train schedule.'},
        {'id': 'w_tr_20', 'en': 'route', 'ar': 'مسار الرحلة', 'phonetic': '/ruːt/', 'example': 'This is the fastest bus route.'},
        {'id': 'w_cx_9005', 'en': 'rush hour', 'ar': 'ساعة الذروة', 'phonetic': '/rʌʃ ˈaʊər/', 'example': 'The metro is full during rush hour. Avoid the taxi at rush hour if you can.'},
        {'id': 'w_cx_9006', 'en': 'return ticket', 'ar': 'تذكرة ذهاب وإياب', 'phonetic': '/rɪˈtɜːrn ˈtɪkɪt/', 'example': 'A return ticket is cheaper than two single tickets. I bought a return ticket to Rabat.'},
        {'id': 'w_cx_9007', 'en': 'bus stop', 'ar': 'محطة الطوبيس', 'phonetic': '/bʌs stɑːp/', 'example': 'The bus stop is right outside the hotel. Wait for me at the bus stop.'},
        {'id': 'w_cx_9008', 'en': 'driver', 'ar': 'السواق', 'phonetic': '/ˈdraɪvər/', 'example': 'The driver told us the route. Ask the driver where to get off.'},
      ],
      phrases: [
        {'en': 'Which train goes to the city center?', 'ar': 'أي قطار يتجه إلى وسط المدينة؟'},
        {'en': 'Please drop me off at this address.', 'ar': 'يرجى إنزالي عند هذا العنوان.'},
        {'en': 'How many stops until the museum?', 'ar': 'كم محطة متبقية حتى المتحف؟'},
        {'en': 'Keep the change, please.', 'ar': 'احتفظ بالباقي من فضلك.'},
      ],
      dialogue: [
        {'speaker': 'Passenger', 'en': 'Excuse me, does this train stop at Victoria Station?', 'ar': 'عفواً، هل يتوقف هذا القطار في محطة فيكتوريا؟'},
        {'speaker': 'Attendant', 'en': 'No, this is an express train. You need line 4.', 'ar': 'لا، هذا قطار سريع. أنت بحاجة للخط الرابع.'},
        {'speaker': 'Passenger', 'en': 'Where can I buy a day transit pass?', 'ar': 'أين يمكنني شراء تذكرة مرور يومية؟'},
        {'speaker': 'Attendant', 'en': 'At the green automated kiosk over there.', 'ar': 'عند الكشك الأخضر الآلي هناك.'},
        {'speaker': 'Passenger', 'en': 'Does it accept contactless bank cards?', 'ar': 'هل تقبل البطاقات البنكية اللاسلكية؟'},
        {'speaker': 'Attendant', 'en': 'Yes, or you can just tap your phone at the turnstile.', 'ar': 'نعم، أو يمكنك تمرير هاتفك عند البوابة الدوارة.'},
        {'speaker': 'Passenger', 'en': 'How often does line 4 run at this hour?', 'ar': 'كل شحال كيدوز الخط الرابع فهاد الساعة؟'},
        {'speaker': 'Attendant', 'en': 'Every six to eight minutes until midnight, then every twenty minutes.', 'ar': 'كل ست إلى ثماني دقائق حتى منتصف الليل، ومن بعد كل عشرين دقيقة.'},
        {'speaker': 'Passenger', 'en': 'Does the day pass cover buses and the tram as well?', 'ar': 'هل تذكرة اليوم كتشمل الطوبيسات والطرامواي حتى هما؟'},
        {'speaker': 'Attendant', 'en': 'It covers buses, trams and the metro inside zones one and two.', 'ar': 'كتشمل الطوبيسات والطرامواي والمترو داخل المنطقتين واحدة واثنين.'},
        {'speaker': 'Passenger', 'en': 'How much is it for a student?', 'ar': 'شحال كتدير للطالب؟'},
        {'speaker': 'Attendant', 'en': 'Four euros fifty with a student card, and children under six travel free.', 'ar': 'أربعة يورو ونصف ببطاقة الطالب، والأطفال أقل من ستة سنين كيسافرو بالمجان.'},
      ],
      exercises: [
        {
          'question': 'When taking a taxi, what measures the cost?',
          'options': ['The meter', 'The compass', 'The engine', 'The mirror'],
          'correctIndex': 0,
          'explanation': 'The meter هو عداد سيارة الأجرة لحساب التكلفة.'
        },
      ],
      usageNotesAr: [
        '"day pass" = تذكرة نهار كامل، "single" = مرة وحدة، "return" = روح وجيئة.',
        '"platform" = الرصيف، و"line" (بريطاني) ولا "line" فالمترو = الخط.',
        '"contactless" = بلا تلامس، كتقرّب الكارت ولا التيليفون وخلاص.',
      ],
      commonMistakes: [
        {'wrong': 'The train stops in Victoria.', 'right': 'The train stops at Victoria.', 'whyAr': 'مع المحطات كنستعملو "at".'},
        {'wrong': 'I buyed a ticket.', 'right': 'I bought a ticket.', 'whyAr': '"buy" فعل شاذ: buy / bought.'},
      ],
    ),

    const CurriculumLessonData(
      id: 'lsn_tr_03',
      topicKey: 'travel',
      topicNameAr: 'السفر والسياحة',
      topicNameEn: 'Travel & Tourism',
      lessonNumber: 3,
      cefrLevel: 'B1',
      titleAr: 'استكشاف المعالم السياحية والجولات الإرشادية',
      titleEn: 'Sightseeing, Historical Landmarks & Guided Tours',
      summaryAr: 'وصف المعالم الأثرية، حجز جولة مع مرشد، والتعرف على التراث الثقافي.',
      objectiveAr: 'هدف الدرس: بعد هذا الدرس تقدر تحجز جولة مع مرشد وتوصف معلم سياحي وتفهم شرحه.',
      vocabulary: [
        {'id': 'w_tr_21', 'en': 'landmark', 'ar': 'معلم بارز / أثر شهير', 'phonetic': '/ˈlænd.mɑːk/', 'example': 'The Eiffel Tower is a global landmark.'},
        {'id': 'w_tr_22', 'en': 'guided tour', 'ar': 'جولة إرشادية سياحية', 'phonetic': '/ˌɡaɪ.dɪd ˈtʊər/', 'example': 'We booked a historical guided tour.'},
        {'id': 'w_tr_23', 'en': 'heritage', 'ar': 'تراث حضاري', 'phonetic': '/ˈher.ɪ.tɪdʒ/', 'example': 'This castle is a world heritage site.'},
        {'id': 'w_tr_24', 'en': 'monument', 'ar': 'نصب تذكاري', 'phonetic': '/ˈmɒn.jə.mənt/', 'example': 'Thousands visit the peace monument.'},
        {'id': 'w_tr_25', 'en': 'souvenir', 'ar': 'هدية تذكارية', 'phonetic': '/ˌsuː.vənˈɪər/', 'example': 'I bought handmade souvenirs for my family.'},
        {'id': 'w_tr_26', 'en': 'breathtaking', 'ar': 'مذهل يسلب الأنفاس', 'phonetic': '/ˈbreθˌteɪ.kɪŋ/', 'example': 'The mountain view is breathtaking.'},
        {'id': 'w_tr_27', 'en': 'admission fee', 'ar': 'رسوم الدخول', 'phonetic': '/ədˈmɪʃ.ən fiː/', 'example': 'The admission fee is ten euros on weekdays.'},
        {'id': 'w_tr_28', 'en': 'itinerary', 'ar': 'خطة مسار الرحلة', 'phonetic': '/aɪˈtɪn.ər.ər.i/', 'example': 'Our itinerary covers four cities in one week.'},
        {'id': 'w_tr_29', 'en': 'exhibition', 'ar': 'معرض فني أو تاريخي', 'phonetic': '/ˌek.sɪˈbɪʃ.ən/', 'example': 'The ancient sculpture exhibition opens today.'},
        {'id': 'w_tr_30', 'en': 'scenery', 'ar': 'مناظر طبيعية', 'phonetic': '/ˈsiː.nər.i/', 'example': 'Enjoy the picturesque coastal scenery.'},
        {'id': 'w_cx_9009', 'en': 'viewpoint', 'ar': 'بلاصة للرؤية', 'phonetic': '/ˈvjuːpɔɪnt/', 'example': 'The viewpoint offers a view of the whole city. We climbed up to the viewpoint at sunset.'},
        {'id': 'w_cx_9010', 'en': 'queue', 'ar': 'الصف', 'phonetic': '/kjuː/', 'example': 'There was a long queue for the museum. Join the queue on the left.'},
        {'id': 'w_cx_9011', 'en': 'local cuisine', 'ar': 'الماكلة المحلية', 'phonetic': '/ˈloʊkəl kwɪˈziːn/', 'example': 'The guide recommended the local cuisine. Trying local cuisine is part of the trip.'},
        {'id': 'w_cx_9012', 'en': 'guidebook', 'ar': 'دليل السفر', 'phonetic': '/ˈɡaɪdbʊk/', 'example': 'The guidebook lists the best monuments. I read the guidebook before the trip.'},
      ],
      phrases: [
        {'en': 'Could you recommend must-see attractions?', 'ar': 'هل يمكنك اقتراح معالم لا بد من زيارتها؟'},
        {'en': 'Are photos allowed inside the cathedral?', 'ar': 'هل التصوير مسموح داخل الكاتدرائية؟'},
        {'en': 'Does the ticket include an audio guide?', 'ar': 'هل تشمل التذكرة دليلاً صوتياً؟'},
        {'en': 'What time does the historic site close?', 'ar': 'في أي ساعة يُغلق الموقع التاريخي؟'},
      ],
      dialogue: [
        {'speaker': 'Visitor', 'en': 'Hello, we would like to join the two o’clock walking tour.', 'ar': 'مرحباً، نود الانضمام إلى جولة المشي في الثانية تماماً.'},
        {'speaker': 'Guide', 'en': 'Welcome! The tour lasts ninety minutes and covers Old Town.', 'ar': 'أهلاً بكم! تستغرق الجولة 90 دقيقة وتغطي البلدة القديمة.'},
        {'speaker': 'Visitor', 'en': 'Does it include admission into the ancient fortress?', 'ar': 'هل تتضمن رسوم الدخول للقلعة الأثرية؟'},
        {'speaker': 'Guide', 'en': 'Yes, everything is included in your booking voucher.', 'ar': 'نعم، كل شيء مشمول في قسيمة حجزكم.'},
        {'speaker': 'Visitor', 'en': 'Are headsets provided so we can hear clearly?', 'ar': 'هل تُقدم سماعات رأس لكي نسمع بوضوح؟'},
        {'speaker': 'Guide', 'en': 'Of course, here are two sanitized wireless receivers.', 'ar': 'بالتأكيد، تفضلا جهازي استقبال لاسلكيين معقمين.'},
        {'speaker': 'Visitor', 'en': 'How many people are on this tour today?', 'ar': 'شحال من واحد فهاد الجولة اليوم؟'},
        {'speaker': 'Guide', 'en': 'Fourteen, and we walk about two kilometres at a slow pace.', 'ar': 'أربعتاش، وكنمشيو حوالي جوج كيلومترات بخطوة هادية.'},
        {'speaker': 'Visitor', 'en': 'Is there a break in the middle?', 'ar': 'واش كاين استراحة فالنص؟'},
        {'speaker': 'Guide', 'en': 'We stop for twenty minutes at the cathedral square for coffee and photos.', 'ar': 'كنتوقفوا عشرين دقيقة فساحة الكاتدرائية للقهوة والتصاور.'},
        {'speaker': 'Visitor', 'en': 'What happens if it starts raining?', 'ar': 'شنو كيوقع إلا بدات الشتا؟'},
        {'speaker': 'Guide', 'en': 'The tour runs in light rain, and we refund the full price if we cancel.', 'ar': 'الجولة كتمشي فشتا خفيفة، وكنرجعو الثمن كامل إلا لغيناها.'},
      ],
      exercises: [
        {
          'question': 'What word describes a famous, recognizable historical building?',
          'options': ['Landmark', 'Invoice', 'Blueprint', 'Factory'],
          'correctIndex': 0,
          'explanation': 'Landmark هو المعلم البارز أو الأثر التاريخي الشهير.'
        },
      ],
      usageNotesAr: [
        '"walking tour" = جولة على الرجلين، "guided tour" = بمرشد.',
        '"admission" = رسم الدخول، "voucher" = قسيمة الحجز.',
        '"refund" = يرجعو ليك الفلوس، "reschedule" = تبدل الموعد.',
      ],
      commonMistakes: [
        {'wrong': 'The tour lasts during 90 minutes.', 'right': 'The tour lasts 90 minutes.', 'whyAr': '"last" ما كتحتاجش "during".'},
        {'wrong': 'We will visit the castle on the afternoon.', 'right': 'We will visit the castle in the afternoon.', 'whyAr': 'مع أجزاء النهار كنستعملو in ماشي on.'},
      ],
    ),

    // ==========================================
    // 2. FOOTBALL & SPORTS (3 الدروس)
    // ==========================================
    const CurriculumLessonData(
      id: 'lsn_fb_01',
      topicKey: 'football',
      topicNameAr: 'كرة القدم والرياضة',
      topicNameEn: 'Football & Sports',
      lessonNumber: 1,
      cefrLevel: 'A1',
      titleAr: 'الملعب ومراكز اللاعبين الأساسية',
      titleEn: 'The Pitch, Player Positions & Match Gear',
      summaryAr: 'أسماء أجزاء ملعب كرة القدم، أدوار الحارس والمدافع والمهاجم، ومعدات المباراة.',
      objectiveAr: 'هدف الدرس: بعد هذا الدرس تقدر تسمي مراكز اللاعبين وأجزاء الملعب وتشرح دور كل لاعب بجمل قصيرة.',
      vocabulary: [
        {'id': 'w_fb_01', 'en': 'pitch', 'ar': 'أرضية الملعب', 'phonetic': '/pɪtʃ/', 'example': 'The grass pitch looks immaculate.'},
        {'id': 'w_fb_02', 'en': 'goalkeeper', 'ar': 'حارس المرمى', 'phonetic': '/ˈɡəʊlˌkiː.pər/', 'example': 'The goalkeeper made a fingertip save.'},
        {'id': 'w_fb_03', 'en': 'striker', 'ar': 'المهاجم الصريح', 'phonetic': '/ˈstraɪ.kər/', 'example': 'The striker scored twenty goals this season.'},
        {'id': 'w_fb_04', 'en': 'defender', 'ar': 'المدافع', 'phonetic': '/dɪˈfen.dər/', 'example': 'Our central defender blocked the shot.'},
        {'id': 'w_fb_05', 'en': 'midfielder', 'ar': 'لاعب خط الوسط', 'phonetic': '/ˈmɪdˌfiːl.dər/', 'example': 'Midfielders control the tempo of play.'},
        {'id': 'w_fb_06', 'en': 'referee', 'ar': 'حكم المباراة', 'phonetic': '/ˌref.əˈriː/', 'example': 'The referee blew his whistle for kick-off.'},
        {'id': 'w_fb_07', 'en': 'whistle', 'ar': 'صافرة الحكم', 'phonetic': '/ˈwɪs.əl/', 'example': 'The final whistle ended the contest.'},
        {'id': 'w_fb_08', 'en': 'jersey', 'ar': 'قميص الفريق', 'phonetic': '/ˈdʒɜː.zi/', 'example': 'He swapped jerseys with the opponent.'},
        {'id': 'w_fb_09', 'en': 'shin guards', 'ar': 'واقيات الساق', 'phonetic': '/ʃɪn ɡɑːdz/', 'example': 'Shin guards protect players from injury.'},
        {'id': 'w_fb_10', 'en': 'cleats / boots', 'ar': 'حذاء كرة القدم ذو المسامير', 'phonetic': '/kliːts/', 'example': 'He laced up his firm-ground boots.'},
        {'id': 'w_cx_9013', 'en': 'captain', 'ar': 'الكابتن', 'phonetic': '/ˈkæptɪn/', 'example': 'The captain spoke to the referee. The captain leads the team onto the pitch.'},
        {'id': 'w_cx_9014', 'en': 'winger', 'ar': 'الجناح', 'phonetic': '/ˈwɪŋər/', 'example': 'The winger crossed the ball perfectly. Our winger is very fast.'},
        {'id': 'w_cx_9015', 'en': 'full-back', 'ar': 'الظهير', 'phonetic': '/fʊl bæk/', 'example': 'The full-back stopped the winger. He plays as a full-back on the right.'},
        {'id': 'w_cx_9016', 'en': 'goal line', 'ar': 'خط المرمى', 'phonetic': '/ɡoʊl laɪn/', 'example': 'The defender cleared the ball off the goal line. The keeper stayed near the goal line.'},
      ],
      phrases: [
        {'en': 'Who is playing as striker today?', 'ar': 'من يلعب كمهاجم اليوم؟'},
        {'en': 'Pass the ball quickly to the wing!', 'ar': 'مرر الكرة بسرعة إلى الجناح!'},
        {'en': 'That was an incredible save!', 'ar': 'كان ذلك تصدياً خارقاً!'},
        {'en': 'What time is kick-off tonight?', 'ar': 'في أي وقت تنطلق صافرة البداية الليلة؟'},
      ],
      dialogue: [
        {'speaker': 'Coach', 'en': 'Listen up team, today we play with high pressing.', 'ar': 'استمعوا جيداً يا فريق، اليوم سنلعب بضغط عالٍ.'},
        {'speaker': 'Captain', 'en': 'Understood coach. Who takes the set pieces?', 'ar': 'مفهوم يا كابتن. من سينفذ الكرات الثابتة؟'},
        {'speaker': 'Coach', 'en': 'Karim takes corners, and Omar shoots direct free kicks.', 'ar': 'كريم ينفذ الركنيات، وعمر يسدد الركلات الحرة المباشرة.'},
        {'speaker': 'Captain', 'en': 'What about our defensive shape on counters?', 'ar': 'ماذا عن شكلنا الدفاعي في المرتدات؟'},
        {'speaker': 'Coach', 'en': 'Midfielders must track back immediately when we lose possession.', 'ar': 'على لاعبي الوسط التراجع فوراً عند فقدان الكرة.'},
        {'speaker': 'Captain', 'en': 'Let’s give everything on the pitch and win!', 'ar': 'لنقدم كل ما نملك في الملعب ونفز!'},
        {'speaker': 'Captain', 'en': 'Who marks their best striker in the first half?', 'ar': 'من يراقب مهاجمهم الأفضل في الشوط الأول؟'},
        {'speaker': 'Coach', 'en': 'Our centre back marks him, and the goalkeeper stays high to cut long balls.', 'ar': 'قلب دفاعنا يراقبه، وحارس المرمى يبقى متقدماً لقطع الكرات الطويلة.'},
        {'speaker': 'Captain', 'en': 'When do we press and when do we drop back?', 'ar': 'متى نضغط ومتى نتراجع؟'},
        {'speaker': 'Coach', 'en': 'Press in their half for the first fifteen minutes, then drop into two compact lines.', 'ar': 'اضغطوا في نصفهم في أول خمس عشرة دقيقة، ثم تراجعوا إلى خطين متقاربين.'},
        {'speaker': 'Captain', 'en': 'And if we win the ball on the wing?', 'ar': 'وإذا استرجعنا الكرة على الجناح؟'},
        {'speaker': 'Coach', 'en': 'Play a low cross to the near post. Their keeper struggles with low balls.', 'ar': 'العبي عرضية منخفضة إلى القائم القريب. حارسهم يعاني مع الكرات المنخفضة.'},
      ],
      exercises: [
        {
          'question': 'Which player is allowed to handle the ball with hands inside the penalty box?',
          'options': ['Goalkeeper', 'Striker', 'Midfielder', 'Referee'],
          'correctIndex': 0,
          'explanation': 'Goalkeeper (حارس المرمى) هو اللاعب الوحيد المسموح له بلمس الكرة بيده داخل منطقته.'
        },
      ],
      usageNotesAr: [
        '"press" فالكرة = يضغط على الخصم، و"drop back" = يتراجعو للدفاع.',
        '"set pieces" كتجمع الركنيات والركلات الحرة والرميات الجانبية.',
        'اللاعب كيتسمى بـ"centre back" (قلب الدفاع) و"holding midfielder" (لاعب الارتكاز).',
      ],
      commonMistakes: [
        {'wrong': 'He plays in the middle back.', 'right': 'He plays as a centre back.', 'whyAr': 'المركز عندو سمية ثابتة فالكرة.'},
        {'wrong': 'We made a pressure high.', 'right': 'We pressed high.', 'whyAr': 'الضغط فعل، ماشي اسم هكا.'},
      ],
    ),

    const CurriculumLessonData(
      id: 'lsn_fb_02',
      topicKey: 'football',
      topicNameAr: 'كرة القدم والرياضة',
      topicNameEn: 'Football & Sports',
      lessonNumber: 2,
      cefrLevel: 'A2',
      titleAr: 'أحداث المباراة: التمرير، الأهداف، والبطاقات',
      titleEn: 'Match Events: Passing, Fouls & Yellow Cards',
      summaryAr: 'مصطلحات مجريات المباراة، الركلات الركنية وركلات الجزاء، والأخطاء التحكيمية.',
      objectiveAr: 'هدف الدرس: بعد هذا الدرس تقدر تحكي أحداث المباراة: الأهداف، البطاقات، والركلات.',
      vocabulary: [
        {'id': 'w_fb_11', 'en': 'penalty kick', 'ar': 'ركلة جزاء', 'phonetic': '/ˈpen.əl.ti kɪk/', 'example': 'He took the penalty kick with ice in his veins.'},
        {'id': 'w_fb_12', 'en': 'corner kick', 'ar': 'ركلة ركنية', 'phonetic': '/ˈkɔː.nər kɪk/', 'example': 'His corner kick landed in the six-yard box.'},
        {'id': 'w_fb_13', 'en': 'foul', 'ar': 'مخالفة / خطأ', 'phonetic': '/faʊl/', 'example': 'The referee awarded a free kick for a late foul.'},
        {'id': 'w_fb_14', 'en': 'offside', 'ar': 'تسلل', 'phonetic': '/ˌɒfˈsaɪd/', 'example': 'The goal was disallowed because of an offside trap.'},
        {'id': 'w_fb_15', 'en': 'yellow card', 'ar': 'بطاقة صفراء (إنذار)', 'phonetic': '/ˌjel.əʊ ˈkɑːd/', 'example': 'He received a yellow card for persistent tackling.'},
        {'id': 'w_fb_16', 'en': 'equalizer', 'ar': 'هدف التعادل', 'phonetic': '/ˈiː.kwə.laɪ.zər/', 'example': 'They scored a dramatic stoppage-time equalizer.'},
        {'id': 'w_fb_17', 'en': 'substitute', 'ar': 'لاعب بديل', 'phonetic': '/ˈsʌb.stɪ.tʃuːt/', 'example': 'The substitute warmed up for ten minutes.'},
        {'id': 'w_fb_18', 'en': 'stoppage time', 'ar': 'الوقت بدل الضائع', 'phonetic': '/ˈstɒp.ɪdʒ taɪm/', 'example': 'Five minutes of stoppage time were added.'},
        {'id': 'w_fb_19', 'en': 'header', 'ar': 'ضربة رأسية', 'phonetic': '/ˈhed.ər/', 'example': 'A powerful header into the top corner.'},
        {'id': 'w_fb_20', 'en': 'dribble', 'ar': 'مراوغة بالكرة', 'phonetic': '/ˈdrɪb.əl/', 'example': 'He dribbled past two defenders with ease.'},
        {'id': 'w_cx_9017', 'en': 'free kick', 'ar': 'ضربة حرة', 'phonetic': '/friː kɪk/', 'example': 'They scored from a free kick. The free kick hit the wall.'},
        {'id': 'w_cx_9018', 'en': 'handball', 'ar': 'لمسة اليد', 'phonetic': '/ˈhændbɔːl/', 'example': 'The referee gave a handball. It was not a handball in my opinion.'},
        {'id': 'w_cx_9019', 'en': 'injury time', 'ar': 'الوقت البديل', 'phonetic': '/ˈɪndʒəri taɪm/', 'example': 'They scored in injury time. The board showed five minutes of injury time.'},
        {'id': 'w_cx_9020', 'en': 'substitution', 'ar': 'التغيير', 'phonetic': '/ˌsʌbstɪˈtuːʃən/', 'example': 'The coach made a substitution at half time. The substitution changed the game.'},
      ],
      phrases: [
        {'en': 'Was that contact inside the penalty box?', 'ar': 'هل كان الاحتكاك داخل منطقة الجزاء؟'},
        {'en': 'The referee is checking the video monitor.', 'ar': 'الحكم يفحص شاشة الفار الميدانية.'},
        {'en': 'What a curling strike from outside the box!', 'ar': 'يا لها من تسديدة لولبية من خارج المنطقة!'},
        {'en': 'They share the points after a thrilling draw.', 'ar': 'اقتسم الفريقان النقاط بعد تعادل مثير.'},
      ],
      dialogue: [
        {'speaker': 'Commentator 1', 'en': 'And here comes the counter-attack down the right flank!', 'ar': 'وها هي الهجمة المرتدة تنطلق عبر الجناح الأيمن!'},
        {'speaker': 'Commentator 2', 'en': 'He crosses the ball into the crowded penalty area!', 'ar': 'يرسل كرة عرضية داخل منطقة الجزاء المكتظة!'},
        {'speaker': 'Commentator 1', 'en': 'GOAL! A sensational diving header into the net!', 'ar': 'هدف! رأسية طائرة خيالية تستقر في الشباك!'},
        {'speaker': 'Commentator 2', 'en': 'Wait, the linesman has raised his yellow flag.', 'ar': 'لحظة، حكم الراية رفع رايته الصفراء.'},
        {'speaker': 'Commentator 1', 'en': 'Is he offside? Let’s look at the slow-motion replay.', 'ar': 'هل كان متسللاً؟ دعونا نشاهد الإعادة بالحركة البطيئة.'},
        {'speaker': 'Commentator 2', 'en': 'No, he timed his run perfectly. The goal stands!', 'ar': 'لا، لقد وقت انطلاقته ببراعة. الهدف محتسب شرعياً!'},
        {'speaker': 'Commentator 2', 'en': 'The referee is checking with the video assistant before he decides.', 'ar': 'الحكم كيراجع مع المساعد بالفيديو قبل ما يقرر.'},
        {'speaker': 'Commentator 1', 'en': 'The replay shows his shoulder was level with the last defender.', 'ar': 'الإعادة كتبين بلي كتفو كان فمحاذاة آخر مدافع.'},
        {'speaker': 'Commentator 2', 'en': 'So the goal stands, and the score is two one.', 'ar': 'إذن الهدف محتسب، والنتيجة جوج لواحد.'},
        {'speaker': 'Commentator 1', 'en': 'That is his ninth league goal of the season.', 'ar': 'هادا هو الهدف التاسع ديالو فالدوري هاد الموسم.'},
        {'speaker': 'Commentator 2', 'en': 'And the fourth official signals four minutes of added time.', 'ar': 'والحكم الرابع كيشير لأربع دقائق وقت بدل ضائع.'},
        {'speaker': 'Commentator 1', 'en': 'Can they find one last attack in these four minutes?', 'ar': 'واش يقدرو يلقاو هجمة أخيرة فهاد الأربع دقائق؟'},
      ],
      exercises: [
        {
          'question': 'What is awarded when a defending team kicks the ball over their own goal line?',
          'options': ['Corner kick', 'Throw-in', 'Penalty kick', 'Offside'],
          'correctIndex': 0,
          'explanation': 'Corner kick (ركلة ركنية) تُحتسب عندما تخرج الكرة خلف خط المرمى من المدافع.'
        },
      ],
      usageNotesAr: [
        '"offside" = متسلل، "VAR" = المساعد بالفيديو، "added time" = الوقت بدل الضائع.',
        '"header" = ضربة بالراس، "volley" = ضربة فالهوا، "own goal" = هدف فعمره.',
        '"the goal stands" = الهدف محتسب، "it is disallowed" = تلغى.',
      ],
      commonMistakes: [
        {'wrong': 'The goal was cancelled.', 'right': 'The goal was disallowed.', 'whyAr': 'فالكرة كنقولو "disallowed".'},
        {'wrong': 'He made a foul on him.', 'right': 'He fouled him.', 'whyAr': '"foul" فعل مباشر.'},
      ],
    ),

    const CurriculumLessonData(
      id: 'lsn_fb_03',
      topicKey: 'football',
      topicNameAr: 'كرة القدم والرياضة',
      topicNameEn: 'Football & Sports',
      lessonNumber: 3,
      cefrLevel: 'B1',
      titleAr: 'التحليل التكتيكي وإدارة المباريات الكبرى',
      titleEn: 'Tactical Analysis, Formations & Post-Match Debrief',
      summaryAr: 'شرح الخطط التكتيكية (4-3-3، 3-5-2)، الاستحواذ، والتحليل الفني في استوديوهات التحليل.',
      objectiveAr: 'هدف الدرس: بعد هذا الدرس تقدر تشرح خطة الفريق وتناقش الاستحواذ والأداء فاستوديو التحليل.',
      vocabulary: [
        {'id': 'w_fb_21', 'en': 'formation', 'ar': 'التشكيل / الخطة التكتيكية', 'phonetic': '/fɔːˈmeɪ.ʃən/', 'example': 'They switched to a 4-3-3 attacking formation.'},
        {'id': 'w_fb_22', 'en': 'possession', 'ar': 'نسبة الاستحواذ على الكرة', 'phonetic': '/pəˈzeʃ.ən/', 'example': 'Our team enjoyed sixty percent ball possession.'},
        {'id': 'w_fb_23', 'en': 'counter-press', 'ar': 'الضغط العكسي الفوري (Gegenpressing)', 'phonetic': '/ˈkaʊn.tər pres/', 'example': 'Their aggressive counter-press forced turnovers.'},
        {'id': 'w_fb_24', 'en': 'clean sheet', 'ar': 'شباك نظيفة (بدون أهداف)', 'phonetic': '/ˌkliːn ˈʃiːt/', 'example': 'The keeper kept his twelfth clean sheet.'},
        {'id': 'w_fb_25', 'en': 'derby match', 'ar': 'مباراة ديربي محلية', 'phonetic': '/ˈdɑː.bi mætʃ/', 'example': 'The derby match is always intense and heated.'},
        {'id': 'w_fb_26', 'en': 'silverware / trophy', 'ar': 'الألقاب والبطولات الكبرى', 'phonetic': '/ˈsɪl.və.weər/', 'example': 'The manager lifted three major trophies this term.'},
        {'id': 'w_fb_27', 'en': 'relegation', 'ar': 'الهبوط لدوري الدرجة الأدنى', 'phonetic': '/ˌrel.ɪˈɡeɪ.ʃən/', 'example': 'They fought hard to avoid relegation.'},
        {'id': 'w_fb_28', 'en': 'transfer window', 'ar': 'سوق الانتقالات الصيفي أو الشتوي', 'phonetic': '/ˈtræns.fɜː ˌwɪn.dəʊ/', 'example': 'They broke the record in the last hour of the transfer window.'},
        {'id': 'w_fb_29', 'en': 'scout', 'ar': 'كشاف المواهب الرياضية', 'phonetic': '/skaʊt/', 'example': 'European scouts monitored the young prodigy.'},
        {'id': 'w_fb_30', 'en': 'work rate', 'ar': 'المعدل البدني والجهد المبذول', 'phonetic': '/ˈwɜːk reɪt/', 'example': 'His extraordinary work rate inspired the squad.'},
        {'id': 'w_cx_9021', 'en': 'pressing', 'ar': 'الضغط', 'phonetic': '/ˈpresɪŋ/', 'example': 'Their pressing made it hard to pass. High pressing needs a lot of energy.'},
        {'id': 'w_cx_9022', 'en': 'set piece', 'ar': 'الكرة الثابتة', 'phonetic': '/set piːs/', 'example': 'They practise set pieces every week. The goal came from a set piece.'},
        {'id': 'w_cx_9023', 'en': 'high line', 'ar': 'الخط العالي', 'phonetic': '/haɪ laɪn/', 'example': 'A high line is risky against fast strikers. The coach changed to a high line in the second half.'},
        {'id': 'w_cx_9024', 'en': 'man-marking', 'ar': 'المراقبة الفردية', 'phonetic': '/mæn ˈmɑːrkɪŋ/', 'example': 'Man-marking stopped their best player. They switched from zonal to man-marking.'},
      ],
      phrases: [
        {'en': 'How did the tactical shift change the game?', 'ar': 'كيف غيّر التحول التكتيكي مجرى اللقاء؟'},
        {'en': 'They exploited the space behind full-backs.', 'ar': 'استغلوا المساحات الشاغرة خلف الأظهرة.'},
        {'en': 'The goalkeeper earned the man of the match award.', 'ar': 'استحق الحارس جائزة رجل المباراة.'},
        {'en': 'They showed tremendous mental resilience today.', 'ar': 'أظهروا مرونة ذهنية استثنائية اليوم.'},
      ],
      dialogue: [
        {'speaker': 'Analyst', 'en': 'Good evening. What was the tactical key to tonight’s victory?', 'ar': 'مساء الخير. ما هو المفتاح التكتيكي لفوز الليلة؟'},
        {'speaker': 'Manager', 'en': 'We noticed their center-backs struggled against pace.', 'ar': 'لاحظنا أن قلبي دفاعهم يعانيان أمام السرعة.'},
        {'speaker': 'Analyst', 'en': 'So you instructed your wingers to cut inside?', 'ar': 'لذا وجهت أجنحتك للتوغل نحو العمق؟'},
        {'speaker': 'Manager', 'en': 'Exactly. That created two-on-one overloads in the half-spaces.', 'ar': 'تماماً. مما خلق زيادة عددية في المساحات النصفية.'},
        {'speaker': 'Analyst', 'en': 'Are you confident ahead of next week’s championship final?', 'ar': 'هل أنت واثق قبل نهائي البطولة الأسبوع المقبل؟'},
        {'speaker': 'Manager', 'en': 'We respect our opponents, but our preparation is complete.', 'ar': 'نحترم خصمنا، لكن تحضيراتنا مكتملة تماماً.'},
        {'speaker': 'Analyst', 'en': 'What did you change at half time?', 'ar': 'شنو بدلتي فما بين الشوطين؟'},
        {'speaker': 'Manager', 'en': 'We moved the holding midfielder five metres higher to press their playmaker.', 'ar': 'حركنا لاعب الارتكاز خمسة أمتار للقدام باش يضغط على صانع ألعابهم.'},
        {'speaker': 'Analyst', 'en': 'And the substitution in the seventieth minute?', 'ar': 'والتبديل فالدقيقة السبعين؟'},
        {'speaker': 'Manager', 'en': 'Fresh legs on the left, because their right back was already on a yellow card.', 'ar': 'رجلين جديدين فاليسار، حيت الظهير الأيمن ديالهم كان عندو كارتة صفرا.'},
        {'speaker': 'Analyst', 'en': 'How do you prepare for the final?', 'ar': 'كيفاش كتحضرو للنهائي؟'},
        {'speaker': 'Manager', 'en': 'Two recovery days, then set pieces and penalties for the rest of the week.', 'ar': 'جوج نهار ديال الاسترجاع، ومن بعد الكرات الثابتة والضربات الترجيحية باقي الأسبوع.'},
      ],
      exercises: [
        {
          'question': 'What does keeping a "clean sheet" mean in football?',
          'options': ['Conceding zero goals', 'Washing uniforms', 'Getting no cards', 'Scoring five goals'],
          'correctIndex': 0,
          'explanation': 'Clean sheet يعني خروج الفريق دون استقبال أي هدف في شباكه.'
        },
      ],
      usageNotesAr: [
        '"half time" = ما بين الشوطين، "full time" = نهاية الماتش.',
        '"substitution" = تبديل، "yellow card" = إنذار.',
        '"overload" = زيادة عددية فجهة وحدة.',
      ],
      commonMistakes: [
        {'wrong': 'We changed the player at the half time.', 'right': 'We changed the player at half time.', 'whyAr': 'بلا "the" فهاد التعبير.'},
        {'wrong': 'He was in a yellow card.', 'right': 'He was on a yellow card.', 'whyAr': 'كنقولو "on a yellow card".'},
      ],
    ),

    // ==========================================
    // 3. TECHNOLOGY & CODING (3 الدروس)
    // ==========================================
    const CurriculumLessonData(
      id: 'lsn_tc_01',
      topicKey: 'tech',
      topicNameAr: 'التقنية والبرمجة',
      topicNameEn: 'Technology & Coding',
      lessonNumber: 1,
      cefrLevel: 'A1',
      titleAr: 'أساسيات الكمبيوتر والإنترنت والبرمجيات',
      titleEn: 'Computer Basics, Internet & Software',
      summaryAr: 'المصطلحات التقنية اليومية: الشاشة، الملفات، الروابط، وتثبيت البرامج.',
      objectiveAr: 'هدف الدرس: بعد هذا الدرس تقدر تسمي أجزاء الكمبيوتر وتشرح الملفات والروابط وتثبيت برنامج بجمل بسيطة.',
      vocabulary: [
        {'id': 'w_tc_01', 'en': 'browser', 'ar': 'متصفح الإنترنت', 'phonetic': '/ˈbraʊ.zər/', 'example': 'Open your web browser and search.'},
        {'id': 'w_tc_02', 'en': 'password', 'ar': 'كلمة المرور', 'phonetic': '/ˈpɑːs.wɜːd/', 'example': 'Use a strong, complex password.'},
        {'id': 'w_tc_03', 'en': 'download', 'ar': 'تنزيل ملف أو برنامج', 'phonetic': '/ˌdaʊnˈləʊd/', 'example': 'Download the software installer.'},
        {'id': 'w_tc_04', 'en': 'upload', 'ar': 'رفع ملف إلى الخادم', 'phonetic': '/ʌpˈləʊd/', 'example': 'Upload your profile photo.'},
        {'id': 'w_tc_05', 'en': 'folder', 'ar': 'مجلد ملفات', 'phonetic': '/ˈfəʊl.dər/', 'example': 'Organize your documents in a new folder.'},
        {'id': 'w_tc_06', 'en': 'keyboard', 'ar': 'لوحة المفاتيح', 'phonetic': '/ˈkiː.bɔːd/', 'example': 'The wireless keyboard has great battery life.'},
        {'id': 'w_tc_07', 'en': 'screen / monitor', 'ar': 'شاشة العرض', 'phonetic': '/skriːn/', 'example': 'Adjust the screen brightness.'},
        {'id': 'w_tc_08', 'en': 'storage', 'ar': 'سعة التخزين', 'phonetic': '/ˈstɔː.rɪdʒ/', 'example': 'My phone has 256 gigabytes of storage.'},
        {'id': 'w_tc_09', 'en': 'network', 'ar': 'شبكة الاتصال', 'phonetic': '/ˈnet.wɜːk/', 'example': 'Connect to the local Wi-Fi network.'},
        {'id': 'w_tc_10', 'en': 'account', 'ar': 'حساب المستخدم', 'phonetic': '/əˈkaʊnt/', 'example': 'Sign in with your verified account.'},
        {'id': 'w_cx_9025', 'en': 'file', 'ar': 'الملف', 'phonetic': '/faɪl/', 'example': 'Save the file before you close it. The file is in the downloads folder.'},
        {'id': 'w_cx_9026', 'en': 'software', 'ar': 'السوفتوير', 'phonetic': '/ˈsɔːftwer/', 'example': 'The software needs an update. This software is free for students.'},
        {'id': 'w_cx_9027', 'en': 'hardware', 'ar': 'الهاردوير', 'phonetic': '/ˈhɑːrdwer/', 'example': 'The problem is in the hardware, not the software. New hardware made the laptop faster.'},
        {'id': 'w_cx_9028', 'en': 'backup', 'ar': 'نسخة احتياطية', 'phonetic': '/ˈbækʌp/', 'example': 'Make a backup every week. I restored the files from a backup.'},
      ],
      phrases: [
        {'en': 'Could you share the Wi-Fi password?', 'ar': 'هل يمكنك مشاركة كلمة سر الواي فاي؟'},
        {'en': 'The application crashed unexpectedly.', 'ar': 'تعطل التطبيق بشكل غير متوقع.'},
        {'en': 'Make sure to backup your files.', 'ar': 'تأكد من عمل نسخة احتياطية لملفاتك.'},
        {'en': 'How do I reset my account password?', 'ar': 'كيف أعيد تعيين كلمة مرور حسابي؟'},
      ],
      dialogue: [
        {'speaker': 'User', 'en': 'Hi, I cannot access the office intranet.', 'ar': 'مرحباً، لا أستطيع الدخول إلى شبكة المكتب الداخلية.'},
        {'speaker': 'IT Support', 'en': 'Are you connected to the secure office Wi-Fi?', 'ar': 'هل أنت متصل بشبكة الواي فاي الآمنة للمكتب؟'},
        {'speaker': 'User', 'en': 'Yes, the signal icon is full, but pages won’t load.', 'ar': 'نعم، إشارة الاتصال كاملة لكن الصفحات لا تفتح.'},
        {'speaker': 'IT Support', 'en': 'Try clearing your browser cache and refresh.', 'ar': 'جرب مسح الذاكرة المؤقتة لمتصفحك وأعد التحديث.'},
        {'speaker': 'User', 'en': 'That worked! The login portal loaded instantly.', 'ar': 'نجح ذلك! بوابة تسجيل الدخول ظهرت فوراً.'},
        {'speaker': 'IT Support', 'en': 'Great. Remember to log out at the end of the day.', 'ar': 'رائع. تذكر تسجيل الخروج بنهاية اليوم.'},
        {'speaker': 'User', 'en': 'Should I restart the router before I call you again?', 'ar': 'هل أعيد تشغيل الراوتر قبل أن أتصل بك مرة أخرى؟'},
        {'speaker': 'IT Support', 'en': 'Yes, unplug it for thirty seconds, then plug it back in and wait two minutes.', 'ar': 'نعم، افصله عن الكهرباء ثلاثين ثانية، ثم أعد توصيله وانتظر دقيقتين.'},
        {'speaker': 'User', 'en': 'Done. The intranet loads now, but the shared drive is still offline.', 'ar': 'تم. الشبكة الداخلية تفتح الآن، لكن القرص المشترك ما زال غير متصل.'},
        {'speaker': 'IT Support', 'en': 'That drive moved to a new server last night. Reconnect it with the address in the setup guide.', 'ar': 'ذلك القرص انتقل إلى خادم جديد ليلة أمس. أعد توصيله بالعنوان الموجود في دليل الإعداد.'},
        {'speaker': 'User', 'en': 'It is asking for my domain password again.', 'ar': 'إنه يطلب كلمة مرور النطاق مرة أخرى.'},
        {'speaker': 'IT Support', 'en': 'Tick the box that says remember my credentials, and change that password every ninety days.', 'ar': 'ضع علامة في خانة تذكر بيانات الدخول، وغيّر تلك الكلمة كل تسعين يوماً.'},
      ],
      exercises: [
        {
          'question': 'Which program allows you to view websites on the internet?',
          'options': ['Web browser', 'Text printer', 'Calculator', 'Sound driver'],
          'correctIndex': 0,
          'explanation': 'Web browser (متصفح الويب) هو البرنامج المخصص لعرض مواقع الإنترنت.'
        },
      ],
      usageNotesAr: [
        '"clear the cache" = تمسح الذاكرة المؤقتة، و"refresh" = تعاود تحمّل الصفحة.',
        '"log in" = تدخل، و"log out" = تخرج. الجوج بجوج أفعال مركبة.',
        '"intranet" هي شبكة داخلية ديال الشركة، ماشي الإنترنت.',
      ],
      commonMistakes: [
        {'wrong': 'I logged in out.', 'right': 'I logged out.', 'whyAr': '"log out" فعل واحد، ما كيتفصلش.'},
        {'wrong': 'The page not load up.', 'right': 'The page does not load.', 'whyAr': '"load" وحدها كافية هنا.'},
      ],
    ),

    const CurriculumLessonData(
      id: 'lsn_tc_02',
      topicKey: 'tech',
      topicNameAr: 'التقنية والبرمجة',
      topicNameEn: 'Technology & Coding',
      lessonNumber: 2,
      cefrLevel: 'A2',
      titleAr: 'تطوير البرمجيات وإصلاح الأخطاء البرمجية',
      titleEn: 'Software Development, Bugs & Git Version Control',
      summaryAr: 'شرح الدوال، المتغيرات، أدوات تتبع التغييرات (Git)، وإصلاح الأخطاء البرمجية.',
      objectiveAr: 'هدف الدرس: بعد هذا الدرس تقدر تشرح دالة أو متغير، تقرا رسالة خطأ، وتقول كيفاش تصلحها.',
      vocabulary: [
        {'id': 'w_tc_11', 'en': 'source code', 'ar': 'الكود المصدري', 'phonetic': '/ˈsɔːs ˌkəʊd/', 'example': 'Read the source code comments.'},
        {'id': 'w_tc_12', 'en': 'variable', 'ar': 'متغير برمجي', 'phonetic': '/ˈveə.ri.ə.bəl/', 'example': 'Declare an integer variable.'},
        {'id': 'w_tc_13', 'en': 'function / method', 'ar': 'دالة برمجية', 'phonetic': '/ˈfʌŋk.ʃən/', 'example': 'This function returns a boolean value.'},
        {'id': 'w_tc_14', 'en': 'bug', 'ar': 'خطأ برمجي / علة', 'phonetic': '/bʌɡ/', 'example': 'We fixed a critical memory leak bug.'},
        {'id': 'w_tc_15', 'en': 'debugging', 'ar': 'تصحيح الأخطاء البرمجية', 'phonetic': '/diːˈbʌɡ.ɪŋ/', 'example': 'Use breakpoints during code debugging.'},
        {'id': 'w_tc_16', 'en': 'repository', 'ar': 'مستودع الكود (Repo)', 'phonetic': '/rɪˈpɒz.ɪ.tər.i/', 'example': 'Clone the git repository to your local machine.'},
        {'id': 'w_tc_17', 'en': 'commit', 'ar': 'حفظ التعديلات في جيت', 'phonetic': '/kəˈmɪt/', 'example': 'Write clear, concise commit messages.'},
        {'id': 'w_tc_18', 'en': 'pull request', 'ar': 'طلب دمج الكود (PR)', 'phonetic': '/pʊl rɪˈkwest/', 'example': 'Review my pull request before merging.'},
        {'id': 'w_tc_19', 'en': 'compiler', 'ar': 'المترجم البرمجي', 'phonetic': '/kəmˈpaɪ.lər/', 'example': 'The compiler flagged three syntax warnings.'},
        {'id': 'w_tc_20', 'en': 'framework', 'ar': 'إطار عمل برمجي', 'phonetic': '/ˈfreɪm.wɜːk/', 'example': 'Flutter is a versatile cross-platform framework.'},
        {'id': 'w_cx_9029', 'en': 'branch', 'ar': 'الفرع (فالكود)', 'phonetic': '/bræntʃ/', 'example': 'Create a branch for every feature. The branch is not merged yet.'},
        {'id': 'w_cx_9030', 'en': 'merge', 'ar': 'الدمج', 'phonetic': '/mɜːrdʒ/', 'example': 'We merge the pull request after review. The merge caused a small conflict.'},
        {'id': 'w_cx_9031', 'en': 'test suite', 'ar': 'مجموعة الاختبارات', 'phonetic': '/test swiːt/', 'example': 'The test suite runs on every push. A green test suite gives confidence.'},
        {'id': 'w_cx_9032', 'en': 'code review', 'ar': 'مراجعة الكود', 'phonetic': '/koʊd rɪˈvjuː/', 'example': 'The code review found two bugs. Ask for a code review before merging.'},
      ],
      phrases: [
        {'en': 'Could you please review my pull request?', 'ar': 'هل يمكنك مراجعة طلب دمج الكود الخاص بي؟'},
        {'en': 'The build succeeded without any errors.', 'ar': 'تم بناء المشروع بنجاح دون أي أخطاء.'},
        {'en': 'We need to write unit tests for this feature.', 'ar': 'علينا كتابة اختبارات وحدة لهذه الميزة.'},
        {'en': 'How do we reproduce this bug locally?', 'ar': 'كيف نعيد إظهار هذا الخطأ البرمجي محلياً؟'},
      ],
      dialogue: [
        {'speaker': 'Dev 1', 'en': 'Hey Sarah, did the automated integration tests pass?', 'ar': 'مرحباً سارة، هل اجتازت اختبارات التكامل الآلية بنجاح؟'},
        {'speaker': 'Dev 2', 'en': 'Almost. One unit test failed in the authentication module.', 'ar': 'تقريباً. رسب اختبار وحدة واحد في وحدة التحقق.'},
        {'speaker': 'Dev 1', 'en': 'What was the root cause of the failure?', 'ar': 'ما هو السبب الجذري لهذا الإخفاق؟'},
        {'speaker': 'Dev 2', 'en': 'A null reference exception when the user token expired.', 'ar': 'خطأ مرجعي فارغ (Null reference) عند انتهاء صلاحية الرمز.'},
        {'speaker': 'Dev 1', 'en': 'I’ll push a patch to handle nullable responses safely.', 'ar': 'سأرفع تصحيحاً لمعالجة الردود القابلة للقيمة الفارغة بأمان.'},
        {'speaker': 'Dev 2', 'en': 'Perfect. Once it passes CI, I will approve the merge.', 'ar': 'ممتاز. بمجرد اجتيازه للفحص الآلي سأعتمد الدمج.'},
        {'speaker': 'Dev 1', 'en': 'Which branch should I open the patch against?', 'ar': 'أشمن فرع نفتح فيه التصحيح؟'},
        {'speaker': 'Dev 2', 'en': 'Against the release branch, not main. Main is frozen until Friday.', 'ar': 'على فرع الإصدار، ماشي main. main مجمد حتى الجمعة.'},
        {'speaker': 'Dev 1', 'en': 'Do I need to bump the version number as well?', 'ar': 'واش خاصني نزيد رقم النسخة حتى هو؟'},
        {'speaker': 'Dev 2', 'en': 'Yes, a patch bump, and add a line to the changelog.', 'ar': 'إيه، زيادة رقم صغير، وزيد سطر فسجل التغييرات.'},
        {'speaker': 'Dev 1', 'en': 'The build is green now, and the coverage rose to eighty two percent.', 'ar': 'البناء خضر دابا، والتغطية طلعت لاثنين وثمانين بالمئة.'},
        {'speaker': 'Dev 2', 'en': 'Then I will review it today and we ship tomorrow morning.', 'ar': 'إذن غادي نراجعو اليوم وننشرو غدا الصباح.'},
      ],
      exercises: [
        {
          'question': 'What is the process of locating and resolving errors in computer code called?',
          'options': ['Debugging', 'Rendering', 'Streaming', 'Clicking'],
          'correctIndex': 0,
          'explanation': 'Debugging هو تصحيح واكتشاف الأخطاء والعلل البرمجية.'
        },
      ],
      usageNotesAr: [
        '"pull request" = طلب دمج، "merge" = تدمج، "review" = مراجعة الكود.',
        '"regression" = خلل رجعي، "hotfix" = تصحيح مستعجل.',
        '"coverage" = نسبة الكود المغطى بالاختبارات.',
      ],
      commonMistakes: [
        {'wrong': 'I will push the code in the main.', 'right': 'I will push the code to main.', 'whyAr': 'الفروع كتاخد "to".'},
        {'wrong': 'The test is failing, I will fix it now.', 'right': 'The test failed, I will fix it now.', 'whyAr': 'فالتقارير كنستعملو الماضي.'},
      ],
    ),

    const CurriculumLessonData(
      id: 'lsn_tc_03',
      topicKey: 'tech',
      topicNameAr: 'التقنية والبرمجة',
      topicNameEn: 'Technology & Coding',
      lessonNumber: 3,
      cefrLevel: 'B1',
      titleAr: 'الذكاء الاصطناعي، قواعد البيانات وهندسة السحاب',
      titleEn: 'Artificial Intelligence, Databases & Cloud Architecture',
      summaryAr: 'شرح الذكاء الاصطناعي التوليدي، واجهات البرمجة APIs، وهياكل قواعد البيانات وقابلية التوسع.',
      objectiveAr: 'هدف الدرس: بعد هذا الدرس تقدر تشرح الذكاء الاصطناعي التوليدي وواجهة API وقاعدة البيانات بجمل واضحة.',
      vocabulary: [
        {'id': 'w_tc_21', 'en': 'artificial intelligence', 'ar': 'الذكاء الاصطناعي', 'phonetic': '/ˌɑː.tɪˈfɪʃ.əl ɪnˈtel.ɪ.dʒəns/', 'example': 'Artificial intelligence models accelerate research and code generation.'},
        {'id': 'w_tc_22', 'en': 'database schema', 'ar': 'مخطط قاعدة البيانات', 'phonetic': '/ˈdeɪ.tə.beɪs ˈskiː.mə/', 'example': 'We designed a normalized relational database schema.'},
        {'id': 'w_tc_23', 'en': 'endpoint', 'ar': 'نقطة نهاية الـ API', 'phonetic': '/ˈend.pɔɪnt/', 'example': 'The REST endpoint returns JSON responses.'},
        {'id': 'w_tc_24', 'en': 'latency', 'ar': 'زمن الاستجابة / التأخير', 'phonetic': '/ˈleɪ.tən.si/', 'example': 'Edge computing minimizes network latency.'},
        {'id': 'w_tc_25', 'en': 'scalability', 'ar': 'قابلية التوسع والنمو', 'phonetic': '/ˌskeɪ.ləˈbɪl.ə.ti/', 'example': 'The microservice architecture ensures high scalability.'},
        {'id': 'w_tc_26', 'en': 'encryption', 'ar': 'التشفير وحماية البيانات', 'phonetic': '/ɪnˈkrɪp.ʃən/', 'example': 'Data is protected with AES-256 encryption at rest.'},
        {'id': 'w_tc_27', 'en': 'machine learning', 'ar': 'تعلم الآلة', 'phonetic': '/məˈʃiːn ˌlɜː.nɪŋ/', 'example': 'Machine learning models classify user intent.'},
        {'id': 'w_tc_28', 'en': 'deployment', 'ar': 'نشر النظام للإنتاج', 'phonetic': '/dɪˈplɔɪ.mənt/', 'example': 'The automated deployment pipeline finished in two minutes.'},
        {'id': 'w_tc_29', 'en': 'query', 'ar': 'استعلام قاعدة البيانات', 'phonetic': '/ˈkwɪə.ri/', 'example': 'Optimize the SQL query with index lookups.'},
        {'id': 'w_tc_30', 'en': 'authentication', 'ar': 'التحقق والمصادقة', 'phonetic': '/ɔːˌθen.tɪˈkeɪ.ʃən/', 'example': 'Biometric authentication protects sensitive data.'},
        {'id': 'w_cx_9033', 'en': 'model', 'ar': 'الموديل', 'phonetic': '/ˈmɑːdəl/', 'example': 'The model was trained on a small dataset. We tested the model with new data.'},
        {'id': 'w_cx_9034', 'en': 'training data', 'ar': 'بيانات التدريب', 'phonetic': '/ˈtreɪnɪŋ ˈdeɪtə/', 'example': 'The training data must be clean. More training data improved the results.'},
        {'id': 'w_cx_9035', 'en': 'cloud server', 'ar': 'سيرفر سحابي', 'phonetic': '/klaʊd ˈsɜːrvər/', 'example': 'The app runs on a cloud server. The cloud server was slow during the launch.'},
        {'id': 'w_cx_9036', 'en': 'cache', 'ar': 'الكاش', 'phonetic': '/kæʃ/', 'example': 'Clear the cache if the page looks old. The cache made the response much faster.'},
      ],
      phrases: [
        {'en': 'How does the model handle edge cases?', 'ar': 'كيف يتعامل النموذج مع الحالات النادرة والشاذة؟'},
        {'en': 'We need to optimize the database query latency.', 'ar': 'علينا تحسين زمن استجابة استعلام قاعدة البيانات.'},
        {'en': 'Is the data encrypted end-to-end?', 'ar': 'هل البيانات مشفرة من البداية حتى النهاية؟'},
        {'en': 'The server automatically scales under heavy load.', 'ar': 'يتوسع الخادم تلقائياً عند زيادة الحمل.'},
      ],
      dialogue: [
        {'speaker': 'Lead Architect', 'en': 'Our mobile app traffic doubled over the weekend.', 'ar': 'تضاعفت حركة المرور على تطبيق الهاتف في عطلة الأسبوع.'},
        {'speaker': 'Engineer', 'en': 'Did the offline SQLite caching help reduce server load?', 'ar': 'هل ساعد التخزين المؤقت المحلي بـ SQLite في تخفيف الضغط؟'},
        {'speaker': 'Lead Architect', 'en': 'Tremendously. Eighty percent of read requests stayed local.', 'ar': 'بشكل مذهل. 80% من طلبات القراءة بقيت محلية دون خادم.'},
        {'speaker': 'Engineer', 'en': 'What about the sync conflict resolution logic?', 'ar': 'وماذا عن منطق حل تضارب المزامنة عند عودة الاتصال؟'},
        {'speaker': 'Lead Architect', 'en': 'The timestamp-based reconciliation worked without data loss.', 'ar': 'عملت المطابقة المعتمدة على الطوابع الزمنية دون أي فقدان بيانات.'},
        {'speaker': 'Engineer', 'en': 'That proves our offline-first architecture is truly robust.', 'ar': 'هذا يثبت أن بنيتنا العاملة دون اتصال قوية وموثوقة حقاً.'},
        {'speaker': 'Engineer', 'en': 'How long does a full sync take on a slow connection?', 'ar': 'شحال كتاخد مزامنة كاملة على اتصال بطيء؟'},
        {'speaker': 'Lead Architect', 'en': 'About forty seconds for two hundred records, and it resumes if the connection drops.', 'ar': 'حوالي أربعين ثانية لميتين سجل، وكتكمل من فين وقفت إلا تقطع الاتصال.'},
        {'speaker': 'Engineer', 'en': 'Do we retry failed records automatically?', 'ar': 'واش كنعاودو السجلات اللي فشلت أوتوماتيكياً؟'},
        {'speaker': 'Lead Architect', 'en': 'Yes, three times with backoff, then the record waits in the outbox for the next run.', 'ar': 'إيه، ثلاث مرات مع تأخير متزايد، ومن بعد السجل كيبقى فالـoutbox للدورة الجاية.'},
        {'speaker': 'Engineer', 'en': 'What is the plan if the database grows past ten gigabytes?', 'ar': 'شنو الخطة إلا كبرات قاعدة البيانات فوق عشرة غيغا؟'},
        {'speaker': 'Lead Architect', 'en': 'We archive records older than a year into cold storage and keep the index small.', 'ar': 'كنأرشفو السجلات اللي قدم من عام فتخزين بارد وكنخليو الفهرس صغير.'},
      ],
      exercises: [
        {
          'question': 'What does "latency" describe in computer networks?',
          'options': ['Response delay time', 'Monitor size', 'Disk brand', 'Keyboard layout'],
          'correctIndex': 0,
          'explanation': 'Latency تعني زمن التأخير في استجابة الشبكة ونقل البيانات.'
        },
      ],
      usageNotesAr: [
        '"idempotent" = إعادة نفس العملية ما كتعاودش الأثر.',
        '"outbox" = طابور اللي مازال ما تصيفطش.',
        '"backoff" = تأخير متزايد بين المحاولات.',
      ],
      commonMistakes: [
        {'wrong': 'The sync is retrying during 40 seconds.', 'right': 'The sync retries for 40 seconds.', 'whyAr': '"retry" فعل والمدة بـ"for".'},
        {'wrong': 'The data are lost.', 'right': 'The data is lost.', 'whyAr': '"data" فهاد السياق كتاخد فعل مفرد.'},
      ],
    ),

    // ==========================================
    // 4. WORK & BUSINESS (3 الدروس)
    // ==========================================
    const CurriculumLessonData(
      id: 'lsn_wk_01',
      topicKey: 'work',
      topicNameAr: 'العمل والوظيفة',
      topicNameEn: 'Work & Business',
      lessonNumber: 1,
      cefrLevel: 'A1',
      titleAr: 'في المكتب: الزملاء والمهام اليومية',
      titleEn: 'At the Office: Colleagues & Daily Tasks',
      summaryAr: 'المفردات الأساسية لبيئة العمل: المكاتب، مواعيد العمل، البريد الإلكتروني، والمهام.',
      objectiveAr: 'هدف الدرس: بعد هذا الدرس تقدر تعرف على زملائك وتسول على مهامك ومواعيد العمل وترد على بريد مهني قصير.',
      vocabulary: [
        {'id': 'w_wk_01', 'en': 'colleague', 'ar': 'زميل العمل', 'phonetic': '/ˈkɒl.iːɡ/', 'example': 'She collaborated with her colleagues.'},
        {'id': 'w_wk_02', 'en': 'meeting', 'ar': 'اجتماع عمل', 'phonetic': '/ˈmiː.tɪŋ/', 'example': 'The team meeting starts at ten.'},
        {'id': 'w_wk_03', 'en': 'deadline', 'ar': 'الموعد النهائي لتسليم العمل', 'phonetic': '/ˈded.laɪn/', 'example': 'We must meet Friday’s project deadline.'},
        {'id': 'w_wk_04', 'en': 'salary / wage', 'ar': 'الراتب الشهري', 'phonetic': '/ˈsæl.ər.i/', 'example': 'Salaries are deposited on the 25th.'},
        {'id': 'w_wk_05', 'en': 'manager', 'ar': 'المدير المباشر', 'phonetic': '/ˈmæn.ɪ.dʒər/', 'example': 'The hiring manager scheduled an interview.'},
        {'id': 'w_wk_07', 'en': 'contract', 'ar': 'عقد العمل', 'phonetic': '/ˈkɒn.trækt/', 'example': 'Read the employment contract carefully.'},
        {'id': 'w_wk_08', 'en': 'overtime', 'ar': 'ساعات العمل الإضافية', 'phonetic': '/ˈəʊ.və.taɪm/', 'example': 'He was compensated for working overtime.'},
        {'id': 'w_wk_09', 'en': 'promotion', 'ar': 'ترقية وظيفية', 'phonetic': '/prəˈməʊ.ʃən/', 'example': 'She earned a well-deserved promotion.'},
        {'id': 'w_wk_10', 'en': 'resignation', 'ar': 'استقالة', 'phonetic': '/ˌrez.ɪɡˈneɪ.ʃən/', 'example': 'He submitted two weeks notice of resignation.'},
        {'id': 'w_cx_9037', 'en': 'agenda', 'ar': 'جدول الأعمال', 'phonetic': '/əˈdʒendə/', 'example': 'The agenda has five items. Please read the agenda before the meeting.'},
        {'id': 'w_cx_9038', 'en': 'minutes', 'ar': 'محضر الاجتماع', 'phonetic': '/ˈmɪnɪts/', 'example': 'She wrote the minutes of the meeting. The minutes were sent to everyone.'},
        {'id': 'w_cx_9039', 'en': 'workload', 'ar': 'حجم العمل', 'phonetic': '/ˈwɜːrkloʊd/', 'example': 'My workload is heavy this week. We shared the workload between two teams.'},
        {'id': 'w_cx_9040', 'en': 'feedback', 'ar': 'التغذية الراجعة', 'phonetic': '/ˈfiːdbæk/', 'example': 'My manager gave me useful feedback. Feedback helps the team improve.'},
      ],
      phrases: [
        {'en': 'Could you send me the meeting minutes?', 'ar': 'هل يمكنك إرسال محضر الاجتماع لي؟'},
        {'en': 'I am currently working on the monthly report.', 'ar': 'أنا أعمل حالياً على التقرير الشهري.'},
        {'en': 'Let us schedule a quick sync call.', 'ar': 'دعنا نحدد مكالمة تنسيق سريعة.'},
        {'en': 'Can you cover for me this afternoon?', 'ar': 'هل يمكنك تغطية مكاني بعد ظهر اليوم؟'},
      ],
      dialogue: [
        {'speaker': 'Supervisor', 'en': 'Good morning Ahmad. Do you have a moment to talk?', 'ar': 'صباح الخير أحمد. هل لديك دقيقة للحديث؟'},
        {'speaker': 'Employee', 'en': 'Sure. Is it regarding the client presentation?', 'ar': 'بالتأكيد. هل الأمر بخصوص عرض العميل؟'},
        {'speaker': 'Supervisor', 'en': 'Yes, the client moved the presentation to Thursday.', 'ar': 'نعم، لقد نقل العميل موعد العرض إلى يوم الخميس.'},
        {'speaker': 'Employee', 'en': 'No problem, the slides are ninety percent finished.', 'ar': 'لا مشكلة، الشرائح مكتملة بنسبة 90%.'},
        {'speaker': 'Supervisor', 'en': 'Excellent. Send me the draft before five today.', 'ar': 'ممتاز. أرسل لي المسودة قبل الخامسة اليوم.'},
        {'speaker': 'Employee', 'en': 'Will do. I will include the updated budget figures.', 'ar': 'سأفعل. سأرفق أرقام الميزانية المحدثة.'},
        {'speaker': 'Employee', 'en': 'Should I present the new pricing or keep the old one?', 'ar': 'هل أعرض الأسعار الجديدة أم أحتفظ بالقديمة؟'},
        {'speaker': 'Supervisor', 'en': 'Use the new pricing, but add one slide explaining the change to the client.', 'ar': 'استعمل الأسعار الجديدة، لكن أضف شريحة واحدة تشرح التغيير للعميل.'},
        {'speaker': 'Employee', 'en': 'The meeting room is booked on Thursday morning. Can we use the small room?', 'ar': 'قاعة الاجتماعات محجوزة صباح الخميس. هل يمكننا استعمال القاعة الصغيرة؟'},
        {'speaker': 'Supervisor', 'en': 'The small room seats eight, which is enough for six of us. Book it for ten.', 'ar': 'القاعة الصغيرة تتسع لثمانية أشخاص، وهذا يكفي لستة منا. احجزها للعاشرة.'},
        {'speaker': 'Employee', 'en': 'I will send the calendar invite and the draft in the same email.', 'ar': 'سأرسل دعوة التقويم والمسودة في نفس البريد.'},
        {'speaker': 'Supervisor', 'en': 'Perfect. Copy the finance team so they see the budget numbers.', 'ar': 'ممتاز. أرسل نسخة لفريق المالية ليروا أرقام الميزانية.'},
      ],
      exercises: [
        {
          'question': 'What word refers to the latest time or date by which something should be completed?',
          'options': ['Deadline', 'Curtain', 'Passport', 'Snack'],
          'correctIndex': 0,
          'explanation': 'Deadline هو الموعد النهائي المحدد لإنجاز العمل.'
        },
      ],
      usageNotesAr: [
        '"move the meeting to Thursday" = تبدل الموعد؛ "bring forward" = تقربو، "push back" = تبعدو.',
        '"draft" = مسودة، و"final version" = النسخة النهائية.',
        '"copy someone in" = تصيفط ليهم نسخة من البريد.',
      ],
      commonMistakes: [
        {'wrong': 'I will send to you the draft.', 'right': 'I will send you the draft.', 'whyAr': 'الفعل "send" كياخد المفعول بلا "to" هنا.'},
        {'wrong': 'The meeting is moved in Thursday.', 'right': 'The meeting is moved to Thursday.', 'whyAr': 'مع الأيام كنستعملو "to".'},
      ],
    ),

    const CurriculumLessonData(
      id: 'lsn_wk_02',
      topicKey: 'work',
      topicNameAr: 'العمل والوظيفة',
      topicNameEn: 'Work & Business',
      lessonNumber: 2,
      cefrLevel: 'A2',
      titleAr: 'المقابلات الوظيفية والسيرة الذاتية',
      titleEn: 'Job Interviews, Resume & Career Growth',
      summaryAr: 'كيفية كتابة السيرة الذاتية، الإجابة عن أسئلة المقابلات، ومناقشة المهارات والخبرات.',
      objectiveAr: 'هدف الدرس: بعد هذا الدرس تقدر تعرض خبرتك فمقابلة عمل وتجاوب على أسئلة المهارات والسيرة الذاتية.',
      vocabulary: [
        {'id': 'w_wk_11', 'en': 'resume / CV', 'ar': 'السيرة الذاتية', 'phonetic': '/ˈrez.juː.meɪ/', 'example': 'Highlight your relevant skills on your CV.'},
        {'id': 'w_wk_12', 'en': 'interview', 'ar': 'مقابلة وظيفية', 'phonetic': '/ˈɪn.tə.vjuː/', 'example': 'Dress professionally for the job interview.'},
        {'id': 'w_wk_13', 'en': 'qualification', 'ar': 'مؤهل علمي أو مهني', 'phonetic': '/ˌkwɒl.ɪ.fɪˈkeɪ.ʃən/', 'example': 'He holds prestigious engineering qualifications.'},
        {'id': 'w_wk_14', 'en': 'experience', 'ar': 'خبرة سابقة', 'phonetic': '/ɪkˈspɪə.ri.əns/', 'example': 'Five years of practical project management experience.'},
        {'id': 'w_wk_15', 'en': 'applicant', 'ar': 'المتقدم للوظيفة', 'phonetic': '/ˈæp.lɪ.kənt/', 'example': 'Over one hundred applicants applied.'},
        {'id': 'w_wk_16', 'en': 'skillset', 'ar': 'مجموعة المهارات', 'phonetic': '/ˈskɪl.set/', 'example': 'Problem-solving is a core part of her skillset.'},
        {'id': 'w_wk_17', 'en': 'references', 'ar': 'المراجع والموصون', 'phonetic': '/ˈref.ər.ənsɪz/', 'example': 'Available upon request to provide references.'},
        {'id': 'w_wk_18', 'en': 'probation period', 'ar': 'فترة التجربة والاختبار', 'phonetic': '/prəˈbeɪ.ʃən ˌpɪə.ri.əd/', 'example': 'A three-month probation period is standard.'},
        {'id': 'w_wk_19', 'en': 'benefits', 'ar': 'المزايا الوظيفية والتأمين', 'phonetic': '/ˈben.ɪ.fɪts/', 'example': 'The offer includes health insurance benefits.'},
        {'id': 'w_wk_20', 'en': 'hire', 'ar': 'توظيف / تعيين', 'phonetic': '/haɪər/', 'example': 'The company plans to hire ten new engineers.'},
        {'id': 'w_cx_9041', 'en': 'job offer', 'ar': 'عرض الخدمة', 'phonetic': '/dʒɑːb ˈɔːfər/', 'example': 'He accepted the job offer. The job offer includes training.'},
        {'id': 'w_cx_9042', 'en': 'shortlist', 'ar': 'اللائحة القصيرة', 'phonetic': '/ˈʃɔːrtlɪst/', 'example': 'She is on the shortlist for the job. The shortlist has four candidates.'},
        {'id': 'w_cx_9043', 'en': 'onboarding', 'ar': 'الاندماج فالخدمة', 'phonetic': '/ˈɑːnbɔːrdɪŋ/', 'example': 'Onboarding takes two weeks. The onboarding session explains the tools.'},
        {'id': 'w_cx_9044', 'en': 'notice period', 'ar': 'مدة الإشعار', 'phonetic': '/ˈnoʊtɪs ˈpɪriəd/', 'example': 'My notice period is one month. Ask about the notice period before you sign.'},
      ],
      phrases: [
        {'en': 'Tell me about a challenging situation you handled.', 'ar': 'حدثني عن موقف مليء بالتحديات تعاملت معه.'},
        {'en': 'What are your key professional strengths?', 'ar': 'ما هي نقاط قوتك المهنية الأساسية؟'},
        {'en': 'Why are you interested in joining our company?', 'ar': 'لماذا أنت مهتم بالانضمام إلى شركتنا؟'},
        {'en': 'When would you be available to start?', 'ar': 'متى يمكنك البدء في العمل؟'},
      ],
      dialogue: [
        {'speaker': 'Interviewer', 'en': 'Welcome Maya. What attracts you to this position?', 'ar': 'أهلاً مايا. ما الذي يجذبك لهذا المنصب؟'},
        {'speaker': 'Candidate', 'en': 'Your focus on sustainable tech aligns with my values.', 'ar': 'تركيزكم على التقنية المستدامة يتوافق مع قيمي المهنية.'},
        {'speaker': 'Interviewer', 'en': 'Can you share an example of leading a team under pressure?', 'ar': 'هل يمكنك مشاركة مثال على قيادة فريق تحت الضغط؟'},
        {'speaker': 'Candidate', 'en': 'Last year, we delivered an enterprise app ahead of schedule.', 'ar': 'العام الماضي، سلمنا تطبيقاً مؤسسياً قبل الموعد المحدد.'},
        {'speaker': 'Interviewer', 'en': 'Impressive. Do you have any questions for us?', 'ar': 'مبهر. هل لديك أي أسئلة تودين طرحها علينا؟'},
        {'speaker': 'Candidate', 'en': 'Yes, what opportunities exist for continuous professional learning?', 'ar': 'نعم، ما هي فرص التطوير والتعلم المهني المستمر المتوفرة؟'},
        {'speaker': 'Candidate', 'en': 'How is the team organised, and who would I report to?', 'ar': 'كيفاش منظمة الفريق، وشمندير ليه تقرير؟'},
        {'speaker': 'Interviewer', 'en': 'You would join a team of six and report to the engineering manager.', 'ar': 'غادي تلتحق بفريق ديال ستة وتدير التقرير لمدير الهندسة.'},
        {'speaker': 'Candidate', 'en': 'Is the role hybrid, and how many days in the office?', 'ar': 'واش المنصب هجين، وشحال من نهار فالمكتب؟'},
        {'speaker': 'Interviewer', 'en': 'Two days a week, usually Tuesday and Thursday.', 'ar': 'جوج نهار فالأسبوع، عادة الثلاثاء والخميس.'},
        {'speaker': 'Candidate', 'en': 'What do the first three months look like?', 'ar': 'كيفاش غادي يكونو أول ثلاثة شهور؟'},
        {'speaker': 'Interviewer', 'en': 'You would own one service, pair with a mentor, and set your goals in week two.', 'ar': 'غادي تكون مسؤول على خدمة وحدة، تخدم مع مرشد، وتحدد أهدافك فالأسبوع الثاني.'},
      ],
      exercises: [
        {
          'question': 'What document summarizes a person’s education, work history, and skills?',
          'options': ['Resume / CV', 'Utility bill', 'Grocery list', 'Movie ticket'],
          'correctIndex': 0,
          'explanation': 'Resume أو CV هي السيرة الذاتية التي تلخص الخبرات والمؤهلات.'
        },
      ],
      usageNotesAr: [
        '"report to someone" = تكون تحت إشراف شخص.',
        '"hybrid" = بعض الأيام فالمكتب وبعضها من الدار.',
        '"notice period" = مدة الإشعار قبل ما تخرج من الخدمة.',
      ],
      commonMistakes: [
        {'wrong': 'I am responsible of the team.', 'right': 'I am responsible for the team.', 'whyAr': '"responsible for" ماشي "of".'},
        {'wrong': 'I have 3 years experience.', 'right': 'I have 3 years of experience.', 'whyAr': 'خاص "of" هنا.'},
      ],
    ),

    const CurriculumLessonData(
      id: 'lsn_wk_03',
      topicKey: 'work',
      topicNameAr: 'العمل والوظيفة',
      topicNameEn: 'Work & Business',
      lessonNumber: 3,
      cefrLevel: 'B1',
      titleAr: 'المفاوضات التجارية وإبرام الصفقات',
      titleEn: 'Business Negotiations, Contracts & Partnerships',
      summaryAr: 'المصطلحات المتقدمة في المفاوضات: الشروط، العقود، والوصول لاتفاقيات رابحة للطرفين.',
      objectiveAr: 'هدف الدرس: بعد هذا الدرس تقدر تفاوض على الشروط والثمن وتفهم بنود العقد وتوصل لاتفاق.',
      vocabulary: [
        {'id': 'w_wk_21', 'en': 'negotiation', 'ar': 'المفاوضات التجارية', 'phonetic': '/nəˌɡəʊ.ʃiˈeɪ.ʃən/', 'example': 'Both parties entered intense negotiations.'},
        {'id': 'w_wk_22', 'en': 'compromise', 'ar': 'حل وسط / تسوية', 'phonetic': '/ˈkɒm.prə.maɪz/', 'example': 'We reached a mutually beneficial compromise.'},
        {'id': 'w_wk_23', 'en': 'terms and conditions', 'ar': 'الشروط والأحكام', 'phonetic': '/tɜːmz ənd kənˈdɪʃ.ənz/', 'example': 'Review the payment terms and conditions.'},
        {'id': 'w_wk_24', 'en': 'partnership', 'ar': 'شراكة استراتيجية', 'phonetic': '/ˈpɑːt.nə.ʃɪp/', 'example': 'The joint venture formed a long-term partnership.'},
        {'id': 'w_wk_25', 'en': 'revenue', 'ar': 'الإيرادات المالية الإجمالية', 'phonetic': '/ˈrev.ən.juː/', 'example': 'Quarterly revenue grew by fifteen percent.'},
        {'id': 'w_wk_26', 'en': 'stakeholder', 'ar': 'صاحب مصلحة / شريك معني', 'phonetic': '/ˈsteɪkˌhəʊl.dər/', 'example': 'Keep key stakeholders informed throughout.'},
        {'id': 'w_wk_27', 'en': 'clause', 'ar': 'بند في العقد', 'phonetic': '/klɔːz/', 'example': 'The exclusivity clause protects our rights.'},
        {'id': 'w_wk_28', 'en': 'proposal', 'ar': 'عرض تجاري / مقترح عمل', 'phonetic': '/prəˈpəʊ.zəl/', 'example': 'Submit a competitive price proposal.'},
        {'id': 'w_wk_29', 'en': 'margin', 'ar': 'هامش الربح', 'phonetic': '/ˈmɑː.dʒɪn/', 'example': 'They maintained a healthy profit margin.'},
        {'id': 'w_wk_30', 'en': 'agreement', 'ar': 'اتفاقية ملزمة', 'phonetic': '/əˈɡriː.mənt/', 'example': 'They signed the binding service agreement.'},
        {'id': 'w_cx_9045', 'en': 'leverage', 'ar': 'نقطة القوة', 'phonetic': '/ˈlevərɪdʒ/', 'example': 'We have little leverage in this negotiation. Their big client gives them leverage.'},
        {'id': 'w_cx_9046', 'en': 'concession', 'ar': 'تنازل', 'phonetic': '/kənˈseʃən/', 'example': 'Both sides made a concession. The first concession was on the price.'},
        {'id': 'w_cx_9047', 'en': 'counter-offer', 'ar': 'عرض مضاد', 'phonetic': '/ˈkaʊntər ˈɔːfər/', 'example': 'They sent a counter-offer the next day. We accepted the counter-offer.'},
        {'id': 'w_cx_9048', 'en': 'win-win', 'ar': 'ربح للطرفين', 'phonetic': '/wɪn wɪn/', 'example': 'We looked for a win-win agreement. A win-win deal keeps the partnership strong.'},
      ],
      phrases: [
        {'en': 'We are willing to meet you halfway on price.', 'ar': 'نحن مستعدون للوصول إلى حل وسط بشأن السعر.'},
        {'en': 'Could we revisit the delivery timeline clause?', 'ar': 'هل يمكننا إعادة النظر في بند جدول التسليم؟'},
        {'en': 'This agreement represents a win-win scenario.', 'ar': 'تمثل هذه الاتفاقية مكسباً لكلا الطرفين.'},
        {'en': 'When can we expect the final draft for review?', 'ar': 'متى نتوقع استلام المسودة النهائية للمراجعة؟'},
      ],
      dialogue: [
        {'speaker': 'Buyer', 'en': 'We like your proposal, but the licensing fee is too high.', 'ar': 'يعجبنا عرضكم، لكن رسوم الترخيص مرتفعة جداً.'},
        {'speaker': 'Vendor', 'en': 'We can offer a ten percent discount if you commit to two years.', 'ar': 'يمكننا تقديم خصم 10% إذا التزمتم بعقد لمدة سنتين.'},
        {'speaker': 'Buyer', 'en': 'What about maintenance support during that period?', 'ar': 'وماذا عن الدعم والصيانة الفنية خلال تلك الفترة؟'},
        {'speaker': 'Vendor', 'en': 'Tier-1 round-the-clock technical support is included.', 'ar': 'الدعم الفني المتقدم على مدار الساعة مشمول مجاناً.'},
        {'speaker': 'Buyer', 'en': 'That sounds fair. Send over the revised agreement.', 'ar': 'يبدو ذلك عادلاً. أرسلوا لنا الاتفاقية المعدلة.'},
        {'speaker': 'Vendor', 'en': 'We will have the contracts ready for signature tomorrow.', 'ar': 'ستكون العقود جاهزة للتوقيع غداً.'},
        {'speaker': 'Buyer', 'en': 'Can the price stay fixed for the whole two years?', 'ar': 'واش الثمن يقدر يبقى ثابت لمدة سنتين كاملين؟'},
        {'speaker': 'Vendor', 'en': 'We can hold it for the first year, and cap any increase at three percent in the second.', 'ar': 'نقدرو نثبتوه فالعام الأول، ونحدو أي زيادة فثلاثة بالمئة فالعام الثاني.'},
        {'speaker': 'Buyer', 'en': 'What is the notice period if we end the contract early?', 'ar': 'شنو مدة الإشعار إلا بغينا نفسخو العقد بكري؟'},
        {'speaker': 'Vendor', 'en': 'Sixty days in writing, and the licence stays valid until the end of that period.', 'ar': 'ستين نهار كتابةً، والترخيص كيبقى صالح حتى نهاية ديك المدة.'},
        {'speaker': 'Buyer', 'en': 'Who handles the data migration?', 'ar': 'شكون كيتكلف بنقل البيانات؟'},
        {'speaker': 'Vendor', 'en': 'Our team does it in two weeks, and we train your staff in the third week.', 'ar': 'الفريق ديالنا كيديرها فجوج أسابيع، وكنكوّنو الموظفين ديالك فالأسبوع الثالث.'},
      ],
      exercises: [
        {
          'question': 'What does finding a "compromise" mean in business negotiations?',
          'options': ['Reaching an agreement where each party concedes something', 'Canceling the meeting', 'Suing the opponent', 'Ignoring phone calls'],
          'correctIndex': 0,
          'explanation': 'Compromise يعني التسوية وتقديم تنازلات متبادلة للوصول إلى اتفاق.'
        },
      ],
      usageNotesAr: [
        '"notice period" = مدة الإشعار، "renewal" = تجديد.',
        '"cap the increase" = تحدد سقف الزيادة.',
        '"migration" هنا = نقل البيانات، ماشي الهجرة.',
      ],
      commonMistakes: [
        {'wrong': 'We agreed on a discount of 10 percents.', 'right': 'We agreed on a discount of 10 percent.', 'whyAr': '"percent" ما كتاخدش "s".'},
        {'wrong': 'The contract is valid until two years.', 'right': 'The contract is valid for two years.', 'whyAr': 'المدة بـ"for".'},
      ],
    ),

    // ==========================================
    // 5. EDUCATION & STUDY (3 الدروس)
    // ==========================================
    const CurriculumLessonData(
      id: 'lsn_st_01',
      topicKey: 'study',
      topicNameAr: 'الدراسة والتعليم',
      topicNameEn: 'Education & Study',
      lessonNumber: 1,
      cefrLevel: 'A1',
      titleAr: 'في الجامعة والمدرسة: الفصول والمواد الدراسية',
      titleEn: 'Campus Life: Classrooms & Subjects',
      summaryAr: 'المفردات المدرسية والجامعية: القاعات، الواجبات، الاختبارات، والمواد الأساسية.',
      objectiveAr: 'هدف الدرس: بعد هذا الدرس تقدر تسول على القاعة والواجب والامتحان وتسمي المواد الدراسية ديالك.',
      vocabulary: [
        {'id': 'w_st_01', 'en': 'lecture', 'ar': 'محاضرة جامعية', 'phonetic': '/ˈlek.tʃər/', 'example': 'The chemistry lecture starts at nine.'},
        {'id': 'w_st_02', 'en': 'assignment', 'ar': 'واجب أو تكليف دراسي', 'phonetic': '/əˈsaɪn.mənt/', 'example': 'Submit your math assignment online.'},
        {'id': 'w_st_03', 'en': 'professor', 'ar': 'أستاذ جامعي', 'phonetic': '/prəˈfes.ər/', 'example': 'The professor explained the theory clearly.'},
        {'id': 'w_st_04', 'en': 'library', 'ar': 'مكتبة القراءة والبحث', 'phonetic': '/ˈlaɪ.brər.i/', 'example': 'Study quietly in the university library.'},
        {'id': 'w_st_05', 'en': 'exam', 'ar': 'امتحان / اختبار', 'phonetic': '/ɪɡˈzæm/', 'example': 'Prepare well for the midterm exam.'},
        {'id': 'w_st_06', 'en': 'grade / mark', 'ar': 'الدرجة / العلامة', 'phonetic': '/ɡreɪd/', 'example': 'She received an excellent grade.'},
        {'id': 'w_st_07', 'en': 'semester', 'ar': 'فصل دراسي', 'phonetic': '/sɪˈmes.tər/', 'example': 'The spring semester begins in February.'},
        {'id': 'w_st_08', 'en': 'textbook', 'ar': 'كتاب مدرسي مقرر', 'phonetic': '/ˈtekst.bʊk/', 'example': 'Buy the second-hand textbook.'},
        {'id': 'w_st_09', 'en': 'scholarship', 'ar': 'منحة دراسية', 'phonetic': '/ˈskɒl.ə.ʃɪp/', 'example': 'He won a full academic scholarship.'},
        {'id': 'w_st_10', 'en': 'attendance', 'ar': 'الحضور والغياب', 'phonetic': '/əˈten.dəns/', 'example': 'Regular attendance is mandatory.'},
        {'id': 'w_cx_9101', 'en': 'tutorial', 'ar': 'حصة تطبيقية', 'phonetic': '/tuːˈtɔːriəl/', 'example': 'The tutorial is on Thursday afternoon. Bring your questions to the tutorial.'},
        {'id': 'w_cx_9102', 'en': 'syllabus', 'ar': 'برنامج الدرس', 'phonetic': '/ˈsɪləbəs/', 'example': 'The syllabus lists every topic of the semester. Read the syllabus before the first class.'},
        {'id': 'w_cx_9103', 'en': 'group project', 'ar': 'مشروع جماعي', 'phonetic': '/ɡruːp ˈprɑːdʒekt/', 'example': 'The group project counts for thirty percent. Our group project is about local history.'},
        {'id': 'w_cx_9104', 'en': 'notes', 'ar': 'نوطات', 'phonetic': '/noʊts/', 'example': 'I take notes during the lecture. Her notes helped me before the exam.'},
      ],
      phrases: [
        {'en': 'Could you explain this concept once more?', 'ar': 'هل يمكنك شرح هذا المفهوم مرة أخرى؟'},
        {'en': 'Where can I borrow this reference book?', 'ar': 'من أين يمكنني استعارة هذا المرجع؟'},
        {'en': 'When is the term paper due?', 'ar': 'متى يحين موعد تسليم بحث الفصل؟'},
        {'en': 'Let us form a study group together.', 'ar': 'دعنا نشكل مجموعة دراسة ومراجعة معاً.'},
      ],
      dialogue: [
        {'speaker': 'Student A', 'en': 'Are you ready for tomorrow’s biology quiz?', 'ar': 'هل أنت مستعد لاختبار الأحياء غداً؟'},
        {'speaker': 'Student B', 'en': 'Not yet, chapter four on genetics is quite dense.', 'ar': 'ليس بعد، الفصل الرابع عن علم الوراثة مكثف جداً.'},
        {'speaker': 'Student A', 'en': 'Do you want to review flashcards together at the library?', 'ar': 'هل تود مراجعة البطاقات التعليمية معاً في المكتبة؟'},
        {'speaker': 'Student B', 'en': 'That would be great! Let’s meet after lunch.', 'ar': 'سيكون ذلك رائعاً! دعنا نلتقي بعد الغداء.'},
        {'speaker': 'Student A', 'en': 'Don’t forget to bring the practice question sheets.', 'ar': 'لا تنس إحضار أوراق الأسئلة التدريبية.'},
        {'speaker': 'Student B', 'en': 'Already in my backpack. See you at two!', 'ar': 'موجودة بالفعل في حقيبتي. أراك في الثانية!'},
        {'speaker': 'Student B', 'en': 'Which chapters does the quiz cover?', 'ar': 'أي فصول يشملها الاختبار؟'},
        {'speaker': 'Student A', 'en': 'Chapters three and four, plus the vocabulary list on page fifty two.', 'ar': 'الفصلان الثالث والرابع، بالإضافة إلى قائمة المفردات في الصفحة الثانية والخمسين.'},
        {'speaker': 'Student B', 'en': 'Is it multiple choice or short answers?', 'ar': 'هل هو اختيار من متعدد أم إجابات قصيرة؟'},
        {'speaker': 'Student A', 'en': 'Twenty multiple choice questions and two short answers, in forty five minutes.', 'ar': 'عشرون سؤال اختيار من متعدد وإجابتان قصيرتان، في خمس وأربعين دقيقة.'},
        {'speaker': 'Student B', 'en': 'Do we lose marks for spelling mistakes?', 'ar': 'هل نفقد نقاطاً بسبب أخطاء الإملاء؟'},
        {'speaker': 'Student A', 'en': 'One mark per answer, so spelling counts. The library closes at nine tonight.', 'ar': 'نقطة واحدة لكل إجابة، لذلك الإملاء مهم. المكتبة تغلق على التاسعة الليلة.'},
      ],
      exercises: [
        {
          'question': 'What is a financial grant given to support a student’s education based on achievement?',
          'options': ['Scholarship', 'Parking ticket', 'Receipt', 'Stamp'],
          'correctIndex': 0,
          'explanation': 'Scholarship هي المنحة الدراسية المقدمة لدعم الطالب المتفوق.'
        },
      ],
      usageNotesAr: [
        '"revise" (بريطاني) و"review" (أمريكي) بجوج بمعنى تراجع.',
        '"quiz" قصير، "exam" رسمي، و"test" بيناتهم.',
        '"hand in" = تسلّم الخدمة، و"deadline" = آخر أجل.',
      ],
      commonMistakes: [
        {'wrong': 'I will pass the exam tomorrow.', 'right': 'I will take the exam tomorrow.', 'whyAr': '"pass" = تنجح، "take" = تجتاز.'},
        {'wrong': 'I studied for the quiz yesterday night.', 'right': 'I studied for the quiz last night.', 'whyAr': 'كنقولو "last night" ماشي "yesterday night".'},
      ],
    ),

    const CurriculumLessonData(
      id: 'lsn_st_02',
      topicKey: 'study',
      topicNameAr: 'الدراسة والتعليم',
      topicNameEn: 'Education & Study',
      lessonNumber: 2,
      cefrLevel: 'A2',
      titleAr: 'كتابة المقالات والبحوث الأكاديمية',
      titleEn: 'Academic Writing, Research & Citations',
      summaryAr: 'مهارات كتابة المقالات، اقتباس المصادر، تنظيم الفقرات، وتجنب الانتحال العلمي.',
      objectiveAr: 'هدف الدرس: بعد هذا الدرس تقدر تنظم فقرة، تقتبس مصدر بطريقة صحيحة، وتتجنب الانتحال.',
      vocabulary: [
        {'id': 'w_st_11', 'en': 'essay', 'ar': 'مقال أكاديمي', 'phonetic': '/ˈes.eɪ/', 'example': 'Write a five-paragraph analytical essay.'},
        {'id': 'w_st_12', 'en': 'research', 'ar': 'بحث علمي', 'phonetic': '/rɪˈsɜːtʃ/', 'example': 'Conduct thorough empirical research.'},
        {'id': 'w_st_13', 'en': 'thesis statement', 'ar': 'أطروحة أو فكرة البحث المحورية', 'phonetic': '/ˈθiː.sɪs ˌsteɪt.mənt/', 'example': 'The thesis statement appears in paragraph one.'},
        {'id': 'w_st_14', 'en': 'citation', 'ar': 'استشهاد بمصدر أو مرجع', 'phonetic': '/saɪˈteɪ.ʃən/', 'example': 'Include proper APA format citations.'},
        {'id': 'w_st_15', 'en': 'bibliography', 'ar': 'قائمة المراجع والمصادر', 'phonetic': '/ˌbɪb.liˈɒɡ.rə.fi/', 'example': 'The bibliography lists twenty peer-reviewed journals.'},
        {'id': 'w_st_16', 'en': 'paraphrase', 'ar': 'إعادة صياغة النص بأسلوبك', 'phonetic': '/ˈpær.ə.freɪz/', 'example': 'Paraphrase the idea in your own original words.'},
        {'id': 'w_st_17', 'en': 'plagiarism', 'ar': 'الانتحال / السرقة الأدبية', 'phonetic': '/ˈpleɪ.dʒər.ɪ.zəm/', 'example': 'Plagiarism violates university honor codes.'},
        {'id': 'w_st_18', 'en': 'abstract', 'ar': 'ملخص البحث التنفيذي', 'phonetic': '/ˈæb.strækt/', 'example': 'The abstract summarizes goals and findings.'},
        {'id': 'w_st_19', 'en': 'methodology', 'ar': 'منهجية البحث العلمي', 'phonetic': '/ˌmeθ.əˈdɒl.ə.dʒi/', 'example': 'The methodology section explains data collection.'},
        {'id': 'w_st_20', 'en': 'peer review', 'ar': 'التحكيم العلمي للأقران', 'phonetic': '/ˈpɪə rɪˌvjuː/', 'example': 'Submit your manuscript for peer review.'},
        {'id': 'w_cx_9105', 'en': 'outline', 'ar': 'مخطط', 'phonetic': '/ˈaʊtlaɪn/', 'example': 'Write an outline before the essay. The outline keeps your argument clear.'},
        {'id': 'w_cx_9106', 'en': 'draft', 'ar': 'نسخة أولية', 'phonetic': '/dræft/', 'example': 'Send me the first draft on Monday. The second draft was much better.'},
        {'id': 'w_cx_9107', 'en': 'conclusion', 'ar': 'خاتمة', 'phonetic': '/kənˈkluːʒən/', 'example': 'The conclusion repeats the main idea. A good conclusion does not add new claims.'},
        {'id': 'w_cx_9108', 'en': 'appendix', 'ar': 'ملحق', 'phonetic': '/əˈpendɪks/', 'example': 'The data is in the appendix. Check the appendix for the full table.'},
      ],
      phrases: [
        {'en': 'How should I cite online research papers?', 'ar': 'كيف ينبغي لي توثيق أوراق البحث الإلكترونية؟'},
        {'en': 'The argument requires more supporting evidence.', 'ar': 'تحتاج هذه الحجة إلى أدلة داعمة إضافية.'},
        {'en': 'Please proofread for grammar and clarity.', 'ar': 'يرجى مراجعة وتدقيق النص لغوياً لضمان الوضوح.'},
        {'en': 'In conclusion, the findings confirm our hypothesis.', 'ar': 'وختاماً، تؤكد هذه النتائج صحة فرضيتنا.'},
      ],
      dialogue: [
        {'speaker': 'Professor', 'en': 'Your essay draft is well structured, Kareem.', 'ar': 'مسودة مقالك منظمة بشكل جيد يا كريم.'},
        {'speaker': 'Student', 'en': 'Thank you Professor. Was my thesis statement clear?', 'ar': 'شكراً يا دكتور. هل كانت أطروحتي المركزية واضحة؟'},
        {'speaker': 'Professor', 'en': 'Very clear, but remember to cite all empirical data.', 'ar': 'واضحة جداً، لكن تذكر توثيق جميع البيانات التجريبية.'},
        {'speaker': 'Student', 'en': 'Should I use MLA or Harvard citation style?', 'ar': 'هل يجب استخدام أسلوب MLA أم أسلوب هارفارد؟'},
        {'speaker': 'Professor', 'en': 'Our department uses Harvard citation conventions.', 'ar': 'قسمنا يتبع قواعد توثيق أسلوب هارفارد.'},
        {'speaker': 'Student', 'en': 'Understood. I will update the bibliography today.', 'ar': 'مفهوم. سأقوم بتحديث قائمة المراجع اليوم.'},
        {'speaker': 'Student', 'en': 'How many sources does the essay need?', 'ar': 'شحال من مصدر خاص المقال؟'},
        {'speaker': 'Professor', 'en': 'At least eight academic sources, and no more than two websites.', 'ar': 'ثمانية مصادر أكاديمية على الأقل، وما يزيدش على جوج مواقع.'},
        {'speaker': 'Student', 'en': 'Is there a word limit?', 'ar': 'واش كاين حد للكلمات؟'},
        {'speaker': 'Professor', 'en': 'Two thousand words, plus or minus ten percent.', 'ar': 'ألفين كلمة، بزيادة ولا نقصان عشرة بالمئة.'},
        {'speaker': 'Student', 'en': 'When is the final deadline?', 'ar': 'فوقاش آخر أجل؟'},
        {'speaker': 'Professor', 'en': 'Friday at noon, uploaded to the course page as a PDF.', 'ar': 'الجمعة فالنص نهار، مرفوع فصفحة الدرس بصيغة PDF.'},
      ],
      exercises: [
        {
          'question': 'What is copying someone else’s work without attribution called?',
          'options': ['Plagiarism', 'Typing', 'Skimming', 'Lecturing'],
          'correctIndex': 0,
          'explanation': 'Plagiarism هو الانتحال والسرقة العلمية بنسخ جهد الآخرين دون عزو.'
        },
      ],
      usageNotesAr: [
        '"cite" = تستشهد، "citation" = مرجع، "bibliography" = لائحة المراجع.',
        '"word limit" = حد الكلمات، "deadline" = آخر أجل.',
        '"peer review" = التحكيم من طرف مختصين.',
      ],
      commonMistakes: [
        {'wrong': 'I will submit my essay in Friday.', 'right': 'I will submit my essay on Friday.', 'whyAr': 'مع الأيام "on".'},
        {'wrong': 'According to me, the author is right.', 'right': 'In my opinion, the author is right.', 'whyAr': '"according to" ماشي مع الرأي الشخصي.'},
      ],
    ),

    const CurriculumLessonData(
      id: 'lsn_st_03',
      topicKey: 'study',
      topicNameAr: 'الدراسة والتعليم',
      topicNameEn: 'Education & Study',
      lessonNumber: 3,
      cefrLevel: 'B1',
      titleAr: 'اختبارات اللغة الدولية والدراسات العليا',
      titleEn: 'Standardized Exams (IELTS/TOEFL) & Grad School',
      summaryAr: 'التحضير لاختبارات الآيلتس والتوفل، أقسام الاستماع والقراءة والمحادثة، ومقابلات الماجستير.',
      objectiveAr: 'هدف الدرس: بعد هذا الدرس تقدر تحضر لأقسام الاستماع والقراءة والمحادثة وتجاوب على سؤال مقابلة ماجستير.',
      vocabulary: [
        {'id': 'w_st_21', 'en': 'fluency', 'ar': 'الطلاقة اللغوية', 'phonetic': '/ˈfluː.ən.si/', 'example': 'Daily speaking practice builds natural fluency.'},
        {'id': 'w_st_22', 'en': 'coherence', 'ar': 'الترابط والتماسك المنطقي', 'phonetic': '/kəʊˈhɪə.rəns/', 'example': 'Use linking words to enhance essay coherence.'},
        {'id': 'w_st_23', 'en': 'pronunciation', 'ar': 'مخارج الحروف والنطق الصحيح', 'phonetic': '/prəˌnʌn.siˈeɪ.ʃən/', 'example': 'Clear pronunciation improves speaking scores.'},
        {'id': 'w_st_24', 'en': 'vocabulary band', 'ar': 'نطاق وتنوع المفردات', 'phonetic': '/vəˈkæb.jə.lər.i bænd/', 'example': 'Precise synonyms raise your vocabulary band in writing.'},
        {'id': 'w_st_25', 'en': 'dissertation', 'ar': 'أطروحة الماجستير أو الدكتوراه', 'phonetic': '/ˌdɪs.əˈteɪ.ʃən/', 'example': 'She defended her doctoral dissertation brilliantly.'},
        {'id': 'w_st_26', 'en': 'supervisor', 'ar': 'المشرف الأكاديمي على البحث', 'phonetic': '/ˈsuː.pə.vaɪ.zər/', 'example': 'Discuss your topic with your faculty supervisor.'},
        {'id': 'w_st_27', 'en': 'mock test', 'ar': 'اختبار تجريبي مطابق', 'phonetic': '/mɒk test/', 'example': 'Take a timed mock test under exam conditions.'},
        {'id': 'w_st_28', 'en': 'time management', 'ar': 'إدارة الوقت أثناء الامتحان', 'phonetic': '/ˈtaɪm ˌmæn.ɪdʒ.mənt/', 'example': 'Strict time management is essential in reading sections.'},
        {'id': 'w_st_29', 'en': 'skimming', 'ar': 'القراءة السريعة لالتقاط الفكرة العامة', 'phonetic': '/ˈskɪm.ɪŋ/', 'example': 'Skimming helps you preview long paragraphs quickly.'},
        {'id': 'w_st_30', 'en': 'scanning', 'ar': 'المسح البصري للبحث عن معلومة محددة', 'phonetic': '/ˈskæn.ɪŋ/', 'example': 'Scanning helps you spot dates and proper nouns.'},
        {'id': 'w_cx_9109', 'en': 'band score', 'ar': 'النقطة فاختبار', 'phonetic': '/bænd skɔːr/', 'example': 'She needs a band score of seven. My band score improved after two mock tests.'},
        {'id': 'w_cx_9110', 'en': 'speaking test', 'ar': 'اختبار الهضرة', 'phonetic': '/ˈspiːkɪŋ test/', 'example': 'The speaking test lasts fifteen minutes. Practise the speaking test with a friend.'},
        {'id': 'w_cx_9111', 'en': 'listening section', 'ar': 'قسم الاستماع', 'phonetic': '/ˈlɪsənɪŋ ˈsekʃən/', 'example': 'The listening section is played only once. Take notes during the listening section.'},
        {'id': 'w_cx_9112', 'en': 'word count', 'ar': 'عدد الكلمات', 'phonetic': '/wɜːrd kaʊnt/', 'example': 'The word count must be at least two hundred and fifty. Check the word count before you submit.'},
      ],
      phrases: [
        {'en': 'Could you evaluate my speaking sample?', 'ar': 'هل يمكنك تقييم عينة حديثي الشفهي؟'},
        {'en': 'I need to improve my listening comprehension speed.', 'ar': 'أحتاج إلى تحسين سرعة فهمي للاستماع.'},
        {'en': 'What score band is required for admission?', 'ar': 'ما هي الدرجة المطلوبة للقبول الجامعي؟'},
        {'en': 'Remember to manage your twenty minutes in Task 1.', 'ar': 'تذكر إدارة الـ 20 دقيقة المخصصة للمهمة الأولى.'},
      ],
      dialogue: [
        {'speaker': 'Instructor', 'en': 'Welcome to today’s IELTS Speaking simulation.', 'ar': 'أهلاً بكم في محاكاة اختبار الآيلتس الشفهي اليوم.'},
        {'speaker': 'Candidate', 'en': 'Thank you. I am ready for Part 2 and the cue card.', 'ar': 'شكراً لك. أنا مستعد للمرحلة الثانية وبطاقة الموضوع.'},
        {'speaker': 'Instructor', 'en': 'Describe a memorable journey you took. You have one minute to prepare.', 'ar': 'صف رحلة لا تُنسى قمت بها. لديك دقيقة واحدة للتحضير.'},
        {'speaker': 'Candidate', 'en': 'I will discuss traveling through the Atlas Mountains last summer.', 'ar': 'سأتحدث عن رحلتي عبر جبال الأطلس الصيف الماضي.'},
        {'speaker': 'Instructor', 'en': 'Excellent topic. Focus on varied descriptive adjectives and natural rhythm.', 'ar': 'موضوع ممتاز. ركز على الصفات الوصفية المتنوعة والإيقاع الطبيعي.'},
        {'speaker': 'Candidate', 'en': 'Understood. Time to begin speaking.', 'ar': 'مفهوم. حان وقت البدء في الحديث.'},
        {'speaker': 'Candidate', 'en': 'Should I write notes during the one minute?', 'ar': 'واش نكتب ملاحظات فديك الدقيقة؟'},
        {'speaker': 'Instructor', 'en': 'Yes, key words only, and never full sentences, so you keep eye contact.', 'ar': 'إيه، غير كلمات مفتاحية، وعمرك ما تكتب جمل كاملة، باش تحافظ على التواصل بالعين.'},
        {'speaker': 'Candidate', 'en': 'What if I cannot think of a word during the answer?', 'ar': 'وإلا ما لقيتش الكلمة فوسط الجواب؟'},
        {'speaker': 'Instructor', 'en': 'Paraphrase it and keep talking. Fluency scores higher than a perfect word.', 'ar': 'قولها بطريقة أخرى وكمل الهدرة. الطلاقة كتنقط أعلى من كلمة مثالية.'},
        {'speaker': 'Candidate', 'en': 'How long should Part 2 last?', 'ar': 'شحال خاص المرحلة الثانية تدوم؟'},
        {'speaker': 'Instructor', 'en': 'Between one and two minutes. Aim for one minute forty and stop cleanly.', 'ar': 'ما بين دقيقة ودقيقتين. خلي الهدف دقيقة وأربعين وسالي بوضوح.'},
      ],
      exercises: [
        {
          'question': 'What technique involves reading quickly to find a specific keyword or date?',
          'options': ['Scanning', 'Sleeping', 'Shouting', 'Drawing'],
          'correctIndex': 0,
          'explanation': 'Scanning هو المسح البصري السريع للعثور على معلومة أو رقم محدد.'
        },
      ],
      usageNotesAr: [
        '"cue card" = بطاقة الموضوع فالآيلتس.',
        '"fluency" = الطلاقة، "paraphrase" = تقول بنفس المعنى بكلمات أخرى.',
        '"band score" = النقطة فآيلتس.',
      ],
      commonMistakes: [
        {'wrong': 'I will speak during two minutes.', 'right': 'I will speak for two minutes.', 'whyAr': 'المدة بـ"for".'},
        {'wrong': 'I could not remember the word, so I stopped.', 'right': 'I could not remember the word, so I paraphrased it.', 'whyAr': 'التوقف كينقص النقطة؛ إعادة الصياغة أحسن.'},
      ],
    ),

    // ==========================================
    // 6. RESTAURANT & DINING (3 الدروس)
    // ==========================================
    const CurriculumLessonData(
      id: 'lsn_res_01',
      topicKey: 'restaurant',
      topicNameAr: 'المطاعم وتناول الطعام',
      topicNameEn: 'Restaurant & Dining',
      lessonNumber: 1,
      cefrLevel: 'A1',
      titleAr: 'في المطعم: حجز طاولة وطلب الطعام',
      titleEn: 'At the Restaurant: Table Booking & Ordering',
      summaryAr: 'كيفية قراءة قائمة الطعام، طلب الوجبات، وتحديد التفضيلات الغذائية.',
      objectiveAr: 'هدف الدرس: بعد هذا الدرس تقدر تحجز طاولة وتطلب وجبة وتسول على مكونات طبق من القائمة.',
      vocabulary: [
        {'id': 'w_res_01', 'en': 'menu', 'ar': 'قائمة الطعام', 'phonetic': '/ˈmen.juː/', 'example': 'May we see the dessert menu?'},
        {'id': 'w_res_02', 'en': 'waiter / server', 'ar': 'النوادل / مقدم الطعام', 'phonetic': '/ˈweɪ.tər/', 'example': 'The waiter took our order promptly.'},
        {'id': 'w_res_03', 'en': 'reservation', 'ar': 'حجز مسبق للطاولة', 'phonetic': '/ˌrez.əˈveɪ.ʃən/', 'example': 'We have a dinner reservation for two.'},
        {'id': 'w_res_04', 'en': 'appetizer / starter', 'ar': 'المقبلات الخفيفة', 'phonetic': '/ˈæp.ə.taɪ.zər/', 'example': 'We ordered garlic bread as an appetizer.'},
        {'id': 'w_res_05', 'en': 'main course', 'ar': 'الطبق الرئيسي', 'phonetic': '/ˌmeɪn ˈkɔːs/', 'example': 'For the main course, I will have grilled salmon.'},
        {'id': 'w_res_06', 'en': 'dessert', 'ar': 'الحلوى بعد الأكل', 'phonetic': '/dɪˈzɜːt/', 'example': 'Save room for chocolate cake dessert.'},
        {'id': 'w_res_07', 'en': 'beverage / drink', 'ar': 'المشروب', 'phonetic': '/ˈbev.ər.ɪdʒ/', 'example': 'What beverages would you like to drink?'},
        {'id': 'w_res_08', 'en': 'napkin', 'ar': 'منديل المائدة', 'phonetic': '/ˈnæp.kɪn/', 'example': 'Place the cloth napkin on your lap.'},
        {'id': 'w_res_09', 'en': 'fork and knife', 'ar': 'الشوكة والسكين', 'phonetic': '/fɔːk ənd naɪf/', 'example': 'The server brought a clean fork and knife for each guest.'},
        {'id': 'w_res_10', 'en': 'delicious', 'ar': 'شهي ولذيذ جداً', 'phonetic': '/dɪˈlɪʃ.əs/', 'example': 'The homemade pasta was delicious.'},
        {'id': 'w_cx_9113', 'en': 'special of the day', 'ar': 'طبق اليوم', 'phonetic': '/ˈspeʃəl əv ðə deɪ/', 'example': 'The special of the day is fish. Ask the waiter about the special of the day.'},
        {'id': 'w_cx_9114', 'en': 'still water', 'ar': 'ما بلا غاز', 'phonetic': '/stɪl ˈwɔːtər/', 'example': 'A bottle of still water, please. We ordered still water for the table.'},
        {'id': 'w_cx_9115', 'en': 'table for two', 'ar': 'طاولة لجوج', 'phonetic': '/ˈteɪbəl fɔːr tuː/', 'example': 'We would like a table for two. The waiter showed us to a table for two.'},
        {'id': 'w_cx_9116', 'en': 'order', 'ar': 'طلب', 'phonetic': '/ˈɔːrdər/', 'example': 'Are you ready to order? We ordered the main course only.'},
      ],
      phrases: [
        {'en': 'Could we get a table for two by the window?', 'ar': 'هل يمكننا الحصول على طاولة لشخصين بجوار النافذة؟'},
        {'en': 'What do you recommend from today’s specials?', 'ar': 'بماذا توصي من أطباق اليوم الخاصة؟'},
        {'en': 'Could I have the dressing on the side?', 'ar': 'هل يمكن وضع الصلصة جانباً؟'},
        {'en': 'May we have the bill / check, please?', 'ar': 'هل يمكننا الحصول على الحساب من فضلك؟'},
      ],
      dialogue: [
        {'speaker': 'Waiter', 'en': 'Good evening. Welcome to The Olive Grove. A table for two?', 'ar': 'مساء الخير. أهلاً بكم في مطعم بستان الزيتون. طاولة لشخصين؟'},
        {'speaker': 'Customer', 'en': 'Yes please. Do you have outdoor seating available?', 'ar': 'نعم من فضلك. هل يتوفر مكان للجلوس في الهواء الطلق؟'},
        {'speaker': 'Waiter', 'en': 'Right this way to the patio. Here are your menus.', 'ar': 'من هذا الاتجاه إلى الشرفة الخارجية. تفضلا قائمتي الطعام.'},
        {'speaker': 'Customer', 'en': 'What soup do you have this evening?', 'ar': 'ما هو حساء هذا المساء؟'},
        {'speaker': 'Waiter', 'en': 'We have creamy mushroom soup made with fresh herbs.', 'ar': 'لدينا حساء فطر بالكريمة ومعد بالأعشاب الطازجة.'},
        {'speaker': 'Customer', 'en': 'Sounds lovely. We will start with two bowls.', 'ar': 'يبدو ذلك رائعاً. سنبدأ بوعائين من الحساء.'},
        {'speaker': 'Waiter', 'en': 'Our soup of the day is mushroom. The main courses start at fourteen euros.', 'ar': 'حساء اليوم هو الفطر. الأطباق الرئيسية تبدأ من أربعة عشر يورو.'},
        {'speaker': 'Customer', 'en': 'Does the grilled chicken come with a side dish?', 'ar': 'هل يأتي الدجاج المشوي مع طبق جانبي؟'},
        {'speaker': 'Waiter', 'en': 'It comes with potatoes or rice, and you can add a green salad for three euros.', 'ar': 'يأتي مع بطاطس أو أرز، ويمكنك إضافة سلطة خضراء بثلاثة يورو.'},
        {'speaker': 'Customer', 'en': 'I have a nut allergy. Is the pesto free of nuts?', 'ar': 'لدي حساسية من المكسرات. هل الصلصة الخضراء خالية من المكسرات؟'},
        {'speaker': 'Waiter', 'en': 'The pesto contains pine nuts, so I suggest the tomato sauce instead. I will tell the kitchen.', 'ar': 'الصلصة الخضراء تحتوي على صنوبر، لذلك أقترح صلصة الطماطم بدلاً منها. سأخبر المطبخ.'},
        {'speaker': 'Customer', 'en': 'Thank you for checking. We would also like still water and the bill after dessert.', 'ar': 'شكراً على التحقق. نريد أيضاً ماءً بلا غاز والحساب بعد التحلية.'},
      ],
      exercises: [
        {
          'question': 'What is the primary, largest dish of a meal called?',
          'options': ['Main course', 'Appetizer', 'Receipt', 'Napkin'],
          'correctIndex': 0,
          'explanation': 'Main course هو الطبق الرئيسي للوجبة.'
        },
      ],
      usageNotesAr: [
        '"starter" = المقبلات، "main course" = الطبق الرئيسي، "dessert" = التحلية.',
        '"still water" = ماء بلا غاز، "sparkling water" = ماء غازي.',
        '"the bill" (بريطاني) و"the check" (أمريكي) بجوج بمعنى الحساب.',
      ],
      commonMistakes: [
        {'wrong': 'I want the menu for to see.', 'right': 'I would like to see the menu.', 'whyAr': 'الصيغة المهذبة "I would like" ماشي "I want".'},
        {'wrong': 'Can I have a water?', 'right': 'Can I have some water?', 'whyAr': '"water" غير معدود، فكنستعملو "some".'},
      ],
    ),

    const CurriculumLessonData(
      id: 'lsn_res_02',
      topicKey: 'restaurant',
      topicNameAr: 'المطاعم وتناول الطعام',
      topicNameEn: 'Restaurant & Dining',
      lessonNumber: 2,
      cefrLevel: 'A2',
      titleAr: 'الحساسية الغذائية والطلبات الخاصة',
      titleEn: 'Dietary Preferences, Allergies & Special Orders',
      summaryAr: 'كيفية التعبير عن الحساسية (الجلوتين، المكسرات)، والوجبات النباتية أو الحلال.',
      objectiveAr: 'هدف الدرس: بعد هذا الدرس تقدر تقول للحساسية والطلبات الخاصة: بلا جلوتين، نباتي، حلال.',
      vocabulary: [
        {'id': 'w_res_11', 'en': 'allergy', 'ar': 'حساسية طعام', 'phonetic': '/ˈæl.ə.dʒi/', 'example': 'I have a severe peanut allergy.'},
        {'id': 'w_res_12', 'en': 'vegetarian', 'ar': 'نباتي (لا يأكل اللحوم)', 'phonetic': '/ˌvedʒ.ɪˈteə.ri.ən/', 'example': 'She ordered a vegetarian pasta.'},
        {'id': 'w_res_13', 'en': 'vegan', 'ar': 'نباتي صرف (بدون أي مشتقات حيوانية)', 'phonetic': '/ˈviː.ɡən/', 'example': 'Do you offer vegan dessert options?'},
        {'id': 'w_res_14', 'en': 'gluten-free', 'ar': 'خالٍ من الجلوتين', 'phonetic': '/ˈɡluː.tən friː/', 'example': 'Ask for gluten-free bread.'},
        {'id': 'w_res_15', 'en': 'dairy-free', 'ar': 'خالٍ من مشتقات الحليب واللاكتوز', 'phonetic': '/ˈdeə.ri friː/', 'example': 'I take dairy-free almond milk.'},
        {'id': 'w_res_16', 'en': 'halal', 'ar': 'حلال وفق الشريعة', 'phonetic': '/həˈlɑːl/', 'example': 'All chicken served here is certified halal.'},
        {'id': 'w_res_17', 'en': 'spicy', 'ar': 'حار ومتبل بالفلفل', 'phonetic': '/ˈspaɪ.si/', 'example': 'Please make it mild, not too spicy.'},
        {'id': 'w_res_18', 'en': 'ingredient', 'ar': 'مكون من مكونات الطبق', 'phonetic': '/ɪnˈɡriː.di.ənt/', 'example': 'Check the ingredients for shellfish.'},
        {'id': 'w_res_19', 'en': 'side dish', 'ar': 'طبق جانبي مكمل', 'phonetic': '/ˈsaɪd dɪʃ/', 'example': 'A side dish of steamed vegetables.'},
        {'id': 'w_res_20', 'en': 'well-done / rare', 'ar': 'درجة استواء اللحم', 'phonetic': '/ˌwel ˈdʌn/', 'example': 'Do you want your steak well-done or rare?'},
        {'id': 'w_cx_9117', 'en': 'nuts', 'ar': 'الكاوكاو والمكسرات', 'phonetic': '/nʌts/', 'example': 'I cannot eat nuts. Does this dessert contain nuts?'},
        {'id': 'w_cx_9118', 'en': 'shellfish', 'ar': 'الفقريات البحرية', 'phonetic': '/ˈʃelfɪʃ/', 'example': 'She is allergic to shellfish. The soup is made with shellfish.'},
        {'id': 'w_cx_9119', 'en': 'gluten', 'ar': 'الغلوتين', 'phonetic': '/ˈɡluːtən/', 'example': 'Do you have gluten-free bread? Gluten is in wheat and barley.'},
        {'id': 'w_cx_9120', 'en': 'dairy', 'ar': 'الحليب ومشتقاته', 'phonetic': '/ˈderi/', 'example': 'I avoid dairy in the morning. This sauce contains dairy.'},
      ],
      phrases: [
        {'en': 'Does this dish contain any nuts or dairy?', 'ar': 'هل يحتوي هذا الطبق على أي مكسرات أو مشتقات حليب؟'},
        {'en': 'I am allergic to seafood, please be careful.', 'ar': 'لدي حساسية من المأكولات البحرية، يرجى الحذر.'},
        {'en': 'Can this meal be prepared without onions?', 'ar': 'هل يمكن تحضير هذه الوجبة بدون بصل؟'},
        {'en': 'Is the meat cooked with separate utensils?', 'ar': 'هل يتم طهي اللحم بأدوات منفصلة لمنع التلوث؟'},
      ],
      dialogue: [
        {'speaker': 'Server', 'en': 'Are you ready to order your entrees?', 'ar': 'هل أنتم جاهزون لطلب أطباقكم الرئيسية؟'},
        {'speaker': 'Guest', 'en': 'Yes, but I must mention that I am strictly gluten-free.', 'ar': 'نعم، ولكن يجب أن أذكر أنني ممنوع تماماً من الجلوتين.'},
        {'speaker': 'Server', 'en': 'Thank you for letting us know. Our chef uses dedicated cookware.', 'ar': 'شكراً لإبلاغنا. طاهينا يستخدم أواني طهي مخصصة لذلك.'},
        {'speaker': 'Guest', 'en': 'Is the grilled seabass safe for me to have?', 'ar': 'هل سمك القاروص المشوي آمن بالنسبة لي؟'},
        {'speaker': 'Server', 'en': 'Yes, with olive oil and roasted potatoes, completely gluten-free.', 'ar': 'نعم، مع زيت الزيتون والبطاطس المحمصة، وخالٍ تماماً من الجلوتين.'},
        {'speaker': 'Guest', 'en': 'Wonderful, I will have that please.', 'ar': 'رائع، سآخذ ذلك من فضلك.'},
        {'speaker': 'Guest', 'en': 'Could the sauce be served on the side?', 'ar': 'واش يمكن الصلصة تجي فجنب؟'},
        {'speaker': 'Server', 'en': 'Of course. I will also ask the kitchen to avoid cross contact with flour.', 'ar': 'بالتأكيد. وغادي نطلب من المطبخ يتجنب أي تلامس مع الطحين.'},
        {'speaker': 'Guest', 'en': 'Thank you. Does the dessert menu have a gluten-free option?', 'ar': 'شكراً. واش فقائمة التحلية كاين خيار بلا جلوتين؟'},
        {'speaker': 'Server', 'en': 'The chocolate mousse is gluten-free, and the fruit salad as well.', 'ar': 'موس الشوكولا بلا جلوتين، وسلطة الفواكه حتى هي.'},
        {'speaker': 'Guest', 'en': 'Perfect, we will take two mousses.', 'ar': 'ممتاز، غادي ناخدو جوج موس.'},
        {'speaker': 'Server', 'en': 'I will place the order now and bring a gluten-free bread basket.', 'ar': 'غادي نسجل الطلب دابا ونجيب سلة خبز بلا جلوتين.'},
      ],
      exercises: [
        {
          'question': 'What does "gluten-free" mean?',
          'options': ['Contains no wheat or gluten proteins', 'Made only with sugar', 'Extra salty', 'Deep fried'],
          'correctIndex': 0,
          'explanation': 'Gluten-free يعني خلو الطعام تماماً من بروتينات القمح والجلوتين.'
        },
      ],
      usageNotesAr: [
        '"gluten-free" = بلا جلوتين، "cross contact" = تلامس مع أكل آخر.',
        '"on the side" = الصلصة فجنب، "to go" = للخارج.',
        '"allergy" = حساسية، و"intolerance" = عدم تحمل (أخف).',
      ],
      commonMistakes: [
        {'wrong': 'I have allergy to nuts.', 'right': 'I am allergic to nuts.', 'whyAr': 'كنقولو "allergic to".'},
        {'wrong': 'Can I have the sauce in the side?', 'right': 'Can I have the sauce on the side?', 'whyAr': 'التعبير الثابت "on the side".'},
      ],
    ),

    const CurriculumLessonData(
      id: 'lsn_res_03',
      topicKey: 'restaurant',
      topicNameAr: 'المطاعم وتناول الطعام',
      topicNameEn: 'Restaurant & Dining',
      lessonNumber: 3,
      cefrLevel: 'B1',
      titleAr: 'دفع الفاتورة، البقشيش، وتسوية الملاحظات',
      titleEn: 'Paying the Bill, Tipping Etiquette & Feedback',
      summaryAr: 'طرق الدفع، ثقافة البقشيش (Tip)، تقسيم الفاتورة مع الأصدقاء، وتقديم ملاحظات مهذبة.',
      objectiveAr: 'هدف الدرس: بعد هذا الدرس تقدر تخلص الفاتورة، تقسمها مع صحابك، وتقدم ملاحظة مهذبة.',
      vocabulary: [
        {'id': 'w_res_21', 'en': 'bill / check', 'ar': 'فاتورة الحساب', 'phonetic': '/bɪl/', 'example': 'Could we settle the check, please?'},
        {'id': 'w_res_22', 'en': 'tip / gratuity', 'ar': 'إكرامية / بقشيش', 'phonetic': '/tɪp/', 'example': 'A fifteen percent tip is customary.'},
        {'id': 'w_res_23', 'en': 'split the bill', 'ar': 'تقسيم الفاتورة بالتساوي', 'phonetic': '/splɪt ðə bɪl/', 'example': 'Can we split the bill four ways?'},
        {'id': 'w_res_24', 'en': 'receipt', 'ar': 'إيصال الدفع المالي', 'phonetic': '/rɪˈsiːt/', 'example': 'Keep the receipt for expense reporting.'},
        {'id': 'w_res_25', 'en': 'complimentary', 'ar': 'مجاني / ضيافة من المطعم', 'phonetic': '/ˌkɒm.plɪˈmen.tər.i/', 'example': 'Enjoy a complimentary mint tea.'},
        {'id': 'w_res_26', 'en': 'service charge', 'ar': 'رسوم الخدمة المضافة', 'phonetic': '/ˈsɜː.vɪs ˌtʃɑːdʒ/', 'example': 'The service charge is included in total.'},
        {'id': 'w_res_27', 'en': 'overcooked', 'ar': 'مطبوخ أكثر من اللازم وجاف', 'phonetic': '/ˌəʊ.vəˈkʊkt/', 'example': 'The steak was unfortunately overcooked.'},
        {'id': 'w_res_28', 'en': 'refund', 'ar': 'استرداد المبلغ المدفوع', 'phonetic': '/ˈriː.fʌnd/', 'example': 'The manager offered a full refund.'},
        {'id': 'w_res_29', 'en': 'doggy bag / takeaway', 'ar': 'علبة لتناول باقي الطعام بالمنزل', 'phonetic': '/ˈdɒɡ.i bæɡ/', 'example': 'Could I have a doggy bag for the leftover pizza?'},
        {'id': 'w_res_30', 'en': 'contactless', 'ar': 'الدفع اللاسلكي السريع', 'phonetic': '/ˈkɒn.tæk.ləs/', 'example': 'I will pay with contactless phone card.'},
        {'id': 'w_cx_9121', 'en': 'card machine', 'ar': 'الماكينة ديال الكارط', 'phonetic': '/kɑːrd məˈʃiːn/', 'example': 'Can I pay with the card machine? The card machine is not working today.'},
        {'id': 'w_cx_9122', 'en': 'cash payment', 'ar': 'الخلاص كاش', 'phonetic': '/kæʃ ˈpeɪmənt/', 'example': 'Cash payment is also possible. We accept cash payment at the counter.'},
        {'id': 'w_cx_9123', 'en': 'change', 'ar': 'الصرف', 'phonetic': '/tʃeɪndʒ/', 'example': 'Here is your change. Keep the change, please.'},
        {'id': 'w_cx_9124', 'en': 'to go', 'ar': 'للخارج', 'phonetic': '/tə ɡoʊ/', 'example': 'I would like the salad to go. We ordered two coffees to go.'},
      ],
      phrases: [
        {'en': 'Could we split the bill evenly between us?', 'ar': 'هل يمكننا تقسيم الفاتورة بالتساوي بيننا؟'},
        {'en': 'Is service included in the final total?', 'ar': 'هل رسوم الخدمة مشمولة في المبلغ الإجمالي؟'},
        {'en': 'Everything was exceptional, compliments to the chef!', 'ar': 'كل شيء كان استثنائياً، أبلغوا تحياتنا للطاهي!'},
        {'en': 'Could you wrap this up for takeaway?', 'ar': 'هل يمكنك تغليف هذا المتبقي لأخذه معي؟'},
      ],
      dialogue: [
        {'speaker': 'Guest', 'en': 'Excuse me, could we have the bill whenever you are ready?', 'ar': 'عفواً، هل يمكننا أخذ الفاتورة عندما تكون جاهزاً؟'},
        {'speaker': 'Server', 'en': 'Right away. Did you enjoy your meals tonight?', 'ar': 'حالاً. هل استمتعتم بوجباتكم الليلة؟'},
        {'speaker': 'Guest', 'en': 'The seafood risotto was phenomenal. Thank you.', 'ar': 'طبق ريزوتو المأكولات البحرية كان خيالياً. شكراً لك.'},
        {'speaker': 'Server', 'en': 'Here is the bill. Would you like to pay together or separate?', 'ar': 'تفضل الفاتورة. هل تودان الدفع معاً أم منفصلين؟'},
        {'speaker': 'Guest', 'en': 'We will split it equally on two cards, please.', 'ar': 'سنقسمها بالتساوي على بطاقتين من فضلك.'},
        {'speaker': 'Server', 'en': 'Of course. I will bring the card terminal over to your table.', 'ar': 'بالتأكيد. سأحضر جهاز الدفع الإلكتروني إلى طاولتكم.'},
        {'speaker': 'Guest', 'en': 'Is the service charge already on the bill?', 'ar': 'واش رسوم الخدمة ديجا فالفاكتورة؟'},
        {'speaker': 'Server', 'en': 'Yes, twelve and a half percent, and you can remove it if you prefer.', 'ar': 'إيه، اثنا عشر ونصف بالمئة، ويمكن تحيدها إلا بغيتي.'},
        {'speaker': 'Guest', 'en': 'We will keep it, the service was excellent. Can we pay by card?', 'ar': 'غادي نخليوها، الخدمة كانت ممتازة. واش نقدرو نخلصو بالكارت؟'},
        {'speaker': 'Server', 'en': 'Of course. Do you need a printed receipt for expenses?', 'ar': 'بالتأكيد. واش محتاجين فاكتورة مطبوعة للمصاريف؟'},
        {'speaker': 'Guest', 'en': 'Yes please, one receipt for each card.', 'ar': 'إيه من فضلك، فاكتورة لكل كارت.'},
        {'speaker': 'Server', 'en': 'I will bring both copies with the terminal in a moment.', 'ar': 'غادي نجيب الجوج نسخ مع الجهاز فدقيقة.'},
      ],
      exercises: [
        {
          'question': 'What is an extra sum of money given to servers for good service called?',
          'options': ['Tip / Gratuity', 'Baggage fee', 'Fine', 'Tax return'],
          'correctIndex': 0,
          'explanation': 'Tip أو Gratuity هي الإكرامية المقدمة مقابل الخدمة الممتازة.'
        },
      ],
      usageNotesAr: [
        '"service charge" = رسوم الخدمة، و"tip" = البقشيش.',
        '"split the bill" = تقسمو الحساب.',
        '"receipt" = الفاكتورة الورقية، "invoice" = فاكتورة رسمية.',
      ],
      commonMistakes: [
        {'wrong': 'We paid the bill together with my friend.', 'right': 'We split the bill.', 'whyAr': 'التعبير الطبيعي هو "split the bill".'},
        {'wrong': 'Can you bring me the addition?', 'right': 'Can you bring me the bill?', 'whyAr': '"addition" ماشي المستعملة هنا.'},
      ],
    ),

    // ==========================================
    // 7. HOTEL & ACCOMMODATION (3 الدروس)
    // ==========================================
    const CurriculumLessonData(
      id: 'lsn_ht_01',
      topicKey: 'hotel',
      topicNameAr: 'الفنادق والإقامة',
      topicNameEn: 'Hotel & Accommodation',
      lessonNumber: 1,
      cefrLevel: 'A1',
      titleAr: 'تسجيل الوصول ومفاتيح الغرفة الفندقية',
      titleEn: 'Hotel Check-in, Room Keys & Amenities',
      summaryAr: 'المفردات الأساسية لمكتب الاستقبال: تسجيل الوصول، كرت الغرفة، وخدمات الفندق.',
      objectiveAr: 'هدف الدرس: بعد هذا الدرس تقدر تسجل الوصول للفندق، تاخد كرت الغرفة، وتسول على خدمات الفندق.',
      vocabulary: [
        {'id': 'w_ht_01', 'en': 'reception / front desk', 'ar': 'مكتب الاستقبال', 'phonetic': '/rɪˈsep.ʃən/', 'example': 'Check in at the front desk.'},
        {'id': 'w_ht_02', 'en': 'keycard', 'ar': 'بطاقة المفتاح الإلكترونية', 'phonetic': '/ˈkiːˌkɑːd/', 'example': 'Tap your keycard to unlock the door.'},
        {'id': 'w_ht_03', 'en': 'check-in', 'ar': 'تسجيل الوصول للفندق', 'phonetic': '/ˈtʃek.ɪn/', 'example': 'Standard check-in begins at 3:00 PM.'},
        {'id': 'w_ht_04', 'en': 'check-out', 'ar': 'تسجيل المغادرة وإنهاء الإقامة', 'phonetic': '/ˈtʃek.aʊt/', 'example': 'Check-out is by eleven in the morning.'},
        {'id': 'w_ht_05', 'en': 'elevator / lift', 'ar': 'المصعد الكهربائي', 'phonetic': '/ˈel.ɪ.veɪ.tər/', 'example': 'Take the elevator to the fifth floor.'},
        {'id': 'w_ht_06', 'en': 'bellhop / porter', 'ar': 'حمال الحقائب بالفندق', 'phonetic': '/ˈbel.hɒp/', 'example': 'The porter carried our bags to our room.'},
        {'id': 'w_ht_07', 'en': 'lobby', 'ar': 'ردهة الفندق الرئيسية', 'phonetic': '/ˈlɒb.i/', 'example': 'Let’s meet in the hotel lobby.'},
        {'id': 'w_ht_08', 'en': 'amenities', 'ar': 'مرافق وخدمات الفندق', 'phonetic': '/əˈmiː.nə.tiz/', 'example': 'Complimentary pool and gym amenities.'},
        {'id': 'w_ht_09', 'en': 'suite', 'ar': 'جناح فندقي فاخر', 'phonetic': '/swiːt/', 'example': 'They upgraded us to an executive suite.'},
        {'id': 'w_ht_10', 'en': 'minibar', 'ar': 'ثلاجة المشروبات الصغيرة بالغرفة', 'phonetic': '/ˈmɪn.i.bɑːr/', 'example': 'Items in the minibar carry an extra charge.'},
        {'id': 'w_cx_9126', 'en': 'twin room', 'ar': 'غرفة بجوج ناموسيات', 'phonetic': '/twɪn ruːm/', 'example': 'A twin room is better for friends. We booked a twin room with a sea view.'},
        {'id': 'w_cx_9127', 'en': 'sea view', 'ar': 'منظر البحر', 'phonetic': '/siː vjuː/', 'example': 'Does the room have a sea view? The sea view room costs more.'},
        {'id': 'w_cx_9128', 'en': 'room key', 'ar': 'مفتاح الغرفة', 'phonetic': '/ruːm kiː/', 'example': 'The room key stopped working. Please leave the room key at reception.'},
      ],
      phrases: [
        {'en': 'I have a reservation under the name of Tariq.', 'ar': 'لدي حجز مسبق باسم طارق.'},
        {'en': 'Is breakfast included with our room rate?', 'ar': 'هل وجبة الإفطار مشمولة مع سعر الغرفة؟'},
        {'en': 'What time does the swimming pool close?', 'ar': 'في أي ساعة يُغلق المسبح؟'},
        {'en': 'Could we get an extra keycard for the room?', 'ar': 'هل يمكننا الحصول على بطاقة مفتاح إضافية للغرفة؟'},
      ],
      dialogue: [
        {'speaker': 'Receptionist', 'en': 'Good afternoon sir, welcome to the Grand Palace.', 'ar': 'مساء الخير سيدي، أهلاً بك في قصر جراند بالاس.'},
        {'speaker': 'Guest', 'en': 'Hello, I have a reservation for three nights under Tariq.', 'ar': 'مرحباً، لدي حجز لمدة ثلاث ليالٍ باسم طارق.'},
        {'speaker': 'Receptionist', 'en': 'Yes, a deluxe king room on the sixth floor with city view.', 'ar': 'نعم، غرفة ديلوكس بسرير كبير في الطابق السادس تطل على المدينة.'},
        {'speaker': 'Guest', 'en': 'What time is breakfast served in the morning?', 'ar': 'في أي وقت يُقدم الإفطار صباحاً؟'},
        {'speaker': 'Receptionist', 'en': 'From six thirty until ten thirty on the mezzanine level.', 'ar': 'من السادسة والنصف حتى العاشرة والنصف في طابق الميزانين.'},
        {'speaker': 'Guest', 'en': 'Wonderful. Thank you for your warm assistance.', 'ar': 'رائع. أشكرك على مساعدتك اللطيفة.'},
        {'speaker': 'Guest', 'en': 'Is the room rate inclusive of breakfast and the city tax?', 'ar': 'هل سعر الغرفة يشمل الإفطار وضريبة المدينة؟'},
        {'speaker': 'Receptionist', 'en': 'Breakfast is included, and the city tax is two euros per person per night.', 'ar': 'الإفطار مشمول، وضريبة المدينة يوروانان للشخص في الليلة.'},
        {'speaker': 'Guest', 'en': 'Could I have a room on a higher floor away from the lift?', 'ar': 'هل يمكنني الحصول على غرفة في طابق أعلى بعيداً عن المصعد؟'},
        {'speaker': 'Receptionist', 'en': 'I can move you to room 812 on the eighth floor tomorrow morning.', 'ar': 'يمكنني نقلك إلى الغرفة 812 في الطابق الثامن صباح الغد.'},
        {'speaker': 'Guest', 'en': 'What is the Wi-Fi password, and is there a gym?', 'ar': 'ما هي كلمة مرور الواي فاي، وهل هناك صالة رياضية؟'},
        {'speaker': 'Receptionist', 'en': 'The password is on your key card sleeve. The gym is on the second floor and opens at six.', 'ar': 'كلمة المرور مطبوعة على غلاف بطاقة غرفتك. الصالة الرياضية في الطابق الثاني وتفتح على السادسة.'},
      ],
      exercises: [
        {
          'question': 'What electronic item is commonly used to unlock modern hotel rooms?',
          'options': ['Keycard', 'Flashlight', 'Stamp', 'Mirror'],
          'correctIndex': 0,
          'explanation': 'Keycard هي البطاقة الذكية المستخدمة لفتح أبواب الفنادق.'
        },
      ],
      usageNotesAr: [
        '"check in" = تسجل الوصول، "check out" = تسجل المغادرة.',
        '"room rate" = ثمن الغرفة فالليلة، و"city tax" = ضريبة المدينة.',
        '"included" = مشمول، "extra" = بزيادة.',
      ],
      commonMistakes: [
        {'wrong': 'I have a reservation for three night.', 'right': 'I have a reservation for three nights.', 'whyAr': 'الجمع خاصو "nights".'},
        {'wrong': 'The breakfast is include.', 'right': 'Breakfast is included.', 'whyAr': 'الصفة "included" ماشي الفعل.'},
      ],
    ),

    const CurriculumLessonData(
      id: 'lsn_ht_02',
      topicKey: 'hotel',
      topicNameAr: 'الفنادق والإقامة',
      topicNameEn: 'Hotel & Accommodation',
      lessonNumber: 2,
      cefrLevel: 'A2',
      titleAr: 'خدمة الغرف والنظافة والصيانة',
      titleEn: 'Room Service, Housekeeping & Guest Inquiries',
      summaryAr: 'طلب تنظيف الغرفة، المناشف الإضافية، خدمة الإفطار في الغرفة، وطلب صيانة التكييف.',
      objectiveAr: 'هدف الدرس: بعد هذا الدرس تقدر تطلب تنظيف الغرفة أو منشفة زايدة أو صيانة وتشرح المشكل.',
      vocabulary: [
        {'id': 'w_ht_11', 'en': 'housekeeping', 'ar': 'خدمة تدبير ونظافة الغرف', 'phonetic': '/ˈhaʊsˌkiː.pɪŋ/', 'example': 'Housekeeping cleans the rooms daily.'},
        {'id': 'w_ht_12', 'en': 'room service', 'ar': 'خدمة توصيل الطعام للغرفة', 'phonetic': '/ˈruːm ˌsɜː.vɪs/', 'example': 'Order late night room service.'},
        {'id': 'w_ht_13', 'en': 'towel', 'ar': 'منشفة استحمام', 'phonetic': '/taʊəl/', 'example': 'Could we please request fresh towels?'},
        {'id': 'w_ht_14', 'en': 'air conditioning', 'ar': 'مكيف الهواء', 'phonetic': '/ˈeə kənˌdɪʃ.ən.ɪŋ/', 'example': 'The air conditioning is set to 22 degrees.'},
        {'id': 'w_ht_15', 'en': 'do not disturb', 'ar': 'علامة الرجاء عدم الإزعاج', 'phonetic': '/duː nɒt dɪˈstɜːb/', 'example': 'Hang the do not disturb sign on the handle.'},
        {'id': 'w_ht_16', 'en': 'wake-up call', 'ar': 'مكالمة الإيقاظ الصباحية', 'phonetic': '/ˈweɪk.ʌp ˌkɔːl/', 'example': 'Set a wake-up call for six in the morning.'},
        {'id': 'w_ht_17', 'en': 'laundry service', 'ar': 'خدمة غسيل وكي الملابس', 'phonetic': '/ˈlɔːn.dri ˌsɜː.vɪs/', 'example': 'The hotel provides same-day laundry service.'},
        {'id': 'w_ht_18', 'en': 'safe deposit box', 'ar': 'خزنة الأمانات بالغرفة', 'phonetic': '/ˌseɪf dɪˈpɒz.ɪt ˌbɒks/', 'example': 'Store your passports in the safe deposit box at reception.'},
        {'id': 'w_ht_19', 'en': 'complaint', 'ar': 'شكوى أو بلاغ عن خلل', 'phonetic': '/kəmˈpleɪnt/', 'example': 'We lodged a complaint regarding noisy plumbing.'},
        {'id': 'w_ht_20', 'en': 'maintenance', 'ar': 'فريق الصيانة الفنية', 'phonetic': '/ˈmeɪn.tən.əns/', 'example': 'Maintenance repaired the shower immediately.'},
        {'id': 'w_cx_9129', 'en': 'extra pillow', 'ar': 'ناموسية زايدة', 'phonetic': '/ˈekstrə ˈpɪloʊ/', 'example': 'Could I have an extra pillow? Housekeeping brought an extra pillow quickly.'},
        {'id': 'w_cx_9130', 'en': 'broken', 'ar': 'مهرّس / خاسر', 'phonetic': '/ˈbroʊkən/', 'example': 'The lamp in my room is broken. The air conditioning is broken.'},
        {'id': 'w_cx_9131', 'en': 'plumber', 'ar': 'السباك', 'phonetic': '/ˈplʌmər/', 'example': 'We will send a plumber to your room. The plumber fixed the shower this morning.'},
        {'id': 'w_cx_9132', 'en': 'fresh towels', 'ar': 'مناشف نقية', 'phonetic': '/freʃ ˈtaʊəlz/', 'example': 'Could we have fresh towels, please? Fresh towels are in the bathroom.'},
      ],
      phrases: [
        {'en': 'Could we please get two extra pillows and blankets?', 'ar': 'هل يمكننا الحصول على وسادتين وبطانيتين إضافيتين؟'},
        {'en': 'The air conditioner in room 504 is making noise.', 'ar': 'مكيف الهواء في الغرفة 504 يصدر صوتاً.'},
        {'en': 'Can we schedule a wake-up call for 7:00 AM?', 'ar': 'هل يمكن تحديد مكالمة إيقاظ في السابعة صباحاً؟'},
        {'en': 'Could housekeeping make up our room now?', 'ar': 'هل يمكن لخدمة النظافة ترتيب غرفتنا الآن؟'},
      ],
      dialogue: [
        {'speaker': 'Guest', 'en': 'Hello front desk, this is room 412.', 'ar': 'مرحباً مكتب الاستقبال، هذه الغرفة 412.'},
        {'speaker': 'Operator', 'en': 'Good evening, how may I assist you tonight?', 'ar': 'مساء الخير، كيف يمكنني مساعدتك الليلة؟'},
        {'speaker': 'Guest', 'en': 'The hot water in our shower seems to have stopped running.', 'ar': 'يبدو أن الماء الساخن في الدش قد توقف.'},
        {'speaker': 'Operator', 'en': 'I apologize for the inconvenience. I will dispatch maintenance right now.', 'ar': 'أعتذر عن هذا الإزعاج. سأرسل فني الصيانة فوراً.'},
        {'speaker': 'Guest', 'en': 'Could they also bring two extra bath towels?', 'ar': 'هل يمكنهم أيضاً إحضار منشفتي استحمام إضافيتين؟'},
        {'speaker': 'Operator', 'en': 'Certainly, our staff will be at your door within five minutes.', 'ar': 'بالتأكيد، سيكون موظفنا عند باب غرفتك خلال خمس دقائق.'},
        {'speaker': 'Guest', 'en': 'Also, the air conditioning is making a loud noise.', 'ar': 'حتى المكيف كيدير صداع قوي.'},
        {'speaker': 'Operator', 'en': 'I will add that to the maintenance ticket, and I can move you to another room if you prefer.', 'ar': 'غادي نزيدها فتذكرة الصيانة، ويمكن ننقلك لغرفة أخرى إلا بغيتي.'},
        {'speaker': 'Guest', 'en': 'A quiet room would be better. Is there one available tonight?', 'ar': 'غرفة هادية غادي تكون أحسن. واش كاينة وحدة متوفرة الليلة؟'},
        {'speaker': 'Operator', 'en': 'Room 508 is free, the same size on a quiet side. I will send the key up.', 'ar': 'الغرفة 508 خاوية، بنفس الحجم فجهة هادية. غادي نصيفط ليك المفتاح.'},
        {'speaker': 'Guest', 'en': 'Thank you. What time does the restaurant stop serving?', 'ar': 'شكراً. فوقاش كيسالي المطعم الخدمة؟'},
        {'speaker': 'Operator', 'en': 'Last orders at ten thirty, and room service runs until midnight.', 'ar': 'آخر طلب فالعشرة والنص، وخدمة الغرف حتى منتصف الليل.'},
      ],
      exercises: [
        {
          'question': 'What service delivers food directly to a hotel room?',
          'options': ['Room service', 'Valet parking', 'Luggage claim', 'Dry cleaning'],
          'correctIndex': 0,
          'explanation': 'Room service هي خدمة توصيل الوجبات مباشرة إلى غرفة النزيل.'
        },
      ],
      usageNotesAr: [
        '"maintenance" = الصيانة، "ticket" هنا = تذكرة طلب إصلاح.',
        '"room service" = خدمة الغرف، "last orders" = آخر طلب فالماكلة.',
        '"move you to another room" = ينقلك لغرفة أخرى.',
      ],
      commonMistakes: [
        {'wrong': 'The air conditioning not works.', 'right': 'The air conditioning does not work.', 'whyAr': 'بعد "does" الفعل بلا "s".'},
        {'wrong': 'I want another room change.', 'right': 'I would like to change rooms.', 'whyAr': 'الصيغة المهذبة والبنية الصحيحة.'},
      ],
    ),

    const CurriculumLessonData(
      id: 'lsn_ht_03',
      topicKey: 'hotel',
      topicNameAr: 'الفنادق والإقامة',
      topicNameEn: 'Hotel & Accommodation',
      lessonNumber: 3,
      cefrLevel: 'B1',
      titleAr: 'المغادرة وتخزين الحقائب والترقية',
      titleEn: 'Check-out, Luggage Storage & Late Departure',
      summaryAr: 'إجراءات تمديد الإقامة، طلب المغادرة المتأخرة، وتخزين الأمتعة مؤقتاً.',
      objectiveAr: 'هدف الدرس: بعد هذا الدرس تقدر تطلب مغادرة متأخرة وتخزن الحقائب وتفهم شروط تمديد الإقامة.',
      vocabulary: [
        {'id': 'w_ht_21', 'en': 'late check-out', 'ar': 'المغادرة المتأخرة', 'phonetic': '/ˌleɪt ˈtʃek.aʊt/', 'example': 'We requested late check-out until 2:00 PM.'},
        {'id': 'w_ht_22', 'en': 'luggage storage', 'ar': 'حفظ وتخزين الأمتعة المؤقت', 'phonetic': '/ˈlʌɡ.ɪdʒ ˌstɔː.rɪdʒ/', 'example': 'Leave your bags in luggage storage after check-out.'},
        {'id': 'w_ht_23', 'en': 'valet parking', 'ar': 'خدمة صف السيارات الفندقية', 'phonetic': '/ˈvæl.eɪ ˌpɑː.kɪŋ/', 'example': 'Valet parking is available at the entrance.'},
        {'id': 'w_ht_24', 'en': 'incidental charges', 'ar': 'المصاريف والنفقات الإضافية', 'phonetic': '/ˌɪn.sɪˈden.təl ˈtʃɑːdʒɪz/', 'example': 'The deposit covers incidental charges such as the minibar.'},
        {'id': 'w_ht_25', 'en': 'shuttle service', 'ar': 'حافلة النقل الترددي للمطار', 'phonetic': '/ˈʃʌt.əl ˌsɜː.vɪs/', 'example': 'The free shuttle service to the airport departs hourly.'},
        {'id': 'w_ht_26', 'en': 'upgrade', 'ar': 'ترقية مستوى الغرفة', 'phonetic': '/ˈʌp.ɡreɪd/', 'example': 'They offered a complimentary suite upgrade.'},
        {'id': 'w_ht_27', 'en': 'concierge', 'ar': 'مسؤول خدمة النزلاء والإرشاد', 'phonetic': '/kɒn.siˈeəʒ/', 'example': 'The concierge booked theatre tickets for us.'},
        {'id': 'w_ht_28', 'en': 'invoice', 'ar': 'الفاتورة الضريبية النهائية', 'phonetic': '/ˈɪn.vɔɪs/', 'example': 'Please email the company tax invoice.'},
        {'id': 'w_ht_29', 'en': 'refund policy', 'ar': 'سياسة استرداد وإلغاء الحجز', 'phonetic': '/ˈriː.fʌnd ˌpɒl.ə.si/', 'example': 'Free cancellation according to their refund policy.'},
        {'id': 'w_ht_30', 'en': 'hospitality', 'ar': 'كرم الضيافة وحسن الاستقبال', 'phonetic': '/ˌhɒs.pɪˈtæl.ə.ti/', 'example': 'We thoroughly enjoyed their warm Moroccan hospitality.'},
        {'id': 'w_cx_9133', 'en': 'airport transfer', 'ar': 'النقل للمطار', 'phonetic': '/ˈerpɔːrt ˈtrænsfɜːr/', 'example': 'Is the airport transfer included? We booked an airport transfer for six in the morning.'},
        {'id': 'w_cx_9134', 'en': 'express check-out', 'ar': 'مغادرة سريعة', 'phonetic': '/ɪkˈspres tʃek aʊt/', 'example': 'Express check-out saves time. You can use express check-out on the app.'},
        {'id': 'w_cx_9135', 'en': 'feedback form', 'ar': 'استمارة الرأي', 'phonetic': '/ˈfiːdbæk fɔːrm/', 'example': 'Please complete the feedback form. The feedback form asks about the staff.'},
        {'id': 'w_cx_9136', 'en': 'luggage tag', 'ar': 'بطاقة الحقائب', 'phonetic': '/ˈlʌɡɪdʒ tæɡ/', 'example': 'Keep your luggage tag with you. The luggage tag shows the number of your bags.'},
      ],
      phrases: [
        {'en': 'Could we store our luggage until our evening flight?', 'ar': 'هل يمكننا حفظ حقائبنا هنا حتى موعد رحلتنا المسائية؟'},
        {'en': 'Is it possible to arrange a late check-out today?', 'ar': 'هل من الممكن ترتيب مغادرة متأخرة اليوم؟'},
        {'en': 'Could you please call a taxi for the international airport?', 'ar': 'هل يمكنك استدعاء تاكسي للتوجه إلى المطار الدولي؟'},
        {'en': 'We had a pleasant stay, thank you for the hospitality.', 'ar': 'قضينا إقامة ممتعة للغاية، شكراً لحسن ضيافتكم.'},
      ],
      dialogue: [
        {'speaker': 'Guest', 'en': 'Good morning, we are checking out of room 305.', 'ar': 'صباح الخير، نود إنهاء الإقامة والمغادرة من الغرفة 305.'},
        {'speaker': 'Clerk', 'en': 'Certainly. How was everything during your stay with us?', 'ar': 'بكل سرور. كيف كانت إقامتكم معنا؟'},
        {'speaker': 'Guest', 'en': 'Wonderful! The breakfast spread and spa were top-notch.', 'ar': 'رائعة! بوفيه الإفطار والمنتجع الصحي كانا من الدرجة الأولى.'},
        {'speaker': 'Clerk', 'en': 'Here is your final zero-balance statement. Any luggage to hold?', 'ar': 'ها هو كشف حسابك النهائي بخلو طرف. هل لديكم حقائب لتخزينها؟'},
        {'speaker': 'Guest', 'en': 'Yes, two bags. Our flight is not until eight o’clock tonight.', 'ar': 'نعم، حقيبتان. رحلتنا لن تنطلق إلا في الثامنة مساءً.'},
        {'speaker': 'Clerk', 'en': 'Here are your baggage claim tags. Have a pleasant journey home!', 'ar': 'تفضل بطاقتي استلام الأمتعة. رحلة عودة ميمونة وسعيدة!'},
        {'speaker': 'Guest', 'en': 'Could we leave the bags until six this evening?', 'ar': 'واش نقدرو نخليو الحقائب حتى الستة فالعشية؟'},
        {'speaker': 'Clerk', 'en': 'Certainly, the luggage room is free and it is open until ten.', 'ar': 'بالتأكيد، غرفة الأمتعة مجانية وكتفتح حتى العشرة.'},
        {'speaker': 'Guest', 'en': 'Is there a shuttle to the airport?', 'ar': 'واش كاين نقل للمطار؟'},
        {'speaker': 'Clerk', 'en': 'It leaves every thirty minutes from the side entrance and costs nine euros.', 'ar': 'كيدوز كل ثلاثين دقيقة من الباب الجانبي وكيدير تسعة يورو.'},
        {'speaker': 'Guest', 'en': 'And can we keep the room key as a souvenir?', 'ar': 'وواش نقدرو نخليو مفتاح الغرفة كتذكار؟'},
        {'speaker': 'Clerk', 'en': 'You may, we only deactivate the card. The deposit returns to your card in three days.', 'ar': 'يمكن، حنا غير كنوقفوا الكارت. الضمانة كترجع للكارت ديالك فثلاثة أيام.'},
      ],
      exercises: [
        {
          'question': 'What hotel service safely holds your bags after check-out before your flight?',
          'options': ['Luggage storage', 'Minibar', 'Fire alarm', 'Wake-up call'],
          'correctIndex': 0,
          'explanation': 'Luggage storage هي خدمة حفظ الأمتعة المؤقتة للنزلاء بعد تسجيل الخروج.'
        },
      ],
      usageNotesAr: [
        '"check out" = تسجل المغادرة، "late checkout" = خروج متأخر.',
        '"luggage room" = غرفة الأمتعة، "shuttle" = نقل مكوكي.',
        '"deposit" = الضمانة اللي كترجع من بعد.',
      ],
      commonMistakes: [
        {'wrong': 'I will check out the room at 11.', 'right': 'I will check out at 11.', 'whyAr': '"check out" ما كتحتاجش "the room".'},
        {'wrong': 'The hotel offers a shutle to the airport.', 'right': 'The hotel offers a shuttle to the airport.', 'whyAr': 'الإملاء: shuttle.'},
      ],
    ),

    // ==========================================
    // 8. SHOPPING & STORES (3 الدروس)
    // ==========================================
    const CurriculumLessonData(
      id: 'lsn_sh_01',
      topicKey: 'shopping',
      topicNameAr: 'التسوق والمتاجر',
      topicNameEn: 'Shopping & Stores',
      lessonNumber: 1,
      cefrLevel: 'A1',
      titleAr: 'في المتجر: الأسعار والمقاسات والألوان',
      titleEn: 'In the Store: Prices, Sizes & Colors',
      summaryAr: 'المفردات الأساسية للشراء: السؤال عن السعر، المقاس، وتجربة الملابس.',
      objectiveAr: 'هدف الدرس: بعد هذا الدرس تقدر تسول على الثمن والمقاس واللون وتجرب لباس فالمتجر.',
      vocabulary: [
        {'id': 'w_sh_01', 'en': 'price', 'ar': 'السعر / الثمن', 'phonetic': '/praɪs/', 'example': 'What is the retail price of this jacket?'},
        {'id': 'w_sh_02', 'en': 'size', 'ar': 'المقاس (صغير، متوسط، كبير)', 'phonetic': '/saɪz/', 'example': 'Do you have this shirt in medium size?'},
        {'id': 'w_sh_03', 'en': 'fitting room', 'ar': 'غرفة قياس الملابس', 'phonetic': '/ˈfɪt.ɪŋ ˌruːm/', 'example': 'Can I try this on in the fitting room?'},
        {'id': 'w_sh_04', 'en': 'cashier', 'ar': 'أمين الصندوق والمحاسب', 'phonetic': '/kæʃˈɪər/', 'example': 'Pay at the front cashier desk.'},
        {'id': 'w_sh_05', 'en': 'cash', 'ar': 'النقود الورقية كاش', 'phonetic': '/kæʃ/', 'example': 'Do you accept cash or only cards?'},
        {'id': 'w_sh_06', 'en': 'credit card', 'ar': 'بطاقة الائتمان البنكية', 'phonetic': '/ˈkred.ɪt ˌkɑːd/', 'example': 'Insert your credit card into the reader.'},
        {'id': 'w_sh_07', 'en': 'discount', 'ar': 'تخفيض / خصم', 'phonetic': '/ˈdɪs.kaʊnt/', 'example': 'Students get a ten percent discount.'},
        {'id': 'w_sh_08', 'en': 'sale', 'ar': 'تنزيلات وتخفيضات موسمية', 'phonetic': '/seɪl/', 'example': 'The summer clearance sale is ongoing.'},
        {'id': 'w_sh_09', 'en': 'bag', 'ar': 'كيس أو حقيبة تسوق', 'phonetic': '/bæɡ/', 'example': 'Would you like a paper shopping bag?'},
        {'id': 'w_cx_9137', 'en': 'try on', 'ar': 'يجرب (اللباس)', 'phonetic': '/traɪ ɑːn/', 'example': 'Can I try on this jacket? The fitting room is where you try on clothes.'},
        {'id': 'w_cx_9138', 'en': 'price tag', 'ar': 'البطاقة ديال الثمن', 'phonetic': '/praɪs tæɡ/', 'example': 'The price tag says forty dirhams. The price tag was missing on this shirt.'},
        {'id': 'w_cx_9139', 'en': 'exchange', 'ar': 'تبديل', 'phonetic': '/ɪksˈtʃeɪndʒ/', 'example': 'Can I exchange this size? We can exchange the item with the receipt.'},
        {'id': 'w_cx_9140', 'en': 'shop assistant', 'ar': 'البياع', 'phonetic': '/ʃɑːp əˈsɪstənt/', 'example': 'The shop assistant helped me find my size. Ask the shop assistant for another colour.'},
      ],
      phrases: [
        {'en': 'How much does this item cost?', 'ar': 'كم ثمن هذه القطعة؟'},
        {'en': 'Could I try this sweater on in a larger size?', 'ar': 'هل يمكنني تجربة هذه الكنزة بمقاس أكبر؟'},
        {'en': 'Where is the customer checkout line?', 'ar': 'أين يقع صف المحاسبة؟'},
        {'en': 'Is this jacket on sale right now?', 'ar': 'هل هذه السترة مشمولة في التخفيضات حالياً؟'},
      ],
      dialogue: [
        {'speaker': 'Shop Assistant', 'en': 'Hello! Can I help you find anything in particular?', 'ar': 'مرحباً! هل يمكنني مساعدتك في العثور على شيء محدد؟'},
        {'speaker': 'Shopper', 'en': 'Yes please, do you have these blue jeans in size 32?', 'ar': 'نعم من فضلك، هل يتوفر هذا البنطال الجينز بمقاس 32؟'},
        {'speaker': 'Shop Assistant', 'en': 'Let me check our stockroom. Yes, here is a pair.', 'ar': 'دعني أتحقق من المخزن. نعم، ها هي قطعة بمقاسك.'},
        {'speaker': 'Shopper', 'en': 'Where are the fitting rooms located?', 'ar': 'أين تقع غرف قياس وتجربة الملابس؟'},
        {'speaker': 'Shop Assistant', 'en': 'Right past the shoe display on your left.', 'ar': 'تجاوز عرض الأحذية مباشرة على يسارك.'},
        {'speaker': 'Shopper', 'en': 'Thank you so much, I will try them on.', 'ar': 'شكراً جزيلاً لك، سأقوم بقياسها.'},
        {'speaker': 'Shopper', 'en': 'How much are these jeans, and is there a discount today?', 'ar': 'كم سعر هذا البنطال، وهل هناك تخفيض اليوم؟'},
        {'speaker': 'Shop Assistant', 'en': 'They are forty five euros, and every second item is twenty percent off.', 'ar': 'سعره خمسة وأربعون يورو، وكل قطعة ثانية عليها خصم عشرين بالمئة.'},
        {'speaker': 'Shopper', 'en': 'Do you offer a refund if they do not fit?', 'ar': 'هل تقدمون استرجاع المال إذا لم يناسب المقاس؟'},
        {'speaker': 'Shop Assistant', 'en': 'Yes, within thirty days with the receipt, as long as the label is still attached.', 'ar': 'نعم، خلال ثلاثين يوماً مع الفاتورة، بشرط أن تكون البطاقة ما زالت معلقة.'},
        {'speaker': 'Shopper', 'en': 'The size 32 is a little tight. Do you have 33 in a darker blue?', 'ar': 'مقاس 32 ضيق قليلاً. هل لديكم 33 بلون أزرق أغمق؟'},
        {'speaker': 'Shop Assistant', 'en': 'Only in the online store, but I can order it here and it arrives in two days.', 'ar': 'فقط في المتجر الإلكتروني، لكن يمكنني طلبه من هنا ويصل في يومين.'},
      ],
      exercises: [
        {
          'question': 'Where do customers try on clothes in a clothing store?',
          'options': ['Fitting room', 'Parking lot', 'Kitchen', 'Elevator'],
          'correctIndex': 0,
          'explanation': 'Fitting room هي غرفة القياس وتجربة الملابس داخل المتجر.'
        },
      ],
      usageNotesAr: [
        '"try on" = تقيس الحوايج؛ "try" وحدها ماشي كافية.',
        '"size" = المقاس، "fit" = يناسب فالمقاس، "suit" = يناسب فالستيل.',
        '"refund" = يرجعو ليك الفلوس، "exchange" = تبدل القطعة.',
      ],
      commonMistakes: [
        {'wrong': 'Can I try this jacket on me?', 'right': 'Can I try this jacket on?', 'whyAr': '"try on" ما كتحتاجش "on me".'},
        {'wrong': 'It not fit to me.', 'right': 'It does not fit me.', 'whyAr': '"fit" كتاخد المفعول بلا "to".'},
      ],
    ),

    const CurriculumLessonData(
      id: 'lsn_sh_02',
      topicKey: 'shopping',
      topicNameAr: 'التسوق والمتاجر',
      topicNameEn: 'Shopping & Stores',
      lessonNumber: 2,
      cefrLevel: 'A2',
      titleAr: 'في السوبرماركت: المواد الغذائية والعروض',
      titleEn: 'Supermarket Groceries & Aisle Navigation',
      summaryAr: 'شراء البقالة، الخضار والفواكه، الأوزان، وعربة التسوق.',
      objectiveAr: 'هدف الدرس: بعد هذا الدرس تقدر تشري الخضرة والفاكية وتسول على الوزن والعرض فالسوبرماركت.',
      vocabulary: [
        {'id': 'w_sh_11', 'en': 'aisle', 'ar': 'ممر السوبرماركت بين الرفوف', 'phonetic': '/aɪl/', 'example': 'Canned goods are in aisle seven.'},
        {'id': 'w_sh_12', 'en': 'shopping cart / trolley', 'ar': 'عربة التسوق', 'phonetic': '/ˈʃɒp.ɪŋ kɑːt/', 'example': 'Grab a shopping cart at the entrance.'},
        {'id': 'w_sh_13', 'en': 'basket', 'ar': 'سلة التسوق اليدوية', 'phonetic': '/ˈbɑː.skɪt/', 'example': 'I only need a few items, so I’ll use a basket.'},
        {'id': 'w_sh_14', 'en': 'dairy aisle', 'ar': 'قسم الألبان والأجبان', 'phonetic': '/ˈdeə.ri aɪl/', 'example': 'Milk, yogurt, and butter in the dairy aisle.'},
        {'id': 'w_sh_15', 'en': 'produce section', 'ar': 'قسم الخضار والفواكه الطازجة', 'phonetic': '/ˈprɒd.juːs ˈsek.ʃən/', 'example': 'Organic apples in the produce section.'},
        {'id': 'w_sh_16', 'en': 'bakery', 'ar': 'قسم المخبوزات والخبز الطازج', 'phonetic': '/ˈbeɪ.kər.i/', 'example': 'The bakery smells of freshly baked baguettes.'},
        {'id': 'w_sh_17', 'en': 'expiration date', 'ar': 'تاريخ انتهاء الصلاحية', 'phonetic': '/ˌek.spəˈreɪ.ʃən deɪt/', 'example': 'Always check the expiration date on dairy.'},
        {'id': 'w_sh_18', 'en': 'organic', 'ar': 'عضوي وطبيعي بدون مبيدات', 'phonetic': '/ɔːˈɡæn.ɪk/', 'example': 'Certified organic olive oil.'},
        {'id': 'w_sh_19', 'en': 'frozen foods', 'ar': 'قسم الأطعمة المجمدة', 'phonetic': '/ˈfrəʊ.zən fuːdz/', 'example': 'Frozen foods like vegetables keep their vitamins well.'},
        {'id': 'w_sh_20', 'en': 'coupon', 'ar': 'قسيمة خصم ترويجية', 'phonetic': '/ˈkuː.pɒn/', 'example': 'Scan your loyalty app coupon for savings.'},
        {'id': 'w_cx_9141', 'en': 'checkout counter', 'ar': 'الكاسة', 'phonetic': '/ˈtʃekaʊt ˈkaʊntər/', 'example': 'The checkout counter is near the door. There was a queue at the checkout counter.'},
        {'id': 'w_cx_9142', 'en': 'loyalty card', 'ar': 'بطاقة الولاء', 'phonetic': '/ˈlɔɪəlti kɑːrd/', 'example': 'Do you have a loyalty card? The loyalty card gives you points.'},
        {'id': 'w_cx_9143', 'en': 'canned food', 'ar': 'الماكلة المعلبة', 'phonetic': '/kænd fuːd/', 'example': 'Canned food is on the third shelf. We bought canned food for the trip.'},
        {'id': 'w_cx_9144', 'en': 'shopping list', 'ar': 'لائحة الشراء', 'phonetic': '/ˈʃɑːpɪŋ lɪst/', 'example': 'I forgot my shopping list at home. Write a shopping list before you go.'},
      ],
      phrases: [
        {'en': 'Excuse me, which aisle can I find olive oil in?', 'ar': 'عفواً، في أي ممر يمكنني أن أجد زيت الزيتون؟'},
        {'en': 'Could you please weigh these bananas for me?', 'ar': 'هل يمكنك وزن هذه الموز من فضلي؟'},
        {'en': 'Do you have any dairy-free yogurt in stock?', 'ar': 'هل يتوفر لديكم زبادي خالٍ من الألبان في المخزن؟'},
        {'en': 'Is there a self-checkout station available?', 'ar': 'هل يتوفر جهاز محاسبة ذاتية للدفع؟'},
      ],
      dialogue: [
        {'speaker': 'Customer', 'en': 'Pardon me, where can I locate the gluten-free oats?', 'ar': 'عفواً، أين يمكنني العثور على الشوفان الخالي من الجلوتين؟'},
        {'speaker': 'Staff', 'en': 'They are in aisle 3, on the middle shelf next to cereal.', 'ar': 'موجود في الممر رقم 3، على الرف الأوسط بجانب حبوب الإفطار.'},
        {'speaker': 'Customer', 'en': 'Great. And is the bakery bread baked fresh every morning?', 'ar': 'رائع. وهل خبز المخبز طازج ومخبوز صباح اليوم؟'},
        {'speaker': 'Staff', 'en': 'Yes, warm sourdough batches arrive at seven and eleven AM.', 'ar': 'نعم، تصل دفعات الخبز الساخن في السابعة والحادية عشرة صباحاً.'},
        {'speaker': 'Customer', 'en': 'Wonderful, I will grab a warm loaf now.', 'ar': 'ممتاز، سآخذ رغيفاً ساخناً الآن.'},
        {'speaker': 'Staff', 'en': 'Enjoy your shopping!', 'ar': 'تسوقاً ممتعاً لك!'},
        {'speaker': 'Customer', 'en': 'Do you have a loyalty card that gives discounts?', 'ar': 'واش عندكم بطاقة ولاء كتعطي تخفيضات؟'},
        {'speaker': 'Staff', 'en': 'Yes, it is free. You collect one point per euro and get five euros back at two hundred points.', 'ar': 'إيه، وهي مجانية. كتجمع نقطة على كل يورو وكتاخد خمسة يورو ملي توصل لميتين نقطة.'},
        {'speaker': 'Customer', 'en': 'Where can I sign up?', 'ar': 'فين نقدر نسجل؟'},
        {'speaker': 'Staff', 'en': 'At the counter by the entrance, or in the app in two minutes.', 'ar': 'فالكاونتر اللي حد الباب، ولا فالتطبيق فجوج دقايق.'},
        {'speaker': 'Customer', 'en': 'And do you take bottles back for the deposit?', 'ar': 'وواش كتقبلو القنينات ترجع للضمان؟'},
        {'speaker': 'Staff', 'en': 'The machine near the exit returns ten cents per bottle on your receipt.', 'ar': 'الماكينة اللي حد الخروج كترجع عشرة سنتيم لكل قنينة فالفاكتورة.'},
      ],
      exercises: [
        {
          'question': 'What indicates the last day a food product is guaranteed safe to consume?',
          'options': ['Expiration date', 'Color code', 'Serial number', 'Font size'],
          'correctIndex': 0,
          'explanation': 'Expiration date هو تاريخ انتهاء الصلاحية المحدد لجودة وسلامة الطعام.'
        },
      ],
      usageNotesAr: [
        '"loyalty card" = بطاقة الولاء، "points" = النقط، "deposit" = ضمانة القنينة.',
        '"aisle" فالمتجر = الممر، و"middle shelf" = الرف الأوسط.',
        '"fresh" = طازج، "frozen" = مجمد.',
      ],
      commonMistakes: [
        {'wrong': 'In which aisle is the bread?', 'right': 'Which aisle is the bread in?', 'whyAr': 'ترتيب السؤال أهم من الحرف.'},
        {'wrong': 'I want a bread.', 'right': 'I want some bread.', 'whyAr': '"bread" غير معدود.'},
      ],
    ),

    const CurriculumLessonData(
      id: 'lsn_sh_03',
      topicKey: 'shopping',
      topicNameAr: 'التسوق والمتاجر',
      topicNameEn: 'Shopping & Stores',
      lessonNumber: 3,
      cefrLevel: 'B1',
      titleAr: 'سياسات الاسترجاع والضمان والتسوق الإلكتروني',
      titleEn: 'Returns, Warranties, Defective Items & E-Commerce',
      summaryAr: 'استبدال المنتجات التالفة، سياسة استرداد الأموال، الضمان التجاري، ومتابعة شحنات الأونلاين.',
      objectiveAr: 'هدف الدرس: بعد هذا الدرس تقدر ترجع منتج تالف، تسول على الضمان، وتتبع شحنة أونلاين.',
      vocabulary: [
        {'id': 'w_sh_21', 'en': 'return policy', 'ar': 'سياسة استرجاع البضائع', 'phonetic': '/rɪˈtɜːn ˌpɒl.ə.si/', 'example': 'Our 30-day return policy guarantees satisfaction.'},
        {'id': 'w_sh_23', 'en': 'warranty', 'ar': 'شهادة الضمان للسلعة', 'phonetic': '/ˈwɒr.ən.ti/', 'example': 'The laptop comes with a two-year manufacturer warranty.'},
        {'id': 'w_sh_24', 'en': 'defective / faulty', 'ar': 'معيب أو يحتوي خللاً مصنعياً', 'phonetic': '/dɪˈfek.tɪv/', 'example': 'The headphones were defective out of the box.'},
        {'id': 'w_sh_25', 'en': 'store credit', 'ar': 'رصيد مشتريات داخل المتجر', 'phonetic': '/ˈstɔː ˌkred.ɪt/', 'example': 'If you lose the receipt, we issue store credit.'},
        {'id': 'w_sh_26', 'en': 'tracking number', 'ar': 'رقم تتبع الشحنة البريدية', 'phonetic': '/ˈtræk.ɪŋ ˌnʌm.bər/', 'example': 'Track your parcel online using this tracking number.'},
        {'id': 'w_sh_27', 'en': 'delivery / shipping', 'ar': 'الشحن والتوصيل للمنازل', 'phonetic': '/dɪˈlɪv.ər.i/', 'example': 'Express delivery arrives within 24 hours.'},
        {'id': 'w_sh_28', 'en': 'customer service', 'ar': 'خدمة العملاء والدعم', 'phonetic': '/ˈkʌs.tə.mə ˌsɜː.vɪs/', 'example': 'Contact customer service for delivery status.'},
        {'id': 'w_sh_29', 'en': 'in stock', 'ar': 'متوفر في المخزن للبيع', 'phonetic': '/ɪn stɒk/', 'example': 'This flagship model is back in stock.'},
        {'id': 'w_sh_30', 'en': 'out of stock', 'ar': 'نفدت الكمية من المخزن', 'phonetic': '/ˌaʊt əv ˈstɒk/', 'example': 'The item is currently out of stock.'},
        {'id': 'w_cx_9145', 'en': 'guarantee', 'ar': 'الضمان', 'phonetic': '/ˌɡærənˈtiː/', 'example': 'The phone has a one-year guarantee. The guarantee covers factory defects only.'},
        {'id': 'w_cx_9146', 'en': 'proof of purchase', 'ar': 'إثبات الشراء', 'phonetic': '/pruːf əv ˈpɜːrtʃəs/', 'example': 'You need proof of purchase for a refund. Keep the receipt as proof of purchase.'},
        {'id': 'w_cx_9147', 'en': 'courier', 'ar': 'شركة التوصيل', 'phonetic': '/ˈkʊriər/', 'example': 'The courier will call before delivery. The courier left the parcel at reception.'},
        {'id': 'w_cx_9148', 'en': 'online order', 'ar': 'طلبية أونلاين', 'phonetic': '/ˈɑːnlaɪn ˈɔːrdər/', 'example': 'My online order arrived in two days. You can track the online order on the website.'},
      ],
      phrases: [
        {'en': 'I would like to return this defective item, please.', 'ar': 'أود إرجاع هذه القطعة المعيبة من فضلك.'},
        {'en': 'Do you offer a cash refund or only store credit?', 'ar': 'هل تقدمون استرداداً نقدياً أم رصيد متجر فقط؟'},
        {'en': 'Here is the original purchase receipt and box.', 'ar': 'ها هو إيصال الشراء الأصلي والعلبة.'},
        {'en': 'How long does standard delivery usually take?', 'ar': 'كم يستغرق التوصيل العادي في العادة؟'},
      ],
      dialogue: [
        {'speaker': 'Customer', 'en': 'Hello, I bought this wireless mouse yesterday but the scroll wheel is stuck.', 'ar': 'مرحباً، اشتريت هذه الفأرة اللاسلكية أمس ولكن عجلة التمرير عالقة.'},
        {'speaker': 'Service Agent', 'en': 'I am sorry to hear that. Do you have the receipt with you?', 'ar': 'يؤسفني سماع ذلك. هل إيصال الشراء بحوزتك؟'},
        {'speaker': 'Customer', 'en': 'Yes, right here, and the mouse is in its original packaging.', 'ar': 'نعم، تفضل هنا، والفأرة موجودة في غلافها الأصلي.'},
        {'speaker': 'Service Agent', 'en': 'Would you prefer a brand new replacement or a full refund?', 'ar': 'هل تفضل استبدالها بقطعة جديدة تماماً أم استرداد المبلغ كاملاً؟'},
        {'speaker': 'Customer', 'en': 'A replacement unit would be great if you have one in stock.', 'ar': 'استبدالها بقطعة جديدة سيكون رائعاً إذا توفرت في المخزن.'},
        {'speaker': 'Service Agent', 'en': 'We have plenty. Here is your new tested unit. Enjoy!', 'ar': 'لدينا الكثير منها. تفضل قطعتك الجديدة التي تم فحصها. استمتع بها!'},
        {'speaker': 'Customer', 'en': 'How long does the replacement take to activate?', 'ar': 'شحال كتاخد القطعة الجديدة باش تخدم؟'},
        {'speaker': 'Service Agent', 'en': 'It is ready now, and the warranty restarts today for another two years.', 'ar': 'واجدة دابا، والضمانة كتبدا اليوم من جديد لعام آخرين.'},
        {'speaker': 'Customer', 'en': 'Do I need the old receipt for a future claim?', 'ar': 'واش خاصني الفاكتورة القديمة لأي مطالبة مستقبلة؟'},
        {'speaker': 'Service Agent', 'en': 'Keep this new receipt, it replaces the old one.', 'ar': 'خلي هاد الفاكتورة الجديدة، هي كتعوض القديمة.'},
        {'speaker': 'Customer', 'en': 'Is the same model still in production?', 'ar': 'واش نفس الموديل مازال كيتصنع؟'},
        {'speaker': 'Service Agent', 'en': 'Yes, and if it is discontinued we offer the next model at the same price.', 'ar': 'إيه، وإلا توقف كنا نعرضو الموديل اللي بعدو بنفس الثمن.'},
      ],
      exercises: [
        {
          'question': 'What document guarantees to repair or replace a faulty product within a set period?',
          'options': ['Warranty', 'Bookmark', 'Postage stamp', 'Poster'],
          'correctIndex': 0,
          'explanation': 'Warranty هي شهادة الضمان المصنعي لإصلاح أو استبدال المنتج المعيب.'
        },
      ],
      usageNotesAr: [
        '"replacement" = قطعة بديلة، "refund" = استرجاع الفلوس.',
        '"warranty" = الضمان، "receipt" = الفاكتورة.',
        '"discontinued" = توقف تصنيعو.',
      ],
      commonMistakes: [
        {'wrong': 'I want to change this mouse with a new one.', 'right': 'I want to exchange this mouse for a new one.', 'whyAr': 'الفعل الصحيح "exchange ... for".'},
        {'wrong': 'It is under guarantee for two years.', 'right': 'It is under warranty for two years.', 'whyAr': 'فالمنتجات كنقولو "warranty".'},
      ],
    ),

    // ==========================================
    // 9. HEALTH & FITNESS (3 الدروس)
    // ==========================================
    const CurriculumLessonData(
      id: 'lsn_hl_01',
      topicKey: 'health',
      topicNameAr: 'الصحة والعيادة',
      topicNameEn: 'Health & Fitness',
      lessonNumber: 1,
      cefrLevel: 'A1',
      titleAr: 'في العيادة: الأعراض الشائعة والوصفات الطبية',
      titleEn: 'At the Clinic: Common Symptoms & Prescriptions',
      summaryAr: 'شرح أجزاء الجسم، التعبير عن الألم، الصداع، الحرارة، وزيارة الطبيب.',
      objectiveAr: 'هدف الدرس: بعد هذا الدرس تقدر تصف العرَض للطبيب، تقول فين كتحس بالألم، وتسول على الدوا.',
      vocabulary: [
        {'id': 'w_hl_01', 'en': 'headache', 'ar': 'صداع في الرأس', 'phonetic': '/ˈhed.eɪk/', 'example': 'I took paracetamol for my severe headache.'},
        {'id': 'w_hl_02', 'en': 'fever / temperature', 'ar': 'حمى وارتفاع درجة الحرارة', 'phonetic': '/ˈfiː.vər/', 'example': 'Use a thermometer to check for fever.'},
        {'id': 'w_hl_03', 'en': 'cough', 'ar': 'سعال / كحة', 'phonetic': '/kɒf/', 'example': 'He has a persistent dry cough.'},
        {'id': 'w_hl_04', 'en': 'doctor / physician', 'ar': 'الطبيب المعالج', 'phonetic': '/ˈdɒk.tər/', 'example': 'The doctor listened to my heartbeat.'},
        {'id': 'w_hl_05', 'en': 'prescription', 'ar': 'وصفة طبية معتمدة', 'phonetic': '/prɪˈskrɪp.ʃən/', 'example': 'The doctor wrote a prescription for antibiotics.'},
        {'id': 'w_hl_06', 'en': 'pharmacy / chemist', 'ar': 'الصيدلية', 'phonetic': '/ˈfɑː.mə.si/', 'example': 'Pick up your medication at the pharmacy.'},
        {'id': 'w_hl_07', 'en': 'pain / ache', 'ar': 'ألم أو وجع جسدي', 'phonetic': '/peɪn/', 'example': 'Where exactly do you feel the pain?'},
        {'id': 'w_hl_08', 'en': 'stomach ache', 'ar': 'ألم ومغص في البطن', 'phonetic': '/ˈstʌm.ək eɪk/', 'example': 'Drinking warm herbal tea soothes stomach aches.'},
        {'id': 'w_hl_09', 'en': 'sore throat', 'ar': 'التهاب واحتقان الحلق', 'phonetic': '/ˌsɔː ˈθrəʊt/', 'example': 'Honey and lemon relieve a sore throat.'},
        {'id': 'w_hl_10', 'en': 'pill / tablet', 'ar': 'قرص دواء أو حبة', 'phonetic': '/pɪl/', 'example': 'Take one tablet twice a day after meals.'},
        {'id': 'w_cx_9201', 'en': 'symptom', 'ar': 'عرض (مرضي)', 'phonetic': '/ˈsɪmptəm/', 'example': 'A cough is a common symptom. Tell the doctor every symptom you have.'},
        {'id': 'w_cx_9202', 'en': 'clinic', 'ar': 'العيادة', 'phonetic': '/ˈklɪnɪk/', 'example': 'The clinic opens at eight. I have an appointment at the clinic today.'},
        {'id': 'w_cx_9203', 'en': 'appointment', 'ar': 'موعد', 'phonetic': '/əˈpɔɪntmənt/', 'example': 'I booked an appointment with the doctor. The appointment is on Tuesday morning.'},
        {'id': 'w_cx_9204', 'en': 'treatment', 'ar': 'العلاج', 'phonetic': '/ˈtriːtmənt/', 'example': 'The treatment lasts five days. Ask the doctor about the treatment.'},
      ],
      phrases: [
        {'en': 'I feel dizzy and have a high temperature.', 'ar': 'أشعر بدوار ولدي ارتفاع في درجة الحرارة.'},
        {'en': 'How many times per day should I take this medication?', 'ar': 'كم مرة في اليوم يجب أن أتناول هذا الدواء؟'},
        {'en': 'Are there any potential side effects?', 'ar': 'هل هناك أي آثار جانبية محتملة؟'},
        {'en': 'Where is the nearest 24-hour emergency pharmacy?', 'ar': 'أين تقع أقرب صيدلية طوارئ تعمل 24 ساعة؟'},
      ],
      dialogue: [
        {'speaker': 'Doctor', 'en': 'Hello Layla, what brings you to the clinic today?', 'ar': 'أهلاً ليلى، ما الذي أتى بك إلى العيادة اليوم؟'},
        {'speaker': 'Patient', 'en': 'I’ve had a painful sore throat and fever since yesterday.', 'ar': 'أعاني من احتقان مؤلم في الحلق وحمى منذ الأمس.'},
        {'speaker': 'Doctor', 'en': 'Let me inspect your throat. Open wide and say "Ah".', 'ar': 'دعيني أفحص حلقك. افتحي فمك جيداً وقولي "آه".'},
        {'speaker': 'Patient', 'en': 'Ah... It hurts when I swallow.', 'ar': 'آه... يؤلمني كثيراً عند البلع.'},
        {'speaker': 'Doctor', 'en': 'Your tonsils are inflamed. I will prescribe throat lozenges and rest.', 'ar': 'لوزتاك ملتهبتان. سأصف لك أقراص استحلاب للحلق مع الراحة.'},
        {'speaker': 'Patient', 'en': 'Thank you doctor. Do I need to take antibiotics?', 'ar': 'شكراً دكتورة. هل أحتاج لتناول مضاد حيوي؟'},
        {'speaker': 'Doctor', 'en': 'How high was your temperature last night?', 'ar': 'كم كانت حرارتك ليلة أمس؟'},
        {'speaker': 'Patient', 'en': 'Thirty eight point five degrees, and I could not sleep.', 'ar': 'ثمانية وثلاثون وخمسة من عشرة درجة، ولم أستطع النوم.'},
        {'speaker': 'Doctor', 'en': 'Take one lozenge every four hours, and drink warm water with honey.', 'ar': 'خذي قرص استحلاب كل أربع ساعات، واشربي ماءً دافئاً مع العسل.'},
        {'speaker': 'Patient', 'en': 'Should I stay home from work tomorrow?', 'ar': 'هل يجب أن أبقى في المنزل من العمل غداً؟'},
        {'speaker': 'Doctor', 'en': 'Stay home for two days and rest your voice. Come back if the fever passes thirty nine degrees.', 'ar': 'ابقي في المنزل يومين وأرحي صوتك. عودي إذا تجاوزت الحرارة تسعاً وثلاثين درجة.'},
        {'speaker': 'Patient', 'en': 'Understood. Is the medicine covered by insurance?', 'ar': 'مفهوم. هل الدواء مشمول بالتأمين؟'},
      ],
      exercises: [
        {
          'question': 'What official written order from a doctor allows you to get medicine at a pharmacy?',
          'options': ['Prescription', 'Receipt', 'Menu', 'Diploma'],
          'correctIndex': 0,
          'explanation': 'Prescription هي الوصفة الطبية الرسمية من الطبيب لشراء الدواء.'
        },
      ],
      usageNotesAr: [
        '"symptom" = العرض، "prescription" = الوصفة، "pharmacy" = الفرماسيان.',
        '"take medicine" = تاخد الدوا، ماشي "eat medicine".',
        '"every four hours" = كل أربع سوايع.',
      ],
      commonMistakes: [
        {'wrong': 'I have fever since two days.', 'right': 'I have had a fever for two days.', 'whyAr': 'مع المدة كنستعملو "for" والزمن التام.'},
        {'wrong': 'The doctor gave me a recipe.', 'right': 'The doctor gave me a prescription.', 'whyAr': '"recipe" هي وصفة الماكلة.'},
      ],
    ),

    const CurriculumLessonData(
      id: 'lsn_hl_02',
      topicKey: 'health',
      topicNameAr: 'الصحة والعيادة',
      topicNameEn: 'Health & Fitness',
      lessonNumber: 2,
      cefrLevel: 'A2',
      titleAr: 'في الجيم: التمارين البدنية واللياقة والعضلات',
      titleEn: 'At the Gym: Workouts, Cardio & Strength Training',
      summaryAr: 'مصطلحات اللياقة البدنية: تمارين القوة، الكارديو، الأوزان، والإحماء.',
      objectiveAr: 'هدف الدرس: بعد هذا الدرس تقدر تشرح تمرينك وتسول على الأوزان والإحماء فالجم.',
      vocabulary: [
        {'id': 'w_hl_11', 'en': 'workout', 'ar': 'حصة تدريب وتمرين بدني', 'phonetic': '/ˈwɜːk.aʊt/', 'example': 'Complete a thirty-minute daily workout.'},
        {'id': 'w_hl_12', 'en': 'treadmill', 'ar': 'جهاز المشي والركض الكهربائي', 'phonetic': '/ˈtred.mɪl/', 'example': 'Run for twenty minutes on the treadmill.'},
        {'id': 'w_hl_13', 'en': 'dumbbell', 'ar': 'الأثقال اليدوية المدمجة', 'phonetic': '/ˈdʌm.bel/', 'example': 'Lift moderate weight dumbbells for shoulder press.'},
        {'id': 'w_hl_14', 'en': 'cardio', 'ar': 'تمارين تنشيط القلب وحرق الدهون', 'phonetic': '/ˈkɑː.di.əʊ/', 'example': 'Cycling and skipping are intense cardio exercises.'},
        {'id': 'w_hl_15', 'en': 'warm-up', 'ar': 'الإحماء قبل ممارسة الرياضة', 'phonetic': '/ˈwɔːm.ʌp/', 'example': 'Never skip your dynamic warm-up routine.'},
        {'id': 'w_hl_16', 'en': 'stretching', 'ar': 'تمارين الإطالة والمرونة', 'phonetic': '/ˈstretʃ.ɪŋ/', 'example': 'Post-workout stretching prevents muscle tightness.'},
        {'id': 'w_hl_17', 'en': 'muscle', 'ar': 'العضلة الجسدية', 'phonetic': '/ˈmʌs.əl/', 'example': 'Protein supports muscle tissue recovery.'},
        {'id': 'w_hl_18', 'en': 'repetition / rep', 'ar': 'تكرار الحركة الرياضية', 'phonetic': '/ˌrep.əˈtɪʃ.ən/', 'example': 'Perform three sets of twelve repetitions.'},
        {'id': 'w_hl_19', 'en': 'set', 'ar': 'مجموعة تكرارات رياضية', 'phonetic': '/set/', 'example': 'Rest for sixty seconds between sets.'},
        {'id': 'w_hl_20', 'en': 'hydration', 'ar': 'شرب الماء والترطيب البدني', 'phonetic': '/haɪˈdreɪ.ʃən/', 'example': 'Maintain proper hydration throughout intense training.'},
        {'id': 'w_cx_9205', 'en': 'fitness', 'ar': 'اللياقة', 'phonetic': '/ˈfɪtnəs/', 'example': 'My fitness improved after three months. Fitness needs regular practice.'},
        {'id': 'w_cx_9206', 'en': 'personal trainer', 'ar': 'مدرب شخصي', 'phonetic': '/ˈpɜːrsənəl ˈtreɪnər/', 'example': 'A personal trainer corrected my form. The personal trainer made a plan for me.'},
        {'id': 'w_cx_9207', 'en': 'weights', 'ar': 'الأثقال', 'phonetic': '/weɪts/', 'example': 'I lift weights twice a week. Start with light weights.'},
        {'id': 'w_cx_9208', 'en': 'cool-down', 'ar': 'التهدئة بعد التمرين', 'phonetic': '/kuːl daʊn/', 'example': 'Do a cool-down after every run. The cool-down includes slow stretching.'},
      ],
      phrases: [
        {'en': 'Could you please check my exercise form?', 'ar': 'هل يمكنك مراجعة وضعية توازني في التمرين؟'},
        {'en': 'How many sets and reps should I do for squats?', 'ar': 'كم عدد المجموعات والتكرارات لتمرين القرفصاء؟'},
        {'en': 'Are you using this bench right now?', 'ar': 'هل تستخدم مقعد التدريب هذا حالياً؟'},
        {'en': 'Remember to breathe out during the exertion phase.', 'ar': 'تذكر الزفير أثناء مرحلة دفع الوزن.'},
      ],
      dialogue: [
        {'speaker': 'Trainer', 'en': 'Welcome to the gym, Youssef! What are your fitness goals?', 'ar': 'أهلاً بك في النادي الرياضي يا يوسف! ما هي أهداف لياقتك؟'},
        {'speaker': 'Member', 'en': 'I want to build stamina and improve core posture.', 'ar': 'أريد بناء قوة التحمل وتحسين استقامة القوام.'},
        {'speaker': 'Trainer', 'en': 'Great. We will start with a five-minute treadmill warm-up.', 'ar': 'رائع. سنبدأ بخمس دقائق إحماء على جهاز المشي.'},
        {'speaker': 'Member', 'en': 'Should I do cardio before or after resistance training?', 'ar': 'هل أمارس الكارديو قبل أم بعد تدريبات المقاومة؟'},
        {'speaker': 'Trainer', 'en': 'A light warm-up before, and your main cardio at the end.', 'ar': 'إحماء خفيف قبل، والكارديو الرئيسي في نهاية الحصة.'},
        {'speaker': 'Member', 'en': 'Makes total sense. Let’s get started!', 'ar': 'هذا منطقي تماماً. لنبدأ!'},
        {'speaker': 'Member', 'en': 'How many sessions a week do you recommend?', 'ar': 'شحال من حصة فالأسبوع كتنصح؟'},
        {'speaker': 'Trainer', 'en': 'Three sessions a week with one rest day between them.', 'ar': 'ثلاث حصص فالأسبوع مع نهار راحة بيناتهم.'},
        {'speaker': 'Member', 'en': 'Should I stretch after every session?', 'ar': 'واش ندير التمدد بعد كل حصة؟'},
        {'speaker': 'Trainer', 'en': 'Yes, five minutes of stretching, and hold each position for thirty seconds.', 'ar': 'إيه، خمس دقايق تمدد، وثبت فكل وضعية ثلاثين ثانية.'},
        {'speaker': 'Member', 'en': 'Is there a monthly membership or do I pay per visit?', 'ar': 'واش كاين اشتراك شهري ولا كنخلص فكل زيارة؟'},
        {'speaker': 'Trainer', 'en': 'A monthly membership is thirty five euros, and the first session is free.', 'ar': 'الاشتراك الشهري خمسة وثلاثين يورو، والحصة الأولى مجانية.'},
      ],
      exercises: [
        {
          'question': 'What exercise routine prepares muscles before lifting heavy weights?',
          'options': ['Warm-up', 'Sleeping', 'Eating ice cream', 'Checking email'],
          'correctIndex': 0,
          'explanation': 'Warm-up هو الإحماء الضروري لتهيئة العضلات وتجنب الإصابات.'
        },
      ],
      usageNotesAr: [
        '"warm-up" = إحماء، "cool down" = تهدئة بعد التمرين.',
        '"reps" = التكرارات، "sets" = المجموعات.',
        '"membership" = اشتراك، "day pass" = تذكرة نهار.',
      ],
      commonMistakes: [
        {'wrong': 'I do gym every day.', 'right': 'I go to the gym every day.', 'whyAr': 'كنقولو "go to the gym".'},
        {'wrong': 'I am training since two years.', 'right': 'I have been training for two years.', 'whyAr': 'المدة مع الزمن التام و"for".'},
      ],
    ),

    const CurriculumLessonData(
      id: 'lsn_hl_03',
      topicKey: 'health',
      topicNameAr: 'الصحة والعيادة',
      topicNameEn: 'Health & Fitness',
      lessonNumber: 3,
      cefrLevel: 'B1',
      titleAr: 'التغذية الصحية، النوم والرفاه النفسي',
      titleEn: 'Nutrition, Sleep Hygiene & Mental Well-being',
      summaryAr: 'السعرات الحرارية، الأطعمة المتوازنة، عادات النوم العميق، وإدارة التوتر وضغوط الحياة.',
      objectiveAr: 'هدف الدرس: بعد هذا الدرس تقدر تحكي على الماكلة المتوازنة والنوم والتوتر وتشرح عاداتك.',
      vocabulary: [
        {'id': 'w_hl_21', 'en': 'nutrition', 'ar': 'التغذية الصحية السليمة', 'phonetic': '/njuːˈtrɪʃ.ən/', 'example': 'Good nutrition fuels body and mind.'},
        {'id': 'w_hl_22', 'en': 'calories', 'ar': 'السعرات الحرارية', 'phonetic': '/ˈkæl.ər.iz/', 'example': 'Maintain a balanced daily calorie intake.'},
        {'id': 'w_hl_23', 'en': 'balanced diet', 'ar': 'نظام غذائي متوازن', 'phonetic': '/ˌbæl.ənst ˈdaɪ.ət/', 'example': 'A balanced diet includes greens, fiber, and lean protein.'},
        {'id': 'w_hl_24', 'en': 'sleep hygiene', 'ar': 'عادات النوم الصحي المنتظم', 'phonetic': '/ˈsliːp ˌhaɪ.dʒiːn/', 'example': 'Avoid screens before bed for optimal sleep hygiene.'},
        {'id': 'w_hl_25', 'en': 'stress management', 'ar': 'إدارة والتحكم في التوتر النفسي', 'phonetic': '/ˈstres ˌmæn.ɪdʒ.mənt/', 'example': 'Meditation and deep breathing aid stress management.'},
        {'id': 'w_hl_26', 'en': 'immune system', 'ar': 'جهاز المناعة الطبيعي', 'phonetic': '/ɪˈmjuːn ˌsɪs.təm/', 'example': 'Vitamin C strengthens the immune system.'},
        {'id': 'w_hl_27', 'en': 'blood pressure', 'ar': 'ضغط الدم', 'phonetic': '/ˈblʌd ˌpreʃ.ər/', 'example': 'Regular exercise maintains healthy blood pressure.'},
        {'id': 'w_hl_28', 'en': 'well-being', 'ar': 'الرفاه والصحة النفسية والجسدية', 'phonetic': '/ˌwelˈbiː.ɪŋ/', 'example': 'Physical activity promotes overall emotional well-being.'},
        {'id': 'w_hl_29', 'en': 'mindfulness', 'ar': 'اليقظة الذهنية والتأمل', 'phonetic': '/ˈmaɪnd.fəl.nəs/', 'example': 'Mindfulness practice calms an overactive thoughts cycle.'},
        {'id': 'w_hl_30', 'en': 'recovery', 'ar': 'الاستشفاء والتعافي العضلي', 'phonetic': '/rɪˈkʌv.ər.i/', 'example': 'Deep sleep is the primary driver of physical recovery.'},
        {'id': 'w_cx_9209', 'en': 'vitamins', 'ar': 'الفيتامينات', 'phonetic': '/ˈvɪtəmɪnz/', 'example': 'Fruit gives you vitamins. The doctor advised vitamins in winter.'},
        {'id': 'w_cx_9210', 'en': 'protein', 'ar': 'البروتين', 'phonetic': '/ˈproʊtiːn/', 'example': 'Eggs are a good source of protein. I add protein to my breakfast.'},
        {'id': 'w_cx_9211', 'en': 'whole grains', 'ar': 'الحبوب الكاملة', 'phonetic': '/hoʊl ɡreɪnz/', 'example': 'Whole grains keep you full longer. Choose whole grains instead of white bread.'},
        {'id': 'w_cx_9212', 'en': 'sugar', 'ar': 'السكر', 'phonetic': '/ˈʃʊɡər/', 'example': 'Too much sugar is bad for you. I take my tea without sugar.'},
      ],
      phrases: [
        {'en': 'How many hours of sleep do you average per night?', 'ar': 'كم ساعة نوم تحقق في المتوسط كل ليلة؟'},
        {'en': 'Cutting down processed sugar noticeably boosts energy.', 'ar': 'تقليل السكر المصنع يعزز مستويات الطاقة بشكل ملحوظ.'},
        {'en': 'Taking short walking breaks clears mental fog.', 'ar': 'المشي لفترات قصيرة ينقي الذهن من التشتت.'},
        {'en': 'Consistency in small habits creates lasting health.', 'ar': 'الاستمرار على العادات الصغيرة يصنع صحة دائمة.'},
      ],
      dialogue: [
        {'speaker': 'Dietitian', 'en': 'Good morning Omar. How has your energy been feeling lately?', 'ar': 'صباح الخير عمر. كيف تشعر بمستويات طاقتك مؤخراً؟'},
        {'speaker': 'Client', 'en': 'I often experience an afternoon slump around two PM.', 'ar': 'أشعر بخمول وهبوط حاد في الطاقة بحدود الثانية ظهراً.'},
        {'speaker': 'Dietitian', 'en': 'That often relates to heavy refined carb lunches. What do you eat?', 'ar': 'غالباً ما يرتبط ذلك بالنشويات المكررة في الغداء. ماذا تأكل؟'},
        {'speaker': 'Client', 'en': 'Usually white rice and soda from the cafeteria.', 'ar': 'عادة أتناول أرزاً أبيض ومشروباً غازياً من الكافتيريا.'},
        {'speaker': 'Dietitian', 'en': 'Try swapping that for grilled poultry, quinoa, and infused water.', 'ar': 'جرب استبدال ذلك بدجاج مشوي وكينوا وماء بنكهة الليمون.'},
        {'speaker': 'Client', 'en': 'I will prepare that meal box tonight. Thank you for the advice!', 'ar': 'سأجهز وجبة الغداء الصحية الليلة. شكراً على النصيحة!'},
        {'speaker': 'Client', 'en': 'How much water should I drink in a day?', 'ar': 'شحال من ما خاصني نشرب فالنهار؟'},
        {'speaker': 'Dietitian', 'en': 'About two litres, more on the days you exercise or when it is hot.', 'ar': 'حوالي جوج ليترات، كثر فالنهار اللي كتمارس فيه الرياضة ولا ملي كيكون السخان.'},
        {'speaker': 'Client', 'en': 'Is coffee counted?', 'ar': 'واش القهوة كتحسب؟'},
        {'speaker': 'Dietitian', 'en': 'One or two cups are fine, but they do not replace water.', 'ar': 'كاس ولا جوج مزيانين، ولكن ما كيعوضوش الماء.'},
        {'speaker': 'Client', 'en': 'When should I eat dinner if I sleep at eleven?', 'ar': 'فوقاش خاصني نتعشى إلا كنعس فالحادية عشرة؟'},
        {'speaker': 'Dietitian', 'en': 'Finish eating by eight, so your body has three hours before sleep.', 'ar': 'سالي الماكلة حتى الثمانية، باش يبقى للجسم ثلاث ساعات قبل النعاس.'},
      ],
      exercises: [
        {
          'question': 'What bodily system protects you from infections and disease?',
          'options': ['Immune system', 'Skeletal frame', 'Digestive tract only', 'Hair follicles'],
          'correctIndex': 0,
          'explanation': 'Immune system هو جهاز المناعة المسؤول عن حماية الجسم من الأمراض.'
        },
      ],
      usageNotesAr: [
        '"refined carbs" = نشويات مكررة، "whole grains" = حبوب كاملة.',
        '"slump" = هبوط الطاقة، "hydrated" = مروّي.',
      ],
      commonMistakes: [
        {'wrong': 'I drink two litres of water by day.', 'right': 'I drink two litres of water a day.', 'whyAr': 'المعدل بـ"a day".'},
        {'wrong': 'I am feeling tired always after lunch.', 'right': 'I always feel tired after lunch.', 'whyAr': 'ترتيب الظرف قبل الفعل.'},
      ],
    ),

    // ==========================================
    // 10. DAILY LIFE & ROUTINES (3 الدروس)
    // ==========================================
    const CurriculumLessonData(
      id: 'lsn_dl_01',
      topicKey: 'daily_life',
      topicNameAr: 'الحياة اليومية',
      topicNameEn: 'Daily Life & Routines',
      lessonNumber: 1,
      cefrLevel: 'A1',
      titleAr: 'الروتين الصباحي والمنزل والأعمال اليومية',
      titleEn: 'Morning Routine, Home & Daily Habits',
      summaryAr: 'الاستيقاظ، إعداد الإفطار، تنظيف المنزل، والأعمال اليومية المتكررة.',
      objectiveAr: 'هدف الدرس: بعد هذا الدرس تقدر تحكي الروتين الصباحي ديالك والأعمال اليومية فالدار بجمل بسيطة.',
      vocabulary: [
        {'id': 'w_dl_01', 'en': 'wake up', 'ar': 'يستيقظ من النوم', 'phonetic': '/weɪk ʌp/', 'example': 'I wake up at six thirty every morning.'},
        {'id': 'w_dl_02', 'en': 'alarm clock', 'ar': 'منبه الاستيقاظ', 'phonetic': '/əˈlɑːm ˌklɒk/', 'example': 'My alarm clock rings at six every morning.'},
        {'id': 'w_dl_03', 'en': 'shower', 'ar': 'الاستحمام بالدش', 'phonetic': '/ʃaʊər/', 'example': 'A warm shower helps me start the day.'},
        {'id': 'w_dl_04', 'en': 'brush your teeth', 'ar': 'تنظيف الأسنان بالفرشاة', 'phonetic': '/brʌʃ tiːθ/', 'example': 'Brush your teeth twice a day.'},
        {'id': 'w_dl_05', 'en': 'breakfast', 'ar': 'وجبة الإفطار', 'phonetic': '/ˈbrek.fəst/', 'example': 'Oatmeal and coffee for breakfast.'},
        {'id': 'w_dl_06', 'en': 'chores', 'ar': 'الأعمال والمهام المنزلية', 'phonetic': '/tʃɔːz/', 'example': 'We share weekend household chores.'},
        {'id': 'w_dl_07', 'en': 'laundry', 'ar': 'غسيل الملابس', 'phonetic': '/ˈlɔːn.dri/', 'example': 'Do the laundry and hang the clothes.'},
        {'id': 'w_dl_08', 'en': 'tidy up', 'ar': 'يرتب وينظم الغرفة', 'phonetic': '/ˌtaɪ.di ˈʌp/', 'example': 'Tidy up the living room before guests arrive.'},
        {'id': 'w_dl_09', 'en': 'groceries', 'ar': 'المشتريات الغذائية والمنزلية', 'phonetic': '/ˈɡrəʊ.sər.iz/', 'example': 'Buy fresh groceries for the week.'},
        {'id': 'w_dl_10', 'en': 'go to sleep', 'ar': 'يخلد إلى النوم', 'phonetic': '/ɡəʊ tuː sliːp/', 'example': 'I go to sleep at eleven o’clock.'},
        {'id': 'w_cx_9213', 'en': 'make the bed', 'ar': 'ترتب الناموسية', 'phonetic': '/meɪk ðə bed/', 'example': 'I make the bed every morning. Make the bed before you leave.'},
        {'id': 'w_cx_9214', 'en': 'get dressed', 'ar': 'تلبس', 'phonetic': '/ɡet drest/', 'example': 'I get dressed after the shower. He gets dressed quickly in the morning.'},
        {'id': 'w_cx_9215', 'en': 'coffee', 'ar': 'القهوة', 'phonetic': '/ˈkɔːfi/', 'example': 'I drink one coffee at home. The coffee is ready.'},
        {'id': 'w_cx_9216', 'en': 'leave home', 'ar': 'تخرج من الدار', 'phonetic': '/liːv hoʊm/', 'example': 'I leave home at seven thirty. She leaves home before the traffic.'},
      ],
      phrases: [
        {'en': 'What time do you usually wake up on weekdays?', 'ar': 'في أي وقت تستيقظ عادة في أيام العمل؟'},
        {'en': 'I like to start my day with a warm cup of coffee.', 'ar': 'أحب بدء يومي بفنجان قهوة ساخن.'},
        {'en': 'Let us tidy up the kitchen after dinner.', 'ar': 'دعنا نرتب المطبخ بعد تناول العشاء.'},
        {'en': 'Have a productive and wonderful day ahead!', 'ar': 'أتمنى لك يوماً مثمراً ورائعاً!'},
      ],
      dialogue: [
        {'speaker': 'Brother', 'en': 'Morning Sami. Did the alarm wake you up on time?', 'ar': 'صباح الخير سامي. هل أيقظك المنبه في موعدك؟'},
        {'speaker': 'Sami', 'en': 'Yes, I woke up early to review for my test.', 'ar': 'نعم، استيقظت مبكراً للمراجعة لامتحاني.'},
        {'speaker': 'Brother', 'en': 'Would you like scrambled eggs or toast for breakfast?', 'ar': 'هل تود بيضاً مخفوقاً أم خبز توست للإفطار؟'},
        {'speaker': 'Sami', 'en': 'Toast with honey and some fresh orange juice, please.', 'ar': 'توست بالعسل وقليلاً من عصير البرتقال الطازج من فضلك.'},
        {'speaker': 'Brother', 'en': 'Here you go. Don’t forget your umbrella, it looks cloudy.', 'ar': 'تفضل. ولا تنس مظلتك، الجو يبدو غائماً.'},
        {'speaker': 'Sami', 'en': 'Good catch! Thank you for making breakfast.', 'ar': 'ملاحظة ذكية! شكراً لك على إعداد الإفطار.'},
        {'speaker': 'Sami', 'en': 'What time does the bus leave, and how long is the ride?', 'ar': 'في أي ساعة تنطلق الحافلة، وكم تستغرق الرحلة؟'},
        {'speaker': 'Brother', 'en': 'It leaves at seven fifteen and takes twenty five minutes to the campus.', 'ar': 'تنطلق على السابعة والربع وتستغرق خمساً وعشرين دقيقة إلى الحرم الجامعي.'},
        {'speaker': 'Sami', 'en': 'I will leave at seven to catch the one after it.', 'ar': 'سأخرج على السابعة لألحق بالحافلة التي بعدها.'},
        {'speaker': 'Brother', 'en': 'Then set your alarm for six thirty and pack your bag tonight.', 'ar': 'إذن اضبط منبهك على السادسة والنصف وجهز حقيبتك الليلة.'},
        {'speaker': 'Sami', 'en': 'Do we still have milk for breakfast tomorrow?', 'ar': 'هل ما زال لدينا حليب لإفطار الغد؟'},
        {'speaker': 'Brother', 'en': 'Only a little, so add it to the shopping list on the fridge.', 'ar': 'قليل فقط، لذلك أضفه إلى قائمة التسوق على الثلاجة.'},
      ],
      exercises: [
        {
          'question': 'What is the morning meal called?',
          'options': ['Breakfast', 'Supper', 'Midnight snack', 'Dessert'],
          'correctIndex': 0,
          'explanation': 'Breakfast هي وجبة الإفطار الصباحية الأولى في اليوم.'
        },
      ],
      usageNotesAr: [
        '"wake up" = تفيق، "get up" = تنوض من السرير.',
        '"have breakfast" ماشي "eat breakfast" فالاستعمال العادي.',
        '"on time" = فالوقت، "in time" = قبل ما يفوت الوقت.',
      ],
      commonMistakes: [
        {'wrong': 'I wake up at six and get up at six.', 'right': 'I wake up at six and get up at six fifteen.', 'whyAr': 'الجوج ماشي نفس الحاجة؛ "wake up" غير تفتح عينيك.'},
        {'wrong': 'I go to bed at the night.', 'right': 'I go to bed at night.', 'whyAr': 'بلا "the" فهاد التعبير.'},
      ],
    ),

    const CurriculumLessonData(
      id: 'lsn_dl_02',
      topicKey: 'daily_life',
      topicNameAr: 'الحياة اليومية',
      topicNameEn: 'Daily Life & Routines',
      lessonNumber: 2,
      cefrLevel: 'A2',
      titleAr: 'الطقس والمواسم والتحدث مع الجيران',
      titleEn: 'Weather Forecast, Seasons & Neighborhood Life',
      summaryAr: 'المحادثات الجانبية (Small Talk)، التحدث عن حالة الجو، ووصف الفصول الأربعة.',
      objectiveAr: 'هدف الدرس: بعد هذا الدرس تقدر تحكي على الجو والفصول وتبدا محادثة قصيرة مع الجيران.',
      vocabulary: [
        {'id': 'w_dl_11', 'en': 'forecast', 'ar': 'النشرة وتوقعات الطقس', 'phonetic': '/ˈfɔː.kɑːst/', 'example': 'The weekend weather forecast predicts sunshine.'},
        {'id': 'w_dl_12', 'en': 'rainy', 'ar': 'ممطر', 'phonetic': '/ˈreɪ.ni/', 'example': 'Take a raincoat on a rainy afternoon.'},
        {'id': 'w_dl_13', 'en': 'cloudy', 'ar': 'غائم ومغطى بالسحب', 'phonetic': '/ˈklaʊ.di/', 'example': 'A cloudy sky with occasional sun breaks.'},
        {'id': 'w_dl_14', 'en': 'breeze', 'ar': 'نسيم عليل خفيف', 'phonetic': '/briːz/', 'example': 'A refreshing sea breeze cooled the air.'},
        {'id': 'w_dl_15', 'en': 'neighbor', 'ar': 'الجار في السكن أو الحي', 'phonetic': '/ˈneɪ.bər/', 'example': 'Our kind neighbors watered our plants.'},
        {'id': 'w_dl_16', 'en': 'neighborhood', 'ar': 'الحي السكني / المنطقة', 'phonetic': '/ˈneɪ.bə.hʊd/', 'example': 'A quiet, pedestrian-friendly neighborhood.'},
        {'id': 'w_dl_17', 'en': 'autumn / fall', 'ar': 'فصل الخريف', 'phonetic': '/ˈɔː.təm/', 'example': 'Tree leaves turn golden in autumn.'},
        {'id': 'w_dl_18', 'en': 'spring', 'ar': 'فصل الربيع وتفتح الأزهار', 'phonetic': '/sprɪŋ/', 'example': 'Flowers bloom vibrantly in spring.'},
        {'id': 'w_dl_19', 'en': 'humid', 'ar': 'رطب بنسبة رطوبة عالية', 'phonetic': '/ˈhjuː.mɪd/', 'example': 'Coastal cities can get quite humid in July.'},
        {'id': 'w_dl_20', 'en': 'small talk', 'ar': 'الدردشة الاجتماعية الودية العابرة', 'phonetic': '/ˈsmɔːl ˌtɔːk/', 'example': 'Weather is the most common topic for small talk.'},
        {'id': 'w_cx_9217', 'en': 'umbrella', 'ar': 'الشمسية', 'phonetic': '/ʌmˈbrelə/', 'example': 'Take an umbrella, it will rain. My umbrella is in the car.'},
        {'id': 'w_cx_9218', 'en': 'thunder', 'ar': 'الرعد', 'phonetic': '/ˈθʌndər/', 'example': 'The thunder woke the children. There was thunder all night.'},
        {'id': 'w_cx_9219', 'en': 'wet', 'ar': 'مبلول', 'phonetic': '/wet/', 'example': 'The road is wet after the rain. My shoes are wet.'},
        {'id': 'w_cx_9220', 'en': 'cool', 'ar': 'بارد شوية', 'phonetic': '/kuːl/', 'example': 'The evening is cool in spring. It is cool today, not cold.'},
      ],
      phrases: [
        {'en': 'Lovely weather we are having today, isn’t it?', 'ar': 'طقس جميل ورائع نعيشه اليوم، أليس كذلك؟'},
        {'en': 'Do you think it will rain later this afternoon?', 'ar': 'هل تعتقد أنها ستمطر في وقت لاحق بعد الظهر؟'},
        {'en': 'Say hello to your family for me!', 'ar': 'أبلغ سلامي وتحياتي لأسرتك!'},
        {'en': 'It is unusually cold for this time of the year.', 'ar': 'الجو بارد بشكل غير معتاد في هذا الوقت من السنة.'},
      ],
      dialogue: [
        {'speaker': 'Neighbor 1', 'en': 'Good afternoon Hassan! Beautiful sunny day outside.', 'ar': 'مساء الخير يا حسن! يوم مشمس وجميل في الخارج.'},
        {'speaker': 'Neighbor 2', 'en': 'It really is! A pleasant break from last week’s heavy rain.', 'ar': 'بالفعل! استراحة لطيفة بعد أمطار الأسبوع الماضي الغزيرة.'},
        {'speaker': 'Neighbor 1', 'en': 'Are you heading to the community farmers market?', 'ar': 'هل أنت متوجه إلى سوق المزارعين بالحي؟'},
        {'speaker': 'Neighbor 2', 'en': 'Yes, they have fresh strawberries and raw honey today.', 'ar': 'نعم، لديهم فراولة طازجة وعسل طبيعي اليوم.'},
        {'speaker': 'Neighbor 1', 'en': 'Enjoy your walk! Give my regards to your brother.', 'ar': 'استمتع بنزهتك! وأبلغ تحياتي لأخيك.'},
        {'speaker': 'Neighbor 2', 'en': 'Will do. Have a relaxing weekend!', 'ar': 'سأفعل. عطلة نهاية أسبوع مريحة لك!'},
        {'speaker': 'Neighbor 1', 'en': 'What is the forecast for tomorrow?', 'ar': 'شنو هي توقعات الجو لغدا؟'},
        {'speaker': 'Neighbor 2', 'en': 'Cloudy in the morning, and rain after four in the afternoon.', 'ar': 'غيم فالصباح، وشتا بعد الرابعة فالعشية.'},
        {'speaker': 'Neighbor 1', 'en': 'Then I will hang the washing today.', 'ar': 'إذن غادي ننشر الحوايج اليوم.'},
        {'speaker': 'Neighbor 2', 'en': 'Good idea. The market closes at two, so go early.', 'ar': 'فكرة مزيانة. السوق كيسد فالجوج، سير بكري.'},
        {'speaker': 'Neighbor 1', 'en': 'I will take the short way past the school.', 'ar': 'غادي ندوز بالطريق القصير حدا المدرسة.'},
        {'speaker': 'Neighbor 2', 'en': 'See you on Sunday at the community clean-up.', 'ar': 'نتلاقاو نهار الأحد فحملة تنظيف الحي.'},
      ],
      exercises: [
        {
          'question': 'What is casual, polite conversation about everyday minor topics called?',
          'options': ['Small talk', 'Legal dispute', 'Lecture', 'Calculus'],
          'correctIndex': 0,
          'explanation': 'Small talk هي الدردشة الاجتماعية الودية العابرة عن الطقس واليوميات.'
        },
      ],
      usageNotesAr: [
        '"forecast" = توقعات الجو، "shower" = شتا خفيفة قصيرة.',
        '"hang the washing" = تنشر الحوايج.',
        '"community clean-up" = حملة تنظيف الحي.',
      ],
      commonMistakes: [
        {'wrong': 'It will rain in the afternoon?', 'right': 'Will it rain in the afternoon?', 'whyAr': 'السؤال كيبدا بالفعل المساعد.'},
        {'wrong': 'The weather is coldness.', 'right': 'The weather is cold.', 'whyAr': 'الصفة "cold" ماشي الاسم.'},
      ],
    ),

    const CurriculumLessonData(
      id: 'lsn_dl_03',
      topicKey: 'daily_life',
      topicNameAr: 'الحياة اليومية',
      topicNameEn: 'Daily Life & Routines',
      lessonNumber: 3,
      cefrLevel: 'B1',
      titleAr: 'إدارة الوقت، العادات اليومية وتنظيم المواعيد',
      titleEn: 'Time Management, Habits & Personal Productivity',
      summaryAr: 'بناء العادات اليومية الإيجابية، جدول الأولويات، موازنة الحياة والعمل، والإنتاجية الشخصية.',
      objectiveAr: 'هدف الدرس: بعد هذا الدرس تقدر ترتب أولوياتك، تبني عادة يومية، وتحكي على موازنة الخدمة والحياة.',
      vocabulary: [
        {'id': 'w_dl_21', 'en': 'priority', 'ar': 'الأولوية القصوى', 'phonetic': '/praɪˈɒr.ə.ti/', 'example': 'Health and family are my top priorities.'},
        {'id': 'w_dl_22', 'en': 'procrastination', 'ar': 'التسويف والتأجيل المستمر', 'phonetic': '/prəˌkræs.tɪˈneɪ.ʃən/', 'example': 'Overcome procrastination with the five-minute rule.'},
        {'id': 'w_dl_23', 'en': 'productivity', 'ar': 'الإنتاجية وإنجاز المهام', 'phonetic': '/ˌprɒd.ʌkˈtɪv.ə.ti/', 'example': 'Eliminating phone notifications boosts productivity.'},
        {'id': 'w_dl_24', 'en': 'routine', 'ar': 'الروتين اليومي المنظم', 'phonetic': '/ruːˈtiːn/', 'example': 'An evening winding-down routine promotes rest.'},
        {'id': 'w_dl_25', 'en': 'to-do list', 'ar': 'قائمة المهام اليومية المطلوب إنجازها', 'phonetic': '/tə ˈduː ˌlɪst/', 'example': 'Write your top three tasks on your daily to-do list.'},
        {'id': 'w_dl_26', 'en': 'work-life balance', 'ar': 'التوازن بين الحياة الشخصية والعمل', 'phonetic': '/ˌwɜːk.laɪf ˈbæl.əns/', 'example': 'Maintaining a healthy work-life balance prevents burnout.'},
        {'id': 'w_dl_27', 'en': 'consistency', 'ar': 'المواظبة والاستمرارية', 'phonetic': '/kənˈsɪs.tən.si/', 'example': 'Consistency over intensity yields long-term success.'},
        {'id': 'w_dl_28', 'en': 'distraction', 'ar': 'المشتتات ومضيعات الوقت', 'phonetic': '/dɪˈstræk.ʃən/', 'example': 'Keep study spaces free of digital distraction.'},
        {'id': 'w_dl_29', 'en': 'planner / calendar', 'ar': 'المفكرة أو التقويم لتنظيم المواعيد', 'phonetic': '/ˈplæn.ər/', 'example': 'Block out study slots in your weekly planner.'},
        {'id': 'w_dl_30', 'en': 'milestone', 'ar': 'محطة إنجاز بارزة في الخطة', 'phonetic': '/ˈmaɪl.stəʊn/', 'example': 'Reaching Day 60 is an inspiring learning milestone.'},
        {'id': 'w_cx_9221', 'en': 'focus', 'ar': 'التركيز', 'phonetic': '/ˈfoʊkəs/', 'example': 'I focus best in the morning. Turn off the phone to keep your focus.'},
        {'id': 'w_cx_9222', 'en': 'take a break', 'ar': 'تاخد راحة', 'phonetic': '/teɪk ə breɪk/', 'example': 'Take a break every hour. We took a short break after the meeting.'},
        {'id': 'w_cx_9223', 'en': 'multitask', 'ar': 'دير بزاف ديال الحوايج فنفس الوقت', 'phonetic': '/ˈmʌltitæsk/', 'example': 'Multitasking makes some tasks slower. I try not to multitask when I study.'},
        {'id': 'w_cx_9224', 'en': 'review', 'ar': 'مراجعة', 'phonetic': '/rɪˈvjuː/', 'example': 'I review my notes every evening. The weekly review keeps me organised.'},
      ],
      phrases: [
        {'en': 'How do you keep yourself accountable to daily goals?', 'ar': 'كيف تحافظ على التزامك ومحاسبة نفسك أمام أهدافك اليومية؟'},
        {'en': 'Break large goals down into small, actionable steps.', 'ar': 'قسم الأهداف الكبيرة إلى خطوات صغيرة قابلة للتنفيذ.'},
        {'en': 'Focus on one single high-value task at a time.', 'ar': 'ركز على مهمة واحدة ذات قيمة عالية في كل مرة.'},
        {'en': 'Celebrate small wins along your learning journey.', 'ar': 'احتفل بالإنجازات الصغيرة في مسار رحلتك التعليمية.'},
      ],
      dialogue: [
        {'speaker': 'Mentor', 'en': 'Congratulations on completing Day 30 of your English journey!', 'ar': 'مبارك وصولك إلى إكمال اليوم الـ 30 من رحلتك في الإنجليزية!'},
        {'speaker': 'Learner', 'en': 'Thank you! Practicing fifteen minutes every morning made all the difference.', 'ar': 'شكراً لك! التدرب 15 دقيقة كل صباح صنع كل الفارق.'},
        {'speaker': 'Mentor', 'en': 'Consistency always beats cramming for hours once a week.', 'ar': 'المواظبة اليومية تتفوق دائماً على الحشو لساعات مرة في الأسبوع.'},
        {'speaker': 'Learner', 'en': 'Reviewing previous flashcards in Leitner boxes really locked the words in.', 'ar': 'مراجعة البطاقات السابقة في صناديق لايتنر ثبتت الكلمات في ذهني حقاً.'},
        {'speaker': 'Mentor', 'en': 'Now you are ready for the remaining thirty days towards full confidence.', 'ar': 'أنت الآن مستعد للثلاثين يوماً المتبقية نحو الثقة الكاملة.'},
        {'speaker': 'Learner', 'en': 'I am excited and ready to reach the sixty-day milestone!', 'ar': 'أنا متحمس ومستعد للوصول إلى محطة الستين يوماً!'},
        {'speaker': 'Learner', 'en': 'Which skill improved the most in these thirty days?', 'ar': 'أشمن مهارة تحسنت كثر فهاد الثلاثين يوم؟'},
        {'speaker': 'Mentor', 'en': 'Your listening, because you trained it every day with short clips.', 'ar': 'الاستماع ديالك، حيت تدربت عليه كل نهار بمقاطع قصيرة.'},
        {'speaker': 'Learner', 'en': 'What should I change in the next thirty days?', 'ar': 'شنو خاصني نبدل فالثلاثين يوم الجايين؟'},
        {'speaker': 'Mentor', 'en': 'Add two minutes of speaking out loud and one written paragraph a week.', 'ar': 'زيد جوج دقايق هدرة بصوت عالي وفقرة مكتوبة فالأسبوع.'},
        {'speaker': 'Learner', 'en': 'How will I know I am ready for the next level?', 'ar': 'كيفاش نعرف بلي وليت واجد للمستوى اللي بعدو؟'},
        {'speaker': 'Mentor', 'en': 'When you finish the review tests above eighty percent without help.', 'ar': 'ملي تسالي اختبارات المراجعة فوق ثمانين بالمئة بلا مساعدة.'},
      ],
      exercises: [
        {
          'question': 'What principle emphasizes steady daily action over occasional intense cramming?',
          'options': ['Consistency', 'Procrastination', 'Overeating', 'Sleeping in'],
          'correctIndex': 0,
          'explanation': 'Consistency هي المواظبة والاستمرارية اليومية المنتظمة لتحقيق النجاح.'
        },
      ],
      usageNotesAr: [
        '"consistency" = المواظبة، "cramming" = الحشو فساعة.',
        '"milestone" = محطة، "review" = مراجعة.',
        '"lock the words in" = تثبت الكلمات فالذاكرة.',
      ],
      commonMistakes: [
        {'wrong': 'I am practising since 30 days.', 'right': 'I have been practising for 30 days.', 'whyAr': 'الزمن التام مع "for".'},
        {'wrong': 'I did progress a lot.', 'right': 'I made a lot of progress.', 'whyAr': '"progress" كتاخد "make".'},
      ],
    ),

    // ==========================================
    // 10.b B2 LESSONS (بين B1 و C1) — هدف تعليمي واضح لكل درس
    // ==========================================
    const CurriculumLessonData(
      id: 'lsn_tr_b2',
      topicKey: 'travel',
      topicNameAr: 'السفر والسياحة',
      topicNameEn: 'Travel & Tourism',
      lessonNumber: 4,
      cefrLevel: 'B2',
      titleAr: 'السفر المستقل: المقارنة والتفاوض',
      titleEn: 'Independent Travel: Comparing Options and Negotiating',
      summaryAr: 'مقارنة خيارات السفر (السعر، الإلغاء، الأمتعة)، التفاوض على الغرفة أو التذكرة، والتعامل مع التأخير والتعويض.',
      objectiveAr: 'هدف الدرس: بعد هذا الدرس تقدر تقارن بين خيارين للسفر وتتفاوض على السعر وشروط الإلغاء بالإنجليزية.',
      vocabulary: [
        {'id': 'w_tr_b2_01', 'en': 'connection time', 'ar': 'وقت الربط بين رحلتين', 'phonetic': '/kəˈnek.ʃən taɪm/', 'example': 'The connection time in Istanbul is only fifty minutes.'},
        {'id': 'w_tr_b2_02', 'en': 'layover', 'ar': 'توقف بين رحلتين', 'phonetic': '/ˈleɪˌəʊ.vər/', 'example': 'We have a four-hour layover in Doha.'},
        {'id': 'w_tr_b2_03', 'en': 'refundable', 'ar': 'قابل للاسترجاع', 'phonetic': '/rɪˈfʌn.də.bəl/', 'example': 'Is this fare refundable if plans change?'},
        {'id': 'w_tr_b2_04', 'en': 'travel insurance', 'ar': 'تأمين السفر', 'phonetic': '/ˈtræv.əl ɪnˈʃɔː.rəns/', 'example': 'Travel insurance covers lost luggage.'},
        {'id': 'w_tr_b2_05', 'en': 'claim form', 'ar': 'استمارة مطالبة', 'phonetic': '/kleɪm fɔːm/', 'example': 'Fill in the claim form and attach your receipts.'},
        {'id': 'w_tr_b2_06', 'en': 'rebook', 'ar': 'إعادة الحجز', 'phonetic': '/ˌriːˈbʊk/', 'example': 'They rebooked us on the evening flight.'},
        {'id': 'w_tr_b2_07', 'en': 'cancellation policy', 'ar': 'سياسة الإلغاء', 'phonetic': '/ˌkæn.səlˈeɪ.ʃən ˈpɒl.ə.si/', 'example': 'Read the cancellation policy before paying.'},
        {'id': 'w_tr_b2_08', 'en': 'accommodation', 'ar': 'مكان الإقامة', 'phonetic': '/əˌkɒm.əˈdeɪ.ʃən/', 'example': 'Accommodation is included in the package.'},
      ],
      phrases: [
        {'en': 'Would you consider a lower rate for a longer stay?', 'ar': 'هل تدرس سعراً أقل لإقامة أطول؟'},
        {'en': 'What does the cancellation policy actually cover?', 'ar': 'ماذا تغطي سياسة الإلغاء بالضبط؟'},
        {'en': 'I would rather pay a little more for a refundable fare.', 'ar': 'أفضل أن أدفع أكثر قليلاً مقابل تذكرة قابلة للاسترجاع.'},
        {'en': 'Can you put that in writing for me?', 'ar': 'هل يمكنك كتابة ذلك لي؟'},
      ],
      dialogue: [
        {'speaker': 'Traveler', 'en': 'I am comparing two flights. What is the difference in price?', 'ar': 'أقارن بين رحلتين. ما الفرق في السعر؟'},
        {'speaker': 'Agent', 'en': 'The cheaper one is non-refundable and has a short layover.', 'ar': 'الأرخص غير قابل للاسترجاع وفيه توقف قصير.'},
        {'speaker': 'Traveler', 'en': 'If my plans change, how much would I lose?', 'ar': 'إذا تغيرت خططي، كم سأخسر؟'},
        {'speaker': 'Agent', 'en': 'You would lose the full fare, unless you add insurance.', 'ar': 'ستخسر كامل السعر، إلا إذا أضفت التأمين.'},
        {'speaker': 'Traveler', 'en': 'Then I would rather book the refundable fare.', 'ar': 'إذن أفضل حجز التذكرة القابلة للاسترجاع.'},
        {'speaker': 'Agent', 'en': 'Good choice. I will email you the itinerary today.', 'ar': 'اختيار جيد. سأرسل لك خطة الرحلة اليوم.'},
        {'speaker': 'Traveler', 'en': 'What is the layover time on the cheaper flight?', 'ar': 'شحال مدة التوقف فالرحلة الأرخص؟'},
        {'speaker': 'Agent', 'en': 'Fifty five minutes in Istanbul, which is tight for an international transfer.', 'ar': 'خمسة وخمسين دقيقة فاسطنبول، وهادشي ضيق لتحويل دولي.'},
        {'speaker': 'Traveler', 'en': 'How much is the insurance for this route?', 'ar': 'شحال كيدير التأمين فهاد الخط؟'},
        {'speaker': 'Agent', 'en': 'Twenty two euros, and it covers cancellation for medical reasons only.', 'ar': 'اثنان وعشرون يورو، وكيغطي الإلغاء لأسباب طبية فقط.'},
        {'speaker': 'Traveler', 'en': 'Does the refundable fare include a checked bag?', 'ar': 'واش التذكرة القابلة للاسترجاع كتشمل حقيبة مشحونة؟'},
        {'speaker': 'Agent', 'en': 'One bag of twenty three kilograms, and a second bag costs thirty euros.', 'ar': 'حقيبة وحدة ديال ثلاثة وعشرين كيلو، والحقيبة الثانية كتدير ثلاثين يورو.'},
      ],
      exercises: [
        {
          'question': 'What does a refundable fare let you do?',
          'options': ['Cancel and get your money back', 'Board the plane first', 'Carry more luggage', 'Skip security'],
          'correctIndex': 0,
          'explanation': 'refundable = قابل للاسترجاع، يعني تقدر تلغي وترجع فلوسك.'
        },
        {
          'question': 'Which word means a stop between two flights?',
          'options': ['Layover', 'Itinerary', 'Compensation', 'Accommodation'],
          'correctIndex': 0,
          'explanation': 'layover هي التوقف بين رحلتين.'
        },
      ],
      usageNotesAr: [
        '"non-refundable" = ما كترجعش الفلوس، "refundable" = قابلة للاسترجاع.',
        '"layover" = توقف بين رحلتين، "connection" = الرحلة الموصلة.',
        '"insurance" كتغطي أسباب محددة فقط، فقرا الشروط.',
      ],
      commonMistakes: [
        {'wrong': 'The flight is more cheap.', 'right': 'The flight is cheaper.', 'whyAr': 'الصفة القصيرة كتاخد "er".'},
        {'wrong': 'I prefer the refundable fare than the other.', 'right': 'I prefer the refundable fare to the other.', 'whyAr': 'مع "prefer" كنستعملو "to".'},
      ],
    ),

    const CurriculumLessonData(
      id: 'lsn_fb_b2',
      topicKey: 'football',
      topicNameAr: 'كرة القدم والرياضة',
      topicNameEn: 'Football & Sports',
      lessonNumber: 4,
      cefrLevel: 'B2',
      titleAr: 'تحليل المباراة: التكتيك والتحكيم والنقاش',
      titleEn: 'Match Analysis: Tactics, Refereeing and Debate',
      summaryAr: 'وصف أسلوب الفريق، مناقشة قرارات الحكم بموضوعية، والتعبير عن رأي مخالف في النقاش.',
      objectiveAr: 'هدف الدرس: بعد هذا الدرس تقدر تحلل مباراة وتناقش قرار حكم بالإنجليزية مع احترام رأي مخالف.',
      vocabulary: [
        {'id': 'w_fb_b2_01', 'en': 'own goal', 'ar': 'هدف عكسي', 'phonetic': '/əʊn ɡəʊl/', 'example': 'The match turned on an own goal after sixty minutes.'},
        {'id': 'w_fb_b2_02', 'en': 'game plan', 'ar': 'خطة المباراة', 'phonetic': '/ɡeɪm plæn/', 'example': 'The game plan changed after the red card.'},
        {'id': 'w_fb_b2_03', 'en': 'counterattack', 'ar': 'هجمة مرتدة', 'phonetic': '/ˈkaʊn.tər.əˌtæk/', 'example': 'Their counterattack won the game.'},
        {'id': 'w_fb_b2_04', 'en': 'booking', 'ar': 'إنذار للاعب', 'phonetic': '/ˈbʊk.ɪŋ/', 'example': 'He got a booking for a late tackle.'},
        {'id': 'w_fb_b2_05', 'en': 'rotation', 'ar': 'تدوير اللاعبين', 'phonetic': '/rəʊˈteɪ.ʃən/', 'example': 'The coach uses rotation to keep the squad fresh.'},
        {'id': 'w_fb_b2_06', 'en': 'momentum', 'ar': 'الزخم / الأفضلية النفسية', 'phonetic': '/məˈmen.təm/', 'example': 'We lost momentum after the goal.'},
        {'id': 'w_fb_b2_07', 'en': 'controversial', 'ar': 'مثير للجدل', 'phonetic': '/ˌkɒn.trəˈvɜː.ʃəl/', 'example': 'It was a controversial penalty decision.'},
        {'id': 'w_fb_b2_08', 'en': 'tactical', 'ar': 'تكتيكي', 'phonetic': '/ˈtæk.tɪ.kəl/', 'example': 'That was a smart tactical foul.'},
      ],
      phrases: [
        {'en': 'In my view, the referee got that wrong.', 'ar': 'في رأيي، الحكم أخطأ في ذلك.'},
        {'en': 'I see your point, but the replay shows otherwise.', 'ar': 'أفهم وجهة نظرك، لكن الإعادة تظهر العكس.'},
        {'en': 'They sat deep and waited for a counterattack.', 'ar': 'لعبوا متأخرين وانتظروا هجمة مرتدة.'},
        {'en': 'That decision changed the momentum of the match.', 'ar': 'ذلك القرار غيّر زخم المباراة.'},
      ],
      dialogue: [
        {'speaker': 'Fan A', 'en': 'Did you see the penalty? I think he dived.', 'ar': 'هل رأيت ضربة الجزاء؟ أظن أنه تظاهر بالسقوط.'},
        {'speaker': 'Fan B', 'en': 'I see your point, but the defender touched his leg.', 'ar': 'أفهم وجهة نظرك، لكن المدافع لمس ساقه.'},
        {'speaker': 'Fan A', 'en': 'Still, it was a controversial decision.', 'ar': 'مع ذلك، كان قراراً مثيراً للجدل.'},
        {'speaker': 'Fan B', 'en': 'True. After that, our team lost momentum.', 'ar': 'صحيح. بعد ذلك فقد فريقنا الزخم.'},
        {'speaker': 'Fan A', 'en': 'They should have changed the formation earlier.', 'ar': 'كان يجب تغيير الخطة أبكر.'},
        {'speaker': 'Fan B', 'en': 'Agreed. The substitute made a real difference.', 'ar': 'أوافق. البديل أحدث فرقاً حقيقياً.'},
        {'speaker': 'Fan A', 'en': 'Do you think the referee was consistent?', 'ar': 'واش كتشوف الحكم كان ثابت فقراراتو؟'},
        {'speaker': 'Fan B', 'en': 'Not really. He booked our midfielder for the same challenge.', 'ar': 'ماشي بالضبط. أعطى كارتة لوسط الميدان ديالنا على نفس التدخل.'},
        {'speaker': 'Fan A', 'en': 'What did the manager say afterwards?', 'ar': 'شنو قال المدرب من بعد؟'},
        {'speaker': 'Fan B', 'en': 'That he will appeal the second yellow card.', 'ar': 'بلي غادي يستأنف فالكارتة الصفرا الثانية.'},
        {'speaker': 'Fan A', 'en': 'Fair enough. When is the next match?', 'ar': 'معقول. فوقاش الماتش الجاي؟'},
        {'speaker': 'Fan B', 'en': 'Saturday at eight, away, and the tickets sold out in an hour.', 'ar': 'السبت فالتمنية، برا الديار، والتذاكر تباعو فساعة.'},
      ],
      exercises: [
        {
          'question': 'Which word describes a decision people argue about?',
          'options': ['Controversial', 'Formation', 'Momentum', 'Substitute'],
          'correctIndex': 0,
          'explanation': 'controversial = مثير للجدل.'
        },
        {
          'question': 'What is a counterattack?',
          'options': ['An attack launched right after defending', 'A training session', 'A referee decision', 'A type of formation'],
          'correctIndex': 0,
          'explanation': 'counterattack هي هجمة مرتدة بعد الدفاع.'
        },
      ],
      usageNotesAr: [
        '"dive" = يتظاهر بالسقوط، "appeal" = استئناف القرار.',
        '"momentum" = الزخم، "consistency" = ثبات القرارات.',
      ],
      commonMistakes: [
        {'wrong': 'The referee gived a penalty.', 'right': 'The referee gave a penalty.', 'whyAr': '"give" فعل شاذ.'},
        {'wrong': 'I am agree with you.', 'right': 'I agree with you.', 'whyAr': '"agree" فعل، ماشي صفة.'},
      ],
    ),

    const CurriculumLessonData(
      id: 'lsn_tc_b2',
      topicKey: 'tech',
      topicNameAr: 'التقنية والبرمجة',
      topicNameEn: 'Technology & Coding',
      lessonNumber: 4,
      cefrLevel: 'B2',
      titleAr: 'مراجعة الكود والمقايضات التقنية',
      titleEn: 'Code Review and Technical Trade-offs',
      summaryAr: 'طلب مراجعة كود، وصف خطر التغيير، ومناقشة المقايضات بين السرعة والجودة.',
      objectiveAr: 'هدف الدرس: بعد هذا الدرس تقدر تطلب مراجعة كود وتشرح مقايضة تقنية وتأثيرها على المنتج.',
      vocabulary: [
        {'id': 'w_tc_b2_01', 'en': 'refactor', 'ar': 'إعادة هيكلة الكود', 'phonetic': '/ˌriːˈfæk.tər/', 'example': 'We should refactor this module next sprint.'},
        {'id': 'w_tc_b2_02', 'en': 'regression', 'ar': 'خلل رجعي بعد تغيير', 'phonetic': '/rɪˈɡreʃ.ən/', 'example': 'The release caused a login regression.'},
        {'id': 'w_tc_b2_03', 'en': 'edge case', 'ar': 'حالة نادرة/طرفية', 'phonetic': '/edʒ keɪs/', 'example': 'The test misses one edge case.'},
        {'id': 'w_tc_b2_04', 'en': 'rollback', 'ar': 'التراجع عن إصدار', 'phonetic': '/ˈrəʊl.bæk/', 'example': 'We did a rollback within ten minutes.'},
        {'id': 'w_tc_b2_05', 'en': 'technical debt', 'ar': 'دين تقني', 'phonetic': '/ˈtek.nɪ.kəl det/', 'example': 'Technical debt slows every new feature.'},
        {'id': 'w_tc_b2_06', 'en': 'trade-off', 'ar': 'مقايضة بين خيارين', 'phonetic': '/ˈtreɪd.ɒf/', 'example': 'There is a trade-off between speed and accuracy.'},
        {'id': 'w_tc_b2_07', 'en': 'saturation', 'ar': 'إشباع الموارد', 'phonetic': '/ˌsætʃ.əˈreɪ.ʃən/', 'example': 'We hit saturation at about two thousand requests per second.'},
        {'id': 'w_tc_b2_08', 'en': 'root cause', 'ar': 'السبب الجذري', 'phonetic': '/ruːt kɔːz/', 'example': 'We found the root cause in the cache layer.'},
      ],
      phrases: [
        {'en': 'Could you review this pull request when you have a moment?', 'ar': 'هل يمكنك مراجعة طلب الدمج هذا عندما تجد وقتاً؟'},
        {'en': 'This change carries a small regression risk.', 'ar': 'هذا التغيير يحمل خطراً بسيطاً لخلل رجعي.'},
        {'en': 'I would accept the trade-off for now.', 'ar': 'أقبل هذه المقايضة في الوقت الحالي.'},
        {'en': 'Let us fix the root cause instead of the symptom.', 'ar': 'لنصلح السبب الجذري بدل الأعراض.'},
      ],
      dialogue: [
        {'speaker': 'Dev', 'en': 'Could you review my pull request? It refactors the sync layer.', 'ar': 'هل يمكنك مراجعة طلب الدمج؟ إنه يعيد هيكلة طبقة المزامنة.'},
        {'speaker': 'Lead', 'en': 'Sure. What is the regression risk?', 'ar': 'بالتأكيد. ما خطر الخلل الرجعي؟'},
        {'speaker': 'Dev', 'en': 'Low, but there is one edge case with offline retries.', 'ar': 'منخفض، لكن توجد حالة طرفية مع إعادة المحاولة بلا إنترنت.'},
        {'speaker': 'Lead', 'en': 'Then add a test before we merge.', 'ar': 'إذن أضف اختباراً قبل الدمج.'},
        {'speaker': 'Dev', 'en': 'Agreed. That also reduces the technical debt there.', 'ar': 'أوافق. ذلك يقلل الدين التقني هناك أيضاً.'},
        {'speaker': 'Lead', 'en': 'Good. Keep the rollback plan ready just in case.', 'ar': 'جيد. جهّز خطة التراجع تحسباً.'},
        {'speaker': 'Dev', 'en': 'Should we add a feature flag for the new sync path?', 'ar': 'واش نزيدو feature flag للمسار الجديد ديال المزامنة؟'},
        {'speaker': 'Lead', 'en': 'Yes, behind a flag, so we can switch back without a release.', 'ar': 'إيه، من ورا flag، باش نقدرو نرجعو بلا إصدار جديد.'},
        {'speaker': 'Dev', 'en': 'How long do we keep the old code?', 'ar': 'شحال كنخليو الكود القديم؟'},
        {'speaker': 'Lead', 'en': 'Two releases, then we delete it and drop the migration step.', 'ar': 'جوج إصدارات، ومن بعد كنمسحوه وكنحيدو خطوة الهجرة.'},
        {'speaker': 'Dev', 'en': 'And the monitoring?', 'ar': 'والمراقبة؟'},
        {'speaker': 'Lead', 'en': 'Add one dashboard for retries and failures before it ships.', 'ar': 'زيد لوحة وحدة لإعادة المحاولات والأخطاء قبل ما ينشر.'},
      ],
      exercises: [
        {
          'question': 'What is a regression?',
          'options': ['A bug that appears after a change', 'A new feature', 'A code comment', 'A build tool'],
          'correctIndex': 0,
          'explanation': 'regression = خلل يظهر بعد تغيير في الكود.'
        },
        {
          'question': 'What does rollback mean?',
          'options': ['Reverting to the previous version', 'Deleting the database', 'Renaming a branch', 'Adding tests'],
          'correctIndex': 0,
          'explanation': 'rollback = الرجوع للإصدار السابق.'
        },
      ],
      usageNotesAr: [
        '"feature flag" = مفتاح كيفعّل/كيطفي ميزة بلا إصدار جديد.',
        '"rollback" = رجوع للنسخة السابقة، "technical debt" = الدين التقني.',
      ],
      commonMistakes: [
        {'wrong': 'I suggest to add a flag.', 'right': 'I suggest adding a flag.', 'whyAr': 'بعد "suggest" كيتعطى الفعل بـing.'},
        {'wrong': 'It depends of the release.', 'right': 'It depends on the release.', 'whyAr': '"depend on".'},
      ],
    ),

    const CurriculumLessonData(
      id: 'lsn_wk_b2',
      topicKey: 'work',
      topicNameAr: 'العمل والوظيفة',
      topicNameEn: 'Work & Business',
      lessonNumber: 4,
      cefrLevel: 'B2',
      titleAr: 'الاجتماعات والمقترحات والتفاوض',
      titleEn: 'Meetings, Proposals and Negotiation',
      summaryAr: 'تقديم مقترح، الرد على اعتراض، طلب تمديد مهلة، والوصول إلى اتفاق مكتوب.',
      objectiveAr: 'هدف الدرس: بعد هذا الدرس تقدر تقدم مقترحاً في اجتماع وترد على اعتراض وتطلب تمديد مهلة بلغة مهنية.',
      vocabulary: [
        {'id': 'w_wk_b2_01', 'en': 'steering committee', 'ar': 'لجنة التوجيه', 'phonetic': '/ˈstɪə.rɪŋ kəˈmɪt.i/', 'example': 'The steering committee meets every second Monday.'},
        {'id': 'w_wk_b2_02', 'en': 'delivery date', 'ar': 'تاريخ التسليم', 'phonetic': '/dɪˈlɪv.ər.i deɪt/', 'example': 'The delivery date slipped by one week.'},
        {'id': 'w_wk_b2_03', 'en': 'objection', 'ar': 'اعتراض', 'phonetic': '/əbˈdʒek.ʃən/', 'example': 'She raised a fair objection about the cost.'},
        {'id': 'w_wk_b2_04', 'en': 'buy-in', 'ar': 'اقتناع ودعم', 'phonetic': '/ˈbaɪ.ɪn/', 'example': 'Without buy-in from the team, the plan will fail.'},
        {'id': 'w_wk_b2_05', 'en': 'budget', 'ar': 'الميزانية', 'phonetic': '/ˈbʌdʒ.ɪt/', 'example': 'The budget does not cover an extra hire.'},
        {'id': 'w_wk_b2_06', 'en': 'escalate', 'ar': 'تصعيد الموضوع', 'phonetic': '/ˈes.kə.leɪt/', 'example': 'Let us escalate this to the manager.'},
        {'id': 'w_wk_b2_07', 'en': 'extension', 'ar': 'تمديد', 'phonetic': '/ɪkˈsten.ʃən/', 'example': 'Can we ask for a two-day extension?'},
        {'id': 'w_wk_b2_08', 'en': 'sign-off', 'ar': 'موافقة نهائية', 'phonetic': '/ˈsaɪn.ɒf/', 'example': 'We are waiting for final sign-off.'},
      ],
      phrases: [
        {'en': 'May I propose a different approach?', 'ar': 'هل يمكنني اقتراح مقاربة مختلفة؟'},
        {'en': 'That is a fair objection, and here is how I would address it.', 'ar': 'هذا اعتراض منطقي، وهذه طريقة معالجته.'},
        {'en': 'Could we agree on a two-week milestone?', 'ar': 'هل يمكننا الاتفاق على مرحلة إنجاز بعد أسبوعين؟'},
        {'en': 'Let us confirm that in writing.', 'ar': 'لنؤكد ذلك كتابةً.'},
      ],
      dialogue: [
        {'speaker': 'Manager', 'en': 'We need this feature before the launch.', 'ar': 'نحتاج هذه الميزة قبل الإطلاق.'},
        {'speaker': 'You', 'en': 'May I propose a different approach? A smaller scope first.', 'ar': 'هل يمكنني اقتراح مقاربة مختلفة؟ نطاق أصغر أولاً.'},
        {'speaker': 'Manager', 'en': 'That is a fair objection to my plan. What is the risk?', 'ar': 'هذا اعتراض منطقي على خطتي. ما الخطر؟'},
        {'speaker': 'You', 'en': 'Low, if we keep the first milestone simple.', 'ar': 'منخفض، إذا أبقينا مرحلة الإنجاز الأولى بسيطة.'},
        {'speaker': 'Manager', 'en': 'Then we have consensus. I will confirm it in writing.', 'ar': 'إذن لدينا توافق. سأؤكد ذلك كتابةً.'},
        {'speaker': 'You', 'en': 'Thank you. I will share the updated plan today.', 'ar': 'شكراً. سأشارك الخطة المحدثة اليوم.'},
        {'speaker': 'You', 'en': 'Which milestone do you consider non negotiable?', 'ar': 'أشمن مرحلة كتشوفها غير قابلة للتفاوض؟'},
        {'speaker': 'Manager', 'en': 'The login flow. Everything else can wait one sprint.', 'ar': 'مسار تسجيل الدخول. كلشي آخر يقدر يتسنى sprint واحد.'},
        {'speaker': 'You', 'en': 'Then I will split the work into two deliveries.', 'ar': 'إذن غادي نقسم الخدمة على جوج تسليمات.'},
        {'speaker': 'Manager', 'en': 'Agreed, and put the risk in writing so we remember it.', 'ar': 'متفقين، واكتب الخطر باش نتفكروه.'},
        {'speaker': 'You', 'en': 'I will send the plan with the timeline this afternoon.', 'ar': 'غادي نصيفط الخطة مع الجدول الزمني هاد العشية.'},
        {'speaker': 'Manager', 'en': 'Thank you. Keep me updated if anything slips.', 'ar': 'شكراً. خبرني إلا تأخر شي حاجة.'},
      ],
      exercises: [
        {
          'question': 'What is an objection in a meeting?',
          'options': ['A reason someone disagrees', 'A meeting room', 'A written contract', 'A deadline'],
          'correctIndex': 0,
          'explanation': 'objection = اعتراض أو سبب للاختلاف.'
        },
        {
          'question': 'Which word means a stage of progress?',
          'options': ['Milestone', 'Budget', 'Consensus', 'Sign-off'],
          'correctIndex': 0,
          'explanation': 'milestone = مرحلة إنجاز.'
        },
      ],
      usageNotesAr: [
        '"non-negotiable" = ما كيتفاوضش عليه.',
        '"milestone" = محطة، "sprint" = دورة عمل قصيرة.',
      ],
      commonMistakes: [
        {'wrong': 'I look forward to hear from you.', 'right': 'I look forward to hearing from you.', 'whyAr': 'بعد "look forward to" الفعل بـing.'},
        {'wrong': 'We discussed about the plan.', 'right': 'We discussed the plan.', 'whyAr': '"discuss" بلا "about".'},
      ],
    ),

    const CurriculumLessonData(
      id: 'lsn_st_b2',
      topicKey: 'study',
      topicNameAr: 'الدراسة والتعليم',
      topicNameEn: 'Education & Study',
      lessonNumber: 4,
      cefrLevel: 'B2',
      titleAr: 'الدراسة الأكاديمية: الملاحظات والمناقشة والبحث',
      titleEn: 'Academic Study: Notes, Discussion and Research',
      summaryAr: 'تلخيص مصدر، الاقتباس بطريقة صحيحة، والمشاركة في مناقشة صفية بموقف واضح.',
      objectiveAr: 'هدف الدرس: بعد هذا الدرس تقدر تلخص مصدراً أكاديمياً وتشارك في مناقشة بموقف واضح ودليل.',
      vocabulary: [
        {'id': 'w_st_b2_01', 'en': 'thesis', 'ar': 'أطروحة / فكرة رئيسية', 'phonetic': '/ˈθiː.sɪs/', 'example': 'Her thesis is that practice beats talent.'},
        {'id': 'w_st_b2_02', 'en': 'footnote', 'ar': 'حاشية', 'phonetic': '/ˈfʊt.nəʊt/', 'example': 'Add a footnote for every figure you quote.'},
        {'id': 'w_st_b2_03', 'en': 'quote', 'ar': 'يقتبس حرفياً', 'phonetic': '/kwəʊt/', 'example': 'Quote the source exactly and mark it clearly.'},
        {'id': 'w_st_b2_04', 'en': 'seminar', 'ar': 'حلقة نقاش', 'phonetic': '/ˈsem.ɪ.nɑːr/', 'example': 'The seminar starts at ten.'},
        {'id': 'w_st_b2_05', 'en': 'proofread', 'ar': 'يصحح لغوياً', 'phonetic': '/ˈpruːf.riːd/', 'example': 'Proofread the chapter before you send it.'},
        {'id': 'w_st_b2_06', 'en': 'literature review', 'ar': 'مراجعة الأدبيات', 'phonetic': '/ˈlɪt.rə.tʃər rɪˈvjuː/', 'example': 'The literature review took two weeks.'},
        {'id': 'w_st_b2_07', 'en': 'supervision', 'ar': 'إشراف', 'phonetic': '/ˌsuː.pəˈvɪʒ.ən/', 'example': 'Supervision meetings happen every two weeks.'},
        {'id': 'w_st_b2_08', 'en': 'academic integrity', 'ar': 'النزاهة الأكاديمية', 'phonetic': '/ˌæk.əˈdem.ɪk ɪnˈteɡ.rə.ti/', 'example': 'Academic integrity rules ban copying without a reference.'},
      ],
      phrases: [
        {'en': 'Could you paraphrase that in simpler words?', 'ar': 'هل يمكنك إعادة صياغة ذلك بكلمات أبسط؟'},
        {'en': 'My main argument is that practice matters most.', 'ar': 'حجتي الرئيسية أن التدريب هو الأهم.'},
        {'en': 'I agree with the data, but I read it differently.', 'ar': 'أوافق على البيانات، لكني أقرؤها بشكل مختلف.'},
        {'en': 'I will add the citation before the deadline.', 'ar': 'سأضيف المرجع قبل الموعد النهائي.'},
      ],
      dialogue: [
        {'speaker': 'Student', 'en': 'Could I ask about the literature review?', 'ar': 'هل يمكنني السؤال عن مراجعة الأدبيات؟'},
        {'speaker': 'Tutor', 'en': 'Of course. What is your main argument?', 'ar': 'بالتأكيد. ما حجتك الرئيسية؟'},
        {'speaker': 'Student', 'en': 'That spaced repetition beats cramming.', 'ar': 'أن المراجعة المتباعدة أفضل من الحفظ المكثف.'},
        {'speaker': 'Tutor', 'en': 'Good thesis. Do you have citations for each claim?', 'ar': 'أطروحة جيدة. هل لديك مراجع لكل ادعاء؟'},
        {'speaker': 'Student', 'en': 'Not yet, but I will add them in the next draft.', 'ar': 'ليس بعد، لكن سأضيفها في المسودة القادمة.'},
        {'speaker': 'Tutor', 'en': 'Fine. Send it by Friday and I will give feedback.', 'ar': 'جيد. أرسلها بحلول الجمعة وسأعطيك ملاحظات.'},
        {'speaker': 'Student', 'en': 'Which journals should I prioritise?', 'ar': 'أشمن مجلات خاصني نعطيها الأولوية؟'},
        {'speaker': 'Tutor', 'en': 'Peer reviewed ones from the last five years, and two classic studies.', 'ar': 'اللي مراجعين من الخمس سنين الأخيرة، وجوج دراسات كلاسيكية.'},
        {'speaker': 'Student', 'en': 'How many citations is enough for this length?', 'ar': 'شحال من مرجع كافي لهاد الطول؟'},
        {'speaker': 'Tutor', 'en': 'Around twenty five, and never cite a source you have not read.', 'ar': 'حوالي خمسة وعشرين، وعمرك ما تستشهد بمصدر ما قريتيهش.'},
        {'speaker': 'Student', 'en': 'Understood. I will send the outline next week.', 'ar': 'مفهوم. غادي نصيفط الخطة الأسبوع الجاي.'},
        {'speaker': 'Tutor', 'en': 'Good. Book a slot with me before the deadline.', 'ar': 'مزيان. حجز موعد معايا قبل آخر أجل.'},
      ],
      exercises: [
        {
          'question': 'What is plagiarism?',
          'options': ['Using someone\'s words without citation', 'Writing a draft', 'Reading a seminar paper', 'Asking for feedback'],
          'correctIndex': 0,
          'explanation': 'plagiarism = استخدام كلام الآخرين بلا مرجع.'
        },
        {
          'question': 'What does paraphrase mean?',
          'options': ['Say the same idea in your own words', 'Copy exactly', 'Translate word for word', 'Delete a paragraph'],
          'correctIndex': 0,
          'explanation': 'paraphrase = إعادة صياغة الفكرة بكلماتك.'
        },
      ],
      usageNotesAr: [
        '"peer-reviewed" = مراجع من مختصين.',
        '"statistical power" = القوة الإحصائية ديال الدراسة.',
      ],
      commonMistakes: [
        {'wrong': 'The study results shows a difference.', 'right': 'The study results show a difference.', 'whyAr': 'الجمع كياخد فعل بلا "s".'},
        {'wrong': 'I have wrote the outline.', 'right': 'I have written the outline.', 'whyAr': 'اسم المفعول: written.'},
      ],
    ),

    const CurriculumLessonData(
      id: 'lsn_rs_b2',
      topicKey: 'restaurant',
      topicNameAr: 'المطاعم وتناول الطعام',
      topicNameEn: 'Restaurant & Dining',
      lessonNumber: 4,
      cefrLevel: 'B2',
      titleAr: 'المطعم: الشكوى المهذبة والتقييم',
      titleEn: 'Restaurant: Polite Complaints and Reviews',
      summaryAr: 'تقديم شكوى بلباقة، طلب التعديل أو الاستبدال، تقسيم الفاتورة، وكتابة تقييم عادل.',
      objectiveAr: 'هدف الدرس: بعد هذا الدرس تقدر تقدم شكوى مهذبة في مطعم وتطلب حلاً وتكتب تقييماً عادلاً بالإنجليزية.',
      vocabulary: [
        {'id': 'w_rs_b2_01', 'en': 'undercooked', 'ar': 'غير مطهو جيداً', 'phonetic': '/ˌʌn.dəˈkʊkt/', 'example': 'The chicken is undercooked in the middle.'},
        {'id': 'w_rs_b2_02', 'en': 'walk-in', 'ar': 'زبون بلا حجز', 'phonetic': '/ˈwɔːk.ɪn/', 'example': 'We keep two tables for walk-ins on Friday.'},
        {'id': 'w_rs_b2_03', 'en': 'dietary requirement', 'ar': 'متطلب غذائي', 'phonetic': '/ˈdaɪ.ə.tər.i rɪˈkwaɪə.mənt/', 'example': 'Do you have a vegetarian option for a dietary requirement?'},
        {'id': 'w_rs_b2_04', 'en': 'itemised bill', 'ar': 'فاتورة مفصلة', 'phonetic': '/ˈaɪ.tə.maɪzd bɪl/', 'example': 'Please bring an itemised bill, not a total.'},
        {'id': 'w_rs_b2_05', 'en': 'recommendation', 'ar': 'توصية', 'phonetic': '/ˌrek.ə.menˈdeɪ.ʃən/', 'example': 'What is your recommendation tonight?'},
        {'id': 'w_rs_b2_06', 'en': 'apology', 'ar': 'اعتذار', 'phonetic': '/əˈpɒl.ə.dʒi/', 'example': 'A short apology from the manager fixed the evening.'},
        {'id': 'w_rs_b2_07', 'en': 'replacement meal', 'ar': 'وجبة بديلة', 'phonetic': '/rɪˈpleɪs.mənt miːl/', 'example': 'The kitchen sent a replacement meal within ten minutes.'},
        {'id': 'w_rs_b2_08', 'en': 'cutlery', 'ar': 'أدوات المائدة', 'phonetic': '/ˈkʌt.lər.i/', 'example': 'Could we have clean cutlery, please?'},
      ],
      phrases: [
        {'en': 'Excuse me, I think there has been a mistake with my order.', 'ar': 'عذراً، أظن أنه حدث خطأ في طلبي.'},
        {'en': 'Would it be possible to replace this dish?', 'ar': 'هل يمكن استبدال هذا الطبق؟'},
        {'en': 'Everything else was excellent, thank you.', 'ar': 'كل شيء آخر كان ممتازاً، شكراً لكم.'},
        {'en': 'Could we split the bill, please?', 'ar': 'هل يمكن تقسيم الفاتورة من فضلكم؟'},
      ],
      dialogue: [
        {'speaker': 'Guest', 'en': 'Excuse me, I think there has been a mistake.', 'ar': 'عذراً، أظن أنه حدث خطأ.'},
        {'speaker': 'Waiter', 'en': 'I am sorry. What seems to be the problem?', 'ar': 'أنا آسف. ما المشكلة؟'},
        {'speaker': 'Guest', 'en': 'The soup is cold and the bread is undercooked.', 'ar': 'الشوربة باردة والخبز غير مطهو جيداً.'},
        {'speaker': 'Waiter', 'en': 'I apologise. Would you like me to replace it?', 'ar': 'أعتذر. هل تريد أن أستبدله؟'},
        {'speaker': 'Guest', 'en': 'Yes, please. Everything else was excellent.', 'ar': 'نعم من فضلك. كل شيء آخر كان ممتازاً.'},
        {'speaker': 'Waiter', 'en': 'Of course. The dessert will be complimentary.', 'ar': 'بالتأكيد. الحلوى ستكون مجانية.'},
        {'speaker': 'Guest', 'en': 'Could you also check the drinks order?', 'ar': 'واش يمكن تراجع حتى طلب المشروبات؟'},
        {'speaker': 'Waiter', 'en': 'Of course, the lemonade was missed. I will bring it now.', 'ar': 'بالتأكيد، الليمونادة تسنات. غادي نجيبها دابا.'},
        {'speaker': 'Guest', 'en': 'Could the bill be corrected as well?', 'ar': 'واش يمكن تصحح الفاكتورة حتى هي؟'},
        {'speaker': 'Waiter', 'en': 'I will remove the soup from the bill and print a new one.', 'ar': 'غادي نحيد الشوربة من الفاكتورة ونطبع وحدة جديدة.'},
        {'speaker': 'Guest', 'en': 'That is fair. We will come back next week.', 'ar': 'هادا معقول. غادي نرجعو الأسبوع الجاي.'},
        {'speaker': 'Waiter', 'en': 'Thank you for your patience, and again, my apologies.', 'ar': 'شكراً على صبركم، ومرة أخرى، المعذرة.'},
      ],
      exercises: [
        {
          'question': 'What is the polite way to complain in a restaurant?',
          'options': ['Excuse me, I think there has been a mistake with my order', 'This food is terrible', 'Bring me the manager now', 'I am not paying'],
          'correctIndex': 0,
          'explanation': 'اللباقة: «عذراً، أظن أن هناك خطأ في طلبي».'
        },
        {
          'question': 'What does complimentary mean on a bill?',
          'options': ['Free of charge', 'Very expensive', 'Half price', 'Not included'],
          'correctIndex': 0,
          'explanation': 'complimentary = مجاني من المطعم.'
        },
      ],
      usageNotesAr: [
        '"complimentary" = مجاني من المطعم، "compulsory" = إجباري.',
        '"undercooked" = ماشي مطهو مزيان، "overcooked" = مطهو بزاف.',
      ],
      commonMistakes: [
        {'wrong': 'I want that you change the soup.', 'right': 'I would like you to change the soup.', 'whyAr': 'البنية: would like + someone + to.'},
        {'wrong': 'The bread is not enough cooked.', 'right': 'The bread is undercooked.', 'whyAr': 'الكلمة الوحدة كافية.'},
      ],
    ),

    const CurriculumLessonData(
      id: 'lsn_ht_b2',
      topicKey: 'hotel',
      topicNameAr: 'الفنادق والإقامة',
      topicNameEn: 'Hotel & Accommodation',
      lessonNumber: 4,
      cefrLevel: 'B2',
      titleAr: 'الفندق: تعديل الحجز والشكوى والتعويض',
      titleEn: 'Hotel: Changes, Complaints and Compensation',
      summaryAr: 'طلب تغيير الحجز، الإبلاغ عن مشكلة في الغرفة، والمطالبة بتعويض مناسب.',
      objectiveAr: 'هدف الدرس: بعد هذا الدرس تقدر تطلب تعديل حجز وتشرح مشكلة في الغرفة وتتفاوض على تعويض.',
      vocabulary: [
        {'id': 'w_ht_b2_01', 'en': 'adjoining room', 'ar': 'غرفة مجاورة', 'phonetic': '/əˈdʒɔɪ.nɪŋ ruːm/', 'example': 'We asked for an adjoining room for the children.'},
        {'id': 'w_ht_b2_02', 'en': 'late checkout', 'ar': 'مغادرة متأخرة', 'phonetic': '/leɪt ˈtʃek.aʊt/', 'example': 'Could we have a late checkout at two?'},
        {'id': 'w_ht_b2_03', 'en': 'turn-down service', 'ar': 'تهيئة الغرفة مساءً', 'phonetic': '/ˈtɜːn daʊn ˈsɜː.vɪs/', 'example': 'Turn-down service starts at seven in the evening.'},
        {'id': 'w_ht_b2_04', 'en': 'deposit', 'ar': 'عربون / تأمين', 'phonetic': '/dɪˈpɒz.ɪt/', 'example': 'The deposit is returned at checkout.'},
        {'id': 'w_ht_b2_05', 'en': 'vacancy', 'ar': 'غرفة متاحة', 'phonetic': '/ˈveɪ.kən.si/', 'example': 'There was no vacancy that night.'},
        {'id': 'w_ht_b2_06', 'en': 'gym access', 'ar': 'الوصول للجيم', 'phonetic': '/dʒɪm ˈæk.ses/', 'example': 'Gym access is included in the room rate.'},
        {'id': 'w_ht_b2_07', 'en': 'penalty charge', 'ar': 'غرامة', 'phonetic': '/ˈpen.əl.ti tʃɑːdʒ/', 'example': 'A penalty charge applies if you leave without notice.'},
        {'id': 'w_ht_b2_08', 'en': 'noise complaint', 'ar': 'شكوى من الضجيج', 'phonetic': '/nɔɪz kəmˈpleɪnt/', 'example': 'I made a noise complaint at midnight.'},
      ],
      phrases: [
        {'en': 'The room does not match what we booked.', 'ar': 'الغرفة لا تطابق ما حجزناه.'},
        {'en': 'Could you move us to a quieter room?', 'ar': 'هل يمكنكم نقلنا إلى غرفة أهدأ؟'},
        {'en': 'I would like to speak to the manager about this.', 'ar': 'أريد التحدث مع المدير بخصوص هذا.'},
        {'en': 'A partial refund would be fair in this case.', 'ar': 'استرجاع جزئي سيكون عادلاً في هذه الحالة.'},
      ],
      dialogue: [
        {'speaker': 'Guest', 'en': 'The room does not match what we booked.', 'ar': 'الغرفة لا تطابق ما حجزناه.'},
        {'speaker': 'Receptionist', 'en': 'I am very sorry. Let me check the reservation.', 'ar': 'أنا آسف جداً. دعني أتحقق من الحجز.'},
        {'speaker': 'Guest', 'en': 'There is also constant noise from the street.', 'ar': 'هناك أيضاً ضجيج مستمر من الشارع.'},
        {'speaker': 'Receptionist', 'en': 'I can move you to a quieter room on the fifth floor.', 'ar': 'أستطيع نقلکم إلى غرفة أهدأ في الطابق الخامس.'},
        {'speaker': 'Guest', 'en': 'That helps, but I would like a partial refund too.', 'ar': 'هذا يساعد، لكني أريد استرجاعاً جزئياً أيضاً.'},
        {'speaker': 'Receptionist', 'en': 'I will ask the manager and confirm by email.', 'ar': 'سأسأل المدير وأؤكد بالبريد الإلكتروني.'},
        {'speaker': 'Guest', 'en': 'How long will the room change take?', 'ar': 'شحال غادي ياخد تبديل الغرفة؟'},
        {'speaker': 'Receptionist', 'en': 'Housekeeping will prepare it in twenty minutes, and we will help with the luggage.', 'ar': 'التنظيف غادي يجهزها فعشرين دقيقة، وغادي نعاونوكم فالحقائب.'},
        {'speaker': 'Guest', 'en': 'Please also note the noise in our booking record.', 'ar': 'سجل الضجيج حتى هو فملف الحجز ديالنا.'},
        {'speaker': 'Receptionist', 'en': 'It is noted, and the manager will reply before noon tomorrow.', 'ar': 'تسجل، والمدير غادي يجاوب قبل النص نهار غدا.'},
        {'speaker': 'Guest', 'en': 'Thank you. Could we have a late checkout as well?', 'ar': 'شكراً. وواش نقدرو ناخدو خروج متأخر حتى هو؟'},
        {'speaker': 'Receptionist', 'en': 'Until two in the afternoon, at no extra charge.', 'ar': 'حتى الجوج فالعشية، بلا أي زيادة.'},
      ],
      exercises: [
        {
          'question': 'Which word means a room is available?',
          'options': ['Vacancy', 'Deposit', 'Upgrade', 'Amenity'],
          'correctIndex': 0,
          'explanation': 'vacancy = غرفة متاحة.'
        },
        {
          'question': 'What is a late checkout?',
          'options': ['Leaving the room later than the standard time', 'Arriving late', 'Paying later', 'Booking again'],
          'correctIndex': 0,
          'explanation': 'late checkout = مغادرة متأخرة.'
        },
      ],
      usageNotesAr: [
        '"partial refund" = استرجاع جزئي.',
        '"housekeeping" = التنظيف والخدمات الداخلية.',
      ],
      commonMistakes: [
        {'wrong': 'I would like a room more quiet.', 'right': 'I would like a quieter room.', 'whyAr': 'الصفة قبل الاسم.'},
        {'wrong': 'The noise is from the street constantly.', 'right': 'The noise from the street is constant.', 'whyAr': 'ترتيب الجملة.'},
      ],
    ),

    const CurriculumLessonData(
      id: 'lsn_sh_b2',
      topicKey: 'shopping',
      topicNameAr: 'التسوق والمتاجر',
      topicNameEn: 'Shopping & Stores',
      lessonNumber: 4,
      cefrLevel: 'B2',
      titleAr: 'التسوق: الإرجاع والضمان والمقارنة',
      titleEn: 'Shopping: Returns, Warranty and Comparing',
      summaryAr: 'إرجاع منتج معيب، السؤال عن الضمان، ومقارنة سعر وميزات منتجين.',
      objectiveAr: 'هدف الدرس: بعد هذا الدرس تقدر ترجع منتجاً معيباً وتسأل عن الضمان وتقارن بين منتجين بالإنجليزية.',
      vocabulary: [
        {'id': 'w_sh_b2_01', 'en': 'repair service', 'ar': 'خدمة الإصلاح', 'phonetic': '/rɪˈpeə ˈsɜː.vɪs/', 'example': 'The repair service is free inside the first year.'},
        {'id': 'w_sh_b2_02', 'en': 'credit note', 'ar': 'إشعار رصيد', 'phonetic': '/ˈkred.ɪt nəʊt/', 'example': 'They gave me a credit note instead of cash.'},
        {'id': 'w_sh_b2_03', 'en': 'defective', 'ar': 'معيب', 'phonetic': '/dɪˈfek.tɪv/', 'example': 'The charger was defective out of the box.'},
        {'id': 'w_sh_b2_04', 'en': 'terms of sale', 'ar': 'شروط البيع', 'phonetic': '/tɜːmz əv seɪl/', 'example': 'The terms of sale are printed on the receipt.'},
        {'id': 'w_sh_b2_05', 'en': 'clearance', 'ar': 'تصفية', 'phonetic': '/ˈklɪə.rəns/', 'example': 'The clearance rail is at the back of the shop.'},
        {'id': 'w_sh_b2_06', 'en': 'stock check', 'ar': 'جرد المخزون', 'phonetic': '/stɒk tʃek/', 'example': 'The assistant did a stock check in the back.'},
        {'id': 'w_sh_b2_07', 'en': 'purchase', 'ar': 'عملية شراء', 'phonetic': '/ˈpɜː.tʃəs/', 'example': 'Keep the receipt as proof of purchase.'},
        {'id': 'w_sh_b2_08', 'en': 'counter', 'ar': 'المنضدة / الكاشير', 'phonetic': '/ˈkaʊn.tər/', 'example': 'Please ask at the customer service counter.'},
      ],
      phrases: [
        {'en': 'I would like to return this item, please.', 'ar': 'أريد إرجاع هذا المنتج من فضلك.'},
        {'en': 'Is it still under warranty?', 'ar': 'هل ما زال تحت الضمان؟'},
        {'en': 'Could you check whether it is in stock?', 'ar': 'هل يمكنك التحقق من توفره في المخزون؟'},
        {'en': 'I would prefer an exchange rather than a refund.', 'ar': 'أفضل الاستبدال بدل استرجاع المال.'},
      ],
      dialogue: [
        {'speaker': 'Customer', 'en': 'I would like to return this charger.', 'ar': 'أريد إرجاع هذا الشاحن.'},
        {'speaker': 'Assistant', 'en': 'Certainly. Is it defective?', 'ar': 'بالتأكيد. هل هو معيب؟'},
        {'speaker': 'Customer', 'en': 'Yes, it stopped working after two days.', 'ar': 'نعم، توقف عن العمل بعد يومين.'},
        {'speaker': 'Assistant', 'en': 'Do you have proof of purchase?', 'ar': 'هل لديك إثبات الشراء؟'},
        {'speaker': 'Customer', 'en': 'Here is the receipt. Is it still under warranty?', 'ar': 'هذه الفاتورة. هل ما زال تحت الضمان؟'},
        {'speaker': 'Assistant', 'en': 'Yes. Would you like an exchange or a refund?', 'ar': 'نعم. تريد استبدالاً أم استرجاع المال؟'},
        {'speaker': 'Customer', 'en': 'Can I get a refund to my card instead?', 'ar': 'واش نقدر ناخد الاسترجاع للكارت ديالي عوض؟'},
        {'speaker': 'Assistant', 'en': 'Yes, it takes three to five working days to appear.', 'ar': 'إيه، كياخد من ثلاثة لخمسة أيام خدمة باش يبان.'},
        {'speaker': 'Customer', 'en': 'Do I need to keep the packaging?', 'ar': 'واش خاصني نخلي التغليف؟'},
        {'speaker': 'Assistant', 'en': 'Not for a faulty item, but bring the cable and the box if you have them.', 'ar': 'ماشي لقطعة معيبة، ولكن جيب الكابل والعلبة إلا كانو عندك.'},
        {'speaker': 'Customer', 'en': 'I have both. Thank you for the help.', 'ar': 'عندي الجوج. شكراً على المساعدة.'},
        {'speaker': 'Assistant', 'en': 'My pleasure. Here is your return receipt.', 'ar': 'بكل سرور. ها هي فاكتورة الإرجاع ديالك.'},
      ],
      exercises: [
        {
          'question': 'What proves you bought the item?',
          'options': ['The receipt', 'The warranty', 'The counter', 'The discount'],
          'correctIndex': 0,
          'explanation': 'الفاتورة هي إثبات الشراء.'
        },
        {
          'question': 'What does defective mean?',
          'options': ['Faulty / not working properly', 'Cheap', 'Popular', 'Out of stock'],
          'correctIndex': 0,
          'explanation': 'defective = معيب ولا يعمل جيداً.'
        },
      ],
      usageNotesAr: [
        '"proof of purchase" = إثبات الشراء.',
        '"working days" = أيام العمل (بلا السبت والأحد).',
      ],
      commonMistakes: [
        {'wrong': 'It stopped to work.', 'right': 'It stopped working.', 'whyAr': 'بعد "stop" الفعل بـing.'},
        {'wrong': 'I will return it back.', 'right': 'I will return it.', 'whyAr': '"return" كافية بلا "back".'},
      ],
    ),

    const CurriculumLessonData(
      id: 'lsn_hl_b2',
      topicKey: 'health',
      topicNameAr: 'الصحة والعيادة',
      topicNameEn: 'Health & Fitness',
      lessonNumber: 4,
      cefrLevel: 'B2',
      titleAr: 'العيادة: وصف الأعراض ومناقشة الخيارات',
      titleEn: 'Clinic: Describing Symptoms and Discussing Options',
      summaryAr: 'وصف الأعراض بدقة، السؤال عن الدواء وآثاره الجانبية، وطلب موعد متابعة.',
      objectiveAr: 'هدف الدرس: بعد هذا الدرس تقدر تصف أعراضك للطبيب وتسأل عن الدواء وآثاره الجانبية بلا ارتباك.',
      vocabulary: [
        {'id': 'w_hl_b2_01', 'en': 'vital signs', 'ar': 'العلامات الحيوية', 'phonetic': '/ˈvaɪ.təl saɪnz/', 'example': 'The nurse recorded his vital signs twice.'},
        {'id': 'w_hl_b2_02', 'en': 'generic medicine', 'ar': 'دواء جنيس', 'phonetic': '/dʒəˈner.ɪk ˈmed.ɪ.sən/', 'example': 'The generic medicine costs half the price.'},
        {'id': 'w_hl_b2_03', 'en': 'side effect', 'ar': 'أثر جانبي', 'phonetic': '/saɪd ɪˈfekt/', 'example': 'Drowsiness is a common side effect.'},
        {'id': 'w_hl_b2_04', 'en': 'referral', 'ar': 'إحالة لطبيب مختص', 'phonetic': '/rɪˈfɜː.rəl/', 'example': 'She wrote a referral to a cardiologist.'},
        {'id': 'w_hl_b2_05', 'en': 'dosage', 'ar': 'جرعة الدواء', 'phonetic': '/ˈdəʊ.sɪdʒ/', 'example': 'Follow the dosage on the label.'},
        {'id': 'w_hl_b2_06', 'en': 'asthma', 'ar': 'الربو', 'phonetic': '/ˈæs.mə/', 'example': 'His asthma gets worse in cold weather.'},
        {'id': 'w_hl_b2_07', 'en': 'follow-up', 'ar': 'موعد متابعة', 'phonetic': '/ˈfɒl.əʊ.ʌp/', 'example': 'We booked a follow-up next week.'},
        {'id': 'w_hl_b2_08', 'en': 'check-up', 'ar': 'فحص دوري', 'phonetic': '/ˈtʃek.ʌp/', 'example': 'I have a yearly check-up.'},
      ],
      phrases: [
        {'en': 'I have had a headache for three days.', 'ar': 'أعاني من صداع منذ ثلاثة أيام.'},
        {'en': 'Are there any side effects I should know about?', 'ar': 'هل هناك آثار جانبية يجب أن أعرفها؟'},
        {'en': 'Could I have a follow-up appointment, please?', 'ar': 'هل يمكنني الحصول على موعد متابعة من فضلك؟'},
        {'en': 'I am allergic to penicillin.', 'ar': 'لدي حساسية من البنسلين.'},
      ],
      dialogue: [
        {'speaker': 'Doctor', 'en': 'What brings you in today?', 'ar': 'ما سبب زيارتك اليوم؟'},
        {'speaker': 'Patient', 'en': 'I have had a sore throat and a fever for three days.', 'ar': 'أعاني من التهاب في الحلق وحمى منذ ثلاثة أيام.'},
        {'speaker': 'Doctor', 'en': 'Any other symptom, such as a cough?', 'ar': 'هل هناك عرض آخر مثل الكحة؟'},
        {'speaker': 'Patient', 'en': 'A dry cough at night. I am also allergic to penicillin.', 'ar': 'كحة جافة في الليل. ولدي أيضاً حساسية من البنسلين.'},
        {'speaker': 'Doctor', 'en': 'Noted. I will prescribe something else.', 'ar': 'تم التسجيل. سأصف لك دواءً آخر.'},
        {'speaker': 'Patient', 'en': 'Thank you. Are there any side effects?', 'ar': 'شكراً. هل هناك آثار جانبية؟'},
        {'speaker': 'Patient', 'en': 'How often should I take it?', 'ar': 'كل شحال خاصني ناخدو؟'},
        {'speaker': 'Doctor', 'en': 'Three times a day after meals, for seven days, and finish the course.', 'ar': 'ثلاث مرات فالنهار بعد الماكلة، لمدة سبعة أيام، وسالي الكورس.'},
        {'speaker': 'Patient', 'en': 'Can I take it with my blood pressure medicine?', 'ar': 'واش نقدر ناخدو مع دوا الضغط ديالي؟'},
        {'speaker': 'Doctor', 'en': 'Yes, but leave two hours between them.', 'ar': 'إيه، ولكن خلي ساعتين بيناتهم.'},
        {'speaker': 'Patient', 'en': 'When should I come back if it does not improve?', 'ar': 'فوقاش نرجع إلا ما تحسنتش؟'},
        {'speaker': 'Doctor', 'en': 'In five days, or sooner if the fever rises.', 'ar': 'فخمسة أيام، ولا بكري إلا طلعات الحرارة.'},
      ],
      exercises: [
        {
          'question': 'What is a side effect?',
          'options': ['An unwanted effect of a medicine', 'A type of test', 'A hospital room', 'A medical bill'],
          'correctIndex': 0,
          'explanation': 'side effect = أثر جانبي للدواء.'
        },
        {
          'question': 'Which word means an allergy?',
          'options': ['Allergy', 'Dosage', 'Referral', 'Symptom'],
          'correctIndex': 0,
          'explanation': 'allergy = حساسية.'
        },
      ],
      usageNotesAr: [
        '"side effects" = الآثار الجانبية.',
        '"leave two hours between them" = خلي ساعتين بين الدوا والدوا.',
      ],
      commonMistakes: [
        {'wrong': 'You must to take it three times a day.', 'right': 'You must take it three times a day.', 'whyAr': 'بعد "must" الفعل بلا "to".'},
        {'wrong': 'I have pain in my throat since three days.', 'right': 'I have had a sore throat for three days.', 'whyAr': 'المدة مع "for" والزمن التام.'},
      ],
    ),

    const CurriculumLessonData(
      id: 'lsn_dl_b2',
      topicKey: 'daily_life',
      topicNameAr: 'الحياة اليومية',
      topicNameEn: 'Daily Life & Routines',
      lessonNumber: 4,
      cefrLevel: 'B2',
      titleAr: 'الحياة اليومية: التخطيط والمصاريف وحل المشاكل',
      titleEn: 'Daily Life: Planning, Budget and Problems',
      summaryAr: 'تنظيم المهام اليومية، مناقشة المصاريف، والتعامل مع مشكلة في السكن أو الفواتير.',
      objectiveAr: 'هدف الدرس: بعد هذا الدرس تقدر تخطط أسبوعك وتناقش مصاريفك وتشرح مشكلة في السكن بالإنجليزية.',
      vocabulary: [
        {'id': 'w_dl_b2_01', 'en': 'tidying up', 'ar': 'الترتيب والتنظيف', 'phonetic': '/ˈtaɪ.di ɪŋ ʌp/', 'example': 'Tidying up takes twenty minutes on Saturdays.'},
        {'id': 'w_dl_b2_02', 'en': 'peak time', 'ar': 'وقت الذروة', 'phonetic': '/piːk taɪm/', 'example': 'Travelling at peak time doubles the journey.'},
        {'id': 'w_dl_b2_03', 'en': 'errand', 'ar': 'مهمة قصيرة خارج البيت', 'phonetic': '/ˈer.ənd/', 'example': 'I have a few errands to run downtown.'},
        {'id': 'w_dl_b2_04', 'en': 'overdue', 'ar': 'متأخر عن الموعد', 'phonetic': '/ˌəʊ.vəˈdjuː/', 'example': 'The electricity bill is overdue.'},
        {'id': 'w_dl_b2_05', 'en': 'landlord', 'ar': 'صاحب الملك', 'phonetic': '/ˈlænd.lɔːd/', 'example': 'I called the landlord about the leak.'},
        {'id': 'w_dl_b2_06', 'en': 'utility bill', 'ar': 'فاتورة المرافق', 'phonetic': '/juːˈtɪl.ə.ti bɪl/', 'example': 'Utility bills went up this winter.'},
        {'id': 'w_dl_b2_07', 'en': 'neighbourhood', 'ar': 'الحي', 'phonetic': '/ˈneɪ.bə.hʊd/', 'example': 'The neighbourhood is quiet and safe.'},
        {'id': 'w_dl_b2_08', 'en': 'on a tight budget', 'ar': 'بميزانية محدودة', 'phonetic': '/ɒn ə taɪt ˈbʌdʒ.ɪt/', 'example': 'We are on a tight budget this month.'},
      ],
      phrases: [
        {'en': 'I am on a tight budget this month.', 'ar': 'ميزانيتي محدودة هذا الشهر.'},
        {'en': 'Could we split the chores this week?', 'ar': 'هل يمكننا تقسيم أعمال المنزل هذا الأسبوع؟'},
        {'en': 'The bill is overdue, so I will pay it today.', 'ar': 'الفاتورة متأخرة، لذا سأدفعها اليوم.'},
        {'en': 'I need to run a few errands after work.', 'ar': 'أحتاج إنجاز بعض المهام بعد العمل.'},
      ],
      dialogue: [
        {'speaker': 'Roommate', 'en': 'We are on a tight budget this month.', 'ar': 'ميزانيتنا محدودة هذا الشهر.'},
        {'speaker': 'You', 'en': 'I know. The utility bill is already overdue.', 'ar': 'أعرف. فاتورة المرافق متأخرة أصلاً.'},
        {'speaker': 'Roommate', 'en': 'Could we split the chores and the bills?', 'ar': 'هل يمكننا تقسيم الأعمال المنزلية والفواتير؟'},
        {'speaker': 'You', 'en': 'Yes. I will pay the bill today and you take the groceries.', 'ar': 'نعم. سأدفع الفاتورة اليوم وأنت تتولى البقالة.'},
        {'speaker': 'Roommate', 'en': 'Deal. And I will call the landlord about the leak.', 'ar': 'اتفقنا. وسأتصل بصاحب الملك بخصوص التسريب.'},
        {'speaker': 'You', 'en': 'Thanks. Let us keep the rest of the month simple.', 'ar': 'شكراً. لنجعل بقية الشهر بسيطاً.'},
        {'speaker': 'You', 'en': 'Should we set a weekly budget and track it?', 'ar': 'واش نديرو ميزانية أسبوعية ونتتبعوها؟'},
        {'speaker': 'Roommate', 'en': 'Yes, and split everything fifty fifty in a shared note.', 'ar': 'إيه، ونقسمو كلشي نصف بنصف فملاحظة مشتركة.'},
        {'speaker': 'You', 'en': 'What about the deposit for the new flat?', 'ar': 'والضمانة ديال الدار الجديدة؟'},
        {'speaker': 'Roommate', 'en': 'We need one month in advance before the fifteenth.', 'ar': 'خاصنا شهر مسبق قبل الخمستاش.'},
        {'speaker': 'You', 'en': 'Then we should start saving this week.', 'ar': 'إذن خاصنا نبداو نوفرو هاد الأسبوع.'},
        {'speaker': 'Roommate', 'en': 'Agreed. I will make the shared sheet tonight.', 'ar': 'متفقين. غادي ندير الجدول المشترك الليلة.'},
      ],
      exercises: [
        {
          'question': 'What does overdue mean?',
          'options': ['Late, past the due date', 'Paid early', 'Very cheap', 'Cancelled'],
          'correctIndex': 0,
          'explanation': 'overdue = متأخر عن موعد الاستحقاق.'
        },
        {
          'question': 'Who do you call about a leak in a rented flat?',
          'options': ['The landlord', 'The post office', 'The bank', 'The school'],
          'correctIndex': 0,
          'explanation': 'landlord = صاحب الملك.'
        },
      ],
      usageNotesAr: [
        '"split fifty fifty" = تقاسمو نصف بنصف.',
        '"deposit" فالدار = الضمانة اللي كترجع.',
      ],
      commonMistakes: [
        {'wrong': 'We should share the bill between us two.', 'right': 'We should split the bill between us.', 'whyAr': '"split" هي الطبيعية.'},
        {'wrong': 'I will pay the bill until Friday.', 'right': 'I will pay the bill by Friday.', 'whyAr': '"by" = قبل ولا فهاد النهار.'},
      ],
    ),

    // ==========================================
    // 11. ADVANCED C1 LESSONS (توسيع المسار لمستوى C1)
    // ==========================================
    const CurriculumLessonData(
      id: 'lsn_tr_04',
      topicKey: 'travel',
      topicNameAr: 'السفر والسياحة',
      topicNameEn: 'Travel & Tourism',
      lessonNumber: 4,
      cefrLevel: 'C1',
      titleAr: 'السياحة المستدامة والتفاوض في الأزمات اللوجستية',
      titleEn: 'Sustainable Ecotourism & Handling Travel Disruptions',
      summaryAr: 'إدارة الأزمات المفاجئة في السفر، المطالبة بالتعويضات، ومصطلحات السياحة المستدامة لمستوى C1.',
      objectiveAr: 'هدف الدرس: بعد هذا الدرس تقدر تدير أزمة فالسفر، تطالب بالتعويض، وتناقش السياحة المستدامة بموقف واضح.',
      vocabulary: [
        {'id': 'w_tr_31', 'en': 'sustainable tourism', 'ar': 'السياحة المستدامة', 'phonetic': '/səˈsteɪ.nə.bəl ˈtʊə.rɪ.zəm/', 'example': 'Sustainable tourism protects delicate local ecosystems.'},
        {'id': 'w_tr_33', 'en': 'reimbursement', 'ar': 'استرداد النفقات المدفوعة', 'phonetic': '/ˌriː.ɪmˈbɜːs.mənt/', 'example': 'Keep receipts for full hotel reimbursement.'},
        {'id': 'w_tr_34', 'en': 'diplomatic', 'ar': 'دبلوماسي / لبق في التفاوض', 'phonetic': '/ˌdɪp.ləˈmæt.ɪk/', 'example': 'A diplomatic tone resolves disputes faster at the desk.'},
        {'id': 'w_tr_35', 'en': 'unforeseen', 'ar': 'غير متوقع / طارئ', 'phonetic': '/ˌʌn.fɔːˈsiːn/', 'example': 'The carrier cited unforeseen airspace restrictions.'},
        {'id': 'w_tr_36', 'en': 'expedite', 'ar': 'يسرّع الإجراءات', 'phonetic': '/ˈek.spə.daɪt/', 'example': 'Could you expedite my luggage tracing request?'},
        {'id': 'w_tr_37', 'en': 'carbon footprint', 'ar': 'البصمة الكربونية', 'phonetic': '/ˌkɑː.bən ˈfʊt.prɪnt/', 'example': 'Rail travel substantially reduces your carbon footprint.'},
        {'id': 'w_tr_38', 'en': 'authentic immersion', 'ar': 'انغماس ثقافي أصيل', 'phonetic': '/ɔːˈθen.tɪk ɪˈmɜː.ʃən/', 'example': 'Homestays foster authentic immersion in local traditions.'},
        {'id': 'w_cx_9225', 'en': 'eco-friendly', 'ar': 'صديق للبيئة', 'phonetic': '/ˈiːkoʊ ˈfrendli/', 'example': 'The hotel is eco-friendly. We chose an eco-friendly tour.'},
        {'id': 'w_cx_9226', 'en': 'community tourism', 'ar': 'سياحة مجتمعية', 'phonetic': '/kəˈmjuːnəti ˈtʊrɪzəm/', 'example': 'Community tourism supports local families. Community tourism keeps money in the village.'},
        {'id': 'w_cx_9227', 'en': 'offset', 'ar': 'تعويض الأثر', 'phonetic': '/ˈɔːfset/', 'example': 'Airlines let you offset your flight. We offset the carbon from our trip.'},
        {'id': 'w_cx_9228', 'en': 'local guide', 'ar': 'مرشد محلي', 'phonetic': '/ˈloʊkəl ɡaɪd/', 'example': 'A local guide knows the hidden places. Hiring a local guide helps the community.'},
      ],
      phrases: [
        {'en': 'Under passenger rights regulations, I would like to request re-routing.', 'ar': 'بموجب أنظمة حقوق المسافرين، أود طلب إعادة التوجيه على رحلة بديلة.'},
        {'en': 'Could you provide written confirmation of the delay reason?', 'ar': 'هل يمكنك تزويدي بتأكيد خطي لسبب التأخير؟'},
        {'en': 'We prioritize low-impact accommodations that benefit local communities.', 'ar': 'نحن نفضّل أماكن الإقامة الصديقة للبيئة التي تدعم المجتمع المحلي.'},
        {'en': 'Is there an alternative carrier departing earlier this evening?', 'ar': 'هل توجد شركة طيران بديلة تغادر في وقت أبكر هذا المساء؟'},
      ],
      dialogue: [
        {'speaker': 'Traveler', 'en': 'Excuse me, my connecting flight was cancelled due to technical maintenance.', 'ar': 'عفواً، أُلغيت رحلتي المتصلة بسبب صيانة فنية.'},
        {'speaker': 'Supervisor', 'en': 'I apologize for the disruption. Let me examine alternate routes immediately.', 'ar': 'أعتذر عن هذا الخلل. دعني أفحص المسارات البديلة فوراً.'},
        {'speaker': 'Traveler', 'en': 'I have an essential summit tomorrow morning; could you endorse my ticket to an earlier partner airline?', 'ar': 'لدي قمة مهمة صباح الغد؛ هل يمكنك تحويل تذكرتي إلى شركة شريكة أبكر؟'},
        {'speaker': 'Supervisor', 'en': 'Certainly. We can re-route you via Zurich departing in ninety minutes.', 'ar': 'بالتأكيد. يمكننا إعادة توجيهك عبر زيورخ بمغادرة خلال تسعين دقيقة.'},
        {'speaker': 'Traveler', 'en': 'Will meal vouchers and written documentation be issued for my expense claim?', 'ar': 'هل ستُصدر قسائم وجبات ووثيقة خطية لمطالبة النفقات؟'},
        {'speaker': 'Supervisor', 'en': 'Yes, everything has been logged and attached to your revised itinerary.', 'ar': 'نعم، تم تسجيل كل شيء وإرفاقه بخطة رحلتك المحدّثة.'},
        {'speaker': 'Traveler', 'en': 'What compensation am I entitled to under the passenger rules?', 'ar': 'شنو التعويض اللي عندي الحق فيه حسب قواعد المسافرين؟'},
        {'speaker': 'Supervisor', 'en': 'On a short flight, two hundred and fifty euros if you arrive more than three hours late.', 'ar': 'فالرحلات القصيرة، ميتين وخمسين يورو إلا وصلتي متأخر بأكثر من تلات سوايع.'},
        {'speaker': 'Traveler', 'en': 'Where do I submit the claim, and what proof is required?', 'ar': 'فين كنقدم المطالبة، وشنو الإثبات المطلوب؟'},
        {'speaker': 'Supervisor', 'en': 'Online, with the cancelled boarding pass and the receipts for meals and taxis.', 'ar': 'أونلاين، مع بطاقة الصعود الملغاة وفواتير الماكلة والطاكسيات.'},
        {'speaker': 'Traveler', 'en': 'Will my luggage follow the new route automatically?', 'ar': 'واش الحقائب غادي تتبع المسار الجديد أوتوماتيكياً؟'},
        {'speaker': 'Supervisor', 'en': 'It is tagged to the final destination, and I will confirm the transfer at the gate.', 'ar': 'متسجلة للوجهة النهائية، وغادي نأكد التحويل عند البوابة.'},
      ],
      exercises: [
        {
          'question': 'Which formal noun refers to getting back money you already spent because of a cancelled service?',
          'options': ['Reimbursement', 'Itinerary', 'Customs', 'Layover'],
          'correctIndex': 0,
          'explanation': 'Reimbursement تعني استرداد النفقات التي دفعها المسافر مسبقاً.'
        },
      ],
      usageNotesAr: [
        '"connecting flight" = رحلة موصلة، "re-route" = تبديل المسار.',
        '"compensation" = تعويض قانوني، "voucher" = قسيمة.',
      ],
      commonMistakes: [
        {'wrong': 'I am entitled of compensation.', 'right': 'I am entitled to compensation.', 'whyAr': '"entitled to".'},
        {'wrong': 'The flight was cancelled because of technical maintenance due to.', 'right': 'The flight was cancelled due to technical maintenance.', 'whyAr': 'صياغة واحدة كافية.'},
      ],
    ),

    const CurriculumLessonData(
      id: 'lsn_wk_04',
      topicKey: 'work',
      topicNameAr: 'العمل والوظيفة',
      topicNameEn: 'Work & Business',
      lessonNumber: 4,
      cefrLevel: 'C1',
      titleAr: 'المفاوضات التنفيذية وإدارة أصحاب المصلحة',
      titleEn: 'Executive Negotiations & Stakeholder Alignment',
      summaryAr: 'صياغة المقترحات الاستراتيجية، الموازنة بين التكلفة والأثر، وإدارة التوافق المهني لمستوى C1.',
      objectiveAr: 'هدف الدرس: بعد هذا الدرس تقدر تصيغ مقترح استراتيجي، توازن بين التكلفة والأثر، وتدير أصحاب المصلحة.',
      vocabulary: [
        {'id': 'w_wk_33', 'en': 'feasibility', 'ar': 'الجدوى وإمكانية التنفيذ', 'phonetic': '/ˌfiː.zəˈbɪl.ə.ti/', 'example': 'We conducted a thorough feasibility study first.'},
        {'id': 'w_wk_34', 'en': 'mitigate', 'ar': 'يخفف من حدة المخاطر', 'phonetic': '/ˈmɪt.ɪ.ɡeɪt/', 'example': 'Phased launches mitigate operational risk.'},
        {'id': 'w_wk_35', 'en': 'benchmark', 'ar': 'معيار مرجعي للقياس', 'phonetic': '/ˈbentʃ.mɑːk/', 'example': 'Industry benchmarks guide our quality standards.'},
        {'id': 'w_wk_37', 'en': 'deliverable', 'ar': 'مخرَج أو تسليم مشروعي', 'phonetic': '/dɪˈlɪv.ər.ə.bəl/', 'example': 'Every milestone ends with a measurable deliverable.'},
        {'id': 'w_wk_38', 'en': 'contingency', 'ar': 'خطة طوارئ بديلة', 'phonetic': '/kənˈtɪn.dʒən.si/', 'example': 'Always budget a ten-percent contingency reserve.'},
        {'id': 'w_cx_9229', 'en': 'mandate', 'ar': 'التفويض', 'phonetic': '/ˈmændeɪt/', 'example': 'The board gave the team a clear mandate. Our mandate is to cut costs without losing quality.'},
        {'id': 'w_cx_9230', 'en': 'due diligence', 'ar': 'التحقق المسبق', 'phonetic': '/duː ˈdɪlɪdʒəns/', 'example': 'Due diligence took three weeks. The lawyers finished due diligence before signing.'},
        {'id': 'w_cx_9231', 'en': 'risk assessment', 'ar': 'تقييم المخاطر', 'phonetic': '/rɪsk əˈsesmənt/', 'example': 'The risk assessment listed five issues. We update the risk assessment every quarter.'},
        {'id': 'w_cx_9232', 'en': 'alignment', 'ar': 'التوافق', 'phonetic': '/əˈlaɪnmənt/', 'example': 'Alignment between teams saves time. We spent the morning on alignment.'},
      ],
      phrases: [
        {'en': 'From a risk-mitigation standpoint, phased rollout is preferable.', 'ar': 'من منظور تقليل المخاطر، يُفضّل الإطلاق التدريجي.'},
        {'en': 'Where do our priorities converge on the budget allocation?', 'ar': 'أين تتقاطع أولوياتنا بشأن توزيع الميزانية؟'},
        {'en': 'Let us quantify the expected return before committing resources.', 'ar': 'لنقم بقياس العائد المتوقع كمياً قبل تخصيص الموارد.'},
        {'en': 'To bridge that gap, we could propose a quarterly review clause.', 'ar': 'لسد هذه الفجوة، يمكننا اقتراح بند للمراجعة ربع السنوية.'},
      ],
      dialogue: [
        {'speaker': 'Director', 'en': 'Thank you for presenting the expansion proposal. What is our biggest bottleneck?', 'ar': 'شكراً لعرض مقترح التوسع. ما أكبر عقبة لدينا؟'},
        {'speaker': 'Lead', 'en': 'Vendor onboarding timelines could delay Q2 deliverables unless we mitigate early.', 'ar': 'مواعيد تهيئة الموردين قد تؤخر مخرجات الربع الثاني ما لم نخفف المخاطر مبكراً.'},
        {'speaker': 'Director', 'en': 'Have you built a contingency plan if primary suppliers miss the benchmark?', 'ar': 'هل أعددتم خطة طوارئ إذا أخفق الموردون الرئيسيون في تحقيق المعيار؟'},
        {'speaker': 'Lead', 'en': 'Yes, we pre-vetted two regional backups and gained stakeholder consensus.', 'ar': 'نعم، اعتمدنا مسبقاً بديلين إقليميين وحصلنا على توافق الجهات المعنية.'},
        {'speaker': 'Director', 'en': 'That addresses my concern. What is the feasibility of starting next Monday?', 'ar': 'هذا يعالج مخاوفي. ما مدى جدوى البدء الاثنين المقبل؟'},
        {'speaker': 'Lead', 'en': 'Highly feasible, provided legal signs off on the service-level addendum today.', 'ar': 'قابل للتنفيذ بدرجة عالية، بشرط اعتماد الشؤون القانونية للملحق اليوم.'},
        {'speaker': 'Director', 'en': 'What does the contingency cost us if we activate it?', 'ar': 'شحال غادي يكلفنا الاحتياطي إلا فعلناه؟'},
        {'speaker': 'Lead', 'en': 'Around forty thousand, mostly in expedited shipping and onboarding support.', 'ar': 'حوالي أربعين ألف، الأغلب فالشحن المستعجل ودعم التهيئة.'},
        {'speaker': 'Director', 'en': 'And who owns the escalation path with the suppliers?', 'ar': 'وشكون مسؤول على مسار التصعيد مع الموردين؟'},
        {'speaker': 'Lead', 'en': 'The procurement lead, with a weekly review that I chair.', 'ar': 'مسؤول المشتريات، مع مراجعة أسبوعية كنترأسها أنا.'},
        {'speaker': 'Director', 'en': 'Approve it, but report the spend against the plan monthly.', 'ar': 'موافق، ولكن قدم تقرير المصاريف مقابل الخطة كل شهر.'},
        {'speaker': 'Lead', 'en': 'Understood. I will circulate the risk register this evening.', 'ar': 'مفهوم. غادي نوزع سجل المخاطر هاد الليلة.'},
      ],
      exercises: [
        {
          'question': 'What does "mitigate operational risk" mean in business meetings?',
          'options': ['Reduce the likelihood or impact of risks', 'Ignore safety rules', 'Double marketing spend', 'Cancel all contracts'],
          'correctIndex': 0,
          'explanation': 'Mitigate تعني التخفيف من حدة المخاطر أو آثارها المحتملة.'
        },
      ],
      usageNotesAr: [
        '"bottleneck" = نقطة اختناق، "contingency plan" = خطة طوارئ.',
        '"stakeholder" = جهة معنية، "sign off" = تعتمد رسمياً.',
      ],
      commonMistakes: [
        {'wrong': 'We must to mitigate the risk.', 'right': 'We must mitigate the risk.', 'whyAr': 'بعد "must" بلا "to".'},
        {'wrong': 'The plan needs an approval from legal.', 'right': 'The plan needs approval from legal.', 'whyAr': 'بلا "an".'},
      ],
    ),

    const CurriculumLessonData(
      id: 'lsn_tc_04',
      topicKey: 'tech',
      topicNameAr: 'التقنية والبرمجة',
      topicNameEn: 'Technology & Coding',
      lessonNumber: 4,
      cefrLevel: 'C1',
      titleAr: 'معمارية الأنظمة الموزعة والعمل دون اتصال',
      titleEn: 'Distributed Systems & Offline-First Architecture',
      summaryAr: 'مصطلحات التصميم المعماري، التزامن، وقابلية التوسع في الهندسة البرمجية المتقدمة (C1).',
      objectiveAr: 'هدف الدرس: بعد هذا الدرس تقدر تشرح معمارية نظام موزع وتناقش التزامن وقابلية التوسع والعمل بلا اتصال.',
      vocabulary: [
        {'id': 'w_tc_31', 'en': 'idempotent', 'ar': 'ثابت الأثر عند التكرار', 'phonetic': '/ˌaɪ.dɛmˈpəʊ.tənt/', 'example': 'Sync endpoints must be idempotent during retries.'},
        {'id': 'w_tc_32', 'en': 'resilience', 'ar': 'المرونة والصمود أمام الأعطال', 'phonetic': '/rɪˈzɪl.i.əns/', 'example': 'Graceful fallbacks improve system resilience.'},
        {'id': 'w_tc_33', 'en': 'concurrency', 'ar': 'التزامن ومعالجة المهام المتوازية', 'phonetic': '/kənˈkʌr.ən.si/', 'example': 'Careful locking prevents concurrency race conditions.'},
        {'id': 'w_tc_34', 'en': 'telemetry', 'ar': 'قياس الأداء التقني وتشخيصه', 'phonetic': '/təˈlem.ə.tri/', 'example': 'Minimize telemetry overhead on low-bandwidth networks.'},
        {'id': 'w_tc_35', 'en': 'schema migration', 'ar': 'ترحيل وتحديث بنية قاعدة البيانات', 'phonetic': '/ˈskiː.mə maɪˈɡreɪ.ʃən/', 'example': 'Write reversible schema migrations before releasing.'},
        {'id': 'w_tc_36', 'en': 'deterministic', 'ar': 'حتمي النتائج وقابل للتكرار', 'phonetic': '/dɪˌtɜː.mɪˈnɪs.tɪk/', 'example': 'Keep conflict resolution deterministic across clients.'},
        {'id': 'w_tc_37', 'en': 'throughput', 'ar': 'معدل الإنتاجية والمعالجة', 'phonetic': '/ˈθruː.pʊt/', 'example': 'Batch writes increased database throughput.'},
        {'id': 'w_tc_38', 'en': 'abstraction', 'ar': 'التجريد البرمجي وفصل الاعتماديات', 'phonetic': '/æbˈstræk.ʃən/', 'example': 'Clean abstractions make platform plugins testable.'},
        {'id': 'w_cx_9233', 'en': 'sharding', 'ar': 'تقسيم البيانات', 'phonetic': '/ˈʃɑːrdɪŋ/', 'example': 'Sharding splits the data across servers. Sharding helped us handle more traffic.'},
        {'id': 'w_cx_9234', 'en': 'failover', 'ar': 'التحويل عند العطل', 'phonetic': '/ˈfeɪloʊvər/', 'example': 'Failover kept the service online. Test the failover before you need it.'},
        {'id': 'w_cx_9235', 'en': 'replication', 'ar': 'النسخ المتعدد', 'phonetic': '/ˌreplɪˈkeɪʃən/', 'example': 'Replication copies data to a second region. Replication adds a little latency.'},
        {'id': 'w_cx_9236', 'en': 'observability', 'ar': 'قابلية المراقبة', 'phonetic': '/əbˌzɜːrvəˈbɪləti/', 'example': 'Observability shows what the system is doing. Good observability shortens debugging.'},
      ],
      phrases: [
        {'en': 'Local storage remains the single source of truth while offline.', 'ar': 'يبقى التخزين المحلي المرجع الأساسي الموثوق أثناء انقطاع الاتصال.'},
        {'en': 'We decoupled the speech adapter so unit tests run deterministically.', 'ar': 'فصلنا محوّل الكلام برمجياً لتعمل اختبارات الوحدة بثبات كامل.'},
        {'en': 'Ensure backward compatibility across schema version upgrades.', 'ar': 'تأكد من التوافق الرجعي عند ترقية إصدارات قاعدة البيانات.'},
        {'en': 'Avoid blocking the main UI isolate during heavy parsing.', 'ar': 'تجنب حجب خيط الواجهة الرئيسي أثناء التحليل الثقيل.'},
      ],
      dialogue: [
        {'speaker': 'Architect', 'en': 'How does the sync engine handle intermittent connectivity?', 'ar': 'كيف يتعامل محرك المزامنة مع تقطع الاتصال؟'},
        {'speaker': 'Engineer', 'en': 'Mutations queue locally first, and every cloud replay is strictly idempotent.', 'ar': 'تُصف التعديلات محلياً أولاً، وكل إعادة إرسال للسحابة تكون ثابتة الأثر.'},
        {'speaker': 'Architect', 'en': 'And what happens if two devices modify the same learning streak?', 'ar': 'وماذا يحدث إذا عدّل جهازان سجل التقدم نفسه؟'},
        {'speaker': 'Engineer', 'en': 'Our deterministic resolver keeps the highest cumulative value and latest timestamp.', 'ar': 'المحلل الحتمي لدينا يحتفظ بأعلى قيمة تراكمية وأحدث طابع زمني.'},
        {'speaker': 'Architect', 'en': 'Solid design. Did you verify v3 database schema migration under existing profiles?', 'ar': 'تصميم متين. هل تحققت من ترحيل قاعدة البيانات v3 مع الحسابات القائمة؟'},
        {'speaker': 'Engineer', 'en': 'Yes, automated tests confirm zero data loss during upgrades.', 'ar': 'نعم، تؤكد الاختبارات المؤتمتة عدم فقدان أي بيانات عند الترقية.'},
        {'speaker': 'Architect', 'en': 'What latency do we add on a cold start with a full outbox?', 'ar': 'شحال من تأخير كنزيدو فالبداية الباردة مع outbox عامر؟'},
        {'speaker': 'Engineer', 'en': 'Under two hundred milliseconds, because the replay runs in batches of fifty.', 'ar': 'أقل من ميتين ميلي ثانية، حيت الإعادة كتمشي على دفعات ديال خمسين.'},
        {'speaker': 'Architect', 'en': 'How do we observe failures in production?', 'ar': 'كيفاش كنراقبو الأخطاء فالإنتاج؟'},
        {'speaker': 'Engineer', 'en': 'Each retry emits a metric, and three failures in a row raise an alert.', 'ar': 'كل إعادة كتصدر مقياس، وثلاث إخفاقات متتالية كتطلق تنبيه.'},
        {'speaker': 'Architect', 'en': 'Is the schema migration reversible?', 'ar': 'واش الهجرة ديال المخطط قابلة للرجوع؟'},
        {'speaker': 'Engineer', 'en': 'Yes, every migration ships with a rollback script tested on a snapshot.', 'ar': 'إيه، كل هجرة كتجي مع سكريبت رجوع مجرب على نسخة احتياطية.'},
      ],
      exercises: [
        {
          'question': 'Why should cloud sync endpoints be idempotent?',
          'options': ['Retrying the same request safely avoids duplicate mutations', 'It deletes local caches automatically', 'It disables HTTPS', 'It increases battery drain'],
          'correctIndex': 0,
          'explanation': 'Idempotent تعني أن تكرار الطلب الشبكي نفسه لا يسبب تكراراً أو تلفاً في البيانات.'
        },
      ],
      usageNotesAr: [
        '"intermittent connectivity" = اتصال كيتقطع.',
        '"deterministic" = نفس المدخل كيعطي نفس النتيجة.',
      ],
      commonMistakes: [
        {'wrong': 'The system is dependant of the network.', 'right': 'The system depends on the network.', 'whyAr': 'الفعل "depend on".'},
        {'wrong': 'We tested the migration, it works fine.', 'right': 'We tested the migration and it worked fine.', 'whyAr': 'ربط الجملتين بـ"and".'},
      ],
    ),

    const CurriculumLessonData(
      id: 'lsn_st_04',
      topicKey: 'study',
      topicNameAr: 'الدراسة والتعليم',
      topicNameEn: 'Education & Study',
      lessonNumber: 4,
      cefrLevel: 'C1',
      titleAr: 'التحليل النقدي والمنهجية البحثية الأكاديمية',
      titleEn: 'Critical Synthesis & Academic Research Methodology',
      summaryAr: 'بناء الحجة الأكاديمية، تقييم المصادر، وتلخيص الأوراق البحثية بمستوى C1.',
      objectiveAr: 'هدف الدرس: بعد هذا الدرس تقدر تنقد مصدر أكاديمي، تبني حجة، وتلخص ورقة بحثية بمنهجية واضحة.',
      vocabulary: [
        {'id': 'w_st_31', 'en': 'hypothesis', 'ar': 'فرضية علمية قابلة للاختبار', 'phonetic': '/haɪˈpɒθ.ə.sɪs/', 'example': 'The experiment validated our initial hypothesis.'},
        {'id': 'w_st_32', 'en': 'empirical', 'ar': 'تجريبي مبني على الملاحظة والقياس', 'phonetic': '/ɪmˈpɪr.ɪ.kəl/', 'example': 'Provide empirical evidence to support your thesis.'},
        {'id': 'w_st_33', 'en': 'synthesis', 'ar': 'تركيب ودمج الأفكار العلمية', 'phonetic': '/ˈsɪn.θə.sɪs/', 'example': 'A strong literature review offers critical synthesis.'},
        {'id': 'w_st_34', 'en': 'corroborate', 'ar': 'يدعم ويؤكد بالأدلة', 'phonetic': '/kəˈrɒb.ə.reɪt/', 'example': 'Multiple studies corroborate the retention benefit.'},
        {'id': 'w_st_35', 'en': 'nuance', 'ar': 'فارق دقيق في المعنى', 'phonetic': '/ˈnjuː.ɑːns/', 'example': 'Academic writing demands attention to nuance.'},
        {'id': 'w_st_37', 'en': 'implication', 'ar': 'دلالة أو أثر مستنتج', 'phonetic': '/ˌɪm.plɪˈkeɪ.ʃən/', 'example': 'Discuss the pedagogical implications of these findings.'},
        {'id': 'w_st_38', 'en': 'peer-reviewed', 'ar': 'محكّم علمياً من أقران التخصص', 'phonetic': '/ˌpɪə.rɪˈvjuːd/', 'example': 'Cite peer-reviewed journals whenever possible.'},
        {'id': 'w_cx_9237', 'en': 'bias', 'ar': 'التحيز', 'phonetic': '/ˈbaɪəs/', 'example': 'The study had a clear selection bias. Check every source for bias.'},
        {'id': 'w_cx_9238', 'en': 'validity', 'ar': 'الصدق العلمي', 'phonetic': '/vəˈlɪdəti/', 'example': 'The validity of the method is questioned. Validity depends on the sample size.'},
        {'id': 'w_cx_9239', 'en': 'counterargument', 'ar': 'الحجة المضادة', 'phonetic': '/ˈkaʊntərˌɑːrɡjəmənt/', 'example': 'A good essay answers the counterargument. Present the counterargument fairly.'},
        {'id': 'w_cx_9240', 'en': 'qualitative', 'ar': 'كيفي', 'phonetic': '/ˈkwɑːlɪteɪtɪv/', 'example': 'The interviews gave qualitative data. Qualitative research explains the why.'},
      ],
      phrases: [
        {'en': 'While these findings are compelling, longitudinal replication is warranted.', 'ar': 'رغم إقناع هذه النتائج، ثمة حاجة لدراسات تتبعية ممتدة.'},
        {'en': 'Conversely, recent qualitative surveys highlight contextual nuances.', 'ar': 'وعلى النقيض، تسلط المسوحات النوعية الحديثة الضوء على فروق سياقية دقيقة.'},
        {'en': 'This observation underscores the necessity of spaced retrieval.', 'ar': 'تؤكد هذه الملاحظة ضرورة الاسترجاع المتباعد للمعلومات.'},
        {'en': 'Let us examine whether the sample size biases the conclusion.', 'ar': 'دعنا نفحص ما إذا كان حجم العينة يؤثر على الاستنتاج.'},
      ],
      dialogue: [
        {'speaker': 'Advisor', 'en': 'Your draft clearly defines the research question, yet needs deeper synthesis.', 'ar': 'مسودتك تحدد سؤال البحث بوضوح، لكنها تحتاج تركيباً أعمق للمصادر.'},
        {'speaker': 'Student', 'en': 'Should I contrast the empirical cognitive studies against classroom surveys?', 'ar': 'هل أقارن الدراسات المعرفية التجريبية بمسوحات الفصول الدراسية؟'},
        {'speaker': 'Advisor', 'en': 'Exactly. Show where independent data corroborates spaced repetition outcomes.', 'ar': 'تماماً. أظهر أين تؤكد البيانات المستقلة نتائج التكرار المتباعد.'},
        {'speaker': 'Student', 'en': 'I will also acknowledge limitations in self-reported study duration.', 'ar': 'سأوضح أيضاً قيود الاعتماد على الإبلاغ الذاتي لمدة الدراسة.'},
        {'speaker': 'Advisor', 'en': 'That nuance will strengthen your methodology chapter before peer review.', 'ar': 'هذا التدقيق سيقوّي فصل المنهجية قبل التحكيم العلمي.'},
        {'speaker': 'Student', 'en': 'Thank you, I will submit the revised manuscript by Thursday.', 'ar': 'شكراً لك، سأرفع النسخة المنقحة يوم الخميس.'},
        {'speaker': 'Student', 'en': 'How many independent studies should the synthesis cover?', 'ar': 'شحال من دراسة مستقلة خاص التركيب يغطي؟'},
        {'speaker': 'Advisor', 'en': 'Twelve to fifteen, and make the conflicting findings explicit.', 'ar': 'من اثني عشر لخمسة عشر، ووضح النتائج المتناقضة بوضوح.'},
        {'speaker': 'Student', 'en': 'Should I include the studies with small samples?', 'ar': 'واش ندخل الدراسات بالعينات الصغيرة؟'},
        {'speaker': 'Advisor', 'en': 'Include them, but discuss the limits of their statistical power.', 'ar': 'دخلهم، ولكن ناقش حدود قوتهم الإحصائية.'},
        {'speaker': 'Student', 'en': 'When is the defence scheduled?', 'ar': 'فوقاش مبرمجة المناقشة؟'},
        {'speaker': 'Advisor', 'en': 'The second week of next month, so submit a week before that.', 'ar': 'الأسبوع الثاني من الشهر الجاي، فقدم قبلها بأسبوع.'},
      ],
      exercises: [
        {
          'question': 'What characterizes "empirical" research?',
          'options': ['Relies on verifiable observation and measurement', 'Uses only fictional stories', 'Avoids any data collection', 'Ignores methodology'],
          'correctIndex': 0,
          'explanation': 'Empirical يعني تجريبي مبني على الملاحظة والبيانات القابلة للتحقق.'
        },
      ],
      usageNotesAr: [
        '"synthesis" = تركيب النتائج، "corroborate" = تأكد بمصدر آخر.',
        '"limitations" = حدود الدراسة.',
      ],
      commonMistakes: [
        {'wrong': 'The data corroborates with the theory.', 'right': 'The data corroborates the theory.', 'whyAr': '"corroborate" بلا "with".'},
        {'wrong': 'I will submit until Thursday.', 'right': 'I will submit by Thursday.', 'whyAr': '"by" للأجل.'},
      ],
    ),
  ];

  /// جلب جميع الكلمات المفردة (أكثر من 330 كلمة)
  static List<Map<String, String>> getAllVocabularyItems() {
    final List<Map<String, String>> result = [];
    for (final lesson in allLessons) {
      result.addAll(lesson.vocabulary);
    }
    return result;
  }

  /// جلب جميع العبارات العملية (أكثر من 110 عبارة)
  static List<Map<String, String>> getAllPhrases() {
    final List<Map<String, String>> result = [];
    for (final lesson in allLessons) {
      result.addAll(lesson.phrases);
    }
    return result;
  }

  /// جلب جميع الحوارات (34 حواراً كاملاً)
  static List<List<Map<String, String>>> getAllDialogues() {
    return allLessons.map((l) => l.dialogue).toList();
  }

  /// جلب درس بناءً على المعرف
  static CurriculumLessonData? getLessonById(String id) {
    try {
      return allLessons.firstWhere((l) => l.id == id);
    } catch (_) {
      return allLessons.isNotEmpty ? allLessons.first : null;
    }
  }

  /// تطبيع أسماء المجالات والهوايات لتوجيه كل مجال لمحتواه المخصص دون تكرار
  static String normalizeTopicKey(String rawTopic) {
    switch (rawTopic.trim().toLowerCase()) {
      case 'airport':
        return 'travel';
      case 'cooking':
        return 'restaurant';
      case 'job_interviews':
      case 'business':
        return 'work';
      case 'technology':
        return 'tech';
      case 'fitness':
      case 'gym':
        return 'health';
      case 'cinema':
      case 'movies':
      case 'gaming':
        return 'daily_life';
      default:
        return rawTopic.trim().toLowerCase();
    }
  }

  /// نفس الدروس ولكن مرتبة بالمستوى (A1 قبل A2 قبل B1...) ومن بعد بالموضوع.
  ///
  /// لائحة [allLessons] مرتبة حسب الموضوع: كل موضوع كيجيب A1 ومن بعد A2 ومن
  /// بعد B1، ودروس الأساسيات (A1) كتجي فآخر اللائحة من بعد C1. هاد الترتيب
  /// مزيان للاختيار اليومي، ولكن ملي كتعرض الدروس كمسار واحد كيخلط المستويات.
  static List<CurriculumLessonData> get lessonsByLevel {
    final indexed = allLessons.indexed.toList()
      ..sort((a, b) {
        final byLevel = CefrLevel.fromString(a.$2.cefrLevel)
            .orderIndex
            .compareTo(CefrLevel.fromString(b.$2.cefrLevel).orderIndex);
        if (byLevel != 0) return byLevel;
        final byTopic = a.$2.topicKey.compareTo(b.$2.topicKey);
        if (byTopic != 0) return byTopic;
        return a.$1.compareTo(b.$1);
      });
    return [for (final entry in indexed) entry.$2];
  }

  /// جلب الدروس بحسب الموضوع (مع دعم تطبيع المجالات الفرعية)
  static List<CurriculumLessonData> getLessonsByTopic(String topicKey) {
    final normalized = normalizeTopicKey(topicKey);
    final matches = allLessons.where((l) => l.topicKey == normalized).toList();
    if (matches.isNotEmpty) return matches;
    return allLessons.take(3).toList();
  }
}
