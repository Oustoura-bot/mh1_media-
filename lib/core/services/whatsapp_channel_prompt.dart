import 'package:shared_preferences/shared_preferences.dart';

import '../../domain/models/session_models.dart';

/// متى كتبان نافذة قناة واتساب.
///
/// القاعدة اللي وافق عليها المستخدم: كتبان مرة وحدة، فأول دخول للرئيسية من
/// بعد التسجيل، و«تجاهل» كتساليها بصفة نهائية. سطر «حول» كيبقى دايماً باش
/// يرجع ليها إلا بغا. الحفظ محلي (SharedPreferences) ومربوط بالمستخدم.
class WhatsappChannelPrompt {
  const WhatsappChannelPrompt();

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

/// قرار إظهار النافذة + تسجيلها، فبلاصة وحدة قابلة للاختبار.
///
/// الدرس من أول تسليم: الربط كان كيتسنا `planStartedAt`، والمستخدم القديم
/// عندو ملف بلا هاد الحقل (الحقل تزاد من بعد)، فالنافذة عمرها ما بانت ليه.
/// القاعدة الصحيحة: ملف موجود = المستخدم داز من التسجيل، ماشي شرط يكون
/// بدا الخطة فهاد الجلسة.
class WhatsappPromptController {
  const WhatsappPromptController({this.prompt = const WhatsappChannelPrompt()});

  final WhatsappChannelPrompt prompt;

  /// كترجع true إلا عرضات النافذة فهاد الاستدعاء.
  Future<bool> runOnce({
    required LocalUserProfile? profile,
    required Future<void> Function() show,
  }) async {
    if (profile == null || profile.userId.isEmpty) return false;
    if (!await prompt.shouldShow(profile.userId)) return false;
    await prompt.markShown(profile.userId);
    await show();
    return true;
  }
}
