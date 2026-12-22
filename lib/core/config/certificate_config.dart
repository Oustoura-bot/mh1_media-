/// إعدادات التحقق من الشهادات.
///
/// الـQR فالشهادة كيوّدي لصفحة التحقق: `<verifyBaseUrl>/<code>`.
/// الصفحة كتقرا الكود من الرابط وكتوري غير: الاسم، تاريخ الإصدار، الدورة،
/// المستوى، وحالة الشهادة — بلا أي بيانات أخرى، وبلا ما يكون الاسم فـURL.
///
/// باش تبدل العنوان بلا ما تبدل الكود:
///   flutter build apk --dart-define=MH1_CERT_VERIFY_BASE=https://example.com/verify
class CertificateConfig {
  const CertificateConfig._();

  /// العنوان اللي كيتحط فالـQR. الافتراضي: دالة Supabase (كتمسح الكود وترجع
  /// صفحة HTML صغيرة). الاستضافة مازال مؤجلة عند المستخدم — مني تتستضاف،
  /// غير بدل هاد القيمة بـ--dart-define.
  static const String verifyBaseUrl = String.fromEnvironment(
    'MH1_CERT_VERIFY_BASE',
    defaultValue: 'https://yfhfqzuejsfrtmryhksa.supabase.co/functions/v1/verify-certificate',
  );

  /// الرابط الكامل للكود.
  static String verifyUrl(String code) => '$verifyBaseUrl?code=$code';
}
