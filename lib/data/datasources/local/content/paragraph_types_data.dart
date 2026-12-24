import '../../../../core/enums/cefr_level.dart';
import '../../../../domain/models/writing_models.dart';

/// أنواع الفقرات: البنية، الروابط، الفقرة النموذجية، وأخطاء شائعة — وتمارين
/// كتابة لكل نوع.
///
/// كلشي محلي (بلا إنترنت وبلا أي API): الدرس والتمارين والتصحيح كاملين فهاد
/// الملف وفـ`ParagraphEvaluator`. الترتيب مقصود: الحجاجية الأولى حيت هي اللي
/// كتلقاها فامتحان 1Bac BIOF.
class ParagraphTypesData {
  const ParagraphTypesData._();

  // ------------------------------------------------------------ الأنواع

  static const ParagraphType argumentative = ParagraphType(
    code: 'argumentative',
    labelAr: 'حجاجية',
    labelEn: 'Argumentative',
    descAr: 'كتدافع على رأي واحد، وكتعطيه جوج حجج وأمثلة، ومن بعد كتختم '
        'بالنتيجة. الرأي كيبان من أول جملة، وكل حجة كتحتاج دليل.',
    whenAr: 'فالامتحان: «Do you agree that…؟» ولا «Should…؟» ولا «Write a '
        'paragraph about the advantages of…». هي الفقرة اللي كتطلب أكثر من '
        'غير الوصف: رأي + حجج + أمثلة.',
    structure: [
      ParagraphStructureStep(
        labelAr: 'الأطروحة (الجملة الرئيسية)',
        hintAr: 'جملة وحدة كتعطي رأيك بوضوح: «In my opinion, …» ولا «I think '
            'that …». بلا «maybe» وبلا جوج آراء فجملة وحدة.',
      ),
      ParagraphStructureStep(
        labelAr: 'الحجة الأولى',
        hintAr: 'أول سبب كيسند الرأي ديالك. بدا بـ«First, …» ولا «First of '
            'all, …».',
      ),
      ParagraphStructureStep(
        labelAr: 'المثال ولا الدليل',
        hintAr: 'دليل ملموس: «For example, …» ولا «For instance, in my school '
            '…». بلا مثال، الحجة كتبقى كلام.',
      ),
      ParagraphStructureStep(
        labelAr: 'الحجة الثانية',
        hintAr: 'سبب آخر كيزيد يقوّي الرأي: «Moreover, …» ولا «In addition, …».',
      ),
      ParagraphStructureStep(
        labelAr: 'الخاتمة',
        hintAr: 'كتعاود الرأي بكلمات أخرى: «In conclusion, …» ولا «For all '
            'these reasons, …».',
      ),
    ],
    connectorGroups: [
      ParagraphConnectorGroup(
        labelAr: 'ترتيب الحجج',
        hintAr: 'باش تبدا وتسلسل الحجج',
        items: [
          'first',
          'first of all',
          'to begin with',
          'second',
          'secondly',
          'finally',
        ],
      ),
      ParagraphConnectorGroup(
        labelAr: 'زيادة على هادشي',
        hintAr: 'كتزيد حجة أخرى',
        items: [
          'moreover',
          'in addition',
          'furthermore',
          'besides',
          'what is more',
        ],
      ),
      ParagraphConnectorGroup(
        labelAr: 'أمثلة ودليل',
        hintAr: 'كتدعم الحجة بمثال من الواقع',
        items: [
          'for example',
          'for instance',
          'such as',
          'in my school',
          'in my experience',
        ],
      ),
      ParagraphConnectorGroup(
        labelAr: 'موازنة',
        hintAr: 'كتعترف بالرأي الآخر من بعد كترجع لرأيك',
        items: [
          'however',
          'on the other hand',
          'although',
          'but',
        ],
      ),
      ParagraphConnectorGroup(
        labelAr: 'نتيجة وخاتمة',
        hintAr: 'كتسالي الفقرة',
        items: [
          'so',
          'therefore',
          'as a result',
          'in conclusion',
          'for all these reasons',
          'for these reasons',
          'to sum up',
        ],
      ),
    ],
    modelTitleAr: 'نموذج: واش خاص التلاميذ يستعملو التيليفون فالقسم؟',
    modelParagraph: [
      ModelSentence(
        en: 'In my opinion, students should not use mobile phones during '
            'school hours.',
        ar: 'فرأيي، التلاميذ ما خاصهمش يستعملو التيليفون فالوقت ديال المدرسة.',
      ),
      ModelSentence(
        en: 'First, phones take the attention of students away from the '
            'lesson.',
        ar: 'أولا، التيليفون كياخد انتباه التلاميذ بعيد من الدرس.',
      ),
      ModelSentence(
        en: 'For example, in my school, many students play games in class '
            'instead of listening to the teacher.',
        ar: 'مثلا، فالمدرسة ديالي، بزاف من التلاميذ كيلعبو فالقسم عوض ما '
            'كيتسمو للمعلم.',
      ),
      ModelSentence(
        en: 'Moreover, phones can cause problems with other students, because '
            'some of them take photos without permission.',
        ar: 'زيادة على هادشي، التيليفون يقدر يسبب مشاكل مع تلاميذ آخرين، حيت '
            'بعضهم كياخدو تصاور بلا إذن.',
      ),
      ModelSentence(
        en: 'However, I agree that a phone is useful for an emergency call '
            'after school.',
        ar: 'ولكن، كنوافق أن التيليفون مفيد فحالة طارئة من بعد المدرسة.',
      ),
      ModelSentence(
        en: 'In conclusion, for all these reasons, students should keep their '
            'phones in their bags during the lesson.',
        ar: 'فالخاتمة، على هاد الأسباب كاملة، التلاميذ خاصهم يخليو التيليفونات '
            'فالشكارة ديالهم فالدرس.',
      ),
    ],
    mistakesAr: [
      'ما كتعطي رأيك فالأول: الفقرة كتولي سرد بلا أطروحة، والتصحيح كيوريها ليك '
          'حمراء.',
      'حجة وحدة بلا مثال: الحجاج كيحتاج دليل من الواقع (مدرستك، مدينتك، تجربتك).',
      '«finally» فالوسط بلا ترتيب: خليها للخاتمة ولا بدلها بـ«moreover».',
    ],
  );

