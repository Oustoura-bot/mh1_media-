import '../../../../core/enums/cefr_level.dart';
import '../../../../domain/models/writing_models.dart';

/// موضوعات «كتابة فقرة»: موضوع واحد لكل مستوى من A1 حتى C1.
///
/// كلشي محلي (بلا إنترنت وبلا أي API): الموضوع، القالب، الكلمات، والفقرة
/// النموذجية كاملين فهاد الملف. الكلمات المفتاحية كلها من مفردات التطبيق
/// (`VocabularyIndex`)، والروابط هي نفسها اللي كيتعلمها فالدروس.
class ParagraphWritingData {
  const ParagraphWritingData._();

  /// المستويات اللي عندها موضوع كتابة، من السهل للصعب.
  static const List<CefrLevel> levels = [
    CefrLevel.a1,
    CefrLevel.a2,
    CefrLevel.b1,
    CefrLevel.b2,
    CefrLevel.c1,
  ];

  /// الروابط المقترحة: نفس الترتيب اللي كيتعلمو بيه فالدروس.
  static const List<String> linkWords = ['first', 'because', 'but', 'finally'];

  /// القالب واحد فكل المستويات: جملة رئيسية + جوج دعم + ختام.
  static const List<ParagraphStructureStep> structure = [
    ParagraphStructureStep(
      labelAr: 'الجملة الرئيسية',
      hintAr: 'جملة وحدة كتعرف فيها على الموضوع: على من ولا على شنو غادي تهضر.',
    ),
    ParagraphStructureStep(
      labelAr: 'جملة دعم 1',
      hintAr: 'تفصيل أول: مثال ولا حقيقة كتسند بيها الفكرة الرئيسية.',
    ),
    ParagraphStructureStep(
      labelAr: 'جملة دعم 2',
      hintAr: 'تفصيل ثاني: زيد معلومة أخرى، وربطها ب «but» ولا «because».',
    ),
    ParagraphStructureStep(
      labelAr: 'الجملة الختامية',
      hintAr: 'جملة كتجمع الفكرة وكتسالي بيها الفقرة (بدا ب «Finally»).',
    ),
  ];

