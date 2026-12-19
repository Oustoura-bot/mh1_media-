import 'comprehensive_curriculum_data.dart';

/// دروس اختيارية للتدريب الزايد («تدريب زايد»).
///
/// هاد الدروس **ما كايناش** فـ`ComprehensiveCurriculumData.allLessons`،
/// حيت مسار 60 يوم كيختار من ديك القائمة. هادو غير تدريب زايد، بلا ما
/// يبدلو ترتيب الأيام ولا عدد دروس الخطة.
///
/// كل درس عندو نفس البنية ديال دروس الخطة (مفردات + عبارات + حوار + تمارين)
/// باش يخدم بنفس الشاشة ونفس الاختبار.
class ExtraPracticeData {
  const ExtraPracticeData._();

  /// بادئة الـid ديال دروس التدريب الزايد، باش ما يتلاقاوش مع دروس الخطة.
  static const String idPrefix = 'x_';

  static final List<CurriculumLessonData> lessons = [
    _travelAirport,
    _travelHotel,
    _workInterview,
    _dailyMarket,
    _healthPharmacy,
    _travelDirections,
    _foodRestaurant,
    _workPhone,
    _dailyBank,
    _techSupport,
  ];

  static bool isExtraLessonId(String id) => id.startsWith(idPrefix);

  static CurriculumLessonData? findById(String id) {
    for (final lesson in lessons) {
      if (lesson.id == id) {
        return lesson;
      }
    }
    return null;
  }

  // ---------------------------------------------------------------------------
  // 1) السفر: المطار
  // ---------------------------------------------------------------------------
  static const CurriculumLessonData _travelAirport = CurriculumLessonData(
    id: 'x_travel_01',
    topicKey: 'travel',
    topicNameAr: 'السفر',
    topicNameEn: 'Travel',
    lessonNumber: 101,
    cefrLevel: 'A1',
    titleAr: 'فالمطار: التسجيل والبوابة',
    titleEn: 'At the airport: check-in and boarding',
    summaryAr: 'كلمات وعبارات التسجيل، الحقيبة، وبوابة الطيارة.',
    objectiveAr: 'تقدر تسجل فالمطار وتسول على البوابة بجمل بسيطة.',
    vocabulary: [
      {'id': 'x_tr1_01', 'en': 'check-in desk', 'ar': 'مكتب التسجيل', 'phonetic': '/ˈtʃek ɪn desk/', 'example': 'The check-in desk is next to the entrance.'},
      {'id': 'x_tr1_02', 'en': 'boarding pass', 'ar': 'بطاقة الصعود للطيارة', 'phonetic': '/ˈbɔːrdɪŋ pæs/', 'example': 'Please show your boarding pass at the gate.'},
      {'id': 'x_tr1_03', 'en': 'hand luggage', 'ar': 'حقيبة اليد', 'phonetic': '/hænd ˈlʌɡɪdʒ/', 'example': 'My hand luggage is small and light.'},
      {'id': 'x_tr1_04', 'en': 'suitcase', 'ar': 'حقيبة كبيرة', 'phonetic': '/ˈsuːtkeɪs/', 'example': 'My suitcase is too heavy.'},
      {'id': 'x_tr1_05', 'en': 'gate', 'ar': 'بوابة الطيارة', 'phonetic': '/ɡeɪt/', 'example': 'The gate closes twenty minutes before the flight.'},
      {'id': 'x_tr1_06', 'en': 'delay', 'ar': 'تأخير', 'phonetic': '/dɪˈleɪ/', 'example': 'There is a short delay because of the weather.'},
      {'id': 'x_tr1_07', 'en': 'window seat', 'ar': 'مقعد حد الشرجم', 'phonetic': '/ˈwɪndoʊ siːt/', 'example': 'I would like a window seat, please.'},
      {'id': 'x_tr1_08', 'en': 'aisle seat', 'ar': 'مقعد فالممر', 'phonetic': '/aɪl siːt/', 'example': 'An aisle seat is easier for walking.'},
      {'id': 'x_tr1_09', 'en': 'passport', 'ar': 'جواز السفر', 'phonetic': '/ˈpæspɔːrt/', 'example': 'Keep your passport in a safe place.'},
      {'id': 'x_tr1_10', 'en': 'departure', 'ar': 'الإقلاع / المغادرة', 'phonetic': '/dɪˈpɑːrtʃər/', 'example': 'The departure time is on your ticket.'},
    ],
    phrases: [
      {'en': 'Where is the check-in desk for this flight?', 'ar': 'فين مكتب التسجيل ديال هاد الطيارة؟'},
      {'en': 'I would like a window seat, please.', 'ar': 'بغيت مقعد حد الشرجم، عافاك.'},
      {'en': 'Is the flight delayed?', 'ar': 'واش الطيارة متأخرة؟'},
      {'en': 'Which gate does it leave from?', 'ar': 'من أشمن بوابة كتقلع؟'},
    ],
    dialogue: [
      {'speaker': 'Agent', 'en': 'Good morning. May I see your passport, please?', 'ar': 'صباح الخير. واش نقدر نشوف جواز السفر، عافاك؟'},
      {'speaker': 'You', 'en': 'Good morning. Here it is.', 'ar': 'صباح الخير. ها هو.'},
      {'speaker': 'Agent', 'en': 'Thank you. Are you checking in any bags?', 'ar': 'شكراً. واش عندك شي حقيبة كتسجلها؟'},
      {'speaker': 'You', 'en': 'Yes, one suitcase. And this is my hand luggage.', 'ar': 'إيه، حقيبة وحدة كبيرة. وهاديك حقيبة اليد ديالي.'},
      {'speaker': 'Agent', 'en': 'Please put the suitcase on the scale.', 'ar': 'حط الحقيبة على الميزان، عافاك.'},
      {'speaker': 'You', 'en': 'Is it too heavy?', 'ar': 'واش ثقيلة بزاف؟'},
      {'speaker': 'Agent', 'en': 'It is fine. Do you prefer a window or an aisle seat?', 'ar': 'مزيانة. واش كتفضل مقعد حد الشرجم ولا فالممر؟'},
      {'speaker': 'You', 'en': 'A window seat, please. What time does boarding start?', 'ar': 'مقعد حد الشرجم، عافاك. فوقاش كيبدا الصعود؟'},
      {'speaker': 'Agent', 'en': 'Boarding starts at ten fifteen at gate B4.', 'ar': 'الصعود كيبدا فالعشرة والربع فالبوابة B4.'},
      {'speaker': 'You', 'en': 'Thank you very much. Have a good day.', 'ar': 'شكراً بزاف. نهار مزيان.'},
    ],
    exercises: [
      {'type': 'mcq', 'questionEn': 'What do you show at the check-in desk?', 'questionAr': 'شنو كتورّي فمكتب التسجيل؟', 'options': ['Your passport', 'Your shoes', 'Your lunch', 'Your book'], 'correctIndex': 0},
      {'type': 'fill', 'questionEn': 'I would like a ________ seat, please.', 'questionAr': 'بغيت مقعد حد الشرجم، عافاك.', 'options': ['window', 'water', 'winter', 'wonder'], 'correctIndex': 0},
      {'type': 'translate', 'questionEn': 'How do you say this in English?', 'questionAr': 'كيف تقول «واش الطيارة متأخرة؟» بالإنجليزية؟', 'options': ['Is the flight delayed?', 'Is the flight full?', 'Is the flight new?', 'Is the flight long?'], 'correctIndex': 0},
    ],
  );

