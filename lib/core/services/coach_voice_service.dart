import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'phrase_audio_assets.dart';
import 'audio_playback_service.dart';

import 'say_it_engine.dart';

/// لاعب ملفات الصوت المرفقة (قابل للحقن فالتيستات).
typedef BundledAudioPlayer = Future<bool> Function(String text);

/// لغة صوت المدرب: عربية إلا كان صوت عربي منصّب فالهاتف، وإلا إنجليزية.
enum CoachVoiceLanguage { arabic, english }

/// صوت المدرب فـ«قولها بالإنجليزية».
///
/// عندو محرك TTS **خاص بيه** (ماشي `OfflineTtsService`)، حيت المحرك العام
/// كيثبّت اللغة على الإنجليزية و`setLanguage` ديالو كيرجع كل شي لـen-US —
/// وهادشي هو اللي كان كيخلي الجمل العربية ما تتقراش.
///
/// كل شي محلي: بلا إنترنت وبلا أي API.
class CoachVoiceService {
  CoachVoiceService({FlutterTts? tts, BundledAudioPlayer? bundledAudio})
      : _tts = tts ?? FlutterTts(),
        _bundledAudio = bundledAudio;

  final FlutterTts _tts;

  /// لاعب الصوت المرفق (قابل للحقن فالتيستات).
  final BundledAudioPlayer? _bundledAudio;

  /// قناة أندرويد: كتحل شاشة إعدادات النطق ديال النظام باش المستخدم ينصّب
  /// حزمة الصوت العربي.
  static const MethodChannel _settingsChannel = MethodChannel('befahm/tts_settings');

  /// اللغات اللي كنجربوها بالترتيب (المغربية قبل الفصحى).
  static const List<String> arabicLocaleCandidates = ['ar-MA', 'ar-SA', 'ar', 'ar-EG'];

  static const String englishLocale = 'en-US';

  /// المفتاح ديال سويتش «صوت المدرب» (مفعّل افتراضياً).
  static const String prefsKey = 'ej60_coach_voice';

  bool _initialized = false;
  bool _initFailed = false;
  String? _arabicLocale;
  Completer<void>? _idle;

  bool get isReady => _initialized;
  bool get initFailed => _initFailed;
  bool get arabicAvailable => _arabicLocale != null;
  String? get arabicLocale => _arabicLocale;
  CoachVoiceLanguage get language =>
      arabicAvailable ? CoachVoiceLanguage.arabic : CoachVoiceLanguage.english;

  /// واش كيهدر دابا؟ (باش الميكرو يتسناه قبل ما يبدا)
  bool get isSpeaking => _idle != null;

  /// كتختار لغة عربية من اللغات المتاحة فالمحرك.
  ///
  /// الأولوية للترتيب فـ[arabicLocaleCandidates]، ومن بعد أي لغة كتبدا بـ`ar`.
  /// كترجع `null` إلا ما كان حتى صوت عربي.
  static String? pickArabicLocale(Iterable<String> availableLocales) {
    final normalized = <String, String>{};
    for (final locale in availableLocales) {
      final value = locale.replaceAll('_', '-').trim();
      if (value.isEmpty) continue;
      normalized[value.toLowerCase()] = value;
    }
    for (final candidate in arabicLocaleCandidates) {
      final match = normalized[candidate.toLowerCase()];
      if (match != null) return match;
    }
    for (final entry in normalized.entries) {
      if (entry.key.startsWith('ar')) return entry.value;
    }
    return null;
  }

  /// ملفات صوت المدرب المرفقة مع التطبيق (بصوت بشري مولّد).
  static const String coachAudioRoot = 'assets/audio/coach';

  static String audioPathFor(String text) =>
      '$coachAudioRoot/${PhraseAudioAssets.keyFor(text)}.ogg';

  final AudioPlaybackService _player = AudioPlaybackService();

  /// كتشغل الملف المرفق إلا كان، وإلا كترجع false (فنرجعو لـTTS).
  ///
  /// مهم: إلا لقا الملف وشتغل، `speak()` كترجع بلا ما تعيّط على TTS — باش ما
  /// يهدرش جوج أصوات على نفس الجملة.
  Future<bool> playBundled(String text) async {
    final injected = _bundledAudio;
    if (injected != null) return injected(text);
    final path = audioPathFor(text);
    try {
      await rootBundle.load(path);
    } catch (_) {
      return false;
    }
    return _player.playAssetAndWait(path);
  }

  /// واش النص فيه حروف عربية؟ (باش ما نقراوش نص إنجليزي بصوت عربي).
  static final RegExp _arabicScript = RegExp(r'[\u0600-\u06FF\u0750-\u077F\uFB50-\uFDFF\uFE70-\uFEFF]');

