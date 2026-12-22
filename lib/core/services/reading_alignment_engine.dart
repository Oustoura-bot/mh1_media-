/// محرك محاذاة كلمات القراءة (Offline Reading Alignment Engine).
///
/// كيقارن نص الجملة الأصلية مع النص اللي تعرف عليه محرك التعرف على الكلام،
/// وكيعطي حالة لكل كلمة من الجملة:
/// - صحيحة (correct): كتطابق الكلمة الأصلية وكتتحسب.
/// - مشكوك فيها (uncertain): قريبة ولا الثقة ضعيفة، وما كتتحسبش.
/// - غالطة ولا ناقصة (wrong): كتتحسب غلطة.
/// كلشي محلي 100%: بلا شبكة وبلا خدمة خارجية.
///
/// قاعدة مهمة: إلا ما سمعناش حتى كلام، ولا النص المسموع ما عندو حتى شي
/// حاجة مشتركة مع الجملة، ما كنحسبوش نتيجة أصلاً ([SentenceReadingResult.heardNothing])
/// باش ما نعطيوش 0% على شي حاجة ما سمعناهاش.
class ReadingAlignmentEngine {
  const ReadingAlignmentEngine._();

  /// تحت هاد العتبة كنعتبرو الكلام مشكوك فيه ماشي غالط.
  static const double lowConfidenceThreshold = 0.4;

  static const double _gapCost = 1.0;
  static const double _substitutionCost = 1.4;
  static const double _nearCost = 0.6;

  /// كلمات الحشو اللي كيزيدها محرك التعرف: ما كتأثرش فالمحاذاة.
  static const Set<String> _fillerWords = <String>{
    'um',
    'umm',
    'uh',
    'uhh',
    'er',
    'erm',
    'ah',
    'eh',
    'hmm',
    'mm',
    'mmm',
    'oh',
    'uhm',
  };

  /// كلمات وظيفية قصيرة: إلا ضاعت من النص المسموع كنقولو «مشكوك فيها»
  /// ماشي «غالطة»، حيت محرك التعرف كيحيدهم بزاف.
  static const Set<String> _functionWords = <String>{
    'a',
    'an',
    'the',
    'of',
    'to',
    'and',
    'or',
    'in',
    'on',
    'at',
    'is',
    'are',
    'am',
    'was',
    'were',
    'be',
    'been',
    'it',
    'its',
    'i',
    'my',
    'me',
    'you',
    'your',
    'he',
    'she',
    'we',
    'they',
    'that',
    'this',
    'with',
    'for',
    'as',
    'do',
    'does',
    'did',
    'but',
    'so',
    'by',
    'from',
    'have',
    'has',
    'had',
    'will',
    'can',
  };

  /// نفس الكلمات الوظيفية، ولكن بالصيغة اللي كنقارنو بيها.
  static final Set<String> _functionCanon = <String>{
    for (final word in _functionWords) _canonical(word),
  };

  /// الأرقام: المحرك غالباً كيكتب «7» فبلاصة «seven».
  static const Map<String, String> _numberWords = <String, String>{
    '0': 'zero',
    '1': 'one',
    '2': 'two',
    '3': 'three',
    '4': 'four',
    '5': 'five',
    '6': 'six',
    '7': 'seven',
    '8': 'eight',
    '9': 'nine',
    '10': 'ten',
    '11': 'eleven',
    '12': 'twelve',
    '13': 'thirteen',
    '14': 'fourteen',
    '15': 'fifteen',
    '16': 'sixteen',
    '17': 'seventeen',
    '18': 'eighteen',
    '19': 'nineteen',
    '20': 'twenty',
    '30': 'thirty',
    '40': 'forty',
    '50': 'fifty',
    '60': 'sixty',
    '70': 'seventy',
    '80': 'eighty',
    '90': 'ninety',
  };