  // ---------------------------------------------------------------------------
  // 2) السفر: الفندق
  // ---------------------------------------------------------------------------
  static const CurriculumLessonData _travelHotel = CurriculumLessonData(
    id: 'x_travel_02',
    topicKey: 'travel',
    topicNameAr: 'السفر',
    topicNameEn: 'Travel',
    lessonNumber: 102,
    cefrLevel: 'A1',
    titleAr: 'فالفندق: الحجز والغرفة',
    titleEn: 'At the hotel: booking and the room',
    summaryAr: 'الحجز، مفتاح الغرفة، والإفطار.',
    objectiveAr: 'تقدر تحجز غرفة وتسول على الخدمات ديال الفندق.',
    vocabulary: [
      {'id': 'x_tr2_01', 'en': 'reservation', 'ar': 'حجز', 'phonetic': '/ˌrezərˈveɪʃən/', 'example': 'I have a reservation for two nights.'},
      {'id': 'x_tr2_02', 'en': 'reception', 'ar': 'الاستقبال', 'phonetic': '/rɪˈsepʃən/', 'example': 'The reception is open all night.'},
      {'id': 'x_tr2_03', 'en': 'key card', 'ar': 'بطاقة الغرفة', 'phonetic': '/kiː kɑːrd/', 'example': 'Here is your key card.'},
      {'id': 'x_tr2_04', 'en': 'single room', 'ar': 'غرفة فردية', 'phonetic': '/ˈsɪŋɡəl ruːm/', 'example': 'I booked a single room.'},
      {'id': 'x_tr2_05', 'en': 'double room', 'ar': 'غرفة مزدوجة', 'phonetic': '/ˈdʌbəl ruːm/', 'example': 'A double room has one big bed.'},
      {'id': 'x_tr2_06', 'en': 'breakfast included', 'ar': 'الفطور مشمول', 'phonetic': '/ˈbrekfəst ɪnˈkluːdɪd/', 'example': 'Is breakfast included in the price?'},
      {'id': 'x_tr2_07', 'en': 'elevator', 'ar': 'المصعد', 'phonetic': '/ˈelɪveɪtər/', 'example': 'The elevator is on your left.'},
      {'id': 'x_tr2_08', 'en': 'check out', 'ar': 'المغادرة من الفندق', 'phonetic': '/tʃek aʊt/', 'example': 'We check out before noon.'},
      {'id': 'x_tr2_09', 'en': 'floor', 'ar': 'الطابق', 'phonetic': '/flɔːr/', 'example': 'My room is on the third floor.'},
      {'id': 'x_tr2_10', 'en': 'wifi password', 'ar': 'كلمة سر الويفي', 'phonetic': '/ˈwaɪfaɪ ˈpæswɜːrd/', 'example': 'What is the wifi password?'},
    ],
    phrases: [
      {'en': 'I have a reservation under this name.', 'ar': 'عندي حجز بهاد الاسم.'},
      {'en': 'Is breakfast included?', 'ar': 'واش الفطور مشمول؟'},
      {'en': 'What is the wifi password?', 'ar': 'شنو كلمة سر الويفي؟'},
      {'en': 'What time is check out?', 'ar': 'فوقاش المغادرة؟'},
    ],
    dialogue: [
      {'speaker': 'Receptionist', 'en': 'Good evening. How can I help you?', 'ar': 'مسا الخير. كيف نقدر نعاونك؟'},
      {'speaker': 'You', 'en': 'Good evening. I have a reservation for two nights.', 'ar': 'مسا الخير. عندي حجز لجوج ليالي.'},
      {'speaker': 'Receptionist', 'en': 'Under which name, please?', 'ar': 'بأشمن سمية، عافاك؟'},
      {'speaker': 'You', 'en': 'Under my name. Here is my passport.', 'ar': 'بسميتي. ها جواز السفر ديالي.'},
      {'speaker': 'Receptionist', 'en': 'Thank you. A single room on the third floor.', 'ar': 'شكراً. غرفة فردية فالطابق الثالث.'},
      {'speaker': 'You', 'en': 'Is breakfast included?', 'ar': 'واش الفطور مشمول؟'},
      {'speaker': 'Receptionist', 'en': 'Yes, from seven to ten in the morning.', 'ar': 'إيه، من السبع للعشرة فالصباح.'},
      {'speaker': 'You', 'en': 'Great. What is the wifi password?', 'ar': 'مزيان. شنو كلمة سر الويفي؟'},
      {'speaker': 'Receptionist', 'en': 'It is on your key card. The elevator is behind you.', 'ar': 'كاينة فبطاقة الغرفة. المصعد من وراك.'},
      {'speaker': 'You', 'en': 'Thank you. What time is check out?', 'ar': 'شكراً. فوقاش المغادرة؟'},
    ],
    exercises: [
      {'type': 'mcq', 'questionEn': 'Where do you get your room key?', 'questionAr': 'فين كتاخد مفتاح الغرفة؟', 'options': ['At reception', 'In the elevator', 'At breakfast', 'On the third floor'], 'correctIndex': 0},
      {'type': 'fill', 'questionEn': 'Is breakfast ________ in the price?', 'questionAr': 'واش الفطور مشمول فالثمن؟', 'options': ['included', 'invited', 'opened', 'arrived'], 'correctIndex': 0},
      {'type': 'translate', 'questionEn': 'How do you say this in English?', 'questionAr': 'كيف تقول «عندي حجز لجوج ليالي» بالإنجليزية؟', 'options': ['I have a reservation for two nights.', 'I have a room for two people.', 'I have a ticket for two nights.', 'I have a table for two nights.'], 'correctIndex': 0},
    ],
  );

