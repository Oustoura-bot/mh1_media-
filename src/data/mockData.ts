export interface QuizQuestionItem {
  id: string;
  skill: 'vocabulary' | 'grammar' | 'reading' | 'listening';
  level: 'A1' | 'A2' | 'B1' | 'B2';
  question: string;
  context?: string;
  options: string[];
  correct_index: number;
  explanation_ar: string;
}

export interface HobbyData {
  id: string;
  key: string;
  name_ar: string;
  name_en: string;
  icon: string;
  lessonsCount: number;
  sampleLesson: {
    title_ar: string;
    title_en: string;
    cefr_level: string;
    target_skill: string;
    estimated_minutes: number;
    vocabulary: Array<{
      word_en: string;
      phonetic: string;
      meaning_ar: string;
      part_of_speech: string;
      example_sentence_en: string;
      collocation_en: string;
    }>;
    phrases: Array<{
      phrase_en: string;
      phrase_ar: string;
      usage_note_ar: string;
    }>;
    dialogue: {
      title_ar: string;
      lines: Array<{
        speaker: string;
        line_order: number;
        text_en: string;
        text_ar: string;
      }>;
    };
    exercises: Array<{
      type: string;
      prompt_ar: string;
      correct_answer: string;
      explanation_ar: string;
    }>;
  };
}

export const CEFR_LEVELS = [
  { code: 'Pre-A1', titleAr: 'مبتدئ تمهيدي', order: 0, hoursEstimate: 0 },
  { code: 'A1', titleAr: 'مبتدئ أساسي', order: 1, hoursEstimate: 90 },
  { code: 'A2', titleAr: 'فوق المبتدئ', order: 2, hoursEstimate: 180 },
  { code: 'B1', titleAr: 'متوسط منخفض', order: 3, hoursEstimate: 350 },
  { code: 'B2', titleAr: 'فوق المتوسط', order: 4, hoursEstimate: 550 },
  { code: 'C1', titleAr: 'متقدم', order: 5, hoursEstimate: 800 },
  { code: 'C2', titleAr: 'إتقان تام', order: 6, hoursEstimate: 1100 },
];