  /// الحروف المشكولة (é, á, ü...) كترجع لحرفها العادي قبل المقارنة.
  static const Map<String, String> _accentFolds = <String, String>{
    'à': 'a', 'á': 'a', 'â': 'a', 'ã': 'a', 'ä': 'a', 'å': 'a',
    'è': 'e', 'é': 'e', 'ê': 'e', 'ë': 'e',
    'ì': 'i', 'í': 'i', 'î': 'i', 'ï': 'i',
    'ò': 'o', 'ó': 'o', 'ô': 'o', 'õ': 'o', 'ö': 'o',
    'ù': 'u', 'ú': 'u', 'û': 'u', 'ü': 'u',
    'ñ': 'n', 'ç': 'c', 'ý': 'y', 'ÿ': 'y', 'ß': 'ss',
  };

  /// كلمات كتنطق بحال بحال: كانساويهم قبل المقارنة باش المتعلم ما يتحاسبش
  /// على اختلاف ديال الكتابة (their/there، to/too، see/sea...).
  static const Map<String, String> _homophones = <String, String>{
    'their': 'their',
    'there': 'their',
    'theyre': 'their',
    'theirs': 'their',
    'to': 'to',
    'too': 'to',
    'two': 'to',
    'for': 'for',
    'four': 'for',
    'fore': 'for',
    'sea': 'sea',
    'see': 'sea',
    'here': 'here',
    'hear': 'here',
    'write': 'write',
    'right': 'write',
    'rite': 'write',
    'one': 'one',
    'won': 'one',
    'by': 'by',
    'buy': 'by',
    'bye': 'by',
    'no': 'no',
    'know': 'no',
    'knows': 'nose',
    'nose': 'nose',
    'your': 'your',
    'youre': 'your',
    'weather': 'weather',
    'whether': 'weather',
    'whole': 'whole',
    'hole': 'whole',
    'son': 'son',
    'sun': 'son',
    'night': 'night',
    'knight': 'night',
    'meet': 'meet',
    'meat': 'meet',
    'piece': 'piece',
    'peace': 'piece',
    'wait': 'wait',
    'weight': 'wait',
    'break': 'break',
    'brake': 'break',
    'plain': 'plain',
    'plane': 'plain',
    'through': 'through',
    'threw': 'through',
    'sale': 'sail',
    'sail': 'sail',
    'tail': 'tale',
    'tale': 'tale',
    'week': 'weak',
    'weak': 'weak',
    'which': 'which',
    'witch': 'which',
    'be': 'be',
    'bee': 'be',
    'i': 'i',
    'eye': 'i',
    'owe': 'oh',
    'oh': 'oh',
    'wear': 'wear',
    'where': 'wear',
    'would': 'would',
    'wood': 'would',
    'ate': 'ate',
    'eight': 'ate',
    'been': 'been',
    'bean': 'been',
    'board': 'board',
    'bored': 'board',
    'cell': 'cell',
    'sell': 'cell',
    'dear': 'dear',
    'deer': 'dear',
    'fair': 'fair',
    'fare': 'fair',
    'hair': 'hair',
    'hare': 'hair',
    'new': 'new',
    'knew': 'new',
    'mail': 'mail',
    'male': 'mail',
    'pair': 'pair',
    'pear': 'pair',
    'rain': 'rain',
    'reign': 'rain',
    'road': 'road',
    'rode': 'road',
    'rowed': 'road',
    'some': 'some',
    'sum': 'some',
    'steal': 'steal',
    'steel': 'steal',
    'straight': 'straight',
    'strait': 'straight',
    'blue': 'blue',
    'blew': 'blue',
    'sent': 'cent',
    'cent': 'cent',
    'scent': 'cent',
    'our': 'our',
    'hour': 'our',
    'in': 'in',
    'inn': 'in',
    'or': 'or',
    'oar': 'or',
    'ore': 'or',
    'site': 'sight',
    'sight': 'sight',
    'cite': 'sight',
    'so': 'so',
    'sew': 'so',
    'stair': 'stair',
    'stare': 'stair',
    'tea': 'tea',
    'tee': 'tea',
    'way': 'way',
    'weigh': 'way',
    'air': 'air',
    'heir': 'air',
    'bear': 'bare',
    'bare': 'bare',
    'bread': 'bread',
    'bred': 'bread',
    'course': 'course',
    'coarse': 'course',
    'great': 'great',
    'grate': 'great',
    'hall': 'hall',
    'haul': 'hall',
    'heal': 'heal',
    'heel': 'heal',
    'high': 'hi',
    'hi': 'hi',
    'horse': 'horse',
    'hoarse': 'horse',
    'need': 'need',
    'knead': 'need',
    'lesson': 'lesson',
    'lessen': 'lesson',
    'morning': 'morning',
    'mourning': 'morning',
    'pain': 'pain',
    'pane': 'pain',
    'peak': 'peak',
    'peek': 'peak',
    'pole': 'pole',
    'poll': 'pole',
    'pour': 'pour',
    'pore': 'pour',
    'pray': 'pray',
    'prey': 'pray',
    'rap': 'rap',
    'wrap': 'rap',
    'real': 'real',
    'reel': 'real',
    'scene': 'scene',
    'seen': 'scene',
    'seam': 'seam',
    'seem': 'seam',
    'shoe': 'shoe',
    'shoo': 'shoe',
    'sole': 'sole',
    'soul': 'sole',
    'stake': 'stake',
    'steak': 'stake',
    'sweet': 'sweet',
    'suite': 'sweet',
    'throne': 'throne',
    'thrown': 'throne',
    'tide': 'tide',
    'tied': 'tide',
    'toe': 'toe',
    'tow': 'toe',
    'vary': 'vary',
    'very': 'vary',
    'waist': 'waist',
    'waste': 'waist',
    'war': 'war',
    'wore': 'war',
    'warn': 'warn',
    'worn': 'warn',
    'well': 'well',
    'weal': 'well',
    'whose': 'whose',
    'whos': 'whose',
    'yoke': 'yoke',
    'yolk': 'yoke',
  };