  // ---------------------------------------------------------------------------
  // 3) الخدمة: مقابلة عمل
  // ---------------------------------------------------------------------------
  static const CurriculumLessonData _workInterview = CurriculumLessonData(
    id: 'x_work_01',
    topicKey: 'work',
    topicNameAr: 'الخدمة',
    topicNameEn: 'Work',
    lessonNumber: 103,
    cefrLevel: 'A2',
    titleAr: 'مقابلة عمل',
    titleEn: 'A job interview',
    summaryAr: 'التعريف بالنفس، الخبرة، والأسئلة فالمقابلة.',
    objectiveAr: 'تقدر تعرف على راسك وتجاوب على أسئلة بسيطة فمقابلة.',
    vocabulary: [
      {'id': 'x_wk1_01', 'en': 'interview', 'ar': 'مقابلة', 'phonetic': '/ˈɪntərvjuː/', 'example': 'My interview is on Monday morning.'},
      {'id': 'x_wk1_02', 'en': 'experience', 'ar': 'خبرة', 'phonetic': '/ɪkˈspɪriəns/', 'example': 'I have two years of experience.'},
      {'id': 'x_wk1_03', 'en': 'team', 'ar': 'فريق', 'phonetic': '/tiːm/', 'example': 'I work well in a team.'},
      {'id': 'x_wk1_04', 'en': 'shift', 'ar': 'وردية / دوام', 'phonetic': '/ʃɪft/', 'example': 'I can work the morning shift.'},
      {'id': 'x_wk1_05', 'en': 'skills', 'ar': 'مهارات', 'phonetic': '/skɪlz/', 'example': 'My skills match this job.'},
      {'id': 'x_wk1_06', 'en': 'salary', 'ar': 'الراتب', 'phonetic': '/ˈsæləri/', 'example': 'We can discuss the salary later.'},
      {'id': 'x_wk1_07', 'en': 'full time', 'ar': 'دوام كامل', 'phonetic': '/fʊl taɪm/', 'example': 'I am looking for a full time job.'},
      {'id': 'x_wk1_08', 'en': 'responsible', 'ar': 'مسؤول', 'phonetic': '/rɪˈspɑːnsəbəl/', 'example': 'I am responsible for the stock.'},
      {'id': 'x_wk1_09', 'en': 'training', 'ar': 'تكوين', 'phonetic': '/ˈtreɪnɪŋ/', 'example': 'The company offers training for new staff.'},
      {'id': 'x_wk1_10', 'en': 'start date', 'ar': 'تاريخ البدء', 'phonetic': '/stɑːrt deɪt/', 'example': 'My start date can be next month.'},
    ],
    phrases: [
      {'en': 'I have two years of experience in this field.', 'ar': 'عندي عامين خبرة فهاد المجال.'},
      {'en': 'I work well in a team.', 'ar': 'كنخدم مزيان ففريق.'},
      {'en': 'When can I start?', 'ar': 'فوقاش نقدر نبدا؟'},
      {'en': 'Thank you for your time.', 'ar': 'شكراً على وقتك.'},
    ],
    dialogue: [
      {'speaker': 'Manager', 'en': 'Good morning. Please sit down.', 'ar': 'صباح الخير. گلس عافاك.'},
      {'speaker': 'You', 'en': 'Good morning. Thank you for this interview.', 'ar': 'صباح الخير. شكراً على هاد المقابلة.'},
      {'speaker': 'Manager', 'en': 'Tell me a little about yourself.', 'ar': 'هضر ليا شوية على راسك.'},
      {'speaker': 'You', 'en': 'I worked in a shop for two years. I like working with people.', 'ar': 'خدمت فحانوت عامين. كنعجبني الخدمة مع الناس.'},
      {'speaker': 'Manager', 'en': 'Do you have experience with customers?', 'ar': 'واش عندك خبرة مع الكليان؟'},
      {'speaker': 'You', 'en': 'Yes. I answered questions and helped with orders every day.', 'ar': 'إيه. كنت كنجاوب على الأسئلة وكنعاون فالطلبات كل نهار.'},
      {'speaker': 'Manager', 'en': 'Can you work the evening shift?', 'ar': 'واش تقدر تخدم وردية الليل؟'},
      {'speaker': 'You', 'en': 'Yes, I can. I am also happy to take training.', 'ar': 'إيه، نقدر. ومرحبا بالتكوين.'},
      {'speaker': 'Manager', 'en': 'Good. When can you start?', 'ar': 'مزيان. فوقاش تقدر تبدا؟'},
      {'speaker': 'You', 'en': 'I can start next week. Thank you for your time.', 'ar': 'نقدر نبدا السيمانة الجاية. شكراً على وقتك.'},
    ],
    exercises: [
      {'type': 'mcq', 'questionEn': 'What does experience mean?', 'questionAr': 'شنو كتعني experience؟', 'options': ['Work you did before', 'A new phone', 'A day off', 'A train ticket'], 'correctIndex': 0},
      {'type': 'fill', 'questionEn': 'I work well in a ________.', 'questionAr': 'كنخدم مزيان ففريق.', 'options': ['team', 'time', 'table', 'train'], 'correctIndex': 0},
      {'type': 'translate', 'questionEn': 'How do you say this in English?', 'questionAr': 'كيف تقول «فوقاش نقدر نبدا؟» بالإنجليزية؟', 'options': ['When can I start?', 'Where can I sit?', 'Who can I ask?', 'How can I stop?'], 'correctIndex': 0},
    ],
  );

  // ---------------------------------------------------------------------------
  // 4) الحياة اليومية: السوق
  // ---------------------------------------------------------------------------
  static const CurriculumLessonData _dailyMarket = CurriculumLessonData(
    id: 'x_daily_01',
    topicKey: 'daily',
    topicNameAr: 'الحياة اليومية',
    topicNameEn: 'Daily life',
    lessonNumber: 104,
    cefrLevel: 'A1',
    titleAr: 'فالسوق: الثمن والكمية',
    titleEn: 'At the market: price and quantity',
    summaryAr: 'سول على الثمن والكمية وخلص.',
    objectiveAr: 'تقدر تشري الخضرة وتسول على الثمن بجمل بسيطة.',
    vocabulary: [
      {'id': 'x_dl1_01', 'en': 'kilo', 'ar': 'كيلو', 'phonetic': '/ˈkiːloʊ/', 'example': 'I would like one kilo of tomatoes.'},
      {'id': 'x_dl1_02', 'en': 'fresh', 'ar': 'طري', 'phonetic': '/freʃ/', 'example': 'Is this fish fresh today?'},
      {'id': 'x_dl1_03', 'en': 'cheap', 'ar': 'رخيص', 'phonetic': '/tʃiːp/', 'example': 'The oranges are cheap this week.'},
      {'id': 'x_dl1_04', 'en': 'expensive', 'ar': 'غالي', 'phonetic': '/ɪkˈspensɪv/', 'example': 'That price is a little expensive.'},
      {'id': 'x_dl1_05', 'en': 'change', 'ar': 'الصرف / الباقي', 'phonetic': '/tʃeɪndʒ/', 'example': 'Here is your change.'},
      {'id': 'x_dl1_06', 'en': 'bag', 'ar': 'كيس', 'phonetic': '/bæɡ/', 'example': 'Can I have a bag, please?'},
      {'id': 'x_dl1_07', 'en': 'half a kilo', 'ar': 'نص كيلو', 'phonetic': '/hæf ə ˈkiːloʊ/', 'example': 'Half a kilo of cheese, please.'},
      {'id': 'x_dl1_08', 'en': 'cash', 'ar': 'كاش', 'phonetic': '/kæʃ/', 'example': 'I will pay in cash.'},
      {'id': 'x_dl1_09', 'en': 'total', 'ar': 'المجموع', 'phonetic': '/ˈtoʊtəl/', 'example': 'What is the total, please?'},
      {'id': 'x_dl1_10', 'en': 'market', 'ar': 'السوق', 'phonetic': '/ˈmɑːrkɪt/', 'example': 'The market opens early in the morning.'},
    ],
    phrases: [
      {'en': 'How much is one kilo?', 'ar': 'بشحال الكيلو؟'},
      {'en': 'That is too expensive.', 'ar': 'هادشي غالي بزاف.'},
      {'en': 'Can I have half a kilo, please?', 'ar': 'عافاك نص كيلو.'},
      {'en': 'I will pay in cash.', 'ar': 'غادي نخلص كاش.'},
    ],
    dialogue: [
      {'speaker': 'Seller', 'en': 'Good morning. What would you like today?', 'ar': 'صباح الخير. شنو بغيت اليوم؟'},
      {'speaker': 'You', 'en': 'Good morning. How much is one kilo of tomatoes?', 'ar': 'صباح الخير. بشحال الكيلو ديال الطماطم؟'},
      {'speaker': 'Seller', 'en': 'Eight dirhams a kilo.', 'ar': 'بثمانية دراهم الكيلو.'},
      {'speaker': 'You', 'en': 'That is a good price. Are they fresh?', 'ar': 'هاد الثمن مزيان. واش طرية؟'},
      {'speaker': 'Seller', 'en': 'Yes, they came this morning.', 'ar': 'إيه، وصلات هاد الصباح.'},
      {'speaker': 'You', 'en': 'I will take two kilos, please. And half a kilo of cheese.', 'ar': 'ناخد جوج كيلو، عافاك. ونص كيلو ديال الجبن.'},
      {'speaker': 'Seller', 'en': 'Anything else?', 'ar': 'شي حاجة أخرى؟'},
      {'speaker': 'You', 'en': 'No, thank you. What is the total?', 'ar': 'لا، شكراً. شحال المجموع؟'},
      {'speaker': 'Seller', 'en': 'Twenty two dirhams, please.', 'ar': 'اثنان وعشرين درهم، عافاك.'},
      {'speaker': 'You', 'en': 'Here you are. I will pay in cash. Keep the change.', 'ar': 'ها هو. غادي نخلص كاش. خلي الباقي.'},
    ],
    exercises: [
      {'type': 'mcq', 'questionEn': 'What do you ask to know the price?', 'questionAr': 'شنو كتسول باش تعرف الثمن؟', 'options': ['How much is it?', 'How old is it?', 'How far is it?', 'How long is it?'], 'correctIndex': 0},
      {'type': 'fill', 'questionEn': 'Can I have half a ________ of cheese, please?', 'questionAr': 'عافاك نص كيلو ديال الجبن.', 'options': ['kilo', 'key', 'kid', 'kit'], 'correctIndex': 0},
      {'type': 'translate', 'questionEn': 'How do you say this in English?', 'questionAr': 'كيف تقول «هادشي غالي بزاف» بالإنجليزية؟', 'options': ['That is too expensive.', 'That is too far.', 'That is too late.', 'That is too small.'], 'correctIndex': 0},
    ],
  );

