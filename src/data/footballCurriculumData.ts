export interface FootballVocabItem {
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

export interface FootballPhraseItem {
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

export interface FootballDialogue {
  id: string;
  titleAr: string;
  lines: DialogueLine[];
}

export interface FootballLesson {
  id: string;
  unitNumber: number;
  lessonNumber: number;
  titleAr: string;
  titleEn: string;
  cefrLevel: 'A1' | 'A2' | 'B1' | 'B2';
  targetSkill: string;
  estimatedMinutes: number;
  summaryAr: string;
  vocabulary: FootballVocabItem[];
  phrases: FootballPhraseItem[];
  dialogue: FootballDialogue;
}

export const footballLessons: FootballLesson[] = [
  // A1: The Pitch, Positions & Kit
  {
    id: 'football_lesson_a1_01',
    unitNumber: 1,
    lessonNumber: 1,
    titleAr: 'الملعب، مراكز اللاعبين، والمعدات الأساسية',
    titleEn: 'The Pitch, Player Positions & Match Gear',
    cefrLevel: 'A1',
    targetSkill: 'vocabulary',
    estimatedMinutes: 15,
    summaryAr: 'تعلم الأسماء الإنجليزية لأجزاء الملعب، مراكز اللاعبين (حارس، مدافع، مهاجم)، ومعدات المباراة الأساسية.',
    vocabulary: [
      {
        id: 'fb_v_01',
        wordEn: 'pitch',
        phonetic: '/pɪtʃ/',
        meaningAr: 'أرضية الملعب (العشبية)',
        partOfSpeech: 'noun',
        exampleSentenceEn: 'The players stepped onto the grass pitch before kick-off.',
        exampleSentenceAr: 'نزل اللاعبون إلى أرضية الملعب العشبية قبل ضربة البداية.',
        collocationEn: 'football pitch',
        collocationAr: 'ملعب كرة القدم',
      },
      {
        id: 'fb_v_02',
        wordEn: 'goalkeeper',
        phonetic: '/ˈɡəʊlˌkiː.pər/',
        meaningAr: 'حارس المرمى',
        partOfSpeech: 'noun',
        exampleSentenceEn: 'The goalkeeper made a brilliant diving save.',
        exampleSentenceAr: 'قام حارس المرمى بتصدٍ رائع بالارتماء.',
        collocationEn: 'keep a clean sheet',
        collocationAr: 'الحفاظ على نظافة الشباك',
      },
      {
        id: 'fb_v_03',
        wordEn: 'striker',
        phonetic: '/ˈstraɪ.kər/',
        meaningAr: 'مهاجم / رأس حربة',
        partOfSpeech: 'noun',
        exampleSentenceEn: 'The striker scored twenty goals this season.',
        exampleSentenceAr: 'سجل المهاجم عشرين هدفاً هذا الموسم.',
        collocationEn: 'clinical striker',
        collocationAr: 'مهاجم حاسم أمام المرمى',
      },
      {
        id: 'fb_v_04',
        wordEn: 'whistle',
        phonetic: '/ˈwɪs.əl/',
        meaningAr: 'صافرة الحكم',
        partOfSpeech: 'noun',
        exampleSentenceEn: 'The referee blew the final whistle to end the game.',
        exampleSentenceAr: 'أطلق الحكم صافرة النهاية لإنهاء المباراة.',
        collocationEn: 'final whistle',
        collocationAr: 'صافرة النهاية',
      },
      {
        id: 'fb_v_05',
        wordEn: 'boots',
        phonetic: '/buːts/',
        meaningAr: 'حذاء كرة القدم الرياضي',
        partOfSpeech: 'noun',
        exampleSentenceEn: 'He laced up his football boots in the locker room.',
        exampleSentenceAr: 'ربط حذاء كرة القدم الخاص به في غرفة تبديل الملابس.',
        collocationEn: 'pair of boots',
        collocationAr: 'زوج أحذية رياضية',
      },
      {
        id: 'fb_v_06',
        wordEn: 'crossbar',
        phonetic: '/ˈkrɒs.bɑːr/',
        meaningAr: 'العارضة الأفقية للمرمى',
        partOfSpeech: 'noun',
        exampleSentenceEn: 'His powerful shot rattled the crossbar.',
        exampleSentenceAr: 'تسديدته القوية هزت العارضة الأفقية.',
        collocationEn: 'hit the crossbar',
        collocationAr: 'اصطدمت بالعارضة',
      },
    ],
    phrases: [
      {
        id: 'fb_p_01',
        phraseEn: 'Kick-off is at eight o\'clock',
        phraseAr: 'ضربة البداية في الساعة الثامنة تماماً',
        usageNoteAr: 'مصطلح Kick-off يعني ركلة انطلاق المباراة.',
      },
      {
        id: 'fb_p_02',
        phraseEn: 'Pass the ball to the winger',
        phraseAr: 'مرر الكرة إلى الجناح',
        usageNoteAr: 'أمر كروي يومي لتمرير الكرة للطرف.',
      },
      {
        id: 'fb_p_03',
        phraseEn: 'Keep a clean sheet',
        phraseAr: 'حافظ على نظافة الشباك دون تلقي أهداف',
        usageNoteAr: 'تعبير كروي شهير عالمياً يعني إنهاء المباراة بشباك نظيفة (0 أهداف).',
      },
    ],
    dialogue: {
      id: 'fb_d_01',
      titleAr: 'الاستعداد لمباراة ودية في عطلة نهاية الأسبوع',
      lines: [
        { speaker: 'Sami', textEn: 'Are your boots ready for the five-a-side match?', textAr: 'هل حذاؤك جاهز لمباراة خماسية في عطلة نهاية الأسبوع؟' },
        { speaker: 'Karim', textEn: 'Yes, I packed my shin guards and water bottle.', textAr: 'نعم، وضعت واقي الساق وزجاجة الماء في حقيبتي.' },
        { speaker: 'Sami', textEn: 'Which position do you want to play today?', textAr: 'في أي مركز تريد اللعب اليوم؟' },
        { speaker: 'Karim', textEn: 'I prefer playing as a central midfielder to distribute passes.', textAr: 'أفضل اللعب كلاعب وسط ارتكاز لتوزيع التمريرات.' },
        { speaker: 'Sami', textEn: 'Great, I will start as striker up front.', textAr: 'رائع، سأبدأ أنا كمهاجم في المقدمة.' },
        { speaker: 'Karim', textEn: 'Let us warm up on the pitch before the referee arrives.', textAr: 'دعنا نجري الإحماء على أرضية الملعب قبل وصول الحكم.' },
      ],
    },
  },

  // A2: Match Incidents, Fouls & Rules
  {
    id: 'football_lesson_a2_01',
    unitNumber: 1,
    lessonNumber: 2,
    titleAr: 'أحداث المباراة، الأخطاء، وقوانين اللعبة',
    titleEn: 'Match Incidents, Fouls & Match Rules',
    cefrLevel: 'A2',
    targetSkill: 'reading_vocabulary',
    estimatedMinutes: 15,
    summaryAr: 'مصطلحات ركلات الجزاء، البطاقات، التسلل، الركنيات، والوقت الإضافي المستخدمة في التعليق الإنجليزي.',
    vocabulary: [
      {
        id: 'fb_v_07',
        wordEn: 'penalty',
        phonetic: '/ˈpen.əl.ti/',
        meaningAr: 'ركلة جزاء',
        partOfSpeech: 'noun',
        exampleSentenceEn: 'The referee awarded a penalty for handball in the box.',
        exampleSentenceAr: 'احتسب الحكم ركلة جزاء بسبب لمسة يد داخل منطقة الجزاء.',
        collocationEn: 'penalty shootout',
        collocationAr: 'ركلات الترجيح',
      },
      {
        id: 'fb_v_08',
        wordEn: 'offside',
        phonetic: '/ˌɒfˈsaɪd/',
        meaningAr: 'تسلل',
        partOfSpeech: 'adjective',
        exampleSentenceEn: 'The goal was disallowed because the attacker was offside.',
        exampleSentenceAr: 'تم إلغاء الهدف لأن المهاجم كان في موقع تسلل.',
        collocationEn: 'offside trap',
        collocationAr: 'مصيدة التسلل',
      },
      {
        id: 'fb_v_09',
        wordEn: 'stoppage time',
        phonetic: '/ˈstɒp.ɪdʒ taɪm/',
        meaningAr: 'الوقت بدل الضائع',
        partOfSpeech: 'noun',
        exampleSentenceEn: 'The fourth official signaled five minutes of stoppage time.',
        exampleSentenceAr: 'أشار الحكم الرابع إلى خمس دقائق وقتاً بدلاً للضائع.',
        collocationEn: 'injury time',
        collocationAr: 'الوقت الإضافي المحتسب',
      },
      {
        id: 'fb_v_10',
        wordEn: 'substitute',
        phonetic: '/ˈsʌb.stɪ.tʃuːt/',
        meaningAr: 'لاعب بديل / تبديل',
        partOfSpeech: 'noun',
        exampleSentenceEn: 'The coach brought on a substitute in the second half.',
        exampleSentenceAr: 'أدخل المدرب لاعباً بديلاً في الشوط الثاني.',
        collocationEn: 'super sub',
        collocationAr: 'البديل السوبر صانع الفارق',
      },
      {
        id: 'fb_v_11',
        wordEn: 'tackle',
        phonetic: '/ˈtæk.əl/',
        meaningAr: 'افتكاك الكرة / التدخل',
        partOfSpeech: 'noun / verb',
        exampleSentenceEn: 'The defender made a clean slide tackle inside the penalty area.',
        exampleSentenceAr: 'قام المدافع بافتكاك نظيف بالانزلاق داخل منطقة الجزاء.',
        collocationEn: 'slide tackle',
        collocationAr: 'تدخل انزلاقي',
      },
      {
        id: 'fb_v_12',
        wordEn: 'equalizer',
        phonetic: '/ˈiː.kwə.laɪ.zər/',
        meaningAr: 'هدف التعادل',
        partOfSpeech: 'noun',
        exampleSentenceEn: 'They scored a dramatic equalizer in the ninetieth minute.',
        exampleSentenceAr: 'سجلوا هدف تعادل دراماتيكي في الدقيقة التسعين.',
        collocationEn: 'late equalizer',
        collocationAr: 'هدف تعادل متأخر',
      },
    ],
    phrases: [
      {
        id: 'fb_p_04',
        phraseEn: 'The referee consults the VAR monitor',
        phraseAr: 'الحكم يراجع شاشة تقنية الفيديو (VAR)',
        usageNoteAr: 'تقنية حسم الحالات التحكيمية المثيرة للجدل في كرة القدم الحديثة.',
      },
      {
        id: 'fb_p_05',
        phraseEn: 'He was shown a straight red card',
        phraseAr: 'تلقى بطاقة حمراء مباشرة',
        usageNoteAr: 'عقوبة الطرد الفوري بسبب خطأ عنيف أو منع فرصة هدف محققة.',
      },
      {
        id: 'fb_p_06',
        phraseEn: 'What a dramatic comeback!',
        phraseAr: 'يا له من ريمونتادا / عودة دراماتيكية رائعة!',
        usageNoteAr: 'تعبير تعليق رياضي شهير عند قلب نتيجة المباراة من الخسارة إلى الفوز.',
      },
    ],
    dialogue: {
      id: 'fb_d_02',
      titleAr: 'نقاش مشجعين بعد نهاية الشوط الأول المثير',
      lines: [
        { speaker: 'Fan 1', textEn: 'Did you see that tackle? It was definitely inside the box!', textAr: 'هل رأيت ذلك التدخل؟ كان بالتأكيد داخل منطقة الجزاء!' },
        { speaker: 'Fan 2', textEn: 'Yes, the referee checked VAR and confirmed the penalty.', textAr: 'نعم، راجع الحكم تقنية الفيديو وأكد ركلة الجزاء.' },
        { speaker: 'Fan 1', textEn: 'Our striker calmly slotted it into the bottom corner.', textAr: 'وضعها مهاجمنا بهدوء في الزاوية السفلية.' },
        { speaker: 'Fan 2', textEn: 'How many minutes of stoppage time did they add?', textAr: 'كم دقيقة وقت بدل ضائع أضافوها؟' },
        { speaker: 'Fan 1', textEn: 'Four minutes, because of the injury review.', textAr: 'أربع دقائق، بسبب مراجعة إصابة اللاعب.' },
        { speaker: 'Fan 2', textEn: 'We need one more goal in the second half to secure the win.', textAr: 'نحتاج هدفاً آخر في الشوط الثاني لضمان الفوز.' },
      ],
    },
  },

  // B1: Tactical Formations & Match Analysis
  {
    id: 'football_lesson_b1_01',
    unitNumber: 2,
    lessonNumber: 1,
    titleAr: 'الخطط التكتيكية، تشكيلات اللعب، والتحليل الفني',
    titleEn: 'Tactical Formations & Match Analysis',
    cefrLevel: 'B1',
    targetSkill: 'grammar_vocabulary',
    estimatedMinutes: 20,
    summaryAr: 'مصطلحات التحليل التكتيكي: الضغط العالي، التشكيلة 4-3-3، المرتدات، والكرات الثابتة المستخدمة في الاستوديوهات التحليلية.',
    vocabulary: [
      {
        id: 'fb_v_13',
        wordEn: 'formation',
        phonetic: '/fɔːˈmeɪ.ʃən/',
        meaningAr: 'تشكيلة اللعب (طريقة الانتشار)',
        partOfSpeech: 'noun',
        exampleSentenceEn: 'The manager switched to a four-three-three formation to stretch the opponent.',
        exampleSentenceAr: 'تحول المدرب إلى تشكيلة 4-3-3 لتوسيع انتشار الخصم.',
        collocationEn: 'tactical formation',
        collocationAr: 'تشكيلة تكتيكية',
      },
      {
        id: 'fb_v_14',
        wordEn: 'pressing',
        phonetic: '/ˈpres.ɪŋ/',
        meaningAr: 'الضغط على حامل الكرة',
        partOfSpeech: 'noun',
        exampleSentenceEn: 'Their intense high pressing forced the defenders into making errors.',
        exampleSentenceAr: 'أجبر ضغطهم العالي والمكثف المدافعين على ارتكاب الأخطاء.',
        collocationEn: 'high pressing',
        collocationAr: 'الضغط العالي في مناطق الخصم',
      },
      {
        id: 'fb_v_15',
        wordEn: 'counter-attack',
        phonetic: '/ˈkaʊn.tər.əˌtæk/',
        meaningAr: 'هجمة مرتدة سريعة',
        partOfSpeech: 'noun',
        exampleSentenceEn: 'They absorbed pressure and hit them on the counter-attack.',
        exampleSentenceAr: 'امتصوا ضغط الخصم وباغتوهم بهجمة مرتدة سريعة.',
        collocationEn: 'lethal counter-attack',
        collocationAr: 'مرتدة قاتلة',
      },
      {
        id: 'fb_v_16',
        wordEn: 'set piece',
        phonetic: '/ˈset ˌpiːs/',
        meaningAr: 'كرة ثابتة (ركنية، ركلة حرة)',
        partOfSpeech: 'noun',
        exampleSentenceEn: 'Teams spend hours practicing set pieces during training sessions.',
        exampleSentenceAr: 'تقضي الفرق ساعات في التدرب على الكرات الثابتة أثناء الحصص التدريبية.',
        collocationEn: 'defend set pieces',
        collocationAr: 'الدفاع ضد الكرات الثابتة',
      },
      {
        id: 'fb_v_17',
        wordEn: 'possession',
        phonetic: '/pəˈzeʃ.ən/',
        meaningAr: 'الاستحواذ على الكرة',
        partOfSpeech: 'noun',
        exampleSentenceEn: 'They dominated possession with sixty-five percent of the ball.',
        exampleSentenceAr: 'فرضوا سيطرتهم على الاستحواذ بنسبة 65% من الكرة.',
        collocationEn: 'possession-based football',
        collocationAr: 'كرة قدم مبنية على الاستحواذ',
      },
      {
        id: 'fb_v_18',
        wordEn: 'overload',
        phonetic: '/ˌəʊ.vəˈləʊd/',
        meaningAr: 'خلق تفوق عددي (Overload)',
        partOfSpeech: 'noun / verb',
        exampleSentenceEn: 'The full-back overlapped to create an overload on the left flank.',
        exampleSentenceAr: 'تقدم الظهير هجومياً لخلق تفوق عددي على الجناح الأيسر.',
        collocationEn: 'flank overload',
        collocationAr: 'تفوق عددي على الطرف',
      },
    ],
    phrases: [
      {
        id: 'fb_p_07',
        phraseEn: 'Against the run of play',
        phraseAr: 'على عكس مجريات اللعب وسير المباراة',
        usageNoteAr: 'يقال عندما يسجل فريق هدفاً بينما كان الخصم هو المسيطر تماماً.',
      },
      {
        id: 'fb_p_08',
        phraseEn: 'Exploit the space behind the defensive line',
        phraseAr: 'استغل المساحات خلف خط الدفاع',
        usageNoteAr: 'توجيه تكتيكي يطلبه المدربون لضرب الدفاعات المتقدمة بالكرات الطولية.',
      },
      {
        id: 'fb_p_09',
        phraseEn: 'Compact defensive block',
        phraseAr: 'تكتل دفاعي مضغوط ومتماسك',
        usageNoteAr: 'أسلوب دفاعي منظم لتضييق المساحات بين الخطوط.',
      },
    ],
    dialogue: {
      id: 'fb_d_03',
      titleAr: 'حديث تكتيكي للمدرب بين الشوطين في غرفة الملابس',
      lines: [
        { speaker: 'Coach', textEn: 'Listen up! They are leaving huge pockets of space in the midfield.', textAr: 'أنصتوا جميعاً! إنهم يتركون مساحات شاسعة في خط الوسط.' },
        { speaker: 'Captain', textEn: 'Should we increase our pressing intensity?', textAr: 'هل نرفع من كثافة الضغط العالي؟' },
        { speaker: 'Coach', textEn: 'Yes, press their center-backs whenever they build up from the back.', textAr: 'نعم، اضغطوا على قلبي الدفاع كلما حاولوا البناء من الخلف.' },
        { speaker: 'Winger', textEn: 'Their full-back is pushing forward, leaving space behind him.', textAr: 'ظهيرهم يتقدم للأمام تاركاً مساحة فارغة خلفه.' },
        { speaker: 'Coach', textEn: 'Exactly. Look for quick diagonal balls to exploit that flank.', textAr: 'بالضبط. ابحثوا عن الكرات القطرية السريعة لاستغلال ذلك الطرف.' },
        { speaker: 'Team', textEn: 'Let us go out there and take all three points!', textAr: 'دعونا ننزل للملعب ونحصد النقاط الثلاث كاملة!' },
      ],
    },
  },

  // B2: Tactical Punditry & High Performance
  {
    id: 'football_lesson_b2_01',
    unitNumber: 2,
    lessonNumber: 2,
    titleAr: 'استوديو التحليل التكتيكي، الصحافة الرياضية، والنقاش المعمق',
    titleEn: 'Tactical Punditry, Sports Journalism & In-Depth Debates',
    cefrLevel: 'B2',
    targetSkill: 'listening_discussion',
    estimatedMinutes: 25,
    summaryAr: 'لغة المحللين العالميين: الضغط العكسي (Gegenpressing)، العائد المتوقع للأهداف (xG)، حسم البطولات، وإدارة الضغط الذهني.',
    vocabulary: [
      {
        id: 'fb_v_19',
        wordEn: 'counter-pressing',
        phonetic: '/ˈkaʊn.tər ˌpres.ɪŋ/',
        meaningAr: 'الضغط العكسي الفوري (Gegenpressing)',
        partOfSpeech: 'noun',
        exampleSentenceEn: 'Their relentless counter-pressing snuffs out counter-attacks in seconds.',
        exampleSentenceAr: 'يخمد ضغطهم العكسي الشرس الهجمات المرتدة خلال ثوانٍ معدودة.',
        collocationEn: 'immediate counter-pressing',
        collocationAr: 'ضغط عكسي فوري لاسترجاع الكرة',
      },
      {
        id: 'fb_v_20',
        wordEn: 'expected goals',
        phonetic: '/ɪkˈspek.tɪd ɡəʊlz/',
        meaningAr: 'الأهداف المتوقعة (مقياس xG الإحصائي)',
        partOfSpeech: 'noun',
        exampleSentenceEn: 'Despite losing, their expected goals tally was significantly higher.',
        exampleSentenceAr: 'على الرغم من الخسارة، كان معدل أهدافهم المتوقعة (xG) أعلى بكثير.',
        collocationEn: 'xG metric',
        collocationAr: 'مقياس جودة الفرص xG',
      },
      {
        id: 'fb_v_21',
        wordEn: 'turnover',
        phonetic: '/ˈtɜːnˌəʊ.vər/',
        meaningAr: 'خسارة الاستحواذ / قطع الكرة',
        partOfSpeech: 'noun',
        exampleSentenceEn: 'They capitalized on a costly turnover in the defensive third.',
        exampleSentenceAr: 'استغلوا خسارة فادحة للاستحواذ في الثلث الدفاعي وسجلوا.',
        collocationEn: 'high turnover',
        collocationAr: 'قطع الكرة في مناطق متقدمة',
      },
      {
        id: 'fb_v_22',
        wordEn: 'transition',
        phonetic: '/trænˈzɪʃ.ən/',
        meaningAr: 'التحول السريع (من الدفاع للهجوم أو العكس)',
        partOfSpeech: 'noun',
        exampleSentenceEn: 'Modern elite managers place enormous emphasis on offensive transitions.',
        exampleSentenceAr: 'يولي مدربو النخبة المعاصرون تركيزاً هائلاً على سرعة التحولات الهجومية.',
        collocationEn: 'defensive transition',
        collocationAr: 'التحول الدفاعي السريع',
      },
      {
        id: 'fb_v_23',
        wordEn: 'silverware',
        phonetic: '/ˈsɪl.və.weər/',
        meaningAr: 'الألقاب والبطولات والكوؤس',
        partOfSpeech: 'noun (idiomatic)',
        exampleSentenceEn: 'The club ended their five-year drought to lift major silverware.',
        exampleSentenceAr: 'أنهى النادي فترة جفاف دامت خمس سنوات ليرفع لقباً وبطولة كبرى.',
        collocationEn: 'lift silverware',
        collocationAr: 'التتويج بالألقاب والكوؤس',
      },
      {
        id: 'fb_v_24',
        wordEn: 'resilience',
        phonetic: '/rɪˈzɪl.jəns/',
        meaningAr: 'الصلابة الذهنية والقدرة على الصمود',
        partOfSpeech: 'noun',
        exampleSentenceEn: 'The squad displayed immense mental resilience after conceding early.',
        exampleSentenceAr: 'أظهرت التشكيلة صلابة ذهنية هائلة بعد استقبال هدف مبكر.',
        collocationEn: 'mental resilience',
        collocationAr: 'الصلابة والصمود الذهني',
      },
    ],
    phrases: [
      {
        id: 'fb_p_10',
        phraseEn: 'What an absolute screamer into the top corner!',
        phraseAr: 'يا لها من قذيفة صاروخية خارقة سكنت المقص العلوي!',
        usageNoteAr: 'تعبير تعليق إنجليزي شهير عن التسديدات البعيدة الصاروخية التي لا تصد.',
      },
      {
        id: 'fb_p_11',
        phraseEn: 'They decided to park the bus and protect the aggregate lead',
        phraseAr: 'قرروا ركن الحافلة (الدفاع الكامل) لحماية فارق مجموع المباراتين',
        usageNoteAr: 'Park the bus مصطلح تكتيكي عالمي شهير للدفاع المتكتل المكثف أمام المرمى.',
      },
      {
        id: 'fb_p_12',
        phraseEn: 'A tactical masterclass by the visiting manager',
        phraseAr: 'درس كروي تكتيكي رفيع المستوى من مدرب الفريق الضيف',
        usageNoteAr: 'يقال عندما يتفوق مدرب تكتيكياً بشكل كامل ومحكم على خصمه.',
      },
    ],
    dialogue: {
      id: 'fb_d_04',
      titleAr: 'استوديو التحليل الرياضي التلفزيوني بعد نهائي دوري الأبطال',
      lines: [
        { speaker: 'Presenter', textEn: 'Welcome back to the post-match studio. What defined this breathtaking final?', textAr: 'أهلاً بكم مجدداً في استوديو ما بعد المباراة. ما الذي حسم هذا النهائي الخاطف للأنفاس؟' },
        { speaker: 'Pundit 1', textEn: 'It was won in the tactical transitions. The winners disrupted every counter-attack with instant counter-pressing.', textAr: 'حُسمت في التحولات التكتيكية. عطل الفائزون كل هجمة مرتدة بضغط عكسي فوري حاسم.' },
        { speaker: 'Pundit 2', textEn: 'Look at the xG data on our tactical screen: two point four compared to zero point seven.', textAr: 'انظروا إلى بيانات الأهداف المتوقعة (xG) على شاشتنا التكتيكية: 2.4 مقابل 0.7.' },
        { speaker: 'Presenter', textEn: 'And that second goal from outside the penalty area was an absolute masterpiece.', textAr: 'والهدف الثاني من خارج منطقة الجزاء كان تحفة فنية لا تُصدق.' },
        { speaker: 'Pundit 1', textEn: 'The goalkeeper had no chance. That strike sealed the championship silverware.', textAr: 'لم تكن لدى حارس المرمى أي فرصة للتصدي. تلك التسديدة حسمت اللقب والبطولة.' },
        { speaker: 'Presenter', textEn: 'A truly deserving victory that will be remembered for decades.', textAr: 'انتصار مستحق تماماً سيظل محفوراً في الذاكرة لعقود طويلة.' },
      ],
    },
  },
];