  static bool containsArabic(String text) => _arabicScript.hasMatch(text);

  /// اللغة المناسبة للنص: العربي للمحرك العربي، الإنجليزي للمحرك الإنجليزي.
  static CoachVoiceLanguage languageForText(String text) =>
      containsArabic(text) ? CoachVoiceLanguage.arabic : CoachVoiceLanguage.english;

  /// جملة إعلان الجملة الجديدة.
  static String announceLine(
    CoachVoiceLanguage language,
    String arabicSentence, {
    required bool isNext,
  }) {
    if (language == CoachVoiceLanguage.arabic) {
      return isNext
          ? 'الآن. $arabicSentence'
          : 'ما هي هذه الجملة بالإنجليزية؟ $arabicSentence';
    }
    return isNext ? 'Now. Say it in English.' : 'Say this sentence in English.';
  }

  /// جملة المدرب بعد الجواب.
  static String verdictLine(
    CoachVoiceLanguage language,
    SayItVerdict verdict, {
    required int correctCount,
  }) {
    final cheer = _encouragementsAr[correctCount % _encouragementsAr.length];
    if (language == CoachVoiceLanguage.arabic) {
      switch (verdict) {
        case SayItVerdict.correct:
          return 'أحسنت. $cheer';
        case SayItVerdict.close:
          return 'قريب جدًا.';
        case SayItVerdict.wrong:
          return 'أعد المحاولة مرة أخرى.';
        case SayItVerdict.noSpeech:
          return 'حاول مجددًا.';
      }
    }
    switch (verdict) {
      case SayItVerdict.correct:
        return 'Correct. Well done!';
      case SayItVerdict.close:
        return 'Almost. Keep going.';
      case SayItVerdict.wrong:
      case SayItVerdict.noSpeech:
        return 'Try again.';
    }
  }

  static const List<String> _encouragementsAr = [
    'ممتاز!',
    'عمل جيد!',
    'واصل!',
    'رائع!',
  ];

  /// جمّل المدرب مقسّمة لمقاطع (باش كل مقطع يتقرا من الملف المرفق ديالو).
  static List<String> announceSegments(
    CoachVoiceLanguage language,
    String arabicSentence, {
    required bool isNext,
  }) {
    if (language == CoachVoiceLanguage.arabic) {
      return [
        isNext ? 'الآن.' : 'ما هي هذه الجملة بالإنجليزية؟',
        arabicSentence,
      ];
    }
    return [announceLine(language, arabicSentence, isNext: isNext)];
  }

  /// مقاطع جواب المدرب.
  static List<String> verdictSegments(
    CoachVoiceLanguage language,
    SayItVerdict verdict, {
    required int correctCount,
  }) {
    final cheer = _encouragementsAr[correctCount % _encouragementsAr.length];
    if (language == CoachVoiceLanguage.arabic) {
      switch (verdict) {
        case SayItVerdict.correct:
          return ['أحسنت.', cheer];
        case SayItVerdict.close:
          return ['قريب جدًا.'];
        case SayItVerdict.wrong:
          return ['أعد المحاولة مرة أخرى.'];
        case SayItVerdict.noSpeech:
          return ['حاول مجددًا.'];
      }
    }
    return [verdictLine(language, verdict, correctCount: correctCount)];
  }

  /// كتنطق مقاطع واحد ورا الآخر: كل مقطع من الملف المرفق ديالو، وإلا TTS.
  Future<bool> speakSegments(List<String> segments) async {
    final parts = segments.where((s) => s.trim().isNotEmpty).toList();
    if (parts.isEmpty) return false;
    // باش `waitUntilIdle` تخدم حتى مع الملفات المرفقة (ماشي غير TTS).
    _idle ??= Completer<void>();
    var ok = true;
    try {
      for (final part in parts) {
        final spoke = await speak(part);
        ok = ok && spoke;
        if (!spoke) break;
      }
    } finally {
      _finishSpeaking();
    }
    return ok;
  }

