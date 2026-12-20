import '../../../../core/services/production_exercise_service.dart';

/// بنك تمارين الإنتاج: 56 تمريناً متدرجاً من A1 حتى B2.
///
/// كل تمرين فيه جوج كلمات من مفردات درس موجود فالتطبيق (`lessonId`)،
/// وموقف مكتوب بالدارجة باش المتعلم يعرف شنو خاصو يعبر عليه، وجواب
/// نموذجي واحد كيبان غير من بعد التصحيح. كلشي محلي: بلا إنترنت وبلا
/// أي خدمة خارجية، وبنفس فحوصات `ProductionExerciseService.evaluate`.
///
/// الترتيب من السهل للصعب (A1 → A2 → B1 → B2)، وكل مستوى كيتزاد
/// فالصعوبة: من جملة وحدة قصيرة حتى مواقف فيها جملتين.
class ProductionExerciseBank {
  const ProductionExerciseBank._();

  /// المستويات بالترتيب من السهل للصعب.
  static const List<String> levels = ['A1', 'A2', 'B1', 'B2'];

  static const List<String> _sentenceChecklist = [
    'الجملة فيها الكلمتين المطلوبتين',
    'الفاعل والفعل متطابقين',
    'بداية بحرف كبير ونهاية بعلامة ترقيم',
  ];

  static const List<String> _questionChecklist = [
    'السؤال فيه الكلمتين المطلوبتين',
    'ترتيب السؤال صحيح (Is/Do/Where ...)',
    'بداية بحرف كبير ونهاية بعلامة استفهام',
  ];

  static const List<String> _twoSentenceChecklist = [
    'جوج جمل كاملين على الأقل',
    'الجملتين فيهم الكلمتين المطلوبتين',
    'بداية بحرف كبير ونهاية بعلامة ترقيم',
  ];