export function calculateCefrProjection(
  currentLevelCode: string,
  targetLevelCode: string,
  days: number,
  dailyMinutes: number,
  commitmentRate = 1.0
) {
  const totalMinutes = days * dailyMinutes;
  const totalHours = totalMinutes / 60.0;
  const effectiveHours = totalHours * commitmentRate;

  const currentIdx = CEFR_LEVELS.findIndex((l) => l.code === currentLevelCode) || 0;
  const targetIdx = CEFR_LEVELS.findIndex((l) => l.code === targetLevelCode) || 4;

  const conservativeAdded = effectiveHours * 0.70;
  const optimisticAdded = effectiveHours * 1.15;

  const getLevelFromHours = (baseIdx: number, addedHours: number) => {
    let steps = 0;
    if (addedHours >= 140) steps = 3;
    else if (addedHours >= 70) steps = 2;
    else if (addedHours >= 25) steps = 1;
    const finalIdx = Math.min(CEFR_LEVELS.length - 1, baseIdx + steps);
    return CEFR_LEVELS[finalIdx];
  };

  const conservative = getLevelFromHours(currentIdx, conservativeAdded);
  const optimistic = getLevelFromHours(currentIdx, optimisticAdded);
  const target = CEFR_LEVELS[targetIdx];

  const targetHoursNeeded = Math.max(0, target.hoursEstimate - CEFR_LEVELS[currentIdx].hoursEstimate);
  const isTargetRealistic = effectiveHours >= targetHoursNeeded * 0.85;

  let explanationAr = '';
  let suggestedMilestone = target;

  if (currentIdx <= 1 && targetIdx >= 4) {
    // مبتدئ يستهدف B2 في فترة محدودة
    suggestedMilestone = currentIdx === 0 ? CEFR_LEVELS[1] : CEFR_LEVELS[2];
    explanationAr = `مرحباً بك! يتطلب الوصول إلى مستوى B2 الحقيقي ما بين 400 إلى 600 ساعة ممارسة لغوية وتفاعل مكثف. خلال خطتك الحالية (${days} يوماً بمعدل ${dailyMinutes} دقيقة يومياً = ${totalHours.toFixed(1)} ساعة إجمالية)، الهدف الواقعي والصلب هو إتقان مستوى (${suggestedMilestone.code} - ${suggestedMilestone.titleAr}) بكل ثقة، وهو إنجاز متين يمنع الإحباط ويؤسس لانطلاقة أسرع نحو الطلاقة.`;
  } else if (!isTargetRealistic) {
    suggestedMilestone = optimistic;
    explanationAr = `هدفك المستهدف (${target.code}) طموح ورائع! مع وتيرة ${dailyMinutes} دقيقة يومياً، المستوى المتوقع هو (${conservative.code})، ومع أقصى التزام يمكنك ملامسة (${optimistic.code}). نقترح جعل (${suggestedMilestone.code}) محطتك الأولى للاحتفال بإتقانها.`;
  } else {
    suggestedMilestone = target;
    explanationAr = `هدفك المستهدف (${target.code}) متناسق مع وقتك المتاح ومستواك الحالي. بالالتزام اليومي المنتظم ستصل إليه بثقة دون انقطاع.`;
  }

  // توزيع الوقت
  let distribution: Record<string, number> = {};
  if (dailyMinutes < 10) {
    const review = Math.max(2, Math.round(dailyMinutes * 0.40));
    const listening = Math.max(1, Math.round(dailyMinutes * 0.35));
    const vocab = Math.max(1, dailyMinutes - review - listening);
    distribution = {
      spaced_review: review,
      listening: listening,
      vocabulary: vocab,
      grammar: 0,
      reading: 0,
      writing_speaking: 0,
    };
  } else {
    const review = Math.round(dailyMinutes * 0.20);
    const vocab = Math.round(dailyMinutes * 0.20);
    const grammar = Math.round(dailyMinutes * 0.20);
    const listening = Math.round(dailyMinutes * 0.15);
    const reading = Math.round(dailyMinutes * 0.15);
    const writingSpeaking = Math.max(1, dailyMinutes - (review + vocab + grammar + listening + reading));
    distribution = {
      spaced_review: review,
      vocabulary: vocab,
      grammar: grammar,
      listening: listening,
      reading: reading,
      writing_speaking: writingSpeaking,
    };
  }

  return {
    conservative,
    optimistic,
    target,
    suggestedMilestone,
    totalMinutes,
    totalHours,
    isTargetRealistic,
    explanationAr,
    distribution,
  };
}