  static const ParagraphType descriptive = ParagraphType(
    code: 'descriptive',
    labelAr: 'وصفية',
    labelEn: 'Descriptive',
    descAr: 'كتوصف مكان ولا شخص ولا حاجة، وكتخلي القاري يشوفها بعينيه: الشكل، '
        'الحجم، اللون، الصوت، والجو. التفاصيل هي اللي كتصنع هاد النوع.',
    whenAr: 'فالامتحان: «Describe your favourite place» ولا «Describe a person '
        'you admire». كتحتاج وصف حسي وترتيب مكاني (من برا لداخل).',
    structure: [
      ParagraphStructureStep(
        labelAr: 'الجملة الرئيسية',
        hintAr: 'عرف بالمكان ولا بالشخص وعطي الانطباع العام: «My school is big, '
            'quiet and full of light.»',
      ),
      ParagraphStructureStep(
        labelAr: 'الوصف الخارجي',
        hintAr: 'الشكل، الحجم، واللون: «It has two floors and a red door.»',
      ),
      ParagraphStructureStep(
        labelAr: 'التفاصيل الحسية',
        hintAr: 'شنو كتشوف، كتسمع، وكتشم: «You can hear the birds in the '
            'morning.»',
      ),
      ParagraphStructureStep(
        labelAr: 'ترتيب المكان',
        hintAr: 'دير التفاصيل بترتيب منطقي: من برا لداخل، ولا من الفوق للتحت '
            '(near, behind, in the middle).',
      ),
      ParagraphStructureStep(
        labelAr: 'الانطباع فالخاتمة',
        hintAr: 'كيفاش كتحس فهاد البلاصة: «Finally, I feel calm every time I '
            'enter.»',
      ),
    ],
    connectorGroups: [
      ParagraphConnectorGroup(
        labelAr: 'ترتيب المكان',
        hintAr: 'من برا لداخل، من الفوق للتحت',
        items: [
          'near',
          'next to',
          'behind',
          'in front of',
          'on the left',
          'on the right',
          'in the middle',
          'at the top',
        ],
      ),
      ParagraphConnectorGroup(
        labelAr: 'زيادة التفاصيل',
        hintAr: 'كتزيد وصف بلا ما تقطع',
        items: [
          'and',
          'also',
          'with',
          'full of',
          'there is',
          'there are',
        ],
      ),
      ParagraphConnectorGroup(
        labelAr: 'الانطباع',
        hintAr: 'كيفاش كتحس نتا',
        items: [
          'finally',
          'in short',
          'all in all',
          'i feel',
          'it makes me',
        ],
      ),
    ],
    modelTitleAr: 'نموذج: حديقة جدي',
    modelParagraph: [
      ModelSentence(
        en: 'My grandfather has a small garden behind his house, and it is the '
            'quietest place I know.',
        ar: 'جدي عندو حديقة صغيرة مورا الدار، وهي أهدن بلاصة كنعرف.',
      ),
      ModelSentence(
        en: 'The garden is not big, but it is full of green trees and old '
            'flowers.',
        ar: 'الحديقة ماشي كبيرة، ولكن عامرة بشجر أخضر وورد قديم.',
      ),
      ModelSentence(
        en: 'Near the door, there is a wooden table with two chairs, and in '
            'the middle there is a small fountain.',
        ar: 'قريب من الباب كاينة طاولة خشبية بجوج كراسي، وفالوسط كاينة فيسقية '
            'صغيرة.',
      ),
      ModelSentence(
        en: 'In the morning, you can hear the birds and smell the mint, and '
            'the light is soft and warm.',
        ar: 'فالصباح، كتسمع الطيور وكتشم النعنع، والضوء خفيف ودافي.',
      ),
      ModelSentence(
        en: 'Finally, I feel calm in this garden, because it is far from the '
            'noise of the street.',
        ar: 'فالأخير، كنحس بالهدوء فهاد الحديقة، حيت بعيدة من صداع الزنقة.',
      ),
    ],
    mistakesAr: [
      'وصف بلا ترتيب: التفاصيل كتجي مخربقة، والقاري ما كيتخيلش البلاصة.',
      'غير «it is nice, it is beautiful» بلا شكل ولا لون ولا صوت.',
      'ما كتقولش كيفاش كتحس نتا فالبلاصة — الانطباع هو اللي كيسالي الفقرة.',
    ],
  );

