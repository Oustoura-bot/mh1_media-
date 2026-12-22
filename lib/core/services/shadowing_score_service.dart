/// درجة تقريبية لـ**إيقاع** تسجيل «الظل الصوتي» — محلية، بلا إنترنت.
///
/// هادشي ماشي تقييم نطق: كنقارنو غير مدة الهضرة (بلا السكات ديال البداية
/// والنهاية) مع مدة النموذج، وواش التسجيل فيه صوت فعلاً.
library;

/// مستوى القرب من إيقاع النموذج.
enum ShadowingBand {
  close('قريب'),
  medium('متوسط'),
  far('بعيد');

  const ShadowingBand(this.labelAr);

  final String labelAr;
}

/// نتيجة المقارنة التقريبية للإيقاع.
class ShadowingScore {
  const ShadowingScore({
    required this.hasVoice,
    required this.band,
    required this.reasonAr,
    required this.wordsPerMinute,
    required this.durationRatio,
  });

  /// واش سمعنا صوت حقيقي فالتسجيل.
  final bool hasVoice;

  /// مستوى الإيقاع (null إلا ما كانش صوت).
  final ShadowingBand? band;

  /// جملة وحدة بالدارجة كتشرح علاش هاد النتيجة.
  final String reasonAr;

  /// سرعة الكلام فمدة الهضرة (كلمة/دقيقة).
  final int wordsPerMinute;

  /// مدة الهضرة ÷ مدة النموذج.
  final double durationRatio;

  /// تسجيل بلا صوت: ما كاين حتى درجة.
  static const ShadowingScore noVoice = ShadowingScore(
    hasVoice: false,
    band: null,
    reasonAr: 'ما سمعتش صوت فالتسجيل. عاود سجّل وقارب من الميكروفون.',
    wordsPerMinute: 0,
    durationRatio: 0,
  );
}

class ShadowingScoreService {
  const ShadowingScoreService._();

  /// تحت هاد المدة ما كاين حتى جملة.
  static const Duration minSpeech = Duration(milliseconds: 400);

  /// «قريب»: واسعة بزاف، حيت الإيقاع البشري كيتبدل.
  static const double closeLow = 0.6;
  static const double closeHigh = 1.6;

  /// «متوسط»: بعيد شوية ولكن مازال معقول.
  static const double mediumLow = 0.45;
  static const double mediumHigh = 2.0;

  /// كتحسب الدرجة من **مدة الهضرة** (ماشي مدة الملف كامل).
  static ShadowingScore evaluate({
    required int wordCount,
    required Duration speechDuration,
    required Duration modelDuration,
    required bool hasVoice,
  }) {
    if (!hasVoice || wordCount <= 0) return ShadowingScore.noVoice;
    if (speechDuration < minSpeech) return ShadowingScore.noVoice;
    if (modelDuration <= Duration.zero) return ShadowingScore.noVoice;

    final ratio = speechDuration.inMilliseconds / modelDuration.inMilliseconds;
    final minutes = speechDuration.inMilliseconds / 60000;
    final wpm = minutes <= 0 ? 0 : (wordCount / minutes).round();

    if (ratio >= closeLow && ratio <= closeHigh) {
      return ShadowingScore(
        hasVoice: true,
        band: ShadowingBand.close,
        reasonAr: 'إيقاعك قريب من النموذج. عاود مرة وحدة وسمع الفرق.',
        wordsPerMinute: wpm,
        durationRatio: ratio,
      );
    }

    final clearlyOff = ratio < mediumLow || ratio > mediumHigh;
    final band = clearlyOff ? ShadowingBand.far : ShadowingBand.medium;
    final reason = ratio < closeLow
        ? 'كنت سريع على النموذج — جرّب توقف شوية بين الكلمات.'
        : 'كنت بطيء على النموذج — جرّب تمشي بنفس سرعة النموذج بلا توقفات.';

    return ShadowingScore(
      hasVoice: true,
      band: band,
      reasonAr: reason,
      wordsPerMinute: wpm,
      durationRatio: ratio,
    );
  }
}
