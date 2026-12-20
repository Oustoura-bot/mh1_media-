/// بنك جمل وضع «الظل الصوتي» (Shadowing).
///
/// كل جملة عندها ملف صوت مرافق فـ`assets/audio/sentences/`
/// (نفس الصوت الواضح المرفق مع التطبيق)، وجملة عربية للمعنى،
/// وتصنيف باش المتعلم يختار المجال اللي باغي يخدم عليه.
/// `test/unit/shadowing_bank_test.dart` كيتحقق بلي كل ملف صوت موجود.

class ShadowingSentence {
  const ShadowingSentence({
    required this.en,
    required this.ar,
    required this.topic,
    required this.level,
    required this.word,
  });

  final String en;
  final String ar;
  final String topic;
  final String level;
  final String word;
}

class ShadowingSentencesData {
  const ShadowingSentencesData._();

  /// مجالات البنك، بالترتيب اللي كيبان فالشاشة.
  static const List<String> topics = [
    'all', 'greetings', 'daily', 'family', 'time', 'shopping',
    'restaurant', 'travel', 'health', 'tech', 'work', 'study', 'football',
  ];

  /// الاسم بالعربية لكل مجال.
  static const Map<String, String> topicNamesAr = {
    'all': 'الكل',
    'greetings': 'التحيات',
    'daily': 'الحياة اليومية',
    'family': 'العائلة',
    'time': 'الوقت والتواريخ',
    'shopping': 'التسوق',
    'restaurant': 'المطعم',
    'travel': 'السفر',
    'health': 'الصحة',
    'tech': 'التقنية',
    'work': 'الخدمة',
    'study': 'الدراسة',
    'football': 'كرة القدم',
  };

