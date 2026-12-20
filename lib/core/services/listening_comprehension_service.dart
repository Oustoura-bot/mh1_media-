import '../../data/datasources/local/content/comprehensive_curriculum_data.dart';

/// سؤال فهم بعد الاستماع، مبني من حوار الدرس نفسه: تفصيل، معنى كلمة
/// فالسياق، وشكون بدا الحوار. النص كيكون مخفي فالمرة الأولى، باش
/// الأسئلة تقيس الاستماع ماشي القراءة.
class ListeningQuestion {
  const ListeningQuestion({
    required this.kindLabelAr,
    required this.questionAr,
    required this.options,
    required this.correctIndex,
    required this.explanationAr,
  });

  final String kindLabelAr;
  final String questionAr;
  final List<String> options;
  final int correctIndex;
  final String explanationAr;
}

class ListeningComprehensionService {
  const ListeningComprehensionService._();

  static const int _optionCount = 4;

  /// كيبني من 2 ل3 أسئلة من حوار الدرس. إلا كان الحوار قصير بزاف
  /// كيرجع أسئلة أقل، وإلا ما لقى والو كيرجع قائمة خاوية.
  static List<ListeningQuestion> build(CurriculumLessonData lesson) {
    final lines = lesson.dialogue
        .where((line) =>
            (line['en'] ?? '').trim().isNotEmpty && (line['ar'] ?? '').trim().isNotEmpty)
        .toList();
    if (lines.length < 3) return const [];

    final questions = <ListeningQuestion>[];
    final detail = _detailQuestion(lesson, lines);
    if (detail != null) questions.add(detail);
    final word = _wordQuestion(lesson, lines);
    if (word != null) questions.add(word);
    final opener = _openingQuestion(lines);
    if (opener != null) questions.add(opener);
    return questions;
  }

  static ListeningQuestion? _detailQuestion(
    CurriculumLessonData lesson,
    List<Map<String, String>> lines,
  ) {
    // أطول سطر هو اللي فيه تفاصيل كافية للسؤال.
    final sorted = [...lines]..sort((a, b) => (b['en'] ?? '').length.compareTo((a['en'] ?? '').length));
    final target = sorted.first;
    final speaker = (target['speaker'] ?? '').trim();
    final answer = (target['ar'] ?? '').trim();
    final distractors = <String>[];
    for (final line in lines) {
      final text = (line['ar'] ?? '').trim();
      if (text.isEmpty || text == answer || distractors.contains(text)) continue;
      distractors.add(text);
      if (distractors.length == _optionCount - 1) break;
    }
    if (distractors.length < 2) return null;
    final options = _placeCorrect(answer, distractors, lesson.id);
    return ListeningQuestion(
      kindLabelAr: 'تفصيل',
      questionAr: speaker.isEmpty
          ? 'شنو من هاد الجمل سمعتيه فالحوار؟'
          : 'شنو قال $speaker فالحوار؟',
      options: options.options,
      correctIndex: options.correctIndex,
      explanationAr: 'هاد الجملة كانت فالحوار: «$answer»',
    );
  }

  static ListeningQuestion? _wordQuestion(
    CurriculumLessonData lesson,
    List<Map<String, String>> lines,
  ) {
    final spoken = lines.map((line) => (line['en'] ?? '').toLowerCase()).join(' ');
    for (final word in lesson.vocabulary) {
      final en = (word['en'] ?? '').trim();
      final ar = (word['ar'] ?? '').trim();
      if (en.isEmpty || ar.isEmpty) continue;
      if (!spoken.contains(en.toLowerCase())) continue;
      final distractors = <String>[];
      for (final other in lesson.vocabulary) {
        final otherAr = (other['ar'] ?? '').trim();
        if (otherAr.isEmpty || otherAr == ar || distractors.contains(otherAr)) continue;
        distractors.add(otherAr);
        if (distractors.length == _optionCount - 1) break;
      }
      if (distractors.length < 2) continue;
      final options = _placeCorrect(ar, distractors, lesson.id + en);
      return ListeningQuestion(
        kindLabelAr: 'كلمة فالسياق',
        questionAr: 'شنو معنى «$en» فهاد الحوار؟',
        options: options.options,
        correctIndex: options.correctIndex,
        explanationAr: '«$en» فهاد الدرس كتعني: $ar',
      );
    }
    return null;
  }

  static ListeningQuestion? _openingQuestion(List<Map<String, String>> lines) {
    final first = (lines.first['speaker'] ?? '').trim();
    if (first.isEmpty) return null;
    final speakers = <String>[first];
    for (final line in lines) {
      final speaker = (line['speaker'] ?? '').trim();
      if (speaker.isEmpty || speakers.contains(speaker)) continue;
      speakers.add(speaker);
      if (speakers.length == _optionCount) break;
    }
    // بجوج خيارات السؤال ما كيصلحش: خاصنا 3 على الأقل.
    if (speakers.length < 3) return null;
    final options = _placeCorrect(first, speakers.sublist(1), first);
    return ListeningQuestion(
      kindLabelAr: 'تفصيل',
      questionAr: 'شكون بدا الحوار؟',
      options: options.options,
      correctIndex: options.correctIndex,
      explanationAr: 'أول سطر فالحوار كان من طرف $first.',
    );
  }

  /// كيحط الجواب الصحيح فوسط الخيارات بترتيب ثابت حسب المفتاح،
  /// باش الجواب ما يبقاش دايماً هو الأول.
  static _PlacedOptions _placeCorrect(String correct, List<String> distractors, String key) {
    final options = <String>[];
    final slot = key.hashCode.abs() % (distractors.length + 1);
    var d = 0;
    for (var i = 0; i <= distractors.length; i++) {
      if (i == slot) {
        options.add(correct);
      } else {
        options.add(distractors[d]);
        d++;
      }
    }
    return _PlacedOptions(options, slot);
  }
}

class _PlacedOptions {
  const _PlacedOptions(this.options, this.correctIndex);

  final List<String> options;
  final int correctIndex;
}
