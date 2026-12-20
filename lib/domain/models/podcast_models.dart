/// حلقة بودكاست تعليمية: صوت حقيقي (بشري) مرفق مع التطبيق، مع النص الكامل
/// وكلمات مفتاحية بالعربية. كلشي محلي وكيخدم بلا إنترنت.
class PodcastEpisode {
  const PodcastEpisode({
    required this.id,
    required this.level,
    required this.titleEn,
    required this.titleAr,
    required this.summaryAr,
    required this.assetPath,
    required this.durationSeconds,
    required this.sourceLabel,
    required this.sourceUrl,
    required this.transcript,
    this.keyWords = const [],
  });

  final String id;

  /// المستوى: A1، A2، B1 ولا B2.
  final String level;
  final String titleEn;
  final String titleAr;

  /// وصف قصير بالدارجة: على شنو هاد الحلقة.
  final String summaryAr;

  /// مسار الملف الصوتي داخل assets (بلا assets/، بحال ما كيحتاج audioplayers).
  final String assetPath;
  final int durationSeconds;

  /// المصدر (VOA Learning English) والرابط الأصلي.
  final String sourceLabel;
  final String sourceUrl;

  /// النص الكامل ديال الحلقة، سطر بسطر، مع اسم اللي كيهضر إلا كان حوار.
  final List<PodcastLine> transcript;

  /// كلمات مفتاحية بالترجمة العربية.
  final List<PodcastWord> keyWords;

  String get durationLabel {
    final m = durationSeconds ~/ 60;
    final s = durationSeconds % 60;
    return '$m:${s.toString().padLeft(2, '0')}';
  }

  /// النص الكامل كجملة وحدة (للنسخ ولا للبحث).
  String get fullText => transcript.map((l) => l.text).join(' ');

  int get wordCount =>
      fullText.split(RegExp(r'\s+')).where((w) => w.isNotEmpty).length;
}

/// سطر من النص: كلام شخص معين، ولا فقرة بلا اسم متحدث.
class PodcastLine {
  const PodcastLine({this.speaker, required this.text});

  final String? speaker;
  final String text;

  bool get hasSpeaker => speaker != null && speaker!.trim().isNotEmpty;
}

/// كلمة مفتاحية فالحلقة مع معناها بالعربية.
class PodcastWord {
  const PodcastWord({required this.en, required this.ar});

  final String en;
  final String ar;
}

/// سؤال فهم على حلقة بودكاست: 3 أسئلة بعد الاستماع.
///
/// الأسئلة مبنية على النص اللي كيتسمع فالحلقة (ماشي على العنوان)، باش
/// تقيس واش المستمع فهم الصوت فعلاً.
class PodcastQuestion {
  const PodcastQuestion({
    required this.questionAr,
    required this.options,
    required this.correctIndex,
    required this.explanationAr,
  });

  final String questionAr;
  final List<String> options;
  final int correctIndex;

  /// علاش هاد الجواب صحيح، بمعلومة من الحلقة نفسها.
  final String explanationAr;

  String get correctOption => options[correctIndex];
}