  // ---------------------------------------------------------------------------
  // 5) الصحة: الصيدلية
  // ---------------------------------------------------------------------------
  static const CurriculumLessonData _healthPharmacy = CurriculumLessonData(
    id: 'x_health_01',
    topicKey: 'health',
    topicNameAr: 'الصحة',
    topicNameEn: 'Health',
    lessonNumber: 105,
    cefrLevel: 'A1',
    titleAr: 'فالصيدلية: العرض والعلاج',
    titleEn: 'At the pharmacy: symptoms and medicine',
    summaryAr: 'شرح العرض، الدوا، والجرعة.',
    objectiveAr: 'تقدر تشرح العرض ديالك وتشري الدوا من الصيدلية.',
    vocabulary: [
      {'id': 'x_hl1_01', 'en': 'headache', 'ar': 'صداع فالراس', 'phonetic': '/ˈhedeɪk/', 'example': 'I have a bad headache.'},
      {'id': 'x_hl1_02', 'en': 'stomach ache', 'ar': 'وجع فالمعدة', 'phonetic': '/ˈstʌmək eɪk/', 'example': 'The stomach ache started last night.'},
      {'id': 'x_hl1_03', 'en': 'medicine', 'ar': 'دوا', 'phonetic': '/ˈmedɪsɪn/', 'example': 'Take this medicine after food.'},
      {'id': 'x_hl1_04', 'en': 'tablet', 'ar': 'قرص', 'phonetic': '/ˈtæblət/', 'example': 'One tablet twice a day.'},
      {'id': 'x_hl1_05', 'en': 'prescription', 'ar': 'وصفة طبية', 'phonetic': '/prɪˈskrɪpʃən/', 'example': 'This medicine needs a prescription.'},
      {'id': 'x_hl1_06', 'en': 'twice a day', 'ar': 'مرتين فالنهار', 'phonetic': '/twaɪs ə deɪ/', 'example': 'Take one tablet twice a day.'},
      {'id': 'x_hl1_07', 'en': 'painkiller', 'ar': 'مسكن للألم', 'phonetic': '/ˈpeɪnkɪlər/', 'example': 'A painkiller can help with the pain.'},
      {'id': 'x_hl1_08', 'en': 'pharmacist', 'ar': 'الصيدلي', 'phonetic': '/ˈfɑːrməsɪst/', 'example': 'Ask the pharmacist before you take it.'},
      {'id': 'x_hl1_09', 'en': 'allergy', 'ar': 'حساسية', 'phonetic': '/ˈælərdʒi/', 'example': 'I have an allergy to this medicine.'},
      {'id': 'x_hl1_10', 'en': 'appointment', 'ar': 'موعد', 'phonetic': '/əˈpɔɪntmənt/', 'example': 'I need an appointment with the doctor.'},
    ],
    phrases: [
      {'en': 'I have a headache.', 'ar': 'عندي صداع فالراس.'},
      {'en': 'Do I need a prescription?', 'ar': 'واش خاصني وصفة طبية؟'},
      {'en': 'How many times a day?', 'ar': 'شحال من مرة فالنهار؟'},
      {'en': 'I am allergic to this medicine.', 'ar': 'عندي حساسية لهاد الدوا.'},
    ],
    dialogue: [
      {'speaker': 'Pharmacist', 'en': 'Good afternoon. How can I help you?', 'ar': 'مسا الخير. كيف نقدر نعاونك؟'},
      {'speaker': 'You', 'en': 'Good afternoon. I have a bad headache since this morning.', 'ar': 'مسا الخير. عندي صداع قوي من الصباح.'},
      {'speaker': 'Pharmacist', 'en': 'Do you have a fever?', 'ar': 'واش عندك السخانة؟'},
      {'speaker': 'You', 'en': 'No, but I did not sleep well.', 'ar': 'لا، ولكن ما نعستش مزيان.'},
      {'speaker': 'Pharmacist', 'en': 'This painkiller will help you. Take one tablet twice a day.', 'ar': 'هاد المسكن غادي يعاونك. خد قرص مرتين فالنهار.'},
      {'speaker': 'You', 'en': 'Before food or after food?', 'ar': 'قبل الماكلة ولا من بعد؟'},
      {'speaker': 'Pharmacist', 'en': 'After food, and with water.', 'ar': 'من بعد الماكلة، ومع الما.'},
      {'speaker': 'You', 'en': 'Do I need a prescription for it?', 'ar': 'واش خاصني وصفة طبية ليه؟'},
      {'speaker': 'Pharmacist', 'en': 'No, not for this one.', 'ar': 'لا، ماشي لهاد الواحد.'},
      {'speaker': 'You', 'en': 'Thank you. How much is it?', 'ar': 'شكراً. بشحال هو؟'},
    ],
    exercises: [
      {'type': 'mcq', 'questionEn': 'Who works in a pharmacy?', 'questionAr': 'شكون كيخدم فالصيدلية؟', 'options': ['A pharmacist', 'A pilot', 'A waiter', 'A driver'], 'correctIndex': 0},
      {'type': 'fill', 'questionEn': 'Take one tablet ________ a day.', 'questionAr': 'خد قرص مرتين فالنهار.', 'options': ['twice', 'two', 'twenty', 'together'], 'correctIndex': 0},
      {'type': 'translate', 'questionEn': 'How do you say this in English?', 'questionAr': 'كيف تقول «عندي صداع فالراس» بالإنجليزية؟', 'options': ['I have a headache.', 'I have a toothbrush.', 'I have a holiday.', 'I have a handbag.'], 'correctIndex': 0},
    ],
  );
  // ---------------------------------------------------------------------------
  // 6) السفر: الاتجاهات
  // ---------------------------------------------------------------------------
  static const CurriculumLessonData _travelDirections = CurriculumLessonData(
    id: 'x_travel_03',
    topicKey: 'travel',
    topicNameAr: 'السفر',
    topicNameEn: 'Travel',
    lessonNumber: 106,
    cefrLevel: 'A1',
    titleAr: 'كيفاش نسول على الطريق',
    titleEn: 'Asking for directions',
    summaryAr: 'يمين، يسار، قدام، وقريب/بعيد.',
    objectiveAr: 'تقدر تسول على الطريق وتفهم الجواب.',
    vocabulary: [
      {'id': 'x_tr3_01', 'en': 'turn right', 'ar': 'دور ليمين', 'phonetic': '/tɜːrn raɪt/', 'example': 'Turn right after the bank.'},
      {'id': 'x_tr3_02', 'en': 'turn left', 'ar': 'دور ليسار', 'phonetic': '/tɜːrn left/', 'example': 'Turn left at the traffic light.'},
      {'id': 'x_tr3_03', 'en': 'go straight', 'ar': 'دوز نيشان', 'phonetic': '/ɡoʊ streɪt/', 'example': 'Go straight for two hundred meters.'},
      {'id': 'x_tr3_04', 'en': 'near', 'ar': 'قريب', 'phonetic': '/nɪr/', 'example': 'The station is near the market.'},
      {'id': 'x_tr3_05', 'en': 'far', 'ar': 'بعيد', 'phonetic': '/fɑːr/', 'example': 'The airport is far from here.'},
      {'id': 'x_tr3_06', 'en': 'corner', 'ar': 'الركن / الكورنيه', 'phonetic': '/ˈkɔːrnər/', 'example': 'Wait at the corner of the street.'},
      {'id': 'x_tr3_07', 'en': 'traffic light', 'ar': 'ضوء السير', 'phonetic': '/ˈtræfɪk laɪt/', 'example': 'Stop at the traffic light.'},
      {'id': 'x_tr3_08', 'en': 'cross the street', 'ar': 'قطع الزنقة', 'phonetic': '/krɔːs ðə striːt/', 'example': 'Cross the street and you will see it.'},
      {'id': 'x_tr3_09', 'en': 'behind', 'ar': 'من ورا', 'phonetic': '/bɪˈhaɪnd/', 'example': 'The parking is behind the hotel.'},
      {'id': 'x_tr3_10', 'en': 'map', 'ar': 'خريطة', 'phonetic': '/mæp/', 'example': 'Can you show me on the map?'},
    ],
    phrases: [
      {'en': 'Excuse me, where is the station?', 'ar': 'سمح ليا، فين كاينة المحطة؟'},
      {'en': 'Is it far from here?', 'ar': 'واش بعيدة من هنا؟'},
      {'en': 'Can you show me on the map?', 'ar': 'واش تقدر توريني فالخريطة؟'},
      {'en': 'Thank you for your help.', 'ar': 'شكراً على المساعدة.'},
    ],
    dialogue: [
      {'speaker': 'You', 'en': 'Excuse me, where is the train station?', 'ar': 'سمح ليا، فين كاينة محطة القطار؟'},
      {'speaker': 'Local', 'en': 'It is near the big market.', 'ar': 'قريبة من السوق الكبير.'},
      {'speaker': 'You', 'en': 'Is it far from here?', 'ar': 'واش بعيدة من هنا؟'},
      {'speaker': 'Local', 'en': 'No, about ten minutes on foot.', 'ar': 'لا، تقريباً عشر دقايق على رجلينك.'},
      {'speaker': 'You', 'en': 'How do I get there?', 'ar': 'كيف نوصل لتمة؟'},
      {'speaker': 'Local', 'en': 'Go straight and turn right at the traffic light.', 'ar': 'دوز نيشان ودور ليمين عند ضوء السير.'},
      {'speaker': 'You', 'en': 'Then left or right?', 'ar': 'من بعد ليمين ولا ليسار؟'},
      {'speaker': 'Local', 'en': 'Then turn left. The station is behind the cafe.', 'ar': 'من بعد دور ليسار. المحطة من ورا القهوة.'},
      {'speaker': 'You', 'en': 'Can you show me on the map?', 'ar': 'واش تقدر توريني فالخريطة؟'},
      {'speaker': 'Local', 'en': 'Of course. Here, look.', 'ar': 'بالتأكيد. ها، شوف.'},
    ],
    exercises: [
      {'type': 'mcq', 'questionEn': 'What does go straight mean?', 'questionAr': 'شنو كتعني go straight؟', 'options': ['Do not turn', 'Turn back', 'Stop here', 'Run fast'], 'correctIndex': 0},
      {'type': 'fill', 'questionEn': 'Turn ________ at the traffic light.', 'questionAr': 'دور ليمين عند ضوء السير.', 'options': ['right', 'write', 'rice', 'ride'], 'correctIndex': 0},
      {'type': 'translate', 'questionEn': 'How do you say this in English?', 'questionAr': 'كيف تقول «واش بعيدة من هنا؟» بالإنجليزية؟', 'options': ['Is it far from here?', 'Is it free from here?', 'Is it full from here?', 'Is it fast from here?'], 'correctIndex': 0},
    ],
  );

