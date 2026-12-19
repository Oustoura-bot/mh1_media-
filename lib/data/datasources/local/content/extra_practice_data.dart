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
}
