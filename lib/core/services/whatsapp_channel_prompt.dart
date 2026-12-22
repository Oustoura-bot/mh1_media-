import 'package:shared_preferences/shared_preferences.dart';

/// متى كتبان نافذة قناة واتساب.
///
/// القاعدة اللي وافق عليها المستخدم: كتبان مرة وحدة، فأول دخول للرئيسية من
/// بعد التسجيل، و«تجاهل» كتساليها بصفة نهائية. سطر «حول» كيبقى دايماً باش
/// يرجع ليها إلا بغا. الحفظ محلي (SharedPreferences) ومربوط بالمستخدم.
class WhatsappChannelPrompt {
  const WhatsappChannelPrompt._();

  static const String _prefix = 'befahm_whatsapp_prompt_shown_v1_';

  static String keyFor(String userId) => '$_prefix$userId';

  /// واش خاصنا نوريوها لهاد المستخدم؟
  Future<bool> shouldShow(String userId) async {
    if (userId.isEmpty) return false;
    final prefs = await SharedPreferences.getInstance();
    return !(prefs.getBool(keyFor(userId)) ?? false);
  }

  /// كنسجلو بلي ورات (ملي كتبان)، باش ما تعاودش تخرج.
  Future<void> markShown(String userId) async {
    if (userId.isEmpty) return;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(keyFor(userId), true);
  }
}
