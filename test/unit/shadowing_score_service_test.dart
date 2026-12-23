import 'package:flutter_test/flutter_test.dart';

import '../../lib/core/services/shadowing_score_service.dart';

void main() {
  const model = Duration(seconds: 4);
  const words = 10;

  ShadowingScore? score({
    Duration user = const Duration(seconds: 4),
    Duration modelDuration = model,
    int bytes = 20000,
    int wordCount = words,
  }) =>
      ShadowingScoreService.evaluate(
        wordCount: wordCount,
        userDuration: user,
        modelDuration: modelDuration,
        fileBytes: bytes,
      );

  test('تسجيل بنفس مدة النموذج = قريب', () {
    final result = score();
    expect(result, isNotNull);
    expect(result!.band, ShadowingBand.close);
    expect(result.reasonAr.isNotEmpty, isTrue);
    expect(result.wordsPerMinute, 150);
  });

  test('تسجيل سريع بزاف على النموذج = بعيد وسببو واضح', () {
    final result = score(user: const Duration(seconds: 1, milliseconds: 500));
    expect(result!.band, ShadowingBand.far);
    expect(result.reasonAr, contains('سريع'));
  });

  test('تسجيل طويل بزاف على النموذج = بعيد', () {
    final result = score(user: const Duration(seconds: 8));
    expect(result!.band, ShadowingBand.far);
    expect(result.reasonAr, contains('طويل'));
  });

  test('شوية أسرع من النموذج = متوسط', () {
    final result = score(user: const Duration(seconds: 2, milliseconds: 800));
    expect(result!.band, ShadowingBand.medium);
  });

  test('تسجيل صامت (ملف صغير) = بلا نتيجة، ماشي درجة غالطة', () {
    expect(score(bytes: 400), isNull);
  });

  test('تسجيل قصير بزاف (أقل من ثانية) = بلا نتيجة', () {
    expect(score(user: const Duration(milliseconds: 700)), isNull);
  });

  test('نموذج بمدة صفر = بلا نتيجة', () {
    expect(score(modelDuration: Duration.zero), isNull);
  });

  test('إيقاع بطيء بزاف كينقص للدرجة المتوسطة', () {
    final result = score(
      user: const Duration(seconds: 9),
      modelDuration: const Duration(seconds: 9),
      wordCount: 6,
    );
    expect(result!.band, ShadowingBand.medium);
    expect(result.wordsPerMinute, lessThan(85));
  });

  test('حدود المدة: 0.75 و1.35 مازال قريب', () {
    expect(score(user: const Duration(seconds: 3))!.band, ShadowingBand.close);
    expect(
      score(
        user: const Duration(milliseconds: 5400),
        modelDuration: const Duration(seconds: 4),
      )!.band,
      ShadowingBand.close,
    );
  });
}
