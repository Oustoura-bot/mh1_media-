import '../../../../domain/models/grammar_models.dart';

/// دروس القواعد: 21 درس قصير بالدارجة، أمثلة إنجليزية، وتمرين فالآخر.
///
/// كلشي محلي (بلا إنترنت وبلا أي مفتاح API)، والهدف: القواعد اللي
/// محتاجها مبتدئ باش يبني جمل صحيحة من أول شهر.
class GrammarData {
  const GrammarData._();

  static const List<GrammarLesson> lessons = [
    GrammarLesson(
      id: 'verb_to_be',
      titleAr: 'فعل الكينونة: am / is / are',
      titleEn: 'The verb to be',
      summaryAr: 'أول حاجة خاصك تعرف: كيفاش تقول «أنا»، «هو»، «هي» وشنو حالتهم.',
      explanationAr: [
        'فعل الكينونة هو am / is / are. كنستعملوه ملي كنقولو شكون حنا، شنو الحالة ديالنا، ولا فين كاين شي حاجة. ما كاينش فعل حركة، غير الكينونة.',
        'مع I كنقولو am. مع he / she / it كنقولو is. مع you / we / they كنقولو are. النفي ساهل: زيد not من بعد الفعل (I am not, he is not). والسؤال: قلب الفعل على قدام (Are you...? Is he...?).',
      ],
      examples: [
        GrammarExample(en: "I am a student.", ar: 'أنا طالب.'),
        GrammarExample(en: "She is from Morocco.", ar: 'هي من المغرب.'),
        GrammarExample(en: "They are at home.", ar: 'هوما فالدار.'),
        GrammarExample(en: "He is not tired.", ar: 'هو ماشي عيان.'),
        GrammarExample(en: "Are you ready?", ar: 'واش نتا واجد؟'),
      ],
      exercises: [
        GrammarExercise(
          promptAr: 'عمّر البلاصة: I ____ a teacher.',
          options: ["am", "is", "are"],
          correctIndex: 0,
          explanationAr: 'مع I دايماً كنستعملو am.',
        ),
        GrammarExercise(
          promptAr: 'عمّر البلاصة: She ____ my sister.',
          options: ["am", "is", "are"],
          correctIndex: 1,
          explanationAr: 'مع she (هي) كنستعملو is.',
        ),
        GrammarExercise(
          promptAr: 'اختار الجملة الصحيحة فالنفي:',
          options: ["They not are here.", "They are not here.", "They am not here."],
          correctIndex: 1,
          explanationAr: 'not كتجي من بعد الفعل: are not.',
        ),
        GrammarExercise(
          promptAr: 'كيفاش تسول: «واش نتا من فاس؟»',
          options: ["You are from Fes?", "Are you from Fes?", "Is you from Fes?"],
          correctIndex: 1,
          explanationAr: 'فالسؤال كنقلبو الفعل على قدام: Are you...?',
        ),
      ],
    ),
    GrammarLesson(
      id: 'present_simple',
      titleAr: 'المضارع البسيط',
      titleEn: 'Present simple',
      summaryAr: 'للحوايج اللي كنديروها دايماً ولا كل نهار، ماشي دابا بالضبط.',
      explanationAr: [
        'المضارع البسيط كتستعملو للعادة والحقيقة: كل صباح كنفيق، هو كيخدم فالبنك، الماء كيغلي ف100 درجة.',
        'مع he / she / it زيد s للفعل: he works، she likes. مع I / you / we / they الفعل كيبقى بحال هو: I work. النفي والسؤال بـ do / does: I do not work، Does she work?',
      ],
      examples: [
        GrammarExample(en: "I drink coffee every morning.", ar: 'كنشرب القهوة كل صباح.'),
        GrammarExample(en: "She works in a bank.", ar: 'هي كتخدم فالبنك.'),
        GrammarExample(en: "We live in Marrakesh.", ar: 'حنا ساكنين فمراكش.'),
        GrammarExample(en: "He does not like fish.", ar: 'هو ما كيحبش الحوت.'),
        GrammarExample(en: "Do you speak English?", ar: 'واش كتهضر الإنجليزية؟'),
      ],
      exercises: [
        GrammarExercise(
          promptAr: 'عمّر البلاصة: He ____ every day.',
          options: ["work", "works", "working"],
          correctIndex: 1,
          explanationAr: 'مع he زيدنا s: works.',
        ),
        GrammarExercise(
          promptAr: 'عمّر البلاصة: I ____ tea in the evening.',
          options: ["drinks", "drink", "drinking"],
          correctIndex: 1,
          explanationAr: 'مع I الفعل كيبقى بلا s: drink.',
        ),
        GrammarExercise(
          promptAr: 'اختار السؤال الصحيح:',
          options: ["Does she live here?", "Do she live here?", "She lives here?"],
          correctIndex: 0,
          explanationAr: 'مع she كنبداو السؤال بـ Does.',
        ),
        GrammarExercise(
          promptAr: 'اختار النفي الصحيح:',
          options: ["He not works here.", "He does not work here.", "He does not works here."],
          correctIndex: 1,
          explanationAr: 'من بعد does not الفعل كيرجع بلا s: work.',
        ),
      ],
    ),
    GrammarLesson(
      id: 'present_continuous',
      titleAr: 'المضارع المستمر',
      titleEn: 'Present continuous',
      summaryAr: 'لحاجة كاينة دابا، فهاد اللحظة، ولا مخطط ليها قريبة.',
      explanationAr: [
        'المضارع المستمر = am / is / are + الفعل + ing. كنستعملوه للحاجة اللي كتوقع دابا: أنا كنقرا، هو كيطبخ، هوما كيلعبو.',
        'فرق كبير مع المضارع البسيط: «I read» عادة، و«I am reading» دابا بالضبط. وكيتستعمل حتى للمستقبل القريب: I am meeting him tomorrow.',
      ],
      examples: [
        GrammarExample(en: "I am reading a book now.", ar: 'أنا كنقرا كتاب دابا.'),
        GrammarExample(en: "She is cooking dinner.", ar: 'هي كتطبخ العشا.'),
        GrammarExample(en: "They are playing football.", ar: 'هوما كيلعبو الكورة.'),
        GrammarExample(en: "We are not working today.", ar: 'حنا ما خدامينش اليوم.'),
        GrammarExample(en: "What are you doing?", ar: 'شنو كدير دابا؟'),
      ],
      exercises: [
        GrammarExercise(
          promptAr: 'عمّر البلاصة: She ____ ____ now.',
          options: ["study", "is studying", "studies"],
          correctIndex: 1,
          explanationAr: 'دابا بالضبط: is + studying.',
        ),
        GrammarExercise(
          promptAr: 'عمّر البلاصة: They ____ ____ football at the moment.',
          options: ["are playing", "play", "is playing"],
          correctIndex: 0,
          explanationAr: 'مع they كنستعملو are + الفعل + ing.',
        ),
        GrammarExercise(
          promptAr: 'أشمن جملة كتعني «كنقرا دابا»؟',
          options: ["I read now.", "I am reading now.", "I reading now."],
          correctIndex: 1,
          explanationAr: 'لحاجة كتوقع دابا: am reading.',
        ),
        GrammarExercise(
          promptAr: 'عمّر البلاصة: He ____ ____ TV right now.',
          options: ["watches", "watch", "is watching"],
          correctIndex: 2,
          explanationAr: 'right now = دابا، إذن المضارع المستمر.',
        ),
      ],
    ),
    GrammarLesson(
      id: 'past_simple',
      titleAr: 'الماضي البسيط',
      titleEn: 'Past simple',
      summaryAr: 'لحاجة سالات وخلاص: البارح، العام اللي فات، قبل ساعة.',
      explanationAr: [
        'الماضي البسيط للحوايج اللي كملو فالماضي. الأفعال المنتظمة كتاخد ed: work إلى worked، play إلى played. وكاينين أفعال شاذة خاصك تحفظهم: go إلى went، eat إلى ate، see إلى saw.',
        'النفي والسؤال بـ did + الفعل فالمصدر: I did not go، Did you see him? ملاحظة مهمة: من بعد did الفعل كيرجع للمصدر، ما كيبقاش فالماضي.',
      ],
      examples: [
        GrammarExample(en: "I visited my family yesterday.", ar: 'زرت العائلة ديالي البارح.'),
        GrammarExample(en: "She went to Paris last year.", ar: 'هي مشات لباريس العام اللي فات.'),
        GrammarExample(en: "We ate at a nice restaurant.", ar: 'ك لينا فشي مطعم زوين.'),
        GrammarExample(en: "He did not call me.", ar: 'هو ما عيطش ليا.'),
        GrammarExample(en: "Did you finish your work?", ar: 'واش كملت الخدمة ديالك؟'),
      ],
      exercises: [
        GrammarExercise(
          promptAr: 'عمّر البلاصة: I ____ my friend yesterday.',
          options: ["visit", "visited", "visiting"],
          correctIndex: 1,
          explanationAr: 'yesterday = البارح، إذن الماضي: visited.',
        ),
        GrammarExercise(
          promptAr: 'عمّر البلاصة: She ____ to school this morning.',
          options: ["go", "goed", "went"],
          correctIndex: 2,
          explanationAr: 'go فعل شاذ، الماضي ديالو went.',
        ),
        GrammarExercise(
          promptAr: 'اختار النفي الصحيح:',
          options: ["He did not came.", "He did not come.", "He not came."],
          correctIndex: 1,
          explanationAr: 'من بعد did not الفعل كيرجع للمصدر: come.',
        ),
        GrammarExercise(
          promptAr: 'اختار السؤال الصحيح:',
          options: ["Did you saw the film?", "Did you see the film?", "You did see the film?"],
          correctIndex: 1,
          explanationAr: 'Did + الفعل فالمصدر: Did you see...?',
        ),
      ],
    ),
    GrammarLesson(
      id: 'past_continuous',
      titleAr: 'الماضي المستمر',
      titleEn: 'Past continuous',
      summaryAr: 'شنو كان كيوقع فديك اللحظة فالماضي، وغالباً تقطع بشي حاجة.',
      explanationAr: [
        'الماضي المستمر = was / were + الفعل + ing. كنستعملوه لحاجة كانت كتوقع فالماضي، ماشي غير لحظة واحدة.',
        'غالباً كيجي مع الماضي البسيط: I was cooking when he called. هنا كان كيطبخ (مستمر)، ومن بعد عيط ليه (حاجة قطعتو).',
      ],
      examples: [
        GrammarExample(en: "I was sleeping at 10 pm.", ar: 'كنت نعسان فالعشرة ديال الليل.'),
        GrammarExample(en: "They were studying all evening.", ar: 'كانو كيقراو العشية كاملة.'),
        GrammarExample(en: "She was cooking when I arrived.", ar: 'كانت كتطبخ ملي وصلت.'),
        GrammarExample(en: "It was raining this morning.", ar: 'كانت كتشتي هاد الصباح.'),
        GrammarExample(en: "We were not working yesterday.", ar: 'حنا ما كناش خدامين البارح.'),
      ],
      exercises: [
        GrammarExercise(
          promptAr: 'عمّر البلاصة: I ____ ____ TV when she called.',
          options: ["watched", "was watching", "watch"],
          correctIndex: 1,
          explanationAr: 'كان كيتفرج ملي عيطت: was watching.',
        ),
        GrammarExercise(
          promptAr: 'عمّر البلاصة: They ____ ____ football at 5 pm.',
          options: ["were playing", "was playing", "played"],
          correctIndex: 0,
          explanationAr: 'مع they كنستعملو were + ing.',
        ),
        GrammarExercise(
          promptAr: 'اختار الجملة الصحيحة:',
          options: ["He was work at 8.", "He was working at 8.", "He were working at 8."],
          correctIndex: 1,
          explanationAr: 'مع he: was + working.',
        ),
        GrammarExercise(
          promptAr: 'عمّر البلاصة: It ____ ____ when we left the house.',
          options: ["rained", "was raining", "rains"],
          correctIndex: 1,
          explanationAr: 'كانت كتشتي فداك الوقت: was raining.',
        ),
      ],
    ),
    GrammarLesson(
      id: 'present_perfect',
      titleAr: 'المضارع التام (مقدمة)',
      titleEn: 'Present perfect',
      summaryAr: 'حاجة وقعات فالماضي ولكن عندها علاقة بدابا، ولا ما كاينش وقت محدد.',
      explanationAr: [
        'المضارع التام = have / has + الفعل فالتصريف الثالث (past participle): I have finished، she has gone.',
        'كنستعملوه ملي ما كنقولوش امتى بالضبط: I have seen this film (شفتو، بلا ما نقول امتى). وإلا مع since / for / already / just / never: I have lived here for three years.',
        'فرق مهم: «I saw him yesterday» (وقت محدد، ماضي بسيط). «I have seen him» (بلا وقت، عندو علاقة دابا).',
      ],
      examples: [
        GrammarExample(en: "I have finished my homework.", ar: 'كملت الواجب ديالي.'),
        GrammarExample(en: "She has never eaten sushi.", ar: 'عمرها ما كلات السوشي.'),
        GrammarExample(en: "We have lived here for two years.", ar: 'ساكنين هنا عامين.'),
        GrammarExample(en: "He has just arrived.", ar: 'توّا وصل.'),
        GrammarExample(en: "Have you ever been to London?", ar: 'عمرك مشيت لندن؟'),
      ],
      exercises: [
        GrammarExercise(
          promptAr: 'عمّر البلاصة: I ____ ____ my keys. (ما لقيتهمش دابا)',
          options: ["lose", "lost", "have lost"],
          correctIndex: 2,
          explanationAr: 'النتيجة كاينة دابا: have lost.',
        ),
        GrammarExercise(
          promptAr: 'عمّر البلاصة: She ____ ____ in Rabat since 2020.',
          options: ["lives", "has lived", "lived"],
          correctIndex: 1,
          explanationAr: 'since 2020 وكتسمر دابا: has lived.',
        ),
        GrammarExercise(
          promptAr: 'أشمن جملة صحيحة مع yesterday؟',
          options: ["I have seen him yesterday.", "I saw him yesterday.", "I have saw him yesterday."],
          correctIndex: 1,
          explanationAr: 'yesterday وقت محدد، إذن الماضي البسيط.',
        ),
        GrammarExercise(
          promptAr: 'عمّر البلاصة: They ____ already eaten.',
          options: ["have", "has", "are"],
          correctIndex: 0,
          explanationAr: 'مع they كنستعملو have + eaten.',
        ),
      ],
    ),
    GrammarLesson(
      id: 'future_will',
      titleAr: 'المستقبل بـ will',
      titleEn: 'Future with will',
      summaryAr: 'قرار كتاخدو دابا، ولا وعد، ولا توقع على المستقبل.',
      explanationAr: [
        'will + الفعل فالمصدر: I will call you. كيتستعمل ملي كتقرر دابا فاللحظة، ولا ملي كتوعد، ولا ملي كتوقع شي حاجة.',
        'النفي: will not (won\'t). السؤال: Will you...? will نفسها ما كتبدلش مع الضمائر: I will، she will، they will.',
      ],
      examples: [
        GrammarExample(en: "I will call you tonight.", ar: 'غادي نعيط ليك هاد الليل.'),
        GrammarExample(en: "She will help us.", ar: 'هي غادي تعاونّا.'),
        GrammarExample(en: "It will rain tomorrow.", ar: 'غادي تشتي غدا.'),
        GrammarExample(en: "I will not forget this.", ar: 'ما غاديش ننسى هادشي.'),
        GrammarExample(en: "Will you come with me?", ar: 'واش غادي تجي معايا؟'),
      ],
      exercises: [
        GrammarExercise(
          promptAr: 'عمّر البلاصة: I ____ call you later.',
          options: ["will", "wills", "am will"],
          correctIndex: 0,
          explanationAr: 'will ما كتبدلش: I will.',
        ),
        GrammarExercise(
          promptAr: 'اختار النفي الصحيح:',
          options: ["He will not come.", "He not will come.", "He will not comes."],
          correctIndex: 0,
          explanationAr: 'will not + الفعل فالمصدر.',
        ),
        GrammarExercise(
          promptAr: 'عمّر البلاصة: They ____ arrive at 8.',
          options: ["will", "are will", "wills"],
          correctIndex: 0,
          explanationAr: 'مع they حتى هو will بلا تغيير.',
        ),
        GrammarExercise(
          promptAr: 'أشمن جملة كتعني «غادي نعاونك»؟',
          options: ["I help you will.", "I will help you.", "I will helps you."],
          correctIndex: 1,
          explanationAr: 'will + الفعل فالمصدر: I will help you.',
        ),
      ],
    ),
    GrammarLesson(
      id: 'future_going_to',
      titleAr: 'المستقبل بـ going to',
      titleEn: 'Future with going to',
      summaryAr: 'خطة ولا نية ديال المستقبل، ولا حاجة كتشوف ليها الأدلة دابا.',
      explanationAr: [
        'going to + الفعل: I am going to travel next week. كنستعملوه ملي الخطة موجودة من قبل، ماشي قرار خديتيه دابا فاللحظة.',
        'وكيتستعمل حتى ملي كتشوف شي حاجة كتوقع: Look at those clouds. It is going to rain. الفرق مع will: will قرار دابا، going to خطة ولا دليل كتشوفو بعينيك.',
      ],
      examples: [
        GrammarExample(en: "I am going to visit my family.", ar: 'غادي نزور العائلة ديالي.'),
        GrammarExample(en: "She is going to study medicine.", ar: 'هي غادي تقرا الطب.'),
        GrammarExample(en: "We are going to move next month.", ar: 'غادي نتنقلو الشهر الجاي.'),
        GrammarExample(en: "Look at the sky! It is going to rain.", ar: 'شوف السما! غادي تشتي.'),
        GrammarExample(en: "They are not going to buy a car.", ar: 'هوما ما غاديش يشريو طوموبيل.'),
      ],
      exercises: [
        GrammarExercise(
          promptAr: 'عمّر البلاصة: I ____ ____ ____ visit my grandmother on Friday.',
          options: ["am going to", "will going to", "going to"],
          correctIndex: 0,
          explanationAr: 'الخطة: am going to + الفعل.',
        ),
        GrammarExercise(
          promptAr: 'عمّر البلاصة: Look! The glass ____ ____ ____ fall.',
          options: ["will", "is going to", "goes to"],
          correctIndex: 1,
          explanationAr: 'دليل كتشوفو دابا: is going to.',
        ),
        GrammarExercise(
          promptAr: 'اختار النفي الصحيح:',
          options: ["He is not going to come.", "He not is going to come.", "He is not going come."],
          correctIndex: 0,
          explanationAr: 'not كتجي من بعد is: is not going to come.',
        ),
        GrammarExercise(
          promptAr: 'أشمن جملة فيها خطة ديال المستقبل؟',
          options: ["I am going to start a new job.", "I started a new job.", "I start a new job every day."],
          correctIndex: 0,
          explanationAr: 'النية/الخطة: going to start.',
        ),
      ],
    ),
    GrammarLesson(
      id: 'questions',
      titleAr: 'كيفاش تسول: do / does / did',
      titleEn: 'Questions',
      summaryAr: 'بنية السؤال بالإنجليزية: الفعل المساعد أولاً، من بعد الفاعل.',
      explanationAr: [
        'فالسؤال كنقلبو الترتيب: الفعل المساعد كيجي قبل الفاعل. فالمضارع: Do you work? Does she work? فالماضي: Did they come?',
        'مع أدوات الاستفهام (what, where, when, why, who, how) الأداة كتجي فاللول: Where do you live? Why did she leave?',
        'إلا كان فعل الكينونة (am / is / are / was / were) ما كنحتاجوش do: Are you tired? Is he a doctor?',
      ],
      examples: [
        GrammarExample(en: "Do you like tea?", ar: 'واش كتحب أتاي؟'),
        GrammarExample(en: "Does he work here?", ar: 'واش هو كيخدم هنا؟'),
        GrammarExample(en: "Did they call you?", ar: 'واش عيطو ليك؟'),
        GrammarExample(en: "Where do you live?", ar: 'فين كتسكن؟'),
        GrammarExample(en: "Why did she leave early?", ar: 'علاش مشات بكري؟'),
      ],
      exercises: [
        GrammarExercise(
          promptAr: 'عمّر البلاصة: ____ you speak French?',
          options: ["Do", "Does", "Are"],
          correctIndex: 0,
          explanationAr: 'مع you: Do you...?',
        ),
        GrammarExercise(
          promptAr: 'عمّر البلاصة: ____ she work with you?',
          options: ["Do", "Does", "Is"],
          correctIndex: 1,
          explanationAr: 'مع she فالمضارع: Does.',
        ),
        GrammarExercise(
          promptAr: 'اختار السؤال الصحيح:',
          options: ["Where you live?", "Where do you live?", "Where does you live?"],
          correctIndex: 1,
          explanationAr: 'Where + do + you + الفعل.',
        ),
        GrammarExercise(
          promptAr: 'عمّر البلاصة: ____ he tired yesterday?',
          options: ["Did", "Was", "Does"],
          correctIndex: 1,
          explanationAr: 'فعل الكينونة فالماضي: Was he tired?',
        ),
      ],
    ),
    GrammarLesson(
      id: 'imperatives',
      titleAr: 'الأمر والنهي',
      titleEn: 'Imperatives',
      summaryAr: "كيفاش تعطي أمر ولا نصيحة: الفعل بلا فاعل، والنفي بـ Don't.",
      explanationAr: [
        'الأمر كيكون بالفعل فالمصدر بلا فاعل: Come here. Sit down. Open the door. الفاعل مفهوم: نتا.',
        "النهي: Don't + الفعل: Don't go. Don't worry. وإلا بغيتي تكون مؤدب زيد please فاللول ولا فالآخر.",
      ],
      examples: [
        GrammarExample(en: "Come in, please.", ar: 'دخل، عافاك.'),
        GrammarExample(en: "Sit down and relax.", ar: 'گلس وارتاح.'),
        GrammarExample(en: "Don't worry about it.", ar: 'ما تقلقش على هادشي.'),
        GrammarExample(en: "Please close the window.", ar: 'عافاك سد الشرجم.'),
        GrammarExample(en: "Don't be late tomorrow.", ar: 'ما تتأخرش غدا.'),
      ],
      exercises: [
        GrammarExercise(
          promptAr: 'اختار الأمر الصحيح:',
          options: ["You sit down.", "Sit down.", "Sitting down."],
          correctIndex: 1,
          explanationAr: 'الأمر: الفعل فالمصدر بلا فاعل.',
        ),
        GrammarExercise(
          promptAr: 'عمّر البلاصة: ____ touch that! It is hot.',
          options: ["Not", "Don't", "No"],
          correctIndex: 1,
          explanationAr: "النهي: Don't + الفعل.",
        ),
        GrammarExercise(
          promptAr: 'أشمن جملة فيها نهي؟',
          options: ["Open the door.", "Don't open the door.", "You open the door."],
          correctIndex: 1,
          explanationAr: "Don't = ما ديرش.",
        ),
        GrammarExercise(
          promptAr: 'كيفاش تقول «عافاك دخل»؟',
          options: ["Please come in.", "You come in please.", "Coming in please."],
          correctIndex: 0,
          explanationAr: 'Please + الفعل فالمصدر.',
        ),
      ],
    ),
    GrammarLesson(
      id: 'articles',
      titleAr: 'a / an / the',
      titleEn: 'Articles',
      summaryAr: 'امتى كنقولو a، an، the، وامتى ما كنقولو والو.',
      explanationAr: [
        'a / an كنستعملوهم مع شي حاجة وحدة ما معروفة عند اللي كيهضر: a book، an apple. an كتجي قبل الصوت المتحرك (a, e, i, o, u).',
        'the كنستعملوها ملي الحاجة معروفة ولا مذكورة من قبل: the book on the table. وكدخل حتى مع الحوايج الوحيدة: the sun, the moon.',
        'الجمع والكلمات اللي ما كتعدش ما كتاخدش a / an: I like books. She drinks milk.',
      ],
      examples: [
        GrammarExample(en: "I bought a new phone.", ar: 'شريت تيليفون جديد.'),
        GrammarExample(en: "She is an engineer.", ar: 'هي مهندسة.'),
        GrammarExample(en: "The book on the table is mine.", ar: 'الكتاب اللي فوق الطاولة ديالي.'),
        GrammarExample(en: "The sun is very strong today.", ar: 'الشمس قوية بزاف اليوم.'),
        GrammarExample(en: "I like music.", ar: 'كنحب الموسيقى.'),
      ],
      exercises: [
        GrammarExercise(
          promptAr: 'عمّر البلاصة: I saw ____ elephant at the zoo.',
          options: ["a", "an", "the"],
          correctIndex: 1,
          explanationAr: 'elephant كتبدا بصوت متحرك، إذن an.',
        ),
        GrammarExercise(
          promptAr: 'عمّر البلاصة: He is ____ teacher.',
          options: ["a", "an", "the"],
          correctIndex: 0,
          explanationAr: 'teacher كتبدا بصوت ساكن، إذن a.',
        ),
        GrammarExercise(
          promptAr: 'عمّر البلاصة: ____ moon is beautiful tonight.',
          options: ["A", "An", "The"],
          correctIndex: 2,
          explanationAr: 'القمر واحد ما كاينش غيره: the moon.',
        ),
        GrammarExercise(
          promptAr: 'اختار الجملة الصحيحة:',
          options: ["I like the books.", "I like books.", "I like a books."],
          correctIndex: 1,
          explanationAr: 'الجمع بلا a، وإلا كنتي كتهضر على الكتب عموماً بلا the.',
        ),
      ],
    ),
    GrammarLesson(
      id: 'plurals',
      titleAr: 'الجمع',
      titleEn: 'Plurals',
      summaryAr: 'كيفاش تدير الجمع: s، es، والأفعال الشاذة.',
      explanationAr: [
        'الأصل ساهل: زيد s: book إلى books، car إلى cars. إلا كانت الكلمة كتسالي بـ s, sh, ch, x, z زيد es: box إلى boxes، watch إلى watches.',
        'إلا كانت كتسالي بحرف ساكن + y، بدل y بـ ies: city إلى cities. وكاينين جمع شاذ خاصك تحفظو: man إلى men، child إلى children، woman إلى women، foot إلى feet.',
      ],
      examples: [
        GrammarExample(en: "I have two brothers.", ar: 'عندي جوج خوت.'),
        GrammarExample(en: "There are three boxes here.", ar: 'كاينين ثلاثة صناديق هنا.'),
        GrammarExample(en: "Many cities have this problem.", ar: 'بزاف من المدن عندها هاد المشكل.'),
        GrammarExample(en: "The children are playing.", ar: 'الدراري كيلعبو.'),
        GrammarExample(en: "My feet hurt.", ar: 'رجليا كيوجعوني.'),
      ],
      exercises: [
        GrammarExercise(
          promptAr: 'شنو جمع «watch»؟',
          options: ["watchs", "watches", "watchies"],
          correctIndex: 1,
          explanationAr: 'watch كتسالي بـ ch، إذن es: watches.',
        ),
        GrammarExercise(
          promptAr: 'شنو جمع «city»؟',
          options: ["citys", "cities", "cityes"],
          correctIndex: 1,
          explanationAr: 'ساكن + y: كنبدلو y بـ ies.',
        ),
        GrammarExercise(
          promptAr: 'شنو جمع «child»؟',
          options: ["childs", "childes", "children"],
          correctIndex: 2,
          explanationAr: 'جمع شاذ: children.',
        ),
        GrammarExercise(
          promptAr: 'عمّر البلاصة: I have three ____.',
          options: ["book", "books", "bookes"],
          correctIndex: 1,
          explanationAr: 'ثلاثة كتب: books.',
        ),
      ],
    ),
    GrammarLesson(
      id: 'countable_uncountable',
      titleAr: 'المعدود وغير المعدود',
      titleEn: 'Countable and uncountable',
      summaryAr: 'شنو كتقدر تعدو (كتاب، تفاحة) وشنو ما كتعدوش (ماء، خبز).',
      explanationAr: [
        'المعدود كتقدر تقول واحد، جوج، ثلاثة: one apple, two apples. وغير المعدود ما كتعدوش: water, bread, money, information.',
        'مع غير المعدود كنستعملو some / any / much / a little، وماشي a / an ولا العدد. إلا بغيتي تعدو خاصك شي كلمة بحال a glass of water، a piece of bread.',
        'many للعداد، much لغير المعدود: How many books? How much water?',
      ],
      examples: [
        GrammarExample(en: "I need some water.", ar: 'محتاج شي ما.'),
        GrammarExample(en: "How many apples do you want?", ar: 'شحال من تفاحة بغيتي؟'),
        GrammarExample(en: "How much money do you have?", ar: 'شحال من فلوس عندك؟'),
        GrammarExample(en: "There is a lot of bread.", ar: 'كاين بزاف من الخبز.'),
        GrammarExample(en: "Can I have a piece of cake?", ar: 'واش يمكن ليا شي قطعة ديال الكيك؟'),
      ],
      exercises: [
        GrammarExercise(
          promptAr: 'اختار الصحيح: How ____ sugar do you take?',
          options: ["many", "much", "a"],
          correctIndex: 1,
          explanationAr: 'sugar غير معدود، إذن much.',
        ),
        GrammarExercise(
          promptAr: 'اختار الصحيح: I have ____ information for you.',
          options: ["an", "some", "many"],
          correctIndex: 1,
          explanationAr: 'information غير معدود: some information.',
        ),
        GrammarExercise(
          promptAr: 'عمّر البلاصة: There are ____ books on the shelf.',
          options: ["much", "many", "a"],
          correctIndex: 1,
          explanationAr: 'books معدود: many books.',
        ),
        GrammarExercise(
          promptAr: 'كيفاش تقول «كاس ديال الما»؟',
          options: ["a water", "a glass of water", "waters"],
          correctIndex: 1,
          explanationAr: 'غير المعدود كيتعد بالكاس ولا بالحبة: a glass of water.',
        ),
      ],
    ),
    GrammarLesson(
      id: 'pronouns',
      titleAr: 'الضمائر',
      titleEn: 'Pronouns',
      summaryAr: 'I, me, my, mine — شكون كيدير الفعل وشكون كيتدار عليه.',
      explanationAr: [
        'ضمائر الفاعل: I, you, he, she, it, we, they. هما اللي كيديرو الفعل: She works here.',
        'ضمائر المفعول: me, you, him, her, it, us, them. كيجيو من بعد الفعل ولا حرف الجر: Call me. This is for them.',
        'والضمائر الملكية: mine, yours, his, hers, ours, theirs: This book is mine.',
      ],
      examples: [
        GrammarExample(en: "He called me yesterday.", ar: 'هو عيط ليا البارح.'),
        GrammarExample(en: "We invited them to dinner.", ar: 'عرضناهم على العشا.'),
        GrammarExample(en: "She gave him the keys.", ar: 'هي عطاتو السفاتح.'),
        GrammarExample(en: "This bag is hers.", ar: 'هاد الشنطة ديالها.'),
        GrammarExample(en: "They live near us.", ar: 'هوما ساكنين حدانا.'),
      ],
      exercises: [
        GrammarExercise(
          promptAr: 'عمّر البلاصة: Please call ____.',
          options: ["I", "me", "my"],
          correctIndex: 1,
          explanationAr: 'من بعد الفعل كنستعملو ضمير المفعول: me.',
        ),
        GrammarExercise(
          promptAr: 'عمّر البلاصة: ____ is my brother.',
          options: ["He", "Him", "His"],
          correctIndex: 0,
          explanationAr: 'فاعل الجملة: He.',
        ),
        GrammarExercise(
          promptAr: 'عمّر البلاصة: I saw ____ at the market.',
          options: ["they", "them", "their"],
          correctIndex: 1,
          explanationAr: 'مفعول: them.',
        ),
        GrammarExercise(
          promptAr: 'أشمن جملة صحيحة؟',
          options: ["This book is my.", "This book is mine.", "This book is me."],
          correctIndex: 1,
          explanationAr: 'ملكية بلا اسم من بعد: mine.',
        ),
      ],
    ),
    GrammarLesson(
      id: 'possessives',
      titleAr: "الملكية: my / your / 's",
      titleEn: 'Possessives',
      summaryAr: 'كيفاش تقول «ديالي»، «ديالك»، و«ديال فلان».',
      explanationAr: [
        'صفات الملكية كتجي قبل الاسم: my book, your car, his phone, her bag, our house, their children.',
        "ومع الناس كنزيدو 's: Ali's car، my sister's room. إلا كان الاسم فالجمع كيسالي بـ s، غير كنزيدو الفاصلة: my parents' house.",
        'ملاحظة: his ديالو (راجل)، her ديالها (مرا)، its ديالو (حاجة). ما تخلطهمش.',
      ],
      examples: [
        GrammarExample(en: "This is my phone.", ar: 'هاد التيليفون ديالي.'),
        GrammarExample(en: "Her car is new.", ar: 'الطوموبيل ديالها جديدة.'),
        GrammarExample(en: "Ali's brother works here.", ar: 'خو علي كيخدم هنا.'),
        GrammarExample(en: "Our teacher is very kind.", ar: 'الأستاذ ديالنا لطيف بزاف.'),
        GrammarExample(en: "The children's toys are in the box.", ar: 'لعبات الدراري فالصندوق.'),
      ],
      exercises: [
        GrammarExercise(
          promptAr: 'عمّر البلاصة: This is ____ bag. (ديالها)',
          options: ["his", "her", "she"],
          correctIndex: 1,
          explanationAr: 'her = ديالها، وكترجع لمرا.',
        ),
        GrammarExercise(
          promptAr: 'عمّر البلاصة: That is ____ ____ house. (ديال علي)',
          options: ["Ali house", "Ali's house", "Ali of house"],
          correctIndex: 1,
          explanationAr: "الملكية مع الناس: Ali's house.",
        ),
        GrammarExercise(
          promptAr: 'عمّر البلاصة: ____ teacher is from Spain. (الأستاذ ديالنا)',
          options: ["Our", "Us", "We"],
          correctIndex: 0,
          explanationAr: 'قبل الاسم: Our teacher.',
        ),
        GrammarExercise(
          promptAr: 'أشمن جملة صحيحة؟',
          options: ["The car of her is red.", "Her car is red.", "She car is red."],
          correctIndex: 1,
          explanationAr: 'صفة الملكية قبل الاسم: Her car.',
        ),
      ],
    ),
    GrammarLesson(
      id: 'prepositions',
      titleAr: 'حروف الجر: in / on / at',
      titleEn: 'Prepositions of place and time',
      summaryAr: 'فين كاين الشي وامتى: in, on, at، وزيادة under, between.',
      explanationAr: [
        'in للحوايج اللي داخل شي بلاصة مغلوقة ولا كبيرة: in the room, in Morocco. on للحاجة اللي فوق سطح: on the table, on the wall. at لبلاصة محددة بالضبط: at the door, at school.',
        "فالوقت: at للساعة (at 7 o'clock)، on للنهار (on Monday)، in للشهر والعام (in July, in 2026).",
        'وكاينين حروف جر أخرى مهمة: under (تحت)، behind (من ورا)، between (بين)، next to (حدا)، across from (قبالة).',
      ],
      examples: [
        GrammarExample(en: "The keys are on the table.", ar: 'السفاتح فوق الطاولة.'),
        GrammarExample(en: "I live in Casablanca.", ar: 'كنسكن فكازا.'),
        GrammarExample(en: "We meet at the station at 6.", ar: 'كنتلقاو فالمحطة فالسادسة.'),
        GrammarExample(en: "The cat is under the chair.", ar: 'القطة تحت الكرسي.'),
        GrammarExample(en: "The bank is between the café and the shop.", ar: 'البنك بين القهوة والحانوت.'),
      ],
      exercises: [
        GrammarExercise(
          promptAr: 'عمّر البلاصة: The book is ____ the table.',
          options: ["in", "on", "at"],
          correctIndex: 1,
          explanationAr: 'فوق سطح: on the table.',
        ),
        GrammarExercise(
          promptAr: 'عمّر البلاصة: I was born ____ 2000.',
          options: ["in", "on", "at"],
          correctIndex: 0,
          explanationAr: 'العام كياخد in: in 2000.',
        ),
        GrammarExercise(
          promptAr: "عمّر البلاصة: The class starts ____ 9 o'clock.",
          options: ["in", "on", "at"],
          correctIndex: 2,
          explanationAr: 'الساعة كتاخد at.',
        ),
        GrammarExercise(
          promptAr: 'عمّر البلاصة: The pharmacy is ____ ____ the mosque. (قبالة)',
          options: ["across from", "under", "in"],
          correctIndex: 0,
          explanationAr: 'قبالة = across from.',
        ),
      ],
    ),
    GrammarLesson(
      id: 'comparatives',
      titleAr: 'المقارنة: -er / more / the best',
      titleEn: 'Comparatives and superlatives',
      summaryAr: 'كيفاش تقارن جوج حوايج، وكيفاش تقول «هو الأحسن».',
      explanationAr: [
        'للصفات القصيرة زيد er + than: cheaper than، taller than. للصفات الطويلة استعمل more: more expensive than، more difficult than.',
        'للتفضيل (الأحسن/الأكبر): the + er للقصيرة (the biggest)، the most للطويلة (the most beautiful).',
        'حوايج شاذة: good إلى better إلى the best، bad إلى worse إلى the worst.',
      ],
      examples: [
        GrammarExample(en: "This car is cheaper than that one.", ar: 'هاد الطوموبيل رخاص من ديك.'),
        GrammarExample(en: "English is easier than Chinese.", ar: 'الإنجليزية ساهلة من الصينية.'),
        GrammarExample(en: "This phone is more expensive.", ar: 'هاد التيليفون غلا.'),
        GrammarExample(en: "She is the best student in the class.", ar: 'هي أحسن طالبة فالقسم.'),
        GrammarExample(en: "Today is worse than yesterday.", ar: 'اليوم خايب من البارح.'),
      ],
      exercises: [
        GrammarExercise(
          promptAr: 'عمّر البلاصة: My house is ____ than yours.',
          options: ["big", "bigger", "more big"],
          correctIndex: 1,
          explanationAr: 'big قصيرة: bigger than.',
        ),
        GrammarExercise(
          promptAr: 'عمّر البلاصة: This book is ____ ____ than that one.',
          options: ["more interesting", "interestinger", "most interesting"],
          correctIndex: 0,
          explanationAr: 'interesting طويلة: more interesting.',
        ),
        GrammarExercise(
          promptAr: 'عمّر البلاصة: He is ____ ____ player in the team.',
          options: ["the better", "the best", "better"],
          correctIndex: 1,
          explanationAr: 'التفضيل ديال good: the best.',
        ),
        GrammarExercise(
          promptAr: 'اختار الصحيح:',
          options: ["She is taller than me.", "She is more tall than me.", "She is tallest than me."],
          correctIndex: 0,
          explanationAr: 'tall قصيرة: taller than.',
        ),
      ],
    ),
    GrammarLesson(
      id: 'modals',
      titleAr: 'الأفعال المساعدة: can / must / should',
      titleEn: 'Modal verbs',
      summaryAr: 'can (يقدر)، must (خاص)، should (خليه يدير) — وبلا «to» من بعدهم.',
      explanationAr: [
        'can للقدرة ولا الإذن: I can swim. Can I go out? must للإلزام القوي: You must wear a seatbelt. should للنصيحة: You should sleep early.',
        'القاعدة الذهبية: من بعد الفعل المساعد الفعل كيجي فالمصدر بلا to وبلا s: She can swim (ماشي can swims).',
        "النفي: cannot / can't، must not (ممنوع)، should not (ما خاصكش). والسؤال: Can you...? Should I...?",
      ],
      examples: [
        GrammarExample(en: "I can speak three languages.", ar: 'كنقدر نهضر ثلاثة لغات.'),
        GrammarExample(en: "You must wear a helmet.", ar: 'خاصك تلبس الخوذة.'),
        GrammarExample(en: "You should drink more water.", ar: 'خاصك تشرب ما أكثر.'),
        GrammarExample(en: "She cannot come today.", ar: 'هي ما كتقدرش تجي اليوم.'),
        GrammarExample(en: "Can I ask a question?", ar: 'واش يمكن ليا نسول شي سؤال؟'),
      ],
      exercises: [
        GrammarExercise(
          promptAr: 'عمّر البلاصة: She ____ swim very well.',
          options: ["can", "cans", "can to"],
          correctIndex: 0,
          explanationAr: 'can ما كتاخدش s.',
        ),
        GrammarExercise(
          promptAr: 'عمّر البلاصة: You ____ see a doctor. (نصيحة)',
          options: ["must", "should", "can to"],
          correctIndex: 1,
          explanationAr: 'النصيحة بـ should.',
        ),
        GrammarExercise(
          promptAr: 'عمّر البلاصة: You ____ ____ smoke here. It is forbidden.',
          options: ["must not", "should not", "can"],
          correctIndex: 0,
          explanationAr: 'ممنوع = must not.',
        ),
        GrammarExercise(
          promptAr: 'اختار الجملة الصحيحة:',
          options: ["He can to drive.", "He can drives.", "He can drive."],
          correctIndex: 2,
          explanationAr: 'من بعد can الفعل فالمصدر بلا to.',
        ),
      ],
    ),
    GrammarLesson(
      id: 'there_is_are',
      titleAr: 'there is / there are',
      titleEn: 'There is / There are',
      summaryAr: 'كيفاش تقول «كاين» و«كاينين» بلا ما تحدد شكون.',
      explanationAr: [
        'there is + اسم واحد: There is a bank near here. there are + جمع: There are two banks near here.',
        "النفي: There is not / There are not (ولا there isn't / there aren't). والسؤال: Is there...? Are there...?",
        'ملاحظة: there is / there are ما كيدلوش على بلاصة معينة، غير كيقولو بلي كاين شي حاجة. باش تقول فين، زيد البلاصة فالآخر.',
      ],
      examples: [
        GrammarExample(en: "There is a supermarket on this street.", ar: 'كاين سوبرمارشي فهاد الزنقة.'),
        GrammarExample(en: "There are many students in the class.", ar: 'كاينين بزاف من الطلبة فالقسم.'),
        GrammarExample(en: "Is there a pharmacy near here?", ar: 'واش كاينة شي فرماسيان قريبة من هنا؟'),
        GrammarExample(en: "There is not any milk in the fridge.", ar: 'ما كاينش الحليب فالفرّيجيدير.'),
        GrammarExample(en: "There are three rooms in my house.", ar: 'كاينين ثلاثة بيوت فالدار ديالي.'),
      ],
      exercises: [
        GrammarExercise(
          promptAr: 'عمّر البلاصة: ____ ____ a book on the desk.',
          options: ["There is", "There are", "There have"],
          correctIndex: 0,
          explanationAr: 'اسم واحد: There is.',
        ),
        GrammarExercise(
          promptAr: 'عمّر البلاصة: ____ ____ five people in the room.',
          options: ["There is", "There are", "It is"],
          correctIndex: 1,
          explanationAr: 'جمع: There are.',
        ),
        GrammarExercise(
          promptAr: 'اختار السؤال الصحيح:',
          options: ["Is there a bank here?", "There is a bank here?", "Are there a bank here?"],
          correctIndex: 0,
          explanationAr: 'السؤال: Is there + اسم واحد؟',
        ),
        GrammarExercise(
          promptAr: 'عمّر البلاصة: ____ ____ any water in the bottle?',
          options: ["Is there", "Are there", "There is"],
          correctIndex: 0,
          explanationAr: 'water غير معدود، إذن Is there.',
        ),
      ],
    ),
    GrammarLesson(
      id: 'adverbs',
      titleAr: 'الظروف: always / never / quickly',
      titleEn: 'Adverbs',
      summaryAr: 'كيفاش تحدد شحال من مرة، وكيفاش كتوقع الحاجة.',
      explanationAr: [
        'ظروف التكرار: always (دايماً)، usually (غالباً)، often (بزاف من المرات)، sometimes (مرة مرة)، never (عمر)، والبلاصة ديالهم قبل الفعل الرئيسي: I always drink tea.',
        'ظروف الكيفية كتجاوب على «كيفاش» وغالباً كتسالي بـ ly: quick إلى quickly، slow إلى slowly، careful إلى carefully. كيجيو من بعد الفعل: She speaks slowly.',
        'مع فعل الكينونة، الظرف كيجي من بعد الفعل: He is always late (ماشي He always is late).',
      ],
      examples: [
        GrammarExample(en: "I always wake up at 7.", ar: 'دايماً كنفيق فسبعة.'),
        GrammarExample(en: "She never eats fast food.", ar: 'عمرها ما كتكل ماكلة سريعة.'),
        GrammarExample(en: "He drives carefully.", ar: 'هو كيسوق بحذر.'),
        GrammarExample(en: "They usually study in the evening.", ar: 'غالباً كيقراو فالعشية.'),
        GrammarExample(en: "She is always happy.", ar: 'هي دايماً فرحانة.'),
      ],
      exercises: [
        GrammarExercise(
          promptAr: 'عمّر البلاصة: I ____ drink coffee in the morning.',
          options: ["always", "always am", "drink always"],
          correctIndex: 0,
          explanationAr: 'ظرف التكرار قبل الفعل: I always drink.',
        ),
        GrammarExercise(
          promptAr: 'شنو ظرف الكيفية ديال «quick»؟',
          options: ["quicker", "quickly", "quicklyly"],
          correctIndex: 1,
          explanationAr: 'quick + ly = quickly.',
        ),
        GrammarExercise(
          promptAr: 'عمّر البلاصة: She speaks English ____.',
          options: ["good", "well", "goodly"],
          correctIndex: 1,
          explanationAr: 'ظرف الكيفية ديال good هو well.',
        ),
        GrammarExercise(
          promptAr: 'اختار الجملة الصحيحة:',
          options: ["He is always late.", "He always is late.", "He is late always."],
          correctIndex: 0,
          explanationAr: 'مع فعل الكينونة الظرف كيجي من بعد: is always late.',
        ),
      ],
    ),
    GrammarLesson(
      id: 'adjective_order',
      titleAr: 'ترتيب الصفات',
      titleEn: 'Adjective order',
      summaryAr: 'ملي كتجي أكثر من صفة قبل الاسم، الترتيب ماشي حر.',
      explanationAr: [
        'الترتيب المعتاد: الرأي (beautiful) إلى الحجم (big) إلى العمر (old) إلى اللون (red) إلى الأصل (Italian) إلى المادة (wooden) إلى الاسم. مثلاً: a beautiful big old red Italian wooden chair.',
        'ما تحتاجش تحفظ كلشي. حاجة وحدة كافية: الرأي كيجي أولاً، واللون قريب من الاسم. و3 صفات فجملة وحدة كافيين.',
        'ما كتحطش فاصلة بين الصفات: a big red car (ماشي a big, red car).',
      ],
      examples: [
        GrammarExample(en: "She bought a beautiful red dress.", ar: 'شرات فستان أحمر زوين.'),
        GrammarExample(en: "He lives in a big old house.", ar: 'هو ساكن فدار كبيرة قديمة.'),
        GrammarExample(en: "I have a small black bag.", ar: 'عندي شنطة صغيرة كحلة.'),
        GrammarExample(en: "They make delicious Moroccan food.", ar: 'هوما كيديرو ماكلة مغربية بنينة.'),
        GrammarExample(en: "It is a nice wooden table.", ar: 'هادي طاولة خشبية زوينة.'),
      ],
      exercises: [
        GrammarExercise(
          promptAr: 'اختار الترتيب الصحيح:',
          options: ["a red big car", "a big red car", "a big car red"],
          correctIndex: 1,
          explanationAr: 'الحجم قبل اللون: big red.',
        ),
        GrammarExercise(
          promptAr: 'اختار الترتيب الصحيح:',
          options: ["a beautiful old house", "an old beautiful house", "a house beautiful old"],
          correctIndex: 0,
          explanationAr: 'الرأي (beautiful) قبل العمر (old).',
        ),
        GrammarExercise(
          promptAr: 'عمّر البلاصة بالترتيب الصحيح:',
          options: ["small wooden table", "wooden small table", "table small wooden"],
          correctIndex: 0,
          explanationAr: 'الحجم قبل المادة: small wooden.',
        ),
        GrammarExercise(
          promptAr: 'اختار الجملة الصحيحة:',
          options: ["a big, red car", "a big red car", "a red big car"],
          correctIndex: 1,
          explanationAr: 'بلا فاصلة بين الصفات، والحجم قبل اللون.',
        ),
      ],
    ),
  ];

  /// كيرجع الدرس بالمعرف، ولا null إلا ما كانش.
  static GrammarLesson? findById(String id) {
    for (final lesson in lessons) {
      if (lesson.id == id) return lesson;
    }
    return null;
  }

  /// رقم الدرس فالقائمة (يبدا من 1)، باش نعرضو «الدرس 3 من 21».
  static int indexOf(String id) {
    for (var i = 0; i < lessons.length; i++) {
      if (lessons[i].id == id) return i + 1;
    }
    return 0;
  }

  static int get totalExercises =>
      lessons.fold(0, (sum, lesson) => sum + lesson.exercises.length);
}