  /// كيحسب نتيجة جملة وحدة.
  ///
  /// [confidence] هي ثقة المحرك فالنص كامل (0..1). القيمة 0 ولا قيمة سالبة
  /// كتعني أن المحرك ما عطاناش ثقة (بعض الأجهزة كترجع 0.0 دايماً).
  static SentenceReadingResult align({
    required String sentence,
    required String transcript,
    double confidence = -1,
  }) {
    final target = tokenize(sentence);
    final spokenAll = tokenize(transcript);
    final spoken = [
      for (final token in spokenAll)
        if (!_fillerWords.contains(token.normalized)) token,
    ];

    if (target.isEmpty) {
      return SentenceReadingResult(
        sentence: sentence,
        transcript: transcript,
        words: const <ReadingWordResult>[],
        extraWords: const <String>[],
        confidence: confidence,
      );
    }

    // ما سمعناش حتى كلمة: ما كنسجلوش نتيجة، كنقولو للمتعلم يعاود.
    if (spoken.isEmpty) {
      return SentenceReadingResult.heardNothing(
        sentence: sentence,
        transcript: transcript,
        confidence: confidence,
      );
    }

    final targetWords = [for (final token in target) _compareWord(token)];
    final spokenWords = [for (final token in spoken) _compareWord(token)];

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
        final pair = cost[i - 1][j - 1] + _pairCost(targetWords[i - 1], spokenWords[j - 1]);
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
    var contractionExtras = 0;
    // شحال من كلمة عندها شي علاقة بالهدف (تطابق، خطأ صغير، ولا قريبة).
    var meaningfulMatches = 0;
    var i = n;
    var j = m;
    while (i > 0 || j > 0) {
      if (i > 0 && j > 0) {
        final pair = _pairCost(targetWords[i - 1], spokenWords[j - 1]);
        if ((cost[i][j] - (cost[i - 1][j - 1] + pair)).abs() < 1e-9) {
          if (_sameWord(targetWords[i - 1], spokenWords[j - 1]) ||
              _isNear(targetWords[i - 1].canon, spokenWords[j - 1].canon)) {
            meaningfulMatches++;
          }
          statuses[i - 1] = _classify(
            raw: target[i - 1].raw,
            heardRaw: spoken[j - 1].raw,
            target: targetWords[i - 1],
            heard: spokenWords[j - 1],
            confidence: confidence,
          );
          i--;
          j--;
          continue;
        }
      }
      if (i > 0 && (j == 0 || (cost[i][j] - (cost[i - 1][j] + _gapCost)).abs() < 1e-9)) {
        final missingNorm = targetWords[i - 1].canon;
        statuses[i - 1] = ReadingWordResult(
          word: target[i - 1].raw,
          // كلمة وظيفية قصيرة ضاعت من النص: مشكوك فيها، ماشي غلطة.
          status: _functionCanon.contains(missingNorm)
              ? ReadingWordStatus.uncertain
              : ReadingWordStatus.wrong,
        );
        i--;
        continue;
      }
      if (j > 0) {
        // كلمة زايدة من توسيع اختصار (مثلاً «can't» مقابل «can»): كتزيد معنى
        // ماشي فالجملة، فكتتحسب غلطة. غيرها من الكلمات الزايدة ما كتتحسبش.
        if (spoken[j - 1].fromContraction) {
          contractionExtras++;
        } else {
          extras.add(spoken[j - 1].raw);
        }
        j--;
        continue;
      }
      break;
    }

    final words = <ReadingWordResult>[
      for (var k = 0; k < n; k++)
        statuses[k] ??
            ReadingWordResult(
              word: target[k].raw,
              status: _functionCanon.contains(targetWords[k].canon)
                  ? ReadingWordStatus.uncertain
                  : ReadingWordStatus.wrong,
            ),
    ];

    // ولا حتى كلمة ما عندها شي علاقة بالجملة: غالباً المحرك سمع شي حاجة أخرى
    // ولا ما سمعش الجملة. ما كنحسبوش هادشي غلطات فحق المتعلم.
    if (meaningfulMatches == 0) {
      return SentenceReadingResult.heardNothing(
        sentence: sentence,
        transcript: transcript,
        confidence: confidence,
      );
    }

    return SentenceReadingResult(
      sentence: sentence,
      transcript: transcript,
      confidence: confidence,
      extraWords: extras.reversed.toList(growable: false),
      words: words,
      contractionExtras: contractionExtras,
    );
  }

