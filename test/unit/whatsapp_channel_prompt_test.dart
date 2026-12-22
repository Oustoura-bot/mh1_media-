import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:befahm/core/services/whatsapp_channel_prompt.dart';

/// النافذة كتبان مرة وحدة لكل مستخدم، و«تجاهل» كتساليها نهائياً.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('كتبان أول مرة، ومن بعد ما كتعاودش', () async {
    const prompt = WhatsappChannelPrompt();
    expect(await prompt.shouldShow('user-1'), isTrue);
    await prompt.markShown('user-1');
    expect(await prompt.shouldShow('user-1'), isFalse);
  });

  test('كل مستخدم عندو حالتو', () async {
    const prompt = WhatsappChannelPrompt();
    await prompt.markShown('user-1');
    expect(await prompt.shouldShow('user-1'), isFalse);
    expect(await prompt.shouldShow('user-2'), isTrue);
  });

  test('بلا مستخدم ما كتخرجش', () async {
    const prompt = WhatsappChannelPrompt();
    expect(await prompt.shouldShow(''), isFalse);
  });
}
