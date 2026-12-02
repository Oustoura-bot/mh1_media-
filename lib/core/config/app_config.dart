/// إعدادات التطبيق العامة لـ mh1_learn
/// تخلو تماماً من أي مفاتيح API مدمجة؛ أي روابط اختيارية يتم تمريرها عبر بيئة البناء فقط.
class AppConfig {
  static const String appName = 'mh1_learn';
  static const String appVersion = '1.0.0';

  /// رابط اختياري لوكيل الذكاء الاصطناعي عبر خادم آمن (HTTPS فقط في الإنتاج)
  static const String aiProxyUrl = String.fromEnvironment(
    'MH1_AI_PROXY_URL',
    defaultValue: '',
  );

  /// مفتاح Gemini يُمرَّر عند البناء فقط (--dart-define=MH1_GEMINI_API_KEY=...). لا يُكتب في الكود أبداً.
  /// تنبيه: المفتاح داخل APK يمكن استخراجه؛ الأفضل وكيل خادم في الإنتاج.
  static const String geminiApiKey = String.fromEnvironment(
    'MH1_GEMINI_API_KEY',
    defaultValue: '',
  );

  static const String geminiModel = String.fromEnvironment(
    'MH1_GEMINI_MODEL',
    defaultValue: 'gemini-2.5-flash',
  );

  /// رابط اختياري لجلب حزم محتوى ودروس إضافية (اختياري)
  static const String remoteContentUrl = String.fromEnvironment(
    'MH1_CONTENT_URL',
    defaultValue: '',
  );

  /// رابط اختياري لمزامنة التقدم السحابية (اختياري)
  static const String syncEndpointUrl = String.fromEnvironment(
    'MH1_SYNC_URL',
    defaultValue: '',
  );

  static const Duration networkTimeout = Duration(seconds: 8);
  static const Duration connectivityCheckTimeout = Duration(seconds: 3);

  /// التحقق من أمان الرابط قبل إرسال أي بيانات
  static bool isValidSecureEndpoint(String rawUrl) {
    final trimmed = rawUrl.trim();
    if (trimmed.isEmpty) return false;
    final uri = Uri.tryParse(trimmed);
    if (uri == null || !uri.hasScheme || uri.host.isEmpty) return false;
    if (uri.scheme == 'https') return true;
    // السماح بالاختبار المحلي فقط على localhost
    if (uri.scheme == 'http' &&
        (uri.host == 'localhost' || uri.host == '127.0.0.1')) {
      return true;
    }
    return false;
  }

  static bool get isCloudAiConfigured =>
      geminiApiKey.trim().isNotEmpty || isValidSecureEndpoint(aiProxyUrl);
  static bool get isRemoteContentConfigured =>
      isValidSecureEndpoint(remoteContentUrl);
  static bool get isCloudSyncConfigured => isValidSecureEndpoint(syncEndpointUrl);
}
