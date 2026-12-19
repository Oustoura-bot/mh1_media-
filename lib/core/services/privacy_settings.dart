import 'package:shared_preferences/shared_preferences.dart';

/// إعدادات الخصوصية ديال الاتصالات الخارجية.
///
/// القاعدة: التطبيق كيخدم محلياً. المساعد السحابي **مطفي افتراضياً**،
/// و"وضع بلا اتصالات خارجية" كيمنع كل اتصال خارجي (المساعد السحابي،
/// المحتوى السحابي، والمزامنة) ولو كان المستخدم مفعّل المساعد السحابي.
class PrivacySettings {
  static const String keyOnlineAiOptIn = 'ej60_online_ai_opt_in';
  static const String keyOfflineOnly = 'ej60_offline_only';

  /// واش المستخدم فعّل المساعد السحابي؟ (افتراضياً: لا)
  static Future<bool> cloudAssistantEnabled() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return prefs.getBool(keyOnlineAiOptIn) ?? false;
    } catch (_) {
      return false;
    }
  }

  /// واش وضع "بلا اتصالات خارجية" نشط؟ (افتراضياً: لا)
  static Future<bool> offlineOnly() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return prefs.getBool(keyOfflineOnly) ?? false;
    } catch (_) {
      return false;
    }
  }

  static Future<void> setCloudAssistantEnabled(bool enabled) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(keyOnlineAiOptIn, enabled);
  }

  static Future<void> setOfflineOnly(bool enabled) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(keyOfflineOnly, enabled);
  }

  /// واش مسموح بالاتصالات الخارجية دابا؟ (المحتوى والمزامنة)
  static Future<bool> allowsOutboundCalls() async {
    return !(await offlineOnly());
  }

  /// واش مسموح بالمساعد السحابي؟ خاصو يكون مفعّل من المستخدم + بلا وضع صارم.
  static Future<bool> allowsCloudAssistant() async {
    if (!await allowsOutboundCalls()) {
      return false;
    }
    return cloudAssistantEnabled();
  }
}