  static ReadingWordResult _classify({
    required String raw,
    required String heardRaw,
    required _CompareWord target,
    required _CompareWord heard,
    required double confidence,
  }) {
    // 0 ولا أقل = المحرك ما عطاناش ثقة، ماشي «ثقة ضعيفة».
    final hasConfidence = confidence > 0;
    final targetNorm = target.canon;
    final heardNorm = heard.canon;

    // الثقة اللي كيرجعها المحرك على الجملة كاملة ماشي على كل كلمة: ما
    // كتخليش الكلمة اللي تطابقات بالضبط تولي «مشكوك فيها»، حيت هادشي كيخلي
    // قراءة صحيحة كاملة بلا نتيجة على أجهزة كترجع ثقة ضعيفة.
    // كلمة تطابقت (ولا اختصار كيرجع لأصلو، ولا خطأ حرف واحد) = صحيحة.
    if (_sameWord(target, heard) || _isSmallSlip(targetNorm, heardNorm)) {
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
    // الثقة ما كتخبيش الغلط: الأجهزة كترجع ثقة ضعيفة (0.3) على قراءة
    // صحيحة، فما كنستعملوهاش باش نبدلو حالة الكلمة. كتبقى غير معطى
    // كيتسجل فـ[ReadingWordResult.confidence].
    // ملاحظة: الكلمة الوظيفية اللي ضاعت كاملة من النص المسموع كتولي
    // «مشكوك فيها» (فالفرع اللي فوق)، ولكن اللي تبدلت بكلمة أخرى (I'll
    // مقابل I) كتتحسب غلطة، حيت المتعلم قال كلمة مخالفة ماشي ما قالش والو.
    return ReadingWordResult(word: raw, status: ReadingWordStatus.wrong, heard: heardRaw);
  }

  static double _pairCost(_CompareWord a, _CompareWord b) {
    if (_sameWord(a, b)) return 0;
    if (_isNear(a.canon, b.canon)) return _nearCost;
    return _substitutionCost;
  }

  /// كلمة جاهزة للمقارنة: الشكل المطبع.
  static _CompareWord _compareWord(ReadingToken token) {
    return _CompareWord(canon: _canonical(token.normalized));
  }

  /// واش الكلمتين نفس الشي بالضبط بعد التطبيع.
  static bool _sameWord(_CompareWord a, _CompareWord b) => a.canon == b.canon;

  /// خطأ صغير مقبول: حرف واحد فكلمة من 4 حروف ولا أكثر (ولا جوج فكلمة طويلة
  /// من 8 حروف ولا أكثر). هاد الحالة كتتحسب صحيحة، ماشي غلطة.
  static bool _isSmallSlip(String a, String b) {
    if (a == b) return true;
    if (a.isEmpty || b.isEmpty) return false;
    final shortest = a.length < b.length ? a.length : b.length;
    if (shortest < 4) return false;
    final distance = levenshtein(a, b);
    if (shortest <= 7) return distance <= 1;
    return distance <= 2;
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

  /// المقارنة كتوقع على الكلمة المطبعة + المرادفات الصوتية + تبسيط الحروف
  /// (ph = f، ck = k، الحرف المضاعف = حرف واحد).
  static String _canonical(String normalized) {
    final number = _numberWords[normalized];
    if (number != null) return number;
    final homophone = _homophones[normalized];
    if (homophone != null) return homophone;
    var folded = normalized;
    folded = folded.replaceAll('ph', 'f');
    folded = folded.replaceAll('ck', 'k');
    folded = folded.replaceAll('qu', 'kw');
    folded = folded.replaceAll('wh', 'w');
    folded = folded.replaceAll('dg', 'j');
    folded = folded.replaceAllMapped(RegExp(r'(.)\1+'), (match) => match.group(1)!);
    return folded;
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
      final expansion = _contractionExpansion(normalized, raw);
      if (expansion != null) {
        for (final word in expansion) {
          tokens.add(
            ReadingToken(raw: word, normalized: word, fromContraction: true),
          );
        }
        continue;
      }
      tokens.add(ReadingToken(raw: raw, normalized: normalized));
    }
    return tokens;
  }

  /// الاختصارات اللي هي نفس الكلمة مكتوبة قصيرة: don't = do not،
  /// I'm = I am، it's = it is، we're = we are.
  ///
  /// ماشي كل اختصار: «I'll» ماشي «I» و«can't» ماشي «can» — هادوك كيبقاو
  /// كلمات مخالفين وكيتحسبو غلطة.
  static const Map<String, List<String>> _contractionWords = <String, List<String>>{
    // n't = not
    'dont': ['do', 'not'],
    'doesnt': ['does', 'not'],
    'didnt': ['did', 'not'],
    'cant': ['can', 'not'],
    'wont': ['will', 'not'],
    'isnt': ['is', 'not'],
    'arent': ['are', 'not'],
    'wasnt': ['was', 'not'],
    'werent': ['were', 'not'],
    'havent': ['have', 'not'],
    'hasnt': ['has', 'not'],
    'hadnt': ['had', 'not'],
    'couldnt': ['could', 'not'],
    'wouldnt': ['would', 'not'],
    'shouldnt': ['should', 'not'],
    'mustnt': ['must', 'not'],
    // 'm = am
    'im': ['i', 'am'],
    // 's = is (غير إلا كانت مكتوبة بالفوطة، حيت «its» و«hes» كلمات أخرى)
    'its': ['it', 'is'],
    'thats': ['that', 'is'],
    'whats': ['what', 'is'],
    'theres': ['there', 'is'],
    'heres': ['here', 'is'],
    'hes': ['he', 'is'],
    'shes': ['she', 'is'],
    'whos': ['who', 'is'],
    // 're = are (بالفوطة فقط، حيت «were» كلمة أخرى)
    'were': ['we', 'are'],
    'theyre': ['they', 'are'],
    'youre': ['you', 'are'],
  };

  /// الاختصارات اللي ما كتوسعش إلا كانت مكتوبة بالفوطة فالأصل، حيت بلا فوطة
  /// كتولي كلمة عادية («its» ماشي «it is»، «were» ماشي «we are»).
  static const Set<String> _apostropheOnlyContractions = <String>{
    'its',
    'thats',
    'whats',
    'theres',
    'heres',
    'hes',
    'shes',
    'whos',
    'im',
    'were',
    'theyre',
    'youre',
  };

  static List<String>? _contractionExpansion(String normalized, String raw) {
    final expansion = _contractionWords[normalized];
    if (expansion == null) return null;
    if (_apostropheOnlyContractions.contains(normalized) &&
        !(raw.contains("'") || raw.contains('\u2019'))) {
      return null;
    }
    return expansion;
  }

  static String normalizeWord(String word) {
    final buffer = StringBuffer();
    for (final rune in word.toLowerCase().runes) {
      final char = String.fromCharCode(rune);
      final folded = _accentFolds[char];
      buffer.write(folded ?? char);
    }
    return buffer
        .toString()
        .replaceAll('\u2019', "'")
        .replaceAll('\u2018', "'")
        .replaceAll(RegExp(r"[^a-z0-9']"), '')
        // الاختصارات: don't = dont
        .replaceAll("'", '');
  }
}

class ReadingToken {
  const ReadingToken({
    required this.raw,
    required this.normalized,
    this.fromContraction = false,
  });

