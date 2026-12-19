import 'dart:math';

import '../../data/datasources/local/content/comprehensive_curriculum_data.dart';
import 'dialogue_personalizer.dart';

/// بناء مجموعة تمارين متنوعة لكل درس.
///
/// المشكل قبل: كل درس كان فيه سؤال واحد من نوع واحد (اختيار الجواب)،
/// فالمتعلم كان كيحفظ الجواب بدل ما يتدرب على اللغة.
///
/// هنا كنبنبو pool من التمارين من محتوى الدرس نفسه (المفردات، الأمثلة،
/// العبارات، والحوار) بلا ما نزيد حتى محتوى خارجي، وكنخلّيو الشاشة تختار
/// منها بشكل عشوائي فكل محاولة:
/// - mcq: اختيار معنى الكلمة
/// - fill: إكمال فراغ فجملة مثال
/// - order: ترتيب كلمات لتكوين جملة
/// - translate: اختيار الترجمة الإنجليزية للعبارة العربية
/// - dialogue: فهم سطر من الحوار
class LessonExerciseBuilder {
  static const int defaultAttemptSize = 6;

  /// كل التمارين الممكنة للدرس: تمارين المؤلف الأصلية + المولّدة من محتواه.
  static List<Map<String, dynamic>> buildPool(
    CurriculumLessonData lesson, {
    String? displayName,
  }) {
    final pool = <Map<String, dynamic>>[];

    // سمية المتعلم فأمثلة المفردات والعبارات والحوار كتجي من الحساب المسجل،
    // باش الاختبار ما يعرضش سمية ثابتة (Omar/Sara) بلاش ما تكون سمية المستخدم.
    final vocabulary = lesson.vocabulary
        .map((word) => DialoguePersonalizer.personalizeTextMap(word, displayName: displayName))
        .toList();
    final phrases = lesson.phrases
        .map((phrase) => DialoguePersonalizer.personalizeTextMap(phrase, displayName: displayName))
        .toList();
    final dialogue =
        DialoguePersonalizer.personalize(lesson.dialogue, displayName: displayName);

    for (final authored in lesson.exercises) {
      pool.add({
        'type': (authored['type'] ?? 'mcq').toString(),
        ...authored,
      });
    }

    final vocab = vocabulary
        .where((w) => (w['en'] ?? '').isNotEmpty && (w['ar'] ?? '').isNotEmpty)
        .toList();

    for (final word in vocab) {
      final en = word['en']!.trim();
      final ar = word['ar']!.trim();
      final options = _distractors(
        lesson: lesson,
        correct: en,
        count: 3,
      );
      if (options.length < 3) continue;
      pool.add({
        'type': 'mcq',
        'questionEn': 'Which word means "$ar"?',
        'questionAr': 'أي كلمة تعني «$ar»؟',
        'options': _withCorrect(options, en),
        'correctIndex': 0,
        'explanation': '$en = $ar. ${word['example'] ?? ''}'.trim(),
      });

      final example = (word['example'] ?? '').toString();
      final blanked = _blankOut(example, en);
      if (blanked != null) {
        pool.add({
          'type': 'fill',
          'questionEn': 'Complete the sentence: $blanked',
          'questionAr': 'أكمل الجملة بالكلمة المناسبة.',
          'options': _withCorrect(options, en),
          'correctIndex': 0,
          'explanation': 'الجملة الكاملة: $example — الكلمة هي $en ($ar).',
        });
      }
    }

    for (final phrase in phrases) {
      final en = (phrase['en'] ?? '').trim();
      final ar = (phrase['ar'] ?? '').trim();
      if (en.isEmpty || ar.isEmpty) continue;

      final tokens = _tokens(en);
      if (tokens.length >= 3) {
        final shuffled = List<String>.from(tokens)..shuffle(Random(en.length * 31 + tokens.length));
        pool.add({
          'type': 'order',
          'questionEn': 'Put the words in the correct order.',
          'questionAr': 'رتّب الكلمات لتكوين جملة صحيحة.',
          'words': shuffled,
          'answer': en,
          'explanation': 'الترتيب الصحيح: $en — $ar',
        });
      }

      final otherPhrases = <String>[
        for (final other in phrases)
          if (((other['en'] ?? '').trim()).isNotEmpty &&
              (other['en'] ?? '').trim() != en)
            (other['en'] ?? '').trim(),
        for (final other in ComprehensiveCurriculumData.allLessons)
          if (other.id != lesson.id)
            for (final p in other.phrases)
              if (((p['en'] ?? '').trim()).isNotEmpty)
                (p['en'] ?? '').trim(),
      ];
      final translateOptions = _pickDistinct(otherPhrases, en, 3);
      if (translateOptions.length == 3) {
        pool.add({
          'type': 'translate',
          'questionEn': 'How do you say this in English?',
          'questionAr': 'كيف تقول «$ar» بالإنجليزية؟',
          'options': _withCorrect(translateOptions, en),
          'correctIndex': 0,
          'explanation': 'الصيغة الصحيحة: $en — $ar',
        });
      }
    }

    for (var i = 0; i < dialogue.length; i++) {
      final line = dialogue[i];
      final en = (line['en'] ?? '').trim();
      final ar = (line['ar'] ?? '').trim();
      if (en.isEmpty || ar.isEmpty) continue;
      final others = <String>[
        for (var j = 0; j < dialogue.length; j++)
          if (j != i && ((dialogue[j]['ar'] ?? '').trim()).isNotEmpty)
            (dialogue[j]['ar'] ?? '').trim(),
      ];
      final options = _pickDistinct(others, ar, 3);
      if (options.length < 3) continue;
      final speaker = (line['speaker'] ?? '').toString();
      pool.add({
        'type': 'dialogue',
        'context': speaker.isEmpty ? '' : '$speaker: $en',
        'questionEn': 'What does this line mean?',
        'questionAr': 'ما معنى هذا السطر من الحوار؟',
        'options': _withCorrect(options, ar),
        'correctIndex': 0,
        'explanation': '«$en» تعني: $ar',
      });
    }

    return pool;
  }