  static const ParagraphType narrative = ParagraphType(
    code: 'narrative',
    labelAr: 'سردية',
    labelEn: 'Narrative',
    descAr: 'كتحكي حاجة وقعات: فين وامتى بدات، شنو وقع، وكيفاش سالات. كلشي '
        'فالماضي، والأحداث بواحد من بعد الآخر.',
    whenAr: 'فالامتحان: «Write about a day you will never forget» ولا «Tell the '
        'story of…». كتحتاج زمان ومكان، تسلسل، وخاتمة فيها الشعور.',
    structure: [
      ParagraphStructureStep(
        labelAr: 'البداية: الزمان والمكان',
        hintAr: '«Last Friday, I was at home when…» — القاري خاصو يعرف امتى '
            'وفين بدات الحكاية.',
      ),
      ParagraphStructureStep(
        labelAr: 'الحدث الرئيسي',
        hintAr: 'شنو وقع بالضبط: «Suddenly, the phone rang.»',
      ),
      ParagraphStructureStep(
        labelAr: 'رد الفعل والتطور',
        hintAr: 'شنو درت نتا وشنو وقع من بعد: «After that, I ran to the door.»',
      ),
      ParagraphStructureStep(
        labelAr: 'النهاية والشعور',
        hintAr: 'كيفاش سالات وشنو تعلمت: «In the end, I felt happy because…»',
      ),
    ],
    connectorGroups: [
      ParagraphConnectorGroup(
        labelAr: 'الزمان',
        hintAr: 'باش يعرف القاري امتى',
        items: [
          'yesterday',
          'last week',
          'one day',
          'in the morning',
          'two days ago',
          'at night',
        ],
      ),
      ParagraphConnectorGroup(
        labelAr: 'تسلسل الأحداث',
        hintAr: 'واحد من بعد الآخر',
        items: [
          'first',
          'then',
          'after that',
          'suddenly',
          'while',
          'later',
          'as soon as',
          'in the end',
        ],
      ),
      ParagraphConnectorGroup(
        labelAr: 'النهاية والشعور',
        hintAr: 'كيفاش سالات وكيفاش حسيت',
        items: [
          'finally',
          'in the end',
          'i felt',
          'i learned',
          'from that day',
        ],
      ),
    ],
    modelTitleAr: 'نموذج: الليلة اللي مشيت فيها للمستشفى',
    modelParagraph: [
      ModelSentence(
        en: 'Last Friday, I was at home in the evening when my cousin called '
            'me.',
        ar: 'الجمعة اللي فاتت، كنت فالدار فالعشية ملي عيّط ليا ولد خالتي.',
      ),
      ModelSentence(
        en: 'He told me that my uncle was in hospital, so I took my jacket and '
            'I ran to the bus stop.',
        ar: 'گال ليا أن عمي كان فالمستشفى، إذن خديت الجاكيط ودرت لسبيطار.',
      ),
      ModelSentence(
        en: 'Suddenly, it started to rain, and I could not find a taxi in the '
            'street.',
        ar: 'فجأة، بدا الشتا، وما لقيتش طاكسي فالزنقة.',
      ),
      ModelSentence(
        en: 'After that, a neighbour saw me and drove me to the hospital in '
            'his old car.',
        ar: 'من بعد، جار شافني ووصلني للمستشفى فالطوموبيل القديمة ديالو.',
      ),
      ModelSentence(
        en: 'In the end, my uncle was fine, and I felt happy because I was '
            'with him that night.',
        ar: 'فالأخير، عمي كان مزيان، وحسيت بالفرحة حيت كنت معاه ديك الليلة.',
      ),
    ],
    mistakesAr: [
      'الخلط بين الماضي والحاضر: «Yesterday I go…» — فالسرد كلشي فالماضي.',
      'ما كاينش زمان ولا مكان فالبداية، فالحكاية كتبقى معلقة.',
      'أحداث بلا روابط (then / after that / suddenly): القاري كيتلخبط فالترتيب.',
    ],
  );