  /// كتهيّئ المحرك وكتشوف واش كاين صوت عربي. كتعاود المحاولة إلا فشلات.
  Future<void> ensureReady() async {
    if (_initialized) return;
    try {
      if (!kIsWeb && Platform.isAndroid) {
        try {
          await _tts.setEngine('com.google.android.tts');
        } catch (e) {
          debugPrint('CoachVoice setEngine skipped: $e');
        }
      }
      _tts.setCompletionHandler(_finishSpeaking);
      _tts.setCancelHandler(_finishSpeaking);
      _tts.setErrorHandler((message) {
        debugPrint('CoachVoice speak error: $message');
        _finishSpeaking();
      });

      // 1) من لائحة الأصوات المتاحة (أدق من isLanguageAvailable).
      final locales = <String>[];
      try {
        final voices = await _tts.getVoices;
        if (voices is List) {
          for (final voice in voices) {
            if (voice is Map) {
              final locale = voice['locale']?.toString();
              if (locale != null && locale.isNotEmpty) locales.add(locale);
            }
          }
        }
      } catch (e) {
        debugPrint('CoachVoice getVoices failed: $e');
      }
      _arabicLocale = pickArabicLocale(locales);

      // 2) إلا ما لقيناش، نسولو المحرك مباشرة على كل مرشح.
      if (_arabicLocale == null) {
        for (final candidate in arabicLocaleCandidates) {
          try {
            final available = await _tts.isLanguageAvailable(candidate);
            if (available == true || available == 1) {
              _arabicLocale = candidate;
              break;
            }
          } catch (e) {
            debugPrint('CoachVoice isLanguageAvailable($candidate) failed: $e');
          }
        }
      }

      _initFailed = false;
      _initialized = true;
      debugPrint(
        'CoachVoice ready: arabic=${_arabicLocale ?? "missing"} voices=${locales.length}',
      );
    } catch (e) {
      _initFailed = true;
      debugPrint('CoachVoice init failed: $e');
    }
  }

  /// كتهدر الجملة بالعربية إلا كان الصوت العربي، وإلا بالإنجليزية.
  ///
  /// كترجع `true` إلا المحرك قبل النطق. كتعاود محاولة وحدة بعد إعادة تهيئة.
  Future<bool> speak(String text, {CoachVoiceLanguage? force}) async {
    if (text.trim().isEmpty) return false;
    // 1) ملف صوت مرفق (الأفضل جودة)، وإلا 2) محرك النطق فالجهاز.
    if (await playBundled(text)) return true;
    for (var attempt = 0; attempt < 2; attempt++) {
      await ensureReady();
      // التوجيه حسب لغة النص نفسو: نص إنجليزي كيتقرا دايماً بصوت إنجليزي.
      final language = force ?? languageForText(text);
      final locale = language == CoachVoiceLanguage.arabic
          ? (_arabicLocale ?? englishLocale)
          : englishLocale;
      try {
        await _tts.stop();
        await _tts.setLanguage(locale);
        await _tts.setSpeechRate(language == CoachVoiceLanguage.arabic ? 0.42 : 0.5);
        await _tts.setVolume(1.0);
        await _tts.setPitch(1.0);
        _idle ??= Completer<void>();
        final result = await _tts.speak(text);
        if (result == 1 || result == true) return true;
        debugPrint('CoachVoice speak returned $result (attempt ${attempt + 1})');
        _finishSpeaking();
      } catch (e) {
        debugPrint('CoachVoice speak failed (attempt ${attempt + 1}): $e');
        _finishSpeaking();
      }
      // محاولة تانية بعد إعادة تهيئة المحرك (مثلاً كان مشغول).
      _initialized = false;
    }
    return false;
  }

  /// كتهدر وكتسنى التسالي (ولا 6 ثواني كحد أقصى)، باش الميكرو ما يبداش
  /// والصوت مازال كيهدر.
  Future<void> speakAndWait(String text, {CoachVoiceLanguage? force}) async {
    final started = await speak(text, force: force);
    if (!started) return;
    final idle = _idle;
    if (idle == null) return;
    await idle.future.timeout(const Duration(seconds: 6), onTimeout: () {});
  }

  /// كتسنى الصوت يسالي بلا ما تقتلو (كنستعملوها قبل ما يبدا الميكرو).
  Future<void> waitUntilIdle({Duration timeout = const Duration(seconds: 30)}) async {
    final idle = _idle;
    if (idle == null) return;
    await idle.future.timeout(timeout, onTimeout: () {});
  }

  /// واش المدرب مازال كيهدر دابا؟
  bool get isSpeaking {
    final idle = _idle;
    return idle != null && !idle.isCompleted;
  }

  void _finishSpeaking() {
    final idle = _idle;
    _idle = null;
    if (idle != null && !idle.isCompleted) idle.complete();
  }

  Future<void> stop() async {
    try {
      await _tts.stop();
    } catch (e) {
      debugPrint('CoachVoice stop failed: $e');
    }
    _finishSpeaking();
  }

  /// كتحل شاشة إعدادات النطق ديال النظام (باش يتنصّب صوت العربية).
  Future<bool> openSystemTtsSettings() async {
    try {
      final opened = await _settingsChannel.invokeMethod<bool>('open');
      return opened ?? false;
    } catch (e) {
      debugPrint('CoachVoice openSystemTtsSettings failed: $e');
      return false;
    }
  }
}