export const SAMPLE_PLACEMENT_QUESTIONS: QuizQuestionItem[] = [
  {
    id: 'q_voc_01',
    skill: 'vocabulary',
    level: 'A1',
    question: "At the airport counter: 'Excuse me, could you please show me your ________ and boarding pass?'",
    options: ['passport', 'receipt', 'remote', 'blanket'],
    correct_index: 0,
    explanation_ar: 'الكلمة المناسبة لسياق المطار ومكتب الصعود للطائرة هي passport (جواز السفر).',
  },
  {
    id: 'q_voc_02',
    skill: 'vocabulary',
    level: 'A1',
    question: "After the football match: 'Our team worked hard and managed to ________ the opening goal in the final minute.'",
    options: ['score', 'borrow', 'download', 'repair'],
    correct_index: 0,
    explanation_ar: 'في سياق كرة القدم، نستخدم الفعل score مع goal (يسجل هدفاً).',
  },
  {
    id: 'q_voc_03',
    skill: 'vocabulary',
    level: 'A1',
    question: "At the hotel reception: 'I have a ________ under the name of Omar for two nights.'",
    options: ['reservation', 'prescription', 'device', 'penalty'],
    correct_index: 0,
    explanation_ar: 'في الفندق، نستخدم كلمة reservation (حجز مسبق).',
  },
  {
    id: 'q_voc_06',
    skill: 'vocabulary',
    level: 'A2',
    question: "In a software company: 'The mobile app crashed because of an unexpected software ________ in the latest update.'",
    options: ['bug', 'stadium', 'luggage', 'recipe'],
    correct_index: 0,
    explanation_ar: 'في مصطلحات البرمجة والتكنولوجيا، bug تعني خطأ برمجي.',
  },
  {
    id: 'q_grm_01',
    skill: 'grammar',
    level: 'A1',
    question: 'Every day before work, Sami ________ a cup of black coffee while reading tech news.',
    options: ['drinks', 'drink', 'is drink', 'drank'],
    correct_index: 0,
    explanation_ar: 'مضارع بسيط مع الفاعل المفرد الغائب (Sami) يأخذ drinks مع s الشخص الثالث.',
  },
  {
    id: 'q_grm_06',
    skill: 'grammar',
    level: 'A2',
    question: 'If you install this offline translator on your mobile phone, it ________ you during your vacation.',
    options: ['will help', 'helped', 'would helped', 'helps not'],
    correct_index: 0,
    explanation_ar: 'الحالة الشرطية الأولى (First Conditional): مضارع بسيط في فعل الشرط يتبعه will + مصدر.',
  },
  {
    id: 'q_grm_09',
    skill: 'grammar',
    level: 'B2',
    question: 'Had we checked the boarding gate departure screen earlier, we ________ our connecting flight.',
    options: ['would not have missed', 'will not miss', 'did not miss', 'had not missed'],
    correct_index: 0,
    explanation_ar: 'صيغة القلب في الشرط الثالث: Had we checked ... would not have missed.',
  },
  {
    id: 'q_rd_01',
    skill: 'reading',
    level: 'A1',
    context: "Notice at London King's Cross station: 'Passengers heading to Terminal 4 must change trains at Hatton Cross. The airport shuttle bus runs every 12 minutes.'",
    question: 'Where should passengers change trains to reach Terminal 4?',
    options: ['At Hatton Cross', "At London King's Cross", 'At Terminal 2', 'On the airport shuttle'],
    correct_index: 0,
    explanation_ar: 'النص يوضح صراحة: must change trains at Hatton Cross.',
  },
  {
    id: 'q_lis_01',
    skill: 'listening',
    level: 'A1',
    context: "Audio prompt: Speaker announces flight details: 'Attention all passengers on flight QR 402 to Doha. Boarding is now commencing through Gate B14.'",
    question: 'Which boarding gate was announced in the audio message?',
    options: ['Gate B14', 'Gate D40', 'Gate A12', 'Gate C04'],
    correct_index: 0,
    explanation_ar: 'الإعلان ذكر صراحة: Gate B14.',
  },
  {
    id: 'q_lis_04',
    skill: 'listening',
    level: 'B1',
    context: "Audio prompt: Software lead speaking in a standup: 'We have resolved the cache invalidation issue, so the offline mode is now saving battery life by nearly forty percent.'",
    question: 'How much battery life was saved by resolving the offline cache issue?',
    options: ['Nearly 40 percent', 'Over 75 percent', 'Only 14 percent', 'Exactly 4 percent'],
    correct_index: 0,
    explanation_ar: 'المتحدث ذكر: saving battery life by nearly forty percent.',
  },
];