  static const ParagraphType expository = ParagraphType(
    code: 'expository',
    labelAr: 'تفسيرية',
    labelEn: 'Expository',
    descAr: 'كتشرح حاجة وكتفسرها: شنو هي، علاش كتوقع، وشنو النتيجة ديالها. بلا '
        'رأي شخصي: حقائق، أسباب، ونتائج.',
    whenAr: 'فالامتحان: «Write a paragraph about the causes of…» ولا «Explain '
        'the importance of…». كتحتاج تعريف + أسباب + نتائج + خلاصة.',
    structure: [
      ParagraphStructureStep(
        labelAr: 'التعريف بالموضوع',
        hintAr: 'شنو هو الموضوع بالضبط: «Water pollution is a serious problem '
            'in many cities.»',
      ),
      ParagraphStructureStep(
        labelAr: 'الأسباب',
        hintAr: 'علاش كتوقع: «This happens because…» ولا «One reason is…».',
      ),
      ParagraphStructureStep(
        labelAr: 'النتائج',
        hintAr: 'شنو كتخلي: «As a result, …» ولا «This leads to…».',
      ),
      ParagraphStructureStep(
        labelAr: 'الخلاصة',
        hintAr: 'جملة كتجمع الفكرة بلا رأي شخصي: «In short, …».',
      ),
    ],
    connectorGroups: [
      ParagraphConnectorGroup(
        labelAr: 'الأسباب',
        hintAr: 'علاش كتوقع',
        items: [
          'because',
          'since',
          'due to',
          'the reason is',
          'this happens because',
        ],
      ),
      ParagraphConnectorGroup(
        labelAr: 'النتائج',
        hintAr: 'شنو كتخلي',
        items: [
          'so',
          'therefore',
          'as a result',
          'this leads to',
          'consequently',
        ],
      ),
      ParagraphConnectorGroup(
        labelAr: 'توضيح',
        hintAr: 'كتزيد شرح',
        items: [
          'for example',
          'in other words',
          'that means',
          'in fact',
        ],
      ),
      ParagraphConnectorGroup(
        labelAr: 'الخلاصة',
        hintAr: 'كتجمع الفكرة',
        items: [
          'in short',
          'in conclusion',
          'to sum up',
          'overall',
        ],
      ),
    ],
    modelTitleAr: 'نموذج: تلوث الماء',
    modelParagraph: [
      ModelSentence(
        en: 'Water pollution is a serious problem in many cities, and it comes '
            'from two main causes.',
        ar: 'تلوث الماء مشكل خطير فبزاف من المدن، وكيجي من جوج أسباب رئيسية.',
      ),
      ModelSentence(
        en: 'First, factories put their dirty water into the rivers, because '
            'the law is weak in some places.',
        ar: 'أولا، المصانع كتصب الما الموسخ فالوديان، حيت القانون ضعيف فبعض '
            'البلاصات.',
      ),
      ModelSentence(
        en: 'Another cause is the plastic that people throw in the streets, '
            'and the rain takes it to the sea.',
        ar: 'سبب آخر هو البلاستيك اللي كيلوحو الناس فالزناق، والشتا كتديها '
            'للبحر.',
      ),
      ModelSentence(
        en: 'As a result, fish die, and the water that we drink becomes '
            'dangerous for our health.',
        ar: 'كنتيجة لهادشي، الحوت كيموت، والما اللي كنشربو كيولي خطير على '
            'الصحة ديالنا.',
      ),
      ModelSentence(
        en: 'In short, clean water needs stronger laws and more responsible '
            'habits from everybody.',
        ar: 'بالقصير، الما النقي محتاج قوانين قوية وعادات مسؤولة من عند الجميع.',
      ),
    ],
    mistakesAr: [
      'كتعطي رأيك فاش المطلوب شرح: «I think pollution is bad» ماشي تفسير.',
      'أسباب بلا نتائج (ولا العكس): الفقرة التفسيرية كتحتاج الجوج.',
      '«because» فكل جملة: بدلها بـ«since» ولا «due to» باش ما تتكررش.',
    ],
  );

  static const ParagraphType opinion = ParagraphType(
    code: 'opinion',
    labelAr: 'رأي وإقناع',
    labelEn: 'Opinion',
    descAr: 'كتعطي رأيك وكتقنع القاري بيه: رأي واضح، جوج أسباب، وخاتمة كتدعو '
        'لحاجة. النبرة شخصية («I think…») والإقناع هو الهدف.',
    whenAr: 'فالامتحان: «Do you agree or disagree?» ولا «What is your opinion '
        'about…؟». بحال الحجاجية ولكن كتركز على رأيك نتا وكيفاش تقنع.',
    structure: [
      ParagraphStructureStep(
        labelAr: 'الرأي',
        hintAr: '«I think that…» ولا «In my opinion, …» — واضح من أول جملة.',
      ),
      ParagraphStructureStep(
        labelAr: 'السبب الأول',
        hintAr: '«First, … because …» — سبب واحد واضح ومباشر.',
      ),
      ParagraphStructureStep(
        labelAr: 'السبب الثاني',
        hintAr: '«Second, … For example, …» — سبب آخر مع مثال.',
      ),
      ParagraphStructureStep(
        labelAr: 'الخاتمة والدعوة',
        hintAr: '«In conclusion, I think we should…» — عاود رأيك وطلب حاجة '
            'واضحة.',
      ),
    ],
    connectorGroups: [
      ParagraphConnectorGroup(
        labelAr: 'الرأي',
        hintAr: 'باش تبدا',
        items: [
          'i think',
          'i believe',
          'in my opinion',
          'personally',
          'from my point of view',
        ],
      ),
      ParagraphConnectorGroup(
        labelAr: 'الأسباب',
        hintAr: 'باش تسند الرأي',
        items: [
          'first',
          'second',
          'because',
          'since',
          'also',
          'moreover',
        ],
      ),
      ParagraphConnectorGroup(
        labelAr: 'الإقناع',
        hintAr: 'باش تقنع القاري',
        items: [
          'for example',
          'in fact',
          'of course',
          'it is clear that',
          'imagine',
        ],
      ),
      ParagraphConnectorGroup(
        labelAr: 'الخاتمة',
        hintAr: 'الدعوة للعمل',
        items: [
          'in conclusion',
          'to sum up',
          'therefore',
          'i think we should',
          'let us',
        ],
      ),
    ],
    modelTitleAr: 'نموذج: واش خاص الدراري يتعلمو لغة ثانية بكري؟',
    modelParagraph: [
      ModelSentence(
        en: 'I think that every student should learn a second language before '
            'the age of twelve.',
        ar: 'كنظن أن كل تلميذ خاصو يتعلم لغة ثانية قبل عمر اثناش.',
      ),
      ModelSentence(
        en: 'First, children learn new sounds very fast, because their brain '
            'is still open to new languages.',
        ar: 'أولا، الدراري كيتعلمو أصوات جديدة بسرعة، حيت الدماغ ديالهم مازال '
            'مفتوح للغات الجديدة.',
      ),
      ModelSentence(
        en: 'Second, a second language opens the door to other cultures and to '
            'better jobs.',
        ar: 'ثانيا، اللغة الثانية كتحل الباب لثقافات أخرى ولخدمات أحسن.',
      ),
      ModelSentence(
        en: 'For example, in my school, the students who speak French find '
            'work more easily.',
        ar: 'مثلا، فالمدرسة ديالي، التلاميذ اللي كيهضرو الفرنسية كيلقاو الخدمة '
            'بسهولة.',
      ),
      ModelSentence(
        en: 'In conclusion, I think we should start teaching languages in '
            'primary school, not in high school.',
        ar: 'فالخاتمة، كنظن خاصنا نبداو تدريس اللغات فالابتدائي، ماشي فالثانوي.',
      ),
    ],
    mistakesAr: [
      'رأي بلا أسباب: «I think it is good» بوحدها ما كتقنعش حتى حد.',
      'كتعطي رأي الجوج جهات: «maybe yes, maybe no» — الإقناع كيحتاج موقف واضح.',
      'خاتمة كتعاود نفس الجملة الأولى بحرفها: عاودها بكلمات أخرى ولا بدعوة.',
    ],
  );

