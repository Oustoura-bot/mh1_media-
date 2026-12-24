import '../../core/enums/cefr_level.dart';

/// خطوة من قالب الفقرة: عنوان قصير بالعربية + شنو خاص يتكتب فيها.
class ParagraphStructureStep {
  final String labelAr;
  final String hintAr;

  const ParagraphStructureStep({
    required this.labelAr,
    required this.hintAr,
  });
}

/// جملة من الفقرة النموذجية: الإنجليزية + الترجمة بالدارجة.
class ModelSentence {
  final String en;
  final String ar;

  const ModelSentence({required this.en, required this.ar});
}

/// مجموعة روابط عندها نفس الوظيفة (ترتيب، زيادة، مثال، تناقض، نتيجة).
class ParagraphConnectorGroup {
  final String labelAr;
  final String hintAr;
  final List<String> items;

  const ParagraphConnectorGroup({
    required this.labelAr,
    required this.hintAr,
    required this.items,
  });
}

/// نوع الفقرة: البنية، الروابط، النموذج، والأخطاء الشائعة.
///
/// هادشي هو «الدرس»: كيفاش كتكتب فقرة حجاجية، وصفية، سردية، تفسيرية، ولا
/// فقرة رأي — ماشي غير عدد الكلمات.
class ParagraphType {
  final String code;

  /// «حجاجية»، «وصفية»… كيبان فالأزرار.
  final String labelAr;
  final String labelEn;

  /// شرح قصير بالدارجة: شنو هي هاد الفقرة.
  final String descAr;

  /// فين كتستعملها (الامتحان، المدرسة) — باش المتعلم يعرف علاش كيتعلمها.
  final String whenAr;

  /// خطوات البنية بالترتيب.
  final List<ParagraphStructureStep> structure;

  /// الروابط مقسومة بالوظيفة (ترتيب، مثال، تناقض…).
  final List<ParagraphConnectorGroup> connectorGroups;

  /// عنوان الفقرة النموذجية بالعربية (بحال «نموذج: الهاتف فالقسم»).
  final String modelTitleAr;

  /// فقرة نموذجية كاملة بالإنجليزية، جملة بجملة، مع الترجمة.
  final List<ModelSentence> modelParagraph;

  /// أخطاء شائعة فهاد النوع، بالدارجة.
  final List<String> mistakesAr;

  const ParagraphType({
    required this.code,
    required this.labelAr,
    required this.labelEn,
    required this.descAr,
    required this.whenAr,
    required this.structure,
    required this.connectorGroups,
    required this.modelTitleAr,
    required this.modelParagraph,
    required this.mistakesAr,
  });

  /// كل الروابط ديال النوع فليستة وحدة.
  List<String> get allConnectors => [
        for (final group in connectorGroups) ...group.items,
      ];

  String get modelParagraphText =>
      modelParagraph.map((sentence) => sentence.en).join(' ');
}

/// موضوع كتابة فقرة واحد لمستوى معيّن.
///
/// كل موضوع فيه: عنوان بالعربية، قالب واضح (جملة رئيسية + جوج دعم + ختام)،
/// كلمات من مفردات التطبيق لداك المستوى، وروابط ربط، وفقرة نموذجية للمقارنة.
class ParagraphTask {
  final String id;
  final CefrLevel level;

  /// نوع الفقرة: إلا كان، فالبنية والروابط والتصحيح كيتبعو النوع.
  final ParagraphType? type;

  /// عنوان قصير كيبان فليستة المواضيع (بحال «عائلتي»، «ماتش البارح»).
  final String titleShortAr;

  /// الموضوع بالعربية: هادشي اللي كيتقرا للمتعلم.
  final String topicAr;

  /// عنوان قصير بالإنجليزية (كيبان تحت الموضوع).
  final String topicEn;

  /// شرح بالدارجة: شنو خاص يتكتب فهاد الموضوع.
  final String guideAr;

  /// القالب: الجملة الرئيسية، جوج جمل دعم، وجملة ختام.
  final List<ParagraphStructureStep> structure;

  /// كلمات من مفردات التطبيق فهاد المستوى، والمتعلم مطالب يستعمل جزء منها.
  final List<String> keyWords;

  /// روابط الربط المقترحة (first / because / but / finally).
  final List<String> linkWords;

  final int minWords;
  final int maxWords;
  final int minSentences;
  final int maxSentences;

  /// شحال من كلمة من [keyWords] خاصها تكون موجودة فالفقرة.
  final int minKeyWords;

  /// شحال من رابط من [linkWords] خاص يكون موجود.
  final int minLinkWords;

  /// الفقرة النموذجية: كيبان غير من بعد ما يصحح المتعلم فقرتو.
  final List<ModelSentence> modelParagraph;

  const ParagraphTask({
    required this.id,
    required this.level,
    this.type,
    required this.titleShortAr,
    required this.topicAr,
    required this.topicEn,
    required this.guideAr,
    required this.structure,
    required this.keyWords,
    this.linkWords = const ['first', 'because', 'but', 'finally'],
    required this.minWords,
    required this.maxWords,
    this.minSentences = 4,
    this.maxSentences = 6,
    required this.minKeyWords,
    this.minLinkWords = 2,
    required this.modelParagraph,
  });

  /// رمز المستوى (A1، A2…) باش يبان فالبادج.
  String get levelCode => level.code;

  /// خطوات البنية: ديال النوع إلا كان، ولا ديال الموضوع.
  List<ParagraphStructureStep> get steps =>
      type != null ? type!.structure : structure;

  /// الروابط: ديال النوع إلا كان، ولا ديال الموضوع.
  List<String> get connectors =>
      type != null ? type!.allConnectors : linkWords;

  /// «بين 35 و60 كلمة» — نص جاهز للعرض.
  String get wordRangeAr => 'بين $minWords و$maxWords كلمة';

  /// «بين 4 و6 جمل» — نص جاهز للعرض.
  String get sentenceRangeAr => 'بين $minSentences و$maxSentences جمل';

  /// الفقرة النموذجية كنص واحد (كيتستعمل فالمقارنة والنسخ).
  String get modelParagraphText =>
      modelParagraph.map((sentence) => sentence.en).join(' ');
}