  /// المواضيع: موضوع واحد لكل مستوى.
  static const List<ParagraphTask> tasks = [
    // ------------------------------- A1 -------------------------------
    ParagraphTask(
      id: 'writing_a1_family',
      level: CefrLevel.a1,
      topicAr: 'كتب فقرة على عائلتك',
      topicEn: 'My family',
      guideAr: 'حكي على العائلة ديالك: شكون فيهم، شنو كيديرو، وعلاش كتفرح ملي '
          'كتكون معاهم. استعمل جمل قصيرة وواضحة.',
      structure: structure,
      keyWords: ['family', 'mother', 'father', 'sister', 'house', 'happy'],
      minWords: 35,
      maxWords: 60,
      minKeyWords: 3,
      modelParagraph: [
        ModelSentence(
          en: 'My family is small: my mother, my father, my sister and me.',
          ar: 'عائلتي صغيرة: أمي، أبي، أختي وأنا.',
        ),
        ModelSentence(
          en: 'First, my mother works in a school and my sister studies at home.',
          ar: 'أولا، أمي كتخدم فمدرسة وأختي كتقرا فالدار.',
        ),
        ModelSentence(
          en: 'My father works in a shop, but he cooks dinner every Friday.',
          ar: 'أبي كيخدم فحانوت، ولكن كيطيب العشا كل جمعة.',
        ),
        ModelSentence(
          en: 'Finally, I am happy in my house because we talk every evening.',
          ar: 'فالأخير، أنا فرحان فداري حيت كنتكلمو كل عشية.',
        ),
      ],
    ),
    // ------------------------------- A2 -------------------------------
    ParagraphTask(
      id: 'writing_a2_weekend',
      level: CefrLevel.a2,
      topicAr: 'كتب فقرة على الروتين ديالك فالويكند',
      topicEn: 'My weekend routine',
      guideAr: 'وصف لنا الويكند ديالك من الصباح حتى الليل: شنو كتدير، مع شكون، '
          'وعلاش كتحب هاد النهارين.',
      structure: structure,
      keyWords: ['weekend', 'morning', 'cook', 'dinner', 'plan', 'tired'],
      minWords: 45,
      maxWords: 75,
      minKeyWords: 3,
      modelParagraph: [
        ModelSentence(
          en: 'On the weekend I do not use an alarm, and my morning starts late.',
          ar: 'فالويكند ما كنتستعملش المنبه، والصباح ديالي كيبدا متأخر.',
        ),
        ModelSentence(
          en: 'First, I cook a big dinner with my mother and we eat together.',
          ar: 'أولا، كنتطيب عشا كبير مع أمي وكنّاكلو مع بعضنا.',
        ),
        ModelSentence(
          en: 'In the afternoon I buy bread and fruit, because the shops are cheap.',
          ar: 'فالعشية كنشري الخبز والفاكية، حيت الحوانت رخاص.',
        ),
        ModelSentence(
          en: 'I plan the next week in the evening, but I am always tired.',
          ar: 'كنخطط للأسبوع الجاي فالليل، ولكن دايما كنكون عيان.',
        ),
        ModelSentence(
          en: 'Finally, I sleep early and I start Monday with a clear head.',
          ar: 'فالأخير، كنعس بكري وكنبدا الاثنين براس صافي.',
        ),
      ],
    ),
    // ------------------------------- B1 -------------------------------
    ParagraphTask(
      id: 'writing_b1_project',
      level: CefrLevel.b1,
      topicAr: 'كتب فقرة على مشروع صعيب فالخدمة',
      topicEn: 'A difficult project at work',
      guideAr: 'حكي على مشروع ولا خدمة كانت صعيبة: شنو كان صعيب، كيفاش نظمتي '
          'الوقت، وشنو تعلمتي منو.',
      structure: structure,
      keyWords: ['deadline', 'meeting', 'budget', 'feedback', 'schedule', 'job'],
      minWords: 50,
      maxWords: 90,
      minKeyWords: 4,
      modelParagraph: [
        ModelSentence(
          en: 'Last month my job became difficult because our team had a short deadline.',
          ar: 'الشهر اللي فات الخدمة ديالي ولات صعيبة حيت الفريق كان عندو أجل قصير.',
        ),
        ModelSentence(
          en: 'First, we had one long meeting and we wrote the budget and the schedule on the board.',
          ar: 'أولا، دارنا اجتماع طويل وكتبنا الميزانية والجدول فالطابلو.',
        ),
        ModelSentence(
          en: 'Our manager gave us feedback every Friday, but he changed the plan twice.',
          ar: 'المسؤول عطانا ملاحظات كل جمعة، ولكن بدل الخطة جوج مرات.',
        ),
        ModelSentence(
          en: 'Finally, we sent the project on time, because everyone checked the small details.',
          ar: 'فالأخير، صيفطنا المشروع فالوقت، حيت كل واحد تشيك على التفاصيل الصغيرة.',
        ),
      ],
    ),
    // ------------------------------- B2 -------------------------------
    ParagraphTask(
      id: 'writing_b2_decision',
      level: CefrLevel.b2,
      topicAr: 'كتب فقرة على قرار صعيب خديتيه',
      topicEn: 'A difficult decision',
      guideAr: 'وصف قرار صعيب خدايتيه (فالخدمة ولا فالدراسة): شنو خلاك تفكر، '
          'شنو شفت قبل ما تقرر، وشنو كان النتيجة.',
      structure: structure,
      keyWords: ['opinion', 'reference', 'resolve', 'revise', 'negotiation', 'priority'],
      minWords: 55,
      maxWords: 105,
      minKeyWords: 4,
      modelParagraph: [
        ModelSentence(
          en: 'Two years ago I had to make a decision at work, and I was not ready for it.',
          ar: 'جوج سنين هادي كان خاصني ناخد قرار فالخدمة، وما كنتش واجد ليه.',
        ),
        ModelSentence(
          en: 'First, I asked two colleagues for their opinion, because my own view was too narrow.',
          ar: 'أولا، سولت جوج من صحابي على الرأي ديالهم، حيت الرأي ديالي كان ضيق بزاف.',
        ),
        ModelSentence(
          en: 'I read every reference they gave me, and I revised my plan three times.',
          ar: 'قريت كل مرجع عطاوني، وعدلت الخطة ديالي تلات مرات.',
        ),
        ModelSentence(
          en: 'There was a real negotiation with my manager, but he accepted my priority in the end.',
          ar: 'كان تفاوض حقيقي مع المسؤول ديالي، ولكن فالأخير قبل الأولوية ديالي.',
        ),
        ModelSentence(
          en: 'Finally, I resolved the problem without a dispute, because I listened more than I spoke.',
          ar: 'فالأخير، حليت المشكل بلا خلاف، حيت سمعت أكثر مما هدرت.',
        ),
      ],
    ),
    // ------------------------------- C1 -------------------------------
    ParagraphTask(
      id: 'writing_c1_habit',
      level: CefrLevel.c1,
      topicAr: 'كتب فقرة على فكرة ولا عادة خاصها تبدل فالمجتمع',
      topicEn: 'A habit that should change',
      guideAr: 'ختار فكرة ولا عادة منتشرة فالمجتمع وشرح علاش خاصها تبدل: '
          'شنو كيتفترض الناس، شنو النتيجة، وشنو البديل.',
      structure: structure,
      keyWords: ['premise', 'framework', 'implication', 'refute', 'resilience', 'concede'],
      minWords: 60,
      maxWords: 130,
      minKeyWords: 4,
      modelParagraph: [
        ModelSentence(
          en: 'The premise that people simply refuse to change is convenient, but the evidence rarely supports it.',
          ar: 'الفكرة اللي كتقول بلي الناس غير كيرفضو التبديل مريحة، ولكن الدليل قل ما كيسندها.',
        ),
        ModelSentence(
          en: 'First, any honest framework has to name the real constraints instead of the comfortable ones.',
          ar: 'أولا، أي إطار صادق خاصو يسمي القيود الحقيقية ماشي اللي مرتاحين بيها.',
        ),
        ModelSentence(
          en: 'Because a local consensus is fragile, the implication is that outsiders should listen before they recommend.',
          ar: 'حيت التوافق المحلي هش، فالنتيجة هي بلي اللي جاي من برا خاصو يسمع قبل ما ينصح.',
        ),
        ModelSentence(
          en: 'I would refute the claim that resilience is a personal quality, since it depends on the structures around us.',
          ar: 'أنا كنرفض الفكرة بلي الصمود صفة شخصية، حيت كيتعلق بالبنيات اللي حولينا.',
        ),
        ModelSentence(
          en: 'Finally, when a small failure is discussed openly, the community concedes its limits and learns faster.',
          ar: 'فالأخير، ملي كيتناقش فشل صغير بشفافية، المجتمع كيعترف بالحدود ديالو وكيتعلم بسرعة.',
        ),
      ],
    ),
  ];

  /// موضوع المستوى، ولا `null` إلا ما كانش (C2 ما عندوش موضوع دابا).
  static ParagraphTask? forLevel(CefrLevel level) {
    for (final task in tasks) {
      if (task.level == level) return task;
    }
    return null;
  }

  static ParagraphTask? findById(String id) {
    for (final task in tasks) {
      if (task.id == id) return task;
    }
    return null;
  }
}
