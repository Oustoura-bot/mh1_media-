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

/// موضوع كتابة فقرة واحد لمستوى معيّن.
///
/// كل موضوع فيه: عنوان بالعربية، قالب واضح (جملة رئيسية + جوج دعم + ختام)،
/// كلمات من مفردات التطبيق لداك المستوى، وروابط ربط، وفقرة نموذجية للمقارنة.
class ParagraphTask {
  final String id;
  final CefrLevel level;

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

  /// «بين 35 و60 كلمة» — نص جاهز للعرض.
  String get wordRangeAr => 'بين $minWords و$maxWords كلمة';

  /// «بين 4 و6 جمل» — نص جاهز للعرض.
  String get sentenceRangeAr => 'بين $minSentences و$maxSentences جمل';

  /// الفقرة النموذجية كنص واحد (كيتستعمل فالمقارنة والنسخ).
  String get modelParagraphText =>
      modelParagraph.map((sentence) => sentence.en).join(' ');
}