  /// كل الأنواع، بالترتيب اللي كيبان فالشاشة (الحجاجية الأولى).
  static const List<ParagraphType> types = [
    argumentative,
    descriptive,
    narrative,
    expository,
    opinion,
  ];

  static ParagraphType get defaultType => argumentative;

  static ParagraphType? byCode(String code) {
    for (final type in types) {
      if (type.code == code) return type;
    }
    return null;
  }

  // ------------------------------------------------------------ التمارين

  /// تمارين الكتابة: كل تمرين تابع لنوع، والمتعلم كيكتب فقرة كاملة على
  /// الموضوع، والتصحيح كيتحقق من بنية النوع (ماشي غير عدد الكلمات).
  static const List<ParagraphTask> exercises = [
    // -------------------------- حجاجية --------------------------
    ParagraphTask(
      id: 'type_arg_phone',
      level: CefrLevel.b1,
      type: argumentative,
      titleShortAr: 'الهاتف فالقسم',
      topicAr: 'واش خاص التلاميذ يستعملو التيليفون فالقسم؟',
      topicEn: 'Should students use mobile phones in class?',
      guideAr: 'خد رأي واحد (مع ولا ضد) ودافع عليه: جوج حجج، مثال من المدرسة '
          'ديالك، وخاتمة كتعاود الرأي.',
      structure: [],
      keyWords: [
        'student',
        'phone',
        'lesson',
        'teacher',
        'attention',
        'exam',
      ],
      minWords: 60, maxWords: 130, minKeyWords: 0, minLinkWords: 2,
      modelParagraph: [],
    ),
    ParagraphTask(
      id: 'type_arg_homework',
      level: CefrLevel.b1,
      type: argumentative,
      titleShortAr: 'الواجب المنزلي',
      topicAr: 'واش الواجب المنزلي كل نهار مفيد ولا غير ضغط على التلاميذ؟',
      topicEn: 'Should teachers give homework every day?',
      guideAr: 'خد موقف ودافع عليه: علاش الواجب مفيد ولا علاش كيتعب بلا فايدة، '
          'مع مثال من نهارك.',
      structure: [],
      keyWords: [
        'homework',
        'teacher',
        'study',
        'tired',
        'time',
        'family',
      ],
      minWords: 60, maxWords: 130, minKeyWords: 0, minLinkWords: 2,
      modelParagraph: [],
    ),
    ParagraphTask(
      id: 'type_arg_sport',
      level: CefrLevel.b1,
      type: argumentative,
      titleShortAr: 'الرياضة إجبارية',
      topicAr: 'واش الرياضة خاصها تكون إجبارية فالمدرسة؟',
      topicEn: 'Should sport be compulsory at school?',
      guideAr: 'دافع على رأيك: جوج حجج (الصحة، التركيز، العلاقات) + مثال من '
          'مدرستك + خاتمة.',
      structure: [],
      keyWords: [
        'sport',
        'health',
        'student',
        'team',
        'energy',
        'school',
      ],
      minWords: 60, maxWords: 130, minKeyWords: 0, minLinkWords: 2,
      modelParagraph: [],
    ),
    ParagraphTask(
      id: 'type_arg_social',
      level: CefrLevel.b2,
      type: argumentative,
      titleShortAr: 'الشبكات الاجتماعية',
      topicAr: 'واش الشبكات الاجتماعية كتضر بالتلاميذ؟',
      topicEn: 'Do social networks harm teenagers?',
      guideAr: 'خد رأي واضح، عطي جوج حجج بجوج جهات (الضرر والمنفعة)، ودعمهم '
          'بأمثلة، ومن بعد قرر فالخاتمة.',
      structure: [],
      keyWords: [
        'social',
        'network',
        'student',
        'time',
        'friend',
        'health',
      ],
      minWords: 70, maxWords: 140, minKeyWords: 0, minLinkWords: 2,
      modelParagraph: [],
    ),
    ParagraphTask(
      id: 'type_arg_university',
      level: CefrLevel.b2,
      type: argumentative,
      titleShortAr: 'التعليم الجامعي مجاني',
      topicAr: 'واش التعليم الجامعي خاصو يكون مجاني للجميع؟',
      topicEn: 'Should university education be free?',
      guideAr: 'دافع على موقفك: جوج حجج (العدالة الاجتماعية، جودة التعليم) + '
          'مثال + خاتمة كتعاود الرأي.',
      structure: [],
      keyWords: [
        'university',
        'student',
        'money',
        'family',
        'education',
        'work',
      ],
      minWords: 70, maxWords: 140, minKeyWords: 0, minLinkWords: 2,
      modelParagraph: [],
    ),

    // -------------------------- وصفية --------------------------
    ParagraphTask(
      id: 'type_desc_school',
      level: CefrLevel.b1,
      type: descriptive,
      titleShortAr: 'مدرستي',
      topicAr: 'وصف المدرسة ديالك',
      topicEn: 'Describing my school',
      guideAr: 'جملة رئيسية + 3 تفاصيل (المبنى، القسم، الساحة) + خاتمة '
          'بالانطباع ديالك. الوصف كيعطي صورة بالمكان واللون والصوت — ماشي '
          'رأي ولا حجاج.',
      structure: [],
      keyWords: [
        'school',
        'classroom',
        'playground',
        'library',
        'teacher',
        'big',
      ],
      minWords: 60, maxWords: 130, minKeyWords: 0, minLinkWords: 2,
      modelParagraph: [],
    ),
    ParagraphTask(
      id: 'type_desc_place',
      level: CefrLevel.b1,
      type: descriptive,
      titleShortAr: 'بلاصتي المفضلة',
      topicAr: 'وصف بلاصة كتحس فيها بالراحة',
      topicEn: 'My favourite place',
      guideAr: 'عرف بالبلاصة، وصف الشكل واللون والصوت، ورتب التفاصيل من برا '
          'لداخل، وسالي بالانطباع ديالك.',
      structure: [],
      keyWords: [
        'place',
        'quiet',
        'big',
        'small',
        'beautiful',
        'street',
      ],
      minWords: 60, maxWords: 130, minKeyWords: 0, minLinkWords: 2,
      modelParagraph: [],
    ),
    ParagraphTask(
      id: 'type_desc_person',
      level: CefrLevel.b2,
      type: descriptive,
      titleShortAr: 'شخص كتحترمو',
      topicAr: 'وصف شخص كتحترمو بزاف',
      topicEn: 'A person I admire',
      guideAr: 'وصف الشكل والطباع: كيفاش كيبان، كيفاش كيهضر، وشنو كيدير باش '
          'تحترمو. سالي بالانطباع ديالك.',
      structure: [],
      keyWords: [
        'person',
        'kind',
        'help',
        'work',
        'always',
        'friend',
      ],
      minWords: 60, maxWords: 130, minKeyWords: 0, minLinkWords: 2,
      modelParagraph: [],
    ),

    // -------------------------- سردية --------------------------
    ParagraphTask(
      id: 'type_narr_day',
      level: CefrLevel.b1,
      type: narrative,
      titleShortAr: 'نهار ما ننساهش',
      topicAr: 'حكي على نهار ما غاديش تنساه',
      topicEn: 'A day I will never forget',
      guideAr: 'بدا بالزمان والمكان، حكي الحدث الرئيسي، ومن بعد شنو درت، وسالي '
          'بالشعور ديالك.',
      structure: [],
      keyWords: [
        'yesterday',
        'morning',
        'happy',
        'family',
        'went',
        'saw',
      ],
      minWords: 60, maxWords: 130, minKeyWords: 0, minLinkWords: 2,
      modelParagraph: [],
    ),
    ParagraphTask(
      id: 'type_narr_trip',
      level: CefrLevel.b1,
      type: narrative,
      titleShortAr: 'مشوار ما مشاش',
      topicAr: 'حكي على مشوار ولا رحلة سالات بشكل ما توقعتيهش',
      topicEn: 'A trip that did not go as planned',
      guideAr: 'الزمان والمكان فالبداية، من بعد المشكل اللي وقع، ومن بعد كيفاش '
          'حليتيه، وسالي كيفاش حسيت.',
      structure: [],
      keyWords: [
        'trip',
        'bus',
        'late',
        'tired',
        'finally',
        'arrived',
      ],
      minWords: 60, maxWords: 130, minKeyWords: 0, minLinkWords: 2,
      modelParagraph: [],
    ),

    // -------------------------- تفسيرية --------------------------
    ParagraphTask(
      id: 'type_exp_pollution',
      level: CefrLevel.b1,
      type: expository,
      titleShortAr: 'تلوث المدينة',
      topicAr: 'اشرح أسباب ونتائج تلوث الهواء فالمدن الكبيرة',
      topicEn: 'Air pollution in big cities',
      guideAr: 'عرف بالمشكل، عطي جوج أسباب، من بعد النتائج، وسالي بخلاصة بلا '
          'رأي شخصي.',
      structure: [],
      keyWords: [
        'city',
        'air',
        'health',
        'car',
        'problem',
        'people',
      ],
      minWords: 60, maxWords: 130, minKeyWords: 0, minLinkWords: 2,
      modelParagraph: [],
    ),
    ParagraphTask(
      id: 'type_exp_sleep',
      level: CefrLevel.b2,
      type: expository,
      titleShortAr: 'أهمية النوم',
      topicAr: 'اشرح علاش النوم مهم للتلاميذ',
      topicEn: 'Why sleep matters for students',
      guideAr: 'عرف بالنوم كحاجة أساسية، اشرح الأسباب (الذاكرة، المزاج، الصحة)، '
          'ومن بعد النتائج، وسالي بخلاصة.',
      structure: [],
      keyWords: [
        'sleep',
        'student',
        'memory',
        'health',
        'night',
        'study',
      ],
      minWords: 60, maxWords: 130, minKeyWords: 0, minLinkWords: 2,
      modelParagraph: [],
    ),

    // -------------------------- رأي وإقناع --------------------------
    ParagraphTask(
      id: 'type_op_abroad',
      level: CefrLevel.b1,
      type: opinion,
      titleShortAr: 'الدراسة فالخارج',
      topicAr: 'عطي رأيك: واش الدراسة فالخارج أحسن من الدراسة فالمغرب؟',
      topicEn: 'Studying abroad is better',
      guideAr: 'عطي رأيك من أول جملة، جوج أسباب مع مثال، وسالي بدعوة واضحة.',
      structure: [],
      keyWords: [
        'study',
        'abroad',
        'language',
        'family',
        'experience',
        'better',
      ],
      minWords: 60, maxWords: 130, minKeyWords: 0, minLinkWords: 2,
      modelParagraph: [],
    ),
    ParagraphTask(
      id: 'type_op_remote',
      level: CefrLevel.b2,
      type: opinion,
      titleShortAr: 'العمل من الدار',
      topicAr: 'واش العمل من الدار أحسن من العمل فالمكتب؟',
      topicEn: 'Working from home',
      guideAr: 'عطي رأيك، جوج أسباب (الوقت، العائلة، التركيز)، مثال، وخاتمة '
          'كتدعو لحاجة.',
      structure: [],
      keyWords: [
        'work',
        'home',
        'office',
        'time',
        'family',
        'focus',
      ],
      minWords: 60, maxWords: 130, minKeyWords: 0, minLinkWords: 2,
      modelParagraph: [],
    ),
    // -------------------------- حجاجية (زيادة) --------------------------
    ParagraphTask(
      id: 'type_arg_parttime',
      level: CefrLevel.b1,
      type: argumentative,
      titleShortAr: 'العمل الحر',
      topicAr: 'واش العمل الحر (part-time) مزيان للتلاميذ ولا كيضر بالدراسة؟',
      topicEn: 'Should students do part-time jobs?',
      guideAr: 'خد موقف واحد ودافع عليه: جوج حجج (الفلوس والخبرة مقابل الوقت '
          'والدراسة)، مثال من واقعك، وخاتمة كتعاود الرأي.',
      structure: [],
      keyWords: [
        'work',
        'money',
        'student',
        'time',
        'study',
        'experience',
      ],
      minWords: 60, maxWords: 130, minKeyWords: 0, minLinkWords: 2,
      modelParagraph: [],
    ),
    ParagraphTask(
      id: 'type_arg_exams',
      level: CefrLevel.b2,
      type: argumentative,
      titleShortAr: 'الامتحانات والمراقبة المستمرة',
      topicAr: 'واش خاصنا نعوضو الامتحانات بالمراقبة المستمرة؟',
      topicEn: 'Should exams be replaced by continuous assessment?',
      guideAr: 'دافع على موقفك: جوج حجج (الضغط، العدالة، التقييم الحقيقي)، '
          'مثال من المدرسة، وخاتمة.',
      structure: [],
      keyWords: [
        'exam',
        'teacher',
        'stress',
        'student',
        'work',
        'fair',
      ],
      minWords: 70, maxWords: 140, minKeyWords: 0, minLinkWords: 2,
      modelParagraph: [],
    ),

    // -------------------------- وصفية (زيادة) --------------------------
    ParagraphTask(
      id: 'type_desc_market',
      level: CefrLevel.b1,
      type: descriptive,
      titleShortAr: 'سوق المدينة',
      topicAr: 'وصف السوق ديال المدينة نهار السبت',
      topicEn: 'The market on Saturday',
      guideAr: 'عرف بالسوق والانطباع العام، وصف الروائح والأصوات والألوان، '
          'ورتب التفاصيل من برا لداخل، وسالي بالانطباع.',
      structure: [],
      keyWords: [
        'market',
        'colourful',
        'noisy',
        'smell',
        'fruit',
        'people',
      ],
      minWords: 60, maxWords: 130, minKeyWords: 0, minLinkWords: 2,
      modelParagraph: [],
    ),
    ParagraphTask(
      id: 'type_desc_cafe',
      level: CefrLevel.b2,
      type: descriptive,
      titleShortAr: 'قهوة الحي',
      topicAr: 'وصف قهوة الحي اللي كتجلس فيها',
      topicEn: 'The cafe in my neighbourhood',
      guideAr: 'وصف المكان: الشكل، الطاولات، الضو، الصوت، والجو العام، ومن بعد '
          'الانطباع ديالك.',
      structure: [],
      keyWords: [
        'cafe',
        'quiet',
        'table',
        'warm',
        'music',
        'comfortable',
      ],
      minWords: 60, maxWords: 130, minKeyWords: 0, minLinkWords: 2,
      modelParagraph: [],
    ),

    // -------------------------- سردية (زيادة) --------------------------
    ParagraphTask(
      id: 'type_narr_exam',
      level: CefrLevel.b1,
      type: narrative,
      titleShortAr: 'نهار الامتحان',
      topicAr: 'حكي على نهار الامتحان اللي ما غاديش تنساه',
      topicEn: 'The day of the exam',
      guideAr: 'الزمان والمكان، من بعد الحدث (المشكل فالممر ولا فالورقة)، من بعد '
          'شنو درت، وسالي بالشعور.',
      structure: [],
      keyWords: [
        'exam',
        'morning',
        'nervous',
        'teacher',
        'paper',
        'finally',
      ],
      minWords: 60, maxWords: 130, minKeyWords: 0, minLinkWords: 2,
      modelParagraph: [],
    ),
    ParagraphTask(
      id: 'type_narr_help',
      level: CefrLevel.b2,
      type: narrative,
      titleShortAr: 'نهار عاونت شي حد',
      topicAr: 'حكي على نهار عاونت فيه شي حد محتاج',
      topicEn: 'The day I helped someone',
      guideAr: 'بدا بالزمان والمكان، الحدث اللي شفتي، شنو درت نتا، وكيفاش حسيت '
          'من بعد.',
      structure: [],
      keyWords: [
        'helped',
        'street',
        'old',
        'happy',
        'asked',
        'together',
      ],
      minWords: 60, maxWords: 130, minKeyWords: 0, minLinkWords: 2,
      modelParagraph: [],
    ),

    // -------------------------- تفسيرية (زيادة) --------------------------
    ParagraphTask(
      id: 'type_exp_water',
      level: CefrLevel.b1,
      type: expository,
      titleShortAr: 'أهمية الماء',
      topicAr: 'اشرح علاش الماء مهم فحياتنا',
      topicEn: 'Why water matters',
      guideAr: 'عرف بالماء كحاجة أساسية، عطي جوج أسباب، من بعد النتائج، وسالي '
          'بخلاصة بلا رأي شخصي.',
      structure: [],
      keyWords: [
        'water',
        'health',
        'body',
        'clean',
        'people',
        'problem',
      ],
      minWords: 60, maxWords: 130, minKeyWords: 0, minLinkWords: 2,
      modelParagraph: [],
    ),
    ParagraphTask(
      id: 'type_exp_migration',
      level: CefrLevel.b2,
      type: expository,
      titleShortAr: 'الهجرة للمدن',
      topicAr: 'اشرح علاش الشباب كيهاجرو من القرى للمدن الكبيرة',
      topicEn: 'Why young people move to big cities',
      guideAr: 'عرف بالظاهرة، اشرح الأسباب (الخدمة، الدراسة، الخدمات)، من بعد '
          'النتائج، وسالي بخلاصة.',
      structure: [],
      keyWords: [
        'city',
        'work',
        'young',
        'village',
        'study',
        'life',
      ],
      minWords: 60, maxWords: 130, minKeyWords: 0, minLinkWords: 2,
      modelParagraph: [],
    ),

    // -------------------------- رأي (زيادة) --------------------------
    ParagraphTask(
      id: 'type_op_uniform',
      level: CefrLevel.b1,
      type: opinion,
      titleShortAr: 'الزي الموحد',
      topicAr: 'عطي رأيك: واش الزي الموحد خاصو يكون إجباري فالمدارس؟',
      topicEn: 'School uniforms should be compulsory',
      guideAr: 'رأيك من أول جملة، جوج أسباب مع مثال، وخاتمة كتدعو لحاجة.',
      structure: [],
      keyWords: [
        'uniform',
        'school',
        'student',
        'equal',
        'money',
        'clothes',
      ],
      minWords: 60, maxWords: 130, minKeyWords: 0, minLinkWords: 2,
      modelParagraph: [],
    ),
    ParagraphTask(
      id: 'type_op_ai',
      level: CefrLevel.b2,
      type: opinion,
      titleShortAr: 'الذكاء الاصطناعي فالدراسة',
      topicAr: 'عطي رأيك: واش الذكاء الاصطناعي خاصو يتستعمل فالدراسة؟',
      topicEn: 'Using AI for studying',
      guideAr: 'رأيك، جوج أسباب (المساعدة مقابل الاتكال)، مثال، وخاتمة بدعوة '
          'واضحة.',
      structure: [],
      keyWords: [
        'study',
        'computer',
        'help',
        'student',
        'teacher',
        'easy',
      ],
      minWords: 60, maxWords: 130, minKeyWords: 0, minLinkWords: 2,
      modelParagraph: [],
    ),
  ];

  static List<ParagraphTask> exercisesFor(ParagraphType type) {
    final result = <ParagraphTask>[];
    for (final exercise in exercises) {
      if (exercise.type?.code == type.code) result.add(exercise);
    }
    return result;
  }

  static ParagraphTask? exerciseById(String id) {
    for (final exercise in exercises) {
      if (exercise.id == id) return exercise;
    }
    return null;
  }

  /// أول تمرين ديال النوع: اللي فمستوى المتعلم إلا كان، ولا الأول.
  static ParagraphTask? firstExerciseFor(ParagraphType type, CefrLevel level) {
    final list = exercisesFor(type);
    if (list.isEmpty) return null;
    for (final exercise in list) {
      if (exercise.level == level) return exercise;
    }
    return list.first;
  }
}
