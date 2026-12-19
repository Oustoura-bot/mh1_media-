import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:befahm/core/services/privacy_settings.dart';

/// الخصوصية: المساعد السحابي مطفي افتراضياً، ووضع بلا اتصالات خارجية كيمنع كلشي.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('the cloud assistant is off when nothing was chosen', () async {
    expect(await PrivacySettings.cloudAssistantEnabled(), isFalse);
    expect(await PrivacySettings.allowsCloudAssistant(), isFalse);
  });

  test('the offline-only mode is off by default and outbound is allowed',
      () async {
    expect(await PrivacySettings.offlineOnly(), isFalse);
    expect(await PrivacySettings.allowsOutboundCalls(), isTrue);
  });

  test('turning the assistant on allows cloud calls', () async {
    await PrivacySettings.setCloudAssistantEnabled(true);
    expect(await PrivacySettings.allowsCloudAssistant(), isTrue);
  });

  test('the offline-only mode wins over the assistant switch', () async {
    await PrivacySettings.setCloudAssistantEnabled(true);
    await PrivacySettings.setOfflineOnly(true);
    expect(await PrivacySettings.allowsCloudAssistant(), isFalse);
    expect(await PrivacySettings.allowsOutboundCalls(), isFalse);
  });
}
