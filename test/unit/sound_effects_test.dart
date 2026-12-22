import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:befahm/core/services/sound_effects_service.dart';

/// المؤثرات: ملفات موجودة، قصيرة، والـtoggle محفوظ وكيتطبق.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues(<String, Object>{});
  });

  test('الملفات الأربعة موجودة وقصيرة (< 0.4s)', () {
    for (final asset in SoundEffectsService.allAssets) {
      final file = File(asset);
      expect(file.existsSync(), isTrue, reason: '$asset ما كاينش');
      final bytes = file.lengthSync();
      final seconds = (bytes - 44) / (44100 * 2);
      expect(seconds, lessThan(0.4), reason: '$asset طويلة: ${seconds}s');
      expect(bytes, greaterThan(1000), reason: '$asset قصيرة بزاف');
    }
  });

  test('المؤثرات مفعّلة افتراضياً', () async {
    expect(await SoundEffectsService().enabled(), isTrue);
  });

  test('الـtoggle كيتحفظ وكيتقرا', () async {
    final service = SoundEffectsService();
    await service.setEnabled(false);
    expect(await service.enabled(), isFalse);
    await service.setEnabled(true);
    expect(await service.enabled(), isTrue);
  });
}
