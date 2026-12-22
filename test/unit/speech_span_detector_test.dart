import 'package:flutter_test/flutter_test.dart';

import '../../lib/core/services/speech_span_detector.dart';

List<AmplitudeSample> _samples(List<int> amplitudes, {int stepMs = 120}) {
  return [
    for (var i = 0; i < amplitudes.length; i++)
      AmplitudeSample(ms: i * stepMs, amplitude: amplitudes[i]),
  ];
}

void main() {
  test('كيحيد السكات من البداية والنهاية', () {
    final samples = _samples([
      200, 250, 300, 180, 220, 260, 240, 200, 280, 210, // سكات
      9000, 12000, 15000, 14000, 11000, 13000, 9000, 8000, 10000, 12000, 9000, 11000, 13000, // هضرة
      200, 180, 240, 300, 220, 260, 200, 180, 240, 220, // سكات
    ]);
    final span = SpeechSpanDetector.detect(samples);
    expect(span.hasVoice, isTrue);
    expect(span.startMs, 10 * 120);
    expect(span.endMs, 22 * 120);
    expect(span.durationMs, 12 * 120);
  });

  test('تسجيل صامت كامل = بلا صوت', () {
    final span = SpeechSpanDetector.detect(_samples([200, 210, 190, 205, 215, 200]));
    expect(span.hasVoice, isFalse);
    expect(span.durationMs, 0);
  });

  test('صوت قصير بزاف (ضغطة) = بلا صوت', () {
    final span = SpeechSpanDetector.detect(_samples([200, 9000, 200]));
    expect(span.hasVoice, isFalse);
  });

  test('بلا عينات = بلا صوت', () {
    expect(SpeechSpanDetector.detect(const []).hasVoice, isFalse);
  });

  test('العتبة ديناميكية: تسجيل هادي كيتقاس بالذروة ديالو', () {
    final span = SpeechSpanDetector.detect(_samples([
      100, 100, 1500, 2500, 3000, 2200, 1800, 100, 100, 100,
    ]));
    expect(span.hasVoice, isTrue);
    expect(span.startMs, 2 * 120);
    expect(span.endMs, 6 * 120);
  });
}