  static const List<ShadowingSentence> sentences = [
    ShadowingSentence(en: 'Hello, how are you?', ar: 'مرحباً، كيف حالك؟', topic: 'greetings', level: 'A1', word: 'hello'),
    ShadowingSentence(en: 'Goodbye, see you tomorrow.', ar: 'وداعاً، نراك غداً.', topic: 'greetings', level: 'A1', word: 'goodbye'),
    ShadowingSentence(en: 'Please sit down.', ar: 'من فضلك اجلس.', topic: 'greetings', level: 'A1', word: 'please'),
    ShadowingSentence(en: 'Thank you for your help.', ar: 'شكراً على مساعدتك.', topic: 'greetings', level: 'A1', word: 'thank you'),
    ShadowingSentence(en: 'Sorry, I am late.', ar: 'آسف، لقد تأخرت.', topic: 'greetings', level: 'A1', word: 'sorry'),
    ShadowingSentence(en: 'Yes, I understand.', ar: 'نعم، أنا أفهم.', topic: 'greetings', level: 'A1', word: 'yes'),
    ShadowingSentence(en: 'No, thank you.', ar: 'لا، شكراً.', topic: 'greetings', level: 'A1', word: 'no'),
    ShadowingSentence(en: 'Nice to meet you, Sara.', ar: 'تشرفت بمعرفتك يا سارة.', topic: 'greetings', level: 'A1', word: 'nice to meet you'),
    ShadowingSentence(en: 'What is your name?', ar: 'ما اسمك؟', topic: 'greetings', level: 'A1', word: 'name'),
    ShadowingSentence(en: 'I have one brother.', ar: 'عندي أخ واحد.', topic: 'family', level: 'A1', word: 'one'),
    ShadowingSentence(en: 'She has three cats.', ar: 'عندها ثلاث قطط.', topic: 'family', level: 'A1', word: 'three'),
    ShadowingSentence(en: 'I have ten minutes.', ar: 'عندي عشر دقائق.', topic: 'time', level: 'A1', word: 'ten'),
    ShadowingSentence(en: 'It costs twenty dirhams.', ar: 'ثمنها عشرون درهماً.', topic: 'shopping', level: 'A1', word: 'twenty'),
    ShadowingSentence(en: 'This shirt is cheap.', ar: 'هذا القميص رخيص.', topic: 'shopping', level: 'A1', word: 'cheap'),
    ShadowingSentence(en: 'This car is expensive.', ar: 'هذه السيارة غالية.', topic: 'shopping', level: 'A1', word: 'expensive'),
    ShadowingSentence(en: 'I work on Monday.', ar: 'كنخدم نهار الاثنين.', topic: 'time', level: 'A1', word: 'Monday'),
    ShadowingSentence(en: 'There are seven days in a week.', ar: 'في الأسبوع سبعة أيام.', topic: 'time', level: 'A1', word: 'week'),
    ShadowingSentence(en: 'Today is Tuesday.', ar: 'اليوم الثلاثاء.', topic: 'time', level: 'A1', word: 'today'),
    ShadowingSentence(en: 'What time is it?', ar: 'كم الساعة؟', topic: 'time', level: 'A1', word: 'time'),
    ShadowingSentence(en: 'Wait one minute.', ar: 'انتظر دقيقة.', topic: 'time', level: 'A1', word: 'minute'),
    ShadowingSentence(en: 'I study in the morning.', ar: 'كندرس فالصباح.', topic: 'daily', level: 'A1', word: 'morning'),
    ShadowingSentence(en: 'I wake up early.', ar: 'كنفيق بكري.', topic: 'daily', level: 'A1', word: 'early'),
    ShadowingSentence(en: 'She wears a red dress.', ar: 'هي لابسة فستان أحمر.', topic: 'daily', level: 'A1', word: 'red'),
    ShadowingSentence(en: 'The sky is blue.', ar: 'السماء زرقاء.', topic: 'daily', level: 'A1', word: 'blue'),
    ShadowingSentence(en: 'The grass is green.', ar: 'العشب أخضر.', topic: 'daily', level: 'A1', word: 'green'),
    ShadowingSentence(en: 'I have a black phone.', ar: 'عندي تيليفون أسود.', topic: 'daily', level: 'A1', word: 'black'),
    ShadowingSentence(en: 'My mother cooks well.', ar: 'أمي كتطيب مزيان.', topic: 'family', level: 'A1', word: 'mother'),
    ShadowingSentence(en: 'My father is a teacher.', ar: 'أبي أستاذ.', topic: 'family', level: 'A1', word: 'father'),
    ShadowingSentence(en: 'I love my family.', ar: 'كنحب عائلتي.', topic: 'family', level: 'A1', word: 'family'),
    ShadowingSentence(en: 'I live in a big city.', ar: 'كنسكن فمدينة كبيرة.', topic: 'daily', level: 'A1', word: 'city'),
    ShadowingSentence(en: 'My country is Morocco.', ar: 'بلدي المغرب.', topic: 'daily', level: 'A1', word: 'country'),
    ShadowingSentence(en: 'Two coffees, please.', ar: 'قهوتان من فضلك.', topic: 'restaurant', level: 'A1', word: 'two'),
    ShadowingSentence(en: 'Please keep your passport in your hand.', ar: 'خلي جواز سفرك في يدك من فضلك.', topic: 'travel', level: 'A2', word: 'passport'),
    ShadowingSentence(en: 'Take the blue line on the subway.', ar: 'خد الخط الأزرق في الميترو.', topic: 'travel', level: 'A2', word: 'subway'),
    ShadowingSentence(en: 'We can hail a cab outside the hotel.', ar: 'نقدر نأخدو طاكسي برا الفندق.', topic: 'travel', level: 'A2', word: 'cab'),
    ShadowingSentence(en: 'The mountain view is breathtaking.', ar: 'منظر الجبل كيخليك مبهوت.', topic: 'travel', level: 'A2', word: 'breathtaking'),
    ShadowingSentence(en: 'Check in at the front desk.', ar: 'دير الشيك إن فمكتب الاستقبال.', topic: 'travel', level: 'A2', word: 'reception'),
    ShadowingSentence(en: 'Housekeeping cleans the rooms daily.', ar: 'التنظيف كيدار فالغرف كل نهار.', topic: 'travel', level: 'A2', word: 'housekeeping'),
    ShadowingSentence(en: 'The waiter took our order promptly.', ar: 'النادل خدا الطلب ديالنا بسرعة.', topic: 'restaurant', level: 'A2', word: 'waiter'),
    ShadowingSentence(en: 'She ordered a vegetarian pasta.', ar: 'طلبت باستا نباتية.', topic: 'restaurant', level: 'A2', word: 'vegetarian'),
    ShadowingSentence(en: 'Could we settle the check, please?', ar: 'ممكن نخلصو الفاتورة من فضلك؟', topic: 'restaurant', level: 'A2', word: 'bill'),
    ShadowingSentence(en: 'Could we split the bill three ways?', ar: 'ممكن نقسمو الفاتورة على ثلاثة؟', topic: 'restaurant', level: 'A2', word: 'split the bill'),
    ShadowingSentence(en: 'What is the retail price of this jacket?', ar: 'شحال ثمن هاد الجاكيت فالمتجر؟', topic: 'shopping', level: 'A2', word: 'price'),
    ShadowingSentence(en: 'Can I exchange this for a different color?', ar: 'واش نقدر نبدل هادشي بلون آخر؟', topic: 'shopping', level: 'A2', word: 'exchange'),
    ShadowingSentence(en: 'Express delivery arrives within 24 hours.', ar: 'التوصيل السريع كيوصل ف24 ساعة.', topic: 'shopping', level: 'A2', word: 'delivery'),
    ShadowingSentence(en: 'Where exactly do you feel the pain?', ar: 'فين بالضبط كتحس بالألم؟', topic: 'health', level: 'A2', word: 'pain'),
    ShadowingSentence(en: 'My phone alarm rings loudly.', ar: 'المنبه ديال التيليفون كيضرب بقوة.', topic: 'daily', level: 'A2', word: 'alarm clock'),
    ShadowingSentence(en: 'Do the laundry and hang the clothes.', ar: 'غسل الحوايج وعلقهم.', topic: 'daily', level: 'A2', word: 'laundry'),
    ShadowingSentence(en: 'Tree leaves turn golden in autumn.', ar: 'ورق الشجر كيولي ذهبي فالخريف.', topic: 'daily', level: 'A2', word: 'autumn'),
    ShadowingSentence(en: 'Use a strong, complex password.', ar: 'استعمل كلمة مرور قوية ومعقدة.', topic: 'tech', level: 'A2', word: 'password'),
    ShadowingSentence(en: 'Adjust the screen brightness.', ar: 'عدّل سطوع الشاشة.', topic: 'tech', level: 'A2', word: 'screen'),
    ShadowingSentence(en: 'The team meeting starts at ten.', ar: 'اجتماع الفريق كيبدا فالعشرة.', topic: 'work', level: 'A2', word: 'meeting'),
    ShadowingSentence(en: 'Read the employment contract carefully.', ar: 'قرا عقد العمل بعناية.', topic: 'work', level: 'A2', word: 'contract'),
    ShadowingSentence(en: 'Dress professionally for the job interview.', ar: 'لبس بشكل مهني فمقابلة العمل.', topic: 'work', level: 'A2', word: 'interview'),
    ShadowingSentence(en: 'Submit your math assignment online.', ar: 'صيفط واجب الرياضيات أونلاين.', topic: 'study', level: 'A2', word: 'assignment'),
    ShadowingSentence(en: 'The spring semester begins in February.', ar: 'الفصل الربيعي كيبدا ففبراير.', topic: 'study', level: 'A2', word: 'semester'),
    ShadowingSentence(en: 'The referee blew his whistle for kick-off.', ar: 'الحكم صفّر لبداية المباراة.', topic: 'football', level: 'B1', word: 'referee'),
    ShadowingSentence(en: 'Our team enjoyed sixty percent ball possession.', ar: 'فريقنا كان عندو ستين فالمية من الاستحواذ.', topic: 'football', level: 'B1', word: 'possession'),
    ShadowingSentence(en: 'Overcome procrastination with the five-minute rule.', ar: 'غلب التسويف بقاعدة الخمس دقائق.', topic: 'study', level: 'B1', word: 'procrastination'),
    ShadowingSentence(en: 'Scalability matters more than micro-optimisations.', ar: 'قابلية التوسع أهم من التحسينات الصغيرة.', topic: 'tech', level: 'B1', word: 'scalability'),
  ];

  static List<ShadowingSentence> byTopic(String topic) {
    if (topic == 'all' || topic.isEmpty) return sentences;
    return sentences.where((s) => s.topic == topic).toList(growable: false);
  }
}
