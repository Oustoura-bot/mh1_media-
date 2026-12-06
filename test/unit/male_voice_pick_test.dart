import 'package:flutter_test/flutter_test.dart';
import 'package:english_journey_60/core/services/offline_tts_service.dart';

void main() {
  test('picks a known male voice, avoids female ones, null when none', () {
    final voices = [
      {'name': 'en-us-x-sfg-local', 'locale': 'en-US'},
      {'name': 'en-us-x-iol-local', 'locale': 'en-US'},
      {'name': 'en-gb-x-rjs-local', 'locale': 'en-GB'},
    ];
    expect(OfflineTtsService.pickMaleVoiceName(voices, 'en-US'), 'en-us-x-iol-local');
    expect(OfflineTtsService.pickMaleVoiceName(voices, 'en-GB'), 'en-gb-x-rjs-local');
    expect(
        OfflineTtsService.pickMaleVoiceName([
          {'name': 'en-us-x-sfg-local', 'locale': 'en-US'},
          {'name': 'x-female-voice', 'locale': 'en-US'}
        ], 'en-US'),
        isNull);
  });
}
