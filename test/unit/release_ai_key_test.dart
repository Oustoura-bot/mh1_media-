import 'package:flutter_test/flutter_test.dart';
import 'package:befahm/core/config/app_config.dart';

void main() {
  test('direct Gemini key is disabled unless the preview flag is set', () {
    // أي بناء بلا MH1_ALLOW_DIRECT_AI_KEY=true (وهو حال كل نسخ الإنتاج)
    // يجب ألا يحصل على مفتاح مباشر، حتى لو مُرِّر MH1_GEMINI_API_KEY.
    expect(AppConfig.allowDirectAiKey, isFalse);
    expect(AppConfig.geminiApiKey, isEmpty);
    expect(AppConfig.isCloudAiConfigured, isFalse);
  });

  test('secure endpoint validation accepts https and localhost only', () {
    expect(AppConfig.isValidSecureEndpoint('https://api.example.com/tutor'), isTrue);
    expect(AppConfig.isValidSecureEndpoint('http://localhost:3000/tutor'), isTrue);
    expect(AppConfig.isValidSecureEndpoint('http://api.example.com/tutor'), isFalse);
    expect(AppConfig.isValidSecureEndpoint(''), isFalse);
    expect(AppConfig.isValidSecureEndpoint('not a url'), isFalse);
  });
}
