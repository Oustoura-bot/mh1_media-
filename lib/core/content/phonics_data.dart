// أصوات اللغة الإنجليزية (44 صوتاً) مع شرح للمتعلم العربي.
class PhonicsSound {
  final String ipa;
  final String kind; // vowel | diphthong | consonant
  final String keyWord;
  final List<String> words;
  final String tipAr;
  const PhonicsSound(this.ipa, this.kind, this.keyWord, this.words, this.tipAr);
}

class MinimalPair {
  final String a;
  final String b;
  final String sounds;
  const MinimalPair(this.a, this.b, this.sounds);
}

class PhonicsData {
  static const List<PhonicsSound> sounds = [
    PhonicsSound('iː', 'vowel', 'sheep', ['see', 'green', 'eat'], 'صوت "ي" طويل ومشدود. شدّ الشفتين كأنك تبتسم. مثل الياء في "سيف" لكن أطول.'),
    PhonicsSound('ɪ', 'vowel', 'ship', ['sit', 'big', 'fish'], 'ياء قصيرة ومرتخية قريبة من الكسرة. لا تمدّها: ship ليست sheep.'),
    PhonicsSound('ʊ', 'vowel', 'book', ['look', 'good', 'put'], 'ضمة قصيرة مرتخية. الشفتان مدورتان قليلاً.'),
    PhonicsSound('uː', 'vowel', 'food', ['blue', 'too', 'moon'], 'واو طويلة. دوّر الشفتين وامدد الصوت.'),
    PhonicsSound('e', 'vowel', 'bed', ['pen', 'red', 'ten'], 'بين الكسرة والفتحة، الفم مفتوح قليلاً. ليست "إي" كاملة.'),
    PhonicsSound('ə', 'vowel', 'about', ['teacher', 'banana', 'sofa'], 'أكثر صوت في الإنجليزية: صوت ضعيف مرتخٍ في المقاطع غير المنبورة.'),
    PhonicsSound('ɜː', 'vowel', 'bird', ['work', 'learn', 'girl'], 'صوت طويل بين الكسرة والفتحة، اللسان في الوسط. لا تنطق r بعده في النطق البريطاني.'),
    PhonicsSound('ɔː', 'vowel', 'door', ['four', 'water', 'more'], 'ضمة مفتوحة طويلة، الفم مدور ومفتوح أكثر من uː.'),
    PhonicsSound('æ', 'vowel', 'cat', ['bad', 'hand', 'man'], 'فتحة مفتوحة جداً مثل "إيه" المفتوحة. افتح الفم عريضاً، ليست e.'),
    PhonicsSound('ʌ', 'vowel', 'cup', ['bus', 'love', 'sun'], 'فتحة قصيرة من عمق الحلق، الفم نصف مفتوح.'),
    PhonicsSound('ɑː', 'vowel', 'car', ['father', 'park', 'start'], 'ألف طويلة مفتوحة، الفم مفتوح من الأسفل.'),
    PhonicsSound('ɒ', 'vowel', 'hot', ['dog', 'stop', 'box'], 'فتحة مدورة قصيرة، الشفتان مدورتان قليلاً.'),
    PhonicsSound('eɪ', 'diphthong', 'day', ['name', 'say', 'late'], 'صوتان في نفَس واحد: من e إلى ɪ. تنتهي بياء خفيفة.'),
    PhonicsSound('aɪ', 'diphthong', 'my', ['time', 'night', 'five'], 'من a إلى ɪ، مثل "آي" العربية.'),
    PhonicsSound('ɔɪ', 'diphthong', 'boy', ['toy', 'coin', 'enjoy'], 'من ɔ إلى ɪ، مثل "أوي".'),
    PhonicsSound('əʊ', 'diphthong', 'go', ['home', 'phone', 'know'], 'من ə إلى ʊ، مثل "أو" لكن تبدأ من الوسط. ليست o صافية.'),
    PhonicsSound('aʊ', 'diphthong', 'now', ['house', 'town', 'out'], 'من a إلى ʊ، مثل "آو".'),
    PhonicsSound('ɪə', 'diphthong', 'here', ['near', 'beer', 'idea'], 'من ɪ إلى ə، مثل "إيا" خفيفة.'),
    PhonicsSound('eə', 'diphthong', 'hair', ['care', 'there', 'chair'], 'من e إلى ə، مثل "إيا" بفتحة.'),
    PhonicsSound('ʊə', 'diphthong', 'tour', ['pure', 'sure', 'poor'], 'من ʊ إلى ə. قليل الاستعمال، كثيرون ينطقونه ɔː.'),
    PhonicsSound('p', 'consonant', 'pen', ['park', 'paper', 'stop'], 'مثل ب بلا اهتزاز في الحنجرة، مع نفخة هواء. ضع يدك أمام فمك: يجب أن تحس بالهواء. العرب يقولون b بدل p، انتبه.'),
    PhonicsSound('b', 'consonant', 'bed', ['big', 'baby', 'job'], 'الباء العادية مع اهتزاز في الحنجرة.'),
    PhonicsSound('t', 'consonant', 'ten', ['time', 'water', 'eat'], 'مثل التاء لكن اللسان على اللثة خلف الأسنان العليا مع نفخة هواء.'),
    PhonicsSound('d', 'consonant', 'day', ['dog', 'dinner', 'red'], 'مثل الدال لكن اللسان على اللثة.'),
    PhonicsSound('k', 'consonant', 'cat', ['key', 'book', 'school'], 'مثل الكاف مع نفخة هواء في بداية الكلمة.'),
    PhonicsSound('g', 'consonant', 'go', ['good', 'game', 'bag'], 'مثل الجيم القاهرية أو الكاف المجهورة. ليست جيماً عربية.'),
    PhonicsSound('f', 'consonant', 'fish', ['family', 'coffee', 'leaf'], 'مثل الفاء: الأسنان العليا على الشفة السفلى.'),
    PhonicsSound('v', 'consonant', 'very', ['video', 'visit', 'have'], 'نفس وضع f لكن مع اهتزاز. ليست f: very ≠ ferry.'),
    PhonicsSound('θ', 'consonant', 'think', ['three', 'thanks', 'bath'], 'مثل الثاء: اللسان بين الأسنان، هواء بلا صوت.'),
    PhonicsSound('ð', 'consonant', 'this', ['that', 'mother', 'weather'], 'مثل الذال: اللسان بين الأسنان مع اهتزاز.'),
    PhonicsSound('s', 'consonant', 'see', ['sun', 'city', 'bus'], 'مثل السين.'),
    PhonicsSound('z', 'consonant', 'zoo', ['busy', 'easy', 'nose'], 'مثل الزاي.'),
    PhonicsSound('ʃ', 'consonant', 'she', ['shop', 'fish', 'nation'], 'مثل الشين.'),
    PhonicsSound('ʒ', 'consonant', 'vision', ['television', 'measure', 'usual'], 'مثل الجيم الفرنسية أو الجيم المصرية الخفيفة في "جاراج".'),
    PhonicsSound('h', 'consonant', 'hat', ['home', 'who', 'behind'], 'مثل الهاء الخفيفة، نفَس فقط.'),
    PhonicsSound('tʃ', 'consonant', 'chair', ['cheese', 'watch', 'teacher'], 'مثل "تش": تاء ثم شين بسرعة.'),
    PhonicsSound('dʒ', 'consonant', 'job', ['judge', 'page', 'jump'], 'مثل الجيم المعطشة (جيم أهل الشام والمغرب): دال ثم جيم خفيفة.'),
    PhonicsSound('m', 'consonant', 'man', ['mother', 'name', 'come'], 'مثل الميم.'),
    PhonicsSound('n', 'consonant', 'no', ['name', 'nine', 'sun'], 'مثل النون.'),
    PhonicsSound('ŋ', 'consonant', 'sing', ['long', 'thing', 'morning'], 'نون من الأنف، اللسان مرتفع في الخلف. لا تضف g بعدها: sing ليست sin-g.'),
    PhonicsSound('l', 'consonant', 'light', ['love', 'hello', 'small'], 'مثل اللام: طرف اللسان على اللثة.'),
    PhonicsSound('r', 'consonant', 'red', ['right', 'run', 'sorry'], 'اللسان يرتفع لكن لا يلمس ولا يهتز. ليست راء عربية مكررة.'),
    PhonicsSound('w', 'consonant', 'we', ['water', 'window', 'week'], 'مثل الواو: الشفتان مدورتان ثم تنفتحان.'),
    PhonicsSound('j', 'consonant', 'yes', ['year', 'you', 'music'], 'مثل الياء في "يوم".'),
  ];

  static const List<MinimalPair> pairs = [
    MinimalPair('ship', 'sheep', 'ɪ / iː'),
    MinimalPair('bed', 'bad', 'e / æ'),
    MinimalPair('pen', 'ben', 'p / b'),
    MinimalPair('very', 'ferry', 'v / f'),
    MinimalPair('think', 'sink', 'θ / s'),
    MinimalPair('they', 'day', 'ð / d'),
    MinimalPair('bus', 'boss', 'ʌ / ɒ'),
    MinimalPair('light', 'right', 'l / r'),
    MinimalPair('cut', 'cat', 'ʌ / æ'),
    MinimalPair('full', 'fool', 'ʊ / uː'),
  ];
}