export const HOBBIES_SEED: HobbyData[] = [
  {
    id: 'hobby_travel',
    key: 'travel',
    name_ar: 'السفر والسياحة',
    name_en: 'Travel & Tourism',
    icon: 'Plane',
    lessonsCount: 1,
    sampleLesson: {
      title_ar: 'في المطار: إنهاء إجراءات السفر',
      title_en: 'At the Airport: Check-in',
      cefr_level: 'A1',
      target_skill: 'vocabulary',
      estimated_minutes: 15,
      vocabulary: [
        { word_en: 'Passport', phonetic: '/ˈpɑːspɔːt/', meaning_ar: 'جواز سفر', part_of_speech: 'noun', example_sentence_en: 'Here is my passport and ticket.', collocation_en: 'valid passport' },
        { word_en: 'Flight', phonetic: '/flaɪt/', meaning_ar: 'رحلة طيران', part_of_speech: 'noun', example_sentence_en: 'My flight departs at ten in the morning.', collocation_en: 'direct flight' },
        { word_en: 'Luggage', phonetic: '/ˈlʌɡɪdʒ/', meaning_ar: 'أمتعة وحقائب', part_of_speech: 'noun', example_sentence_en: 'I have one piece of checked luggage.', collocation_en: 'hand luggage' },
        { word_en: 'Boarding pass', phonetic: '/ˈbɔːdɪŋ pɑːs/', meaning_ar: 'بطاقة الصعود للطائرة', part_of_speech: 'noun', example_sentence_en: 'Keep your boarding pass in your hand.', collocation_en: 'print boarding pass' },
        { word_en: 'Gate', phonetic: '/ɡeɪt/', meaning_ar: 'بوابة الصعود', part_of_speech: 'noun', example_sentence_en: 'Which gate does the plane leave from?', collocation_en: 'departure gate' },
        { word_en: 'Arrival', phonetic: '/əˈraɪvəl/', meaning_ar: 'الوصول', part_of_speech: 'noun', example_sentence_en: 'The estimated arrival time is noon.', collocation_en: 'arrivals hall' },
        { word_en: 'Window seat', phonetic: '/ˈwɪndəʊ siːt/', meaning_ar: 'مقعد بجانب النافذة', part_of_speech: 'noun', example_sentence_en: 'I prefer a window seat to enjoy the view.', collocation_en: 'request a window seat' },
        { word_en: 'Delay', phonetic: '/dɪˈleɪ/', meaning_ar: 'تأخير / يتأخر', part_of_speech: 'noun', example_sentence_en: 'There is a short delay due to weather.', collocation_en: 'flight delay' },
      ],
      phrases: [
        { phrase_en: 'I would like to check in for my flight.', phrase_ar: 'أود إنهاء إجراءات السفر لرحلتي.', usage_note_ar: 'تقال لموظف الكاونتر فور وصولك للمطار.' },
        { phrase_en: 'Could I have a window seat, please?', phrase_ar: 'هل يمكنني الحصول على مقعد بجانب النافذة من فضلك؟', usage_note_ar: 'طلب مؤدب وواضح لاختيار المقعد المفضل.' },
        { phrase_en: 'How many bags can I take as carry-on?', phrase_ar: 'كم عدد الحقائب المسموح بحملها داخل مقصورة الطائرة؟', usage_note_ar: 'للاستفسار عن وزن وحجم حقائب اليد.' },
        { phrase_en: 'Where is Gate B12 located?', phrase_ar: 'أين تقع البوابة B12؟', usage_note_ar: 'للسؤال عن وجهة بوابتك بعد التفتيش الأمني.' },
        { phrase_en: 'Have a safe flight!', phrase_ar: 'أتمنى لك رحلة آمنة وسعيدة!', usage_note_ar: 'عبارة توديع تسمعها دائماً من طاقم المطار.' },
      ],
      dialogue: {
        title_ar: 'حوار في كاونتر المطار',
        lines: [
          { speaker: 'Agent', line_order: 1, text_en: 'Good morning. May I see your passport and ticket, please?', text_ar: 'صباح الخير. هل يمكنني رؤية جواز سفرك وتذكرتك من فضلك؟' },
          { speaker: 'Traveler', line_order: 2, text_en: 'Good morning! Yes, here they are.', text_ar: 'صباح الخير! نعم، تفضل ها هما.' },
          { speaker: 'Agent', line_order: 3, text_en: 'Thank you. Do you have any bags to check in today?', text_ar: 'شكراً لك. هل لديك أي حقائب لشحنها اليوم؟' },
          { speaker: 'Traveler', line_order: 4, text_en: 'Just this single suitcase, and I have one backpack with me.', text_ar: 'فقط هذه الحقيبة الكبيرة، ولدي حقيبة ظهر واحدة معي.' },
          { speaker: 'Agent', line_order: 5, text_en: 'Perfect. Here is your boarding pass. Gate B12 opens at 10:15.', text_ar: 'ممتاز. ها هي بطاقة الصعود الخاصة بك. البوابة B12 تفتح عند 10:15.' },
          { speaker: 'Traveler', line_order: 6, text_en: 'Thank you very much for your kind help!', text_ar: 'شكراً جزيلاً لك على مساعدتك الكريمة!' },
        ],
      },
      exercises: [
        { type: 'mcq', prompt_ar: 'ما هي الوثيقة الأساسية التي يسألك عنها موظف المطار أولاً؟', correct_answer: 'Passport', explanation_ar: 'Passport (جواز السفر) هو الوثيقة الرسمية الأولى للتحقق من هويتك.' },
        { type: 'word_order', prompt_ar: 'رتب الكلمات لتكوين جملة طلب مقعد النافذة:', correct_answer: 'Could I have a window seat, please?', explanation_ar: 'الترتيب القواعدي المؤدب يبدأ بـ Could I have.' },
        { type: 'dictation', prompt_ar: 'استمع إلى الجملة واكتب الكلمة الناقصة: Gate B12 opens at noon.', correct_answer: 'Gate', explanation_ar: 'Gate تعني بوابة المطار.' },
      ],
    },
  },
  {
    id: 'hobby_football',
    key: 'football',
    name_ar: 'كرة القدم والرياضة',
    name_en: 'Football & Sports',
    icon: 'Trophy',
    lessonsCount: 1,
    sampleLesson: {
      title_ar: 'في الملعب: الفريق والنتيجة',
      title_en: 'At the Stadium: Team & Score',
      cefr_level: 'A1',
      target_skill: 'vocabulary',
      estimated_minutes: 15,
      vocabulary: [
        { word_en: 'Stadium', phonetic: '/ˈsteɪdiəm/', meaning_ar: 'ملعب / استاد', part_of_speech: 'noun', example_sentence_en: 'The stadium is full of excited fans.', collocation_en: 'packed stadium' },
        { word_en: 'Score', phonetic: '/skɔː/', meaning_ar: 'يسجل / نتيجة المباراة', part_of_speech: 'verb', example_sentence_en: 'He wants to score a winning goal.', collocation_en: 'final score' },
        { word_en: 'Team', phonetic: '/tiːm/', meaning_ar: 'فريق', part_of_speech: 'noun', example_sentence_en: 'Our team wears blue jerseys.', collocation_en: 'home team' },
        { word_en: 'Referee', phonetic: '/ˌrefəˈriː/', meaning_ar: 'حكم المباراة', part_of_speech: 'noun', example_sentence_en: 'The referee blew the final whistle.', collocation_en: 'match referee' },
        { word_en: 'Goalkeeper', phonetic: '/ˈɡəʊlˌkiːpə/', meaning_ar: 'حارس المرمى', part_of_speech: 'noun', example_sentence_en: 'The goalkeeper made an incredible save.', collocation_en: 'starting goalkeeper' },
        { word_en: 'Pass', phonetic: '/pɑːs/', meaning_ar: 'يمرر / تمريرة', part_of_speech: 'verb', example_sentence_en: 'Pass the ball quickly to the striker.', collocation_en: 'accurate pass' },
        { word_en: 'Striker', phonetic: '/ˈstraɪkə/', meaning_ar: 'مهاجم صريح', part_of_speech: 'noun', example_sentence_en: 'The striker scored two brilliant goals.', collocation_en: 'top striker' },
        { word_en: 'Halftime', phonetic: '/ˈhɑːftaɪm/', meaning_ar: 'استراحة الشوطين', part_of_speech: 'noun', example_sentence_en: 'The players rested in the locker room at halftime.', collocation_en: 'reach halftime' },
      ],
      phrases: [
        { phrase_en: 'What is the current score?', phrase_ar: 'كم النتيجة الحالية للمباراة؟', usage_note_ar: 'للسؤال السريع عن نتيجة مباراة جارية.' },
        { phrase_en: 'Who scored the first goal?', phrase_ar: 'من سجل الهدف الأول؟', usage_note_ar: 'للسؤال عن هوية صاحب الهدف.' },
        { phrase_en: 'That was an amazing save!', phrase_ar: 'كان ذلك تصدياً مذهلاً لحارس المرمى!', usage_note_ar: 'تقال للإشادة بحارس المرمى.' },
        { phrase_en: 'Our team played very well tonight.', phrase_ar: 'لعب فريقنا بشكل رائع جداً هذه الليلة.', usage_note_ar: 'للإشادة بالأداء بعد المباراة.' },
        { phrase_en: 'The referee blew the whistle.', phrase_ar: 'أطلق الحكم الصافرة.', usage_note_ar: 'لوصف إيقاف اللعب أو انتهاء المباراة.' },
      ],
      dialogue: {
        title_ar: 'حوار بين مشجعين في المدرجات',
        lines: [
          { speaker: 'Zaid', line_order: 1, text_en: 'What an incredible atmosphere inside this stadium!', text_ar: 'يا لها من أجواء مذهلة داخل هذا الاستاد!' },
          { speaker: 'Tariq', line_order: 2, text_en: 'Yes! Look at our striker running with the ball.', text_ar: 'نعم! انظر إلى مهاجمنا وهو يركض بالكرة.' },
          { speaker: 'Zaid', line_order: 3, text_en: 'He needs to pass the ball right now!', text_ar: 'إنه يحتاج إلى تمرير الكرة الآن حالاً!' },
          { speaker: 'Tariq', line_order: 4, text_en: 'He shoots... and he scores! What a goal!', text_ar: 'إنه يسدد... ويسجل! يا له من هدف رائع!' },
          { speaker: 'Zaid', line_order: 5, text_en: 'That makes the score two to one for our team.', text_ar: 'هذا يجعل النتيجة هدفين لهدف لصالح فريقنا.' },
          { speaker: 'Tariq', line_order: 6, text_en: "Brilliant! Only five minutes left before the referee's whistle.", text_ar: 'رائع! بقي خمس دقائق فقط قبل صافرة الحكم النهائية.' },
        ],
      },
      exercises: [
        { type: 'mcq', prompt_ar: 'من هو اللاعب المسؤول عن حماية الشباك ومنع الأهداف؟', correct_answer: 'Goalkeeper', explanation_ar: 'Goalkeeper (حارس المرمى) هو اللاعب الذي يقف في المرمى لمنع الكرة من تجاوزه.' },
        { type: 'word_order', prompt_ar: 'رتب الكلمات للسؤال عن نتيجة اللقاء:', correct_answer: 'What is the current score?', explanation_ar: 'السؤال يبدأ بأداة الاستفهام What يتبعها is ثم the current score.' },
        { type: 'dictation', prompt_ar: 'استمع واكتب الكلمة الناقصة: The referee blew the whistle.', correct_answer: 'referee', explanation_ar: 'Referee تعني حكم المباراة.' },
      ],
    },
  },
  {
    id: 'hobby_tech',
    key: 'technology',
    name_ar: 'التكنولوجيا والبرمجة',
    name_en: 'Technology & Coding',
    icon: 'Code',
    lessonsCount: 1,
    sampleLesson: {
      title_ar: 'في العمل التقني: الحاسوب والإنترنت',
      title_en: 'In Tech Work: Computer & Internet',
      cefr_level: 'A1',
      target_skill: 'vocabulary',
      estimated_minutes: 15,
      vocabulary: [
        { word_en: 'Computer', phonetic: '/kəmˈpjuːtə/', meaning_ar: 'حاسوب / كمبيوتر', part_of_speech: 'noun', example_sentence_en: 'I turn on my computer every morning.', collocation_en: 'personal computer' },
        { word_en: 'Internet', phonetic: '/ˈɪntənet/', meaning_ar: 'شبكة الإنترنت', part_of_speech: 'noun', example_sentence_en: 'This application works completely without internet.', collocation_en: 'high-speed internet' },
        { word_en: 'Code', phonetic: '/kəʊd/', meaning_ar: 'شفرة برمجية / يبرمج', part_of_speech: 'noun', example_sentence_en: 'She writes clean and testable code.', collocation_en: 'source code' },
        { word_en: 'App', phonetic: '/æp/', meaning_ar: 'تطبيق برمجي', part_of_speech: 'noun', example_sentence_en: 'Download this offline learning app today.', collocation_en: 'mobile app' },
        { word_en: 'Password', phonetic: '/ˈpɑːswɜːd/', meaning_ar: 'كلمة مرور سرية', part_of_speech: 'noun', example_sentence_en: 'Choose a strong password with numbers and letters.', collocation_en: 'reset password' },
        { word_en: 'File', phonetic: '/faɪl/', meaning_ar: 'ملف رقمي', part_of_speech: 'noun', example_sentence_en: 'Save your file before closing the window.', collocation_en: 'save file' },
        { word_en: 'Screen', phonetic: '/skriːn/', meaning_ar: 'شاشة العرض', part_of_speech: 'noun', example_sentence_en: 'The mobile screen shows my daily progress.', collocation_en: 'touch screen' },
        { word_en: 'Database', phonetic: '/ˈdeɪtəbeɪs/', meaning_ar: 'قاعدة بيانات', part_of_speech: 'noun', example_sentence_en: 'The local SQLite database stores all lessons securely.', collocation_en: 'local database' },
      ],
      phrases: [
        { phrase_en: 'How do I save this file locally?', phrase_ar: 'كيف أقوم بحفظ هذا الملف محلياً؟', usage_note_ar: 'للسؤال عن حفظ البيانات داخل ذاكرة الجهاز.' },
        { phrase_en: 'The application runs smoothly offline.', phrase_ar: 'التطبيق يعمل بسلاسة دون اتصال بالإنترنت.', usage_note_ar: 'لوصف البرمجيات التي تعمل دون شبكة.' },
        { phrase_en: 'I need to reset my password.', phrase_ar: 'أحتاج إلى إعادة تعيين كلمة مروري.', usage_note_ar: 'شائعة عند مواجهة صعوبة في الدخول للنظام.' },
        { phrase_en: 'Please check the latest code update.', phrase_ar: 'يرجى فحص التحديث البرمجي الأخير.', usage_note_ar: 'تقال بين المبرمجين عند إنهاء ميزة جديدة.' },
        { phrase_en: 'My computer battery is low.', phrase_ar: 'بطارية حاسوبي منخفضة.', usage_note_ar: 'للتعبير عن الحاجة للشاحن.' },
      ],
      dialogue: {
        title_ar: 'حوار بين مطور ومصممة واجهات',
        lines: [
          { speaker: 'Huda', line_order: 1, text_en: 'Did you test the new offline database on the mobile device?', text_ar: 'هل اختبرت قاعدة البيانات المحلية الجديدة على الهاتف؟' },
          { speaker: 'Anas', line_order: 2, text_en: 'Yes! The lessons load instantly without any network connection.', text_ar: 'نعم! الدروس تفتح فوراً وبدون أي اتصال بالشبكة.' },
          { speaker: 'Huda', line_order: 3, text_en: 'That is wonderful. Does it store the user daily progress?', text_ar: 'هذا رائع. هل تحفظ تقدم المستخدم اليومي؟' },
          { speaker: 'Anas', line_order: 4, text_en: 'Yes, every completed lesson and vocabulary review is saved.', text_ar: 'نعم، كل درس مكتمل ومراجعة للمفردات يتم حفظها.' },
          { speaker: 'Huda', line_order: 5, text_en: 'Let us prepare the commit and push the clean code.', text_ar: 'دعنا نجهز التغييرات ونرفع الكود النظيف.' },
          { speaker: 'Anas', line_order: 6, text_en: 'Agreed. Everything is ready for the next release.', text_ar: 'متفق معك. كل شيء جاهز للإصدار القادم.' },
        ],
      },
      exercises: [
        { type: 'mcq', prompt_ar: 'ما هو المصطلح التقني للشفرة التي يكتبها المبرمج؟', correct_answer: 'Code', explanation_ar: 'Code (الكود البرمجي) هي الأوامر والتعليمات البرمجية.' },
        { type: 'word_order', prompt_ar: 'رتب الكلمات لوصف عمل التطبيق دون إنترنت:', correct_answer: 'The application runs smoothly offline.', explanation_ar: 'الفاعل The application يليه الفعل runs ثم الحال smoothly والظرف offline.' },
        { type: 'dictation', prompt_ar: 'استمع واكتب الكلمة الناقصة: The local database is fast.', correct_answer: 'database', explanation_ar: 'Database تعني قاعدة بيانات.' },
      ],
    },
  },
];
