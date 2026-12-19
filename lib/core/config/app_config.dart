/// إعدادات التطبيق العامة لـ BeFahm
/// تخلو تماماً من أي مفاتيح API مدمجة؛ أي روابط اختيارية يتم تمريرها عبر بيئة البناء فقط.
class AppConfig {
  static const String appName = 'BeFahm';
  static const String appVersion = '1.0.0';

  /// رابط اختياري لوكيل الذكاء الاصطناعي عبر خادم آمن (HTTPS فقط في الإنتاج)
  static const String aiProxyUrl = String.fromEnvironment(
    'MH1_AI_PROXY_URL',
    defaultValue: '',
  );

  /// هل يُسمح بتضمين مفتاح Gemini داخل التطبيق؟
  /// يُفعَّل فقط في نسخ المعاينة (preview) المبنية للاختبار عبر
  /// --dart-define=MH1_ALLOW_DIRECT_AI_KEY=true، ولا يُفعَّل في أي بناء إنتاجي.
  /// أي مفتاح داخل APK يمكن استخراجه، لذلك المسار المعتمد في الإنتاج هو الوكيل.
  static const bool allowDirectAiKey = bool.fromEnvironment(
    'MH1_ALLOW_DIRECT_AI_KEY',
    defaultValue: false,
  );

  static const String _directGeminiApiKey = String.fromEnvironment(
    'MH1_GEMINI_API_KEY',
    defaultValue: '',
  );

  /// مفتاح Gemini الفعّال: فارغ دائماً في نسخ الإنتاج حتى لو مُرِّر عند البناء.
  static String get geminiApiKey =>
      allowDirectAiKey ? _directGeminiApiKey.trim() : '';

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

  /// Supabase: رابط المشروع والمفتاح العام (anon). كيتعطاو وقت البناء فقط:
  /// --dart-define=MH1_SUPABASE_URL=... --dart-define=MH1_SUPABASE_ANON_KEY=...
  /// الـservice_role عمره ما كيدخل هنا.
  static const String supabaseUrl = String.fromEnvironment(
    'MH1_SUPABASE_URL',
    defaultValue: '',
  );

  static const String supabaseAnonKey = String.fromEnvironment(
    'MH1_SUPABASE_ANON_KEY',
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

  /// واش الحساب السحابي (Supabase) مضبوط؟ خاصو رابط https ومفتاح anon.
  static bool get isSupabaseConfigured =>
      isValidSecureEndpoint(supabaseUrl) && supabaseAnonKey.trim().isNotEmpty;
}