  /// كل التمارين، مرتبة من A1 حتى B2.
  static const List<ProductionPrompt> exercises = [
    ProductionPrompt(
      id: 'bank_a1_01',
      type: 'compose',
      level: 'A1',
      lessonId: 'lsn_tr_01',
      instructionAr:
          'كوّن جملة واحدة بالإنجليزية فيها الكلمتين: passport و boarding pass.',
      situationAr:
          'نتا واقف عند مكتب التسجيل فالمطار، وعطيت الموظف جوازك وبطاقة الصعود.',
      requiredWords: ['passport', 'boarding pass'],
      sampleAnswers: ['Here is my passport and my boarding pass.'],
      checklistAr: _sentenceChecklist,
    ),
    ProductionPrompt(
      id: 'bank_a1_02',
      type: 'compose2',
      level: 'A1',
      lessonId: 'lsn_tr_01',
      instructionAr:
          'كتب جملة قصيرة بالإنجليزية فيها الكلمتين: luggage و departure gate.',
      situationAr: 'شرح لصاحبك شنو درتي من بعد ما سلمت الحقائب.',
      requiredWords: ['luggage', 'departure gate'],
      sampleAnswers: ['I left my luggage and walked to the departure gate.'],
      checklistAr: _sentenceChecklist,
    ),
    ProductionPrompt(
      id: 'bank_a1_03',
      type: 'compose',
      level: 'A1',
      lessonId: 'lsn_tc_01',
      instructionAr:
          'كوّن جملة واحدة بالإنجليزية فيها الكلمتين: browser و password.',
      situationAr: 'قول شنو كدير باش تدخل لحسابك فالإنترنت.',
      requiredWords: ['browser', 'password'],
      sampleAnswers: ['I open my browser and type my password.'],
      checklistAr: _sentenceChecklist,
    ),
    ProductionPrompt(
      id: 'bank_a1_04',
      type: 'compose2',
      level: 'A1',
      lessonId: 'lsn_tc_01',
      instructionAr:
          'كتب جملة قصيرة بالإنجليزية فيها الكلمتين: download و folder.',
      situationAr: 'قول لصاحبك فين كتحط الملفات اللي كتحمل من الإنترنت.',
      requiredWords: ['download', 'folder'],
      sampleAnswers: ['I download the file and put it in my folder.'],
      checklistAr: _sentenceChecklist,
    ),
    ProductionPrompt(
      id: 'bank_a1_05',
      type: 'compose',
      level: 'A1',
      lessonId: 'lsn_bs_01',
      instructionAr:
          'كوّن جملة واحدة بالإنجليزية فيها الكلمتين: hello و nice to meet you.',
      situationAr: 'تعرفت على واحد الشخص جديد فالحفلة، سلم عليه.',
      requiredWords: ['hello', 'nice to meet you'],
      sampleAnswers: ['Hello, it is nice to meet you.'],
      checklistAr: _sentenceChecklist,
    ),
    ProductionPrompt(
      id: 'bank_a1_06',
      type: 'compose2',
      level: 'A1',
      lessonId: 'lsn_bs_07',
      instructionAr:
          'كتب جملة قصيرة بالإنجليزية فيها الكلمتين: mother و brother.',
      situationAr: 'عرف العائلة ديالك لواحد صاحب جديد.',
      requiredWords: ['mother', 'brother'],
      sampleAnswers: ['My mother and my brother live in Marrakesh.'],
      checklistAr: _sentenceChecklist,
    ),
    ProductionPrompt(
      id: 'bank_a1_07',
      type: 'compose',
      level: 'A1',
      lessonId: 'lsn_bs_12',
      instructionAr: 'كوّن جملة واحدة بالإنجليزية فيها الكلمتين: bread و tea.',
      situationAr: 'قول شنو كتفطر عادة فالصباح.',
      requiredWords: ['bread', 'tea'],
      sampleAnswers: ['I want bread and tea for breakfast.'],
      checklistAr: _sentenceChecklist,
    ),
    ProductionPrompt(
      id: 'bank_a1_08',
      type: 'compose2',
      level: 'A1',
      lessonId: 'lsn_bs_13',
      instructionAr:
          'كتب جملة قصيرة بالإنجليزية فيها الكلمتين: kitchen و window.',
      situationAr: 'وصف الكوزينة ديال الدار لصاحبك.',
      requiredWords: ['kitchen', 'window'],
      sampleAnswers: ['The kitchen has a small window.'],
      checklistAr: _sentenceChecklist,
    ),
    ProductionPrompt(
      id: 'bank_a1_09',
      type: 'compose',
      level: 'A1',
      lessonId: 'lsn_bs_16',
      instructionAr: 'كوّن جملة واحدة بالإنجليزية فيها الكلمتين: sunny و rain.',
      situationAr: 'قول لحالة الجو دابا وشنو كتوقع من بعد.',
      requiredWords: ['sunny', 'rain'],
      sampleAnswers: ['It is sunny now, but I think rain is coming.'],
      checklistAr: _sentenceChecklist,
    ),
    ProductionPrompt(
      id: 'bank_a1_10',
      type: 'compose2',
      level: 'A1',
      lessonId: 'lsn_bs_17',
      instructionAr:
          'كتب جملة قصيرة بالإنجليزية فيها الكلمتين: street و hospital.',
      situationAr: 'عاون واحد شخص يعرف فين كاين المستشفى فالحي.',
      requiredWords: ['street', 'hospital'],
      sampleAnswers: ['The hospital is on this street, near the bank.'],
      checklistAr: _sentenceChecklist,
    ),
    ProductionPrompt(
      id: 'bank_a1_11',
      type: 'compose',
      level: 'A1',
      lessonId: 'lsn_dl_01',
      instructionAr:
          'كوّن جملة واحدة بالإنجليزية فيها الكلمتين: wake up و alarm clock.',
      situationAr: 'قول كيفاش كتبدا نهارك فالصباح.',
      requiredWords: ['wake up', 'alarm clock'],
      sampleAnswers: ['I wake up before my alarm clock rings.'],
      checklistAr: _sentenceChecklist,
    ),
    ProductionPrompt(
      id: 'bank_a1_12',
      type: 'compose2',
      level: 'A1',
      lessonId: 'lsn_dl_01',
      instructionAr:
          'كتب جملة قصيرة بالإنجليزية فيها الكلمتين: breakfast و shower.',
      situationAr: 'شرح الترتيب ديال الروتين ديالك فالصباح.',
      requiredWords: ['breakfast', 'shower'],
      sampleAnswers: ['I take a shower and then I eat my breakfast.'],
      checklistAr: _sentenceChecklist,
    ),
    ProductionPrompt(
      id: 'bank_a1_13',
      type: 'question',
      level: 'A1',
      lessonId: 'lsn_sh_01',
      instructionAr: 'سول سؤال بالإنجليزية فيه الكلمتين: price و discount.',
      situationAr: 'سول البياع على الثمن ديال الجاكيط وواش كاين تخفيض.',
      requiredWords: ['price', 'discount'],
      sampleAnswers: [
        'What is the price of this jacket, and is there a discount?'
      ],
      checklistAr: _questionChecklist,
    ),
    ProductionPrompt(
      id: 'bank_a1_14',
      type: 'compose',
      level: 'A1',
      lessonId: 'lsn_res_01',
      instructionAr:
          'كوّن جملة واحدة بالإنجليزية فيها الكلمتين: menu و waiter.',
      situationAr: 'نتا فالمطعم وطلبت الماكلة، حكي شنو وقع.',
      requiredWords: ['menu', 'waiter'],
      sampleAnswers: ['The waiter gave me the menu and I ordered tea.'],
      checklistAr: _sentenceChecklist,
    ),
    ProductionPrompt(
      id: 'bank_a1_15',
      type: 'compose2',
      level: 'A1',
      lessonId: 'lsn_ht_01',
      instructionAr:
          'كتب جملة قصيرة بالإنجليزية فيها الكلمتين: keycard و reception.',
      situationAr: 'وصلت للفندق ووقفت عند مكتب الاستقبال، حكي شنو درتي.',
      requiredWords: ['keycard', 'reception'],
      sampleAnswers: ['I got my keycard at the reception desk.'],
      checklistAr: _sentenceChecklist,
    ),
    ProductionPrompt(
      id: 'bank_a1_16',
      type: 'compose',
      level: 'A1',
      lessonId: 'lsn_hl_01',
      instructionAr:
          'كوّن جملة واحدة بالإنجليزية فيها الكلمتين: headache و pharmacy.',
      situationAr: 'شرح لصاحبك علاش راك غادي دابا للصيدلية.',
      requiredWords: ['headache', 'pharmacy'],
      sampleAnswers: ['I have a headache, so I am going to the pharmacy.'],
      checklistAr: _sentenceChecklist,
    ),
    ProductionPrompt(
      id: 'bank_a2_17',
      type: 'question',
      level: 'A2',
      lessonId: 'lsn_tr_02',
      instructionAr:
          'سول سؤال بالإنجليزية فيه الكلمتين: subway و ticket machine.',
      situationAr: 'نتا فالستاسيون ومحتاج تذكرة الميترو، سول فين كتشريها.',
      requiredWords: ['subway', 'ticket machine'],
      sampleAnswers: ['Where is the ticket machine for the subway?'],
      checklistAr: _questionChecklist,
    ),
    ProductionPrompt(
      id: 'bank_a2_18',
      type: 'compose',
      level: 'A2',
      lessonId: 'lsn_tr_02',
      instructionAr:
          'كوّن جملة واحدة بالإنجليزية فيها الكلمتين: platform و fare.',
      situationAr: 'قول لصاحبك بلي الثمن رخيص والمنصة قريبة.',
      requiredWords: ['platform', 'fare'],
      sampleAnswers: ['The fare is cheap, and the platform is on the left.'],
      checklistAr: _sentenceChecklist,
    ),
    ProductionPrompt(
      id: 'bank_a2_19',
      type: 'compose2',
      level: 'A2',
      lessonId: 'lsn_fb_02',
      instructionAr:
          'كتب جملة قصيرة بالإنجليزية فيها الكلمتين: penalty kick و foul.',
      situationAr: 'حكي على الخطأ اللي دار اللاعب وشنو عطاه الحكم.',
      requiredWords: ['penalty kick', 'foul'],
      sampleAnswers: [
        'The player made a foul, so the referee gave a penalty kick.'
      ],
      checklistAr: _sentenceChecklist,
    ),
    ProductionPrompt(
      id: 'bank_a2_20',
      type: 'compose',
      level: 'A2',
      lessonId: 'lsn_tc_02',
      instructionAr: 'كوّن جملة واحدة بالإنجليزية فيها الكلمتين: bug و commit.',
      situationAr: 'حكي لصاحبك شنو درتي من بعد ما صلحتي مشكل فالبرنامج.',
      requiredWords: ['bug', 'commit'],
      sampleAnswers: ['I found a bug, fixed it, and made a commit.'],
      checklistAr: _sentenceChecklist,
    ),
    ProductionPrompt(
      id: 'bank_a2_21',
      type: 'compose2',
      level: 'A2',
      lessonId: 'lsn_wk_02',
      instructionAr:
          'كتب جملة قصيرة بالإنجليزية فيها الكلمتين: interview و resume.',
      situationAr: 'شرح الخطوات اللي درتي باش تترشح لوظيفة.',
      requiredWords: ['interview', 'resume'],
      sampleAnswers: ['I sent my resume before the interview on Monday.'],
      checklistAr: _sentenceChecklist,
    ),
    ProductionPrompt(
      id: 'bank_a2_22',
      type: 'question',
      level: 'A2',
      lessonId: 'lsn_st_02',
      instructionAr: 'سول سؤال بالإنجليزية فيه الكلمتين: essay و citation.',
      situationAr: 'سول الأستاذ على المقال ديالك والمرجع اللي زدتي.',
      requiredWords: ['essay', 'citation'],
      sampleAnswers: ['Can you check one more citation in my essay?'],
      checklistAr: _questionChecklist,
    ),
    ProductionPrompt(
      id: 'bank_a2_23',
      type: 'compose',
      level: 'A2',
      lessonId: 'lsn_res_02',
      instructionAr:
          'كوّن جملة واحدة بالإنجليزية فيها الكلمتين: vegetarian و allergy.',
      situationAr: 'شرح للويتر النظام الغذائي ديال صاحبك.',
      requiredWords: ['vegetarian', 'allergy'],
      sampleAnswers: ['She is vegetarian and she has a nuts allergy.'],
      checklistAr: _sentenceChecklist,
    ),
    ProductionPrompt(
      id: 'bank_a2_24',
      type: 'question',
      level: 'A2',
      lessonId: 'lsn_ht_02',
      instructionAr: 'سول سؤال بالإنجليزية فيه الكلمتين: towel و room service.',
      situationAr: 'سول الفندق على منشفة زايدة من خدمة الغرف.',
      requiredWords: ['towel', 'room service'],
      sampleAnswers: ['Can I get a fresh towel from room service?'],
      checklistAr: _questionChecklist,
    ),
    ProductionPrompt(
      id: 'bank_a2_25',
      type: 'compose2',
      level: 'A2',
      lessonId: 'lsn_sh_02',
      instructionAr:
          'كتب جملة قصيرة بالإنجليزية فيها الكلمتين: shopping cart و expiration date.',
      situationAr: 'حكي على التسوق ديالك فالسوبيرماركت.',
      requiredWords: ['shopping cart', 'expiration date'],
      sampleAnswers: [
        'I put the milk in my shopping cart and checked the expiration date.'
      ],
      checklistAr: _sentenceChecklist,
    ),
    ProductionPrompt(
      id: 'bank_a2_26',
      type: 'compose',
      level: 'A2',
      lessonId: 'lsn_hl_02',
      instructionAr:
          'كوّن جملة واحدة بالإنجليزية فيها الكلمتين: workout و warm-up.',
      situationAr: 'شرح كيفاش كتبدا الحصة ديال التمرين فالجام.',
      requiredWords: ['workout', 'warm-up'],
      sampleAnswers: ['My workout starts with a short warm-up.'],
      checklistAr: _sentenceChecklist,
    ),
    ProductionPrompt(
      id: 'bank_a2_27',
      type: 'compose2',
      level: 'A2',
      lessonId: 'lsn_dl_02',
      instructionAr:
          'كتب جملة قصيرة بالإنجليزية فيها الكلمتين: umbrella و rainy.',
      situationAr: 'نصح صاحبك قبل ما يخرج من الدار.',
      requiredWords: ['umbrella', 'rainy'],
      sampleAnswers: ['Take an umbrella because it is rainy today.'],
      checklistAr: _sentenceChecklist,
    ),
    ProductionPrompt(
      id: 'bank_a2_28',
      type: 'compose',
      level: 'A2',
      lessonId: 'lsn_bs_20',
      instructionAr:
          'كوّن جملة واحدة بالإنجليزية فيها الكلمتين: went و yesterday.',
      situationAr: 'حكي شنو درتي البارح.',
      requiredWords: ['went', 'yesterday'],
      sampleAnswers: ['We went to the market yesterday and bought bread.'],
      checklistAr: _sentenceChecklist,
    ),
    ProductionPrompt(
      id: 'bank_a2_29',
      type: 'compose2',
      level: 'A2',
      lessonId: 'lsn_bs_21',
      instructionAr:
          'كتب جملة قصيرة بالإنجليزية فيها الكلمتين: going to و next week.',
      situationAr: 'قول على الخطة ديالك الأسبوع الجاي.',
      requiredWords: ['going to', 'next week'],
      sampleAnswers: ['I am going to start my new course next week.'],
      checklistAr: _sentenceChecklist,
    ),
    ProductionPrompt(
      id: 'bank_a2_30',
      type: 'compose',
      level: 'A2',
      lessonId: 'lsn_bs_23',
      instructionAr:
          'كوّن جملة واحدة بالإنجليزية فيها الكلمتين: emergency و ambulance.',
      situationAr: 'قول شنو خاص يدير واحد الشخص إلا وقع ليه شي حادث.',
      requiredWords: ['emergency', 'ambulance'],
      sampleAnswers: ['In an emergency, call an ambulance at once.'],
      checklistAr: _sentenceChecklist,
    ),
    ProductionPrompt(
      id: 'bank_b1_31',
      type: 'compose',
      level: 'B1',
      lessonId: 'lsn_tr_03',
      instructionAr:
          'كوّن جملة واحدة بالإنجليزية فيها الكلمتين: landmark و guided tour.',
      situationAr: 'حكي على الزيارة السياحية اللي درتي فالمدينة.',
      requiredWords: ['landmark', 'guided tour'],
      sampleAnswers: [
        'The guided tour showed us the oldest landmark in the city.'
      ],
      checklistAr: _sentenceChecklist,
    ),
    ProductionPrompt(
      id: 'bank_b1_32',
      type: 'compose2',
      level: 'B1',
      lessonId: 'lsn_fb_03',
      instructionAr:
          'كتب جملة قصيرة بالإنجليزية فيها الكلمتين: formation و possession.',
      situationAr: 'حلل اللعب ديال الفريق من بعد الماتش.',
      requiredWords: ['formation', 'possession'],
      sampleAnswers: [
        'Our team changed its formation to keep more possession.'
      ],
      checklistAr: _sentenceChecklist,
    ),
    ProductionPrompt(
      id: 'bank_b1_33',
      type: 'compose',
      level: 'B1',
      lessonId: 'lsn_tc_03',
      instructionAr:
          'كوّن جملة واحدة بالإنجليزية فيها الكلمتين: latency و scalability.',
      situationAr: 'شرح للمدير المشكل التقني اللي لقيتم فالخادم.',
      requiredWords: ['latency', 'scalability'],
      sampleAnswers: [
        'We measured the latency and wrote a plan for scalability.'
      ],
      checklistAr: _sentenceChecklist,
    ),
    ProductionPrompt(
      id: 'bank_b1_34',
      type: 'compose2',
      level: 'B1',
      lessonId: 'lsn_wk_03',
      instructionAr:
          'كتب جملة قصيرة بالإنجليزية فيها الكلمتين: negotiation و compromise.',
      situationAr: 'حكي كيفاش سالا الاجتماع مع الشركة الأخرى.',
      requiredWords: ['negotiation', 'compromise'],
      sampleAnswers: [
        'After a long negotiation, both sides accepted a compromise.'
      ],
      checklistAr: _sentenceChecklist,
    ),
    ProductionPrompt(
      id: 'bank_b1_35',
      type: 'compose',
      level: 'B1',
      lessonId: 'lsn_st_03',
      instructionAr:
          'كوّن جملة واحدة بالإنجليزية فيها الكلمتين: fluency و mock test.',
      situationAr: 'شرح كيفاش تحسنت الإنكليزية ديالك قبل الامتحان.',
      requiredWords: ['fluency', 'mock test'],
      sampleAnswers: ['My fluency improved after every mock test.'],
      checklistAr: _sentenceChecklist,
    ),
    ProductionPrompt(
      id: 'bank_b1_36',
      type: 'compose2',
      level: 'B1',
      lessonId: 'lsn_res_03',
      instructionAr: 'كتب جملة قصيرة بالإنجليزية فيها الكلمتين: tip و receipt.',
      situationAr: 'ساليتي الماكلة فالمطعم، شرح شنو درتي قبل ما تخرج.',
      requiredWords: ['tip', 'receipt'],
      sampleAnswers: ['I left a tip and asked for the receipt.'],
      checklistAr: _sentenceChecklist,
    ),
    ProductionPrompt(
      id: 'bank_b1_37',
      type: 'question',
      level: 'B1',
      lessonId: 'lsn_ht_03',
      instructionAr:
          'سول سؤال بالإنجليزية فيه الكلمتين: late check-out و luggage storage.',
      situationAr: 'سول الفندق باش تخلي الحقائب ديالك من بعد وقت الخروج.',
      requiredWords: ['late check-out', 'luggage storage'],
      sampleAnswers: [
        'Can I get a late check-out and use the luggage storage?'
      ],
      checklistAr: _questionChecklist,
    ),
    ProductionPrompt(
      id: 'bank_b1_38',
      type: 'compose',
      level: 'B1',
      lessonId: 'lsn_sh_03',
      instructionAr:
          'كوّن جملة واحدة بالإنجليزية فيها الكلمتين: warranty و defective.',
      situationAr: 'رجعت منتج خايب للمحل، شرح علاش قبلوه.',
      requiredWords: ['warranty', 'defective'],
      sampleAnswers: [
        'The shop replaced the defective lamp because it was still under warranty.'
      ],
      checklistAr: _sentenceChecklist,
    ),
    ProductionPrompt(
      id: 'bank_b1_39',
      type: 'compose2',
      level: 'B1',
      lessonId: 'lsn_hl_03',
      instructionAr:
          'كتب جملة قصيرة بالإنجليزية فيها الكلمتين: balanced diet و sleep hygiene.',
      situationAr: 'شرح شنو كيعاونك تحافظ على الطاقة ديالك فاليوم.',
      requiredWords: ['balanced diet', 'sleep hygiene'],
      sampleAnswers: ['A balanced diet and good sleep hygiene help my energy.'],
      checklistAr: _sentenceChecklist,
    ),
    ProductionPrompt(
      id: 'bank_b1_40',
      type: 'compose',
      level: 'B1',
      lessonId: 'lsn_dl_03',
      instructionAr:
          'كوّن جملة واحدة بالإنجليزية فيها الكلمتين: priority و procrastination.',
      situationAr: 'حكي على تنظيم الوقت ديالك هاد السيمانة.',
      requiredWords: ['priority', 'procrastination'],
      sampleAnswers: [
        'My biggest priority today is my project, and procrastination is my enemy.'
      ],
      checklistAr: _sentenceChecklist,
    ),
    ProductionPrompt(
      id: 'bank_b1_41',
      type: 'compose2',
      level: 'B1',
      lessonId: 'lsn_bs_24',
      instructionAr:
          'كتب جملة قصيرة بالإنجليزية فيها الكلمتين: opinion و agree.',
      situationAr: 'عبر على رأيك فموضوع ووافق صاحبك عليه.',
      requiredWords: ['opinion', 'agree'],
      sampleAnswers: ['In my opinion, you are right, so I agree with you.'],
      checklistAr: _sentenceChecklist,
    ),
    ProductionPrompt(
      id: 'bank_b1_42',
      type: 'compose',
      level: 'B1',
      lessonId: 'lsn_wk_01',
      instructionAr:
          'كوّن جملة واحدة بالإنجليزية فيها الكلمتين: deadline و colleague.',
      situationAr: 'حكي على التعاون فالعمل قبل ما يسالي الوقت.',
      requiredWords: ['deadline', 'colleague'],
      sampleAnswers: [
        'My colleague helped me finish the report before the deadline.'
      ],
      checklistAr: _sentenceChecklist,
    ),
    ProductionPrompt(
      id: 'bank_b1_43',
      type: 'compose2',
      level: 'B1',
      lessonId: 'lsn_st_01',
      instructionAr:
          'كتب جملة قصيرة بالإنجليزية فيها الكلمتين: lecture و assignment.',
      situationAr: 'شرح كيفاش كان نهارك فالجامعة.',
      requiredWords: ['lecture', 'assignment'],
      sampleAnswers: ['The lecture was long, so I did my assignment at night.'],
      checklistAr: _sentenceChecklist,
    ),
    ProductionPrompt(
      id: 'bank_b1_44',
      type: 'compose',
      level: 'B1',
      lessonId: 'lsn_tr_02',
      instructionAr:
          'كوّن جملة واحدة بالإنجليزية فيها الكلمتين: rush hour و commute.',
      situationAr: 'شرح علاش كتخرج بكري من الدار للخدمة.',
      requiredWords: ['rush hour', 'commute'],
      sampleAnswers: ['My commute takes an hour during rush hour.'],
      checklistAr: _sentenceChecklist,
    ),
    ProductionPrompt(
      id: 'bank_b2_45',
      type: 'compose',
      level: 'B2',
      lessonId: 'lsn_tr_b2',
      instructionAr:
          'كوّن جملة واحدة بالإنجليزية فيها الكلمتين: layover و refundable.',
      situationAr: 'شرح علاش اخترتي تذكرة قابلة للإرجاع فهاد الرحلة.',
      requiredWords: ['layover', 'refundable'],
      sampleAnswers: [
        'I chose a refundable ticket because my layover in Doha is long.'
      ],
      checklistAr: _sentenceChecklist,
    ),
    ProductionPrompt(
      id: 'bank_b2_46',
      type: 'compose2',
      level: 'B2',
      lessonId: 'lsn_tr_b2',
      instructionAr:
          'كتب جملتين قصيرتين بالإنجليزية فيهما الكلمتين: travel insurance و cancellation policy.',
      situationAr: 'شرح للموظف شنو قريتي وشنو شريتي قبل ما تسافر.',
      requiredWords: ['travel insurance', 'cancellation policy'],
      sampleAnswers: [
        'I read the cancellation policy before I paid. I always buy travel insurance for long trips.'
      ],
      minSentences: 2,
      checklistAr: _twoSentenceChecklist,
    ),
    ProductionPrompt(
      id: 'bank_b2_47',
      type: 'compose',
      level: 'B2',
      lessonId: 'lsn_tc_b2',
      instructionAr:
          'كوّن جملة واحدة بالإنجليزية فيها الكلمتين: refactor و regression.',
      situationAr: 'شرح للمدير علاش وقفتو التطوير فهاد الأسبوع.',
      requiredWords: ['refactor', 'regression'],
      sampleAnswers: [
        'We had to refactor the module after a regression appeared in production.'
      ],
      checklistAr: _sentenceChecklist,
    ),
    ProductionPrompt(
      id: 'bank_b2_48',
      type: 'compose2',
      level: 'B2',
      lessonId: 'lsn_tc_b2',
      instructionAr:
          'كتب جملة قصيرة بالإنجليزية فيها الكلمتين: trade-off و technical debt.',
      situationAr: 'دافع على القرار التقني اللي خديتو فالاجتماع.',
      requiredWords: ['trade-off', 'technical debt'],
      sampleAnswers: [
        'We accepted a trade-off between speed and technical debt.'
      ],
      checklistAr: _sentenceChecklist,
    ),
    ProductionPrompt(
      id: 'bank_b2_49',
      type: 'compose',
      level: 'B2',
      lessonId: 'lsn_wk_b2',
      instructionAr:
          'كوّن جملة واحدة بالإنجليزية فيها الكلمتين: objection و extension.',
      situationAr: 'حكي على اعتراض واحد الطرف وطلب تمديد فالمشروع.',
      requiredWords: ['objection', 'extension'],
      sampleAnswers: ['The client raised an objection and asked for an extension of one week.'],
      checklistAr: _sentenceChecklist,
    ),
    ProductionPrompt(
      id: 'bank_b2_50',
      type: 'compose2',
      level: 'B2',
      lessonId: 'lsn_wk_b2',
      instructionAr:
          'كتب جملتين قصيرتين بالإنجليزية فيهما الكلمتين: buy-in و escalate.',
      situationAr: 'شرح شنو دريتو من بعد ما مااتفقتيوش فالفريق.',
      requiredWords: ['buy-in', 'escalate'],
      sampleAnswers: [
        'We could not get buy-in from the team on the plan. We had to escalate the decision to our manager.'
      ],
      minSentences: 2,
      checklistAr: _twoSentenceChecklist,
    ),
    ProductionPrompt(
      id: 'bank_b2_51',
      type: 'compose',
      level: 'B2',
      lessonId: 'lsn_st_b2',
      instructionAr:
          'كوّن جملة واحدة بالإنجليزية فيها الكلمتين: thesis و footnote.',
      situationAr: 'شرح شنو خاصك دير فالبحث ديالك قبل ما تسلمو.',
      requiredWords: ['thesis', 'footnote'],
      sampleAnswers: [
        'My thesis is clear, but every figure needs a footnote.'
      ],
      checklistAr: _sentenceChecklist,
    ),
    ProductionPrompt(
      id: 'bank_b2_52',
      type: 'compose2',
      level: 'B2',
      lessonId: 'lsn_rs_b2',
      instructionAr:
          'كتب جملة قصيرة بالإنجليزية فيها الكلمتين: undercooked و replacement meal.',
      situationAr: 'شرح المشكل اللي كان فالماكلة وشنو عطاك المطعم.',
      requiredWords: ['undercooked', 'replacement meal'],
      sampleAnswers: [
        'The chicken was undercooked, so the kitchen sent a replacement meal.'
      ],
      checklistAr: _sentenceChecklist,
    ),
    ProductionPrompt(
      id: 'bank_b2_53',
      type: 'question',
      level: 'B2',
      lessonId: 'lsn_ht_b2',
      instructionAr: 'سول سؤال بالإنجليزية فيه الكلمتين: adjoining room و deposit.',
      situationAr: 'سول الفندق واش يمكن ليك تاخد غرفة حدا غرفة ولادك.',
      requiredWords: ['adjoining room', 'deposit'],
      sampleAnswers: ['Can I book an adjoining room and pay the deposit at check-in?'],
      checklistAr: _questionChecklist,
    ),
    ProductionPrompt(
      id: 'bank_b2_54',
      type: 'compose2',
      level: 'B2',
      lessonId: 'lsn_sh_b2',
      instructionAr:
          'كتب جملة قصيرة بالإنجليزية فيها الكلمتين: stock check و credit note.',
      situationAr: 'شرح للمحل واش المنتج كاين وشنو بغيتي تدير بيه.',
      requiredWords: ['stock check', 'credit note'],
      sampleAnswers: ['After the stock check, the shop offered me a credit note.'],
      checklistAr: _sentenceChecklist,
    ),
    ProductionPrompt(
      id: 'bank_b2_55',
      type: 'compose',
      level: 'B2',
      lessonId: 'lsn_hl_b2',
      instructionAr:
          'كوّن جملة واحدة بالإنجليزية فيها الكلمتين: side effect و dosage.',
      situationAr: 'شرح شنو قالك الطبيب على الدوا اللي وصف ليك.',
      requiredWords: ['side effect', 'dosage'],
      sampleAnswers: [
        'The doctor explained the side effect and the correct dosage.'
      ],
      checklistAr: _sentenceChecklist,
    ),
    ProductionPrompt(
      id: 'bank_b2_56',
      type: 'compose2',
      level: 'B2',
      lessonId: 'lsn_dl_b2',
      instructionAr:
          'كتب جملة قصيرة بالإنجليزية فيها الكلمتين: overdue و utility bill.',
      situationAr: 'شرح المشكل المالي اللي عندك هاد الشهر.',
      requiredWords: ['overdue', 'utility bill'],
      sampleAnswers: ['My utility bill is overdue, so I must pay it today.'],
      checklistAr: _sentenceChecklist,
    ),
  ];

  /// تمارين مستوى واحد (A1 / A2 / B1 / B2).
  static List<ProductionPrompt> byLevel(String level) =>
      exercises.where((e) => e.level == level).toList();

  /// عدد التمارين فكل مستوى.
  static Map<String, int> get countByLevel => {
        for (final level in levels) level: byLevel(level).length,
      };
}
