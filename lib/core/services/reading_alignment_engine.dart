/// محرك محاذاة كلمات القراءة (Offline Reading Alignment Engine).
///
/// كيقارن نص الجملة الأصلية مع النص اللي تعرف عليه محرك التعرف على الكلام،
/// وكيعطي حالة لكل كلمة من الجملة:
/// - صحيحة (correct): كتطابق الكلمة الأصلية وكتتحسب.
/// - مشكوك فيها (uncertain): قريبة ولا الثقة ضعيفة، وما كتتحسبش.
/// - غالطة ولا ناقصة (wrong): كتتحسب غلطة.
/// كلشي محلي 100%: بلا شبكة وبلا خدمة خارجية.
class ReadingAlignmentEngine {
  const ReadingAlignmentEngine._();

  /// تحت هاد العتبة كنعتبرو الكلام مشكوك فيه ماشي غالط.
  static const double lowConfidenceThreshold = 0.4;

  static const double _gapCost = 1.0;
  static const double _substitutionCost = 1.4;
  static const double _nearCost = 0.6;

  /// كيحسب نتيجة جملة وحدة.
  ///
  /// [confidence] هي ثقة المحرك فالنص كامل (0..1)، و[confidence] < 0 كتعني
  /// أن المحرك ما عطاناش ثقة أصلاً.
  static SentenceReadingResult align({
    required String sentence,
    required String transcript,
    double confidence = -1,
  }) {
    final target = tokenize(sentence);
    final spoken = tokenize(transcript);

    if (target.isEmpty) {
      return SentenceReadingResult(
        sentence: sentence,
        transcript: transcript,
        words: const <ReadingWordResult>[],
        extraWords: const <String>[],
        confidence: confidence,
      );
    }

    if (spoken.isEmpty) {
      return SentenceReadingResult(
        sentence: sentence,
        transcript: transcript,
        confidence: confidence,
        extraWords: const <String>[],
        words: [
          for (final token in target)
            ReadingWordResult(word: token.raw, status: ReadingWordStatus.wrong),
        ],
      );
    }

    final n = target.length;
    final m = spoken.length;
    final cost = List<List<double>>.generate(n + 1, (_) => List<double>.filled(m + 1, 0));
    for (var i = 0; i <= n; i++) {
      cost[i][0] = i * _gapCost;
    }
    for (var j = 0; j <= m; j++) {
      cost[0][j] = j * _gapCost;
    }
    for (var i = 1; i <= n; i++) {
      for (var j = 1; j <= m; j++) {
        final pair = cost[i - 1][j - 1] + _pairCost(target[i - 1].normalized, spoken[j - 1].normalized);
        final delete = cost[i - 1][j] + _gapCost;
        final insert = cost[i][j - 1] + _gapCost;
        var best = pair;
        if (delete < best) best = delete;
        if (insert < best) best = insert;
        cost[i][j] = best;
      }
    }

    final statuses = List<ReadingWordResult?>.filled(n, null);
    final extras = <String>[];
    var i = n;
    var j = m;
    while (i > 0 || j > 0) {
      if (i > 0 && j > 0) {
        final pair = _pairCost(target[i - 1].normalized, spoken[j - 1].normalized);
        if ((cost[i][j] - (cost[i - 1][j - 1] + pair)).abs() < 1e-9) {
          statuses[i - 1] = _classify(
            raw: target[i - 1].raw,
            heardRaw: spoken[j - 1].raw,
            targetNorm: target[i - 1].normalized,
            heardNorm: spoken[j - 1].normalized,
            confidence: confidence,
          );
          i--;
          j--;
          continue;
        }
      }
      if (i > 0 && (j == 0 || (cost[i][j] - (cost[i - 1][j] + _gapCost)).abs() < 1e-9)) {
        statuses[i - 1] = ReadingWordResult(word: target[i - 1].raw, status: ReadingWordStatus.wrong);
        i--;
        continue;
      }
      if (j > 0) {
        extras.add(spoken[j - 1].raw);
        j--;
        continue;
      }
      break;
    }

    return SentenceReadingResult(
      sentence: sentence,
      transcript: transcript,
      confidence: confidence,
      extraWords: extras.reversed.toList(growable: false),
      words: [
        for (var k = 0; k < n; k++)
          statuses[k] ?? ReadingWordResult(word: target[k].raw, status: ReadingWordStatus.wrong),
      ],
    );
  }

  static ReadingWordResult _classify({
    required String raw,
    required String heardRaw,
    required String targetNorm,
    required String heardNorm,
    required double confidence,
  }) {
    final hasConfidence = confidence >= 0;
    if (targetNorm == heardNorm) {
      if (hasConfidence && confidence < lowConfidenceThreshold) {
        return ReadingWordResult(
          word: raw,
          status: ReadingWordStatus.uncertain,
          heard: heardRaw,
          confidence: confidence,
        );
      }
      return ReadingWordResult(
        word: raw,
        status: ReadingWordStatus.correct,
        confidence: hasConfidence ? confidence : null,
      );
    }
    if (_isNear(targetNorm, heardNorm)) {
      return ReadingWordResult(
        word: raw,
        status: ReadingWordStatus.uncertain,
        heard: heardRaw,
        confidence: hasConfidence ? confidence : null,
      );
    }
    return ReadingWordResult(word: raw, status: ReadingWordStatus.wrong, heard: heardRaw);
  }

