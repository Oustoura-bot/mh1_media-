import 'curriculum_service.dart';

/// الاسم فالحوارات: الشخصية الأولى (المتعلم) كتاخد اسم المستخدم المسجل.
///
/// الحوارات فالمحتوى مكتوبة بسمية ثابتة (Omar). هاد الخدمة كتبدل سميتو
/// بالسمية اللي سجل بيها المستخدم، فكل المستويات، وكتخلي باقي الحوارات
/// (اللي فيها "You") كيف ما هي. بلا سيرفر وبلا شبكة: تبديل نصي محلي.
///
/// نفس التبديل كيتدار على المفردات والعبارات والبطاقات (سمية المتعلم فأمثلة
/// بحال "My name is Omar.")، وعلى تمارين الاختبار اللي كتبنى من الحوار.
class DialoguePersonalizer {
  /// السمية اللي كتستعمل إلا ما كانش للمستخدم اسم.
  /// ماشي سمية شخص آخر: "Learner" بالإنجليزية و"المتعلم" بالعربية.
  static const String fallbackNameEn = 'Learner';
  static const String fallbackNameAr = 'المتعلم';

  /// متوافق مع الاستعمال القديم (اختبارات وباقي الكود).
  static const String fallbackName = fallbackNameEn;

  /// سميات المتعلم فالمحتوى. غير هادو كيتبدلو؛ الأدوار (Coach، Waiter…)
  /// ما كيتمسوش. الترتيب مهم: أول سمية كتلقى فالحوار هي اللي كتاخد اسم
  /// المستخدم، وباقي السميات كيبقاو كيما هوما (الشخصية اللي كتحاورو).
  static const List<String> learnerPersonas = ['Omar', 'Sara', 'Sarah'];

  /// نفس السمية مكتوبة بالعربية فالسطور المترجمة.
  static const Map<String, String> _arabicPersona = {
    'Omar': 'عمر',
    'Sara': 'سارة',
    'Sarah': 'سارة',
  };

  /// السمية العامة اللي كتستعمل ملي ما كاينش اسم حقيقي.
  static const String _genericName = fallbackNameAr;

  static bool _isArabic(String value) =>
      RegExp(r'[\u0600-\u06FF]').hasMatch(value);

  /// كترجع نسخة جديدة من السطور بسمية المتعلم مبدلة.
  ///
  /// كنبدلو السمية فين ما كانت فالحوار: فخانة المتكلم، وداخل الجمل
  /// الإنجليزية والعربية (مثلاً الطبيب كيقول "Good morning Omar").
  static List<Map<String, String>> personalize(
    List<Map<String, String>> lines, {
    String? displayName,
  }) {
    if (lines.isEmpty) {
      return lines;
    }

    final persona = _personaIn(lines);
    if (persona == null) {
      return lines;
    }

    final trimmed = (displayName ?? '').trim();
    final hasName = trimmed.isNotEmpty && trimmed != _genericName;

    final personaAr = _arabicPersona[persona];

    return lines.map((line) {
      final personalized = <String, String>{};
      line.forEach((key, value) {
        if (key == 'speaker') {
          if (value.trim() != persona) {
            personalized[key] = value;
          } else {
            personalized[key] = hasName ? trimmed : fallbackNameEn;
          }
          return;
        }
        final replacement =
            hasName ? trimmed : (_isArabic(value) ? fallbackNameAr : fallbackNameEn);
        var text = value.replaceAll(persona, replacement);
        if (personaAr != null) {
          text = _replaceArabicName(text, personaAr, replacement);
        }
        personalized[key] = text;
      });
      return personalized;
    }).toList();
  }

  /// أشمن سمية ديال المتعلم كاينة فهاد الحوار (فالسميات ولا فالنص)؟
  static String? _personaIn(List<Map<String, String>> lines) {
    for (final persona in learnerPersonas) {
      final personaAr = _arabicPersona[persona];
      for (final line in lines) {
        for (final entry in line.entries) {
          final value = entry.value;
          if (entry.key == 'speaker') {
            if (value.trim() == persona) {
              return persona;
            }
          } else if (value.contains(persona) ||
              (personaAr != null && value.contains(personaAr))) {
            return persona;
          }
        }
      }
    }
    return null;
  }

