/// دروس المستوى العالي (B1 و B2) — 30 درساً زايدين باش المتعلم اللي عندو B1
/// يلقى مساراً كاملاً فمستواه (60 درساً بلا تكرار) بدل ما يعاود من النهار 45.
///
/// كل درس فيه: هدف قابل للقياس، 8–10 كلمات مع النطق والمثال، عبارات،
/// حوار 10–12 سطر، تمارين مشروحة، ملاحظات استعمال، وأخطاء شائعة.
import 'comprehensive_curriculum_data.dart';

class AdvancedCurriculumData {
  static const List<CurriculumLessonData> lessons = [
    // ==========================================
    // B1 EXTRA — 1. TRAVEL: flight disruption
    // ==========================================
    const CurriculumLessonData(
      id: 'lsn_tr_b1_2',
      topicKey: 'travel',
      topicNameAr: 'السفر والسياحة',
      topicNameEn: 'Travel & Tourism',
      lessonNumber: 5,
      cefrLevel: 'B1',
      titleAr: 'اضطراب الرحلة: التأخير، تفويت الربط، والمطالبة بحقوقك',
      titleEn: 'Flight Disruption: Delays, Missed Connections and Claims',
      summaryAr: 'شنو كتدير ملي كتتأخر الطيارة أو كتضيع الربط: الانتظار، الرحلة البديلة، القسيمة، والمطالبة بالتعويض.',
      objectiveAr: 'هدف الدرس: بعد هذا الدرس تقدر تشرح للموظف شنو وقع، تطلب رحلة بديلة أو إقامة ليلة، وتعرف واش عندك الحق فالتعويض.',
      vocabulary: [
        {'id': 'w_tr_b1x_01', 'en': 'grounded', 'ar': 'موقوفة على الأرض (طائرة)', 'phonetic': '/ˈɡraʊn.dɪd/', 'example': 'Our plane was grounded by the storm for six hours.'},
        {'id': 'w_tr_b1x_02', 'en': 'missed connection', 'ar': 'ربط فات / رحلة موصلة ضاعت', 'phonetic': '/mɪst kəˈnek.ʃən/', 'example': 'The fog caused a missed connection in Rome.'},
        {'id': 'w_tr_b1x_03', 'en': 'standby', 'ar': 'لائحة الانتظار', 'phonetic': '/ˈstænd.baɪ/', 'example': 'The agent put me on standby for the evening flight.'},
        {'id': 'w_tr_b1x_04', 'en': 'voucher', 'ar': 'قسيمة (أكل أو فندق)', 'phonetic': '/ˈvaʊ.tʃər/', 'example': 'They gave me a meal voucher because of the long wait.'},
        {'id': 'w_tr_b1x_05', 'en': 'claim', 'ar': 'مطالبة (بالتعويض أو بالأمتعة)', 'phonetic': '/kleɪm/', 'example': 'You can file a claim for the damaged suitcase at that desk.'},
        {'id': 'w_tr_b1x_06', 'en': 'overnight stay', 'ar': 'إقامة ليلة كاملة', 'phonetic': '/ˌəʊ.vəˈnaɪt steɪ/', 'example': 'The airline offered an overnight stay near the airport.'},
        {'id': 'w_tr_b1x_07', 'en': 'baggage tag', 'ar': 'لصيقة الأمتعة', 'phonetic': '/ˈbæɡ.ɪdʒ tæɡ/', 'example': 'Keep the baggage tag until you collect your suitcase.'},
        {'id': 'w_tr_b1x_08', 'en': 'lost and found', 'ar': 'مكتب المفقودات', 'phonetic': '/ˌlɒst ən ˈfaʊnd/', 'example': 'My headphones are waiting at the lost and found office.'},
        {'id': 'w_tr_b1x_09', 'en': 'passenger rights', 'ar': 'حقوق المسافر', 'phonetic': '/ˈpæs.ɪn.dʒər raɪts/', 'example': 'Passenger rights include cash compensation for long delays.'},
        {'id': 'w_tr_b1x_10', 'en': 'alternate flight', 'ar': 'رحلة بديلة', 'phonetic': '/ˈɔːl.tə.nət flaɪt/', 'example': 'They booked me on an alternate flight through Madrid.'},
      ],
      phrases: [
        {'en': 'My connection was too tight and I missed it.', 'ar': 'الربط كان قصير بزاف وفاتني.'},
        {'en': 'Am I entitled to compensation for this delay?', 'ar': 'واش عندي الحق فالتعويض على هاد التأخير؟'},
        {'en': 'Could you put me on the earliest flight to Lisbon?', 'ar': 'واش يمكن تحطوني فأول رحلة لليشبونة؟'},
        {'en': 'Where do I collect my bag if it was checked through?', 'ar': 'فين نلقى حقيبتي إلا كانت مشحونة للوجهة النهائية؟'},
      ],
      dialogue: [
        {'speaker': 'Passenger', 'en': 'My flight from Casablanca landed late, so I missed my connection to Lisbon.', 'ar': 'الطيارة ديالي من الدار البيضاء هبطت متأخرة، فضاعت ليا الرحلة الموصلة لليشبونة.'},
        {'speaker': 'Agent', 'en': 'I am sorry about that. The next flight to Lisbon leaves at six in the morning.', 'ar': 'سمح ليا على هادشي. الرحلة الجاية لليشبونة كتنطلق على السادسة فالصباح.'},
        {'speaker': 'Passenger', 'en': 'That is eleven hours from now. What can you offer me in the meantime?', 'ar': 'هادي حداش ساعة من دابا. شنو يمكن تقدمو ليا فهاد الوقت؟'},
        {'speaker': 'Agent', 'en': 'I can give you a meal voucher and a hotel room for the night.', 'ar': 'نقدر نعطيك قسيمة أكل وبيتة فالفندق.'},
        {'speaker': 'Passenger', 'en': 'Is the transfer to the hotel included, or do I pay for the taxi?', 'ar': 'واش النقل للفندق داخل، ولا أنا اللي كنخلص الطاكسي؟'},
        {'speaker': 'Agent', 'en': 'The shuttle is free and it leaves every thirty minutes from door three.', 'ar': 'الحافلة مجانية وكتخرج كل تلاتين دقيقة من الباب رقم تلاتة.'},
        {'speaker': 'Passenger', 'en': 'Am I entitled to compensation as well, or only to the hotel?', 'ar': 'واش عندي الحق حتى فالتعويض، ولا غير الفندق؟'},
        {'speaker': 'Agent', 'en': 'Because the delay is over three hours, it is not a strike, and this is a short flight, you can claim two hundred and fifty euros.', 'ar': 'حيت التأخير فوق تلات سوايع، وماشي إضراب، والرحلة قصيرة، تقدر تطالب بميتين وخمسين يورو.'},
        {'speaker': 'Passenger', 'en': 'How do I file that claim, and what documents do I need?', 'ar': 'كيفاش ندير هاد المطالبة، وشنو الوثائق اللي خاصني؟'},
        {'speaker': 'Agent', 'en': 'Fill in this form, attach your boarding pass and the baggage tag, and keep the reference number.', 'ar': 'عمر هاد الاستمارة، أرفق بطاقة الصعود ولصيقة الأمتعة، وحافظ على رقم الملف.'},
        {'speaker': 'Passenger', 'en': 'One more thing: my suitcase went to Madrid. Where do I follow that up?', 'ar': 'حاجة أخرة: الحقيبة ديالي مشات لمدريد. فين نتبع هادشي؟'},
        {'speaker': 'Agent', 'en': 'The lost and found desk on the ground floor will trace it with your baggage tag.', 'ar': 'مكتب المفقودات فالطابق الأرضي غادي يتبعها بلصيقة الأمتعة ديالك.'},
      ],
      exercises: [
        {
          'question': 'What do you need in order to trace a missing suitcase?',
          'options': ['The baggage tag', 'The hotel voucher', 'A boarding pass for tomorrow', 'The taxi receipt'],
          'correctIndex': 0,
          'explanation': 'baggage tag هي لصيقة الأمتعة، وبها كيتتبعو الحقيبة الضايعة.'
        },
        {
          'question': 'A flight is delayed for five hours because of bad weather. What does the lesson say you can do?',
          'options': ['Claim compensation and ask for a voucher or a hotel', 'Nothing at all', 'Only buy a new ticket', 'Wait without asking anything'],
          'correctIndex': 0,
          'explanation': 'التأخير الطويل كيعطي الحق فالتعويض، والشركة كتعطي قسيمة أكل وإقامة.'
        },
      ],
      usageNotesAr: [
        '"grounded" كتستعمل على الطيارة اللي ما كتطيرش، ماشي على المسافر.',
        '"claim" كتجي مع "file a claim" (مطالبة) و"baggage claim" (استلام الأمتعة).',
        '"entitled to" = عندك الحق فـ، وكتجي قبل الاسم أو الفعل بـ-ing.',
      ],
      commonMistakes: [
        {'wrong': 'I missed my connection because the flight was late of two hours.', 'right': 'I missed my connection because the flight was two hours late.', 'whyAr': 'التأخير كيتقال "two hours late" ماشي "late of".'},
        {'wrong': 'I have right to compensation.', 'right': 'I am entitled to compensation.', 'whyAr': 'التعبير الصحيح هو "be entitled to".'},
      ],
      coreWordCount: 8,
    ),

    // ==========================================
    // B1 EXTRA — 2. FOOTBALL: reading the game
    // ==========================================
    const CurriculumLessonData(
      id: 'lsn_fb_b1_2',
      topicKey: 'football',
      topicNameAr: 'كرة القدم والرياضة',
      topicNameEn: 'Football & Sports',
      lessonNumber: 5,
      cefrLevel: 'B1',
      titleAr: 'قراءة المباراة: الخط العالي، الكرات الطويلة، وقرارات الحكم',
      titleEn: 'Reading the Game: Pressing, Through Balls and Refereeing',
      summaryAr: 'مفردات تحليل المباراة: الخط العالي، اللعب بلا كرة، الكرة في العمق، والبطاقة الحمراء.',
      objectiveAr: 'هدف الدرس: بعد هذا الدرس تقدر تشرح كيفاش كتلعب فرقة، تعاود قرار الحكم بكلماتك، وتحلل هجمة بالإنجليزية.',
      vocabulary: [
        {'id': 'w_fb_b1x_01', 'en': 'offside trap', 'ar': 'مصيدة التسلل', 'phonetic': '/ˈɒf.saɪd træp/', 'example': 'They spring the offside trap on every long ball.'},
        {'id': 'w_fb_b1x_02', 'en': 'overlap', 'ar': 'اندفاع الظهير للأمام', 'phonetic': '/ˈəʊ.və.læp/', 'example': 'The full-back made an overlap on the left.'},
        {'id': 'w_fb_b1x_03', 'en': 'through ball', 'ar': 'كرة في العمق بين المدافعين', 'phonetic': '/θruː bɔːl/', 'example': 'The midfielder played a perfect through ball.'},
        {'id': 'w_fb_b1x_04', 'en': 'off the ball', 'ar': 'بلا كرة (تحرك اللاعب)', 'phonetic': '/ˌɒf ðə ˈbɔːl/', 'example': 'His movement off the ball creates space for the striker.'},
        {'id': 'w_fb_b1x_05', 'en': 'stamina', 'ar': 'التحمل البدني', 'phonetic': '/ˈstæm.ɪ.nə/', 'example': 'Their stamina dropped in the last twenty minutes.'},
        {'id': 'w_fb_b1x_06', 'en': 'zonal marking', 'ar': 'المراقبة بالمناطق', 'phonetic': '/ˈzəʊ.nəl ˈmɑː.kɪŋ/', 'example': 'They switched to zonal marking at half-time.'},
        {'id': 'w_fb_b1x_07', 'en': 'sending off', 'ar': 'الطرد بالبطاقة الحمراء', 'phonetic': '/ˌsen.dɪŋ ˈɒf/', 'example': 'The sending off changed the whole game.'},
        {'id': 'w_fb_b1x_08', 'en': 'first touch', 'ar': 'اللمسة الأولى', 'phonetic': '/ˌfɜːst ˈtʌtʃ/', 'example': 'His first touch took him past the defender.'},
        {'id': 'w_fb_b1x_09', 'en': 'hold-up play', 'ar': 'الاحتفاظ بالكرة فالهجوم', 'phonetic': '/ˈhəʊld ʌp pleɪ/', 'example': 'The striker is strong in hold-up play.'},
        {'id': 'w_fb_b1x_10', 'en': 'throw-in', 'ar': 'رمية التماس', 'phonetic': '/ˈθrəʊ ɪn/', 'example': 'They scored from a quick throw-in.'},
      ],
      phrases: [
        {'en': 'They pressed high and won the ball in our half.', 'ar': 'ضغطو عالي وربحو الكرة فنص الملعب ديالنا.'},
        {'en': 'The referee gave a second yellow, so it was a sending off.', 'ar': 'الحكم عطاه الصفرة الثانية، إذن كانت بطاقة حمراء.'},
        {'en': 'We defended deep and waited for a counter.', 'ar': 'دافعنا لور وانتظرنا هجمة مرتدة.'},
        {'en': 'He read the through ball before the defender moved.', 'ar': 'قرا الكرة فـالعمق قبل ما يتحرك المدافع.'},
      ],
      dialogue: [
        {'speaker': 'Fan A', 'en': 'Did you see how they pressed in the second half? It was completely different.', 'ar': 'شفتي كيفاش ضغطو فالشوط الثاني؟ تبدل كولشي.'},
        {'speaker': 'Fan B', 'en': 'Yes, the coach moved the winger inside and the full-back pushed higher.', 'ar': 'إيه، المدرب دخل الجناح للوسط والظهير طلع لفوق.'},
        {'speaker': 'Fan A', 'en': 'The through ball for the second goal was perfect. Who played it?', 'ar': 'الكرة فالعمق ديال الهدف الثاني كانت مثالية. شكون لعبها؟'},
        {'speaker': 'Fan B', 'en': 'The number eight, with his first touch. He did not need a second one.', 'ar': 'الرقم تمانية، باللمسة الأولى. ما احتاجش الثانية.'},
        {'speaker': 'Fan A', 'en': 'What did you think of the sending off? I thought it was harsh.', 'ar': 'شنو بان ليك فالطرد؟ أنا شفتو قاسح.'},
        {'speaker': 'Fan B', 'en': 'It was a second yellow, so the referee had no choice under the rules.', 'ar': 'كانت صفرة ثانية، إذن الحكم ما كانش عندو خيار حسب القانون.'},
        {'speaker': 'Fan A', 'en': 'Still, the first yellow was soft. He barely touched him.', 'ar': 'مع داكشي، الصفرة الأولى كانت خفيفة. بالكاد لمسو.'},
        {'speaker': 'Fan B', 'en': 'Maybe, but their man-marking fell apart after that, and we scored twice.', 'ar': 'يمكن، ولكن المراقبة رجل لرجل تفككت من بعد، وحنا ماركيناه جوج مرات.'},
        {'speaker': 'Fan A', 'en': 'Do you think the coach will keep this formation next week?', 'ar': 'واش كتشوف المدرب غادي يبقي على هاد التشكيلة الأسبوع الجاي؟'},
        {'speaker': 'Fan B', 'en': 'He should. The work rate of the midfield is the reason we control games now.', 'ar': 'خاصو. مجهود لاعبي الوسط هو السبب اللي خلانا نتحكمو فالماتشات دابا.'},
      ],
      exercises: [
        {
          'question': 'Which phrase describes a player who runs a lot and helps the team defend?',
          'options': ['A high work rate', 'A soft yellow card', 'A quick throw-in', 'A deep defence'],
          'correctIndex': 0,
          'explanation': 'work rate هو المجهود اللي كيدير اللاعب فالماتش.'
        },
        {
          'question': 'What is a through ball?',
          'options': ['A pass played between defenders for a runner', 'A shot from the corner', 'A pass back to the keeper', 'A throw from the touchline'],
          'correctIndex': 0,
          'explanation': 'through ball هي كرة كتعدى بين المدافعين للاعب اللي كيجري.'
        },
      ],
      usageNotesAr: [
        '"pressing" = الضغط، و"press high" = ضغط عالي.',
        '"sending off" = الطرد، و"booking" = إنذار (بطاقة صفراء).',
        '"off the ball" كتعني بلا كرة، وكتستعمل على التحرك والمراقبة.',
      ],
      commonMistakes: [
        {'wrong': 'The referee gave him a red card of two yellows.', 'right': 'The referee sent him off for a second yellow.', 'whyAr': 'الطرد بجوج صفرات كيتقال "sent off for a second yellow".'},
        {'wrong': 'He has a very high work.', 'right': 'He has a very high work rate.', 'whyAr': 'التعبير كامل هو "work rate".'},
      ],
      coreWordCount: 8,
    ),

    // ==========================================
    // B1 EXTRA — 3. TECH: debugging and code review
    // ==========================================
    const CurriculumLessonData(
      id: 'lsn_tc_b1_2',
      topicKey: 'tech',
      topicNameAr: 'التقنية والبرمجة',
      topicNameEn: 'Technology & Coding',
      lessonNumber: 5,
      cefrLevel: 'B1',
      titleAr: 'إصلاح الأخطاء ومراجعة الكود مع الفريق',
      titleEn: 'Debugging and Code Review with Your Team',
      summaryAr: 'كيفاش توصف خطأ برمجي، تقرا رسالة الخطأ، تطلب مراجعة الكود، وتحل خلاف فالفروع.',
      objectiveAr: 'هدف الدرس: بعد هذا الدرس تقدر تشرح مشكل تقني بالإنجليزية، تسول على مراجعة كود، وتحل خلاف دمج بلا توتر.',
      vocabulary: [
        {'id': 'w_tc_b1x_01', 'en': 'reproduce', 'ar': 'تعاود تخلق نفس الخطأ', 'phonetic': '/ˌriː.prəˈdjuːs/', 'example': 'I can reproduce the crash on my phone every time.'},
        {'id': 'w_tc_b1x_02', 'en': 'stack trace', 'ar': 'أثر الخطأ فالكود', 'phonetic': '/ˈstæk treɪs/', 'example': 'The stack trace points to the login screen.'},
        {'id': 'w_tc_b1x_03', 'en': 'breakpoint', 'ar': 'نقطة توقف للتفحيص', 'phonetic': '/ˈbreɪk.pɔɪnt/', 'example': 'I put a breakpoint inside the loop to watch the value.'},
        {'id': 'w_tc_b1x_04', 'en': 'changelog', 'ar': 'سجل التغييرات', 'phonetic': '/ˈtʃeɪndʒ.lɒɡ/', 'example': 'Add the fix to the changelog before you release.'},
        {'id': 'w_tc_b1x_05', 'en': 'merge conflict', 'ar': 'تعارض فدمج الفروع', 'phonetic': '/mɜːdʒ ˈkɒn.flɪkt/', 'example': 'There is a merge conflict in the settings file.'},
        {'id': 'w_tc_b1x_06', 'en': 'test coverage', 'ar': 'تغطية الاختبارات', 'phonetic': '/test ˈkʌv.ər.ɪdʒ/', 'example': 'Test coverage is low on that screen.'},
        {'id': 'w_tc_b1x_07', 'en': 'unit test', 'ar': 'اختبار وحدة صغيرة', 'phonetic': '/ˈjuː.nɪt test/', 'example': 'Please add a unit test for this case.'},
        {'id': 'w_tc_b1x_08', 'en': 'deploy', 'ar': 'نشر نسخة للاستعمال', 'phonetic': '/dɪˈplɔɪ/', 'example': 'We deploy every Thursday afternoon.'},
        {'id': 'w_tc_b1x_09', 'en': 'timeout', 'ar': 'انتهاء مهلة الطلب', 'phonetic': '/ˈtaɪm.aʊt/', 'example': 'The request hit a timeout after thirty seconds.'},
        {'id': 'w_tc_b1x_10', 'en': 'outage', 'ar': 'توقف الخدمة', 'phonetic': '/ˈaʊ.tɪdʒ/', 'example': 'The outage lasted forty minutes last night.'},
      ],
      phrases: [
        {'en': 'I can reproduce it, but only on an old Android version.', 'ar': 'نقدر نعاود نخلقو، ولكن غير فأندرويد قديم.'},
        {'en': 'Could you take a look at this pull request when you have a minute?', 'ar': 'واش يمكن تشوف هاد طلب الدمج ملي يكون عندك دقيقة؟'},
        {'en': 'The test fails only when the list is empty.', 'ar': 'الاختبار كيفشل غير ملي القائمة خاوية.'},
        {'en': 'I fixed the merge conflict and pushed the branch again.', 'ar': 'صلحت التعارض وعاودت دفعت الفرع.'},
      ],
      dialogue: [
        {'speaker': 'Developer', 'en': 'The app crashes when I open the review screen after a backup restore.', 'ar': 'التطبيق كيطيح ملي كنفتح شاشة المراجعة من بعد ما نسترجع نسخة احتياطية.'},
        {'speaker': 'Teammate', 'en': 'Can you reproduce it with the latest build, or only with the old one?', 'ar': 'واش تقدر تعاودو مع آخر بناء، ولا غير مع القديم؟'},
        {'speaker': 'Developer', 'en': 'It happens on the latest build too, and the stack trace points to the card list.', 'ar': 'كيتوقع حتى فآخر بناء، وأثر الخطأ كيشير لقائمة البطاقات.'},
        {'speaker': 'Teammate', 'en': 'Then the restored cards are probably missing an id. Did you check the payload?', 'ar': 'إذن البطاقات المسترجعة ناقصها شي معرف. واش شفتي المحتوى؟'},
        {'speaker': 'Developer', 'en': 'I set a breakpoint there. The id is null for the old format only.', 'ar': 'حطيت نقطة توقف تما. المعرف خاوي غير فالصيغة القديمة.'},
        {'speaker': 'Teammate', 'en': 'Good catch. Add a unit test for the old format before you fix it.', 'ar': 'ملاحظة مزيانة. زيد اختبار وحدة للصيغة القديمة قبل ما تصلح.'},
        {'speaker': 'Developer', 'en': 'Already done, and the pull request is open with a small migration.', 'ar': 'درت هادشي، وطلب الدمج مفتوح مع ترحيل صغير.'},
        {'speaker': 'Teammate', 'en': 'There is a merge conflict in the backup file. Do you want me to resolve it?', 'ar': 'كاين تعارض فملف النسخ الاحتياطي. واش بغيتي نحلو أنا؟'},
        {'speaker': 'Developer', 'en': 'Please do, and then we can deploy tonight if the review is clean.', 'ar': 'دير هادشي عافاك، ومن بعد نقدر ننشرو هاد الليلة إلا كانت المراجعة نقية.'},
        {'speaker': 'Teammate', 'en': 'Fine by me. The latency on that screen is bad anyway, so it is a good time.', 'ar': 'مزيان عندي. زمن الاستجابة فهاد الشاشة خايب من الأصل، إذن هادي فرصة مزيانة.'},
      ],
      exercises: [
        {
          'question': 'What do you open when your fix is ready for the team to check?',
          'options': ['A pull request', 'An outage', 'A breakpoint', 'A stack trace'],
          'correctIndex': 0,
          'explanation': 'pull request هو طلب الدمج اللي كتراجع فيه الفريق الكود.'
        },
        {
          'question': 'The app takes four seconds to open a screen. What is the problem?',
          'options': ['High latency', 'A merge conflict', 'A unit test', 'A deploy'],
          'correctIndex': 0,
          'explanation': 'latency هي زمن الاستجابة، وأربع ثواني زمن طويل.'
        },
      ],
      usageNotesAr: [
        '"reproduce a bug" = تعاود تخلق الخطأ باش تتأكد منو.',
        '"deploy" فعل، و"deployment" اسم، و"outage" هي توقف الخدمة للمستخدمين.',
        '"merge conflict" كيتحل باليد، ماشي غير بالدفع.',
      ],
      commonMistakes: [
        {'wrong': 'I reproduced the bug on the phone.', 'right': 'I reproduced the bug on my phone.', 'whyAr': 'الاسم فالإنجليزية غالباً كياخد my/your/the، وبلا "the phone" هنا كيبان ناقص.'},
        {'wrong': 'We deployed the app in production yesterday.', 'right': 'We deployed the app to production yesterday.', 'whyAr': 'كنقولو "deploy to production".'},
      ],
      coreWordCount: 8,
    ),

    // ==========================================
    // B1 EXTRA — 4. WORK: meetings that finish with actions
    // ==========================================
    const CurriculumLessonData(
      id: 'lsn_wk_b1_2',
      topicKey: 'work',
      topicNameAr: 'العمل والوظيفة',
      topicNameEn: 'Work & Business',
      lessonNumber: 5,
      cefrLevel: 'B1',
      titleAr: 'اجتماعات كتسالي بقرارات: الاجتماع اليومي، المهام، والمتابعة',
      titleEn: 'Meetings that End with Actions: Agenda, Tasks and Follow-up',
      summaryAr: 'كيفاش تحضر اجتماع، تاخد الكلمة، تسجل المهام، وتتابعها بالإنجليزية بلا ما تضيع الوقت.',
      objectiveAr: 'هدف الدرس: بعد هذا الدرس تقدر تقترح أجندة، تلخص قراراً، وتعطي تحديثاً قصيراً على مهمة بالإنجليزية.',
      vocabulary: [
        {'id': 'w_wk_b1x_01', 'en': 'stand-up', 'ar': 'اجتماع يومي قصير', 'phonetic': '/ˈstænd.ʌp/', 'example': 'We run a fifteen-minute stand-up every morning.'},
        {'id': 'w_wk_b1x_02', 'en': 'action item', 'ar': 'مهمة عملية خرجت من الاجتماع', 'phonetic': '/ˈæk.ʃən ˌaɪ.təm/', 'example': 'Every action item needs an owner and a date.'},
        {'id': 'w_wk_b1x_03', 'en': 'follow up', 'ar': 'يتابع الموضوع من بعد', 'phonetic': '/ˌfɒl.əʊ ˈʌp/', 'example': 'I will follow up with the supplier tomorrow.'},
        {'id': 'w_wk_b1x_04', 'en': 'status update', 'ar': 'تحديث على وضعية المهمة', 'phonetic': '/ˈsteɪ.təs ˈʌp.deɪt/', 'example': 'Give me a short status update on the migration.'},
        {'id': 'w_wk_b1x_05', 'en': 'hand over', 'ar': 'يسلم المهمة لشخص آخر', 'phonetic': '/hænd ˈəʊ.vər/', 'example': 'I will hand over the client file before I travel.'},
        {'id': 'w_wk_b1x_06', 'en': 'brief', 'ar': 'يشرح باختصار قبل البدء', 'phonetic': '/briːf/', 'example': 'Brief the new colleague on the weekly report.'},
        {'id': 'w_wk_b1x_07', 'en': 'recap', 'ar': 'تلخيص سريع لما قيل', 'phonetic': '/ˈriː.kæp/', 'example': 'Let me recap the three decisions we took.'},
        {'id': 'w_wk_b1x_08', 'en': 'take notes', 'ar': 'يسجل الملاحظات', 'phonetic': '/teɪk nəʊts/', 'example': 'Could you take notes and send them after the call?'},
        {'id': 'w_wk_b1x_09', 'en': 'in advance', 'ar': 'مسبقاً', 'phonetic': '/ɪn ədˈvɑːns/', 'example': 'Please send the slides in advance so we can read them.'},
        {'id': 'w_wk_b1x_10', 'en': 'on track', 'ar': 'فالمسار الصحيح (بلا تأخير)', 'phonetic': '/ɒn træk/', 'example': 'The project is still on track for the end of the month.'},
      ],
      phrases: [
        {'en': 'Can we add one point to the agenda?', 'ar': 'واش نقدر نزيد نقطة فجدول الأعمال؟'},
        {'en': 'Just to recap, we agreed on two dates and one owner.', 'ar': 'غير باش نلخص، اتفقنا على جوج تواريخ ومسؤول واحد.'},
        {'en': 'I am on track, but I need the numbers by Thursday.', 'ar': 'أنا فالمسار، ولكن خاصني الأرقام قبل الخميس.'},
        {'en': 'I will follow up by email and copy the team.', 'ar': 'غادي نتابع بالإيميل وننسخ الفريق.'},
      ],
      dialogue: [
        {'speaker': 'Manager', 'en': 'We have thirty minutes, so let us keep to the agenda and start with the delay.', 'ar': 'عندنا تلاتين دقيقة، إذن خلينا فالجدول ونبداو بالتأخير.'},
        {'speaker': 'Colleague', 'en': 'The supplier is two weeks late, but the rest of the order is on track.', 'ar': 'المورد متأخر بجوج أسابيع، ولكن باقي الطلبية فالمسار.'},
        {'speaker': 'Manager', 'en': 'Who owns the follow-up with the supplier, and by when?', 'ar': 'شكون المسؤول على المتابعة مع المورد، وعلى أيمتا؟'},
        {'speaker': 'Colleague', 'en': 'I will follow up today and send a status update on Monday morning.', 'ar': 'غادي نتابع اليوم ونصيفط تحديث الاثنين فالصباح.'},
        {'speaker': 'Manager', 'en': 'Good. Second point: I will be away next week, so I need to hand over the client file.', 'ar': 'مزيان. النقطة الثانية: غادي نغيب الأسبوع الجاي، إذن خاصني نسلم ملف العميل.'},
        {'speaker': 'Colleague', 'en': 'I can take it, but please brief me in advance on the open questions.', 'ar': 'نقدر ناخدو، ولكن عافاك شرحي ليا مسبقاً الأسئلة المفتوحة.'},
        {'speaker': 'Manager', 'en': 'Of course. Could you take notes today and send them to everyone?', 'ar': 'طبعاً. واش تقدر تسجل الملاحظات اليوم وتصيفطهم للجميع؟'},
        {'speaker': 'Colleague', 'en': 'Yes. To recap: the supplier follow-up is mine, and the client file moves to me too.', 'ar': 'إيه. باش نلخص: متابعة المورد ديالي، وملف العميل كيجي عندي حتى هو.'},
        {'speaker': 'Manager', 'en': 'Exactly. Are there any other action items before we close?', 'ar': 'بالضبط. واش كاينين شي مهام أخرى قبل ما نسدو؟'},
        {'speaker': 'Colleague', 'en': 'One: the weekly report needs the new numbers, otherwise it will slip.', 'ar': 'واحدة: التقرير الأسبوعي محتاج الأرقام الجديدة، وإلا غادي يتأخر.'},
        {'speaker': 'Manager', 'en': 'Then that is your second action item, and we meet again on Thursday.', 'ar': 'إذن هادي المهمة الثانية ديالك، وكنتلقاو عاود الخميس.'},
      ],
      exercises: [
        {
          'question': 'What should every action item have?',
          'options': ['An owner and a date', 'A slide and a photo', 'A budget and a signature', 'A meeting and a recap'],
          'correctIndex': 0,
          'explanation': 'action item بلا مسؤول وتاريخ ما كيتنفذش.'
        },
        {
          'question': 'Your work is going well and will finish on time. How do you describe it?',
          'options': ['It is on track', 'It is handed over', 'It is in advance', 'It is briefed'],
          'correctIndex': 0,
          'explanation': 'on track = المهمة فالمسار الصحيح بلا تأخير.'
        },
      ],
      usageNotesAr: [
        '"follow up" فعل، و"follow-up" اسم (بشرطة).',
        '"hand over" كتعني تسليم مهمة أو ملف لشخص آخر.',
        '"in advance" = مسبقاً، وكتجي فآخر الجملة عادة.',
      ],
      commonMistakes: [
        {'wrong': 'I will follow up the client tomorrow.', 'right': 'I will follow up with the client tomorrow.', 'whyAr': 'كنقولو "follow up with" شخص.'},
        {'wrong': 'The project is in track.', 'right': 'The project is on track.', 'whyAr': 'التعبير الثابت هو "on track".'},
      ],
      coreWordCount: 8,
    ),
    // ==========================================
    // B1 EXTRA — 5. STUDY: reading sources and taking notes
    // ==========================================
    const CurriculumLessonData(
      id: 'lsn_st_b1_2',
      topicKey: 'study',
      topicNameAr: 'الدراسة والتعليم',
      topicNameEn: 'Education & Study',
      lessonNumber: 5,
      cefrLevel: 'B1',
      titleAr: 'القراءة بمصادر وكتابة ملاحظات تخدم',
      titleEn: 'Reading Sources and Taking Notes that Work',
      summaryAr: 'كيفاش تقرا نص أكاديمي بسرعة، تخرج الأفكار الرئيسية، وتكتب ملاحظات صالحة للمراجعة.',
      objectiveAr: 'هدف الدرس: بعد هذا الدرس تقدر تقرا مقال بالإنجليزية، تخرج منو ثلاث أفكار رئيسية، وتكتب ملاحظات تقدر تراجع بها.',
      vocabulary: [
        {'id': 'w_st_b1x_01', 'en': 'skim', 'ar': 'يقرا بسرعة للفكرة العامة', 'phonetic': '/skɪm/', 'example': 'Skim the introduction before you read the details.'},
        {'id': 'w_st_b1x_02', 'en': 'scan', 'ar': 'يقلب على معلومة محددة', 'phonetic': '/skæn/', 'example': 'Scan the page for dates and names.'},
        {'id': 'w_st_b1x_03', 'en': 'key point', 'ar': 'الفكرة الأساسية', 'phonetic': '/kiː pɔɪnt/', 'example': 'Each paragraph has one key point.'},
        {'id': 'w_st_b1x_04', 'en': 'mind map', 'ar': 'خريطة ذهنية', 'phonetic': '/ˈmaɪnd mæp/', 'example': 'I made a mind map of the whole chapter.'},
        {'id': 'w_st_b1x_05', 'en': 'revise', 'ar': 'يعاود المراجعة', 'phonetic': '/rɪˈvaɪz/', 'example': 'I revise my notes every Sunday evening.'},
        {'id': 'w_st_b1x_06', 'en': 'look up', 'ar': 'يقلب على كلمة فالقاموس', 'phonetic': '/lʊk ʌp/', 'example': 'Look up the word before you write it in your notes.'},
        {'id': 'w_st_b1x_07', 'en': 'note-taking', 'ar': 'تدوين الملاحظات', 'phonetic': '/ˈnəʊt ˌteɪ.kɪŋ/', 'example': 'Good note-taking saves hours before the exam.'},
        {'id': 'w_st_b1x_08', 'en': 'highlight', 'ar': 'يحدد بالقلم الفسفوري', 'phonetic': '/ˈhaɪ.laɪt/', 'example': 'Do not highlight the whole page, only the key point.'},
        {'id': 'w_st_b1x_09', 'en': 'source', 'ar': 'مصدر المعلومات', 'phonetic': '/sɔːs/', 'example': 'Write the source next to every note you take.'},
        {'id': 'w_st_b1x_10', 'en': 'summary', 'ar': 'ملخص', 'phonetic': '/ˈsʌm.ər.i/', 'example': 'Write a three-line summary of the chapter.'},
      ],
      phrases: [
        {'en': 'I skimmed the article and then read the second part carefully.', 'ar': 'قريت المقال بسرعة ومن بعد قريت الجزء الثاني بشوية.'},
        {'en': 'Can you explain this sentence in your own words?', 'ar': 'واش تقدر تشرح ليا هاد الجملة بكلماتك؟'},
        {'en': 'I cannot find the source of this number.', 'ar': 'ما لقيتش مصدر هاد الرقم.'},
        {'en': 'My notes are too long, so I need an outline.', 'ar': 'الملاحظات ديالي طويلة بزاف، إذن محتاج مخطط.'},
      ],
      dialogue: [
        {'speaker': 'Student', 'en': 'I have to read forty pages tonight and I do not know where to start.', 'ar': 'خاصني نقرا أربعين صفحة هاد الليلة وما عرفتش منين نبدا.'},
        {'speaker': 'Tutor', 'en': 'Start by skimming every heading, then scan for the two or three key points.', 'ar': 'بدا بقراءة العناوين بسرعة، ومن بعد قلب على جوج ولا تلات أفكار أساسية.'},
        {'speaker': 'Student', 'en': 'How do I know which sentence is the key point?', 'ar': 'كيفاش نعرف أشمن جملة هي الفكرة الأساسية؟'},
        {'speaker': 'Tutor', 'en': 'Usually it is the first or the last sentence of the paragraph.', 'ar': 'عادة كتكون أول جملة ولا آخر جملة فالفقرة.'},
        {'speaker': 'Student', 'en': 'And when I find a word I do not understand, should I stop and look it up?', 'ar': 'وملي نلقى كلمة ما فهمتهاش، واش نوقف ونقلب عليها؟'},
        {'speaker': 'Tutor', 'en': 'Not always. If the word repeats, look it up. If not, keep reading for meaning.', 'ar': 'ماشي ديما. إلا تكررت الكلمة قلب عليها. إلا لا، كمل القراءة للمعنى.'},
        {'speaker': 'Student', 'en': 'I see. Should I highlight the text or write a mind map?', 'ar': 'فهمت. واش نحدد فالنص ولا ندير خريطة ذهنية؟'},
        {'speaker': 'Tutor', 'en': 'Highlight only the key point, then build a mind map from those highlights.', 'ar': 'حدد غير الفكرة الأساسية، ومن بعد دير خريطة ذهنية من هاد التحديدات.'},
        {'speaker': 'Student', 'en': 'That sounds better than copying the whole page into my notebook.', 'ar': 'هادشي حسن من ننسخ الصفحة كاملة فالدفتر.'},
        {'speaker': 'Tutor', 'en': 'Much better. And write the source next to each note, so you can revise it later.', 'ar': 'حسن بزاف. واكتب المصدر حدا كل ملاحظة، باش تقدر تراجعها من بعد.'},
      ],
      exercises: [
        {
          'question': 'What do you do when you scan a text?',
          'options': ['Look for a specific piece of information', 'Read every word slowly', 'Copy the whole page', 'Translate it into Arabic'],
          'correctIndex': 0,
          'explanation': 'scan = تقلب على معلومة محددة كالتاريخ أو الاسم.'
        },
        {
          'question': 'Why does the tutor say to write the source next to each note?',
          'options': ['So you can check it and revise later', 'To make the page longer', 'To practise handwriting', 'To avoid highlighting'],
          'correctIndex': 0,
          'explanation': 'المصدر كيخليك ترجع للمعلومة وتتأكد منها فالمراجعة.'
        },
      ],
      usageNotesAr: [
        '"skim" للفكرة العامة، و"scan" لمعلومة محددة.',
        '"revise" فالبريطاني كتعني عاود المراجعة قبل الامتحان، وفالأمريكي "review".',
        '"look up" كتستعمل مع الكلمات فالقاموس، و"look for" = قلب على حاجة ضايعة.',
      ],
      commonMistakes: [
        {'wrong': 'I will look up for the word.', 'right': 'I will look up the word.', 'whyAr': '"look up" ما كتاخدش "for".'},
        {'wrong': 'I revise my lesson for the exam.', 'right': 'I revise for the exam.', 'whyAr': 'كنقولو "revise for an exam".'},
      ],
      coreWordCount: 8,
    ),

    // ==========================================
    // B1 EXTRA — 6. RESTAURANT: ordering for a group
    // ==========================================
    const CurriculumLessonData(
      id: 'lsn_res_b1_2',
      topicKey: 'restaurant',
      topicNameAr: 'المطاعم وتناول الطعام',
      topicNameEn: 'Restaurant & Dining',
      lessonNumber: 5,
      cefrLevel: 'B1',
      titleAr: 'الطلب لمجموعة: أطباق، حساسية، وتقسيم الحساب',
      titleEn: 'Ordering for a Group: Courses, Allergies and Splitting the Bill',
      summaryAr: 'كيفاش تطلب لمجموعة، تسول على المكونات، تتفادى مشكل الحساسية، وتقسم الحساب بلا حرج.',
      objectiveAr: 'هدف الدرس: بعد هذا الدرس تقدر تطلب أطباقاً لمجموعة، تسول على المكونات والحساسية، وتقسم الحساب بالإنجليزية.',
      vocabulary: [
        {'id': 'w_res_b1x_01', 'en': 'starter', 'ar': 'طبق أول (مقبلات)', 'phonetic': '/ˈstɑː.tər/', 'example': 'We shared two starters before the main course.'},
        {'id': 'w_res_b1x_02', 'en': 'portion', 'ar': 'حصة / كمية الطبق', 'phonetic': '/ˈpɔː.ʃən/', 'example': 'The portions are big enough to share.'},
        {'id': 'w_res_b1x_03', 'en': 'set menu', 'ar': 'قائمة ثابتة', 'phonetic': '/set ˈmen.juː/', 'example': 'The set menu includes three courses.'},
        {'id': 'w_res_b1x_04', 'en': 'salad', 'ar': 'سلطة', 'phonetic': '/ˈsæl.əd/', 'example': 'The salad comes with olive oil and lemon.'},
        {'id': 'w_res_b1x_05', 'en': 'intolerance', 'ar': 'عدم تحمل غذائي', 'phonetic': '/ɪnˈtɒl.ər.əns/', 'example': 'She has a lactose intolerance, so no cream in her soup.'},
        {'id': 'w_res_b1x_06', 'en': 'ingredients', 'ar': 'المكونات', 'phonetic': '/ɪnˈɡriː.di.ənts/', 'example': 'The ingredients are listed under every dish.'},
        {'id': 'w_res_b1x_07', 'en': 'house special', 'ar': 'طبق البيت المميز', 'phonetic': '/haʊs ˈspeʃ.əl/', 'example': 'The house special is grilled fish with lemon.'},
        {'id': 'w_res_b1x_08', 'en': 'sparkling water', 'ar': 'ماء غازي', 'phonetic': '/ˈspɑː.klɪŋ ˈwɔː.tər/', 'example': 'A bottle of sparkling water for the table, please.'},
        {'id': 'w_res_b1x_09', 'en': 'share a dish', 'ar': 'يتقاسمو طبق', 'phonetic': '/ʃeər ə dɪʃ/', 'example': 'We usually share a dish when the portions are big.'},
        {'id': 'w_res_b1x_10', 'en': 'tap water', 'ar': 'ماء الحنفية', 'phonetic': '/tæp ˈwɔː.tər/', 'example': 'Could we have tap water instead of bottled?'},
      ],
      phrases: [
        {'en': 'Does this dish contain nuts or dairy?', 'ar': 'واش هاد الطبق فيه الكاوكاو ولا الحليب؟'},
        {'en': 'We would like two starters to share.', 'ar': 'بغينا جوج مقبلات نتقاسموهم.'},
        {'en': 'Could we get the bill split between the four of us?', 'ar': 'واش يمكن تقسمو الحساب بيناتنا حنا الأربعة؟'},
        {'en': 'Is the house special very spicy?', 'ar': 'واش طبق البيت حار بزاف؟'},
      ],
      dialogue: [
        {'speaker': 'Waiter', 'en': 'Are you ready to order, or do you need a few more minutes?', 'ar': 'واش واجدين تطلبو، ولا محتاجين شي دقايق أخرين؟'},
        {'speaker': 'Guest', 'en': 'We are ready, but first: does the soup contain dairy?', 'ar': 'واجدين، ولكن أولا: واش الشوربة فيها الحليب؟'},
        {'speaker': 'Waiter', 'en': 'It does. We can make it without cream if you prefer.', 'ar': 'إيه فيها. نقدر نديروها بلا كريم إلا بغيتي.'},
        {'speaker': 'Guest', 'en': 'That would be perfect. My friend has a lactose intolerance.', 'ar': 'هاداك هو. صاحبي عندو عدم تحمل اللاكتوز.'},
        {'speaker': 'Waiter', 'en': 'Understood. And for the main course, the house special is grilled fish.', 'ar': 'مفهوم. وبالنسبة للطبق الرئيسي، طبق البيت هو الحوت المشوي.'},
        {'speaker': 'Guest', 'en': 'Is it gluten-free? Two of us avoid bread and pasta.', 'ar': 'واش بلا غلوتين؟ جوج منا كيتفاداو الخبز والمعكرونة.'},
        {'speaker': 'Waiter', 'en': 'It is, and the side dish is rice instead of bread. Would you like a starter?', 'ar': 'إيه، والطبق الجانبي هو الروز بلاصة الخبز. واش بغيتو مقبلات؟'},
        {'speaker': 'Guest', 'en': 'Two starters to share, please, and a bottle of sparkling water.', 'ar': 'جوج مقبلات نتقاسموهم عافاك، وقنينة ماء غازي.'},
        {'speaker': 'Waiter', 'en': 'Very good. Anything else before I bring the food?', 'ar': 'مزيان. شي حاجة أخرى قبل ما نجيب الماكلة؟'},
        {'speaker': 'Guest', 'en': 'Just one more napkin, and we will ask for the bill later.', 'ar': 'غير منديل واحد زايد، وغادي نطلبو الحساب من بعد.'},
      ],
      exercises: [
        {
          'question': 'How do you ask about an ingredient that can make someone ill?',
          'options': ['Does this dish contain nuts or dairy?', 'Is this dish expensive?', 'How big is the portion?', 'Is the house special grilled?'],
          'correctIndex': 0,
          'explanation': 'السؤال على المكونات هو الطريقة الصحيحة باش تتفادى الحساسية.'
        },
        {
          'question': 'What is a side dish?',
          'options': ['A small extra dish served with the main course', 'The first dish of the meal', 'The dessert', 'The bill'],
          'correctIndex': 0,
          'explanation': 'side dish هو طبق جانبي كيجي مع الطبق الرئيسي.'
        },
      ],
      usageNotesAr: [
        '"starter" = مقبلات، و"main course" = الطبق الرئيسي، و"dessert" = التحلية.',
        '"dairy" كتجمع الحليب والجبن والزبدة، و"lactose intolerance" هي عدم تحمل سكر الحليب.',
        '"split the bill" ولا "separate bills" ملي كل واحد كيخلص راسو.',
      ],
      commonMistakes: [
        {'wrong': 'I have allergy of nuts.', 'right': 'I am allergic to nuts.', 'whyAr': 'كنقولو "allergic to" ماشي "allergy of".'},
        {'wrong': 'We want share a starter.', 'right': 'We want to share a starter.', 'whyAr': '"want" كتاخد "to" قبل الفعل.'},
      ],
      coreWordCount: 8,
    ),

    // ==========================================
    // B1 EXTRA — 7. HOTEL: problems in the room
    // ==========================================
    const CurriculumLessonData(
      id: 'lsn_ht_b1_2',
      topicKey: 'hotel',
      topicNameAr: 'الفنادق والإقامة',
      topicNameEn: 'Hotel & Accommodation',
      lessonNumber: 5,
      cefrLevel: 'B1',
      titleAr: 'مشاكل الغرفة: البريق، التدفئة، وتغيير الغرفة',
      titleEn: 'Room Problems: Air Conditioning, Hot Water and Changing Rooms',
      summaryAr: 'كيفاش تبلغ على مشكل فالغرفة، تطلب الإصلاح أو غرفة أخرى، وتتفق على وقت الخروج.',
      objectiveAr: 'هدف الدرس: بعد هذا الدرس تقدر تشرح مشكل فالغرفة للاستقبال، تطلب الإصلاح أو تغيير الغرفة، وتطلب وقت خروج متأخر.',
      vocabulary: [
        {'id': 'w_ht_b1x_01', 'en': 'kettle', 'ar': 'بريق الشاي', 'phonetic': '/ˈket.əl/', 'example': 'The kettle in the room does not boil.'},
        {'id': 'w_ht_b1x_02', 'en': 'technician', 'ar': 'تقني', 'phonetic': '/tekˈnɪʃ.ən/', 'example': 'The technician will check the unit this afternoon.'},
        {'id': 'w_ht_b1x_03', 'en': 'extra bed', 'ar': 'سرير إضافي', 'phonetic': '/ˈek.strə bed/', 'example': 'We need an extra bed for our son.'},
        {'id': 'w_ht_b1x_04', 'en': 'towels', 'ar': 'مناشف', 'phonetic': '/ˈtaʊ.əlz/', 'example': 'Could we have two clean towels, please?'},
        {'id': 'w_ht_b1x_05', 'en': 'key card', 'ar': 'بطاقة الغرفة', 'phonetic': '/kiː kɑːd/', 'example': 'The key card stopped working after midnight.'},
        {'id': 'w_ht_b1x_06', 'en': 'noisy', 'ar': 'فيه ضجيج', 'phonetic': '/ˈnɔɪ.zi/', 'example': 'The room next to the lift is very noisy at night.'},
        {'id': 'w_ht_b1x_07', 'en': 'switch rooms', 'ar': 'يبدل الغرفة', 'phonetic': '/swɪtʃ ruːmz/', 'example': 'We had to switch rooms because of the noise.'},
        {'id': 'w_ht_b1x_08', 'en': 'heating', 'ar': 'التدفئة', 'phonetic': '/ˈhiː.tɪŋ/', 'example': 'The heating comes on at six in the evening.'},
        {'id': 'w_ht_b1x_09', 'en': 'fix', 'ar': 'يصلح', 'phonetic': '/fɪks/', 'example': 'Can you fix the shower before tonight?'},
        {'id': 'w_ht_b1x_10', 'en': 'manager on duty', 'ar': 'المسؤول الحاضر', 'phonetic': '/ˈmæn.ɪ.dʒər ɒn ˈdjuː.ti/', 'example': 'I would like to speak to the manager on duty.'},
      ],
      phrases: [
        {'en': 'Sorry to bother you, but the shower is not working.', 'ar': 'سمح ليا على الإزعاج، ولكن الدوش ما كيخدمش.'},
        {'en': 'Could we move to a quieter room?', 'ar': 'واش يمكن ننتقلو لغرفة أهدأ؟'},
        {'en': 'How long will the maintenance take?', 'ar': 'شحال غادي تاخد الصيانة؟'},
        {'en': 'Is there any charge for the extra bed?', 'ar': 'واش كاين شي ثمن على السرير الإضافي؟'},
      ],
      dialogue: [
        {'speaker': 'Guest', 'en': 'Hello, this is room three hundred and two. The air conditioning is not working.', 'ar': 'السلام، هادي الغرفة تلات مية وجوج. التكييف ما كيخدمش.'},
        {'speaker': 'Receptionist', 'en': 'I am very sorry about that. Is the unit making a noise, or is it completely off?', 'ar': 'سمح لينا بزاف. واش الوحدة كتدير صداع، ولا مسدودة بالكامل؟'},
        {'speaker': 'Guest', 'en': 'It is completely off, and the room is very hot tonight.', 'ar': 'مسدودة بالكامل، والغرفة سخونة بزاف هاد الليلة.'},
        {'speaker': 'Receptionist', 'en': 'I will send maintenance up in ten minutes. If they cannot fix it, I will switch rooms for you.', 'ar': 'غادي نصيفط الصيانة ف عشر دقايق. إلا ما قدروش يصلحوها، غادي نبدل ليك الغرفة.'},
        {'speaker': 'Guest', 'en': 'Thank you. Also, the kettle is faulty and there are only two towels.', 'ar': 'شكراً. حتى البريق فيه خلل وكاين غير جوج مناشف.'},
        {'speaker': 'Receptionist', 'en': 'I will send clean towels and a new kettle with the technician.', 'ar': 'غادي نصيفط مناشف نقية وبريق جديد مع التقني.'},
        {'speaker': 'Guest', 'en': 'One more question: is late check-out possible tomorrow?', 'ar': 'سؤال آخر: واش الخروج المتأخر ممكن غدا؟'},
        {'speaker': 'Receptionist', 'en': 'Until one in the afternoon, free of charge, because of the problem tonight.', 'ar': 'حتى لوحدة بعد الزوال، بلا فلوس، بسبب المشكل ديال هاد الليلة.'},
        {'speaker': 'Guest', 'en': 'That is kind, thank you. And could I have an extra bed for my son?', 'ar': 'هادا لطف منكم، شكراً. وواش نقدر ناخد سرير إضافي لولدي؟'},
        {'speaker': 'Receptionist', 'en': 'Of course. The extra bed is fifteen euros per night, and I will add it now.', 'ar': 'طبعاً. السرير الإضافي خمسطاش يورو فالليلة، وغادي نزيدو دابا.'},
      ],
      exercises: [
        {
          'question': 'The shower does not work. What do you ask reception to send?',
          'options': ['Maintenance', 'A napkin', 'A bill', 'An extra towel only'],
          'correctIndex': 0,
          'explanation': 'maintenance هي الفرق اللي كتصلح الأعطال.'
        },
        {
          'question': 'What does late check-out mean?',
          'options': ['Leaving the room later than the usual time', 'Arriving late at the hotel', 'Paying the bill late', 'Sleeping in the lobby'],
          'correctIndex': 0,
          'explanation': 'late check-out = الخروج من الغرفة متأخر على الوقت المعتاد.'
        },
      ],
      usageNotesAr: [
        '"faulty" = فيه خلل تقني، و"broken" = مهرّس.',
        '"switch rooms" = بدل الغرفة، و"move to" كتستعمل حتى هي.',
        '"free of charge" = بلا فلوس، و"on duty" = حاضر فالعمل.',
      ],
      commonMistakes: [
        {'wrong': 'The air conditioning does not works.', 'right': 'The air conditioning does not work.', 'whyAr': 'من بعد "does not" الفعل كيبقى بلا "s".'},
        {'wrong': 'Can you repair me the room?', 'right': 'Can you fix the room for me?', 'whyAr': 'الترتيب الصحيح: fix something for someone.'},
      ],
      coreWordCount: 8,
    ),

    // ==========================================
    // B1 EXTRA — 8. SHOPPING: returns and exchanges
    // ==========================================
    const CurriculumLessonData(
      id: 'lsn_sh_b1_2',
      topicKey: 'shopping',
      topicNameAr: 'التسوق والمتاجر',
      topicNameEn: 'Shopping & Stores',
      lessonNumber: 5,
      cefrLevel: 'B1',
      titleAr: 'الإرجاع والتبديل: منين ترد سلعة بلا مشاكل',
      titleEn: 'Returns and Exchanges: Sending an Item Back',
      summaryAr: 'كيفاش ترجع سلعة، تطلب التبديل ولا رصيد فالمتجر، وتشرح العيب بلا ما تتخانق.',
      objectiveAr: 'هدف الدرس: بعد هذا الدرس تقدر ترجع سلعة بالإنجليزية، تشرح العيب، وتطلب التبديل أو استرجاع الفلوس.',
      vocabulary: [
        {'id': 'w_sh_b1x_01', 'en': 'order number', 'ar': 'رقم الطلبية', 'phonetic': '/ˈɔː.dər ˈnʌm.bər/', 'example': 'Give the order number to the assistant.'},
        {'id': 'w_sh_b1x_02', 'en': 'barcode', 'ar': 'الباركود', 'phonetic': '/ˈbɑː.kəʊd/', 'example': 'Scan the barcode at the till.'},
        {'id': 'w_sh_b1x_03', 'en': 'faulty item', 'ar': 'سلعة فيها عيب', 'phonetic': '/ˈfɔːl.ti ˈaɪ.təm/', 'example': 'A faulty item can be returned at any time.'},
        {'id': 'w_sh_b1x_04', 'en': 'return window', 'ar': 'المدة المسموحة للإرجاع', 'phonetic': '/rɪˈtɜːn ˈwɪn.dəʊ/', 'example': 'The return window is thirty days from the purchase date.'},
        {'id': 'w_sh_b1x_05', 'en': 'original packaging', 'ar': 'التغليف الأصلي', 'phonetic': '/əˈrɪdʒ.ɪ.nəl ˈpæk.ɪ.dʒɪŋ/', 'example': 'Please bring the original packaging with the receipt.'},
        {'id': 'w_sh_b1x_06', 'en': 'serial number', 'ar': 'الرقم التسلسلي', 'phonetic': '/ˈsɪə.ri.əl ˈnʌm.bər/', 'example': 'The serial number is on the back of the device.'},
        {'id': 'w_sh_b1x_07', 'en': 'size up', 'ar': 'ياخد مقاس أكبر', 'phonetic': '/saɪz ʌp/', 'example': 'These shoes are tight, so I will size up.'},
        {'id': 'w_sh_b1x_08', 'en': 'till', 'ar': 'صندوق الأداء', 'phonetic': '/tɪl/', 'example': 'Please pay at the till near the door.'},
        {'id': 'w_sh_b1x_09', 'en': 'returns desk', 'ar': 'مكتب الإرجاع', 'phonetic': '/rɪˈtɜːnz desk/', 'example': 'The returns desk is on the first floor.'},
        {'id': 'w_sh_b1x_10', 'en': 'self-checkout', 'ar': 'الصندوق الذاتي', 'phonetic': '/self ˈtʃek.aʊt/', 'example': 'The self-checkout is quicker on Sunday evenings.'},
      ],
      phrases: [
        {'en': 'I would like to return this, it stopped working after two days.', 'ar': 'بغيت نرجع هادي، حبست الخدمة من بعد جوج أيام.'},
        {'en': 'Do you have this in a larger size?', 'ar': 'واش عندكم هادي بمقاس أكبر؟'},
        {'en': 'Could I have a refund on my card, please?', 'ar': 'واش يمكن ترجعو ليا الفلوس فالبطاقة عافاك؟'},
        {'en': 'I do not have the receipt, but I have the order email.', 'ar': 'ما عنديش الإيصال، ولكن عندي إيميل الطلبية.'},
      ],
      dialogue: [
        {'speaker': 'Customer', 'en': 'Hello, I bought these headphones here last week and the left side is silent.', 'ar': 'السلام، شريت هاد السماعات هنا الأسبوع اللي فات والجهة اليسرى صامتة.'},
        {'speaker': 'Assistant', 'en': 'Do you have the receipt or another proof of purchase with you?', 'ar': 'واش عندك الإيصال ولا شي إثبات شراء آخر معاك؟'},
        {'speaker': 'Customer', 'en': 'I have the order email, and the original packaging is in the bag.', 'ar': 'عندي إيميل الطلبية، والتغليف الأصلي فالشنطة.'},
        {'speaker': 'Assistant', 'en': 'That is fine. The return window is thirty days, so you are still inside it.', 'ar': 'هاداك مزيان. مدة الإرجاع تلاتين يوم، إذن مازال فالمدة.'},
        {'speaker': 'Customer', 'en': 'Great. Can I exchange them for the same model, or do I need a refund?', 'ar': 'مزيان. واش نقدر نبدلهم بنفس الموديل، ولا خاصني استرجاع الفلوس؟'},
        {'speaker': 'Assistant', 'en': 'Either is possible. We have the same model in stock, in black and white.', 'ar': 'بجوج ممكنين. عندنا نفس الموديل فالمخزن، بالكحل وبالبيض.'},
        {'speaker': 'Customer', 'en': 'Then I would prefer an exchange. Are they the same price?', 'ar': 'إذن نفضل التبديل. واش بنفس الثمن؟'},
        {'speaker': 'Assistant', 'en': 'Yes, and I will check the serial number of the new pair with you before you leave.', 'ar': 'إيه، وغادي نشيك معاك الرقم التسلسلي ديال الزوج الجديد قبل ما تمشي.'},
        {'speaker': 'Customer', 'en': 'Perfect. And if the same problem happens again, what should I do?', 'ar': 'مزيان. وإلا تكرر نفس المشكل، شنو ندير؟'},
        {'speaker': 'Assistant', 'en': 'Come back with the receipt and we will offer store credit or a full refund.', 'ar': 'رجع بالإيصال وغادي نعطيوك رصيد فالمتجر ولا استرجاع كامل.'},
      ],
      exercises: [
        {
          'question': 'You lost the receipt. What else can show that you bought the item?',
          'options': ['The order email', 'The fitting room', 'The till number', 'The queue ticket'],
          'correctIndex': 0,
          'explanation': 'إيميل الطلبية كيعتبر إثبات شراء.'
        },
        {
          'question': 'What is store credit?',
          'options': ['Money you can spend in the same shop', 'A discount on one item', 'A free delivery', 'A repair service'],
          'correctIndex': 0,
          'explanation': 'store credit هو رصيد كتصرفه فالمتجر بلاصة الفلوس.'
        },
      ],
      usageNotesAr: [
        '"refund" = ترجع الفلوس، و"exchange" = تبدل السلعة، و"store credit" = رصيد فالمتجر.',
        '"return window" هي المدة المسموحة للإرجاع.',
        '"size up" و"size down" = مقاس أكبر ولا أصغر.',
      ],
      commonMistakes: [
        {'wrong': 'I want to return back this item.', 'right': 'I want to return this item.', 'whyAr': '"return" كافية، و"back" زايدة.'},
        {'wrong': 'I bought it since two days.', 'right': 'I bought it two days ago.', 'whyAr': 'المدة الماضية كتقال "ago" ماشي "since".'},
      ],
      coreWordCount: 8,
    ),
    // ==========================================
    // B1 EXTRA — 9. HEALTH: pharmacy and doctor appointments
    // ==========================================
    const CurriculumLessonData(
      id: 'lsn_hl_b1_2',
      topicKey: 'health',
      topicNameAr: 'الصحة والعيادة',
      topicNameEn: 'Health & Fitness',
      lessonNumber: 5,
      cefrLevel: 'B1',
      titleAr: 'فالصيدلية وعند الطبيب: شرح الأعراض وحجز موعد',
      titleEn: 'At the Pharmacy and the Clinic: Symptoms and Appointments',
      summaryAr: 'كيفاش تحكي على الأعراض بدقة، تسول على الجرعة والأعراض الجانبية، وتحجز موعد عند الطبيب.',
      objectiveAr: 'هدف الدرس: بعد هذا الدرس تقدر تشرح الأعراض للطبيب أو الصيدلي، تسول على الجرعة، وتحجز موعد بالإنجليزية.',
      vocabulary: [
        {'id': 'w_hl_b1x_01', 'en': 'waiting room', 'ar': 'قاعة الانتظار', 'phonetic': '/ˈweɪ.tɪŋ ruːm/', 'example': 'The waiting room was full at nine in the morning.'},
        {'id': 'w_hl_b1x_02', 'en': 'nausea', 'ar': 'غثيان', 'phonetic': '/ˈnɔː.zi.ə/', 'example': 'The tablets gave me nausea for two days.'},
        {'id': 'w_hl_b1x_03', 'en': 'blood test', 'ar': 'تحليل دم', 'phonetic': '/blʌd test/', 'example': 'The blood test came back normal.'},
        {'id': 'w_hl_b1x_04', 'en': 'over the counter', 'ar': 'بلا وصفة طبية', 'phonetic': '/ˌəʊ.və ðə ˈkaʊn.tər/', 'example': 'You can buy this over the counter at any pharmacy.'},
        {'id': 'w_hl_b1x_05', 'en': 'insurance card', 'ar': 'بطاقة التأمين الصحي', 'phonetic': '/ɪnˈʃɔː.rəns kɑːd/', 'example': 'Please show your insurance card at reception.'},
        {'id': 'w_hl_b1x_06', 'en': 'consultation', 'ar': 'استشارة طبية', 'phonetic': '/ˌkɒn.səlˈteɪ.ʃən/', 'example': 'The consultation lasts about fifteen minutes.'},
        {'id': 'w_hl_b1x_07', 'en': 'family doctor', 'ar': 'طبيب الأسرة', 'phonetic': '/ˈfæm.əl.i ˈdɒk.tər/', 'example': 'The family doctor sees patients from nine.'},
        {'id': 'w_hl_b1x_08', 'en': 'dizzy', 'ar': 'دايخ / دوخة', 'phonetic': '/ˈdɪz.i/', 'example': 'I feel dizzy when I stand up quickly.'},
        {'id': 'w_hl_b1x_09', 'en': 'rash', 'ar': 'طفح جلدي', 'phonetic': '/ræʃ/', 'example': 'A red rash appeared on my arm after the injection.'},
        {'id': 'w_hl_b1x_10', 'en': 'pharmacist', 'ar': 'الصيدلي', 'phonetic': '/ˈfɑː.mə.sɪst/', 'example': 'The pharmacist explained how to take the tablets.'},
      ],
      phrases: [
        {'en': 'I have had a sore throat for four days.', 'ar': 'عندي وجع فالحلق من أربع أيام.'},
        {'en': 'How many times a day should I take it?', 'ar': 'شحال من مرة فالنهار خاصني ناخدو؟'},
        {'en': 'I am allergic to penicillin.', 'ar': 'عندي حساسية من البنسلين.'},
        {'en': 'Could I book an appointment for tomorrow afternoon?', 'ar': 'واش نقدر نحجز موعد غدا بعد الزوال؟'},
      ],
      dialogue: [
        {'speaker': 'Pharmacist', 'en': 'Good morning. How can I help you today?', 'ar': 'صباح الخير. كيفاش نقدر نعاونك اليوم؟'},
        {'speaker': 'Patient', 'en': 'I have had a headache and a sore throat since Sunday, and I feel dizzy.', 'ar': 'عندي وجع فالراس والحلق من الأحد، وكنحس بالدوخة.'},
        {'speaker': 'Pharmacist', 'en': 'Do you have a temperature as well, or any cough?', 'ar': 'واش عندك حتى السخانة، ولا كححة؟'},
        {'speaker': 'Patient', 'en': 'No cough, but I measured thirty eight this morning.', 'ar': 'بلا كححة، ولكن قست السخانة فالصباح وكانت تمنية وتلاتين.'},
        {'speaker': 'Pharmacist', 'en': 'Then I suggest a mild painkiller, and plenty of water and rest.', 'ar': 'إذن كنقترح عليك مسكن خفيف، وماء بزاف وراحة.'},
        {'speaker': 'Patient', 'en': 'Is it safe with the tablets I take for blood pressure?', 'ar': 'واش مأمون مع الحبوب اللي كناخد لضغط الدم؟'},
        {'speaker': 'Pharmacist', 'en': 'Yes, but take it at least two hours after the other tablets.', 'ar': 'إيه، ولكن خودو على الأقل جوج سوايع من بعد الحبوب الآخرين.'},
        {'speaker': 'Patient', 'en': 'What is the dosage, and does it have any side effect?', 'ar': 'شنو الجرعة، وواش عندو شي أعراض جانبية؟'},
        {'speaker': 'Pharmacist', 'en': 'One tablet three times a day after meals. It can make you sleepy.', 'ar': 'حبة وحدة تلات مرات فالنهار من بعد الماكلة. يقدر ينعسك.'},
        {'speaker': 'Patient', 'en': 'Should I see a doctor if the fever continues until Thursday?', 'ar': 'واش خاصني نمشي عند الطبيب إلا كملت السخانة حتى الخميس؟'},
        {'speaker': 'Pharmacist', 'en': 'Yes, and ask for a referral if you need a blood test. Bring your insurance card.', 'ar': 'إيه، وسول على إحالة إلا احتجت تحليل دم. جيب بطاقة التأمين ديالك.'},
      ],
      exercises: [
        {
          'question': 'The pharmacist says one tablet three times a day. What is that called?',
          'options': ['The dosage', 'The referral', 'The check-up', 'The side effect'],
          'correctIndex': 0,
          'explanation': 'dosage هي الجرعة: شحال ومن مرة فالنهار.'
        },
        {
          'question': 'What is a medicine that you can buy without a prescription?',
          'options': ['Over the counter', 'A referral', 'An appointment', 'A check-up'],
          'correctIndex': 0,
          'explanation': 'over the counter = بلا وصفة طبية.'
        },
      ],
      usageNotesAr: [
        '"side effect" = عرض جانبي، و"side dish" فالمطعم حاجة أخرى.',
        '"appointment" للموعد مع الطبيب، و"booking" كتستعمل للفندق والتذكرة.',
        '"I have had" كتستعمل مع مدة كملت حتى دابا (since/for).',
      ],
      commonMistakes: [
        {'wrong': 'I have a pain in my head since Sunday.', 'right': 'I have had a headache since Sunday.', 'whyAr': 'مع "since" كنستعملو المضارع التام.'},
        {'wrong': 'I take the medicine two times in the day.', 'right': 'I take the medicine twice a day.', 'whyAr': 'الأدق "twice a day" ماشي "two times in the day".'},
      ],
      coreWordCount: 8,
    ),

    // ==========================================
    // B1 EXTRA — 10. DAILY LIFE: neighbours and repairs
    // ==========================================
    const CurriculumLessonData(
      id: 'lsn_dl_b1_2',
      topicKey: 'daily_life',
      topicNameAr: 'الحياة اليومية',
      topicNameEn: 'Daily Life & Routines',
      lessonNumber: 5,
      cefrLevel: 'B1',
      titleAr: 'الجيران والإصلاحات: كيفاش تهضر بلا مشاكل',
      titleEn: 'Neighbours and Repairs: Talking Without a Fight',
      summaryAr: 'كيفاش تهضر مع الجار على الضجيج، تبلغ المالك على تسرب الماء، وتتفق على الإصلاح.',
      objectiveAr: 'هدف الدرس: بعد هذا الدرس تقدر تهضر مع جارك على الضجيج بلطف، وتبلغ المالك على عطل، وتتفق على وقت الإصلاح.',
      vocabulary: [
        {'id': 'w_dl_b1x_01', 'en': 'neighbour', 'ar': 'الجار', 'phonetic': '/ˈneɪ.bər/', 'example': 'Our neighbour waters the plants when we travel.'},
        {'id': 'w_dl_b1x_02', 'en': 'tenant', 'ar': 'المستأجر', 'phonetic': '/ˈten.ənt/', 'example': 'The tenant pays the rent on the first of the month.'},
        {'id': 'w_dl_b1x_03', 'en': 'rent', 'ar': 'الكراء', 'phonetic': '/rent/', 'example': 'The rent is due on the first of the month.'},
        {'id': 'w_dl_b1x_04', 'en': 'leak', 'ar': 'تسرب ماء', 'phonetic': '/liːk/', 'example': 'There is a leak under the kitchen sink.'},
        {'id': 'w_dl_b1x_05', 'en': 'tap', 'ar': 'الروبيني', 'phonetic': '/tæp/', 'example': 'The tap in the bathroom keeps dripping.'},
        {'id': 'w_dl_b1x_06', 'en': 'noise', 'ar': 'الضجيج', 'phonetic': '/nɔɪz/', 'example': 'The noise from the flat above starts at midnight.'},
        {'id': 'w_dl_b1x_07', 'en': 'quiet hours', 'ar': 'ساعات الهدوء', 'phonetic': '/ˈkwaɪ.ət aʊəz/', 'example': 'Quiet hours in the building start at ten.'},
        {'id': 'w_dl_b1x_08', 'en': 'spare key', 'ar': 'مفتاح احتياطي', 'phonetic': '/speər kiː/', 'example': 'Please leave a spare key with the concierge.'},
        {'id': 'w_dl_b1x_09', 'en': 'bin', 'ar': 'حاوية / سلة الزبل', 'phonetic': '/bɪn/', 'example': 'The bin is collected every Tuesday morning.'},
        {'id': 'w_dl_b1x_10', 'en': 'post', 'ar': 'البريد', 'phonetic': '/pəʊst/', 'example': 'My post was delivered to the wrong flat again.'},
      ],
      phrases: [
        {'en': 'Sorry to knock so late, but the music is very loud.', 'ar': 'سمح ليا على الطرقان هاد الساعة، ولكن الموسيقى عالية بزاف.'},
        {'en': 'The tap has been dripping for two days.', 'ar': 'الروبيني كيقطر من جوج أيام.'},
        {'en': 'Could you ask the landlord to send a plumber?', 'ar': 'واش تقدر تسول المالك يصيفط مصلح السباكة؟'},
        {'en': 'I will leave a spare key with you if that is easier.', 'ar': 'غادي نخلي عندك مفتاح احتياطي إلا كان سهل.'},
      ],
      dialogue: [
        {'speaker': 'Tenant', 'en': 'Hi, sorry to knock so late, but the music from your flat is very loud.', 'ar': 'السلام، سمح ليا على الطرقان هاد الساعة، ولكن الموسيقى من عندك عالية بزاف.'},
        {'speaker': 'Neighbour', 'en': 'I did not realise it carried through the wall. I will turn it down now.', 'ar': 'ما عرفتش بلي كتوصل للحيط. غادي نوطيها دابا.'},
        {'speaker': 'Tenant', 'en': 'Thank you. It is mostly after midnight that it becomes a problem.', 'ar': 'شكراً. غالباً من بعد نص الليل كتولي مشكل.'},
        {'speaker': 'Neighbour', 'en': 'Understood. Quiet hours start at ten, so I will keep it low after that.', 'ar': 'مفهوم. ساعات الهدوء كتبدا فالعشرة، إذن غادي نخليها هادية من بعد.'},
        {'speaker': 'Tenant', 'en': 'I appreciate that. One more thing: do you know who fixes the water leak in the hallway?', 'ar': 'شكراً على التفهم. حاجة أخرى: واش عارف شكون كيصلح تسرب الماء فالكوريدور؟'},
        {'speaker': 'Neighbour', 'en': 'The landlord usually sends a plumber, but you have to call his office.', 'ar': 'المالك عادة كيصيفط مصلح السباكة، ولكن خاصك تعيط للمكتب ديالو.'},
        {'speaker': 'Tenant', 'en': 'I called twice and nobody answered. Do you have his mobile number?', 'ar': 'عيطت جوج مرات وما جاوبني حتى واحد. واش عندك النمرة ديال الموبايل؟'},
        {'speaker': 'Neighbour', 'en': 'I will send it to you. He is slow, so mention the leak in the hallway twice.', 'ar': 'غادي نصيفطها ليك. هو بطيء، إذن عاود ذكر تسرب الماء فالكوريدور مرتين.'},
        {'speaker': 'Tenant', 'en': 'Will do. Can I leave a spare key with you in case he comes while I am at work?', 'ar': 'غادي ندير هادشي. واش نقدر نخلي عندك مفتاح احتياطي إلا جا وهو أنا فالخدمة؟'},
        {'speaker': 'Neighbour', 'en': 'Of course, and I will put your post inside your door if it comes to me.', 'ar': 'طبعاً، وغادي نحط البريد ديالك من الداخل إلا وصل عندي.'},
      ],
      exercises: [
        {
          'question': 'Who is responsible for structural repairs in a rented flat?',
          'options': ['The landlord', 'The neighbour', 'The plumber', 'The concierge'],
          'correctIndex': 0,
          'explanation': 'المالك هو المسؤول على الإصلاحات الكبيرة.'
        },
        {
          'question': 'What are quiet hours?',
          'options': ['Times when the building must be silent', 'Hours when the bins are collected', 'The time the post arrives', 'The landlord office hours'],
          'correctIndex': 0,
          'explanation': 'quiet hours = ساعات الهدوء فالعمارة.'
        },
      ],
      usageNotesAr: [
        '"neighbour" بالبريطاني، و"neighbor" بالأمريكي.',
        '"rent" اسم وفعل: "the rent" و"to rent a flat".',
        '"leak" كتستعمل للماء والغاز، و"drip" للقطرة من الروبيني.',
      ],
      commonMistakes: [
        {'wrong': 'I live in rent.', 'right': 'I rent a flat.', 'whyAr': 'كنقولو "rent a flat" ماشي "live in rent".'},
        {'wrong': 'He is my neighbour of the flat above.', 'right': 'He is my neighbour in the flat above.', 'whyAr': 'كنستعملو "in the flat".'},
      ],
      coreWordCount: 8,
    ),

    // ==========================================
    // B1 EXTRA — 11. TECH: accounts, passwords and scams
    // ==========================================
    const CurriculumLessonData(
      id: 'lsn_tc_b1_3',
      topicKey: 'tech',
      topicNameAr: 'التقنية والبرمجة',
      topicNameEn: 'Technology & Coding',
      lessonNumber: 6,
      cefrLevel: 'B1',
      titleAr: 'حسابات آمنة: رمز الجهاز، التحقق بخطوتين، والنصب',
      titleEn: 'Safe Accounts: Passwords, Two-Factor and Scams',
      summaryAr: 'كيفاش تحمي حسابك، تفعل التحقق بخطوتين، وتعرف رسالة النصب قبل ما تضغط.',
      objectiveAr: 'هدف الدرس: بعد هذا الدرس تقدر تأمن حسابك بالإنجليزية، تفعل التحقق بخطوتين، وتشرح لشي واحد علاش رسالة مشبوهة.',
      vocabulary: [
        {'id': 'w_tc_b1x_11', 'en': 'passcode', 'ar': 'رمز الجهاز', 'phonetic': '/ˈpɑːs.kəʊd/', 'example': 'Use a six-digit passcode on your phone.'},
        {'id': 'w_tc_b1x_12', 'en': 'two-factor authentication', 'ar': 'التحقق بخطوتين', 'phonetic': '/tuː ˈfæk.tər ɔːˌθen.tɪˈkeɪ.ʃən/', 'example': 'Turn on two-factor authentication for your email.'},
        {'id': 'w_tc_b1x_13', 'en': 'phishing', 'ar': 'نصب بالرسائل والروابط', 'phonetic': '/ˈfɪʃ.ɪŋ/', 'example': 'The email looked real, but it was a phishing attempt.'},
        {'id': 'w_tc_b1x_14', 'en': 'scam', 'ar': 'عملية نصب', 'phonetic': '/skæm/', 'example': 'That delivery message was a scam asking for a card.'},
        {'id': 'w_tc_b1x_15', 'en': 'privacy setting', 'ar': 'إعداد الخصوصية', 'phonetic': '/ˈprɪv.ə.si ˈset.ɪŋ/', 'example': 'Check the privacy setting before you post the photo.'},
        {'id': 'w_tc_b1x_16', 'en': 'log out', 'ar': 'يخرج من الحساب', 'phonetic': '/lɒɡ aʊt/', 'example': 'Always log out on a shared computer.'},
        {'id': 'w_tc_b1x_17', 'en': 'sign up', 'ar': 'يسجل حساب جديد', 'phonetic': '/saɪn ʌp/', 'example': 'You need to sign up before you can save your progress.'},
        {'id': 'w_tc_b1x_18', 'en': 'notification', 'ar': 'إشعار', 'phonetic': '/ˌnəʊ.tɪ.fɪˈkeɪ.ʃən/', 'example': 'I turned off the notifications for that app.'},
        {'id': 'w_tc_b1x_19', 'en': 'update', 'ar': 'تحديث', 'phonetic': '/ˈʌp.deɪt/', 'example': 'Install the update, because it fixes a security hole.'},
        {'id': 'w_tc_b1x_20', 'en': 'restore', 'ar': 'يسترجع البيانات', 'phonetic': '/rɪˈstɔː/', 'example': 'Restore the file from the cloud if the phone is lost.'},
      ],
      phrases: [
        {'en': 'Never send your password by email.', 'ar': 'عمرك ما تصيفط كلمة السر بالإيميل.'},
        {'en': 'This link looks strange, so I will not open it.', 'ar': 'هاد الرابط كيبان غريب، إذن ما غاديش نحلو.'},
        {'en': 'How do I turn on two-factor authentication?', 'ar': 'كيفاش نشعل التحقق بخطوتين؟'},
        {'en': 'I changed my password after the message arrived.', 'ar': 'بدلت كلمة السر من بعد ما وصلت الرسالة.'},
      ],
      dialogue: [
        {'speaker': 'Friend A', 'en': 'I got a message saying my parcel is blocked and I must pay two euros.', 'ar': 'وصلتني رسالة كتقول بلي الكولي محبوس وخاصني نخلص جوج يورو.'},
        {'speaker': 'Friend B', 'en': 'That is a scam. Real delivery companies do not ask for a card by text.', 'ar': 'هادا نصب. شركات التوصيل الحقيقية ما كتطلبش بطاقة بالرسالة.'},
        {'speaker': 'Friend A', 'en': 'It had the right logo, so I almost clicked the link.', 'ar': 'كان فيها الشعار الصحيح، إذن تقريباً كليت الرابط.'},
        {'speaker': 'Friend B', 'en': 'Phishing pages copy the logo in five minutes. Look at the address instead.', 'ar': 'صفحات النصب كتنسخ الشعار ف خمس دقايق. شوف العنوان بلاصة.'},
        {'speaker': 'Friend A', 'en': 'I did not enter anything, but I opened the page. Is that a problem?', 'ar': 'ما دخلت حتى حاجة، ولكن حلّيت الصفحة. واش هادا مشكل؟'},
        {'speaker': 'Friend B', 'en': 'Only if you typed a password. Still, change it and turn on two-factor authentication.', 'ar': 'غير إلا كتبت كلمة السر. مع داكشي، بدلها وشعل التحقق بخطوتين.'},
        {'speaker': 'Friend A', 'en': 'Where do I find that setting in my account?', 'ar': 'فين نلقى هاد الإعداد فالحساب ديالي؟'},
        {'speaker': 'Friend B', 'en': 'Under security, then sign-in. It takes about two minutes.', 'ar': 'تحت الأمان، ومن بعد تسجيل الدخول. كتاخد شي جوج دقايق.'},
        {'speaker': 'Friend A', 'en': 'And should I delete the message or report it?', 'ar': 'وخاصني نمسح الرسالة ولا نبلغ عليها؟'},
        {'speaker': 'Friend B', 'en': 'Report it as spam, then delete it. And keep a backup of your codes somewhere safe.', 'ar': 'بلغ عليها كسبام، ومن بعد امسحها. وحافظ على نسخة احتياطية من الأكواد فبلاصة آمنة.'},
      ],
      exercises: [
        {
          'question': 'What stops someone from using your password even if they steal it?',
          'options': ['Two-factor authentication', 'A longer notification', 'A privacy setting', 'A backup'],
          'correctIndex': 0,
          'explanation': 'التحقق بخطوتين كيطلب رمز إضافي، إذن كلمة السر وحدها ما كافيةش.'
        },
        {
          'question': 'What is phishing?',
          'options': ['A fake message that tries to steal your details', 'A software update', 'A privacy setting', 'A type of backup'],
          'correctIndex': 0,
          'explanation': 'phishing هو نصب برسائل وروابط كتشبه الحقيقية.'
        },
      ],
      usageNotesAr: [
        '"log in" = تدخل، و"log out" = تخرج من الحساب.',
        '"sign up" = تسجل حساب جديد، و"sign in" = تدخل لحساب موجود.',
        '"scam" اسم، و"to scam someone" فعل.',
      ],
      commonMistakes: [
        {'wrong': 'I logged in out of my account.', 'right': 'I logged out of my account.', 'whyAr': '"log out" هي الصحيحة للخروج.'},
        {'wrong': 'I signed up my account yesterday.', 'right': 'I signed up for an account yesterday.', 'whyAr': 'كنقولو "sign up for an account".'},
      ],
      coreWordCount: 8,
    ),
    // ==========================================
    // B1 EXTRA — 12. RESTAURANT: takeaway and delivery
    // ==========================================
    const CurriculumLessonData(
      id: 'lsn_res_b1_3',
      topicKey: 'restaurant',
      topicNameAr: 'المطاعم وتناول الطعام',
      topicNameEn: 'Restaurant & Dining',
      lessonNumber: 6,
      cefrLevel: 'B1',
      titleAr: 'الطلب للتوصيل أو الاستلام: مشاكل الطلبية',
      titleEn: 'Takeaway and Delivery: When the Order Goes Wrong',
      summaryAr: 'كيفاش تطلب أونلاين، تتبع الطلبية، وتتكلم مع المطعم ملي ينقص شي حاجة.',
      objectiveAr: 'هدف الدرس: بعد هذا الدرس تقدر تطلب ماكلة للتوصيل أو الاستلام بالإنجليزية، وتتفق على حل ملي ينقص شي حاجة فالطلبية.',
      vocabulary: [
        {'id': 'w_res_b1x_11', 'en': 'delivery fee', 'ar': 'مصاريف التوصيل', 'phonetic': '/dɪˈlɪv.ər.i fiː/', 'example': 'The delivery fee is free over twenty euros.'},
        {'id': 'w_res_b1x_12', 'en': 'order online', 'ar': 'يطلب أونلاين', 'phonetic': '/ˈɔː.dər ˌɒnˈlaɪn/', 'example': 'You can order online until eleven at night.'},
        {'id': 'w_res_b1x_13', 'en': 'collection', 'ar': 'الاستلام من المطعم', 'phonetic': '/kəˈlek.ʃən/', 'example': 'Collection is ready in fifteen minutes.'},
        {'id': 'w_res_b1x_14', 'en': 'estimated time', 'ar': 'الوقت المتوقع', 'phonetic': '/ˈes.tɪ.meɪ.tɪd taɪm/', 'example': 'The estimated time for delivery is forty minutes.'},
        {'id': 'w_res_b1x_15', 'en': 'missing item', 'ar': 'حاجة ناقصة فالطلبية', 'phonetic': '/ˈmɪs.ɪŋ ˈaɪ.təm/', 'example': 'There is a missing item in my order.'},
        {'id': 'w_res_b1x_16', 'en': 'scooter', 'ar': 'سكوتر التوصيل', 'phonetic': '/ˈskuː.tər/', 'example': 'The scooter rider called from the gate.'},
        {'id': 'w_res_b1x_17', 'en': 'packaging', 'ar': 'التغليف', 'phonetic': '/ˈpæk.ɪ.dʒɪŋ/', 'example': 'The packaging kept the food warm.'},
        {'id': 'w_res_b1x_18', 'en': 'reorder', 'ar': 'يعاود يطلب نفس الشي', 'phonetic': '/ˌriːˈɔː.dər/', 'example': 'I reorder the same dish every Friday.'},
      ],
      phrases: [
        {'en': 'I ordered twenty minutes ago and the app still says preparing.', 'ar': 'طلبت من عشرين دقيقة والتطبيق مازال كيقول كيتوجد.'},
        {'en': 'One item is missing from the bag.', 'ar': 'حاجة وحدة ناقصة من الشنطة.'},
        {'en': 'Can I collect it instead of waiting for delivery?', 'ar': 'واش نقدر نجي ناخدو بلاصة ما نتسنى التوصيل؟'},
        {'en': 'Could you send the missing dish with the next driver?', 'ar': 'واش تقدر تصيفط الطبق الناقص مع السواق الجاي؟'},
      ],
      dialogue: [
        {'speaker': 'Customer', 'en': 'Hello, I ordered two dishes and a salad twenty minutes ago.', 'ar': 'السلام، طلبت جوج أطباق وسلطة من عشرين دقيقة.'},
        {'speaker': 'Restaurant', 'en': 'Let me check the order. The kitchen is finishing it now.', 'ar': 'خليني نشوف الطلبية. المطبخ كيساليها دابا.'},
        {'speaker': 'Customer', 'en': 'The app said the estimated time was thirty minutes. Is that still right?', 'ar': 'التطبيق قال الوقت المتوقع تلاتين دقيقة. واش مازال هكاك؟'},
        {'speaker': 'Restaurant', 'en': 'It is closer to forty tonight because we are very busy.', 'ar': 'قريب من أربعين هاد الليلة حيت حنا مشغولين بزاف.'},
        {'speaker': 'Customer', 'en': 'Then I would rather collect it. Is collection possible now?', 'ar': 'إذن نفضل نجي ناخدو. واش الاستلام ممكن دابا؟'},
        {'speaker': 'Restaurant', 'en': 'Of course, and I will remove the delivery fee from the bill.', 'ar': 'طبعاً، وغادي نحيد مصاريف التوصيل من الحساب.'},
        {'speaker': 'Customer', 'en': 'Thank you. Also, last week there was a missing item in my order.', 'ar': 'شكراً. حتى الأسبوع اللي فات كانت حاجة ناقصة فالطلبية ديالي.'},
        {'speaker': 'Restaurant', 'en': 'I am sorry about that. Did you call us on the same evening?', 'ar': 'سمح لينا على هادشي. واش عيطتي لينا نفس الليلة؟'},
        {'speaker': 'Customer', 'en': 'I did, and the driver came back with the dish, so it was fine.', 'ar': 'إيه، والسواق رجع بالطبق، إذن كان مزيان.'},
        {'speaker': 'Restaurant', 'en': 'Good. Your order is ready in ten minutes, and the packaging will keep it warm.', 'ar': 'مزيان. الطلبية غادي تكون واجدة ف عشر دقايق، والتغليف غادي يخليها سخونة.'},
        {'speaker': 'Customer', 'en': 'Perfect. I will reorder the same thing next week, it was excellent.', 'ar': 'مزيان. غادي نعاود نطلب نفس الحاجة الأسبوع الجاي، كانت ممتازة.'},
      ],
      exercises: [
        {
          'question': 'What do you call the money added for bringing the food to your door?',
          'options': ['The delivery fee', 'The collection', 'The packaging', 'The estimated time'],
          'correctIndex': 0,
          'explanation': 'delivery fee هي مصاريف التوصيل.'
        },
        {
          'question': 'The bag arrived without the drink you paid for. What is it?',
          'options': ['A missing item', 'A reorder', 'A driver', 'A collection'],
          'correctIndex': 0,
          'explanation': 'missing item = حاجة ناقصة فالطلبية.'
        },
      ],
      usageNotesAr: [
        '"takeaway" بالبريطاني و"takeout" بالأمريكي، و"collection" هي الاستلام من المحل.',
        '"delivery" هي التوصيل، و"delivery fee" مصاريفو.',
        '"reorder" كتعني تعاود نفس الطلبية.',
      ],
      commonMistakes: [
        {'wrong': 'I command a pizza yesterday.', 'right': 'I ordered a pizza yesterday.', 'whyAr': 'فالمطعم كنقولو "order" ماشي "command".'},
        {'wrong': 'The delivery is free of charge fee.', 'right': 'The delivery is free.', 'whyAr': '"free" كافية، بلا "fee" زايدة.'},
      ],
      coreWordCount: 6,
    ),

    // ==========================================
    // B1 EXTRA — 13. HOTEL: late arrival and early check-in
    // ==========================================
    const CurriculumLessonData(
      id: 'lsn_ht_b1_3',
      topicKey: 'hotel',
      topicNameAr: 'الفنادق والإقامة',
      topicNameEn: 'Hotel & Accommodation',
      lessonNumber: 7,
      cefrLevel: 'B1',
      titleAr: 'الوصول متأخر والخروج بكري: تنظيم الوقت مع الفندق',
      titleEn: 'Late Arrival and Early Check-in: Planning Your Times',
      summaryAr: 'كيفاش تخبر الفندق بوصولك المتأخر، تسول على دخول بكري، وتخلي الحقيبة عندهم.',
      objectiveAr: 'هدف الدرس: بعد هذا الدرس تقدر تنظم مع الفندق وصولك المتأخر أو دخولك البكري، وتسول على تخزين الحقائب.',
      vocabulary: [
        {'id': 'w_ht_b1x_11', 'en': 'late arrival', 'ar': 'وصول متأخر', 'phonetic': '/leɪt əˈraɪ.vəl/', 'example': 'I sent an email about my late arrival at midnight.'},
        {'id': 'w_ht_b1x_12', 'en': 'early check-in', 'ar': 'دخول بكري للغرفة', 'phonetic': '/ˈɜː.li ˈtʃek ɪn/', 'example': 'Early check-in is possible from eleven in the morning.'},
        {'id': 'w_ht_b1x_13', 'en': 'reservation number', 'ar': 'رقم الحجز', 'phonetic': '/ˌrez.əˈveɪ.ʃən ˈnʌm.bər/', 'example': 'Give the receptionist your reservation number.'},
        {'id': 'w_ht_b1x_14', 'en': 'ID card', 'ar': 'بطاقة الهوية', 'phonetic': '/ˌaɪˈdiː kɑːd/', 'example': 'They asked for my passport and my ID card.'},
        {'id': 'w_ht_b1x_15', 'en': 'bag drop', 'ar': 'نقطة تسليم الشنط', 'phonetic': '/bæɡ drɒp/', 'example': 'The bag drop is next to reception.'},
        {'id': 'w_ht_b1x_16', 'en': 'breakfast included', 'ar': 'الفطور داخل فالثمن', 'phonetic': '/ˈbrek.fəst ɪnˈkluː.dɪd/', 'example': 'Breakfast included in the rate until ten thirty.'},
        {'id': 'w_ht_b1x_17', 'en': 'quiet room', 'ar': 'غرفة هادية', 'phonetic': '/ˈkwaɪ.ət ruːm/', 'example': 'Could you give me a quiet room away from the street?'},
        {'id': 'w_ht_b1x_18', 'en': 'taxi booking', 'ar': 'حجز طاكسي', 'phonetic': '/ˈtæk.si ˈbʊk.ɪŋ/', 'example': 'The taxi booking is for five in the morning.'},
      ],
      phrases: [
        {'en': 'My train arrives after midnight, will the reception stay open?', 'ar': 'التران كيوصل من بعد نص الليل، واش الاستقبال غادي يبقى مفتوح؟'},
        {'en': 'Is there any chance of an early check-in?', 'ar': 'واش كاين شي احتمال ندخل بكري للغرفة؟'},
        {'en': 'Could you keep our bags until the afternoon?', 'ar': 'واش تقدر تخلي لينا الشنط حتى بعد الزوال؟'},
        {'en': 'A quiet room on a high floor would be perfect.', 'ar': 'غرفة هادية فطابق عالي غادي تكون مثالية.'},
      ],
      dialogue: [
        {'speaker': 'Guest', 'en': 'Hello, I have a reservation for tonight but my train arrives at half past midnight.', 'ar': 'السلام، عندي حجز لهاد الليلة ولكن التران ديالي كيوصل فنص الليل ونص.'},
        {'speaker': 'Receptionist', 'en': 'That is fine. Reception is open all night, and I will mark your late arrival.', 'ar': 'هاداك مزيان. الاستقبال مفتوح طول الليل، وغادي نسجل وصولك المتأخر.'},
        {'speaker': 'Guest', 'en': 'Thank you. Can you confirm the reservation number you have?', 'ar': 'شكراً. واش تقدر تأكد رقم الحجز اللي عندكم؟'},
        {'speaker': 'Receptionist', 'en': 'I have four one seven two, under the name in your email.', 'ar': 'عندي أربعة واحد سبعة جوج، بالاسم اللي فالإيميل ديالك.'},
        {'speaker': 'Guest', 'en': 'That is correct. And is breakfast included in the rate?', 'ar': 'هاداك صحيح. وواش الفطور داخل فالثمن؟'},
        {'speaker': 'Receptionist', 'en': 'Breakfast included from seven until ten thirty, and we can prepare a box if you leave early.', 'ar': 'الفطور داخل من سبعة حتى عشر ونص، ونقدر نحضرو ليك علبة إلا خرجتي بكري.'},
        {'speaker': 'Guest', 'en': 'We leave at six, so a box would help. Could you also book a taxi?', 'ar': 'كنخرجو ف ستة، إذن العلبة غادي تعاون. واش تقدر تحجز لينا طاكسي حتى هو؟'},
        {'speaker': 'Receptionist', 'en': 'The taxi booking is noted for quarter to six. Do you need luggage storage after that?', 'ar': 'حجز الطاكسي مسجل على السادسة إلا ربع. واش محتاج تخزين الحقائب من بعد؟'},
        {'speaker': 'Guest', 'en': 'No, we take everything with us. Is early check-in possible tomorrow instead?', 'ar': 'لا، كناخدو كولشي معانا. واش الدخول البكري ممكن غدا بلاصة هادشي؟'},
        {'speaker': 'Receptionist', 'en': 'Tomorrow yes, from eleven, if the room is ready and you bring your ID card.', 'ar': 'غدا إيه، من الحداش، إلا كانت الغرفة واجدة وجبتي بطاقة الهوية.'},
        {'speaker': 'Guest', 'en': 'Great, and one last thing: we would prefer a quiet room on a high floor.', 'ar': 'مزيان، وحاجة أخيرة: كنفضل غرفة هادية فطابق عالي.'},
      ],
      exercises: [
        {
          'question': 'You arrive at the hotel at 1 a.m. What did you arrange?',
          'options': ['A late arrival', 'An early check-in', 'A taxi booking', 'Luggage storage'],
          'correctIndex': 0,
          'explanation': 'late arrival = وصول متأخر، وخاصك تخبر الفندق بيه.'
        },
        {
          'question': 'You check out at 11 a.m. but your flight is at night. What do you need?',
          'options': ['Luggage storage', 'A quiet room', 'A reservation number', 'Breakfast included'],
          'correctIndex': 0,
          'explanation': 'luggage storage كتخليك تخلي الشنط من بعد الخروج.'
        },
      ],
      usageNotesAr: [
        '"check-in" هو الدخول، و"check-out" هو الخروج من الغرفة.',
        '"late arrival" كتقال للفندق قبل ما توصل، ماشي ملي كتوصل.',
        '"breakfast included" كتعني الفطور داخل فالثمن.',
      ],
      commonMistakes: [
        {'wrong': 'I will arrive in the midnight.', 'right': 'I will arrive at midnight.', 'whyAr': 'كنقولو "at midnight" بلا "the".'},
        {'wrong': 'Can I do check-in early?', 'right': 'Can I check in early?', 'whyAr': 'الفعل هو "check in" ماشي "do check-in".'},
      ],
      coreWordCount: 6,
    ),

    // ==========================================
    // B1 EXTRA — 14. SHOPPING: sales, sizes and stock
    // ==========================================
    const CurriculumLessonData(
      id: 'lsn_sh_b1_3',
      topicKey: 'shopping',
      topicNameAr: 'التسوق والمتاجر',
      topicNameEn: 'Shopping & Stores',
      lessonNumber: 7,
      cefrLevel: 'B1',
      titleAr: 'التخفيضات والمقاسات: كيفاش تشري بلا ما تغلط',
      titleEn: 'Sales, Sizes and Stock: Buying Without Mistakes',
      summaryAr: 'كيفاش تسول على المقاس، تعرف واش السلعة كاينة، وتستعمل التخفيضات والاستلام من المحل.',
      objectiveAr: 'هدف الدرس: بعد هذا الدرس تقدر تسول على المقاس والتوفر، وتستعمل التخفيضات والاستلام من المحل بالإنجليزية.',
      vocabulary: [
        {'id': 'w_sh_b1x_11', 'en': 'flash sale', 'ar': 'تخفيضات خاطفة', 'phonetic': '/flæʃ seɪl/', 'example': 'The flash sale lasts only six hours.'},
        {'id': 'w_sh_b1x_12', 'en': 'size chart', 'ar': 'جدول المقاسات', 'phonetic': '/saɪz tʃɑːt/', 'example': 'Check the size chart before you order online.'},
        {'id': 'w_sh_b1x_13', 'en': 'limited edition', 'ar': 'إصدار محدود', 'phonetic': '/ˈlɪm.ɪ.tɪd ɪˈdɪʃ.ən/', 'example': 'This colour is a limited edition.'},
        {'id': 'w_sh_b1x_14', 'en': 'best seller', 'ar': 'الأكثر مبيعاً', 'phonetic': '/ˌbest ˈsel.ər/', 'example': 'The best seller is the black jacket.'},
        {'id': 'w_sh_b1x_15', 'en': 'back in stock', 'ar': 'رجع للمخزن', 'phonetic': '/bæk ɪn stɒk/', 'example': 'The shoes are back in stock in size forty two.'},
        {'id': 'w_sh_b1x_16', 'en': 'click and collect', 'ar': 'اطلب أونلاين واستلم من المحل', 'phonetic': '/ˌklɪk ən kəˈlekt/', 'example': 'Click and collect is ready in two hours.'},
        {'id': 'w_sh_b1x_17', 'en': 'delivery slot', 'ar': 'وقت التوصيل المختار', 'phonetic': '/dɪˈlɪv.ər.i slɒt/', 'example': 'The first delivery slot is between nine and eleven.'},
        {'id': 'w_sh_b1x_18', 'en': 'return label', 'ar': 'ملصق الإرجاع', 'phonetic': '/rɪˈtɜːn ˈleɪ.bəl/', 'example': 'Print the return label and put it on the box.'},
      ],
      phrases: [
        {'en': 'Do you have this in a medium?', 'ar': 'واش عندكم هادي بمقاس متوسط؟'},
        {'en': 'Is the blue one still available in the sale?', 'ar': 'واش الأزرق مازال كاين فالتخفيضات؟'},
        {'en': 'I would rather use click and collect than wait for delivery.', 'ar': 'نفضل نستعمل الاستلام من المحل بدل ما نتسنى التوصيل.'},
        {'en': 'Could you check the size chart for me?', 'ar': 'واش تقدر تشوف ليا جدول المقاسات؟'},
      ],
      dialogue: [
        {'speaker': 'Customer', 'en': 'I saw this jacket online and it is a best seller, but the size is unclear.', 'ar': 'شفت هاد الجاكيط أونلاين وهو الأكثر مبيعاً، ولكن المقاس ماشي واضح.'},
        {'speaker': 'Assistant', 'en': 'The size chart on the page is accurate, and the fit is normal.', 'ar': 'جدول المقاسات فالموقع دقيق، والمقاس عادي.'},
        {'speaker': 'Customer', 'en': 'Do you have it here in medium, or only online?', 'ar': 'واش عندكم هنا بمقاس متوسط، ولا غير أونلاين؟'},
        {'speaker': 'Assistant', 'en': 'Medium is out of stock in the shop, but it is back in stock online on Monday.', 'ar': 'المتوسط ما بقاش فالمحل، ولكن كيرجع للمخزن أونلاين نهار الاثنين.'},
        {'speaker': 'Customer', 'en': 'Is the price in the sale the same online and in the shop?', 'ar': 'الثمن فالتخفيضات هو هو أونلاين وفالمحل؟'},
        {'speaker': 'Assistant', 'en': 'It is, and the sale ends on Sunday evening.', 'ar': 'إيه، والتخفيضات كتسالي الأحد فالليل.'},
        {'speaker': 'Customer', 'en': 'Then I will order it online with click and collect. Is that faster?', 'ar': 'إذن غادي نطلبو أونلاين مع الاستلام من المحل. واش هادشي أسرع؟'},
        {'speaker': 'Assistant', 'en': 'Much faster. Click and collect is ready in two hours, delivery takes two days.', 'ar': 'أسرع بزاف. الاستلام من المحل كيكون واجد ف جوج سوايع، والتوصيل كياخد جوج أيام.'},
        {'speaker': 'Customer', 'en': 'Can I choose a delivery slot if I change my mind?', 'ar': 'واش نقدر نختار وقت التوصيل إلا بدلت رأيي؟'},
        {'speaker': 'Assistant', 'en': 'Yes, any delivery slot after tomorrow. And if it does not fit, use the return label inside the box.', 'ar': 'إيه، أي وقت توصيل من بعد غدا. وإلا ما جاكش، استعمل ملصق الإرجاع اللي داخل العلبة.'},
        {'speaker': 'Customer', 'en': 'Is the limited edition colour also in medium?', 'ar': 'واش اللون ديال الإصدار المحدود كاين حتى هو بالمقاس المتوسط؟'},
      ],
      exercises: [
        {
          'question': 'You order online and pick the item up at the shop. What is that called?',
          'options': ['Click and collect', 'A delivery slot', 'A return label', 'A size chart'],
          'correctIndex': 0,
          'explanation': 'click and collect = تطلب أونلاين وتستلم من المحل.'
        },
        {
          'question': 'The item was sold out and now it is available again. What is it?',
          'options': ['Back in stock', 'A best seller', 'A limited edition', 'On sale'],
          'correctIndex': 0,
          'explanation': 'back in stock = رجع للمخزن.'
        },
      ],
      usageNotesAr: [
        '"sale" كتعني تخفيضات، و"on sale" = كاين فالتخفيضات.',
        '"size chart" هي جدول المقاسات، و"fit" هي كيفاش كيجي اللباس.',
        '"delivery slot" هو الوقت اللي كتختار للتوصيل.',
      ],
      commonMistakes: [
        {'wrong': 'Do you have this in medium size number?', 'right': 'Do you have this in a medium?', 'whyAr': 'كنقولو "in a medium" بلا "size number".'},
        {'wrong': 'The jacket is in sale.', 'right': 'The jacket is on sale.', 'whyAr': 'التعبير هو "on sale".'},
      ],
      coreWordCount: 6,
    ),

    // ==========================================
    // B1 EXTRA — 15. HEALTH: sleep, stress and habits
    // ==========================================
    const CurriculumLessonData(
      id: 'lsn_hl_b1_3',
      topicKey: 'health',
      topicNameAr: 'الصحة والعيادة',
      topicNameEn: 'Health & Fitness',
      lessonNumber: 7,
      cefrLevel: 'B1',
      titleAr: 'النوم والتوتر: عادات صحية بالكلام',
      titleEn: 'Sleep, Stress and Habits: Talking About How You Feel',
      summaryAr: 'كيفاش تحكي على النوم والتوتر والعادات اليومية، وتسول على نصائح بسيطة من الطبيب.',
      objectiveAr: 'هدف الدرس: بعد هذا الدرس تقدر تحكي على النوم والتوتر بالإنجليزية، وتشرح العادات اللي بغيتي تبدل.',
      vocabulary: [
        {'id': 'w_hl_b1x_11', 'en': 'insomnia', 'ar': 'الأرق (صعوبة النوم)', 'phonetic': '/ɪnˈsɒm.ni.ə/', 'example': 'The stress at work gave him insomnia.'},
        {'id': 'w_hl_b1x_12', 'en': 'stress', 'ar': 'التوتر والضغط النفسي', 'phonetic': '/stres/', 'example': 'Too much stress affects your sleep.'},
        {'id': 'w_hl_b1x_13', 'en': 'screen time', 'ar': 'الوقت فالشاشة', 'phonetic': '/skriːn taɪm/', 'example': 'Reduce your screen time before bed.'},
        {'id': 'w_hl_b1x_14', 'en': 'caffeine', 'ar': 'الكافيين', 'phonetic': '/ˈkæf.iːn/', 'example': 'Caffeine after four in the afternoon keeps me awake.'},
        {'id': 'w_hl_b1x_15', 'en': 'water intake', 'ar': 'كمية الماء فاليوم', 'phonetic': '/ˈwɔː.tər ˈɪn.teɪk/', 'example': 'Keep your water intake steady during the day.'},
        {'id': 'w_hl_b1x_16', 'en': 'bedtime routine', 'ar': 'روتين قبل النوم', 'phonetic': '/ˈbed.taɪm ruːˈtiːn/', 'example': 'A calm bedtime routine helps you fall asleep faster.'},
        {'id': 'w_hl_b1x_17', 'en': 'stretch', 'ar': 'يتمدد', 'phonetic': '/stretʃ/', 'example': 'Stretch your back for five minutes every hour.'},
        {'id': 'w_hl_b1x_18', 'en': 'meal plan', 'ar': 'خطة الأكل فالأسبوع', 'phonetic': '/miːl plæn/', 'example': 'A simple meal plan is easier than counting calories.'},
      ],
      phrases: [
        {'en': 'I fall asleep late and wake up tired.', 'ar': 'كنعس بكري وكنفيق عيان.'},
        {'en': 'How much screen time is too much before bed?', 'ar': 'شحال من وقت فالشاشة كيكون بزاف قبل النوم؟'},
        {'en': 'I feel tense at the end of the week.', 'ar': 'كنحس بالتوتر فآخر الأسبوع.'},
        {'en': 'Could you suggest one change I can start with?', 'ar': 'واش تقدر تقترح عليا تبديل واحد نبدا بيه؟'},
      ],
      dialogue: [
        {'speaker': 'Patient', 'en': 'I have had insomnia for about a month and I feel tired all day.', 'ar': 'عندي الأرق شي شهر وكنحس بالعيادة النهار كامل.'},
        {'speaker': 'Doctor', 'en': 'How many hours do you sleep on a normal night?', 'ar': 'شحال من ساعة كتنعس فالليلة العادية؟'},
        {'speaker': 'Patient', 'en': 'Five or six, and I wake up two or three times.', 'ar': 'خمسة ولا ستة، وكنفيق جوج ولا تلات مرات.'},
        {'speaker': 'Doctor', 'en': 'Do you use your phone in bed, and how much caffeine do you drink?', 'ar': 'واش كتستعمل التيليفون فالنعاس، وشحال من كافيين كتشرب؟'},
        {'speaker': 'Patient', 'en': 'I read on my phone for an hour, and I drink three coffees, the last one at six.', 'ar': 'كنقرا فالتيليفون شي ساعة، وكنشرب تلات قهاوي، الأخيرة ف ستة.'},
        {'speaker': 'Doctor', 'en': 'The screen time and the late caffeine explain most of it, honestly.', 'ar': 'الوقت فالشاشة والكافيين المتأخر كيفسرو أغلب المشكل بصراحة.'},
        {'speaker': 'Patient', 'en': 'Should I stop coffee completely?', 'ar': 'واش خاصني نحبس القهوة بالكامل؟'},
        {'speaker': 'Doctor', 'en': 'No. Keep the morning one, and stop caffeine after two in the afternoon.', 'ar': 'لا. خلي ديال الصباح، وحبس الكافيين من بعد جوج فالعشية.'},
        {'speaker': 'Patient', 'en': 'And what about exercise? I do not have much time.', 'ar': 'وبالنسبة للرياضة؟ ما عنديش بزاف ديال الوقت.'},
        {'speaker': 'Doctor', 'en': 'A twenty-minute workout and some stretching are enough, with better hydration and a balanced diet.', 'ar': 'حصة عشرين دقيقة وشي تمدد كافيين، مع شرب ماء أكثر وأكل متوازن.'},
        {'speaker': 'Patient', 'en': 'I will start with the screen time this week and tell you in a month.', 'ar': 'غادي نبدا بالوقت فالشاشة هاد الأسبوع ونقول ليك من بعد شهر.'},
      ],
      exercises: [
        {
          'question': 'What is insomnia?',
          'options': ['Difficulty falling or staying asleep', 'A pain in the back', 'A balanced diet', 'A short workout'],
          'correctIndex': 0,
          'explanation': 'insomnia هو الأرق: صعوبة النوم ولا الاستمرار فيه.'
        },
        {
          'question': 'The doctor says caffeine after two is a problem. What does she suggest?',
          'options': ['Keep only the morning coffee', 'Stop all drinks', 'Drink coffee at six', 'Sleep in the afternoon'],
          'correctIndex': 0,
          'explanation': 'نصيحتها: قهوة الصباح فقط، وبلا كافيين من بعد جوج.'
        },
      ],
      usageNotesAr: [
        '"stress" اسم، و"stressed" صفة: "I am stressed".',
        '"fall asleep" = تعس، و"wake up" = تفيق.',
        '"screen time" كتجمع الوقت فالهاتف والتلفاز والحاسوب.',
      ],
      commonMistakes: [
        {'wrong': 'I have insomnia since one month.', 'right': 'I have had insomnia for a month.', 'whyAr': 'مع المدة كنستعملو المضارع التام و"for".'},
        {'wrong': 'I am stress these days.', 'right': 'I am stressed these days.', 'whyAr': 'الصفة هي "stressed".'},
      ],
      coreWordCount: 6,
    ),
    // ==========================================
    // B2 EXTRA — 1. TRAVEL: claims, liability and the small print
    // ==========================================
    const CurriculumLessonData(
      id: 'lsn_tr_b2_2',
      topicKey: 'travel',
      topicNameAr: 'السفر والسياحة',
      topicNameEn: 'Travel & Tourism',
      lessonNumber: 6,
      cefrLevel: 'B2',
      titleAr: 'المطالبات والمسؤولية: قراءة الشروط الصغيرة',
      titleEn: 'Claims and Liability: Reading the Small Print',
      summaryAr: 'شنو كتعني المسؤولية والشروط فالتذكرة، وكيفاش تصوغ مطالبة مكتوبة تقنع الشركة.',
      objectiveAr: 'هدف الدرس: بعد هذا الدرس تقدر تقرا شروط تذكرة، تحدد شكون المسؤول، وتكتب مطالبة قصيرة ومقنعة بالإنجليزية.',
      vocabulary: [
        {'id': 'w_tr_b2x_01', 'en': 'liability', 'ar': 'المسؤولية القانونية', 'phonetic': '/ˌlaɪ.əˈbɪl.ə.ti/', 'example': 'The airline accepts liability for lost baggage up to a fixed amount.'},
        {'id': 'w_tr_b2x_02', 'en': 'entitlement', 'ar': 'حق مكتسب', 'phonetic': '/ɪnˈtaɪ.təl.mənt/', 'example': 'Your entitlement depends on the length of the delay.'},
        {'id': 'w_tr_b2x_03', 'en': 'exclusion', 'ar': 'استثناء فالعقد', 'phonetic': '/ɪkˈskluː.ʒən/', 'example': 'One exclusion covers extreme weather.'},
        {'id': 'w_tr_b2x_04', 'en': 'waiver', 'ar': 'تنازل مكتوب', 'phonetic': '/ˈweɪ.vər/', 'example': 'You signed a waiver for the adventure activity.'},
        {'id': 'w_tr_b2x_05', 'en': 'dispute', 'ar': 'نزاع / خلاف', 'phonetic': '/dɪˈspjuːt/', 'example': 'We are in dispute with the agency over the hotel change.'},
        {'id': 'w_tr_b2x_06', 'en': 'reimburse', 'ar': 'يرجع المصاريف', 'phonetic': '/ˌriː.ɪmˈbɜːs/', 'example': 'They reimbursed the taxi fare within two weeks.'},
        {'id': 'w_tr_b2x_07', 'en': 'binding', 'ar': 'ملزم قانوناً', 'phonetic': '/ˈbaɪn.dɪŋ/', 'example': 'The booking becomes binding once you pay the deposit.'},
        {'id': 'w_tr_b2x_08', 'en': 'small print', 'ar': 'الشروط الصغيرة فالعقد', 'phonetic': '/smɔːl prɪnt/', 'example': 'The exclusion is hidden in the small print.'},
      ],
      phrases: [
        {'en': 'I would like to dispute the charge on my card.', 'ar': 'بغيت نعترض على المبلغ اللي تحسب فالبطاقة.'},
        {'en': 'Under which clause is the hotel change permitted?', 'ar': 'تحت أشمن بند مسموح تغيير الفندق؟'},
        {'en': 'I expect to be reimbursed for the extra night.', 'ar': 'كنتوقع ترجعو ليا مصاريف الليلة الزايدة.'},
        {'en': 'The terms are binding only after the deposit is paid.', 'ar': 'الشروط كتولي ملزمة غير من بعد ما كيتخلص الديبو.'},
      ],
      dialogue: [
        {'speaker': 'Traveller', 'en': 'The agency moved us to a hotel forty minutes from the beach without telling us.', 'ar': 'الوكالة نقلونا لفندق على أربعين دقيقة من البحر بلا ما يخبرونا.'},
        {'speaker': 'Agent', 'en': 'I understand your frustration. The change was due to overbooking, which the contract allows.', 'ar': 'كنفهم الإحباط ديالك. التغيير كان بسبب الازدحام، وهادشي مسموح بيه فالعقد.'},
        {'speaker': 'Traveller', 'en': 'Allowed under which clause, and does it include a replacement of the same standard?', 'ar': 'مسموح تحت أشمن بند، وواش فيه بديل بنفس المستوى؟'},
        {'speaker': 'Agent', 'en': 'Clause nine permits a hotel of a similar category, and the new one is four stars.', 'ar': 'البند تسعة كيسمح بفندق من نفس الفئة، والجديد أربع نجوم.'},
        {'speaker': 'Traveller', 'en': 'Similar category on paper, but not similar in location. I lost two days of the trip.', 'ar': 'نفس الفئة على الورق، ولكن ماشي نفس البلاصة. خسرت جوج أيام من الرحلة.'},
        {'speaker': 'Agent', 'en': 'I can offer a partial refund of the accommodation cost as a goodwill gesture.', 'ar': 'نقدر نعرض عليك استرجاع جزئي ديال تكلفة الإقامة كبادرة حسن نية.'},
        {'speaker': 'Traveller', 'en': 'That is not enough. I want the taxi fares reimbursed as well, with receipts.', 'ar': 'هادشي ما كافيش. بغيت ترجعو ليا حتى مصاريف الطاكسي، بالإيصالات.'},
        {'speaker': 'Agent', 'en': 'Send the receipts and a short written claim, and I will escalate it today.', 'ar': 'صيفط الإيصالات ومطالبة مكتوبة قصيرة، وغادي نصعدها اليوم.'},
        {'speaker': 'Traveller', 'en': 'How long does the dispute procedure usually take?', 'ar': 'شحال عادة كتاخد مسطرة النزاع؟'},
        {'speaker': 'Agent', 'en': 'Fourteen working days, and the decision is binding on both sides if you accept it.', 'ar': 'أربعتاش يوم عمل، والقرار ملزم للجوج إلا قبلتيه.'},
      ],
      exercises: [
        {
          'question': 'What does liability mean in a travel contract?',
          'options': ['Legal responsibility for something that goes wrong', 'The price of the ticket', 'The length of the trip', 'The hotel category'],
          'correctIndex': 0,
          'explanation': 'liability هي المسؤولية القانونية على الضرر أو الخطأ.'
        },
        {
          'question': 'The agency offers money back as a favour, without admitting fault. What is that called?',
          'options': ['A goodwill gesture', 'A binding clause', 'A waiver', 'Small print'],
          'correctIndex': 0,
          'explanation': 'goodwill gesture = بادرة حسن نية بلا اعتراف بالخطأ.'
        },
      ],
      usageNotesAr: [
        '"liability" كتجي فالعقود، و"responsible" كلمة عادية للاستعمال اليومي.',
        '"reimburse" = يرجع ليك فلوس صرفتيها، و"refund" = يرجع ليك ثمن السلعة.',
        '"binding" = ملزم، و"non-binding" = غير ملزم.',
      ],
      commonMistakes: [
        {'wrong': 'The company is liable of the damage.', 'right': 'The company is liable for the damage.', 'whyAr': 'كنقولو "liable for".'},
        {'wrong': 'They reimbursed me the ticket.', 'right': 'They reimbursed me for the ticket.', 'whyAr': 'كنقولو "reimburse someone for something".'},
      ],
    ),

    // ==========================================
    // B2 EXTRA — 2. FOOTBALL: the transfer market
    // ==========================================
    const CurriculumLessonData(
      id: 'lsn_fb_b2_2',
      topicKey: 'football',
      topicNameAr: 'كرة القدم والرياضة',
      topicNameEn: 'Football & Sports',
      lessonNumber: 6,
      cefrLevel: 'B2',
      titleAr: 'سوق الانتقالات: العقود والتفاوض',
      titleEn: 'The Transfer Market: Contracts and Negotiation',
      summaryAr: 'مفردات سوق الانتقالات: مبلغ الانتقال، الإعارة، شرط التسريح، وكيفاش كتتفاوض الأندية.',
      objectiveAr: 'هدف الدرس: بعد هذا الدرس تقدر تشرح صفقة انتقال بالإنجليزية، تفرق بين الإعارة والانتقال، وتناقش شرط التسريح.',
      vocabulary: [
        {'id': 'w_fb_b2x_01', 'en': 'transfer fee', 'ar': 'مبلغ الانتقال', 'phonetic': '/ˈtræns.fɜː fiː/', 'example': 'The club paid a record transfer fee for the striker.'},
        {'id': 'w_fb_b2x_02', 'en': 'loan deal', 'ar': 'عقد إعارة', 'phonetic': '/ləʊn diːl/', 'example': 'He joined on a season-long loan deal.'},
        {'id': 'w_fb_b2x_03', 'en': 'release clause', 'ar': 'شرط التسريح', 'phonetic': '/rɪˈliːs klɔːz/', 'example': 'His release clause is sixty million euros.'},
        {'id': 'w_fb_b2x_04', 'en': 'wage bill', 'ar': 'كتلة الأجور', 'phonetic': '/weɪdʒ bɪl/', 'example': 'The wage bill is now higher than the club can afford.'},
        {'id': 'w_fb_b2x_05', 'en': 'free agent', 'ar': 'لاعب بلا عقد', 'phonetic': '/friː ˈeɪ.dʒənt/', 'example': 'They signed him as a free agent in July.'},
        {'id': 'w_fb_b2x_06', 'en': 'contract extension', 'ar': 'تمديد العقد', 'phonetic': '/ˈkɒn.trækt ɪkˈsten.ʃən/', 'example': 'The captain signed a two-year contract extension.'},
        {'id': 'w_fb_b2x_07', 'en': 'buy-out clause', 'ar': 'شرط الشراء النهائي', 'phonetic': '/ˈbaɪ.aʊt klɔːz/', 'example': 'The buy-out clause lets him leave for a fixed sum.'},
        {'id': 'w_fb_b2x_08', 'en': 'squad depth', 'ar': 'عمق التشكيلة', 'phonetic': '/skwɒd depθ/', 'example': 'Squad depth decides the title when injuries arrive.'},
      ],
      phrases: [
        {'en': 'The club triggered his release clause on deadline day.', 'ar': 'النادي فعل شرط التسريح ديالو فآخر يوم من الميركاتو.'},
        {'en': 'They cannot afford his wages without selling first.', 'ar': 'ما يقدروش يخلصو أجره بلا ما يبيعو أولا.'},
        {'en': 'He arrived on loan with an option to buy.', 'ar': 'جا على سبيل الإعارة مع خيار الشراء.'},
        {'en': 'The board refuses to break the wage structure.', 'ar': 'الإدارة رافضة تخربق هيكلة الأجور.'},
      ],
      dialogue: [
        {'speaker': 'Journalist', 'en': 'Is it true that the club met the release clause yesterday?', 'ar': 'واش صحيح بلي النادي خلص شرط التسريح البارح؟'},
        {'speaker': 'Director', 'en': 'We met the clause, but agreeing terms with the player is a separate step.', 'ar': 'خلصنا الشرط، ولكن الاتفاق مع اللاعب مرحلة أخرى.'},
        {'speaker': 'Journalist', 'en': 'His agent is asking for wages that would break your structure. Will you pay them?', 'ar': 'الوكيل ديالو كيطلب أجر غادي يخربق الهيكلة ديالكم. واش غادي تخلصوه؟'},
        {'speaker': 'Director', 'en': 'We will not. A single salary like that unsettles the whole dressing room.', 'ar': 'ما غاديش نديروها. أجر واحد بحال هادا كيخلق مشاكل فغرفة الملابس.'},
        {'speaker': 'Journalist', 'en': 'Would a loan deal with an option to buy be more realistic in January?', 'ar': 'واش عقد إعارة مع خيار الشراء يكون أكثر واقعية فيناير؟'},
        {'speaker': 'Director', 'en': 'Possibly. It protects us if he does not adapt to the league.', 'ar': 'يمكن. كيحمينا إلا ما تأقلمش مع البطولة.'},
        {'speaker': 'Journalist', 'en': 'And what about the wage bill if two more players arrive?', 'ar': 'وكتلة الأجور إلا وصلو جوج لاعبين آخرين؟'},
        {'speaker': 'Director', 'en': 'Two players will leave as free agents in June, which frees a significant amount.', 'ar': 'جوج لاعبين غادي يخرجو بلا عقد فيونيو، وهادشي غادي يخلي مبلغ مهم.'},
        {'speaker': 'Journalist', 'en': 'Does squad depth worry you more than the first eleven?', 'ar': 'واش عمق التشكيلة كيقلقك أكثر من الأساسيين؟'},
        {'speaker': 'Director', 'en': 'It does. Last season we lost the title in the three weeks when four players were injured.', 'ar': 'إيه. الموسم اللي فات خسرنا اللقب ف تلات أسابيع كانو فيهم أربعة لاعبين مصابين.'},
      ],
      exercises: [
        {
          'question': 'A player moves for one season and then returns. What is that arrangement called?',
          'options': ['A loan deal', 'A free transfer', 'A buy-out clause', 'A wage bill'],
          'correctIndex': 0,
          'explanation': 'loan deal = عقد إعارة لموسم ومن بعد كيرجع.'
        },
        {
          'question': 'What is a release clause?',
          'options': ['A fixed sum that lets a club buy the player', 'The money paid to the agent', 'The player salary per week', 'The length of the contract'],
          'correctIndex': 0,
          'explanation': 'release clause هو مبلغ ثابت كيخلي النادي يفك العقد.'
        },
      ],
      usageNotesAr: [
        '"transfer fee" = المبلغ، و"wages" = الأجر الأسبوعي.',
        '"free agent" = لاعب بلا عقد، و"free transfer" = انتقال بلا مبلغ.',
        '"trigger a clause" = فعل شرطاً فالعقد.',
      ],
      commonMistakes: [
        {'wrong': 'He is in loan from another club.', 'right': 'He is on loan from another club.', 'whyAr': 'التعبير هو "on loan".'},
        {'wrong': 'The club paid a fee of sixty millions.', 'right': 'The club paid a fee of sixty million euros.', 'whyAr': 'مع الأرقام "million" كتبقى بلا "s".'},
      ],
    ),

    // ==========================================
    // B2 EXTRA — 3. TECH: system design trade-offs
    // ==========================================
    const CurriculumLessonData(
      id: 'lsn_tc_b2_2',
      topicKey: 'tech',
      topicNameAr: 'التقنية والبرمجة',
      topicNameEn: 'Technology & Coding',
      lessonNumber: 7,
      cefrLevel: 'B2',
      titleAr: 'تصميم الأنظمة: المقايضات والاختناقات',
      titleEn: 'System Design: Trade-offs and Bottlenecks',
      summaryAr: 'كيفاش تناقش تصميم نظام: الاختناق، التخزين المؤقت، التكرار، والاتفاق على مستوى الخدمة.',
      objectiveAr: 'هدف الدرس: بعد هذا الدرس تقدر تشرح اختناقاً فنظام، تقترح حلاً، وتناقش المقايضة بين السرعة والتكلفة.',
      vocabulary: [
        {'id': 'w_tc_b2x_11', 'en': 'bottleneck', 'ar': 'اختناق فالنظام', 'phonetic': '/ˈbɒt.əl.nek/', 'example': 'The database is the bottleneck under heavy load.'},
        {'id': 'w_tc_b2x_12', 'en': 'caching', 'ar': 'التخزين المؤقت', 'phonetic': '/ˈkæʃ.ɪŋ/', 'example': 'Caching the home feed cut the response time by half.'},
        {'id': 'w_tc_b2x_13', 'en': 'redundancy', 'ar': 'التكرار للاحتياط', 'phonetic': '/rɪˈdʌn.dən.si/', 'example': 'We added redundancy so one server failure is invisible.'},
        {'id': 'w_tc_b2x_14', 'en': 'replica', 'ar': 'نسخة قاعدة بيانات', 'phonetic': '/ˈrep.lɪ.kə/', 'example': 'Add a read replica in the second region.'},
        {'id': 'w_tc_b2x_15', 'en': 'load balancing', 'ar': 'توزيع الحمل', 'phonetic': '/ˈləʊd ˌbæl.əns.ɪŋ/', 'example': 'Load balancing spreads requests across servers.'},
        {'id': 'w_tc_b2x_16', 'en': 'rate limit', 'ar': 'حد الطلبات', 'phonetic': '/reɪt ˈlɪm.ɪt/', 'example': 'The rate limit blocks retries after ten calls.'},
        {'id': 'w_tc_b2x_17', 'en': 'dashboard', 'ar': 'لوحة المراقبة', 'phonetic': '/ˈdæʃ.bɔːd/', 'example': 'The dashboard shows errors per service.'},
        {'id': 'w_tc_b2x_18', 'en': 'service level agreement', 'ar': 'اتفاق مستوى الخدمة', 'phonetic': '/ˈsɜː.vɪs ˈlev.əl əˈɡriː.mənt/', 'example': 'The service level agreement promises ninety nine percent uptime.'},
      ],
      phrases: [
        {'en': 'Which component becomes the bottleneck at ten times the traffic?', 'ar': 'أشمن مكون كيولي اختناق ملي كيتضاعف الترافيك عشر مرات؟'},
        {'en': 'If we cache the result, the data may be a minute old.', 'ar': 'إلا خزنا النتيجة مؤقتاً، يمكن البيانات تكون قديمة بدقيقة.'},
        {'en': 'That change trades cost for reliability, which I accept.', 'ar': 'هاد التغيير كيبدل التكلفة بالاعتمادية، وهادشي كنقبلو.'},
        {'en': 'Our agreement allows four hours of downtime a year.', 'ar': 'الاتفاق ديالنا كيسمح بأربع سوايع توقف فالعام.'},
      ],
      dialogue: [
        {'speaker': 'Engineer', 'en': 'During the promotion the app took eight seconds to load the product list.', 'ar': 'فالعرض الترويجي التطبيق كان كياخد تمنية ثواني باش يحمل لائحة المنتجات.'},
        {'speaker': 'Lead', 'en': 'Where exactly? The database, the API or the client rendering?', 'ar': 'فين بالضبط؟ قاعدة البيانات، الـAPI، ولا عرض التطبيق؟'},
        {'speaker': 'Engineer', 'en': 'The database. Every request runs the same expensive query, so it is the bottleneck.', 'ar': 'قاعدة البيانات. كل طلب كيدير نفس الاستعلام الغالي، إذن هي الاختناق.'},
        {'speaker': 'Lead', 'en': 'Then caching that query for sixty seconds would remove most of the load.', 'ar': 'إذن تخزين هاد الاستعلام مؤقتاً لستين ثانية غادي ينقص أغلب الضغط.'},
        {'speaker': 'Engineer', 'en': 'It would, but the prices would be up to a minute out of date.', 'ar': 'إيه، ولكن الأثمنة تقدر تكون قديمة بدقيقة.'},
        {'speaker': 'Lead', 'en': 'For a product list that is acceptable. For checkout it is not, so keep that path uncached.', 'ar': 'بلائحة المنتجات هادشي مقبول. فالأداء ماشي مقبول، إذن خلي هاد المسار بلا تخزين مؤقت.'},
        {'speaker': 'Engineer', 'en': 'Agreed. Should we also make the order endpoint idempotent before the next promotion?', 'ar': 'متفقين. وواش نديرو حتى نقطة الطلب قابلة لإعادة التنفيذ قبل العرض الجاي؟'},
        {'speaker': 'Lead', 'en': 'Definitely, otherwise a retry creates two orders and two charges.', 'ar': 'بالتأكيد، وإلا إعادة المحاولة كتخلق جوج طلبات وجوج خصومات.'},
        {'speaker': 'Engineer', 'en': 'And what about failover? We still have one database in a single region.', 'ar': 'وبالنسبة للتحويل التلقائي؟ مازال عندنا قاعدة بيانات وحدة فجهة وحدة.'},
        {'speaker': 'Lead', 'en': 'That breaks our service level agreement, so add a replica and test the failover this sprint.', 'ar': 'هادشي كيخالف اتفاق مستوى الخدمة، إذن زيد نسخة واختبر التحويل فهاد السبرينت.'},
      ],
      exercises: [
        {
          'question': 'A retried payment request must not charge the customer twice. Which property do you need?',
          'options': ['Idempotency', 'Redundancy', 'Throughput', 'Caching'],
          'correctIndex': 0,
          'explanation': 'idempotent = إعادة نفس الطلب ما كتزيدش أثر جديد.'
        },
        {
          'question': 'What is the bottleneck in a system?',
          'options': ['The part that limits the whole system', 'The newest component', 'The backup server', 'The user interface'],
          'correctIndex': 0,
          'explanation': 'bottleneck هو الجزء اللي كيحدد سرعة النظام كامل.'
        },
      ],
      usageNotesAr: [
        '"trade-off" = مقايضة، و"to trade A for B" = تبدل واحد بواحد.',
        '"uptime" و"downtime" = مدة الخدمة ومدة التوقف.',
        '"idempotent" كلمة تقنية، وكتستعمل بزاف فأنظمة الأداء.',
      ],
      commonMistakes: [
        {'wrong': 'The cache is more fast than the database.', 'right': 'The cache is faster than the database.', 'whyAr': 'الصفة القصيرة كتاخد "er".'},
        {'wrong': 'We need to improve the performance of the database slow.', 'right': 'We need to improve the database performance.', 'whyAr': 'الترتيب الصحيح: اسم + اسم، بلا صفة فالآخر.'},
      ],
    ),

    // ==========================================
    // B2 EXTRA — 4. WORK: negotiating salary and role
    // ==========================================
    const CurriculumLessonData(
      id: 'lsn_wk_b2_2',
      topicKey: 'work',
      topicNameAr: 'العمل والوظيفة',
      topicNameEn: 'Work & Business',
      lessonNumber: 6,
      cefrLevel: 'B2',
      titleAr: 'التفاوض على الأجر والدور بلا ما تخسر العلاقة',
      titleEn: 'Negotiating Salary and Scope Without Damaging the Relationship',
      summaryAr: 'كيفاش تحضر للتفاوض: المراجع، العرض المضاد، وفترة التجربة، وكيفاش تسول على الترقية.',
      objectiveAr: 'هدف الدرس: بعد هذا الدرس تقدر تفاوض على أجرك بالإنجليزية، تعطي عرضاً مضاداً، وتتفق على مدة الإشعار.',
      vocabulary: [
        {'id': 'w_wk_b2x_11', 'en': 'offer letter', 'ar': 'خطاب العرض', 'phonetic': '/ˈɒf.ər ˌlet.ər/', 'example': 'The offer letter arrived on Friday.'},
        {'id': 'w_wk_b2x_12', 'en': 'salary band', 'ar': 'فئة الأجر', 'phonetic': '/ˈsæl.ər.i bænd/', 'example': 'The salary band for this level stops at twenty four thousand.'},
        {'id': 'w_wk_b2x_13', 'en': 'total package', 'ar': 'الأجر الكامل مع الامتيازات', 'phonetic': '/ˈtəʊ.təl ˈpæk.ɪdʒ/', 'example': 'The total package includes insurance and a training budget.'},
        {'id': 'w_wk_b2x_14', 'en': 'probation', 'ar': 'فترة التجربة', 'phonetic': '/prəˈbeɪ.ʃən/', 'example': 'The probation period is three months with a review at the end.'},
        {'id': 'w_wk_b2x_15', 'en': 'exit interview', 'ar': 'مقابلة الخروج', 'phonetic': '/ˈek.sɪt ˈɪn.tə.vjuː/', 'example': 'The exit interview is on my last day.'},
        {'id': 'w_wk_b2x_16', 'en': 'performance review', 'ar': 'تقييم الأداء', 'phonetic': '/pəˈfɔː.məns rɪˈvjuː/', 'example': 'Salary is discussed at the annual performance review.'},
        {'id': 'w_wk_b2x_17', 'en': 'sign-on bonus', 'ar': 'منحة التوقيع', 'phonetic': '/saɪn ɒn ˈbəʊ.nəs/', 'example': 'They offered a sign-on bonus instead of a higher base salary.'},
        {'id': 'w_wk_b2x_18', 'en': 'scope', 'ar': 'مجال المسؤوليات', 'phonetic': '/skəʊp/', 'example': 'The scope of the role grew after the reorganisation.'},
      ],
      phrases: [
        {'en': 'Based on the market benchmark, I was expecting a higher base.', 'ar': 'بناء على مرجع السوق، كنت متوقع أجراً أساسياً أعلى.'},
        {'en': 'Would you consider a sign-on bonus instead of a higher base?', 'ar': 'واش تقدر تفكر فمنحة توقيع بلاصة أجر أساسي أعلى؟'},
        {'en': 'Can we confirm the scope of the role in writing?', 'ar': 'واش نقدر نأكد مجال المسؤوليات كتابياً؟'},
        {'en': 'I can start after my notice period ends in March.', 'ar': 'نقدر نبدا من بعد ما تسالي مدة الإشعار فمارس.'},
      ],
      dialogue: [
        {'speaker': 'Candidate', 'en': 'Thank you for the offer. I am excited about the role, but the base salary is below my expectation.', 'ar': 'شكراً على العرض. متحمس للدور، ولكن الأجر الأساسي أقل من توقعي.'},
        {'speaker': 'Hiring manager', 'en': 'I appreciate you being direct. What figure did you have in mind?', 'ar': 'كنقدر الصراحة ديالك. أشمن رقم كنت كتفكر فيه؟'},
        {'speaker': 'Candidate', 'en': 'The benchmark for this scope in Casablanca is around twenty two thousand, and I am asking for twenty one.', 'ar': 'المرجع لهاد المجال فالدار البيضاء كيدور على تنين وعشرين ألف، وأنا كنطلب واحد وعشرين.'},
        {'speaker': 'Hiring manager', 'en': 'That is slightly above the band I can approve today. Would a sign-on bonus bridge the gap?', 'ar': 'هادشي فوق الفئة اللي نقدر نوافق عليها اليوم بشوية. واش منحة توقيع تقدر تسد الفرق؟'},
        {'speaker': 'Candidate', 'en': 'It could, if the review after probation comes with a clear increase.', 'ar': 'يمكن، إلا كان التقييم من بعد فترة التجربة مع زيادة واضحة.'},
        {'speaker': 'Hiring manager', 'en': 'The review is at six months, and a successful review brings at least five percent.', 'ar': 'التقييم ف ستة شهور، وتقييم ناجح كيجيب على الأقل خمسة فالمية.'},
        {'speaker': 'Candidate', 'en': 'Then I would like that written into the offer, together with the scope of the role.', 'ar': 'إذن بغيت هادشي مكتوب فالعرض، مع مجال المسؤوليات.'},
        {'speaker': 'Hiring manager', 'en': 'Reasonable. I will send an updated offer this afternoon with both points.', 'ar': 'معقول. غادي نصيفط عرض محدث هاد العشية بالجوج نقط.'},
        {'speaker': 'Candidate', 'en': 'One last question: what is the notice period on your side if the role changes?', 'ar': 'سؤال أخير: شنو مدة الإشعار من جهتكم إلا تبدل الدور؟'},
        {'speaker': 'Hiring manager', 'en': 'Two months for both sides, which is standard here, and I will confirm it in the contract.', 'ar': 'جوج شهور للجوج جهات، وهادشي عادي هنا، وغادي نأكدو فالعقد.'},
      ],
      exercises: [
        {
          'question': 'The company answers your request with a different, improved proposal. What is that called?',
          'options': ['A counter-offer', 'A benchmark', 'A notice period', 'A probation'],
          'correctIndex': 0,
          'explanation': 'counter-offer = عرض مضاد من الشركة.'
        },
        {
          'question': 'Why does the candidate ask for the increase to be written into the offer?',
          'options': ['So the promise is binding and visible', 'To make the email longer', 'To avoid the probation', 'To get a bigger sign-on bonus'],
          'correctIndex': 0,
          'explanation': 'الكتابة كتحول الوعد لالتزام واضح.'
        },
      ],
      usageNotesAr: [
        '"total package" كتجمع الأجر مع التأمين والامتيازات.',
        '"base salary" = الأجر الأساسي بلا زيادات.',
        '"notice period" هي المدة اللي خاصك تعطيها قبل ما تخرج.',
      ],
      commonMistakes: [
        {'wrong': 'I am expecting a salary more high.', 'right': 'I am expecting a higher salary.', 'whyAr': 'الصفة كتجي قبل الاسم: higher salary.'},
        {'wrong': 'My notice period is during two months.', 'right': 'My notice period is two months.', 'whyAr': 'المدة كتقال بلا حرف جر.'},
      ],
    ),

    // ==========================================
    // B2 EXTRA — 5. STUDY: arguing a position in writing
    // ==========================================
    const CurriculumLessonData(
      id: 'lsn_st_b2_2',
      topicKey: 'study',
      topicNameAr: 'الدراسة والتعليم',
      topicNameEn: 'Education & Study',
      lessonNumber: 6,
      cefrLevel: 'B2',
      titleAr: 'الكتابة الأكاديمية: كيفاش تدافع على موقف',
      titleEn: 'Academic Writing: Arguing a Position',
      summaryAr: 'كيفاش تبني حجة: الأطروحة، الدليل، الاعتراض، والرد عليه، بلغة أكاديمية محترمة.',
      objectiveAr: 'هدف الدرس: بعد هذا الدرس تقدر تبني حجة مكتوبة بالإنجليزية، تعطي دليلاً، وتعترف باعتراض وترد عليه.',
      vocabulary: [
        {'id': 'w_st_b2x_11', 'en': 'stance', 'ar': 'موقف الباحث', 'phonetic': '/stɑːns/', 'example': 'State your stance in the first paragraph.'},
        {'id': 'w_st_b2x_12', 'en': 'concede', 'ar': 'يعترف بصحة نقطة', 'phonetic': '/kənˈsiːd/', 'example': 'A good writer concedes the strongest objection.'},
        {'id': 'w_st_b2x_13', 'en': 'topic sentence', 'ar': 'الجملة الموضوعية', 'phonetic': '/ˈtɒp.ɪk ˈsen.təns/', 'example': 'Each paragraph opens with a topic sentence.'},
        {'id': 'w_st_b2x_14', 'en': 'hedging', 'ar': 'التخفيف فالتعبير', 'phonetic': '/ˈhedʒ.ɪŋ/', 'example': 'Hedging words like may and suggest keep academic claims modest.'},
        {'id': 'w_st_b2x_15', 'en': 'premise', 'ar': 'الفرضية الأساسية', 'phonetic': '/ˈprem.ɪs/', 'example': 'The premise of the study is that prices shape habits.'},
        {'id': 'w_st_b2x_16', 'en': 'editor', 'ar': 'محرر المجلة', 'phonetic': '/ˈed.ɪ.tər/', 'example': 'The editor asked for two more sources.'},
        {'id': 'w_st_b2x_17', 'en': 'substantiate', 'ar': 'يدعم بدليل', 'phonetic': '/səbˈstæn.ʃi.eɪt/', 'example': 'You cannot substantiate that claim with one example.'},
        {'id': 'w_st_b2x_18', 'en': 'refute', 'ar': 'يفند حجة', 'phonetic': '/rɪˈfjuːt/', 'example': 'The second study refutes the earlier conclusion.'},
      ],
      phrases: [
        {'en': 'This essay argues that remote work reduces commuting costs.', 'ar': 'هاد المقال كيدافع على أن العمل عن بعد كينقص مصاريف التنقل.'},
        {'en': 'It could be argued that the sample is too small.', 'ar': 'يمكن القول إن العينة صغيرة بزاف.'},
        {'en': 'The evidence does not support such a strong claim.', 'ar': 'الدليل ما كيدعمش ادعاء بهاد القوة.'},
        {'en': 'This objection is partly valid, but it overlooks one factor.', 'ar': 'هاد الاعتراض صحيح جزئياً، ولكن كيغفل عامل واحد.'},
      ],
      dialogue: [
        {'speaker': 'Supervisor', 'en': 'Your introduction is clear, but I cannot find your thesis in the first paragraph.', 'ar': 'المقدمة واضحة، ولكن ما لقيتش الأطروحة ديالك فالفقرة الأولى.'},
        {'speaker': 'Student', 'en': 'I describe the problem and give the context. I thought the thesis came later.', 'ar': 'كنوصف المشكل ونعطي السياق. كنت مفكر أن الأطروحة كتجي من بعد.'},
        {'speaker': 'Supervisor', 'en': 'In this journal it belongs in the first paragraph, otherwise the reader loses coherence.', 'ar': 'فهاد المجلة كتجي فالفقرة الأولى، وإلا القارئ كيضيع الترابط.'},
        {'speaker': 'Student', 'en': 'Understood. Should I also answer the counterargument in the introduction?', 'ar': 'فهمت. وواش نجاوب على الحجة المضادة فالمقدمة حتى هي؟'},
        {'speaker': 'Supervisor', 'en': 'Not in detail. Signpost it there, then refute it in the third section.', 'ar': 'ماشي بالتفصيل. أشر ليها تما، ومن بعد فندها فالقسم الثالث.'},
        {'speaker': 'Student', 'en': 'My evidence is two interviews. Is that enough to substantiate the claim?', 'ar': 'الدليل ديالي جوج مقابلات. واش هادشي كافي لدعم الادعاء؟'},
        {'speaker': 'Supervisor', 'en': 'Not for a general claim, so soften the wording with hedging.', 'ar': 'ماشي لادعاء عام، إذن خفف الصياغة بكلمات التخفيف.'},
        {'speaker': 'Student', 'en': 'So instead of saying remote work reduces costs, I should say it may reduce them?', 'ar': 'إذن بلاصة ما نقول العمل عن بعد كينقص المصاريف، نقول يمكن ينقصها؟'},
        {'speaker': 'Supervisor', 'en': 'Exactly, and then give the conditions under which the effect appears.', 'ar': 'بالضبط، ومن بعد عطي الشروط اللي كيبان فيها هاد الأثر.'},
        {'speaker': 'Student', 'en': 'Will the abstract need rewriting after these changes?', 'ar': 'واش الملخص غادي يحتاج إعادة كتابة من بعد هاد التبديلات؟'},
        {'speaker': 'Supervisor', 'en': 'Yes, rewrite it last, and remember that peer review will test every claim.', 'ar': 'إيه، عاود اكتبو فالأخير، وتفكر بلي مراجعة الأقران غادي تختبر كل ادعاء.'},
      ],
      exercises: [
        {
          'question': 'Your evidence is limited. What should you do with your claim?',
          'options': ['Soften it with hedging', 'Repeat it twice', 'Delete the conclusion', 'Add a longer abstract'],
          'correctIndex': 0,
          'explanation': 'hedging كتخلي الادعاء متناسب مع قوة الدليل.'
        },
        {
          'question': 'What is a counterargument?',
          'options': ['A reasonable objection to your position', 'A second conclusion', 'A list of sources', 'The title of the paper'],
          'correctIndex': 0,
          'explanation': 'counterargument هي الحجة المضادة اللي خاصك تجاوب عليها.'
        },
      ],
      usageNotesAr: [
        '"thesis" هنا الأطروحة، وفالدراسة كتعني حتى رسالة الدكتوراه.',
        '"hedging" كتستعمل بـ may, might, suggest, appear.',
        '"refute" أقوى من "disagree": كتعني تفند بالدليل.',
      ],
      commonMistakes: [
        {'wrong': 'The study refutes about the previous claim.', 'right': 'The study refutes the previous claim.', 'whyAr': '"refute" كتاخد المفعول مباشرة بلا "about".'},
        {'wrong': 'I have an evidence for this.', 'right': 'I have evidence for this.', 'whyAr': '"evidence" ما كتاخدش "an" حيت ما كتعدش.'},
      ],
    ),
    // ==========================================
    // B2 EXTRA — 6. RESTAURANT: complaints and service recovery
    // ==========================================
    const CurriculumLessonData(
      id: 'lsn_res_b2_2',
      topicKey: 'restaurant',
      topicNameAr: 'المطاعم وتناول الطعام',
      topicNameEn: 'Restaurant & Dining',
      lessonNumber: 6,
      cefrLevel: 'B2',
      titleAr: 'الشكوى فالمطعم: من الطبق الناقص للتعويض',
      titleEn: 'Complaints and Service Recovery in a Restaurant',
      summaryAr: 'كيفاش تشتكي بلا تصادم: ترجع طبقاً، تسول على المدير، وتتفق على حل واضح.',
      objectiveAr: 'هدف الدرس: بعد هذا الدرس تقدر تشتكي على طبق أو خدمة بالإنجليزية بلباقة، وتطلب حلاً واضحاً بلا ما تخسر جو الماكلة.',
      vocabulary: [
        {'id': 'w_res_b2x_11', 'en': 'raw', 'ar': 'نيء', 'phonetic': '/rɔː/', 'example': 'The middle of the chicken was still raw.'},
        {'id': 'w_res_b2x_12', 'en': 'send back', 'ar': 'يرجع الطبق للمطبخ', 'phonetic': '/send bæk/', 'example': 'I had to send back the soup because it was cold.'},
        {'id': 'w_res_b2x_13', 'en': 'on the house', 'ar': 'على حساب المطعم', 'phonetic': '/ɒn ðə haʊs/', 'example': 'The manager brought dessert on the house as an apology.'},
        {'id': 'w_res_b2x_14', 'en': 'discretionary service charge', 'ar': 'رسم خدمة اختياري', 'phonetic': '/dɪˈskreʃ.ən.ər.i ˈsɜː.vɪs tʃɑːdʒ/', 'example': 'The discretionary service charge is twelve percent.'},
        {'id': 'w_res_b2x_15', 'en': 'replacement dish', 'ar': 'طبق بديل', 'phonetic': '/rɪˈpleɪs.mənt dɪʃ/', 'example': 'They offered a replacement dish within ten minutes.'},
        {'id': 'w_res_b2x_16', 'en': 'waive', 'ar': 'يتنازل عن مبلغ', 'phonetic': '/weɪv/', 'example': 'They waived the service charge after the delay.'},
        {'id': 'w_res_b2x_17', 'en': 'resolve', 'ar': 'يحل المشكل', 'phonetic': '/rɪˈzɒlv/', 'example': 'The manager resolved the issue before we left.'},
        {'id': 'w_res_b2x_18', 'en': 'off the menu', 'ar': 'ما بقاش فالقائمة', 'phonetic': '/ɒf ðə ˈmen.juː/', 'example': 'The fish is off the menu until Friday.'},
      ],
      phrases: [
        {'en': 'Excuse me, this dish is not what I ordered.', 'ar': 'سمح ليا، هاد الطبق ماشي هو اللي طلبت.'},
        {'en': 'Could we speak to the manager, please?', 'ar': 'واش يمكن نهضرو مع المدير عافاك؟'},
        {'en': 'I would rather have it replaced than taken off the bill.', 'ar': 'نفضل يتبدل بدل ما يتحيد من الحساب.'},
        {'en': 'We are happy to pay, but not the service charge.', 'ar': 'مرتاحين نخلصو، ولكن ماشي رسم الخدمة.'},
      ],
      dialogue: [
        {'speaker': 'Guest', 'en': 'Excuse me, the chicken is undercooked in the middle and it is cold at the bottom.', 'ar': 'سمح ليا، الدجاج ما طابش مزيان من الداخل وبارد من التحت.'},
        {'speaker': 'Waiter', 'en': 'I am very sorry. Would you like me to send it back and bring a replacement dish?', 'ar': 'سمح لينا بزاف. واش بغيتي نرجعو للمطبخ ونجيب ليك طبق بديل؟'},
        {'speaker': 'Guest', 'en': 'Yes, please, but we have already waited thirty five minutes for this one.', 'ar': 'إيه عافاك، ولكن حنا ديجا تسناينا خمسة وتلاتين دقيقة على هادا.'},
        {'speaker': 'Waiter', 'en': 'I understand. I will ask the kitchen to prioritise your table.', 'ar': 'كنفهم. غادي نسول المطبخ يعطي الأولوية للطاولة ديالكم.'},
        {'speaker': 'Guest', 'en': 'Thank you. Could the manager come over as well, so we can settle this properly?', 'ar': 'شكراً. واش يقدر المدير يجي حتى هو، باش نحلو هادشي بطريقة واضحة؟'},
        {'speaker': 'Manager', 'en': 'Good evening. I apologise for the delay and for the dish. What would resolve this for you?', 'ar': 'مسا الخير. كنعتذر على التأخير وعلى الطبق. شنو غادي يحل ليك هاد المشكل؟'},
        {'speaker': 'Guest', 'en': 'A replacement dish and the service charge removed would be fair.', 'ar': 'طبق بديل وتحيد رسم الخدمة، هادشي يكون منصف.'},
        {'speaker': 'Manager', 'en': 'Agreed. I will waive the discretionary service charge and bring dessert on the house.', 'ar': 'متفقين. غادي نتنازل على رسم الخدمة الاختياري ونجيب التحلية على حساب المطعم.'},
        {'speaker': 'Guest', 'en': 'That is generous, thank you. Is the fish off the menu tonight as well?', 'ar': 'هادا كريم، شكراً. واش الحوت حتى هو ما بقاش فالقائمة هاد الليلة؟'},
        {'speaker': 'Manager', 'en': 'It is, unfortunately. The delivery arrives tomorrow morning, so we took it off the menu.', 'ar': 'إيه للأسف. التوصيل كيوصل غدا فالصباح، إذن حيدناه من القائمة.'},
      ],
      exercises: [
        {
          'question': 'The restaurant takes the service charge off your bill. What did they do?',
          'options': ['They waived it', 'They sent it back', 'They resolved it', 'They put it on the house'],
          'correctIndex': 0,
          'explanation': 'waive = يتنازل على مبلغ.'
        },
        {
          'question': 'What does on the house mean?',
          'options': ['Free, paid by the restaurant', 'Served outside', 'Added to the bill', 'Cooked at home'],
          'correctIndex': 0,
          'explanation': 'on the house = على حساب المطعم، بلا فلوس.'
        },
      ],
      usageNotesAr: [
        '"send back" كتستعمل على الطبق اللي كترجعو للمطبخ.',
        '"service charge" عادة كتكون اختيارية، وكتزيد على الحساب.',
        '"resolve" كتستعمل مع "issue" و"problem".',
      ],
      commonMistakes: [
        {'wrong': 'I want to send back the dish to the kitchen.', 'right': 'I want to send the dish back to the kitchen.', 'whyAr': 'مع المفعول كيتفصل الفعل: send the dish back.'},
        {'wrong': 'They offered me a dessert for the house.', 'right': 'They offered me a dessert on the house.', 'whyAr': 'التعبير الثابت هو "on the house".'},
      ],
    ),

    // ==========================================
    // B2 EXTRA — 7. HOTEL: overbooking and relocation
    // ==========================================
    const CurriculumLessonData(
      id: 'lsn_ht_b2_2',
      topicKey: 'hotel',
      topicNameAr: 'الفنادق والإقامة',
      topicNameEn: 'Hotel & Accommodation',
      lessonNumber: 6,
      cefrLevel: 'B2',
      titleAr: 'الازدحام فالفندق: الحجز المؤكد والنقل لفندق آخر',
      titleEn: 'Overbooking and Relocation: When Your Room Is Gone',
      summaryAr: 'شنو كتعني كلمة overbooked، وشنو حقوقك ملي الفندق كينقلك لفندق آخر، وكيفاش تتفاوض على التعويض.',
      objectiveAr: 'هدف الدرس: بعد هذا الدرس تقدر تطالب بحقوقك ملي الفندق ما لقاش ليك غرفة، وتتفاوض على بديل وتعويض.',
      vocabulary: [
        {'id': 'w_ht_b2x_11', 'en': 'overbooked', 'ar': 'محجوز أكثر من طاقته', 'phonetic': '/ˌəʊ.vəˈbʊkt/', 'example': 'The hotel was overbooked because of the conference.'},
        {'id': 'w_ht_b2x_12', 'en': 'no-show', 'ar': 'حجز ما حضرش صاحبو', 'phonetic': '/ˈnəʊ ʃəʊ/', 'example': 'Two no-shows left us without a room.'},
        {'id': 'w_ht_b2x_13', 'en': 'relocation', 'ar': 'نقل الضيف لفندق آخر', 'phonetic': '/ˌriː.ləʊˈkeɪ.ʃən/', 'example': 'The relocation to a partner hotel was paid by the manager.'},
        {'id': 'w_ht_b2x_14', 'en': 'loyalty programme', 'ar': 'برنامج الولاء', 'phonetic': '/ˈlɔɪ.əl.ti ˈprəʊ.ɡræm/', 'example': 'Members of the loyalty programme are relocated last.'},
        {'id': 'w_ht_b2x_15', 'en': 'occupancy', 'ar': 'نسبة الإشغال', 'phonetic': '/ˈɒk.jə.pən.si/', 'example': 'Occupancy reaches ninety five percent in December.'},
        {'id': 'w_ht_b2x_16', 'en': 'guaranteed booking', 'ar': 'حجز مضمون', 'phonetic': '/ˌɡær.ənˈtiːd ˈbʊk.ɪŋ/', 'example': 'A guaranteed booking is held all night, even if you arrive late.'},
        {'id': 'w_ht_b2x_17', 'en': 'walk a guest', 'ar': 'ينقل ضيفاً لفندق آخر', 'phonetic': '/wɔːk ə ɡest/', 'example': 'Hotels sometimes walk a guest to a partner property.'},
        {'id': 'w_ht_b2x_18', 'en': 'folio', 'ar': 'كشف حساب الضيف', 'phonetic': '/ˈfəʊ.li.əʊ/', 'example': 'The minibar charge appears on your folio at check-out.'},
      ],
      phrases: [
        {'en': 'I have a guaranteed booking with a confirmation number.', 'ar': 'عندي حجز مضمون مع رقم تأكيد.'},
        {'en': 'If you relocate me, I expect the transfer and the room to be covered.', 'ar': 'إلا نقلتوني لفندق آخر، كنتوقع النقل والغرفة يكونو على حسابكم.'},
        {'en': 'Could you confirm the arrangement in writing before I leave?', 'ar': 'واش تقدر تأكد الترتيب كتابياً قبل ما نمشي؟'},
        {'en': 'I would like the charge removed from my folio.', 'ar': 'بغيت المبلغ يتحيد من كشف الحساب ديالي.'},
      ],
      dialogue: [
        {'speaker': 'Guest', 'en': 'I booked a double room three weeks ago and I have the confirmation here.', 'ar': 'حجزت غرفة مزدوجة تلات أسابيع هاديك وعندي التأكيد هنا.'},
        {'speaker': 'Receptionist', 'en': 'I am sorry, sir. The hotel is overbooked tonight because of a conference.', 'ar': 'سمح لينا سيدي. الفندق محجوز أكثر من طاقتو الليلة بسبب مؤتمر.'},
        {'speaker': 'Guest', 'en': 'That is your problem, not mine. My booking was guaranteed with a card.', 'ar': 'هاداك مشكل ديالكم ماشي ديالي. الحجز ديالي كان مضمون ببطاقة.'},
        {'speaker': 'Receptionist', 'en': 'I understand. We will walk you to a partner hotel and cover the transfer and the room.', 'ar': 'كنفهم. غادي ننقلوك لفندق شريك ونتحملو النقل والغرفة.'},
        {'speaker': 'Guest', 'en': 'Same standard, and I want breakfast included, since I have an early meeting.', 'ar': 'نفس المستوى، وبغيت الفطور داخل، حيت عندي اجتماع بكري.'},
        {'speaker': 'Receptionist', 'en': 'The partner hotel is four stars, breakfast is included, and the taxi is on us.', 'ar': 'الفندق الشريك أربع نجوم، الفطور داخل، والطاكسي علينا.'},
        {'speaker': 'Guest', 'en': 'Will tonight be charged to me at all, or is it transferred to their folio?', 'ar': 'واش الليلة غادي تتحسب عليا، ولا كتنتقل لكشف الحساب ديالهم؟'},
        {'speaker': 'Receptionist', 'en': 'The night is complimentary, and your folio here shows zero for tonight.', 'ar': 'الليلة مجانية، وكشف الحساب هنا كيبين صفر على هاد الليلة.'},
        {'speaker': 'Guest', 'en': 'And what about my loyalty points for this stay?', 'ar': 'وبالنسبة لنقاط الولاء على هاد الإقامة؟'},
        {'speaker': 'Receptionist', 'en': 'They are credited as if you stayed here, and I will email the confirmation in five minutes.', 'ar': 'غادي تتسجل بحال إلا كنت هنا، وغادي نصيفط التأكيد بالإيميل ف خمس دقايق.'},
      ],
      exercises: [
        {
          'question': 'The hotel has no room for a confirmed guest and moves them elsewhere. What is that called?',
          'options': ['Walking a guest', 'A no-show', 'Occupancy', 'A folio'],
          'correctIndex': 0,
          'explanation': 'walk a guest = تنقل ضيفاً لفندق آخر.'
        },
        {
          'question': 'Why is a guaranteed booking different from a normal one?',
          'options': ['The room is held all night even if you arrive late', 'It is always cheaper', 'It includes breakfast', 'It cannot be cancelled'],
          'correctIndex': 0,
          'explanation': 'الحجز المضمون كيبقى محفوظ طول الليل.'
        },
      ],
      usageNotesAr: [
        '"overbooked" = محجوز أكثر من الطاقة، و"fully booked" = عامر بالكامل.',
        '"on us" = على حسابنا، كيفها "on the house" فالمطعم.',
        '"folio" هو كشف حساب الضيف فالفندق.',
      ],
      commonMistakes: [
        {'wrong': 'The hotel is overbooked of guests.', 'right': 'The hotel is overbooked.', 'whyAr': '"overbooked" كافية بلا "of".'},
        {'wrong': 'I want that the night is free.', 'right': 'I want the night to be free.', 'whyAr': 'الترتيب الصحيح: want + object + to + verb.'},
      ],
    ),

    // ==========================================
    // B2 EXTRA — 8. SHOPPING: consumer rights
    // ==========================================
    const CurriculumLessonData(
      id: 'lsn_sh_b2_2',
      topicKey: 'shopping',
      topicNameAr: 'التسوق والمتاجر',
      topicNameEn: 'Shopping & Stores',
      lessonNumber: 6,
      cefrLevel: 'B2',
      titleAr: 'حقوق المستهلك: ملي المتجر ما كيتعاونش',
      titleEn: 'Consumer Rights: When the Shop Refuses to Help',
      summaryAr: 'شنو كتقدر تدير ملي السلعة فيها عيب والإعلان كان مضلل: الشكاية، الاعتراض على البطاقة، وجهة التحكيم.',
      objectiveAr: 'هدف الدرس: بعد هذا الدرس تقدر تطالب بحقوقك كمستهلك بالإنجليزية، وتشرح العيب والإعلان المضلل بثقة.',
      vocabulary: [
        {'id': 'w_sh_b2x_11', 'en': 'consumer rights', 'ar': 'حقوق المستهلك', 'phonetic': '/kənˈsjuː.mər raɪts/', 'example': 'Consumer rights cover faulty goods for two years.'},
        {'id': 'w_sh_b2x_12', 'en': 'manufacturer', 'ar': 'المصنع', 'phonetic': '/ˌmæn.jəˈfæk.tʃər.ər/', 'example': 'The manufacturer refuses to repair it.'},
        {'id': 'w_sh_b2x_13', 'en': 'misleading', 'ar': 'مضلل', 'phonetic': '/ˌmɪsˈliː.dɪŋ/', 'example': 'The advertisement was misleading about the battery life.'},
        {'id': 'w_sh_b2x_14', 'en': 'ombudsman', 'ar': 'جهة التحكيم والشكايات', 'phonetic': '/ˈɒm.bʊdz.mən/', 'example': 'If the shop refuses, you can complain to the ombudsman.'},
        {'id': 'w_sh_b2x_15', 'en': 'chargeback', 'ar': 'اعتراض على العملية فالبطاقة', 'phonetic': '/ˈtʃɑːdʒ.bæk/', 'example': 'The bank opened a chargeback after the shop ignored us.'},
        {'id': 'w_sh_b2x_16', 'en': 'recall', 'ar': 'استدعاء منتج معيب', 'phonetic': '/rɪˈkɔːl/', 'example': 'The manufacturer issued a recall for that charger.'},
        {'id': 'w_sh_b2x_17', 'en': 'small claims court', 'ar': 'محكمة القضايا الصغيرة', 'phonetic': '/smɔːl kleɪmz kɔːt/', 'example': 'Small claims court handles disputes under a fixed amount.'},
        {'id': 'w_sh_b2x_18', 'en': 'remedy', 'ar': 'حل قانوني للضرر', 'phonetic': '/ˈrem.ə.di/', 'example': 'The law gives you a remedy: repair, replacement or refund.'},
      ],
      phrases: [
        {'en': 'The item is defective, so I am asking for a remedy, not a favour.', 'ar': 'السلعة فيها عيب، إذن كنطلب حلاً قانونياً ماشي خدمة.'},
        {'en': 'The advertisement was misleading about the warranty.', 'ar': 'الإعلان كان مضلل بخصوص الضمان.'},
        {'en': 'If we cannot settle this, I will open a chargeback with my bank.', 'ar': 'إلا ما قدرناش نحلو هادشي، غادي نفتح اعتراض عند البنك.'},
        {'en': 'I am prepared to take this to small claims court.', 'ar': 'أنا واجد نوصل هادشي لمحكمة القضايا الصغيرة.'},
      ],
      dialogue: [
        {'speaker': 'Customer', 'en': 'I bought this laptop here six weeks ago and the screen now flickers constantly.', 'ar': 'شريت هاد اللابتوب هنا ستة أسابيع هادوك والشاشة دابا كتترعش باستمرار.'},
        {'speaker': 'Shop assistant', 'en': 'Have you brought the receipt? Our policy is fourteen days for returns.', 'ar': 'واش جبتي الإيصال؟ السياسة ديالنا هي أربعتاش يوم للإرجاع.'},
        {'speaker': 'Customer', 'en': 'That policy cannot remove my consumer rights for a defective product.', 'ar': 'هاد السياسة ما تقدرش تحيد حقوق المستهلك على منتج فيه عيب.'},
        {'speaker': 'Shop assistant', 'en': 'I am not authorised to decide that. My manager is not here today.', 'ar': 'أنا ما عنديش الصلاحية نقرر هادشي. المدير ديالي ماشي هنا اليوم.'},
        {'speaker': 'Customer', 'en': 'Then please record my complaint in writing and give me a reference number.', 'ar': 'إذن سجل الشكاية ديالي كتابياً وعطيني رقم مرجعي.'},
        {'speaker': 'Shop assistant', 'en': 'I can do that. Do you want a repair, a replacement or a refund?', 'ar': 'نقدر ندير هادشي. واش بغيتي إصلاح، تبديل، ولا استرجاع الفلوس؟'},
        {'speaker': 'Customer', 'en': 'A replacement, and the advertisement promised a three-year warranty.', 'ar': 'تبديل، والإعلان وعد بضمان تلات سنين.'},
        {'speaker': 'Shop assistant', 'en': 'The advertisement was perhaps misleading, but the receipt says one year.', 'ar': 'يمكن الإعلان كان مضلل، ولكن الإيصال كيقول عام واحد.'},
        {'speaker': 'Customer', 'en': 'If you will not honour the advertised warranty, I will escalate to the ombudsman.', 'ar': 'إلا ما غاديش تحترمو الضمان المعلن، غادي نصعد الموضوع لجهة التحكيم.'},
        {'speaker': 'Shop assistant', 'en': 'I will pass this to head office today and send you their answer by email.', 'ar': 'غادي نمرر هادشي للإدارة اليوم ونصيفط ليك الجواب بالإيميل.'},
      ],
      exercises: [
        {
          'question': 'The shop ignores your complaint and you paid by card. What can your bank do?',
          'options': ['Open a chargeback', 'Issue a recall', 'Send an ombudsman', 'Cancel the warranty'],
          'correctIndex': 0,
          'explanation': 'chargeback هو اعتراض على العملية كتفتحو البنك.'
        },
        {
          'question': 'What does a recall mean?',
          'options': ['A manufacturer asks buyers to return a faulty product', 'The shop closes for a day', 'A refund is refused', 'The warranty ends'],
          'correctIndex': 0,
          'explanation': 'recall = استدعاء منتج معيب من السوق.'
        },
      ],
      usageNotesAr: [
        '"defective" كتستعمل على العيب المصنعي، و"faulty" كيفها فالمعنى العام.',
        '"remedy" هنا حل قانوني (إصلاح، تبديل، ولا استرجاع).',
        '"ombudsman" جهة مستقلة كتحل الشكايات بلا محكمة.',
      ],
      commonMistakes: [
        {'wrong': 'The product is defective since the first day.', 'right': 'The product was defective from the first day.', 'whyAr': 'كنستعملو الماضي + "from".'},
        {'wrong': 'I will do a complaint.', 'right': 'I will make a complaint.', 'whyAr': 'كنقولو "make a complaint" ولا "file a complaint".'},
      ],
    ),
    // ==========================================
    // B2 EXTRA — 9. HEALTH: precise symptoms and diagnosis
    // ==========================================
    const CurriculumLessonData(
      id: 'lsn_hl_b2_2',
      topicKey: 'health',
      topicNameAr: 'الصحة والعيادة',
      topicNameEn: 'Health & Fitness',
      lessonNumber: 6,
      cefrLevel: 'B2',
      titleAr: 'وصف الأعراض بدقة وفهم التشخيص',
      titleEn: 'Describing Symptoms Precisely and Understanding a Diagnosis',
      summaryAr: 'كيفاش تفرق بين الألم الحاد والمزمن، توصف الأعراض للطبيب، وتسول على خطة العلاج والفحوصات.',
      objectiveAr: 'هدف الدرس: بعد هذا الدرس تقدر توصف أعراضك بدقة للطبيب، تفهم التشخيص، وتسول على خطة العلاج والفحص القادم.',
      vocabulary: [
        {'id': 'w_hl_b2x_11', 'en': 'chronic', 'ar': 'مزمن', 'phonetic': '/ˈkrɒn.ɪk/', 'example': 'She has chronic back pain that comes and goes.'},
        {'id': 'w_hl_b2x_12', 'en': 'acute', 'ar': 'حاد ومفاجئ', 'phonetic': '/əˈkjuːt/', 'example': 'The acute pain started suddenly on Sunday night.'},
        {'id': 'w_hl_b2x_13', 'en': 'persistent', 'ar': 'مستمر وما كيمشيش', 'phonetic': '/pəˈsɪs.tənt/', 'example': 'The cough has been persistent for three weeks.'},
        {'id': 'w_hl_b2x_14', 'en': 'diagnosis', 'ar': 'التشخيص', 'phonetic': '/ˌdaɪ.əɡˈnəʊ.sɪs/', 'example': 'The diagnosis was confirmed by a blood test.'},
        {'id': 'w_hl_b2x_15', 'en': 'treatment plan', 'ar': 'خطة العلاج', 'phonetic': '/ˈtriːt.mənt plæn/', 'example': 'The treatment plan includes physiotherapy twice a week.'},
        {'id': 'w_hl_b2x_16', 'en': 'adverse reaction', 'ar': 'تفاعل عكسي مع الدواء', 'phonetic': '/ˈæd.vɜːs riˈæk.ʃən/', 'example': 'Stop the medicine if you notice an adverse reaction.'},
        {'id': 'w_hl_b2x_17', 'en': 'underlying condition', 'ar': 'مرض كامن', 'phonetic': '/ˌʌn.dəˈlaɪ.ɪŋ kənˈdɪʃ.ən/', 'example': 'The fever is a sign of an underlying condition.'},
        {'id': 'w_hl_b2x_18', 'en': 'screening', 'ar': 'فحص مبكر للكشف', 'phonetic': '/ˈskriː.nɪŋ/', 'example': 'Screening every two years catches the problem early.'},
      ],
      phrases: [
        {'en': 'The pain is sharp when I breathe in, but dull at night.', 'ar': 'الوجع حاد ملي كناخد النفس، ولكن خفيف فالليل.'},
        {'en': 'How long should I continue the treatment before we review it?', 'ar': 'شحال خاصني نكمل العلاج قبل ما نعاودو التقييم؟'},
        {'en': 'Could the dizziness be an adverse reaction to the tablets?', 'ar': 'واش الدوخة تقدر تكون تفاعل عكسي مع الحبوب؟'},
        {'en': 'Is this covered by screening, or do I need a referral?', 'ar': 'واش هادا داخل فالفحص المبكر، ولا خاصني إحالة؟'},
      ],
      dialogue: [
        {'speaker': 'Doctor', 'en': 'Tell me about the pain. When did it start, and what makes it worse?', 'ar': 'حكي ليا على الوجع. إمتى بدا، وشنو كيزيدو؟'},
        {'speaker': 'Patient', 'en': 'It started ten days ago. It is sharp when I breathe deeply and dull when I sit still.', 'ar': 'بدا عشرة أيام هادوك. حاد ملي كناخد النفس بعمق وخفيف ملي كنبقى قاعد.'},
        {'speaker': 'Doctor', 'en': 'Is it constant, or does it come and go during the day?', 'ar': 'واش مستمر، ولا كيجي وكيمشي فالنهار؟'},
        {'speaker': 'Patient', 'en': 'It is persistent in the morning and better after lunch, but the cough never stops.', 'ar': 'مستمر فالصباح وكيتحسن من بعد الفطور، ولكن الكححة ما كتحبسش.'},
        {'speaker': 'Doctor', 'en': 'Any fever, weight loss or night sweats in these ten days?', 'ar': 'واش كانت سخانة ولا نقصان فالوزن ولا تعرق فالليل فهاد العشرة أيام؟'},
        {'speaker': 'Patient', 'en': 'No fever, but I lost three kilos without trying.', 'ar': 'بلا سخانة، ولكن نقصت تلات كيلو بلا ما نحاول.'},
        {'speaker': 'Doctor', 'en': 'Then we should rule out an underlying condition before we treat the cough.', 'ar': 'إذن خاصنا نستبعدو مرض كامن قبل ما نعالجو الكححة.'},
        {'speaker': 'Patient', 'en': 'What does the diagnosis involve, and how long will the tests take?', 'ar': 'شنو كيشمل التشخيص، وشحال غادي تاخد التحاليل؟'},
        {'speaker': 'Doctor', 'en': 'A chest x-ray and a blood test today, and I will call you with the results on Thursday.', 'ar': 'أشعة على الصدر وتحليل دم اليوم، وغادي نعيط ليك بالنتائج نهار الخميس.'},
        {'speaker': 'Patient', 'en': 'If the results are normal, what would the treatment plan look like?', 'ar': 'إلا كانت النتائج عادية، كيفاش غادي تكون خطة العلاج؟'},
        {'speaker': 'Doctor', 'en': 'Physiotherapy twice a week and a review in a month. Stop the tablets if you notice an adverse reaction.', 'ar': 'علاج طبيعي جوج مرات فالأسبوع وتقييم من بعد شهر. حبس الحبوب إلا حسيت بتفاعل عكسي.'},
      ],
      exercises: [
        {
          'question': 'A pain that lasts for months and returns regularly is…',
          'options': ['Chronic', 'Acute', 'Adverse', 'Persistent for one day'],
          'correctIndex': 0,
          'explanation': 'chronic = مزمن، كيدوم مدة طويلة.'
        },
        {
          'question': 'Why does the doctor order tests before treatment?',
          'options': ['To rule out an underlying condition', 'To increase the dosage', 'To avoid the treatment plan', 'To check the insurance'],
          'correctIndex': 0,
          'explanation': 'التحاليل كتستبعد مرض كامن قبل العلاج.'
        },
      ],
      usageNotesAr: [
        '"acute" = حاد ومفاجئ، و"chronic" = مزمن كيدوم.',
        '"persistent" كتوصف العرض اللي ما كيمشيش، و"constant" كتوصف اللي ما كيحبسش أبداً.',
        '"rule out" = يستبعد احتمالاً بالفحص.',
      ],
      commonMistakes: [
        {'wrong': 'I have pain since ten days.', 'right': 'I have had pain for ten days.', 'whyAr': 'مع المدة كنستعملو المضارع التام و"for".'},
        {'wrong': 'The doctor prescribed me for a blood test.', 'right': 'The doctor referred me for a blood test.', 'whyAr': '"prescribe" للدواء، و"refer" للتحليل أو المختص.'},
      ],
    ),

    // ==========================================
    // B2 EXTRA — 10. DAILY LIFE: bills, subscriptions and disputes
    // ==========================================
    const CurriculumLessonData(
      id: 'lsn_dl_b2_2',
      topicKey: 'daily_life',
      topicNameAr: 'الحياة اليومية',
      topicNameEn: 'Daily Life & Routines',
      lessonNumber: 6,
      cefrLevel: 'B2',
      titleAr: 'الفلوس والإدارة: الاشتراكات والفواتير والاعتراض',
      titleEn: 'Money Admin: Subscriptions, Bills and Disputes',
      summaryAr: 'كيفاش تدير الاشتراكات والفواتير الشهرية، تلغي عقداً، وتعترض على مبلغ غالط.',
      objectiveAr: 'هدف الدرس: بعد هذا الدرس تقدر تلغي اشتراكاً، تفهم فاتورة، وتعترض على خصم غالط بالإنجليزية.',
      vocabulary: [
        {'id': 'w_dl_b2x_11', 'en': 'subscription', 'ar': 'اشتراك شهري أو سنوي', 'phonetic': '/səbˈskrɪp.ʃən/', 'example': 'I cancelled the subscription before the renewal date.'},
        {'id': 'w_dl_b2x_12', 'en': 'direct debit', 'ar': 'خصم تلقائي من الحساب', 'phonetic': '/daɪˈrekt ˈdeb.ɪt/', 'example': 'The rent goes out by direct debit on the first.'},
        {'id': 'w_dl_b2x_13', 'en': 'overdraft', 'ar': 'سحب فوق الرصيد', 'phonetic': '/ˈəʊ.və.drɑːft/', 'example': 'The late charge pushed the account into an overdraft.'},
        {'id': 'w_dl_b2x_14', 'en': 'meter reading', 'ar': 'قراءة العداد', 'phonetic': '/ˈmiː.tər ˌriː.dɪŋ/', 'example': 'Send us the meter reading every month.'},
        {'id': 'w_dl_b2x_15', 'en': 'tariff', 'ar': 'تعريفة', 'phonetic': '/ˈtær.ɪf/', 'example': 'The night tariff is cheaper per unit.'},
        {'id': 'w_dl_b2x_16', 'en': 'interest rate', 'ar': 'نسبة الفائدة', 'phonetic': '/ˈɪn.trəst reɪt/', 'example': 'The interest rate on that card is very high.'},
        {'id': 'w_dl_b2x_17', 'en': 'instalment', 'ar': 'قسط', 'phonetic': '/ɪnˈstɔːl.mənt/', 'example': 'I pay the insurance in four instalments.'},
        {'id': 'w_dl_b2x_18', 'en': 'dispute a charge', 'ar': 'يعترض على مبلغ', 'phonetic': '/dɪˈspjuːt ə tʃɑːdʒ/', 'example': 'You can dispute a charge within sixty days.'},
      ],
      phrases: [
        {'en': 'I was charged twice for the same month.', 'ar': 'تحسب عليا المبلغ جوج مرات على نفس الشهر.'},
        {'en': 'Could you cancel the direct debit from next month?', 'ar': 'واش تقدر تلغي الخصم التلقائي من الشهر الجاي؟'},
        {'en': 'The tariff changed without any notice.', 'ar': 'التعريفة تبدلت بلا حتى إشعار.'},
        {'en': 'I would like to pay the rest in instalments.', 'ar': 'بغيت نخلص الباقي على أقساط.'},
      ],
      dialogue: [
        {'speaker': 'Customer', 'en': 'I cancelled my subscription on the fifth, but I was charged again on the twentieth.', 'ar': 'لغيت الاشتراك ديالي ف الخامس، ولكن تحسب عليا المبلغ عاود ف العشرين.'},
        {'speaker': 'Agent', 'en': 'Let me check. The cancellation was registered, but the renewal had already been scheduled.', 'ar': 'خليني نشوف. الإلغاء تسجل، ولكن التجديد كان مبرمج ديجا.'},
        {'speaker': 'Customer', 'en': 'That is not acceptable. I want the charge reversed, not a credit for next year.', 'ar': 'هادشي ما مقبولش. بغيت المبلغ يترجع، ماشي رصيد للعام الجاي.'},
        {'speaker': 'Agent', 'en': 'I can reverse it today, and it should appear on your account within three days.', 'ar': 'نقدر نرجعه اليوم، وخاصو يبان فالحساب ف تلات أيام.'},
        {'speaker': 'Customer', 'en': 'While we are here, why did my utility bill double this month?', 'ar': 'وبينما حنا هنا، علاش فاتورة الماء والكهرباء تضاعفت هاد الشهر؟'},
        {'speaker': 'Agent', 'en': 'The winter tariff started on the first, and the heating uses more units.', 'ar': 'تعريفة الشتا بدات ف الأول، والتدفئة كتستهلك وحدات أكثر.'},
        {'speaker': 'Customer', 'en': 'Nobody told me the tariff was changing. Is that in the contract?', 'ar': 'حتى واحد ما خبرني بلي التعريفة غادي تبدل. واش هادشي فالعقد؟'},
        {'speaker': 'Agent', 'en': 'It is, in the annual review clause, and we send a message before it applies.', 'ar': 'إيه، فبند المراجعة السنوية، وكنصيفطو رسالة قبل ما يتطبق.'},
        {'speaker': 'Customer', 'en': 'I did not receive it. Can I pay the difference in two instalments?', 'ar': 'أنا ما وصلاتنيش. واش نقدر نخلص الفرق على قسطين؟'},
        {'speaker': 'Agent', 'en': 'Yes, with no interest, but the direct debit must stay active for that.', 'ar': 'إيه، بلا فائدة، ولكن الخصم التلقائي خاصو يبقى نشيط على هادشي.'},
        {'speaker': 'Customer', 'en': 'Fine. And what is the interest rate if I miss an instalment?', 'ar': 'مزيان. وشنو نسبة الفائدة إلا فوت قسط؟'},
        {'speaker': 'Agent', 'en': 'Eight percent a year, applied only to the late amount, and I will send you the terms in writing.', 'ar': 'تمنية فالمية فالعام، وكتطبق غير على المبلغ المتأخر، وغادي نصيفط ليك الشروط كتابياً.'},
      ],
      exercises: [
        {
          'question': 'Money leaves your account automatically every month. What is that called?',
          'options': ['A direct debit', 'An overdraft', 'A tariff', 'An instalment'],
          'correctIndex': 0,
          'explanation': 'direct debit = خصم تلقائي من الحساب.'
        },
        {
          'question': 'You think a charge is wrong. What do you do?',
          'options': ['Dispute the charge', 'Cancel the tariff', 'Ask for an overdraft', 'Pay it twice'],
          'correctIndex': 0,
          'explanation': 'dispute a charge = تعترض على المبلغ.'
        },
      ],
      usageNotesAr: [
        '"subscription" للخدمات المتكررة، و"instalment" للقسط من مبلغ.',
        '"overdraft" = سحب فوق الرصيد، وكتجيب غرامة.',
        '"tariff" هي التعريفة، و"rate" هي النسبة ولا المعدل.',
      ],
      commonMistakes: [
        {'wrong': 'I cancelled my subscription since two weeks.', 'right': 'I cancelled my subscription two weeks ago.', 'whyAr': 'الفعل فالماضي كياخد "ago".'},
        {'wrong': 'I paid in four installments.', 'right': 'I paid in four instalments.', 'whyAr': 'الجوج صحيحين، ولكن الإملاء البريطاني "instalments" هو المستعمل فهاد المحتوى.'},
      ],
    ),

    // ==========================================
    // B2 EXTRA — 11. WORK: competency interviews
    // ==========================================
    const CurriculumLessonData(
      id: 'lsn_wk_b2_3',
      topicKey: 'work',
      topicNameAr: 'العمل والوظيفة',
      topicNameEn: 'Work & Business',
      lessonNumber: 7,
      cefrLevel: 'B2',
      titleAr: 'مقابلة العمل: أسئلة الكفاءات وأمثلة من تجربتك',
      titleEn: 'Competency Interviews: Answering with Evidence',
      summaryAr: 'كيفاش تجاوب على أسئلة الكفاءات بمثال حقيقي: الموقف، المهمة، الفعل، والنتيجة.',
      objectiveAr: 'هدف الدرس: بعد هذا الدرس تقدر تجاوب على سؤال كفاءة بالإنجليزية بمثال منظم، وتشرح النتيجة بالأرقام.',
      vocabulary: [
        {'id': 'w_wk_b2x_21', 'en': 'competency', 'ar': 'كفاءة مطلوبة فالدور', 'phonetic': '/ˈkɒm.pɪ.tən.si/', 'example': 'Each competency is tested with a different question.'},
        {'id': 'w_wk_b2x_22', 'en': 'track record', 'ar': 'سجل الإنجازات', 'phonetic': '/træk ˈrek.ɔːd/', 'example': 'She has a strong track record of delivering on time.'},
        {'id': 'w_wk_b2x_23', 'en': 'ownership', 'ar': 'تحمل المسؤولية', 'phonetic': '/ˈəʊ.nə.ʃɪp/', 'example': 'Take ownership of the release process.'},
        {'id': 'w_wk_b2x_24', 'en': 'mentor', 'ar': 'مرشد', 'phonetic': '/ˈmen.tɔː/', 'example': 'A mentor is assigned to every new joiner.'},
        {'id': 'w_wk_b2x_25', 'en': 'reference', 'ar': 'توصية من مشغل سابق', 'phonetic': '/ˈref.ər.əns/', 'example': 'They asked for two references from previous managers.'},
        {'id': 'w_wk_b2x_26', 'en': 'cross-functional', 'ar': 'بين عدة فرق', 'phonetic': '/ˌkrɒs ˈfʌŋk.ʃən.əl/', 'example': 'The project was cross-functional, with design, data and support.'},
        {'id': 'w_wk_b2x_27', 'en': 'hands-on', 'ar': 'مباشر فالتنفيذ', 'phonetic': '/ˌhændz ˈɒn/', 'example': 'The role is hands-on, so you will write code every day.'},
        {'id': 'w_wk_b2x_28', 'en': 'line manager', 'ar': 'المسؤول المباشر', 'phonetic': '/laɪn ˈmæn.ɪ.dʒər/', 'example': 'Your line manager sets the priorities for the quarter.'},
      ],
      phrases: [
        {'en': 'In my last role I led a cross-functional project with three teams.', 'ar': 'فالخدمة اللي فاتت قدت مشروع بين تلات فرق.'},
        {'en': 'The result was a twenty percent drop in support tickets.', 'ar': 'النتيجة كانت نقصان عشرين فالمية فالطلبات.'},
        {'en': 'What does success look like in the first three months?', 'ar': 'كيفاش كيبان النجاح فأول تلات شهور؟'},
        {'en': 'I can give you two references from previous line managers.', 'ar': 'نقدر نعطيك جوج توصيات من مسؤولين مباشرين سابقين.'},
      ],
      dialogue: [
        {'speaker': 'Interviewer', 'en': 'Tell me about a time you had to deliver under pressure.', 'ar': 'حكي ليا على مرة خاصك تسلم خدمة تحت الضغط.'},
        {'speaker': 'Candidate', 'en': 'In my last role the payment release broke two days before a launch, and I owned the fix.', 'ar': 'فالخدمة اللي فاتت الأداء تعطل جوج أيام قبل الإطلاق، وأنا كنت المسؤول على الإصلاح.'},
        {'speaker': 'Interviewer', 'en': 'What exactly did you do, and who else was involved?', 'ar': 'شنو درت بالضبط، وشكون كان معاك؟'},
        {'speaker': 'Candidate', 'en': 'I ran a cross-functional call with support and data, and we shipped a patch the same night.', 'ar': 'درت اجتماع بين الفرق مع الدعم والبيانات، وسلمنا إصلاح نفس الليلة.'},
        {'speaker': 'Interviewer', 'en': 'And the result? I am interested in the numbers, not only the story.', 'ar': 'والنتيجة؟ كنهمني الأرقام، ماشي غير الحكاية.'},
        {'speaker': 'Candidate', 'en': 'The launch happened on time, and failed payments dropped from nine percent to under one.', 'ar': 'الإطلاق وقع فوقعته، والدفعات الفاشلة هبطت من تسعة فالمية لأقل من واحد.'},
        {'speaker': 'Interviewer', 'en': 'Good. This role is hands-on, so how do you keep your technical skills sharp?', 'ar': 'مزيان. هاد الدور مباشر فالتنفيذ، إذن كيفاش كتحافظ على مهاراتك التقنية؟'},
        {'speaker': 'Candidate', 'en': 'I ship small internal tools every month, and I review code for two colleagues weekly.', 'ar': 'كنطور أدوات داخلية صغيرة كل شهر، وكنراجع الكود ديال جوج زملاء كل أسبوع.'},
        {'speaker': 'Interviewer', 'en': 'What would you need in the first month to feel productive?', 'ar': 'شنو غادي تحتاج فالشهر الأول باش تحس بالانتاجية؟'},
        {'speaker': 'Candidate', 'en': 'A clear onboarding plan, access to the codebase on day one, and a weekly slot with my line manager.', 'ar': 'خطة إدماج واضحة، والوصول للكود من النهار الأول، وموعد أسبوعي مع المسؤول المباشر.'},
        {'speaker': 'Interviewer', 'en': 'We will ask for two references. Is that fine with you?', 'ar': 'غادي نطلبو جوج توصيات. واش هادشي مزيان معاك؟'},
        {'speaker': 'Candidate', 'en': 'Yes, both from previous line managers who saw my track record directly.', 'ar': 'إيه، بجوج من مسؤولين سابقين شافو سجل الإنجازات ديالي مباشرة.'},
      ],
      exercises: [
        {
          'question': 'What should a strong answer to a competency question include?',
          'options': ['A real example with a measurable result', 'Only your opinion', 'A list of courses', 'The company history'],
          'correctIndex': 0,
          'explanation': 'سؤال الكفاءة كيتجاوب بمثال حقيقي ونتيجة قابلة للقياس.'
        },
        {
          'question': 'What is onboarding?',
          'options': ['The process of settling a new employee into the job', 'A job interview', 'A salary review', 'A reference letter'],
          'correctIndex': 0,
          'explanation': 'onboarding هو إدماج الموظف الجديد.'
        },
      ],
      usageNotesAr: [
        '"track record" = سجل الإنجازات، و"reference" = توصية.',
        '"hands-on" كتوصف الدور اللي فيه تنفيذ مباشر.',
        '"line manager" هو المسؤول المباشر، ماشي المدير العام.',
      ],
      commonMistakes: [
        {'wrong': 'I have a strong track of record.', 'right': 'I have a strong track record.', 'whyAr': 'التعبير الثابت هو "track record".'},
        {'wrong': 'My line manager is responsible of my team.', 'right': 'My line manager is responsible for my team.', 'whyAr': 'كنقولو "responsible for".'},
      ],
    ),
    // ==========================================
    // B2 EXTRA — 12. RESTAURANT: booking for a group
    // ==========================================
    const CurriculumLessonData(
      id: 'lsn_res_b2_3',
      topicKey: 'restaurant',
      topicNameAr: 'المطاعم وتناول الطعام',
      topicNameEn: 'Restaurant & Dining',
      lessonNumber: 7,
      cefrLevel: 'B2',
      titleAr: 'حجز لمجموعة: الشروط والتفاصيل الصغيرة',
      titleEn: 'Booking for a Group: Terms and Small Details',
      summaryAr: 'كيفاش تحجز لمجموعة كبيرة: الحد الأدنى للاستهلاك، الطلب المسبق، وغرامة ما حضرش.',
      objectiveAr: 'هدف الدرس: بعد هذا الدرس تقدر تحجز لمجموعة بالإنجليزية، تتفاوض على الشروط، وتسول على التفاصيل قبل ما تأكد.',
      vocabulary: [
        {'id': 'w_res_b2x_21', 'en': 'pre-order', 'ar': 'طلب مسبق', 'phonetic': '/ˌpriːˈɔː.dər/', 'example': 'For twelve people we ask for a pre-order.'},
        {'id': 'w_res_b2x_22', 'en': 'group booking', 'ar': 'حجز لمجموعة', 'phonetic': '/ɡruːp ˈbʊk.ɪŋ/', 'example': 'A group booking needs a card to hold the table.'},
        {'id': 'w_res_b2x_23', 'en': 'minimum spend', 'ar': 'الحد الأدنى للاستهلاك', 'phonetic': '/ˈmɪn.ɪ.məm spend/', 'example': 'The minimum spend is thirty euros per head.'},
        {'id': 'w_res_b2x_24', 'en': 'seating plan', 'ar': 'ترتيب الطاولات', 'phonetic': '/ˈsiː.tɪŋ plæn/', 'example': 'We can change the seating plan for a speech.'},
        {'id': 'w_res_b2x_25', 'en': 'no-show fee', 'ar': 'غرامة عدم الحضور', 'phonetic': '/ˈnəʊ ʃəʊ fiː/', 'example': 'A no-show fee applies to each empty seat.'},
        {'id': 'w_res_b2x_26', 'en': 'per head', 'ar': 'لكل واحد', 'phonetic': '/pɜː hed/', 'example': 'The set menu is forty euros per head.'},
        {'id': 'w_res_b2x_27', 'en': 'cancellation window', 'ar': 'المدة المسموحة للإلغاء', 'phonetic': '/ˌkæn.səlˈeɪ.ʃən ˈwɪn.dəʊ/', 'example': 'The cancellation window closes forty eight hours before.'},
        {'id': 'w_res_b2x_28', 'en': 'confirmation email', 'ar': 'إيميل التأكيد', 'phonetic': '/ˌkɒn.fəˈmeɪ.ʃən ˈiː.meɪl/', 'example': 'I will send the confirmation email with the terms.'},
      ],
      phrases: [
        {'en': 'What is the minimum spend for a group of fifteen?', 'ar': 'شنو الحد الأدنى للاستهلاك لمجموعة ديال خمسطاش؟'},
        {'en': 'We can pre-order two days in advance if that helps the kitchen.', 'ar': 'نقدرو نطلبو مسبقاً بجوج أيام إلا كان هادشي كيعاون المطبخ.'},
        {'en': 'Is the no-show fee charged per seat or for the whole table?', 'ar': 'غرامة عدم الحضور كتبدا على كل كرسي ولا على الطاولة كاملة؟'},
        {'en': 'Could you put the terms in the confirmation email?', 'ar': 'واش تقدر تحط الشروط فإيميل التأكيد؟'},
      ],
      dialogue: [
        {'speaker': 'Organiser', 'en': 'I would like to book a table for fifteen people on Saturday at eight.', 'ar': 'بغيت نحجز طاولة لخمستاش واحد نهار السبت ف التمنية.'},
        {'speaker': 'Manager', 'en': 'For a group that size we ask for a pre-order and a card to hold the booking.', 'ar': 'لمجموعة بحال هادي كنطلبو طلب مسبق وبطاقة باش نمسكو الحجز.'},
        {'speaker': 'Organiser', 'en': 'That is fine. What is the minimum spend, and is it per head?', 'ar': 'هاداك مزيان. شنو الحد الأدنى للاستهلاك، وواش لكل واحد؟'},
        {'speaker': 'Manager', 'en': 'Thirty five euros per head, drinks included, and the set menu is forty.', 'ar': 'خمسة وتلاتين يورو لكل واحد، المشروبات داخلين، والقائمة الثابتة أربعين.'},
        {'speaker': 'Organiser', 'en': 'And if two people cancel on the day, what happens?', 'ar': 'وإلا لغاو جوج ناس فنهار الميعاد، شنو كيوقع؟'},
        {'speaker': 'Manager', 'en': 'A no-show fee of fifteen euros per empty seat, but only inside the cancellation window.', 'ar': 'غرامة عدم حضور خمسطاش يورو على كل كرسي خاوي، ولكن غير داخل مدة الإلغاء.'},
        {'speaker': 'Organiser', 'en': 'How long is that window exactly?', 'ar': 'شحال بالضبط هاد المدة؟'},
        {'speaker': 'Manager', 'en': 'Forty eight hours before the booking, so Thursday evening for Saturday.', 'ar': 'تمنية وأربعين ساعة قبل الحجز، إذن الخميس فالليل على السبت.'},
        {'speaker': 'Organiser', 'en': 'Understood. Can we change the seating plan to leave space for a short speech?', 'ar': 'مفهوم. واش نقدر نبدل ترتيب الطاولات باش نخليو بلاصة لشي كلمة قصيرة؟'},
        {'speaker': 'Manager', 'en': 'Of course. Send the pre-order by Thursday, and I will email the terms today.', 'ar': 'طبعاً. صيفط الطلب المسبق قبل الخميس، وغادي نصيفط ليك الشروط اليوم.'},
        {'speaker': 'Organiser', 'en': 'Perfect. Please include the cancellation window in the confirmation email.', 'ar': 'مزيان. عافاك حط مدة الإلغاء فإيميل التأكيد.'},
      ],
      exercises: [
        {
          'question': 'You cancel two seats three days before. Are you charged?',
          'options': ['No, because you are outside the cancellation window', 'Yes, always', 'Only if you cancel on the day', 'Only for drinks'],
          'correctIndex': 0,
          'explanation': 'مدة الإلغاء تمنية وأربعين ساعة، إذن الإلغاء قبل تلات أيام بلا غرامة.'
        },
        {
          'question': 'What does the minimum spend mean for a group?',
          'options': ['The least the group must spend in total', 'The smallest table available', 'The deposit for the booking', 'The price of one set menu'],
          'correctIndex': 0,
          'explanation': 'minimum spend = الحد الأدنى اللي خاص المجموعة تصرفو.'
        },
      ],
      usageNotesAr: [
        '"per head" = لكل واحد، و"per seat" = لكل كرسي.',
        '"pre-order" كتعني الطلب قبل الميعاد، وكتستعمل بزاف فالمجموعات.',
        '"no-show" = اللي ما حضرش بلا ما يخبر.',
      ],
      commonMistakes: [
        {'wrong': 'The menu is forty euros for head.', 'right': 'The menu is forty euros per head.', 'whyAr': 'التعبير هو "per head".'},
        {'wrong': 'We are fifteen persons.', 'right': 'There are fifteen of us.', 'whyAr': 'كنقولو "fifteen of us" ماشي "fifteen persons".'},
      ],
    ),

    // ==========================================
    // B2 EXTRA — 13. HOTEL: reviews and reputation
    // ==========================================
    const CurriculumLessonData(
      id: 'lsn_ht_b2_3',
      topicKey: 'hotel',
      topicNameAr: 'الفنادق والإقامة',
      topicNameEn: 'Hotel & Accommodation',
      lessonNumber: 8,
      cefrLevel: 'B2',
      titleAr: 'التقييمات: كيفاش كتجاوب على راي الضيف',
      titleEn: 'Reviews and Reputation: Answering Guest Feedback',
      summaryAr: 'كيفاش تقرا تقييم، تفرق بين الشكوى العادلة والظالمة، وترد رد مهني كيرجع الثقة.',
      objectiveAr: 'هدف الدرس: بعد هذا الدرس تقدر تكتب رد مهني على تقييم بالإنجليزية، وتشرح شنو درتو باش تحلو المشكل.',
      vocabulary: [
        {'id': 'w_ht_b2x_21', 'en': 'review score', 'ar': 'نقطة التقييم', 'phonetic': '/rɪˈvjuː skɔː/', 'example': 'The review score dropped to eight point one.'},
        {'id': 'w_ht_b2x_22', 'en': 'verified stay', 'ar': 'إقامة مؤكدة', 'phonetic': '/ˈver.ɪ.faɪd steɪ/', 'example': 'Only a verified stay can leave a review here.'},
        {'id': 'w_ht_b2x_23', 'en': 'rating', 'ar': 'تنقيط', 'phonetic': '/ˈreɪ.tɪŋ/', 'example': 'The rating for cleanliness is the weakest.'},
        {'id': 'w_ht_b2x_24', 'en': 'response time', 'ar': 'سرعة الرد', 'phonetic': '/rɪˈspɒns taɪm/', 'example': 'Our response time to reviews is under two days.'},
        {'id': 'w_ht_b2x_25', 'en': 'service recovery', 'ar': 'تصحيح الخدمة بعد الخطأ', 'phonetic': '/ˈsɜː.vɪs rɪˈkʌv.ər.i/', 'example': 'Good service recovery turns a complaint into a repeat guest.'},
        {'id': 'w_ht_b2x_26', 'en': 'repeat guest', 'ar': 'ضيف كيرجع', 'phonetic': '/rɪˈpiːt ɡest/', 'example': 'Forty percent of our bookings are repeat guests.'},
        {'id': 'w_ht_b2x_27', 'en': 'loyalty tier', 'ar': 'مستوى فبرنامج الولاء', 'phonetic': '/ˈlɔɪ.əl.ti tɪə/', 'example': 'Gold is the highest loyalty tier we offer.'},
        {'id': 'w_ht_b2x_28', 'en': 'public reply', 'ar': 'رد علني', 'phonetic': '/ˈpʌb.lɪk rɪˈplaɪ/', 'example': 'Write the public reply in English and Arabic.'},
      ],
      phrases: [
        {'en': 'Thank you for the detailed feedback about the noise.', 'ar': 'شكراً على الملاحظات المفصلة على الضجيج.'},
        {'en': 'We have changed the night shift to answer faster.', 'ar': 'بدلنا الفريق الليلي باش نجاوبو بسرعة.'},
        {'en': 'I would like to invite you back for one night.', 'ar': 'بغيت نعرض عليك ترجع لليلة وحدة.'},
        {'en': 'Could we take this conversation to email?', 'ar': 'واش نقدر ننقلو هاد الحوار للإيميل؟'},
      ],
      dialogue: [
        {'speaker': 'Manager', 'en': 'A guest gave us a five for cleanliness and mentioned the corridor noise.', 'ar': 'ضيف عطانا خمسة فالنقاوة وهضر على الضجيج فالكوريدور.'},
        {'speaker': 'Colleague', 'en': 'Is it a verified stay? I want to check what room he had.', 'ar': 'واش إقامة مؤكدة؟ بغيت نشوف أشمن غرفة كان فيها.'},
        {'speaker': 'Manager', 'en': 'It is, and he stayed in two oh eight next to the lift shaft.', 'ar': 'إيه، وبات ف جوج مية وتمنية حدا بئر الأسانسير.'},
        {'speaker': 'Colleague', 'en': 'Then the noise complaint is fair. The rating is not about the staff.', 'ar': 'إذن الشكوى على الضجيج عادلة. التنقيط ماشي على الفريق.'},
        {'speaker': 'Manager', 'en': 'Agreed. What is our response time for reviews this month?', 'ar': 'متفقين. شنو سرعة الرد ديالنا على التقييمات هاد الشهر؟'},
        {'speaker': 'Colleague', 'en': 'Under two days on average, but this one has waited four.', 'ar': 'أقل من جوج أيام فالمعدل، ولكن هادا تسنى أربعة.'},
        {'speaker': 'Manager', 'en': 'Then write the public reply today: thank him, admit the noise, explain the fix.', 'ar': 'إذن كتب الرد العلني اليوم: شكرو، عترف بالضجيج، وشرح الإصلاح.'},
        {'speaker': 'Colleague', 'en': 'And should we offer something as service recovery?', 'ar': 'وواش نعرضو شي حاجة كتصحيح للخدمة؟'},
        {'speaker': 'Manager', 'en': 'One complimentary night in a quiet room, and move him up a loyalty tier.', 'ar': 'ليلة مجانية فغرفة هادية، ونطلعوه مستوى فبرنامج الولاء.'},
        {'speaker': 'Colleague', 'en': 'Good. I will also ask the maintenance team to fix the lift door this week.', 'ar': 'مزيان. وغادي نسول فريق الصيانة يصلح باب الأسانسير هاد الأسبوع.'},
        {'speaker': 'Manager', 'en': 'Perfect. Repeat guests read these replies, so the tone matters more than the apology.', 'ar': 'مزيان. الضيوف اللي كيرجعو كيقراو هاد الردود، إذن الأسلوب أهم من الاعتذار.'},
      ],
      exercises: [
        {
          'question': 'A guest complains about noise from a room next to the lift. What makes the complaint fair?',
          'options': ['The room was genuinely noisy', 'The guest paid less', 'The review was long', 'The guest is new'],
          'correctIndex': 0,
          'explanation': 'الشكوى عادلة حيت الغرفة كانت فعلاً حدا الأسانسير.'
        },
        {
          'question': 'What is service recovery?',
          'options': ['Fixing the problem and winning the guest back after a mistake', 'Deleting a bad review', 'Changing the room rate', 'Training the reception team'],
          'correctIndex': 0,
          'explanation': 'service recovery = تصلح الخطأ وترجع ثقة الضيف.'
        },
      ],
      usageNotesAr: [
        '"rating" هو التنقيط، و"review" هو التقييم المكتوب.',
        '"verified stay" كتعني أن الضيف بات فعلاً فالفندق.',
        '"repeat guest" هو الضيف اللي كيرجع، وهادشي كيتحسب فالربح.',
      ],
      commonMistakes: [
        {'wrong': 'We answered on the review in one day.', 'right': 'We replied to the review in one day.', 'whyAr': 'كنقولو "reply to a review".'},
        {'wrong': 'The guest gave us a note of five.', 'right': 'The guest gave us a rating of five.', 'whyAr': '"note" كتستعمل فالمدرسة، وهنا "rating".'},
      ],
    ),

    // ==========================================
    // B2 EXTRA — 14. SHOPPING: repairs and warranty claims
    // ==========================================
    const CurriculumLessonData(
      id: 'lsn_sh_b2_3',
      topicKey: 'shopping',
      topicNameAr: 'التسوق والمتاجر',
      topicNameEn: 'Shopping & Stores',
      lessonNumber: 8,
      cefrLevel: 'B2',
      titleAr: 'الإصلاح والضمان: منين تسلم السلعة للمصلح',
      titleEn: 'Repairs and Warranty Claims: Handing the Item In',
      summaryAr: 'كيفاش تسلم سلعة للإصلاح، تعرف واش مازال فالضمان، وتسول على المدة والثمن.',
      objectiveAr: 'هدف الدرس: بعد هذا الدرس تقدر تسلم سلعة للإصلاح بالإنجليزية، وتسول على الضمان والمدة والثمن بلا ما تتغلب.',
      vocabulary: [
        {'id': 'w_sh_b2x_21', 'en': 'repair centre', 'ar': 'مركز الإصلاح', 'phonetic': '/rɪˈpeə ˈsen.tər/', 'example': 'The repair centre is behind the main shop.'},
        {'id': 'w_sh_b2x_22', 'en': 'fault report', 'ar': 'تقرير العيب', 'phonetic': '/fɔːlt rɪˈpɔːt/', 'example': 'Write a short fault report with the symptoms.'},
        {'id': 'w_sh_b2x_23', 'en': 'turnaround time', 'ar': 'مدة الإصلاح', 'phonetic': '/ˈtɜːn.ə.raʊnd taɪm/', 'example': 'The turnaround time is five working days.'},
        {'id': 'w_sh_b2x_24', 'en': 'spare part', 'ar': 'قطعة غيار', 'phonetic': '/speə pɑːt/', 'example': 'They are waiting for a spare part from the factory.'},
        {'id': 'w_sh_b2x_25', 'en': 'out of warranty', 'ar': 'خارج الضمان', 'phonetic': '/aʊt əv ˈwɒr.ən.ti/', 'example': 'The screen repair is out of warranty, so it is charged.'},
        {'id': 'w_sh_b2x_26', 'en': 'loan unit', 'ar': 'جهاز مؤقت بديل', 'phonetic': '/ləʊn ˈjuː.nɪt/', 'example': 'They gave me a loan unit while mine is repaired.'},
        {'id': 'w_sh_b2x_27', 'en': 'shipping label', 'ar': 'ملصق الإرسال', 'phonetic': '/ˈʃɪp.ɪŋ ˈleɪ.bəl/', 'example': 'Print the shipping label and drop the parcel at the counter.'},
        {'id': 'w_sh_b2x_28', 'en': 'diagnostic fee', 'ar': 'ثمن الفحص', 'phonetic': '/ˌdaɪ.əɡˈnɒs.tɪk fiː/', 'example': 'The diagnostic fee is refunded if you accept the repair.'},
      ],
      phrases: [
        {'en': 'Is the repair still covered by the warranty?', 'ar': 'واش الإصلاح مازال داخل فالضمان؟'},
        {'en': 'How long is the turnaround time, and can I get a loan unit?', 'ar': 'شحال مدة الإصلاح، وواش نقدر ناخد جهاز مؤقت؟'},
        {'en': 'The diagnostic fee should not be charged twice.', 'ar': 'ثمن الفحص ما خاصوش يتحسب جوج مرات.'},
        {'en': 'Could you put the fault report in writing?', 'ar': 'واش تقدر تكتب تقرير العيب؟'},
      ],
      dialogue: [
        {'speaker': 'Customer', 'en': 'My laptop stopped charging two weeks after I bought it.', 'ar': 'اللابتوب ديالي حبس كيشارجي جوج أسابيع من بعد ما شريتو.'},
        {'speaker': 'Technician', 'en': 'That is inside the warranty, so the repair is free. Let me write the fault report.', 'ar': 'هادا داخل فالضمان، إذن الإصلاح مجاني. خليني نكتب تقرير العيب.'},
        {'speaker': 'Customer', 'en': 'What is the turnaround time, and do you have the spare part here?', 'ar': 'شحال مدة الإصلاح، وواش عندكم قطعة الغيار هنا؟'},
        {'speaker': 'Technician', 'en': 'Five working days if the part is in stock, otherwise two weeks from the factory.', 'ar': 'خمسة أيام عمل إلا كانت القطعة فالمخزن، وإلا جوج أسابيع من المصنع.'},
        {'speaker': 'Customer', 'en': 'Two weeks is too long for my work. Can I have a loan unit?', 'ar': 'جوج أسابيع طويلة بزاف على الخدمة ديالي. واش نقدر ناخد جهاز مؤقت؟'},
        {'speaker': 'Technician', 'en': 'We offer a loan unit for business customers, and I can add a note to your file.', 'ar': 'كنعطيو جهاز مؤقت للزبناء ديال الشركات، ونقدر نزيد ملاحظة فالملف ديالك.'},
        {'speaker': 'Customer', 'en': 'Thank you. Is there any diagnostic fee at the end?', 'ar': 'شكراً. واش كاين شي ثمن فحص فالأخير؟'},
        {'speaker': 'Technician', 'en': 'Only if the fault is out of warranty, and it is refunded if you accept the repair.', 'ar': 'غير إلا كان العيب خارج الضمان، وكيترجع إلا قبلتي الإصلاح.'},
        {'speaker': 'Customer', 'en': 'And if you cannot repair it, do I get a replacement?', 'ar': 'وإلا ما قدرتوش تصلحوه، واش كناخد بديل؟'},
        {'speaker': 'Technician', 'en': 'After two failed repairs we replace the unit, and we send you a shipping label for the old one.', 'ar': 'من بعد جوج محاولات فاشلة كنبدلو الجهاز، وكنصيفطو ليك ملصق الإرسال ديال القديم.'},
        {'speaker': 'Customer', 'en': 'Good. Please send the fault report and the reference number by email.', 'ar': 'مزيان. عافاك صيفط تقرير العيب ورقم الملف بالإيميل.'},
      ],
      exercises: [
        {
          'question': 'The repair is inside the warranty. What do you normally pay?',
          'options': ['Nothing for the repair', 'The diagnostic fee only', 'Half the price', 'The shipping cost'],
          'correctIndex': 0,
          'explanation': 'داخل الضمان الإصلاح مجاني.'
        },
        {
          'question': 'What is a loan unit?',
          'options': ['A temporary device while yours is repaired', 'A cheaper model you buy', 'A spare part', 'A returned item'],
          'correctIndex': 0,
          'explanation': 'loan unit = جهاز مؤقت كتعارو فمدة الإصلاح.'
        },
      ],
      usageNotesAr: [
        '"in warranty" / "out of warranty" = داخل ولا خارج الضمان.',
        '"turnaround time" هي المدة من التسليم حتى الإصلاح.',
        '"diagnostic fee" هو ثمن الفحص، وكيترجع عادة إلا قبلتي الإصلاح.',
      ],
      commonMistakes: [
        {'wrong': 'The laptop is in warranty until two years.', 'right': 'The laptop is under warranty for two years.', 'whyAr': 'كنقولو "under warranty for two years".'},
        {'wrong': 'I repaired my laptop at the shop.', 'right': 'I had my laptop repaired at the shop.', 'whyAr': 'إلا شي واحد آخر دار الإصلاح، كنستعملو "have something repaired".'},
      ],
    ),

    // ==========================================
    // B2 EXTRA — 15. HEALTH: understanding test results
    // ==========================================
    const CurriculumLessonData(
      id: 'lsn_hl_b2_3',
      topicKey: 'health',
      topicNameAr: 'الصحة والعيادة',
      topicNameEn: 'Health & Fitness',
      lessonNumber: 8,
      cefrLevel: 'B2',
      titleAr: 'فهم نتائج التحاليل وسؤال الطبيب',
      titleEn: 'Understanding Test Results and Asking the Doctor',
      summaryAr: 'كيفاش تقرا نتيجة تحليل، تسول على المعدل الطبيعي، وتطلب رأي ثاني بلا ما تخاف.',
      objectiveAr: 'هدف الدرس: بعد هذا الدرس تقدر تسول على نتائج التحاليل بالإنجليزية، تفهم المعدل الطبيعي، وتطلب رأياً ثانياً.',
      vocabulary: [
        {'id': 'w_hl_b2x_21', 'en': 'test result', 'ar': 'نتيجة التحليل', 'phonetic': '/test rɪˈzʌlt/', 'example': 'The test result arrived on my phone this morning.'},
        {'id': 'w_hl_b2x_22', 'en': 'normal range', 'ar': 'المعدل الطبيعي', 'phonetic': '/ˈnɔː.məl reɪndʒ/', 'example': 'Your iron is just below the normal range.'},
        {'id': 'w_hl_b2x_23', 'en': 'heart rate', 'ar': 'نبضات القلب', 'phonetic': '/hɑːt reɪt/', 'example': 'His heart rate returns to normal after ten minutes.'},
        {'id': 'w_hl_b2x_24', 'en': 'cholesterol', 'ar': 'الكوليسترول', 'phonetic': '/kəˈles.tər.ɒl/', 'example': 'The cholesterol reading needs a second test.'},
        {'id': 'w_hl_b2x_25', 'en': 'x-ray', 'ar': 'أشعة إكس', 'phonetic': '/ˈeks.reɪ/', 'example': 'The x-ray showed a small fracture.'},
        {'id': 'w_hl_b2x_26', 'en': 'second opinion', 'ar': 'رأي طبي ثاني', 'phonetic': '/ˌsek.ənd əˈpɪn.jən/', 'example': 'I asked for a second opinion before the operation.'},
        {'id': 'w_hl_b2x_27', 'en': 'specialist', 'ar': 'طبيب مختص', 'phonetic': '/ˈspeʃ.əl.ɪst/', 'example': 'The specialist sees patients on Tuesdays.'},
        {'id': 'w_hl_b2x_28', 'en': 'discharge', 'ar': 'خروج من المستشفى', 'phonetic': '/dɪsˈtʃɑːdʒ/', 'example': 'The discharge papers explain the next steps.'},
      ],
      phrases: [
        {'en': 'Could you explain what is outside the normal range?', 'ar': 'واش تقدر تشرح ليا شنو خارج المعدل الطبيعي؟'},
        {'en': 'Do I need a second test before we decide anything?', 'ar': 'واش خاصني تحليل ثاني قبل ما نقررو شي حاجة؟'},
        {'en': 'I would like a second opinion from a specialist.', 'ar': 'بغيت رأي طبي ثاني من طبيب مختص.'},
        {'en': 'What should I watch for after the discharge?', 'ar': 'شنو خاصني نراقب من بعد الخروج من المستشفى؟'},
      ],
      dialogue: [
        {'speaker': 'Patient', 'en': 'I received the test result on my phone, but I do not understand the numbers.', 'ar': 'توصلت بنتيجة التحليل فالتيليفون، ولكن ما فهمتش الأرقام.'},
        {'speaker': 'Doctor', 'en': 'Which value worries you the most?', 'ar': 'أشمن رقم كيقلقك أكثر؟'},
        {'speaker': 'Patient', 'en': 'The cholesterol, because it is marked in red.', 'ar': 'الكوليسترول، حيت مكتوب بالأحمر.'},
        {'speaker': 'Doctor', 'en': 'It is slightly above the normal range, but not alarming on its own.', 'ar': 'فوق المعدل الطبيعي بشوية، ولكن ماشي مقلق بوحدو.'},
        {'speaker': 'Patient', 'en': 'And the blood pressure reading in the clinic was high too.', 'ar': 'وحتى ضغط الدم فالمركز كان عالي.'},
        {'speaker': 'Doctor', 'en': 'One high reading means little. We will measure it three times next week.', 'ar': 'قياس واحد عالي ما كيعنيش بزاف. غادي نقيسوه تلات مرات الأسبوع الجاي.'},
        {'speaker': 'Patient', 'en': 'Do I need a scan or more blood tests?', 'ar': 'واش خاصني سكانير ولا تحاليل أخرى؟'},
        {'speaker': 'Doctor', 'en': 'Not now. Change the diet for six weeks and repeat the test.', 'ar': 'ماشي دابا. بدل الأكل لستة أسابيع وعاود التحليل.'},
        {'speaker': 'Patient', 'en': 'If the result is the same, would you refer me to a specialist?', 'ar': 'إلا كانت النتيجة نفسها، واش غادي تحيلني على طبيب مختص؟'},
        {'speaker': 'Doctor', 'en': 'Yes, and you can also ask for a second opinion before any treatment.', 'ar': 'إيه، وتقدر تطلب رأي طبي ثاني قبل أي علاج.'},
        {'speaker': 'Patient', 'en': 'Thank you. My father was discharged last month and I worry about the same thing.', 'ar': 'شكراً. باباتي خرج من المستشفى الشهر اللي فات وكنقلق من نفس الحاجة.'},
      ],
      exercises: [
        {
          'question': 'A value is slightly above the normal range. What does that mean?',
          'options': ['It is a little higher than the healthy range', 'It is dangerous', 'The test failed', 'It is below the range'],
          'correctIndex': 0,
          'explanation': 'normal range هو المعدل الطبيعي، وفوقه بشوية ماشي بالضرورة خطر.'
        },
        {
          'question': 'You want another doctor to look at your file. What do you ask for?',
          'options': ['A second opinion', 'A discharge', 'A scan', 'A test result'],
          'correctIndex': 0,
          'explanation': 'second opinion = رأي طبي ثاني.'
        },
      ],
      usageNotesAr: [
        '"test result" هي النتيجة، و"reading" هي الرقم اللي خرج فالقياس.',
        '"normal range" هو المعدل الطبيعي، و"above/below the range" = فوق ولا تحت.',
        '"second opinion" كتطلبها بلباقة من الطبيب، وماشي عيب.',
      ],
      commonMistakes: [
        {'wrong': 'The results are in the normal range.', 'right': 'The results are within the normal range.', 'whyAr': 'كنقولو "within the normal range".'},
        {'wrong': 'I want to take a second opinion.', 'right': 'I want to get a second opinion.', 'whyAr': 'التعبير هو "get a second opinion".'},
      ],
    ),
  ];
}
