/// عينة amplitude من الميكروفون: الوقت (من بداية التسجيل) والقيمة.
class AmplitudeSample {
  const AmplitudeSample({required this.ms, required this.amplitude});

  final int ms;
  final int amplitude;
}

/// المدة اللي فيها صوت فعلاً داخل التسجيل (بلا السكات ديال البداية والنهاية).
class SpeechSpan {
  const SpeechSpan({required this.startMs, required this.endMs, required this.hasVoice});

  final int startMs;
  final int endMs;

  /// واش لقينا صوت حقيقي (ماشي غير ضوضاء).
  final bool hasVoice;

  int get durationMs => hasVoice ? (endMs - startMs).clamp(0, 1 << 31) : 0;

  Duration get duration => Duration(milliseconds: durationMs);

  static const SpeechSpan none = SpeechSpan(startMs: 0, endMs: 0, hasVoice: false);
}

/// كيلقى حدود الهضرة داخل تسجيل فيه سكات.
///
/// علاش: المتعلم كيبدا يسجل، كيسكت ثانية، كيهضر، وكيسكت ثانية قبل ما يوقف.
/// إلا قيسنا المدة كاملة، السرعة كتطلع غالطة والدرجة كتقول «بعيد» على تسجيل
/// واضح. هاد الحساب كياخد غير من أول عينة فيها صوت حتى آخر عينة فيها صوت.
///
/// العتبة ديناميكية: أعلى amplitude فالتسجيل × 0.08، وبحد أدنى ثابت باش
/// الضوضاء ديال الخلفية ما تتحسبش صوت.
class SpeechSpanDetector {
  const SpeechSpanDetector._();

  /// أقل عتبة: تحت هادشي كيتحسب سكات/ضوضاء.
  static const int minThreshold = 1200;

  /// نسبة من أعلى amplitude كتحدد واش العينة فيها صوت.
  static const double peakRatio = 0.08;

  /// أقل مدة هضرة كنقبلوها: تحت هادشي ما كاين حتى جملة.
  static const int minSpeechMs = 400;

  static SpeechSpan detect(List<AmplitudeSample> samples) {
    if (samples.isEmpty) return SpeechSpan.none;
    var peak = 0;
    for (final sample in samples) {
      if (sample.amplitude > peak) peak = sample.amplitude;
    }
    if (peak <= 0) return SpeechSpan.none;

    final ratioThreshold = (peak * peakRatio).round();
    final threshold = ratioThreshold < minThreshold ? minThreshold : ratioThreshold;

    int? start;
    int? end;
    for (final sample in samples) {
      if (sample.amplitude < threshold) continue;
      start ??= sample.ms;
      end = sample.ms;
    }
    if (start == null || end == null) return SpeechSpan.none;
    if (end - start < minSpeechMs) {
      // صوت قصير بزاف: غالباً ضغطة ولا كلمة وحدة — ما كنعطيوش درجة.
      return SpeechSpan(startMs: start, endMs: end, hasVoice: false);
    }
    return SpeechSpan(startMs: start, endMs: end, hasVoice: true);
  }
}