  // ---------------------------------------------------------------------------
  // 7) المطعم: الطلب
  // ---------------------------------------------------------------------------
  static const CurriculumLessonData _foodRestaurant = CurriculumLessonData(
    id: 'x_food_01',
    topicKey: 'restaurant',
    topicNameAr: 'المطعم',
    topicNameEn: 'Restaurant',
    lessonNumber: 107,
    cefrLevel: 'A1',
    titleAr: 'فالمطعم: الطلب والحساب',
    titleEn: 'At the restaurant: ordering and the bill',
    summaryAr: 'الطلب، الما، والحساب.',
    objectiveAr: 'تقدر تطلب ماكلة وتسول على الحساب بجمل بسيطة.',
    vocabulary: [
      {'id': 'x_fd1_01', 'en': 'menu', 'ar': 'قائمة الماكلة', 'phonetic': '/ˈmenjuː/', 'example': 'Can I see the menu, please?'},
      {'id': 'x_fd1_02', 'en': 'order', 'ar': 'طلب', 'phonetic': '/ˈɔːrdər/', 'example': 'I would like to order now.'},
      {'id': 'x_fd1_03', 'en': 'bill', 'ar': 'الحساب', 'phonetic': '/bɪl/', 'example': 'Can we have the bill, please?'},
      {'id': 'x_fd1_04', 'en': 'water', 'ar': 'ما', 'phonetic': '/ˈwɔːtər/', 'example': 'A bottle of water, please.'},
      {'id': 'x_fd1_05', 'en': 'chicken', 'ar': 'دجاج', 'phonetic': '/ˈtʃɪkɪn/', 'example': 'The chicken with rice is very good.'},
      {'id': 'x_fd1_06', 'en': 'salad', 'ar': 'سلطة', 'phonetic': '/ˈsæləd/', 'example': 'I will take a small salad.'},
      {'id': 'x_fd1_07', 'en': 'dessert', 'ar': 'حلوة / تحلية', 'phonetic': '/dɪˈzɜːrt/', 'example': 'Do you have a dessert today?'},
      {'id': 'x_fd1_08', 'en': 'spicy', 'ar': 'حار', 'phonetic': '/ˈspaɪsi/', 'example': 'Is this dish spicy?'},
      {'id': 'x_fd1_09', 'en': 'waiter', 'ar': 'الگارسون', 'phonetic': '/ˈweɪtər/', 'example': 'The waiter brought the menu quickly.'},
      {'id': 'x_fd1_10', 'en': 'tip', 'ar': 'بقشيش', 'phonetic': '/tɪp/', 'example': 'We left a small tip on the table.'},
    ],
    phrases: [
      {'en': 'Can I see the menu, please?', 'ar': 'عافاك واش نقدر نشوف قائمة الماكلة؟'},
      {'en': 'I would like the chicken with rice.', 'ar': 'بغيت الدجاج مع الروز.'},
      {'en': 'Is this dish spicy?', 'ar': 'واش هاد الماكلة حارة؟'},
      {'en': 'Can we have the bill, please?', 'ar': 'عافاك واش نقدر ناخد الحساب؟'},
    ],
    dialogue: [
      {'speaker': 'Waiter', 'en': 'Good evening. A table for two?', 'ar': 'مسا الخير. طاولة لجوج؟'},
      {'speaker': 'You', 'en': 'Yes, please. Near the window if possible.', 'ar': 'إيه، عافاك. حد الشرجم إلا كان ممكن.'},
      {'speaker': 'Waiter', 'en': 'Of course. Here is the menu.', 'ar': 'بالتأكيد. ها قائمة الماكلة.'},
      {'speaker': 'You', 'en': 'Thank you. What do you recommend?', 'ar': 'شكراً. شنو كتنصح؟'},
      {'speaker': 'Waiter', 'en': 'The chicken with rice is very good tonight.', 'ar': 'الدجاج مع الروز مزيان بزاف هاد الليلة.'},
      {'speaker': 'You', 'en': 'Is it spicy?', 'ar': 'واش حار؟'},
      {'speaker': 'Waiter', 'en': 'Only a little. Would you like a salad too?', 'ar': 'شوية غير. واش بغيتي سلطة حتى هي؟'},
      {'speaker': 'You', 'en': 'Yes, a small salad and a bottle of water.', 'ar': 'إيه، سلطة صغيرة وقنينة ما.'},
      {'speaker': 'Waiter', 'en': 'Very good. Anything for dessert?', 'ar': 'مزيان. شي حلوة؟'},
      {'speaker': 'You', 'en': 'Not now, thank you. Can we have the bill later?', 'ar': 'دابا لا، شكراً. واش نقدر ناخد الحساب من بعد؟'},
    ],
    exercises: [
      {'type': 'mcq', 'questionEn': 'What do you ask for at the end of the meal?', 'questionAr': 'شنو كتطلب فآخر الماكلة؟', 'options': ['The bill', 'The menu', 'The waiter', 'The kitchen'], 'correctIndex': 0},
      {'type': 'fill', 'questionEn': 'Can I see the ________, please?', 'questionAr': 'عافاك واش نقدر نشوف قائمة الماكلة؟', 'options': ['menu', 'money', 'minute', 'map'], 'correctIndex': 0},
      {'type': 'translate', 'questionEn': 'How do you say this in English?', 'questionAr': 'كيف تقول «واش هاد الماكلة حارة؟» بالإنجليزية؟', 'options': ['Is this dish spicy?', 'Is this dish sweet?', 'Is this dish ready?', 'Is this dish small?'], 'correctIndex': 0},
    ],
  );