  /// كيبدل سمية المتعلم بالعربية، ولكن ماشي وسط كلمة أخرى:
  /// "عمري" و"عمرك" (العمر) ما كيتمسوش، غير "عمر" وحدها كاسم.
  static String _replaceArabicName(String value, String name, String replacement) {
    if (name.isEmpty) {
      return value;
    }
    final pattern = RegExp('${RegExp.escape(name)}(?![\u0621-\u064A])');
    return value.replaceAll(pattern, replacement);
  }

  /// كيبدل كل سميات المتعلم فسطر واحد (المفردات، العبارات، الأمثلة).
  ///
  /// هنا كنبدلو كل السميات حيت السطر وحدو ما كيبينش شكون المتعلم:
  /// "My name is Omar." و"Nice to meet you, Sara." بجوج كيوليو باسم المستخدم.
  static Map<String, String> personalizeTextMap(
    Map<String, String> line, {
    String? displayName,
  }) {
    final out = <String, String>{};
    line.forEach((key, value) {
      var text = value;
      for (final persona in learnerPersonas) {
        final trimmed = (displayName ?? '').trim();
        final hasName = trimmed.isNotEmpty && trimmed != _genericName;
        final replacement =
            hasName ? trimmed : (_isArabic(value) ? fallbackNameAr : fallbackNameEn);
        text = text.replaceAll(persona, replacement);
        final personaAr = _arabicPersona[persona];
        if (personaAr != null) {
          text = _replaceArabicName(text, personaAr, replacement);
        }
      }
      out[key] = text;
    });
    return out;
  }

  /// كيفحص واش فهاد السطور كاين شي سمية ديال المتعلم.
  static bool hasLearnerName(List<Map<String, String>> lines) {
    for (final line in lines) {
      for (final value in line.values) {
        for (final persona in learnerPersonas) {
          if (value.contains(persona)) {
            return true;
          }
          final personaAr = _arabicPersona[persona];
          if (personaAr != null && value.contains(personaAr)) {
            return true;
          }
        }
      }
    }
    return false;
  }

  /// كيبدل السميات فقائمة سطور (مفردات، عبارات، بطاقات).
  static List<Map<String, String>> personalizeAll(
    List<Map<String, String>> lines, {
    String? displayName,
  }) {
    if (lines.isEmpty || !hasLearnerName(lines)) {
      return lines;
    }
    return lines
        .map((line) => personalizeTextMap(line, displayName: displayName))
        .toList();
  }

  /// نسخة من محتوى الدرس بسميات المتعلم مبدلة: الحوار بالمنطق ديال الحوار
  /// (شخصية وحدة كتاخد الاسم)، والمفردات والعبارات والبطاقات بكل السميات.
  static HobbyLessonContent personalizeLesson(
    HobbyLessonContent content, {
    String? displayName,
  }) {
    return HobbyLessonContent(
      hobbyKey: content.hobbyKey,
      hobbyTitleAr: content.hobbyTitleAr,
      hobbyTitleEn: content.hobbyTitleEn,
      hobbyIcon: content.hobbyIcon,
      unitTitleAr: content.unitTitleAr,
      unitTitleEn: content.unitTitleEn,
      summaryAr: content.summaryAr,
      // هدف الدرس وملاحظة المستوى وخانة «توسّع» خاصهم يعديو كيف ما هوما:
      // بلا هادشي شاشة الدرس كاتبقى بلا هدف وبلا مفتاح أساسي/توسّع.
      objectiveAr: content.objectiveAr,
      levelNoteAr: content.levelNoteAr,
      vocabList: personalizeAll(content.vocabList, displayName: displayName),
      expansionVocabList: personalizeAll(content.expansionVocabList, displayName: displayName),
      phrasesList: personalizeAll(content.phrasesList, displayName: displayName),
      dialogueLines: personalize(content.dialogueLines, displayName: displayName),
      flashcards: personalizeAll(content.flashcards, displayName: displayName),
      listeningSamples: personalizeAll(content.listeningSamples, displayName: displayName),
      masteryQuestions: content.masteryQuestions,
      tutorScenarioId: content.tutorScenarioId,
      tutorScenarioTitleAr: content.tutorScenarioTitleAr,
      tutorGreetingEn: content.tutorGreetingEn,
      tutorGreetingAr: content.tutorGreetingAr,
      tutorSuggestions: content.tutorSuggestions,
    );
  }
}
