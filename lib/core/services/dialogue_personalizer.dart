/// الاسم فالحوارات: الشخصية الأولى (المتعلم) كتاخد اسم المستخدم المسجل.
///
/// الحوارات فالمحتوى مكتوبة بسمية ثابتة (Omar). هاد الخدمة كتبدل سميتو
/// بالسمية اللي سجل بيها المستخدم، فكل المستويات، وكتخلي باقي الحوارات
/// (اللي فيها "You") كيف ما هي. بلا سيرفر وبلا شبكة: تبديل نصي محلي.
class DialoguePersonalizer {
  /// السمية اللي كتستعمل إلا ما كانش للمستخدم اسم.
  static const String fallbackName = 'Omar';

  /// سميات المتعلم فالمحتوى. غير هادو كيتبدلو؛ الأدوار (Coach، Waiter…)
  /// ما كيتمسوش.
  static const List<String> learnerPersonas = ['Omar'];

  /// نفس السمية مكتوبة بالعربية فالسطور المترجمة.
  static const Map<String, String> _arabicPersona = {'Omar': 'عمر'};

  /// السمية العامة اللي كتستعمل ملي ما كاينش اسم حقيقي.
  static const String _genericName = 'المتعلم';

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
    final name = (trimmed.isEmpty || trimmed == _genericName)
        ? fallbackName
        : trimmed;
    if (name == persona) {
      return lines;
    }

    final personaAr = _arabicPersona[persona];

    return lines.map((line) {
      final personalized = <String, String>{};
      line.forEach((key, value) {
        if (key == 'speaker') {
          personalized[key] = value.trim() == persona ? name : value;
        } else {
          var text = value.replaceAll(persona, name);
          if (personaAr != null) {
            text = text.replaceAll(personaAr, name);
          }
          personalized[key] = text;
        }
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
}