  // ---------------------------------------------------------------------------
  // 8) الخدمة: مكالمة هاتفية
  // ---------------------------------------------------------------------------
  static const CurriculumLessonData _workPhone = CurriculumLessonData(
    id: 'x_work_02',
    topicKey: 'work',
    topicNameAr: 'الخدمة',
    topicNameEn: 'Work',
    lessonNumber: 108,
    cefrLevel: 'A2',
    titleAr: 'مكالمة فالخدمة',
    titleEn: 'A call at work',
    summaryAr: 'جاوب على التيليفون وخد رسالة وحدد موعد.',
    objectiveAr: 'تقدر تجاوب على مكالمة فالخدمة وتاخد رسالة بسيطة.',
    vocabulary: [
      {'id': 'x_wk2_01', 'en': 'hold on', 'ar': 'تسنى شوية', 'phonetic': '/hoʊld ɑːn/', 'example': 'Please hold on for a moment.'},
      {'id': 'x_wk2_02', 'en': 'call back', 'ar': 'عاود عيط', 'phonetic': '/kɔːl bæk/', 'example': 'I will call you back in ten minutes.'},
      {'id': 'x_wk2_03', 'en': 'message', 'ar': 'رسالة', 'phonetic': '/ˈmesɪdʒ/', 'example': 'Can I take a message?'},
      {'id': 'x_wk2_04', 'en': 'available', 'ar': 'متوفر / خاوي', 'phonetic': '/əˈveɪləbəl/', 'example': 'She is not available right now.'},
      {'id': 'x_wk2_05', 'en': 'meeting', 'ar': 'اجتماع', 'phonetic': '/ˈmiːtɪŋ/', 'example': 'He is in a meeting until eleven.'},
      {'id': 'x_wk2_06', 'en': 'appointment', 'ar': 'موعد', 'phonetic': '/əˈpɔɪntmənt/', 'example': 'I would like to book an appointment.'},
      {'id': 'x_wk2_07', 'en': 'spell', 'ar': 'كتب بالحروف', 'phonetic': '/spel/', 'example': 'Can you spell your name, please?'},
      {'id': 'x_wk2_08', 'en': 'line', 'ar': 'الخط', 'phonetic': '/laɪn/', 'example': 'The line is very bad today.'},
      {'id': 'x_wk2_09', 'en': 'confirm', 'ar': 'أكد', 'phonetic': '/kənˈfɜːrm/', 'example': 'I am calling to confirm the meeting.'},
      {'id': 'x_wk2_10', 'en': 'available time', 'ar': 'وقت متوفر', 'phonetic': '/əˈveɪləbəl taɪm/', 'example': 'What is your available time tomorrow?'},
    ],
    phrases: [
      {'en': 'Good morning, this is the office.', 'ar': 'صباح الخير، هادي هي المكتبة.'},
      {'en': 'Can I take a message?', 'ar': 'واش نقدر ناخد رسالة؟'},
      {'en': 'I will call you back.', 'ar': 'غادي نعاود نعيط ليك.'},
      {'en': 'Can you spell your name, please?', 'ar': 'عافاك كتب ليا سميتك بالحروف.'},
    ],
    dialogue: [
      {'speaker': 'You', 'en': 'Good morning, this is the office. How can I help you?', 'ar': 'صباح الخير، هادي هي المكتبة. كيف نقدر نعاونك؟'},
      {'speaker': 'Caller', 'en': 'Good morning. Can I speak to the manager, please?', 'ar': 'صباح الخير. واش نقدر نهضر مع المدير، عافاك؟'},
      {'speaker': 'You', 'en': 'He is in a meeting right now. Can I take a message?', 'ar': 'هو فاجتماع دابا. واش نقدر ناخد رسالة؟'},
      {'speaker': 'Caller', 'en': 'Yes, please. My name is Karim and I am calling about the order.', 'ar': 'إيه، عافاك. سميتي كريم وكنعيط على الطلبية.'},
      {'speaker': 'You', 'en': 'Can you spell your name, please?', 'ar': 'عافاك كتب ليا سميتك بالحروف.'},
      {'speaker': 'Caller', 'en': 'K A R I M.', 'ar': 'ك، أ، ر، ي، م.'},
      {'speaker': 'You', 'en': 'Thank you. When is a good time to call you back?', 'ar': 'شكراً. فوقاش مزيان نعاودو نعيطو ليك؟'},
      {'speaker': 'Caller', 'en': 'After two in the afternoon, please.', 'ar': 'من بعد جوج فالعشية، عافاك.'},
      {'speaker': 'You', 'en': 'I will tell him. Is this the best number?', 'ar': 'غادي نقول ليه. واش هادا أحسن رقم؟'},
      {'speaker': 'Caller', 'en': 'Yes, thank you very much.', 'ar': 'إيه، شكراً بزاف.'},
    ],
    exercises: [
      {'type': 'mcq', 'questionEn': 'What does hold on mean on the phone?', 'questionAr': 'شنو كتعني hold on فالتيليفون؟', 'options': ['Wait a moment', 'Hang up', 'Call later', 'Speak louder'], 'correctIndex': 0},
      {'type': 'fill', 'questionEn': 'Can I take a ________?', 'questionAr': 'واش نقدر ناخد رسالة؟', 'options': ['message', 'meeting', 'menu', 'map'], 'correctIndex': 0},
      {'type': 'translate', 'questionEn': 'How do you say this in English?', 'questionAr': 'كيف تقول «غادي نعاود نعيط ليك» بالإنجليزية؟', 'options': ['I will call you back.', 'I will come back.', 'I will pay you back.', 'I will write it down.'], 'correctIndex': 0},
    ],
  );

