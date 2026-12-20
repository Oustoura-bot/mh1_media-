import 'package:flutter_test/flutter_test.dart';

import '../../lib/core/services/offline_tts_service.dart';

/// الاختيار ديال الصوت خاصو يبقى محلي دائماً: التطبيق كيدّعي «أوفلاين 100%»،
/// وأصوات `-network` كاتحتاج إنترنت.
void main() {
  Map<String, String> voice(String name, String locale) => {'name': name, 'locale': locale};

  group('OfflineTtsService.isNetworkVoice', () {
    test('detects the Google network voices', () {
      expect(OfflineTtsService.isNetworkVoice('en-us-x-iom-network'), isTrue);
      expect(OfflineTtsService.isNetworkVoice('en-GB-x-gbd-NETWORK'), isTrue);
      expect(OfflineTtsService.isNetworkVoice('en-us-x-iom-local'), isFalse);
      expect(OfflineTtsService.isNetworkVoice('en-gb-x-rjs-local'), isFalse);
    });
  });

  group('OfflineTtsService.pickMaleVoiceName', () {
    test('never returns a network voice even when it is the only option', () {
      final voices = [
        voice('en-us-x-iom-network', 'en-US'),
        voice('en-us-x-iol-network', 'en-US'),
      ];
      expect(OfflineTtsService.pickMaleVoiceName(voices, 'en-US'), isNull);
    });

    test('picks the local voice when both kinds are installed', () {
      final voices = [
        voice('en-us-x-iom-network', 'en-US'),
        voice('en-us-x-iom-local', 'en-US'),
      ];
      final picked = OfflineTtsService.pickMaleVoiceName(voices, 'en-US');
      expect(picked, 'en-us-x-iom-local');
      expect(OfflineTtsService.isNetworkVoice(picked!), isFalse);
    });

    test('prefers the requested locale', () {
      final voices = [
        voice('en-gb-x-rjs-local', 'en-GB'),
        voice('en-us-x-iom-local', 'en-US'),
      ];
      expect(OfflineTtsService.pickMaleVoiceName(voices, 'en-GB'), 'en-gb-x-rjs-local');
      expect(OfflineTtsService.pickMaleVoiceName(voices, 'en-US'), 'en-us-x-iom-local');
    });

    test('falls back to a local male voice from another locale', () {
      final voices = [
        voice('en-gb-x-rjs-local', 'en-GB'),
        voice('en-us-x-iom-network', 'en-US'),
      ];
      final picked = OfflineTtsService.pickMaleVoiceName(voices, 'en-US');
      expect(picked, 'en-gb-x-rjs-local');
    });

    test('ignores female voices', () {
      final voices = [
        voice('en-us-x-sfg-local', 'en-US'),
        voice('en-us-x-iom-local', 'en-US'),
      ];
      expect(OfflineTtsService.pickMaleVoiceName(voices, 'en-US'), 'en-us-x-iom-local');
    });
  });
}
