import '../../../../domain/models/story_models.dart';

/// قصص قصيرة متدرجة: قصة دقيقة لكل مستوى.
///
/// كل قصة مكتوبة بالكلمات اللي كيتعلمها المستخدم فداك المستوى، وكتوضح الكلمات
/// الصعيبة عند الضغط عليها. كلشي محلي (بلا شبكة).
class StoriesData {
  const StoriesData._();

  static const List<Story> stories = [
    // ------------------------------- A1 -------------------------------
    Story(
      id: 'story_a1_01',
      level: 'A1',
      titleAr: 'القهوة ديال الصباح',
      titleEn: 'Morning coffee',
      questions: const [
        StoryQuestion(
          kind: StoryQuestionKind.detail,
          questionAr: 'شنو كيدير الراوي فالسبعة ديال الصباح؟',
          options: [
            'كيوجد قهوة وكياكل خبز مع الجبن',
            'كيمشي ديريكت للخدمة',
            'كيشرب أتاي مع أختو',
            'كينعس حتى الثمانية',
          ],
          correctIndex: 0,
          explanationAr: 'القصة كتقول: «I make coffee and I eat bread with cheese».',
        ),
        StoryQuestion(
          kind: StoryQuestionKind.detail,
          questionAr: 'كيفاش كيمشي للخدمة؟',
          options: [
            'بالطوبيس',
            'بالطوموبيل',
            'مشي على رجلينو',
            'بالطرامواي',
          ],
          correctIndex: 0,
          explanationAr: 'القصة كتقول: «I go to work by bus».',
        ),
        StoryQuestion(
          kind: StoryQuestionKind.inference,
          questionAr: 'واخا الطوبيس بطيء، علاش الراوي فرحان؟',
          options: [
            'حيت نهارو بدا مزيان مع العائلة والقهوة',
            'حيت الطوبيس ما كيتأخرش',
            'حيت ما عندو خدمة',
            'حيت كيركب مع صحابو',
          ],
          correctIndex: 0,
          explanationAr: 'الجملة الأخيرة كتوصف نهار عادي ولكن مزيان: العائلة، القهوة، والمشي للخدمة.',
        ),
      ],
      minutes: 1,
      sentences: [
        StorySentence(en: 'I wake up at seven every morning.', ar: 'كنفيق فالسبعة كل صباح.'),
        StorySentence(en: 'I make coffee and I eat bread with cheese.', ar: 'كنوجد قهوة وكنّكل خبز مع الجبن.'),
        StorySentence(en: 'My sister drinks tea, not coffee.', ar: 'أختي كتشرب أتاي، ماشي قهوة.'),
        StorySentence(en: 'We sit near the window and we talk about the day.', ar: 'كنگلسو حد الشرجم وكنهضرو على النهار.'),
        StorySentence(en: 'At eight, I go to work by bus.', ar: 'فالثمانية، كنمشي للخدمة بالطوبيس.'),
        StorySentence(en: 'The bus is slow, but I am happy.', ar: 'الطوبيس بطيء، ولكن أنا فرحان.'),
      ],
      glossary: {
        'wake': 'يفيق',
        'bread': 'خبز',
        'cheese': 'جبن',
        'window': 'شرجم',
        'slow': 'بطيء',
      },
    ),
    Story(
      id: 'story_a1_02',
      level: 'A1',
      titleAr: 'الطريق للسوق',
      titleEn: 'The way to the market',
      questions: const [
        StoryQuestion(
          kind: StoryQuestionKind.detail,
          questionAr: 'أشمن نهار كيمشي للسوق مع أمو؟',
          options: [
            'السبت',
            'الأحد',
            'الاثنين',
            'الجمعة',
          ],
          correctIndex: 0,
          explanationAr: 'القصة كتبدا: «On Saturday I go to the market».',
        ),
        StoryQuestion(
          kind: StoryQuestionKind.detail,
          questionAr: 'شنو كيشريو من السوق؟',
          options: [
            'طماطم، بصل، وشوية حوت',
            'غير الحوت',
            'خضرة وفاكية',
            'لحم وخبز',
          ],
          correctIndex: 0,
          explanationAr: 'القصة كتعدد: «tomatoes, onions and a little fish».',
        ),
        StoryQuestion(
          kind: StoryQuestionKind.inference,
          questionAr: 'علاش الحوت مزيان هاد النهار؟',
          options: [
            'حيت طري ورخيص',
            'حيت غالي',
            'حيت مجمد',
            'حيت باقي من البارح',
          ],
          correctIndex: 0,
          explanationAr: '«The fish is fresh and cheap today» كتجمع الجودة والثمن.',
        ),
      ],
      minutes: 1,
      sentences: [
        StorySentence(en: 'On Saturday I go to the market with my mother.', ar: 'السبت كنمشي للسوق مع أمي.'),
        StorySentence(en: 'The market is near our house.', ar: 'السوق قريب من دارنا.'),
        StorySentence(en: 'We buy tomatoes, onions and a little fish.', ar: 'كنشريو الطماطم والبصل وشوية حوت.'),
        StorySentence(en: 'The fish is fresh and cheap today.', ar: 'الحوت طري ورخيص اليوم.'),
        StorySentence(en: 'My mother pays in cash, and the seller gives us change.', ar: 'أمي كتخلص كاش، والبياع كيعطينا الصرف.'),
        StorySentence(en: 'We walk home and I carry the bag.', ar: 'كنمشيو للدار وأنا كنحمل الكيس.'),
      ],
      glossary: {
        'market': 'سوق',
        'onions': 'بصل',
        'fresh': 'طري',
        'cheap': 'رخيص',
        'change': 'الصرف',
      },
    ),
    // ------------------------------- A2 -------------------------------
    Story(
      id: 'story_a2_01',
      level: 'A2',
      titleAr: 'طيارة متأخرة',
      titleEn: 'A delayed flight',
      questions: const [
        StoryQuestion(
          kind: StoryQuestionKind.detail,
          questionAr: 'فين كان الراوي ملي وقع التأخير؟',
          options: [
            'فالمطار',
            'فالمحطة',
            'فالفندق',
            'فالدار',
          ],
          correctIndex: 0,
          explanationAr: 'القصة كتبدا فالمطار: «At the airport, the screen showed a long delay».',
        ),
        StoryQuestion(
          kind: StoryQuestionKind.detail,
          questionAr: 'علاش تأخرت الطيارة؟',
          options: [
            'حيت الجو كان خايب',
            'حيت الراوي وصل متأخر',
            'حيت المطار كان مسدود',
            'حيت الطيارة تبدلت',
          ],
          correctIndex: 0,
          explanationAr: 'الموظفة قالت: «the weather was bad and the plane was late».',
        ),
        StoryQuestion(
          kind: StoryQuestionKind.inference,
          questionAr: 'كيفاش سالت القصة؟',
          options: [
            'الرحلة مشات مزيان والمدينة كانت زوينة',
            'الرحلة تلغات ورجع للدار',
            'بقى فالمطار',
            'سافر لمدينة أخرى',
          ],
          correctIndex: 0,
          explanationAr: 'الجملة الأخيرة: «the flight was fine and the city was beautiful».',
        ),
      ],
      minutes: 1,
      sentences: [
        StorySentence(en: 'Last month I travelled to Istanbul for a short holiday.', ar: 'الشهر اللي فات سافرت لإسطنبول فعطلة قصيرة.'),
        StorySentence(en: 'At the airport, the screen showed a long delay.', ar: 'فالمطار، الشاشة ورات تأخير طويل.'),
        StorySentence(en: 'I asked the woman at the desk what happened.', ar: 'سولت المرا اللي فالبانكة شنو وقع.'),
        StorySentence(en: 'She said the weather was bad and the plane was late.', ar: 'قالت ليا الجو كان خايب والطيارة تأخرت.'),
        StorySentence(en: 'I waited three hours and drank two coffees.', ar: 'تسنيت تلات سوايع وشربت جوج قهاوي.'),
        StorySentence(en: 'In the end, the flight was fine and the city was beautiful.', ar: 'فالآخر، الطيارة كانت مزيانة والمدينة كانت زوينة.'),
      ],
      glossary: {
        'delay': 'تأخير',
        'weather': 'الجو',
        'waited': 'تسنى',
        'flight': 'طيارة / رحلة',
        'in the end': 'فالآخر',
      },
    ),
    Story(
      id: 'story_a2_02',
      level: 'A2',
      titleAr: 'أول يوم فالخدمة',
      titleEn: 'First day at work',
      questions: const [
        StoryQuestion(
          kind: StoryQuestionKind.detail,
          questionAr: 'علاش وصل بكري لأول نهار فالخدمة؟',
          options: [
            'حيت ما بغاش يتأخر',
            'حيت الطوبيس كان بكري',
            'حيت المدير طلب منو',
            'حيت سكن حدا الشركة',
          ],
          correctIndex: 0,
          explanationAr: '«I arrived early because I did not want to be late».',
        ),
        StoryQuestion(
          kind: StoryQuestionKind.detail,
          questionAr: 'شكون وراه المكتب وماكينة القهوة؟',
          options: [
            'زميل',
            'المدير',
            'الحارس',
            'كليان',
          ],
          correctIndex: 0,
          explanationAr: '«A colleague showed me the office and the coffee machine».',
        ),
        StoryQuestion(
          kind: StoryQuestionKind.inference,
          questionAr: 'كيفاش حس فالآخر ديال النهار؟',
          options: [
            'عييان ولكن فرحان',
            'غضبان على المدير',
            'خايف من الخدمة',
            'حزين حيت غلط',
          ],
          correctIndex: 0,
          explanationAr: 'واخا دار جوج غلطات صغار، سال النهار «tired but happy».',
        ),
      ],
      minutes: 1,
      sentences: [
        StorySentence(en: 'My first day at the new job was a little difficult.', ar: 'أول نهار فالصونطرڤيل الجديدة كان صعيب شوية.'),
        StorySentence(en: 'I arrived early because I did not want to be late.', ar: 'وصلت بكري حيت ما بغيتش نتأخر.'),
        StorySentence(en: 'A colleague showed me the office and the coffee machine.', ar: 'زميل وراني المكتب وماكينة القهوة.'),
        StorySentence(en: 'In the afternoon, my manager explained my tasks.', ar: 'فالعشية، المدير شرح ليا المهام ديالي.'),
        StorySentence(en: 'I made two small mistakes, but nobody was angry.', ar: 'درت جوج غلطات صغار، ولكن حتى حد ما تعصب.'),
        StorySentence(en: 'At six I went home tired but happy.', ar: 'فالستة مشيت للدار عييان ولكن فرحان.'),
      ],
      glossary: {
        'colleague': 'زميل',
        'manager': 'المدير',
        'tasks': 'المهام',
        'mistakes': 'غلطات',
        'tired': 'عييان',
      },
    ),
    // ------------------------------- B1 -------------------------------
    Story(
      id: 'story_b1_01',
      level: 'B1',
      titleAr: 'القطة اللي عادت',
      titleEn: 'The cat that came back',
      questions: const [
        StoryQuestion(
          kind: StoryQuestionKind.detail,
          questionAr: 'أشمن لون كان القط سيمبا؟',
          options: [
            'رمادي',
            'كحل',
            'بيض',
            'برتقالي',
          ],
          correctIndex: 0,
          explanationAr: '«we had a grey cat called Simba».',
        ),
        StoryQuestion(
          kind: StoryQuestionKind.detail,
          questionAr: 'شحال من نهار غاب القط قبل ما يرجع؟',
          options: [
            'تلاتة',
            'جوج',
            'أربعة',
            'سيمانة',
          ],
          correctIndex: 0,
          explanationAr: '«After three days, we thought he was lost forever».',
        ),
        StoryQuestion(
          kind: StoryQuestionKind.vocabulary,
          questionAr: 'شنو معنى «lost» فجملة «we thought he was lost forever»؟',
          options: [
            'ضاع وما بقاش كيتلقى',
            'مات',
            'هرب',
            'مرض',
          ],
          correctIndex: 0,
          explanationAr: '«lost» هنا كتعني ضاع، و«forever» كتعني للأبد.',
        ),
        StoryQuestion(
          kind: StoryQuestionKind.inference,
          questionAr: 'علاش الكاتب وصف القط بـ«thin and dirty, but alive»؟',
          options: [
            'باش يبين بلي رجع ضعيف وموسخ ولكن عايش',
            'باش يبين بلي كان سمين',
            'باش يبين بلي كان مريض وما رجعش',
            'باش يبين بلي كان نقي',
          ],
          correctIndex: 0,
          explanationAr: 'الوصف كيبين الحالة اللي رجع بيها من بعد التلاتة يام.',
        ),
      ],
      minutes: 1,
      sentences: [
        StorySentence(en: 'When I was a child, we had a grey cat called Simba.', ar: 'ملي كنت صغير، كان عندنا قط رمادي سميتو سيمبا.'),
        StorySentence(en: 'One evening he disappeared and we could not find him anywhere.', ar: 'شي عشية تغيب وما لقيناهش حتى بلاصة.'),
        StorySentence(en: 'We looked in the garden, in the street and under the cars.', ar: 'قلبنا فالعشيشة، فالزنقة، وتحت الطوموبيلات.'),
        StorySentence(en: 'After three days, we thought he was lost forever.', ar: 'من بعد تلات يام، حسبنا بللي ضاع للأبد.'),
        StorySentence(en: 'Then, on Sunday morning, I heard a small sound at the door.', ar: 'من بعد، نهار الأحد فالصباح، سمعت صوت صغير فالباب.'),
        StorySentence(en: 'Simba was back, thin and dirty, but alive.', ar: 'سيمبا رجع، رقيق وموسخ، ولكن حي.'),
        StorySentence(en: 'He slept for two days, and then he asked for food again.', ar: 'نعس جوج يام، ومن بعد عاود طلب الماكلة.'),
      ],
      glossary: {
        'disappeared': 'تغيب',
        'forever': 'للأبد',
        'thin': 'رقيق',
        'dirty': 'موسخ',
        'alive': 'حي',
      },
    ),
    Story(
      id: 'story_b1_02',
      level: 'B1',
      titleAr: 'الامتحان اللي بدل الخطة',
      titleEn: 'The exam that changed the plan',
      questions: const [
        StoryQuestion(
          kind: StoryQuestionKind.detail,
          questionAr: 'شنو كان باغي يقرا فالبداية؟',
          options: [
            'الطب',
            'المعلوميات',
            'التجارة',
            'الهندسة',
          ],
          correctIndex: 0,
          explanationAr: '«I had planned to study medicine».',
        ),
        StoryQuestion(
          kind: StoryQuestionKind.detail,
          questionAr: 'شكون نصحو يجرب المعلوميات؟',
          options: [
            'الأستاذ',
            'باه',
            'صاحبو',
            'الطبيب',
          ],
          correctIndex: 0,
          explanationAr: '«My teacher advised me to try computer science instead».',
        ),
        StoryQuestion(
          kind: StoryQuestionKind.vocabulary,
          questionAr: 'شنو معنى «chance» فجملة «I decided to give it a chance»؟',
          options: [
            'فرصة',
            'حظ فقط',
            'اختيار صعيب',
            'تغيير',
          ],
          correctIndex: 0,
          explanationAr: '«give it a chance» كتعني عطاه فرصة باش يجرب.',
        ),
        StoryQuestion(
          kind: StoryQuestionKind.inference,
          questionAr: 'شنو الدرس من هاد القصة؟',
          options: [
            'باب مسدود يقدر يوصلك لطريق أحسن',
            'خاصك تختار الطب دايما',
            'الامتحان ما عندو قيمة',
            'الأستاذ دايما كيغلط',
          ],
          correctIndex: 0,
          explanationAr: 'الجملة الأخيرة: «Sometimes a closed door leads to a better road».',
        ),
      ],
      minutes: 1,
      sentences: [
        StorySentence(en: 'I had planned to study medicine, but my results were not good enough.', ar: 'كنت مخطط نقرا الطب، ولكن النقط ديالي ما كانوش كافيين.'),
        StorySentence(en: 'At first I was disappointed and I did not know what to do.', ar: 'فالبداية تحبطت وما كنتش عارف شنو ندير.'),
        StorySentence(en: 'My teacher advised me to try computer science instead.', ar: 'الأستاذ نصحني نجرب المعلوميات بلاصة الطب.'),
        StorySentence(en: 'I was not sure, but I decided to give it a chance.', ar: 'ما كنتش متأكد، ولكن قررت نعطيها فرصة.'),
        StorySentence(en: 'Two years later, I am building apps that people use every day.', ar: 'جوج سنين من بعد، كنطور تطبيقات الناس كتستعملها كل نهار.'),
        StorySentence(en: 'Sometimes a closed door leads to a better road.', ar: 'بعض المرات، باب مسدود كيوصلك لطريق أحسن.'),
      ],
      glossary: {
        'planned': 'مخطط',
        'disappointed': 'محبط',
        'advised': 'نصح',
        'chance': 'فرصة',
        'leads': 'كيوصّل',
      },
    ),
    // ------------------------------- B2 -------------------------------
    Story(
      id: 'story_b2_01',
      level: 'B2',
      titleAr: 'المشروع اللي تعلمت منو',
      titleEn: 'The project that taught me',
      questions: const [
        StoryQuestion(
          kind: StoryQuestionKind.detail,
          questionAr: 'شحال من شهر صرف الفريق قبل ما يكتاشف المشكل؟',
          options: [
            'ستة شهور',
            'تلاتة شهور',
            'عام',
            'جوج شهور',
          ],
          correctIndex: 0,
          explanationAr: '«Our team spent six months building a product that nobody wanted».',
        ),
        StoryQuestion(
          kind: StoryQuestionKind.detail,
          questionAr: 'علاش ما جربوش الفكرة بكري؟',
          options: [
            'حيت كانو مقتنعين بلي الفكرة قوية',
            'حيت ما كانش عندهم وقت',
            'حيت الكليان ما بغاوش',
            'حيت ما كانش عندهم فلوس',
          ],
          correctIndex: 0,
          explanationAr: '«We were convinced the idea was strong, so we did not test it early».',
        ),
        StoryQuestion(
          kind: StoryQuestionKind.vocabulary,
          questionAr: 'شنو معنى «feedback» فهاد القصة؟',
          options: [
            'التغذية الراجعة من الكليان',
            'الفلوس اللي دخلو',
            'الوقت اللي ضاع',
            'الكود اللي كتبو',
          ],
          correctIndex: 0,
          explanationAr: '«Their feedback was uncomfortable» كتشير لرأي الكليان.',
        ),
        StoryQuestion(
          kind: StoryQuestionKind.inference,
          questionAr: 'شنو الدرس اللي خرجو بيه؟',
          options: [
            'هضر مع المستخدمين قبل ما تكتب الكود',
            'بني بسرعة وبلا اختبار',
            'الكليان دايما ساكتين',
            'التصميم أهم من الاستعمال',
          ],
          correctIndex: 0,
          explanationAr: 'الجملة الأخيرة كتلخص الدرس: «talk to users before you write code».',
        ),
      ],
      minutes: 1,
      sentences: [
        StorySentence(en: 'Our team spent six months building a product that nobody wanted.', ar: 'الفريق ديالنا صرف ستة شهور كيبني منتج حتى حد ما بغاه.'),
        StorySentence(en: 'We were convinced the idea was strong, so we did not test it early.', ar: 'كنا مقتنعين بللي الفكرة قوية، إذن ما جربناهاش بكري.'),
        StorySentence(en: 'The first demo was impressive, but the customers stayed silent.', ar: 'أول عرض كان مثير، ولكن الكليان بقاو ساكتين.'),
        StorySentence(en: 'Their feedback was uncomfortable, yet it was exactly what we needed.', ar: 'التغذية الراجعة ديالهم كانت مزعجة، ولكن كانت بالضبط اللي محتاجين.'),
        StorySentence(en: 'We rebuilt the core around one simple use case and shipped it in three weeks.', ar: 'عاودنا بنينا الأساس حول حالة استعمال وحدة بسيطة وطلقناها فتلات سيمانات.'),
        StorySentence(en: 'The lesson was clear: talk to users before you write code.', ar: 'الدرس كان واضح: هضر مع المستخدمين قبل ما تكتب الكود.'),
      ],
      glossary: {
        'convinced': 'مقتنع',
        'impressive': 'مثير / مزيان بزاف',
        'feedback': 'تغذية راجعة',
        'uncomfortable': 'مزعج',
        'use case': 'حالة استعمال',
      },
    ),
    Story(
      id: 'story_b2_02',
      level: 'B2',
      titleAr: 'مدينة بلا طوموبيلات',
      titleEn: 'A city without cars',
      questions: const [
        StoryQuestion(
          kind: StoryQuestionKind.detail,
          questionAr: 'شنو قرر المجلس الجماعي يدير؟',
          options: [
            'يحيّد الطوموبيلات من المركز',
            'يزيد الطوموبيلات فالمركز',
            'يبني باركينغات',
            'يسد الحوانت',
          ],
          correctIndex: 0,
          explanationAr: '«a plan to remove cars from the centre».',
        ),
        StoryQuestion(
          kind: StoryQuestionKind.detail,
          questionAr: 'شكون كان قلقان من الخطة؟',
          options: [
            'مولين الحوانت',
            'الساكنة كاملين',
            'السواقين',
            'الأطفال',
          ],
          correctIndex: 0,
          explanationAr: '«Shop owners were worried that they would lose customers».',
        ),
        StoryQuestion(
          kind: StoryQuestionKind.vocabulary,
          questionAr: 'شنو معنى «nevertheless» فآخر جملة؟',
          options: [
            'ومع ذلك',
            'بالتأكيد',
            'من بعد',
            'بزاف',
          ],
          correctIndex: 0,
          explanationAr: '«nevertheless» كتربط بين المشاكل اللي بقاو والنتيجة الإيجابية.',
        ),
        StoryQuestion(
          kind: StoryQuestionKind.inference,
          questionAr: 'شنو كتبين النتيجة من بعد عام؟',
          options: [
            'المبيعات ما طاحوش وشي حوانت ولات أحسن',
            'الحوانت كاملين سدو',
            'الناس رجعو للطوموبيلات',
            'الهوا ولات موسخة',
          ],
          correctIndex: 0,
          explanationAr: '«Sales did not fall; in fact, some shops reported better weekends».',
        ),
      ],
      minutes: 1,
      sentences: [
        StorySentence(en: 'The city council announced a plan to remove cars from the centre.', ar: 'المجلس الجماعي أعلن خطة باش يحيّد الطوموبيلات من المركز.'),
        StorySentence(en: 'Shop owners were worried that they would lose customers.', ar: 'مولين الحوانت كانو قلقانين باش ما يخسروش الكليان.'),
        StorySentence(en: 'A year later, the streets were quieter and the air was cleaner.', ar: 'عام من بعد، الزناقي ولات هادية والهوا ولات نقية.'),
        StorySentence(en: 'Sales did not fall; in fact, some shops reported better weekends.', ar: 'المبيعات ما طاحوش؛ بالعكس، شي حوانت قالو بللي نهاية الأسبوع ولات أحسن.'),
        StorySentence(en: 'The change was not easy, and some residents still complain about parking.', ar: 'التغيير ما كانش ساهل، ومازال شي ساكنة كتشكي من الباركينغ.'),
        StorySentence(en: 'Nevertheless, most people now say they would not go back.', ar: 'ومع ذلك، معظم الناس دابا كيقولو بللي ما غاديش يرجعو للور.'),
      ],
      glossary: {
        'council': 'المجلس الجماعي',
        'announced': 'أعلن',
        'worried': 'قلقان',
        'residents': 'ساكنة',
        'nevertheless': 'ومع ذلك',
      },
    ),
  ];

  static List<Story> byLevel(String level) =>
      stories.where((s) => s.level == level).toList();

  static List<String> get levels {
    final seen = <String>[];
    for (final story in stories) {
      if (!seen.contains(story.level)) {
        seen.add(story.level);
      }
    }
    return seen;
  }

  static Story? findById(String id) {
    for (final story in stories) {
      if (story.id == id) {
        return story;
      }
    }
    return null;
  }
}