  // ---------------------------------------------------------------------------
  // 9) الحياة اليومية: البنك
  // ---------------------------------------------------------------------------
  static const CurriculumLessonData _dailyBank = CurriculumLessonData(
    id: 'x_daily_02',
    topicKey: 'daily',
    topicNameAr: 'الحياة اليومية',
    topicNameEn: 'Daily life',
    lessonNumber: 109,
    cefrLevel: 'A2',
    titleAr: 'فالبنك: الحساب والكاش',
    titleEn: 'At the bank: account and cash',
    summaryAr: 'فتح حساب، سحب الكاش، والبطاقة.',
    objectiveAr: 'تقدر تسول على الخدمات ديال البنك وتفتح حساب بجمل بسيطة.',
    vocabulary: [
      {'id': 'x_dl2_01', 'en': 'account', 'ar': 'حساب', 'phonetic': '/əˈkaʊnt/', 'example': 'I would like to open an account.'},
      {'id': 'x_dl2_02', 'en': 'withdraw', 'ar': 'يسحب', 'phonetic': '/wɪðˈdrɔː/', 'example': 'I want to withdraw some cash.'},
      {'id': 'x_dl2_03', 'en': 'deposit', 'ar': 'إيداع', 'phonetic': '/dɪˈpɑːzɪt/', 'example': 'I need to make a deposit today.'},
      {'id': 'x_dl2_04', 'en': 'card', 'ar': 'بطاقة', 'phonetic': '/kɑːrd/', 'example': 'My card does not work.'},
      {'id': 'x_dl2_05', 'en': 'balance', 'ar': 'الرصيد', 'phonetic': '/ˈbæləns/', 'example': 'What is my balance, please?'},
      {'id': 'x_dl2_06', 'en': 'fee', 'ar': 'عمولة', 'phonetic': '/fiː/', 'example': 'Is there a fee for this transfer?'},
      {'id': 'x_dl2_07', 'en': 'transfer', 'ar': 'تحويل', 'phonetic': '/ˈtrænsfɜːr/', 'example': 'I would like to make a transfer.'},
      {'id': 'x_dl2_08', 'en': 'ID card', 'ar': 'بطاقة التعريف', 'phonetic': '/aɪ diː kɑːrd/', 'example': 'Please bring your ID card.'},
      {'id': 'x_dl2_09', 'en': 'sign', 'ar': 'وقع', 'phonetic': '/saɪn/', 'example': 'Please sign here.'},
      {'id': 'x_dl2_10', 'en': 'branch', 'ar': 'فرع / وكالة', 'phonetic': '/bræntʃ/', 'example': 'The nearest branch is in the centre.'},
    ],
    phrases: [
      {'en': 'I would like to open an account.', 'ar': 'بغيت نفتح حساب.'},
      {'en': 'What is my balance?', 'ar': 'شحال الرصيد ديالي؟'},
      {'en': 'My card does not work.', 'ar': 'البطاقة ديالي ما كتخدمش.'},
      {'en': 'Is there a fee?', 'ar': 'واش كاينة عمولة؟'},
    ],
    dialogue: [
      {'speaker': 'Clerk', 'en': 'Good morning. How can I help you?', 'ar': 'صباح الخير. كيف نقدر نعاونك؟'},
      {'speaker': 'You', 'en': 'Good morning. I would like to open an account.', 'ar': 'صباح الخير. بغيت نفتح حساب.'},
      {'speaker': 'Clerk', 'en': 'Do you have your ID card with you?', 'ar': 'واش معاك بطاقة التعريف؟'},
      {'speaker': 'You', 'en': 'Yes, here it is.', 'ar': 'إيه، ها هي.'},
      {'speaker': 'Clerk', 'en': 'Thank you. Please sign here.', 'ar': 'شكراً. وقع هنا، عافاك.'},
      {'speaker': 'You', 'en': 'Is there a fee for the card?', 'ar': 'واش كاينة عمولة على البطاقة؟'},
      {'speaker': 'Clerk', 'en': 'The first card is free.', 'ar': 'البطاقة الأولى بالمجان.'},
      {'speaker': 'You', 'en': 'Good. Can I withdraw cash today?', 'ar': 'مزيان. واش نقدر نسحب كاش اليوم؟'},
      {'speaker': 'Clerk', 'en': 'Yes, at the machine outside or here at the desk.', 'ar': 'إيه، من الماكينة اللي برا ولا هنا فالبانكة.'},
      {'speaker': 'You', 'en': 'Thank you. What is my balance now?', 'ar': 'شكراً. شحال الرصيد ديالي دابا؟'},
    ],
    exercises: [
      {'type': 'mcq', 'questionEn': 'What do you do to take money out?', 'questionAr': 'شنو كتدير باش تخرج الفلوس؟', 'options': ['Withdraw', 'Deposit', 'Sign', 'Transfer'], 'correctIndex': 0},
      {'type': 'fill', 'questionEn': 'Please ________ here.', 'questionAr': 'وقع هنا، عافاك.', 'options': ['sign', 'sing', 'sit', 'send'], 'correctIndex': 0},
      {'type': 'translate', 'questionEn': 'How do you say this in English?', 'questionAr': 'كيف تقول «بغيت نفتح حساب» بالإنجليزية؟', 'options': ['I would like to open an account.', 'I would like to open a window.', 'I would like to close the door.', 'I would like to change the card.'], 'correctIndex': 0},
    ],
  );

