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

  static bool _isGenericLearner(String speaker) =>
      speaker == 'You' || speaker == 'أنت';

  /// كترجع نسخة جديدة من السطور بسمية المتعلم مبدلة.
  static List<Map<String, String>> personalize(
    List<Map<String, String>> lines, {
    String? displayName,
  }) {
    if (lines.isEmpty) {
      return lines;
    }

    final persona = (lines.first['speaker'] ?? '').trim();
    if (!learnerPersonas.contains(persona)) {
      return lines;
    }
    // إلا كان المتعلم كيتسمى "You" فالحوار، ما كاين ما نبدلو.
    if (lines.any((l) => _isGenericLearner((l['speaker'] ?? '').trim()))) {
      return lines;
    }

    final trimmed = (displayName ?? '').trim();
    final name = (trimmed.isEmpty || trimmed == _genericName)
        ? fallbackName
        : trimmed;
    if (name == persona) {
      return lines;
    }

    return lines.map((line) {
      final personalized = <String, String>{};
      line.forEach((key, value) {
        if (key == 'speaker') {
          personalized[key] = value.trim() == persona ? name : value;
        } else {
          var text = value.replaceAll(persona, name);
          final personaAr = _arabicPersona[persona];
          if (personaAr != null) {
            text = text.replaceAll(personaAr, name);
          }
          personalized[key] = text;
        }
      });
      return personalized;
    }).toList();
  }
}