  /// اختيار تمارين محاولة واحدة: عشوائية، مع ضمان تنوع الأنواع.
  static List<Map<String, dynamic>> selectForAttempt(
    CurriculumLessonData lesson, {
    int count = defaultAttemptSize,
    Random? random,
    String? displayName,
  }) {
    final rng = random ?? Random(DateTime.now().millisecondsSinceEpoch);
    final pool = buildPool(lesson, displayName: displayName);
    if (pool.isEmpty) return const [];

    // نبدأ بنوع مختلف كل مرة، ونضمن على الأقل ثلاثة أنواع فالمحاولة.
    final byType = <String, List<Map<String, dynamic>>>{};
    for (final item in pool) {
      byType.putIfAbsent((item['type'] ?? 'mcq').toString(), () => []).add(item);
    }
    for (final list in byType.values) {
      list.shuffle(rng);
    }

    final types = byType.keys.toList()..shuffle(rng);
    final selected = <Map<String, dynamic>>[];
    var typeCursor = 0;
    while (selected.length < count && selected.length < pool.length) {
      final type = types[typeCursor % types.length];
      typeCursor++;
      final bucket = byType[type];
      if (bucket == null || bucket.isEmpty) continue;
      selected.add(_withShuffledOptions(bucket.removeAt(0), rng));
    }

    selected.shuffle(rng);
    return selected;
  }

  /// هل الجواب صحيح؟ (اختيار أو ترتيب كلمات)
  static bool isCorrect(Map<String, dynamic> question, Object? answer) {
    if ((question['type'] ?? 'mcq').toString() == 'order') {
      final expected = _normalize((question['answer'] ?? '').toString());
      final given = _normalize((answer ?? '').toString());
      return expected.isNotEmpty && expected == given;
    }
    final index = answer is int ? answer : int.tryParse('$answer');
    return index != null && index == question['correctIndex'];
  }

  static List<String> _distractors({
    required CurriculumLessonData lesson,
    required String correct,
    required int count,
  }) {
    final candidates = <String>[
      for (final w in lesson.vocabulary)
        if (((w['en'] ?? '').trim()).isNotEmpty &&
            (w['en'] ?? '').trim().toLowerCase() != correct.toLowerCase())
          (w['en'] ?? '').trim(),
      for (final other in ComprehensiveCurriculumData.allLessons)
        if (other.id != lesson.id)
          for (final w in other.vocabulary)
            if (((w['en'] ?? '').trim()).isNotEmpty)
              (w['en'] ?? '').trim(),
    ];
    return _pickDistinct(candidates, correct, count);
  }

  static List<String> _pickDistinct(List<String> source, String exclude, int count) {
    final seen = <String>{exclude.toLowerCase()};
    final picked = <String>[];
    for (final value in source) {
      final key = value.toLowerCase();
      if (seen.add(key)) {
        picked.add(value);
        if (picked.length == count) break;
      }
    }
    return picked;
  }

  /// الخيار الصحيح كيتحط فموقع عشوائي فـ`_withShuffledOptions`.
  static List<String> _withCorrect(List<String> distractors, String correct) =>
      [correct, ...distractors];

  static Map<String, dynamic> _withShuffledOptions(
    Map<String, dynamic> question,
    Random rng,
  ) {
    final options = question['options'];
    if (options is! List || options.isEmpty) return question;
    final values = List<String>.from(options.map((e) => e.toString()));
    final correctValue = question['correctIndex'] is int
        ? values[(question['correctIndex'] as int).clamp(0, values.length - 1)]
        : values.first;
    values.shuffle(rng);
    return {
      ...question,
      'options': values,
      'correctIndex': values.indexOf(correctValue),
    };
  }

  static String? _blankOut(String example, String word) {
    if (example.isEmpty || word.isEmpty) return null;
    final pattern = RegExp(RegExp.escape(word), caseSensitive: false);
    if (!pattern.hasMatch(example)) return null;
    return example.replaceFirst(pattern, '____');
  }

  static List<String> _tokens(String sentence) => sentence
      .split(RegExp(r'\s+'))
      .map((w) => w.trim())
      .where((w) => w.isNotEmpty)
      .toList();

  static String _normalize(String value) => value
      .toLowerCase()
      .replaceAll(RegExp(r"[^\w\s']"), ' ')
      .replaceAll(RegExp(r'\s+'), ' ')
      .trim();
}
