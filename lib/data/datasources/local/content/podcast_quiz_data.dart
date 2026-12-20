import '../../../../domain/models/podcast_models.dart';

/// أسئلة الفهم ديال البودكاست: 3 أسئلة لكل حلقة، مبنية على النص
/// اللي كيتسمع فالحلقة نفسها (transcript) ماشي على العنوان.
class PodcastQuizData {
  const PodcastQuizData._();

  static const Map<String, List<PodcastQuestion>> questions = {
    'a1_07': [
      PodcastQuestion(
        questionAr: 'شكون هي المديرة ديال آنا فالمكتب؟',
        options: ['Caty Weaver', 'Anne', 'Amelia'],
        correctIndex: 0,
        explanationAr: 'كاتي ويڤر هي اللي قالت لآنا: "I am your boss, Caty Weaver".',
      ),
      PodcastQuestion(
        questionAr: 'شنو كانت كتدير آن (Anne) ملي سولاتها آنا شنو كتدير؟',
        options: ['She is reading.', 'She is writing.', 'She is recording a show.'],
        correctIndex: 1,
        explanationAr: 'آن قالت: "Um, I’m writing." وآنا عاودت: "You are writing a lot!"',
      ),
      PodcastQuestion(
        questionAr: 'علاش جوناثان تغضّب من آنا؟',
        options: [
          'Anna spilled his papers.',
          'Anna interrupted his show, so he has to record again.',
          'Anna took his coffee.',
        ],
        correctIndex: 1,
        explanationAr: 'جوناثان قال: "now I have to record again!" حيت آنا قطعت ليه التسجيل.',
      ),
    ],
    'a1_11': [
      PodcastQuestion(
        questionAr: 'شحال من كتاب خاص آنا ترجع للمكتبة؟',
        options: ['Two books', 'Three books', 'Four books'],
        correctIndex: 1,
        explanationAr: 'آنا قالت: "I need to return three books to the library."',
      ),
      PodcastQuestion(
        questionAr: 'فين كاين صندوق البريد (mailbox)؟',
        options: ['Behind the bank', 'Across from the store', 'Next to the library'],
        correctIndex: 1,
        explanationAr: 'مارشا قالت: "there is a mailbox across from the store."',
      ),
      PodcastQuestion(
        questionAr: 'علاش دخلو للبنك؟',
        options: [
          'باش يحلو حساب جديد',
          'باش ياخدو كاش باش يشريو الطوابع',
          'باش يسولو على المكتبة',
        ],
        correctIndex: 1,
        explanationAr: 'آنا قالت: "Now I have cash. I can buy stamps."',
      ),
    ],
    'a1_31': [
      PodcastQuestion(
        questionAr: 'فين كانت آنا غادية؟',
        options: ['To a football game', 'To a Nationals baseball game', 'To the library'],
        correctIndex: 1,
        explanationAr: 'آنا قالت: "I am taking a bus to a Nationals baseball game!"',
      ),
      PodcastQuestion(
        questionAr: 'علاش أشلي قالت ليها تمشي بكري بزاف قبل 7؟',
        options: [
          'حيت الملعب بعيد',
          'حيت ما عندهاش تذكرة، وخاصها وقت باش تشريها',
          'حيت الميترو كيسد فالسادسة',
        ],
        correctIndex: 1,
        explanationAr: 'أشلي سولاتها "Do you have a ticket?" وقالت ليها: "you should go a lot earlier than 7 o’clock."',
      ),
      PodcastQuestion(
        questionAr: 'علاش ما شافاتش الماتش فالأخير؟',
        options: ['The tickets were sold out.', 'She arrived after the game.', 'She lost her money.'],
        correctIndex: 0,
        explanationAr: 'فشباك التذاكر قالت: "The tickets are sold out?"',
      ),
    ],
    'a1_41': [
      PodcastQuestion(
        questionAr: 'شنو قالت المديرة على الأرقام فالأول؟',
        options: [
          'الجمهور كينقص',
          'الجمهور كبير بزاف',
          'البرنامج تسد',
        ],
        correctIndex: 0,
        explanationAr: 'المديرة قالت: "Your audience is going down, down, DOWN!"',
      ),
      PodcastQuestion(
        questionAr: 'علاش المديرة كانت غالطة فالقراءة ديال الرسم البياني؟',
        options: ['The chart was upside down.', 'The numbers were old.', 'The chart was for another show.'],
        correctIndex: 0,
        explanationAr: 'آنا قالت: "I think the chart is upside down." وقلبتو.',
      ),
      PodcastQuestion(
        questionAr: 'أشمن فكرة (idea poster) كانت المفضلة عند المديرة؟',
        options: [
          '"If at first you SUCCEED; you will be a success."',
          '"WORKING HARD looks hard because it really is hard."',
          '"TEAMWORK works best with a team."',
        ],
        correctIndex: 2,
        explanationAr: 'المديرة قالت: "This is my favorite" على poster ديال "TEAMWORK works best with a team."',
      ),
    ],
    'a1_51': [
      PodcastQuestion(
        questionAr: 'شنو كانت باغية آنا من الماراثون؟',
        options: [
          'تجمع الفلوس للجمعيات',
          'تجري ماراثون وربما تربح ميدالية',
          'تعلم أشلي تجري',
        ],
        correctIndex: 1,
        explanationAr: 'آنا قالت: "I want to challenge myself in a marathon and maybe win a medal!"',
      ),
      PodcastQuestion(
        questionAr: 'شنو نصيحة أشلي على التدريب؟',
        options: [
          'تتدرب شوية كل نهار، ماشي كلشي مرة وحدة',
          'تتدرب غير فالويكاند',
          'ما تتدربش قبل السباق',
        ],
        correctIndex: 0,
        explanationAr: 'أشلي قالت: "training a little every day is a good habit... Not all at once!"',
      ),
      PodcastQuestion(
        questionAr: 'علاش ما قدراتش آنا تشارك فالسباق؟',
        options: ['The race was full.', 'The race was for children.', 'She was too late.'],
        correctIndex: 1,
        explanationAr: 'المرا قالت ليها: "this race is for children. You can’t run with the children."',
      ),
    ],
    'a2_06': [
      PodcastQuestion(
        questionAr: 'شنو هي الـDC Ducks؟',
        options: [
          'طوبيس عادي',
          'باتو عندو عجلات، كيمشي فالطريق ومن بعد فالماء',
          'متحف ديال البط',
        ],
        correctIndex: 1,
        explanationAr: 'آنا قالت: "the boat with wheels! We will ride on the road and then sail on the water!"',
      ),
      PodcastQuestion(
        questionAr: 'فين كان النصب التذكاري ديال واشنطن (Washington Monument)؟',
        options: ['On the right', 'On the left', 'Behind the bus'],
        correctIndex: 1,
        explanationAr: 'آنا قالت: "the Washington Monument is on the left!"',
      ),
      PodcastQuestion(
        questionAr: 'شنو قال الولد على الداخل ديال البيت الأبيض؟',
        options: [
          'كاين پيسين، سينما، و32 حمام',
          'كاين غير مكتب الرئيس',
          'كاين متحف ديال الكلاب',
        ],
        correctIndex: 0,
        explanationAr: 'الولد قال: "Inside the White House there is a swimming pool, a movie theater and 32 bathrooms!"',
      ),
    ],
    'a2_11': [
      PodcastQuestion(
        questionAr: 'شحال من ساعة بقاو آنا وپيت كيقدمو التقرير بلا توقف؟',
        options: ['24 hours', '48 hours', '72 hours'],
        correctIndex: 1,
        explanationAr: 'آنا قالت: "We had reported together for 48 hours straight!"',
      ),
      PodcastQuestion(
        questionAr: 'شحال من بوصة ديال الثلج طاحت (رقم قياسي)؟',
        options: ['19 inches', '29 inches', '39 inches'],
        correctIndex: 1,
        explanationAr: 'آنا قالت: "29 inches of snow has fallen... is a record!"',
      ),
      PodcastQuestion(
        questionAr: 'شنو وقع مع كيس ديال الپوپ كورن؟',
        options: ['آنا كلاتو', 'پيت كلاتو (كان فليتو)', 'طاح فالثلج'],
        correctIndex: 1,
        explanationAr: 'پيت قال "I haven’t seen it" والحال بلي الپوپ كورن كان فليتو.',
      ),
    ],
    'a2_13': [
      PodcastQuestion(
        questionAr: 'شنو كيديرو مربيو النحل باش النحل يبقى هادي؟',
        options: ['كيشعلو الدخان (smoker)', 'كيعطيوهوم سكر', 'كيهزوهم فالليل'],
        correctIndex: 0,
        explanationAr: 'كارولين قالت: "If I use a smoker, the bees will stay calm."',
      ),
      PodcastQuestion(
        questionAr: 'شكون كيضع البيض فالنحل؟',
        options: ['The worker bees', 'The drone bees', 'The queen bee'],
        correctIndex: 2,
        explanationAr: 'كارولين قالت: "The queen bee lays the eggs."',
      ),
      PodcastQuestion(
        questionAr: 'شنو تقدر تدير باش تعاون النحل؟',
        options: [
          'تزرع ورد محلي وكتشري العسل المحلي',
          'تجيب النحل للدار',
          'تعطي النحل ما وحلوة',
        ],
        correctIndex: 0,
        explanationAr: 'كارولين قالت: "plant native flowers that bees like" و"Buying local honey also helps the bees."',
      ),
    ],
    'a2_17': [
      PodcastQuestion(
        questionAr: 'شنو عطات المديرة لآنا وپيت؟',
        options: [
          'شنطات ديال الدقيق بحال الدراري',
          'كاميرا جديدة',
          'عطلة ديال ستة أيام',
        ],
        correctIndex: 0,
        explanationAr: 'المديرة قالت: "Here are your babies!" وپيت رد: "Those are bags of flour."',
      ),
      PodcastQuestion(
        questionAr: 'شحال من نهار خاصهم يعتنو بالـ«طفل»؟',
        options: ['Three days', 'Six days', 'Ten days'],
        correctIndex: 1,
        explanationAr: 'المديرة قالت: "for the next six days, this is your baby."',
      ),
      PodcastQuestion(
        questionAr: 'شنو ممنوع يديرو؟',
        options: [
          'يخليو «الطفل» بوحدو',
          'يهضرو مع والدين عازبين',
          'يمشيو للخدمة',
        ],
        correctIndex: 0,
        explanationAr: 'المديرة قالت: "Do not leave your babies alone. A baby cannot take care of itself."',
      ),
    ],
    'a2_24': [
      PodcastQuestion(
        questionAr: 'شنو كان السؤال اللي سولات آنا الشاب؟',
        options: [
          'واش يفضل يكون سوبرهيرو بالصدفة ولا يتزاد سوبرهيرو',
          'واش كيحب الأفلام ديال السوبرهيرو',
          'واش غادي للمؤتمر',
        ],
        correctIndex: 0,
        explanationAr: 'آنا سولات: "would you rather become a superhero by accident... or be born a superhero?"',
      ),
      PodcastQuestion(
        questionAr: 'شنو وقع لآنا فالمؤتمر؟',
        options: ['ضربتها الصاعقة (lightning)', 'طاحت من السلم', 'ضاعت ليها الشنطة'],
        correctIndex: 0,
        explanationAr: 'الپروفيسور قال: "Anna was just hit by lightning."',
      ),
      PodcastQuestion(
        questionAr: 'شنو بغات تسمى آنا؟',
        options: ['Super Anna', 'Lightning Bolt Lady', 'Wonder Woman'],
        correctIndex: 1,
        explanationAr: 'آنا قالت: "I would rather be called Lightning Bolt Lady!"',
      ),
    ],
    'b1_spreadthin': [
      PodcastQuestion(
        questionAr: 'علاش الطلبة كيرسبو فالكورس؟',
        options: [
          'ما جابوش فالمشروع فالأجل',
          'ما كيجيوش للقسم',
          'ما عندهمش الكتاب',
        ],
        correctIndex: 0,
        explanationAr: 'الأستاذ قال: "They all missed an important deadline for a project."',
      ),
      PodcastQuestion(
        questionAr: 'شنو كانو كيديرو الطلبة غير القراية؟',
        options: [
          'ريبوتيسيال ديال مسرحية كل ليلة وخدمة part-time',
          'سفر بزاف',
          'تدريب ديال الكورة',
        ],
        correctIndex: 0,
        explanationAr: 'قال: "they have had rehearsals every night for the past month. And many have part-time jobs as well."',
      ),
      PodcastQuestion(
        questionAr: 'شنو غادي يدير الأستاذ؟',
        options: [
          'غادي يمدد الأجل ومن بعد ينبههم',
          'غادي يلغي المشروع',
          'غادي ينقص النقط',
        ],
        correctIndex: 0,
        explanationAr: 'قال: "first I’ll extend the deadline. And then I’m going to warn them..."',
      ),
    ],
    'b1_dishup': [
      PodcastQuestion(
        questionAr: 'شنو معنى signature dish؟',
        options: [
          'الطبق اللي مشهور بيه الواحد وكيعرفوه بيه',
          'طبق كيتاكل غير فالعياد',
          'طبق ديال الحلوة',
        ],
        correctIndex: 0,
        explanationAr: 'فالحلقة: "a signature dish is a dish we are known for making well... it identifies us."',
      ),
      PodcastQuestion(
        questionAr: '«to dish out» فالحلقة كتعني؟',
        options: [
          'تفرق ماكلة فالطبسيل',
          'تعطي ولا تقول تفاصيل، نكت، ولا حتى كلام قاسح',
          'تغسل الطباسل',
        ],
        correctIndex: 1,
        explanationAr: 'فالحلقة: "We can also dish out things, like jokes or even insults."',
      ),
      PodcastQuestion(
        questionAr: 'شنو معنى «they can dish it out, but they can’t take it»؟',
        options: [
          'كيهدرو على الناس وما كيقبلوش اللي يتقال ليهم',
          'ما كيعرفوش يطبخو',
          'كيعاونو الناس دايماً',
        ],
        correctIndex: 0,
        explanationAr: 'فالحلقة: كيشاركو انتقادات قاسحة، ولكن ما كيشوفوش راسهم مستحقين نفس المعاملة.',
      ),
    ],
    'b1_kneejerk': [
      PodcastQuestion(
        questionAr: 'منين جاي التعبير knee-jerk؟',
        options: [
          'من الطب: ضربة على الوتر تحت الركبة كتخلي الرجل تتحرك بلا إرادة',
          'من الرياضة',
          'من الطبخ',
        ],
        correctIndex: 0,
        explanationAr: 'فالحلقة: "an involuntary forward kick produced by a light blow on the tendon below the kneecap."',
      ),
      PodcastQuestion(
        questionAr: 'شنو الفرق بين knee-jerk reaction و gut reaction؟',
        options: [
          'knee-jerk رد فعل بلا تفكير (وغالباً كيتقال فالنقد)، و gut reaction إحساس داخلي كيفحّر',
          'ما كاين حتى فرق',
          'knee-jerk كيتقال غير فالطب',
        ],
        correctIndex: 0,
        explanationAr: 'فالحلقة: knee-jerk كيتستعمل فالنقد، و gut reaction إحساس داخلي كيحذرك.',
      ),
      PodcastQuestion(
        questionAr: 'شنو وقع لصاحب الحلقة فالجبال؟',
        options: [
          'حس بإحساس داخلي رجع، ومن بعد عرف بلي كان دب خطير فالمنطقة',
          'ضاع فالطريق',
          'لقى دب وقتلو',
        ],
        correctIndex: 0,
        explanationAr: 'فالحلقة: "my gut instinct was to turn around... I later found out that a dangerous bear had been sighted."',
      ),
    ],
    'b1_jackfrost': [
      PodcastQuestion(
        questionAr: 'شكون هو Jack Frost؟',
        options: [
          'شخصية خيالية كتمثل الشتا والبرد',
          'عالم ديال الطقس',
          'لاعب هوكي',
        ],
        correctIndex: 0,
        explanationAr: 'فالحلقة: "He is the personification of winter, a human form of winter weather."',
      ),
      PodcastQuestion(
        questionAr: 'شنو معنى «bundle up»؟',
        options: ['تلبس حوايج سخونة بزاف', 'تجمع الحطب', 'تجري باش تسخن'],
        correctIndex: 0,
        explanationAr: 'فالحلقة: "You should wear enough clothing to stay warm."',
      ),
      PodcastQuestion(
        questionAr: 'علاش صاحبة الحلقة عطات الجاكيط ديالها لصاحبها فالأخير؟',
        options: [
          'حيت خوّفها بلي غادي تتجمد من البرد',
          'حيت كان الجاكيط ديالو زوين',
          'حيت بغات تمشي فبلاصتو',
        ],
        correctIndex: 0,
        explanationAr: 'خوّفها بسيناريوهات ديال البرد حتى قالت: "Stop! Stop!! You win! Give me your coat!"',
      ),
    ],
    'b1_kickoff': [
      PodcastQuestion(
        questionAr: '«kick off» فالحياة اليومية كتعني؟',
        options: ['تبدا شي حاجة (مشروع، عام)', 'تسالي شي حاجة', 'تأجل شي حاجة'],
        correctIndex: 0,
        explanationAr: 'فالحلقة: "The term kickoff is commonly used to describe the start of an event or project."',
      ),
      PodcastQuestion(
        questionAr: '«punt» كتعني؟',
        options: [
          'تأجل القرار ولا تعطي المهمة لشي حد آخر',
          'تربح الماتش',
          'تعاود من اللول',
        ],
        correctIndex: 0,
        explanationAr: 'فالحلقة: "When we punt something, we give our task, job, or responsibility to someone else... to delay a decision."',
      ),
      PodcastQuestion(
        questionAr: '«move the goalposts» كتعني؟',
        options: [
          'تبدل الشروط ولا الهدف باش يصعّب على شي حد يوصل',
          'تنقل الملعب لبلاصة أخرى',
          'تزيد النقط',
        ],
        correctIndex: 0,
        explanationAr: 'فالحلقة: "you are accusing them of changing the rules or end goals to make it difficult for you to succeed."',
      ),
    ],
    'b2_writing': [
      PodcastQuestion(
        questionAr: 'شكون هي الضيفة فالدرس؟',
        options: [
          'Jennifer Ahern-Dodson من Duke University',
          'Marla Yoshida من California',
          'Suzanne Meyer من Tennessee',
        ],
        correctIndex: 0,
        explanationAr: 'فالحلقة: "Our guest is Jennifer Ahern-Dodson... at Duke University."',
      ),
      PodcastQuestion(
        questionAr: 'علاش الناس كيعانيو فالكتابة حسب الحلقة؟',
        options: [
          'حيت كيركزو على المنتوج النهائي (شحال من صفحة) قبل ما يبداو',
          'حيت ما كيعرفوش الإنجليزية',
          'حيت ما عندهمش وقت',
        ],
        correctIndex: 0,
        explanationAr: 'فالحلقة: "focusing on the end makes it really hard to get started."',
      ),
      PodcastQuestion(
        questionAr: 'شنو كتعاون الكاتب يبدا مزيان؟',
        options: [
          'يسول راسو شكون الجمهور وشنو بغى يقول ليه',
          'يكتب بزاف بسرعة',
          'يقرا كتاب كامل قبل',
        ],
        correctIndex: 0,
        explanationAr: 'فالحلقة: "Think about who your audience is, and what it is that you really want to say to them."',
      ),
    ],
    'b2_questions': [
      PodcastQuestion(
        questionAr: 'شكون هي Suzanne Meyer؟',
        options: [
          'assistant director فـEnglish Language Institute، University of Tennessee',
          'أستاذة فالطب',
          'صحافية فـVOA',
        ],
        correctIndex: 0,
        explanationAr: 'فالحلقة: "the assistant director at the English Language Institute at the University of Tennessee, Knoxville."',
      ),
      PodcastQuestion(
        questionAr: 'علاش الأسئلة مهمة للمتعلم؟',
        options: [
          'حيت السؤال هو أول نقطة تواصل، وسؤال ضعيف كينقص مستوى الحوار',
          'حيت كتعطي نقط فالمتحان',
          'حيت كتخلي الأستاذ يجاوب',
        ],
        correctIndex: 0,
        explanationAr: 'فالحلقة: "questions are the first point of contact. And so if my question is not good, then that’s going to direct the level of our conversation."',
      ),
      PodcastQuestion(
        questionAr: 'شنو هما الخطوات الثلاثة ديال الأسئلة؟',
        options: [
          'أسئلة على النص، أسئلة على الحياة ديالك، وأسئلة على أفكار مجردة',
          'أسئلة ساهلة، متوسطة، وصعيبة',
          'أسئلة ديال القواعد، النطق، والكتابة',
        ],
        correctIndex: 0,
        explanationAr: 'فالحلقة: معلومات من النص ← كيفاش كتربط بحياتك ← أفكار مجردة.',
      ),
    ],
    'b2_rootwords': [
      PodcastQuestion(
        questionAr: 'شنو هو root word؟',
        options: [
          'أبسط شكل ديال الكلمة واللي كيحمل المعنى',
          'الكلمة اللي كتجي فالنهاية',
          'كلمة إنجليزية قديمة',
        ],
        correctIndex: 0,
        explanationAr: 'فالحلقة: "A root word is the most basic form of a word."',
      ),
      PodcastQuestion(
        questionAr: 'منين جايين معظم الجذور الإنجليزية؟',
        options: ['من اليونانية واللاتينية', 'من العربية', 'من الألمانية'],
        correctIndex: 0,
        explanationAr: 'فالحلقة: "Most English root words came from the Greek and Latin languages."',
      ),
      PodcastQuestion(
        questionAr: 'شنو كتولي «construct» ملي تزيد ليها «-ion»؟',
        options: ['construction', 'constructive', 'constructing'],
        correctIndex: 0,
        explanationAr: 'فالحلقة: "-ion" كتحول الفعل لاسم: construction.',
      ),
    ],
    'b2_goals': [
      PodcastQuestion(
        questionAr: 'علاش هدف «نطق بحال الناطق الأصلي» ماشي معقول لكبار؟',
        options: [
          'حيت من بعد سن البلوغ الدماغ كيخسر جزء من المرونة فالتحكم فالعضلات ديال الفم',
          'حيت النطق ما كيتعلمش',
          'حيت الناطقين الأصليين ما كيهضروش بواضح',
        ],
        correctIndex: 0,
        explanationAr: 'فالحلقة: "After your physical growth has stopped, the brain loses some of its ability to change the way it controls the muscles of the mouth."',
      ),
      PodcastQuestion(
        questionAr: 'شنو الهدف المعقول حسب Marla Yoshida؟',
        options: [
          'تكون مفهوم بسهولة عند الناس',
          'تحيد الأكسان نهائياً',
          'تهضر بحال مذيع أخبار',
        ],
        correctIndex: 0,
        explanationAr: 'فالحلقة: "being understood easily" هو الهدف المعقول.',
      ),
      PodcastQuestion(
        questionAr: 'شنو كتقول على الإعلانات اللي كيقولو «تحيد الأكسان ف5 دروس»؟',
        options: [
          'ما كاينش معجزات، والعملية كتاخد وقت',
          'كتخدم مزيان',
          'خاصك غير تخلص',
        ],
        correctIndex: 0,
        explanationAr: 'فالحلقة: "It’s not going to happen! There are no miracles."',
      ),
    ],
    'b2_shadowing': [
      PodcastQuestion(
        questionAr: 'شنو هي shadowing؟',
        options: [
          'تختار مقطع قصير وتقلد المتحدث بالضبط: الإيقاع، التوقف، والنغمة',
          'تكتب النص ديال المقطع',
          'تسمع بلا ما تعاود',
        ],
        correctIndex: 0,
        explanationAr: 'فالحلقة: "find a short clip... and then start imitating. And imitate trying to sound exactly like that person."',
      ),
      PodcastQuestion(
        questionAr: 'علاش «listen and repeat» بوحدها ما كافية؟',
        options: [
          'حيت الدماغ كيصفّي الأصوات على حساب اللغة ديالك، إذن ما كتسمعش كل التفاصيل',
          'حيت كتاخد وقت بزاف',
          'حيت ما كتخدمش مع الكبار',
        ],
        correctIndex: 0,
        explanationAr: 'فالحلقة: "your brain interprets them or filters them through the sound system of your own language."',
      ),
      PodcastQuestion(
        questionAr: 'شنو خاصك تعاود فالمقطع؟',
        options: [
          'التوقف والتنفس، الكلمات المشددة، والنغمة',
          'غير الكلمات الصعيبة',
          'غير السرعة',
        ],
        correctIndex: 0,
        explanationAr: 'فالحلقة: "pauses or breaths... which words to emphasize... and intonation."',
      ),
    ],
  };

  static List<PodcastQuestion> forEpisode(String id) =>
      questions[id] ?? const <PodcastQuestion>[];

  static bool hasQuestions(String id) =>
      (questions[id] ?? const <PodcastQuestion>[]).isNotEmpty;
}
