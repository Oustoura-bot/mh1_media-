export interface TechVocabItem {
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

export interface TechPhraseItem {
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

export interface TechDialogue {
  id: string;
  titleAr: string;
  lines: DialogueLine[];
}

export interface TechLesson {
  id: string;
  unitNumber: number;
  lessonNumber: number;
  titleAr: string;
  titleEn: string;
  cefrLevel: 'A1' | 'A2' | 'B1' | 'B2';
  targetSkill: string;
  estimatedMinutes: number;
  summaryAr: string;
  vocabulary: TechVocabItem[];
  phrases: TechPhraseItem[];
  dialogue: TechDialogue;
}

export const techLessons: TechLesson[] = [
  // A1: Hardware & Devices
  {
    id: 'tech_lesson_a1_01',
    unitNumber: 1,
    lessonNumber: 1,
    titleAr: 'الأجهزة والمعدات الرقمية الأساسية',
    titleEn: 'Everyday Hardware & Devices',
    cefrLevel: 'A1',
    targetSkill: 'vocabulary',
    estimatedMinutes: 15,
    summaryAr: 'تعلم أسماء الأجهزة الإلكترونية وقطع الحاسوب التي تستخدمها يومياً وكيفية التعامل معها بالإنجليزية.',
    vocabulary: [
      {
        id: 'tech_v_01',
        wordEn: 'screen',
        phonetic: '/skriːn/',
        meaningAr: 'شاشة عرض',
        partOfSpeech: 'noun',
        exampleSentenceEn: 'The computer screen is bright and clear.',
        exampleSentenceAr: 'شاشة الحاسوب ساطعة وواضحة.',
        collocationEn: 'touch screen',
        collocationAr: 'شاشة لمس',
      },
      {
        id: 'tech_v_02',
        wordEn: 'keyboard',
        phonetic: '/ˈkiː.bɔːd/',
        meaningAr: 'لوحة مفاتيح',
        partOfSpeech: 'noun',
        exampleSentenceEn: 'I type quickly on this mechanical keyboard.',
        exampleSentenceAr: 'أنا أكتب بسرعة على لوحة المفاتيح الميكانيكية هذه.',
        collocationEn: 'wireless keyboard',
        collocationAr: 'لوحة مفاتيح لاسلكية',
      },
      {
        id: 'tech_v_03',
        wordEn: 'battery',
        phonetic: '/ˈbæt.ər.i/',
        meaningAr: 'بطارية',
        partOfSpeech: 'noun',
        exampleSentenceEn: 'My phone battery lasts for twelve hours.',
        exampleSentenceAr: 'بطارية هاتفي تدوم لمدة اثنتي عشرة ساعة.',
        collocationEn: 'low battery',
        collocationAr: 'بطارية منخفضة',
      },
      {
        id: 'tech_v_04',
        wordEn: 'charger',
        phonetic: '/ˈtʃɑː.dʒər/',
        meaningAr: 'شاحن',
        partOfSpeech: 'noun',
        exampleSentenceEn: 'Do you have a USB-C charger I can borrow?',
        exampleSentenceAr: 'هل لديك شاحن USB-C يمكنني استعارته؟',
        collocationEn: 'fast charger',
        collocationAr: 'شاحن سريع',
      },
      {
        id: 'tech_v_05',
        wordEn: 'headphones',
        phonetic: '/ˈhed.fəʊnz/',
        meaningAr: 'سماعات رأس',
        partOfSpeech: 'noun',
        exampleSentenceEn: 'Wear headphones during the online meeting.',
        exampleSentenceAr: 'ارتدِ سماعات الرأس أثناء الاجتماع عبر الإنترنت.',
        collocationEn: 'noise-cancelling headphones',
        collocationAr: 'سماعات عازلة للضوضاء',
      },
      {
        id: 'tech_v_06',
        wordEn: 'power button',
        phonetic: '/ˈpaʊər ˈbʌt.ən/',
        meaningAr: 'زر التشغيل / الطاقة',
        partOfSpeech: 'noun',
        exampleSentenceEn: 'Press and hold the power button to restart.',
        exampleSentenceAr: 'اضغط مع الاستمرار على زر التشغيل لإعادة التشغيل.',
        collocationEn: 'press power button',
        collocationAr: 'اضغط زر التشغيل',
      },
    ],
    phrases: [
      {
        id: 'tech_p_01',
        phraseEn: 'Turn on the device',
        phraseAr: 'شغّل الجهاز',
        usageNoteAr: 'فعل مركب شائع جداً لتشغيل أي جهاز إلكتروني (كمبيوتر، تلفاز، هاتف).',
      },
      {
        id: 'tech_p_02',
        phraseEn: 'Plug in the charger',
        phraseAr: 'وصّل الشاحن بالكهرباء',
        usageNoteAr: 'يستخدم عند الرغبة في إيصال الكابل بالمقبس.',
      },
      {
        id: 'tech_p_03',
        phraseEn: 'The battery is dying',
        phraseAr: 'البطارية على وشك النفاد',
        usageNoteAr: 'تعبير مجازي يومي شهير يعني أن شحن البطارية قارب على الصفر.',
      },
      {
        id: 'tech_p_04',
        phraseEn: 'Connect to Wi-Fi',
        phraseAr: 'اتصل بشبكة الواي فاي',
        usageNoteAr: 'يستخدم لطلب أو إعداد الاتصال بالإنترنت اللاسلكي.',
      },
    ],
    dialogue: {
      id: 'tech_d_01',
      titleAr: 'إعداد محطة عمل جديدة في المكتب',
      lines: [
        { speaker: 'Omar', textEn: 'Hello! Where can I plug in my laptop?', textAr: 'مرحباً! أين يمكنني توصيل حاسوبي المحمول؟' },
        { speaker: 'Sarah', textEn: 'There is a power strip under the desk.', textAr: 'يوجد موزع كهرباء تحت المكتب.' },
        { speaker: 'Omar', textEn: 'Great! Does the monitor need an HDMI cable?', textAr: 'رائع! هل تحتاج الشاشة إلى كابل HDMI؟' },
        { speaker: 'Sarah', textEn: 'Yes, and you can connect your wireless keyboard here.', textAr: 'نعم، ويمكنك توصيل لوحة المفاتيح اللاسلكية الخاصة بك هنا.' },
        { speaker: 'Omar', textEn: 'The screen looks amazing and clear.', textAr: 'تبدو الشاشة مذهلة وفائقة الوضوح.' },
        { speaker: 'Sarah', textEn: 'Enjoy your work! Let me know if you need help.', textAr: 'استمتع بعملك! أخبرني إذا احتجت إلى مساعدة.' },
      ],
    },
  },

  // A2: Software & Web
  {
    id: 'tech_lesson_a2_01',
    unitNumber: 1,
    lessonNumber: 2,
    titleAr: 'البرمجيات وتصفح الإنترنت وحل المشاكل',
    titleEn: 'Software Essentials & Troubleshooting',
    cefrLevel: 'A2',
    targetSkill: 'reading_vocabulary',
    estimatedMinutes: 15,
    summaryAr: 'التعامل مع البرامج، التحديثات الأمنية، كلمات المرور، والتواصل مع الدعم الفني لحل الأعطال البسيطة.',
    vocabulary: [
      {
        id: 'tech_v_07',
        wordEn: 'browser',
        phonetic: '/ˈbraʊ.zər/',
        meaningAr: 'متصفح الإنترنت',
        partOfSpeech: 'noun',
        exampleSentenceEn: 'Clear your browser cache to see the new design.',
        exampleSentenceAr: 'امسح ذاكرة التخزين المؤقت للمتصفح لمشاهدة التصميم الجديد.',
        collocationEn: 'web browser',
        collocationAr: 'متصفح الويب',
      },
      {
        id: 'tech_v_08',
        wordEn: 'download',
        phonetic: '/ˌdaʊnˈləʊd/',
        meaningAr: 'تنزيل / تحميل ملف',
        partOfSpeech: 'verb',
        exampleSentenceEn: 'Download the latest update from the official store.',
        exampleSentenceAr: 'نزّل آخر تحديث من المتجر الرسمي.',
        collocationEn: 'download speed',
        collocationAr: 'سرعة التنزيل',
      },
      {
        id: 'tech_v_09',
        wordEn: 'password',
        phonetic: '/ˈpɑːs.wɜːd/',
        meaningAr: 'كلمة المرور',
        partOfSpeech: 'noun',
        exampleSentenceEn: 'Always use a strong and unique password.',
        exampleSentenceAr: 'استخدم دائماً كلمة مرور قوية وفريدة.',
        collocationEn: 'strong password',
        collocationAr: 'كلمة مرور قوية',
      },
      {
        id: 'tech_v_10',
        wordEn: 'backup',
        phonetic: '/ˈbæk.ʌp/',
        meaningAr: 'نسخة احتياطية',
        partOfSpeech: 'noun',
        exampleSentenceEn: 'I keep a daily backup of all client files.',
        exampleSentenceAr: 'أحتفظ بنسخة احتياطية يومية لجميع ملفات العملاء.',
        collocationEn: 'cloud backup',
        collocationAr: 'نسخ احتياطي سحابي',
      },
      {
        id: 'tech_v_11',
        wordEn: 'freeze',
        phonetic: '/friːz/',
        meaningAr: 'يتجمد / يعلق (البرنامج)',
        partOfSpeech: 'verb',
        exampleSentenceEn: 'The application freezes when I open large files.',
        exampleSentenceAr: 'يتجمد التطبيق عندما أفتح ملفات كبيرة الحجم.',
        collocationEn: 'screen freeze',
        collocationAr: 'تجمد الشاشة',
      },
      {
        id: 'tech_v_12',
        wordEn: 'settings',
        phonetic: '/ˈset.ɪŋz/',
        meaningAr: 'الإعدادات والخيارات',
        partOfSpeech: 'noun',
        exampleSentenceEn: 'Change your privacy settings in the account menu.',
        exampleSentenceAr: 'غيّر إعدادات الخصوصية في قائمة الحساب.',
        collocationEn: 'default settings',
        collocationAr: 'الإعدادات الافتراضية',
      },
    ],
    phrases: [
      {
        id: 'tech_p_05',
        phraseEn: 'The app keeps crashing',
        phraseAr: 'التطبيق يستمر في الإغلاق المفاجئ',
        usageNoteAr: 'كلمة Crash تعني انهيار البرنامج وإغلاقه تلقائياً دون سابق إنذار.',
      },
      {
        id: 'tech_p_06',
        phraseEn: 'Check for software updates',
        phraseAr: 'تحقق من وجود تحديثات برمجية',
        usageNoteAr: 'خطوة أساسية لحل الثغرات الأمنية والأعطال البرمجية.',
      },
      {
        id: 'tech_p_07',
        phraseEn: 'Clear your cookies and cache',
        phraseAr: 'امسح ملفات تعريف الارتباط والذاكرة المؤقتة',
        usageNoteAr: 'نصيحة تقنية كلاسيكية لتسريع المتصفح والتخلص من الجلسات القديمة.',
      },
    ],
    dialogue: {
      id: 'tech_d_02',
      titleAr: 'محادثة دعم فني: حل مشكلة بطء البرنامج',
      lines: [
        { speaker: 'User', textEn: 'Hi, my browser keeps freezing when opening tabs.', textAr: 'مرحباً، متصفحي يستمر في التجمد عند فتح علامات التبويب.' },
        { speaker: 'Support', textEn: 'Have you tried restarting your browser?', textAr: 'هل جربت إعادة تشغيل المتصفح؟' },
        { speaker: 'User', textEn: 'Yes, but the issue still happens.', textAr: 'نعم، ولكن المشكلة لا تزال تحدث.' },
        { speaker: 'Support', textEn: 'Please clear your cache and check for updates.', textAr: 'يرجى مسح الذاكرة المؤقتة والتحقق من التحديثات.' },
        { speaker: 'User', textEn: 'I updated it, and now it runs much faster!', textAr: 'لقد قمت بتحديثه، والآن يعمل بسرعة أكبر بكثير!' },
        { speaker: 'Support', textEn: 'Glad to hear that. Have a wonderful day!', textAr: 'يسرني سماع ذلك. أتمنى لك يوماً رائعاً!' },
      ],
    },
  },

  // B1: Coding & APIs
  {
    id: 'tech_lesson_b1_01',
    unitNumber: 2,
    lessonNumber: 1,
    titleAr: 'تطوير البرمجيات والـ APIs وقواعد البيانات',
    titleEn: 'Software Development & API Engineering',
    cefrLevel: 'B1',
    targetSkill: 'grammar_vocabulary',
    estimatedMinutes: 20,
    summaryAr: 'مصطلحات المطورين اليومية: الدوال، المتغيرات، قواعد البيانات، مراجعة الكود، واستدعاء واجهات البرمجة.',
    vocabulary: [
      {
        id: 'tech_v_13',
        wordEn: 'function',
        phonetic: '/ˈfʌŋk.ʃən/',
        meaningAr: 'دالة برمجية / وظيفة',
        partOfSpeech: 'noun',
        exampleSentenceEn: 'This function calculates the user score and returns a boolean.',
        exampleSentenceAr: 'هذه الدالة تحسب نتيجة المستخدم وتُرجع قيمة منطقية.',
        collocationEn: 'call a function',
        collocationAr: 'استدعاء دالة',
      },
      {
        id: 'tech_v_14',
        wordEn: 'variable',
        phonetic: '/ˈveə.ri.ə.bəl/',
        meaningAr: 'متغير برمجي',
        partOfSpeech: 'noun',
        exampleSentenceEn: 'Declare a constant variable for the API endpoint URL.',
        exampleSentenceAr: 'أعلن عن متغير ثابت لرابط نقطة نهاية الـ API.',
        collocationEn: 'global variable',
        collocationAr: 'متغير عام',
      },
      {
        id: 'tech_v_15',
        wordEn: 'repository',
        phonetic: '/rɪˈpɒz.ɪ.tər.i/',
        meaningAr: 'مستودع الكود (Repo)',
        partOfSpeech: 'noun',
        exampleSentenceEn: 'Clone the Git repository to your local development machine.',
        exampleSentenceAr: 'انسخ مستودع Git إلى جهاز التطوير المحلي الخاص بك.',
        collocationEn: 'Git repository',
        collocationAr: 'مستودع جيت',
      },
      {
        id: 'tech_v_16',
        wordEn: 'endpoint',
        phonetic: '/ˈend.pɔɪnt/',
        meaningAr: 'نقطة نهاية الـ API',
        partOfSpeech: 'noun',
        exampleSentenceEn: 'The authentication endpoint returns a JWT token.',
        exampleSentenceAr: 'تُرجع نقطة نهاية المصادقة رمز JWT.',
        collocationEn: 'REST endpoint',
        collocationAr: 'نقطة نهاية REST',
      },
      {
        id: 'tech_v_17',
        wordEn: 'syntax error',
        phonetic: '/ˈsɪn.tæks ˈer.ər/',
        meaningAr: 'خطأ نحوي برمجي',
        partOfSpeech: 'noun',
        exampleSentenceEn: 'The compiler threw a syntax error because of a missing semicolon.',
        exampleSentenceAr: 'أطلق المترجم خطأً نحوياً بسبب فاصلة منقوطة مفقودة.',
        collocationEn: 'fix syntax error',
        collocationAr: 'إصلاح الخطأ النحوي',
      },
      {
        id: 'tech_v_18',
        wordEn: 'deploy',
        phonetic: '/dɪˈplɔɪ/',
        meaningAr: 'نشر البرنامج إلى السيرفر',
        partOfSpeech: 'verb',
        exampleSentenceEn: 'We will deploy the new version to production tonight.',
        exampleSentenceAr: 'سنقوم بنشر الإصدار الجديد على السيرفر الفعلي الليلة.',
        collocationEn: 'deploy to production',
        collocationAr: 'النشر على بيئة الإنتاج',
      },
    ],
    phrases: [
      {
        id: 'tech_p_08',
        phraseEn: 'Push the commit to the main branch',
        phraseAr: 'ارفع التعديلات إلى الفرع الرئيسي',
        usageNoteAr: 'مصطلح أساسي في نظام Git لمزامنة الكود مع الفريق.',
      },
      {
        id: 'tech_p_09',
        phraseEn: 'Create a pull request for code review',
        phraseAr: 'أنشئ طلب سحب (PR) لمراجعة الكود',
        usageNoteAr: 'إجراء احترافي معمول به في جميع الشركات التقنية قبل دمج الكود.',
      },
      {
        id: 'tech_p_10',
        phraseEn: 'The automated tests passed successfully',
        phraseAr: 'اجتازت الاختبارات الآلية بنجاح',
        usageNoteAr: 'تأكيد بأن الكود الجديد لم يكسر أي وظيفة سابقة.',
      },
    ],
    dialogue: {
      id: 'tech_d_03',
      titleAr: 'جلسة مراجعة كود (Code Review) بين مبرمجين',
      lines: [
        { speaker: 'Tariq', textEn: 'Hey Zaid, did you review my pull request on GitHub?', textAr: 'مرحباً زيد، هل راجعت طلب السحب الخاص بي على غيت هاب؟' },
        { speaker: 'Zaid', textEn: 'Yes, the logic is clean, but you need to handle null values.', textAr: 'نعم، المنطق البرمجي سليم، لكنك بحاجة لمعالجة القيم الفارغة (null).' },
        { speaker: 'Tariq', textEn: 'Good catch! I will add a guard clause right now.', textAr: 'ملاحظة ممتازة! سأضيف جملة حماية شرطية حالاً.' },
        { speaker: 'Zaid', textEn: 'Also, please make sure unit tests cover the new API endpoint.', textAr: 'أيضاً، يرجى التأكد من أن اختبارات الوحدة تغطي نقطة نهاية الـ API الجديدة.' },
        { speaker: 'Tariq', textEn: 'Done! All six tests passed. I just pushed the commit.', textAr: 'تم! جميع الاختبارات الستة اجتازت بنجاح. لقد قمت برفع التعديل.' },
        { speaker: 'Zaid', textEn: 'Awesome, approved! You can merge it to main.', textAr: 'رائع، تمت الموافقة! يمكنك دمجها الآن في الفرع الرئيسي.' },
      ],
    },
  },

  // B2: Cloud Architecture & AI
  {
    id: 'tech_lesson_b2_01',
    unitNumber: 2,
    lessonNumber: 2,
    titleAr: 'الحوسبة السحابية وهندسة الذكاء الاصطناعي',
    titleEn: 'Cloud Architecture & Artificial Intelligence',
    cefrLevel: 'B2',
    targetSkill: 'listening_discussion',
    estimatedMinutes: 25,
    summaryAr: 'نقاشات تقنية معقدة: زمن الاستجابة، قابلية التوسع، تدريب نماذج الذكاء الاصطناعي، والأنظمة الموزعة.',
    vocabulary: [
      {
        id: 'tech_v_19',
        wordEn: 'latency',
        phonetic: '/ˈleɪ.tən.si/',
        meaningAr: 'زمن التأخير / الاستجابة',
        partOfSpeech: 'noun',
        exampleSentenceEn: 'Using an edge CDN reduces network latency for global users.',
        exampleSentenceAr: 'استخدام شبكة CDN طرفية يقلل من زمن تأخير الشبكة للمستخدمين حول العالم.',
        collocationEn: 'low latency',
        collocationAr: 'زمن تأخير منخفض',
      },
      {
        id: 'tech_v_20',
        wordEn: 'scalability',
        phonetic: '/ˌskeɪ.ləˈbɪl.ə.ti/',
        meaningAr: 'قابلية التوسع والنمو',
        partOfSpeech: 'noun',
        exampleSentenceEn: 'Cloud microservices ensure seamless scalability during peak traffic.',
        exampleSentenceAr: 'تضمن الخدمات السحابية المصغرة قابلية توسع سلسة أثناء ذروة حركة البيانات.',
        collocationEn: 'horizontal scalability',
        collocationAr: 'توسع أفقي',
      },
      {
        id: 'tech_v_21',
        wordEn: 'machine learning',
        phonetic: '/məˈʃiːn ˈlɜː.nɪŋ/',
        meaningAr: 'تعلم الآلة',
        partOfSpeech: 'noun',
        exampleSentenceEn: 'The app uses machine learning to adapt quiz difficulty in real-time.',
        exampleSentenceAr: 'يستخدم التطبيق تعلم الآلة لتكييف صعوبة الاختبار بشكل فوري.',
        collocationEn: 'train machine learning model',
        collocationAr: 'تدريب نموذج تعلم الآلة',
      },
      {
        id: 'tech_v_22',
        wordEn: 'concurrency',
        phonetic: '/kənˈkʌr.ən.si/',
        meaningAr: 'المعالجة المتزامنة',
        partOfSpeech: 'noun',
        exampleSentenceEn: 'Go and Dart handle high concurrency with lightweight threads.',
        exampleSentenceAr: 'تتعامل لغتا Go و Dart مع التزامن العالي بخيوط معالجة خفيفة الوزن.',
        collocationEn: 'high concurrency',
        collocationAr: 'تزامن عالي',
      },
      {
        id: 'tech_v_23',
        wordEn: 'refactor',
        phonetic: '/riːˈfæk.tər/',
        meaningAr: 'إعادة هيكلة وتحسين الكود',
        partOfSpeech: 'verb',
        exampleSentenceEn: 'We need to refactor the monolithic service into modular packages.',
        exampleSentenceAr: 'نحن بحاجة لإعادة هيكلة الخدمة الأحادية إلى حزم برمجية معيارية.',
        collocationEn: 'code refactoring',
        collocationAr: 'إعادة هيكلة الشيفرة',
      },
      {
        id: 'tech_v_24',
        wordEn: 'pipeline',
        phonetic: '/ˈpaɪp.laɪn/',
        meaningAr: 'مسار عمل مؤتمت (CI/CD)',
        partOfSpeech: 'noun',
        exampleSentenceEn: 'The CI/CD pipeline runs unit tests before building the Android APK.',
        exampleSentenceAr: 'يقوم مسار العمل CI/CD بتشغيل اختبارات الوحدة قبل بناء حزمة Android APK.',
        collocationEn: 'deployment pipeline',
        collocationAr: 'مسار عمل النشر المؤتمت',
      },
    ],
    phrases: [
      {
        id: 'tech_p_11',
        phraseEn: 'Zero-downtime deployment',
        phraseAr: 'نشر بدون توقف للنظام',
        usageNoteAr: 'استراتيجية نشر البرمجيات بحيث لا يشعر المستخدم بأي انقطاع للخدمة.',
      },
      {
        id: 'tech_p_12',
        phraseEn: 'Optimize the database query to eliminate bottlenecks',
        phraseAr: 'تحسين استعلام قاعدة البيانات للتخلص من نقاط الاختناق',
        usageNoteAr: 'Bottleneck تعني عنق الزجاجة أو النقطة التي تبطئ أداء التطبيق بأكمله.',
      },
      {
        id: 'tech_p_13',
        phraseEn: 'Fine-tune the neural network on local domain data',
        phraseAr: 'ضبط وتدريب الشبكة العصبية بدقة على بيانات المجال المحلي',
        usageNoteAr: 'Fine-tuning هو تدريب إضافي لنموذج ذكاء اصطناعي على تخصص معين.',
      },
    ],
    dialogue: {
      id: 'tech_d_04',
      titleAr: 'اجتماع معماري: ترقية خوادم السحابة ونماذج الذكاء الاصطناعي',
      lines: [
        { speaker: 'Lead Architect', textEn: 'Our active user base has doubled. Latency on the recommendations API reached 400ms.', textAr: 'تضاعفت قاعدة مستخدمينا النشطين. وصل زمن التأخير في واجهة التوصيات إلى 400 مللي ثانية.' },
        { speaker: 'Senior DevOps', textEn: 'We can cache frequent queries using an in-memory Redis cluster.', textAr: 'يمكننا تخزين الاستعلامات المتكررة مؤقتاً باستخدام عنقود Redis في الذاكرة.' },
        { speaker: 'ML Engineer', textEn: 'I have also quantized the inference model, cutting memory footprint by 50%.', textAr: 'لقد قمت أيضاً بتقليص حجم نموذج الاستنتاج (Quantization)، مما وفر 50% من استهلاك الذاكرة.' },
        { speaker: 'Lead Architect', textEn: 'Excellent. What is the expected impact on system throughput?', textAr: 'ممتاز. ما هو التأثير المتوقع على معدل معالجة النظام (Throughput)؟' },
        { speaker: 'Senior DevOps', textEn: 'Throughput will scale to 10,000 requests per second with sub-50ms latency.', textAr: 'سيرتفع معدل المعالجة إلى 10,000 طلب في الثانية مع زمن تأخير أقل من 50 مللي ثانية.' },
        { speaker: 'Lead Architect', textEn: 'Great work team. Let us roll out the staging pipeline today.', textAr: 'عمل رائع يا فريق. دعونا نطلق مسار اختبار المرحلة التجريبية اليوم.' },
      ],
    },
  },
];