  // ---------------------------------------------------------------------------
  // 10) التقنية: مشكل فالإنترنت
  // ---------------------------------------------------------------------------
  static const CurriculumLessonData _techSupport = CurriculumLessonData(
    id: 'x_tech_01',
    topicKey: 'tech',
    topicNameAr: 'التقنية',
    topicNameEn: 'Technology',
    lessonNumber: 110,
    cefrLevel: 'A2',
    titleAr: 'مشكل فالإنترنت',
    titleEn: 'An internet problem',
    summaryAr: 'شرح المشكل، إعادة التشغيل، والمهلة.',
    objectiveAr: 'تقدر تشرح مشكل تقني بسيط وتفهم الحل.',
    vocabulary: [
      {'id': 'x_tc1_01', 'en': 'connection', 'ar': 'الاتصال', 'phonetic': '/kəˈnekʃən/', 'example': 'The connection is very slow today.'},
      {'id': 'x_tc1_02', 'en': 'restart', 'ar': 'عاود شعل', 'phonetic': '/riːˈstɑːrt/', 'example': 'Please restart the router.'},
      {'id': 'x_tc1_03', 'en': 'password', 'ar': 'كلمة السر', 'phonetic': '/ˈpæswɜːrd/', 'example': 'I forgot my password.'},
      {'id': 'x_tc1_04', 'en': 'device', 'ar': 'جهاز', 'phonetic': '/dɪˈvaɪs/', 'example': 'The problem is on one device only.'},
      {'id': 'x_tc1_05', 'en': 'update', 'ar': 'تحديث', 'phonetic': '/ˈʌpdeɪt/', 'example': 'The app needs an update.'},
      {'id': 'x_tc1_06', 'en': 'screen', 'ar': 'الشاشة', 'phonetic': '/skriːn/', 'example': 'The screen stays black.'},
      {'id': 'x_tc1_07', 'en': 'charger', 'ar': 'الشارجور', 'phonetic': '/ˈtʃɑːrdʒər/', 'example': 'My charger is not working.'},
      {'id': 'x_tc1_08', 'en': 'error message', 'ar': 'رسالة خطأ', 'phonetic': '/ˈerər ˈmesɪdʒ/', 'example': 'An error message appears on the screen.'},
      {'id': 'x_tc1_09', 'en': 'try again', 'ar': 'عاود جرب', 'phonetic': '/traɪ əˈɡen/', 'example': 'Please try again in a minute.'},
      {'id': 'x_tc1_10', 'en': 'support', 'ar': 'الدعم', 'phonetic': '/səˈpɔːrt/', 'example': 'I called support for help.'},
    ],
    phrases: [
      {'en': 'The internet is very slow.', 'ar': 'الإنترنت بطيء بزاف.'},
      {'en': 'I cannot connect to the wifi.', 'ar': 'ما نقدرش نتصل بالويفي.'},
      {'en': 'There is an error message.', 'ar': 'كاينة رسالة خطأ.'},
      {'en': 'Can you help me, please?', 'ar': 'واش تقدر تعاوني، عافاك؟'},
    ],
    dialogue: [
      {'speaker': 'Support', 'en': 'Good afternoon. What is the problem?', 'ar': 'مسا الخير. شنو المشكل؟'},
      {'speaker': 'You', 'en': 'Good afternoon. The internet is very slow since this morning.', 'ar': 'مسا الخير. الإنترنت بطيء بزاف من الصباح.'},
      {'speaker': 'Support', 'en': 'Is it slow on every device?', 'ar': 'واش بطيء فكل الأجهزة؟'},
      {'speaker': 'You', 'en': 'No, only on my phone. The laptop is fine.', 'ar': 'لا، غير فالتيليفون ديالي. اللابتوب مزيان.'},
      {'speaker': 'Support', 'en': 'Can you try to restart the wifi on the phone?', 'ar': 'واش تقدر تعاود تشعل الويفي فالتيليفون؟'},
      {'speaker': 'You', 'en': 'I tried, but it did not help.', 'ar': 'جربت، ولكن ما عاونش.'},
      {'speaker': 'Support', 'en': 'Is the app updated?', 'ar': 'واش التطبيق محدّث؟'},
      {'speaker': 'You', 'en': 'No, I did not update it.', 'ar': 'لا، ما حدّثتوش.'},
      {'speaker': 'Support', 'en': 'Please update it and try again.', 'ar': 'عافاك حدّثو وعاود جرب.'},
      {'speaker': 'You', 'en': 'Thank you. I will call back if it stays slow.', 'ar': 'شكراً. غادي نعاود نعيط إلا بقا بطيء.'},
    ],
    exercises: [
      {'type': 'mcq', 'questionEn': 'What do you do when something does not work?', 'questionAr': 'شنو كتدير ملي شي حاجة ما كتخدمش؟', 'options': ['Restart it', 'Sell it', 'Eat it', 'Paint it'], 'correctIndex': 0},
      {'type': 'fill', 'questionEn': 'Please ________ the router.', 'questionAr': 'عاود شعل الراوتر، عافاك.', 'options': ['restart', 'rest', 'return', 'repeat'], 'correctIndex': 0},
      {'type': 'translate', 'questionEn': 'How do you say this in English?', 'questionAr': 'كيف تقول «ما نقدرش نتصل بالويفي» بالإنجليزية؟', 'options': ['I cannot connect to the wifi.', 'I cannot open the window.', 'I cannot find the wifi.', 'I cannot pay the bill.'], 'correctIndex': 0},
    ],
  );
}