  static double _pairCost(String a, String b) {
    if (a == b) return 0;
    if (_isNear(a, b)) return _nearCost;
    return _substitutionCost;
  }

  /// كلمة قريبة: فرق حرف ولا جوج حسب طول الكلمة (خطأ تعرف عادي، ماشي غلطة).
  static bool _isNear(String a, String b) {
    if (a == b) return true;
    if (a.isEmpty || b.isEmpty) return false;
    final shortest = a.length < b.length ? a.length : b.length;
    if (shortest <= 2) return false;
    final distance = levenshtein(a, b);
    if (shortest <= 4) return distance <= 1;
    if (shortest <= 7) return distance <= 2;
    return distance <= 3;
  }

  static int levenshtein(String a, String b) {
    if (a == b) return 0;
    if (a.isEmpty) return b.length;
    if (b.isEmpty) return a.length;
    var previous = List<int>.generate(b.length + 1, (index) => index);
    for (var i = 0; i < a.length; i++) {
      final current = <int>[i + 1];
      for (var j = 0; j < b.length; j++) {
        final cost = a[i] == b[j] ? 0 : 1;
        final insert = current[j] + 1;
        final delete = previous[j + 1] + 1;
        final replace = previous[j] + cost;
        var best = insert;
        if (delete < best) best = delete;
        if (replace < best) best = replace;
        current.add(best);
      }
      previous = current;
    }
    return previous.last;
  }

  /// تقسيم النص لكلمات: كنحافظو على الكلمة كيما كتبان (بالنقطة) وكنعطيو
  /// نسخة منظمة للمقارنة (حروف صغيرة، بلا ترقيم).
  static List<ReadingToken> tokenize(String text) {
    final tokens = <ReadingToken>[];
    for (final raw in text.split(RegExp(r'\s+'))) {
      if (raw.trim().isEmpty) continue;
      final normalized = normalizeWord(raw);
      if (normalized.isEmpty) continue;
      tokens.add(ReadingToken(raw: raw, normalized: normalized));
    }
    return tokens;
  }

  static String normalizeWord(String word) {
    return word
        .toLowerCase()
        .replaceAll('\u2019', "'")
        .replaceAll('\u2018', "'")
        .replaceAll(RegExp(r"[^a-z0-9']"), '')
        // الاختصارات: don't = dont
        .replaceAll("'", '');
  }
}

class ReadingToken {
  const ReadingToken({required this.raw, required this.normalized});

  final String raw;
  final String normalized;
}

enum ReadingWordStatus { correct, uncertain, wrong }

extension ReadingWordStatusAr on ReadingWordStatus {
  String get labelAr {
    switch (this) {
      case ReadingWordStatus.correct:
        return 'صحيحة';
      case ReadingWordStatus.uncertain:
        return 'مشكوك فيها';
      case ReadingWordStatus.wrong:
        return 'غالطة';
    }
  }

  /// غير الغلطة المؤكدة كتتحسب فالنسبة (المشكوك فيه ما كيتحسبش).
  bool get countsAsError => this == ReadingWordStatus.wrong;
}

class ReadingWordResult {
  const ReadingWordResult({
    required this.word,
    required this.status,
    this.heard,
    this.confidence,
  });

  final String word;
  final ReadingWordStatus status;

  /// اللي سمعو المحرك فبلاصة هاد الكلمة (إلا كان مختالف).
  final String? heard;
  final double? confidence;
}

class SentenceReadingResult {
  const SentenceReadingResult({
    required this.sentence,
    required this.transcript,
    required this.words,
    required this.extraWords,
    required this.confidence,
  });

  final String sentence;
  final String transcript;
  final List<ReadingWordResult> words;

  /// كلمات زايدة قالها المتعلم وماشي فالجملة.
  final List<String> extraWords;
  final double confidence;

  int get correctCount => words.where((word) => word.status == ReadingWordStatus.correct).length;

  int get uncertainCount => words.where((word) => word.status == ReadingWordStatus.uncertain).length;

  int get wrongCount => words.where((word) => word.status == ReadingWordStatus.wrong).length;

  /// الكلمات اللي كتتحسب فالنسبة.
  int get countedCount => correctCount + wrongCount;

  /// النسبة من 100: الصحيحة من المحسوبة (المشكوك فيه ما كيتحسبش).
  int get scorePercent {
    if (words.isEmpty) return 0;
    if (countedCount == 0) return 100;
    return ((correctCount * 100) / countedCount).round().clamp(0, 100).toInt();
  }

  bool get isPerfect => wrongCount == 0 && uncertainCount == 0;

  /// الكلمات اللي خاصها إعادة، بلا تكرار، وبترتيب الجملة.
  List<String> get wordsToRetry {
    final seen = <String>{};
    final out = <String>[];
    for (final word in words) {
      if (word.status == ReadingWordStatus.correct) continue;
      final key = ReadingAlignmentEngine.normalizeWord(word.word);
      if (key.isEmpty || seen.contains(key)) continue;
      seen.add(key);
      out.add(word.word);
    }
    return out;
  }
}