  final String raw;
  final String normalized;

  /// الكلمة جات من توسيع اختصار (don't ← do not). إلا كانت وحدها زايدة
  /// فالنص المسموع، كتتحسب غلطة حيت كتزيد معنى ماشي فالجملة.
  final bool fromContraction;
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
    this.heardNothing = false,
    this.contractionExtras = 0,
  });

  /// ما سمعناش كلام (ولا النص المسموع ما عندو شي حاجة مشتركة مع الجملة):
  /// ما كايناش نتيجة، والمتعلم كيعاود بلا ما يتحاسب.
  factory SentenceReadingResult.heardNothing({
    required String sentence,
    required String transcript,
    double confidence = -1,
  }) {
    return SentenceReadingResult(
      sentence: sentence,
      transcript: transcript,
      words: const <ReadingWordResult>[],
      extraWords: const <String>[],
      confidence: confidence,
      heardNothing: true,
    );
  }

  final String sentence;
  final String transcript;
  final List<ReadingWordResult> words;

  /// كلمات زايدة قالها المتعلم وماشي فالجملة.
  final List<String> extraWords;
  final double confidence;

  /// واش هاد المحاولة ما تسجلتش حيت ما سمعناش كلام واضح.
  final bool heardNothing;

  /// كلمات زايدة جات من توسيع اختصار (can't مقابل can): كتتحسب غلطة.
  final int contractionExtras;

  int get correctCount => words.where((word) => word.status == ReadingWordStatus.correct).length;

  int get uncertainCount => words.where((word) => word.status == ReadingWordStatus.uncertain).length;

  int get wrongCount =>
      words.where((word) => word.status == ReadingWordStatus.wrong).length + contractionExtras;

  /// الكلمات اللي كتتحسب فالنسبة.
  int get countedCount => correctCount + wrongCount;

  /// واش عندنا نتيجة نحسبو عليها؟
  ///
  /// إلا كان كلشي مشكوك فيه، ما عندناش حتى كلمة مؤكدة، فما كنعطيوش نسبة:
  /// 100% على جملة ما تأكداتش فيها حتى كلمة كانت كذبة على المستخدم.
  /// نفس الشي إلا ما سمعناش والو، ولا الجملة خاوية.
  bool get hasScore => !heardNothing && countedCount > 0;

  /// النسبة من 100: الصحيحة من المحسوبة (المشكوك فيه ما كيتحسبش).
  ///
  /// إلا ما كانش عندنا نتيجة ([hasScore] = false) كنرجعو 0، وهاد الرقم ما
  /// كيتعرضش للمستخدم كأنه نقطة: الواجهة كتعرض «—» وكتقول ليه يعاود.
  int get scorePercent {
    if (!hasScore) return 0;
    return ((correctCount * 100) / countedCount).round().clamp(0, 100).toInt();
  }

  bool get isPerfect => !heardNothing && wrongCount == 0 && uncertainCount == 0;

  /// الكلمات اللي خاصها إعادة، بلا تكرار، وبترتيب الجملة.
  List<String> get wordsToRetry {
    if (heardNothing) return const <String>[];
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

/// كلمة جاهزة للمقارنة: الشكل المطبع، وأصل الاختصار إلا كانت اختصار.
class _CompareWord {
  const _CompareWord({required this.canon});

  final String canon;
}
