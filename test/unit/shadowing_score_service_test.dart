import 'package:flutter_test/flutter_test.dart';

import '../../lib/core/services/shadowing_score_service.dart';

void main() {
  const model = Duration(milliseconds: 1500); // «Hello, how are you?»
  const words = 4;

  ShadowingScore evaluate({
    Duration speech = const Duration(milliseconds: 1500),
    Duration modelDuration = model,
    bool hasVoice = true,
    int wordCount = words,
  }) =>
      ShadowingScoreService.evaluate(
        wordCount: wordCount,
        speechDuration: speech,
        modelDuration: modelDuration,
        hasVoice: hasVoice,
      );

  test('هضرة بنفس مدة النموذج = إيقاع قريب', () {
    final result = evaluate();
    expect(result.hasVoice, isTrue);
    expect(result.band, ShadowingBand.close);
    expect(result.reasonAr.isNotEmpty, isTrue);
    expect(result.wordsPerMinute, 160);
  });

  test('تسجيل فيه سكات فالبداية والنهاية (بعد ما تحيد) = قريب', () {
    final result = evaluate(speech: const Duration(milliseconds: 1600));
    expect(result.band, ShadowingBand.close);
  });

  test('سريع بزاف = بعيد، وبطيء بزاف = بعيد', () {
    expect(evaluate(speech: const Duration(milliseconds: 600)).band, ShadowingBand.far);
    expect(evaluate(speech: const Duration(milliseconds: 3200)).band, ShadowingBand.far);
  });

  test('شوية بعيد = متوسط', () {
    expect(evaluate(speech: const Duration(milliseconds: 800)).band, ShadowingBand.medium);
  });

  test('بلا صوت = ما كاين حتى درجة', () {
    final result = evaluate(hasVoice: false);
    expect(result.hasVoice, isFalse);
    expect(result.band, isNull);
    expect(result.reasonAr, contains('ما سمعتش صوت'));
  });

  test('هضرة قصيرة بزاف = بلا درجة', () {
    expect(evaluate(speech: const Duration(milliseconds: 200)).hasVoice, isFalse);
  });

  test('حدود «قريب» واسعة: 0.6 و1.6 مازال قريب', () {
    expect(evaluate(speech: const Duration(milliseconds: 900)).band, ShadowingBand.close);
    expect(evaluate(speech: const Duration(milliseconds: 2400)).band, ShadowingBand.close);
  });
}
