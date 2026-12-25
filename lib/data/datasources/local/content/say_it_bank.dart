import 'comprehensive_curriculum_data.dart';
import 'shadowing_sentences_data.dart';
import 'say_it_extra_data.dart';

/// جملة واحدة فبنك «قولها بالإنجليزية»:
/// المعنى بالعربية اللي كيبدا بيه المتعلم، والجملة الإنجليزية اللي خاصو يقولها.
class SayItPrompt {
  const SayItPrompt({
    required this.id,
    required this.en,
    required this.ar,
    required this.topicKey,
    required this.topicNameAr,
    required this.level,
    this.lessonId = '',
  });

  final String id;
  final String en;
  final String ar;
  final String topicKey;
  final String topicNameAr;
  final String level;

  /// خاوي إلا كانت الجملة من بنك الجمل اليومية، ومعمور إلا كانت من درس.
  final String lessonId;
}

/// بنك «قولها بالإنجليزية»: كل جملة عندها معنى عربي، فالمتعلم كيقرا العربية
/// وكيحاول يقولها بالإنجليزية بلا ما يشوف الجواب.
///
/// مصدرين، بجوج من داخل التطبيق (بلا محتوى جديد مكتوب من برا):
/// - الجمل اليومية (`ShadowingSentencesData`): كل واحدة عندها ملف صوت مرفق.
/// - جمل الدرس (`CurriculumLessonData.phrases`): 4 جمل لكل درس بالترجمة العربية،
///   والصوت ديالها كيتقرا من محرك النطق فالجهاز إلا ما كانش ملف مرفق.
class SayItBank {
  const SayItBank._();

  static const String lessonTopicKey = 'lesson';

  static const String lessonTopicNameAr = 'جمل الدرس';

  /// مجالات البنك اليومي (نفس تصنيف بنك الظل الصوتي).
  static List<String> get everydayTopics => [
        ...SayItExtraBank.fieldNamesAr.keys,
        ...ShadowingSentencesData.topics,
      ];

  static String topicNameAr(String key) {
    if (key == lessonTopicKey) return lessonTopicNameAr;
    return SayItExtraBank.fieldNamesAr[key] ??
        ShadowingSentencesData.topicNamesAr[key] ??
        key;
  }

  /// الجمل اليومية: اللي عندها ملف صوت مرفق مع التطبيق.
  ///
  /// المصدر الأول هو 50 جملة جديدة (8 مجالات، كلها بصوت إنجليزي مرفق)،
  /// وبعدها 60 جملة الظل الصوتي القديمة (بقاو كمرجع، ما كيتقراوش بالعربي).
  static List<SayItPrompt> get everyday {
    final out = <SayItPrompt>[];
    var index = 0;
    for (final sentence in SayItExtraBank.sentences) {
      if (sentence.en.trim().isEmpty || sentence.ar.trim().isEmpty) continue;
      out.add(SayItPrompt(
        id: 'sayit_new_${index++}',
        en: sentence.en,
        ar: sentence.ar,
        topicKey: sentence.fieldKey,
        topicNameAr: sentence.fieldNameAr,
        level: 'A2',
      ));
    }
    for (final sentence in ShadowingSentencesData.sentences) {
      if (sentence.en.trim().isEmpty || sentence.ar.trim().isEmpty) continue;
      out.add(SayItPrompt(
        id: 'sayit_ev_${index++}',
        en: sentence.en,
        ar: sentence.ar,
        topicKey: sentence.topic,
        topicNameAr:
            ShadowingSentencesData.topicNamesAr[sentence.topic] ?? sentence.topic,
        level: sentence.level,
      ));
    }
    return out;
  }

  /// جمل درس واحد، من العبارات اللي فيه (العبارات كلها عندها ترجمة عربية).
  static List<SayItPrompt> fromLesson(CurriculumLessonData lesson) {
    final out = <SayItPrompt>[];
    var index = 0;
    for (final phrase in lesson.phrases) {
      final en = (phrase['en'] ?? '').trim();
      final ar = (phrase['ar'] ?? '').trim();
      if (en.isEmpty || ar.isEmpty) continue;
      out.add(SayItPrompt(
        id: 'sayit_${lesson.id}_${index++}',
        en: en,
        ar: ar,
        topicKey: lessonTopicKey,
        topicNameAr: lesson.titleAr,
        level: lesson.cefrLevel,
        lessonId: lesson.id,
      ));
    }
    return out;
  }

  /// الفلترة بمجال من البنك اليومي. `all` كترجع كلشي.
  static List<SayItPrompt> byTopic(String topicKey) {
    final all = everyday;
    if (topicKey == 'all' || topicKey.isEmpty) return all;
    return all.where((p) => p.topicKey == topicKey).toList();
  }
}
