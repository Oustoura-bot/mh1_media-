export interface TravelVocabItem {
  id: string;
  wordEn: string;
  phonetic: string;
  meaningAr: string;
  partOfSpeech: string;
  exampleSentenceEn: string;
  exampleSentenceAr: string;
  collocationEn: string;
  collocationAr: string;
}

export interface TravelPhraseItem {
  id: string;
  phraseEn: string;
  phraseAr: string;
  usageNoteAr: string;
}

export interface DialogueLine {
  speaker: string;
  textEn: string;
  textAr: string;
}

export interface TravelDialogue {
  id: string;
  titleAr: string;
  lines: DialogueLine[];
}

export interface TravelLesson {
  id: string;
  unitNumber: number;
  lessonNumber: number;
  titleAr: string;
  titleEn: string;
  cefrLevel: 'A1' | 'A2' | 'B1' | 'B2';
  targetSkill: string;
  estimatedMinutes: number;
  summaryAr: string;
  vocabulary: TravelVocabItem[];
  phrases: TravelPhraseItem[];
  dialogue: TravelDialogue;
}

export const travelLessons: TravelLesson[] = [
  // A1: At the Airport: Boarding Pass & Luggage
  {
    id: 'travel_lesson_a1_01',
    unitNumber: 1,
    lessonNumber: 1,
    titleAr: 'في المطار: بطاقة الصعود، الأمتعة، وبوابة المغادرة',
    titleEn: 'At the Airport: Boarding Pass & Luggage',
    cefrLevel: 'A1',
    targetSkill: 'vocabulary',
    estimatedMinutes: 15,
    summaryAr: 'المفردات الأساسية للتعامل في المطار الدولي: جواز السفر، بطاقة الصعود، فحص الأمتعة، والوصول للبوابة.',
    vocabulary: [
      {
        id: 'tr_v_01',
        wordEn: 'passport',
        phonetic: '/ˈpɑːs.pɔːt/',
        meaningAr: 'جواز سفر',
        partOfSpeech: 'noun',
        exampleSentenceEn: 'Please show your passport and boarding pass at the gate.',
        exampleSentenceAr: 'يرجى إبراز جواز سفرك وبطاقة صعود الطائرة عند البوابة.',
        collocationEn: 'valid passport',
        collocationAr: 'جواز سفر ساري المفعول',
      },
      {
        id: 'tr_v_02',
        wordEn: 'boarding pass',
        phonetic: '/ˈbɔː.dɪŋ ˌpɑːs/',
        meaningAr: 'بطاقة صعود الطائرة',
        partOfSpeech: 'noun',
        exampleSentenceEn: 'You can download your mobile boarding pass to your phone.',
        exampleSentenceAr: 'يمكنك تنزيل بطاقة صعود الطائرة الإلكترونية على هاتفك.',
        collocationEn: 'print boarding pass',
        collocationAr: 'طباعة بطاقة الصعود',
      },
      {
        id: 'tr_v_03',
        wordEn: 'luggage',
        phonetic: '/ˈlʌɡ.ɪdʒ/',
        meaningAr: 'الأمتعة / الحقائب',
        partOfSpeech: 'noun',
        exampleSentenceEn: 'Make sure your luggage does not exceed twenty kilograms.',
        exampleSentenceAr: 'تأكد من أن أمتعتك لا تتجاوز عشرين كيلوغراماً.',
        collocationEn: 'hand luggage',
        collocationAr: 'حقيبة اليد المسموح بها في المقصورة',
      },
      {
        id: 'tr_v_04',
        wordEn: 'departure gate',
        phonetic: '/dɪˈpɑː.tʃər ɡeɪt/',
        meaningAr: 'بوابة المغادرة',
        partOfSpeech: 'noun',
        exampleSentenceEn: 'Our flight departs from gate number fourteen.',
        exampleSentenceAr: 'تغادر رحلتنا من البوابة رقم أربعة عشر.',
        collocationEn: 'board at gate',
        collocationAr: 'الصعود عند البوابة',
      },
      {
        id: 'tr_v_05',
        wordEn: 'flight attendant',
        phonetic: '/ˈflaɪt əˌten.dənt/',
        meaningAr: 'مضيف / مضيفة طيران',
        partOfSpeech: 'noun',
        exampleSentenceEn: 'The flight attendant served refreshments during the flight.',
        exampleSentenceAr: 'قدّم مضيف الطيران المشروبات الخفيفة أثناء الرحلة.',
        collocationEn: 'call flight attendant',
        collocationAr: 'استدعاء مضيف الطيران',
      },
      {
        id: 'tr_v_06',
        wordEn: 'security check',
        phonetic: '/sɪˈkjʊə.rə.ti tʃek/',
        meaningAr: 'نقطة التفتيش الأمني',
        partOfSpeech: 'noun',
        exampleSentenceEn: 'Remove your belt and laptop before the security check.',
        exampleSentenceAr: 'انزع حزامك وأخرج حاسوبك قبل الفحص الأمني.',
        collocationEn: 'pass security check',
        collocationAr: 'اجتياز التفتيش الأمني',
      },
    ],
    phrases: [
      {
        id: 'tr_p_01',
        phraseEn: 'I have a window seat, please',
        phraseAr: 'أفضل مقعداً بجانب النافذة، من فضلك',
        usageNoteAr: 'طلب شائع عند مكتب تسجيل الدخول بالمطار (Check-in desk).',
      },
      {
        id: 'tr_p_02',
        phraseEn: 'Where is the baggage claim area?',
        phraseAr: 'أين تقع منطقة استلام الأمتعة؟',
        usageNoteAr: 'سؤال أساسي عند الوصول إلى مطار الوجهة الجديدة.',
      },
      {
        id: 'tr_p_03',
        phraseEn: 'Is this bag considered carry-on?',
        phraseAr: 'هل تعتبر هذه الحقيبة مسموحة داخل المقصورة؟',
        usageNoteAr: 'Carry-on هي الحقيبة المحمولة باليد دون شحن في باطن الطائرة.',
      },
    ],
    dialogue: {
      id: 'tr_d_01',
      titleAr: 'تسجيل الدخول في مطار هيثرو الدولي (Check-in Desk)',
      lines: [
        { speaker: 'Agent', textEn: 'Good morning! May I see your passport and flight booking?', textAr: 'صباح الخير! هل يمكنني رؤية جواز سفرك وحجز الرحلة؟' },
        { speaker: 'Traveler', textEn: 'Good morning. Here is my passport and e-ticket.', textAr: 'صباح الخير. تفضل، هذا جواز سفري وتذكرتي الإلكترونية.' },
        { speaker: 'Agent', textEn: 'Thank you. Do you have any luggage to check in today?', textAr: 'شكراً لك. هل لديك أي حقائب ترغب في شحنها اليوم؟' },
        { speaker: 'Traveler', textEn: 'Yes, just this one suitcase, and I have one carry-on bag.', textAr: 'نعم، هذه الحقيبة الكبيرة فقط، ومعي حقيبة يد واحدة.' },
        { speaker: 'Agent', textEn: 'Place it on the scale, please. Perfect, twenty kilograms.', textAr: 'ضعها على الميزان من فضلك. ممتاز، عشرون كيلوغراماً.' },
        { speaker: 'Agent', textEn: 'Here is your boarding pass. Gate 22 opens at ten thirty.', textAr: 'تفضل بطاقة الصعود. البوابة 22 تفتح في العاشرة والنصف.' },
      ],
    },
  },

  // A2: Hotel Check-in & Directions
  {
    id: 'travel_lesson_a2_01',
    unitNumber: 1,
    lessonNumber: 2,
    titleAr: 'إجراءات الفندق، حجز الغرفة، وسؤال الاتجاهات',
    titleEn: 'Hotel Check-in, Reservations & Asking for Directions',
    cefrLevel: 'A2',
    targetSkill: 'reading_vocabulary',
    estimatedMinutes: 15,
    summaryAr: 'تسجيل الوصول في الفندق، الاستفسار عن الإفطار والواي فاي، وطلب الاتجاهات في شوارع المدينة.',
    vocabulary: [
      {
        id: 'tr_v_07',
        wordEn: 'reservation',
        phonetic: '/ˌrez.əˈveɪ.ʃən/',
        meaningAr: 'حجز مسبق (غرفة / طاولة)',
        partOfSpeech: 'noun',
        exampleSentenceEn: 'I have a hotel reservation for three nights under the name Smith.',
        exampleSentenceAr: 'لدي حجز فندقي لثلاث ليالٍ باسم سميث.',
        collocationEn: 'confirm reservation',
        collocationAr: 'تأكيد الحجز',
      },
      {
        id: 'tr_v_08',
        wordEn: 'reception',
        phonetic: '/rɪˈsep.ʃən/',
        meaningAr: 'مكتب الاستقبال',
        partOfSpeech: 'noun',
        exampleSentenceEn: 'Please leave your room key card at reception when checking out.',
        exampleSentenceAr: 'يرجى ترك بطاقة مفتاح الغرفة في الاستقبال عند المغادرة.',
        collocationEn: 'front desk reception',
        collocationAr: 'مكتب الاستقبال الرئيسي',
      },
      {
        id: 'tr_v_09',
        wordEn: 'amenities',
        phonetic: '/əˈmiː.nə.tiz/',
        meaningAr: 'المرافق والخدمات المتاحة بالفندق',
        partOfSpeech: 'noun',
        exampleSentenceEn: 'The hotel offers great amenities including a gym and free breakfast.',
        exampleSentenceAr: 'يقدم الفندق مرافق رائعة تشمل صالة رياضية وإفطاراً مجانياً.',
        collocationEn: 'hotel amenities',
        collocationAr: 'مرافق الفندق',
      },
      {
        id: 'tr_v_10',
        wordEn: 'crossroad',
        phonetic: '/ˈkrɒs.rəʊd/',
        meaningAr: 'تقاطع طرق',
        partOfSpeech: 'noun',
        exampleSentenceEn: 'Turn right at the second crossroad to find the museum.',
        exampleSentenceAr: 'انعطف يميناً عند التقاطع الثاني لتجد المتحف.',
        collocationEn: 'busy crossroad',
        collocationAr: 'تقاطع مزدحم',
      },
      {
        id: 'tr_v_11',
        wordEn: 'shuttle',
        phonetic: '/ˈʃʌt.əl/',
        meaningAr: 'حافلة نقل ترددية مجانية',
        partOfSpeech: 'noun',
        exampleSentenceEn: 'Does the hotel provide a complimentary airport shuttle?',
        exampleSentenceAr: 'هل يوفر الفندق حافلة ترددية مجانية إلى المطار؟',
        collocationEn: 'airport shuttle',
        collocationAr: 'حافلة المطار',
      },
      {
        id: 'tr_v_12',
        wordEn: 'receipt',
        phonetic: '/rɪˈsiːt/',
        meaningAr: 'إيصال دفع / فاتورة',
        partOfSpeech: 'noun',
        exampleSentenceEn: 'Could you print an itemized receipt for my expenses?',
        exampleSentenceAr: 'هل يمكنك طباعة إيصال مفصل لمصاريفي؟',
        collocationEn: 'payment receipt',
        collocationAr: 'إيصال السداد',
      },
    ],
    phrases: [
      {
        id: 'tr_p_04',
        phraseEn: 'What time is check-out tomorrow?',
        phraseAr: 'في أي ساعة يحين موعد تسجيل المغادرة غداً؟',
        usageNoteAr: 'سؤال ضروري لتجنب دفع غرامة التأخير في الفندق.',
      },
      {
        id: 'tr_p_05',
        phraseEn: 'Could you recommend an authentic local restaurant?',
        phraseAr: 'هل يمكنك التوصية بمطعم محلي أصيل؟',
        usageNoteAr: 'سؤال كلاسيكي لموظف الاستقبال للحصول على أفضل تجربة طعام محلية.',
      },
      {
        id: 'tr_p_06',
        phraseEn: 'How do I get to the city center on foot?',
        phraseAr: 'كيف أصل إلى مركز المدينة سيراً على الأقدام؟',
        usageNoteAr: 'طريقة مهذبة لسؤال أحد المارة عن الاتجاهات.',
      },
    ],
    dialogue: {
      id: 'tr_d_02',
      titleAr: 'تسجيل الوصول في فندق وسط المدينة (Hotel Check-in)',
      lines: [
        { speaker: 'Receptionist', textEn: 'Welcome to Grand Plaza! How may I assist you?', textAr: 'أهلاً بك في غراند بلازا! كيف يمكنني مساعدتك؟' },
        { speaker: 'Guest', textEn: 'Hi, I have a reservation under the name Tariq Mansour.', textAr: 'مرحباً، لدي حجز باسم طارق منصور.' },
        { speaker: 'Receptionist', textEn: 'Yes, Mr. Mansour, a deluxe room with city view for four nights.', textAr: 'نعم سيد منصور، غرفة ديلوكس بإطلالة على المدينة لأربع ليالٍ.' },
        { speaker: 'Guest', textEn: 'That is correct. Is breakfast included in the booking?', textAr: 'هذا صحيح. هل وجبة الإفطار مشمولة في الحجز؟' },
        { speaker: 'Receptionist', textEn: 'Yes, served daily from seven to ten thirty in the main restaurant.', textAr: 'نعم، يقدم يومياً من السابعة حتى العاشرة والنصف في المطعم الرئيسي.' },
        { speaker: 'Receptionist', textEn: 'Here are your room key cards on the sixth floor. Enjoy your stay!', textAr: 'تفضل بطاقات مفتاح غرفتك في الطابق السادس. إقامة سعيدة!' },
      ],
    },
  },

  // B1: Tours & Cultural Exploration
  {
    id: 'travel_lesson_b1_01',
    unitNumber: 2,
    lessonNumber: 1,
    titleAr: 'الجولات السياحية، حجز الأنشطة، والتفاعل الثقافي',
    titleEn: 'Guided Tours, Cultural Activities & Local Interaction',
    cefrLevel: 'B1',
    targetSkill: 'grammar_vocabulary',
    estimatedMinutes: 20,
    summaryAr: 'حجز الجولات السياحية، الاستفسار عن المعالم التاريخية، التفاوض المهذب، وفهم إرشادات المرشد السياحي.',
    vocabulary: [
      {
        id: 'tr_v_13',
        wordEn: 'itinerary',
        phonetic: '/aɪˈtɪn.ər.ər.i/',
        meaningAr: 'جدول / خط سير الرحلة التفصيلي',
        partOfSpeech: 'noun',
        exampleSentenceEn: 'Our daily itinerary includes visits to ancient castles and botanical gardens.',
        exampleSentenceAr: 'يشمل خط سير رحلتنا اليومي زيارة القلاع القديمة والحدائق النباتية.',
        collocationEn: 'travel itinerary',
        collocationAr: 'خطة مسار السفر',
      },
      {
        id: 'tr_v_14',
        wordEn: 'heritage site',
        phonetic: '/ˈher.ɪ.tɪdʒ saɪt/',
        meaningAr: 'موقع أثري / تراثي تاريخي',
        partOfSpeech: 'noun',
        exampleSentenceEn: 'This ancient temple is recognized as a UNESCO World Heritage site.',
        exampleSentenceAr: 'تم تصنيف هذا المعبد القديم كموقع تراث عالمي لليونسكو.',
        collocationEn: 'cultural heritage',
        collocationAr: 'تراث ثقافي',
      },
      {
        id: 'tr_v_15',
        wordEn: 'guided tour',
        phonetic: '/ˌɡaɪ.dɪd ˈtʊər/',
        meaningAr: 'جولة سياحية بصحبة مرشد',
        partOfSpeech: 'noun',
        exampleSentenceEn: 'We booked a guided tour to learn about the architectural history.',
        exampleSentenceAr: 'حجزنا جولة مع مرشد للتعرف على تاريخ الهندسة المعمارية.',
        collocationEn: 'book a guided tour',
        collocationAr: 'حجز جولة بمرشد',
      },
      {
        id: 'tr_v_16',
        wordEn: 'currency exchange',
        phonetic: '/ˈkʌr.ən.si ɪksˌtʃeɪndʒ/',
        meaningAr: 'صرافة وتحويل العملات',
        partOfSpeech: 'noun',
        exampleSentenceEn: 'Look for an official bank to get a fair currency exchange rate.',
        exampleSentenceAr: 'ابحث عن بنك رسمي للحصول على سعر صرف عملات عادل.',
        collocationEn: 'exchange rate',
        collocationAr: 'سعر صرف العملة',
      },
      {
        id: 'tr_v_17',
        wordEn: 'customs',
        phonetic: '/ˈkʌs.təmz/',
        meaningAr: 'الجمارك وتفتيش الحدود',
        partOfSpeech: 'noun',
        exampleSentenceEn: 'You must declare any commercial merchandise at customs.',
        exampleSentenceAr: 'يجب عليك التصريح عن أي بضائع تجارية لدى الجمارك.',
        collocationEn: 'clear customs',
        collocationAr: 'إنهاء الإجراءات الجمركية',
      },
      {
        id: 'tr_v_18',
        wordEn: 'hospitality',
        phonetic: '/ˌhɒs.pɪˈtæl.ə.ti/',
        meaningAr: 'كرم الضيافة وحسن الاستقبال',
        partOfSpeech: 'noun',
        exampleSentenceEn: 'The warmth and hospitality of the local villagers made our trip unforgettable.',
        exampleSentenceAr: 'جعل دفء وكرم ضيافة القرويين المحليين رحلتنا لا تُنسى.',
        collocationEn: 'generous hospitality',
        collocationAr: 'كرم ضيافة سخي',
      },
    ],
    phrases: [
      {
        id: 'tr_p_07',
        phraseEn: 'Does this excursion require advance booking?',
        phraseAr: 'هل تتطلب هذه الرحلة الاستكشافية حجزاً مسبقاً؟',
        usageNoteAr: 'سؤال لمعرفة ما إذا كانت المقاعد محدودة أم يمكن الانضمام فوراً.',
      },
      {
        id: 'tr_p_08',
        phraseEn: 'Is photography permitted inside the monument?',
        phraseAr: 'هل التصوير مسموح به داخل هذا المعلم التاريخي؟',
        usageNoteAr: 'سؤال احترامي مهم في المتاحف والمواقع الأثرية.',
      },
      {
        id: 'tr_p_09',
        phraseEn: 'Could you please point it out on the map?',
        phraseAr: 'هل يمكنك تحديد موقعه على الخريطة من فضلك؟',
        usageNoteAr: 'طريقة ممتازة للتأكد من الطريق بصرياً.',
      },
    ],
    dialogue: {
      id: 'tr_d_03',
      titleAr: 'حجز جولة استكشافية في مركز الاستعلامات السياحي',
      lines: [
        { speaker: 'Tour Guide', textEn: 'Good afternoon! Are you interested in our mountain excursion or the historical walking tour?', textAr: 'مساء الخير! هل أنتم مهتمون برحلتنا الجبلية أم بالجولة التاريخية سيراً على الأقدام؟' },
        { speaker: 'Traveler', textEn: 'We would love the historical walking tour. Does it cover the old fortress?', textAr: 'نفضل الجولة التاريخية سيراً. هل تشمل زيارة الحصن القديم؟' },
        { speaker: 'Tour Guide', textEn: 'Yes, including entrance tickets and an English audio guide device.', textAr: 'نعم، وتشمل تذاكر الدخول وجهاز الإرشاد الصوتي بالإنجليزية.' },
        { speaker: 'Traveler', textEn: 'That sounds wonderful. How long does the entire tour last?', textAr: 'يبدو ذلك رائعاً. كم تستغرق الجولة بأكملها؟' },
        { speaker: 'Tour Guide', textEn: 'Approximately three hours with a scenic coffee stop in the heritage market.', textAr: 'حوالي ثلاث ساعات مع استراحة قهوة ممتعة في السوق التراثي.' },
        { speaker: 'Traveler', textEn: 'Perfect, we will book two adult tickets for tomorrow morning.', textAr: 'ممتاز، سنحجز تذكرتين لشخصين بالغين لصباح الغد.' },
      ],
    },
  },

  // B2: Travel Logistics, Consulates & Travel Insurance
  {
    id: 'travel_lesson_b2_01',
    unitNumber: 2,
    lessonNumber: 2,
    titleAr: 'إدارة طوارئ السفر، السفارات، وتأمين الرحلات',
    titleEn: 'Travel Logistics, Consulates & Travel Insurance',
    cefrLevel: 'B2',
    targetSkill: 'listening_discussion',
    estimatedMinutes: 25,
    summaryAr: 'التعامل مع فقدان الوثائق، تأخير أو إلغاء الرحلات، التواصل مع السفارة، ومطالبات التأمين الدولي.',
    vocabulary: [
      {
        id: 'tr_v_19',
        wordEn: 'compensation',
        phonetic: '/ˌkɒm.penˈseɪ.ʃən/',
        meaningAr: 'تعويض مالي قانوني عن تأخير أو ضرر',
        partOfSpeech: 'noun',
        exampleSentenceEn: 'Under airline regulations, passengers are entitled to compensation for cancellations.',
        exampleSentenceAr: 'بموجب لوائح الطيران، يحق للمسافرين الحصول على تعويض مالي عن الرحلات الملغاة.',
        collocationEn: 'claim compensation',
        collocationAr: 'المطالبة بتعويض مالي',
      },
      {
        id: 'tr_v_20',
        wordEn: 'embassy',
        phonetic: '/ˈem.bə.si/',
        meaningAr: 'سفارة الدولة الدبلوماسية',
        partOfSpeech: 'noun',
        exampleSentenceEn: 'I contacted my embassy to issue an emergency travel certificate.',
        exampleSentenceAr: 'تواصلت مع سفارتي لإصدار وثيقة سفر اضطرارية بديلة.',
        collocationEn: 'consular assistance',
        collocationAr: 'مساعدة قنصلية دبلوماسية',
      },
      {
        id: 'tr_v_21',
        wordEn: 'comprehensive policy',
        phonetic: '/ˌkɒm.prɪˈhen.sɪv ˈpɒl.ə.si/',
        meaningAr: 'وثيقة تأمين سفر شاملة',
        partOfSpeech: 'noun',
        exampleSentenceEn: 'Always purchase a comprehensive travel insurance policy covering medical emergencies.',
        exampleSentenceAr: 'اشترِ دائماً وثيقة تأمين سفر شاملة تغطي الطوارئ الطبية.',
        collocationEn: 'insurance coverage',
        collocationAr: 'تغطية تأمينية',
      },
      {
        id: 'tr_v_22',
        wordEn: 'quarantine',
        phonetic: '/ˈkwɒr.ən.tiːn/',
        meaningAr: 'حجر صحي وقائي للركاب',
        partOfSpeech: 'noun',
        exampleSentenceEn: 'Certain international destinations require strict sanitary health documentation.',
        exampleSentenceAr: 'تتطلب بعض الوجهات الدولية وثائق وفحوصات صحية وقائية صارمة.',
        collocationEn: 'health quarantine',
        collocationAr: 'حجر صحي',
      },
      {
        id: 'tr_v_23',
        wordEn: 'discrepancy',
        phonetic: '/dɪˈskrep.ən.si/',
        meaningAr: 'تعارض أو اختلاف في البيانات والأسماء',
        partOfSpeech: 'noun',
        exampleSentenceEn: 'There was a slight name discrepancy between the ticket and the passport.',
        exampleSentenceAr: 'كان هناك اختلاف طفيف في تهجئة الاسم بين التذكرة وجواز السفر.',
        collocationEn: 'resolve discrepancy',
        collocationAr: 'تسوية وحل التعارض في البيانات',
      },
      {
        id: 'tr_v_24',
        wordEn: 'unforeseen',
        phonetic: '/ˌʌn.fəˈsiːn/',
        meaningAr: 'ظرف طارئ غير متوقع (قوة قاهرة)',
        partOfSpeech: 'adjective',
        exampleSentenceEn: 'The flight was rerouted due to unforeseen adverse weather conditions.',
        exampleSentenceAr: 'تم تغيير مسار الرحلة بسبب ظروف جوية سيئة غير متوقعة.',
        collocationEn: 'unforeseen circumstances',
        collocationAr: 'ظروف طارئة غير متوقعة',
      },
    ],
    phrases: [
      {
        id: 'tr_p_10',
        phraseEn: 'My flight has been overbooked; what are my rebooking options?',
        phraseAr: 'تم حجز مقاعد رحلتي بالزيادة (Overbooked)؛ ما هي خيارات إعادة الحجز المتاحة؟',
        usageNoteAr: 'Overbooking هو بيع مقاعد أكثر من طاقة الطائرة، وله تعويضات قانونية للمسافر.',
      },
      {
        id: 'tr_p_11',
        phraseEn: 'I need to file a formal property irregularity report for lost baggage',
        phraseAr: 'أحتاج إلى تقديم بلاغ رسمي (PIR) بفقدان أمتعتي',
        usageNoteAr: 'PIR هو التقرير المعتمد عالمياً في المطارات لتتبع الحقائب المفقودة.',
      },
      {
        id: 'tr_p_12',
        phraseEn: 'Could you provide written confirmation of the delay for insurance claims?',
        phraseAr: 'هل يمكنكم تزويدي بإفادة خطية تثبت سبب التأخير لمطالبة شركة التأمين؟',
        usageNoteAr: 'مستند رسمي مطلوب من شركات التأمين الدولي لصرف تعويض الفنادق وتذاكر البدائل.',
      },
    ],
    dialogue: {
      id: 'tr_d_04',
      titleAr: 'مكتب خدمة العملاء بالمطار بعد إلغاء رحلة الربط (Transit Desk)',
      lines: [
        { speaker: 'Traveler', textEn: 'Excuse me, our connecting flight to Tokyo was just cancelled due to mechanical issues.', textAr: 'عفواً، تم للتو إلغاء رحلتنا المتصلة إلى طوكيو بسبب عطل فني.' },
        { speaker: 'Airline Rep', textEn: 'I sincerely apologize for the inconvenience. Let me inspect the rebooking alternatives.', textAr: 'أعتذر بصدق عن هذا الإزعاج. دعني أفحص بدائل الرحلات المتاحة لإعادة الحجز.' },
        { speaker: 'Traveler', textEn: 'Are you providing hotel accommodation and meal vouchers during the overnight layover?', textAr: 'هل توفرون إقامة فندقية وقسائم وجبات طعام خلال فترة التوقف الليلية؟' },
        { speaker: 'Airline Rep', textEn: 'Absolutely. We will arrange a complimentary hotel room near the airport and transit shuttles.', textAr: 'بالتأكيد. سنرتب غرفة فندقية مجانية بالقرب من المطار مع حافلات النقل.' },
        { speaker: 'Traveler', textEn: 'Thank you. Could you also issue a flight disruption statement for my insurance policy?', textAr: 'شكراً جزيلاً. هل يمكنكم أيضاً إصدار إفادة اضطراب الرحلة لوثيقة التأمين الخاصة بي؟' },
        { speaker: 'Airline Rep', textEn: 'Certainly. Here are your hotel voucher, meal cards, and the stamped delay certificate.', textAr: 'بكل سرور. تفضل قسيمة الفندق، بطاقات الوجبات، وشهادة التأخير المختومة.' },
      ],
    },
  },
];
