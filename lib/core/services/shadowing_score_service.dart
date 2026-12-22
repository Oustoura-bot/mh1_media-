/// درجة تقريبية لتسجيل «الظل الصوتي» — محلية، بلا إنترنت وبلا أي خدمة خارجية.
///
/// هادشي **ماشي** تقييم نطق حقيقي: كنقارنو غير المدة والإيقاع (كلمات فالدقيقة)
/// وواش التسجيل فيه صوت فعلاً. الهدف: يعرف المتعلم واش قريب من سرعة النموذج
/// ولا بعيد، بجملة سبب وحدة بالدارجة.
library;

/// مستوى القرب من النموذج.
enum ShadowingBand {
  close('قريب'),
  medium('متوسط'),
  far('بعيد');

  const ShadowingBand(this.labelAr);

  final String labelAr;
}

/// نتيجة المقارنة التقريبية.
class ShadowingScore {
  const ShadowingScore({
    required this.band,
    required this.reasonAr,
    required this.wordsPerMinute,
    required this.durationRatio,
  });

  final ShadowingBand band;

  /// جملة وحدة بالدارجة كتشرح علاش هاد النتيجة.
  final String reasonAr;

  /// سرعة الكلام فالتسجيل (كلمة/دقيقة)، مقربة.
  final int wordsPerMinute;

  /// مدة التسجيل ÷ مدة النموذج.
  final double durationRatio;
}

class ShadowingScoreService {
  const ShadowingScoreService._();

  /// أقل مدة كنقبلوها: أقل من ثانية ما فيهاش جملة.
  static const Duration minDuration = Duration(seconds: 1);

  /// ملف أصغر من هادشي كيتحسب صامت (m4a صامت كيبقى صغير بزاف).
  static const int minBytes = 1500;

  /// حدود السرعة الطبيعية فالإنجليزية (كلمة/دقيقة).
  static const int slowWpm = 85;
  static const int fastWpm = 200;

  /// حدود المدة مقارنة مع النموذج.
  static const double closeLow = 0.75;
  static const double closeHigh = 1.35;
  static const double mediumLow = 0.5;
  static const double mediumHigh = 1.6;

  /// كترجع null إلا ما كانش تسجيل صالح (صامت ولا قصير بزاف).
  static ShadowingScore? evaluate({
    required int wordCount,
    required Duration userDuration,
    required Duration modelDuration,
    required int fileBytes,
  }) {
    if (wordCount <= 0) return null;
    if (userDuration < minDuration || fileBytes < minBytes) return null;
    if (modelDuration <= Duration.zero) return null;

    final ratio = userDuration.inMilliseconds / modelDuration.inMilliseconds;
    final minutes = userDuration.inMilliseconds / 60000;
    final wpm = minutes <= 0 ? 0 : (wordCount / minutes).round();

    var band = ShadowingBand.close;
    var reason = 'الإيقاع قريب من النموذج. عاود مرة وحدة وسمع الفرق.';

    if (ratio < closeLow) {
      band = ratio < mediumLow ? ShadowingBand.far : ShadowingBand.medium;
      reason = 'كنت سريع على النموذج — جرّب توقف شوية بين الكلمات.';
    } else if (ratio > closeHigh) {
      band = ratio > mediumHigh ? ShadowingBand.far : ShadowingBand.medium;
      reason = 'التسجيل طويل على النموذج — جرّب تمشي بنفس السرعة بلا توقفات.';
    } else if (wpm > fastWpm) {
      band = ShadowingBand.medium;
      reason = 'السرعة عالية ($wpm كلمة فالدقيقة) — النموذج أهدى شوية.';
    } else if (wpm > 0 && wpm < slowWpm) {
      band = ShadowingBand.medium;
      reason = 'التسجيل بطيء ($wpm كلمة فالدقيقة) — جرّب تقرأ بطلاقة أكثر.';
    }

    return ShadowingScore(
      band: band,
      reasonAr: reason,
      wordsPerMinute: wpm,
      durationRatio: ratio,
    );
  }
}
