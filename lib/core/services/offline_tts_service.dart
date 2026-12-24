import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter_tts/flutter_tts.dart';

/// خدمة النطق الصوتي أوفلاين (Offline Text-to-Speech Service)
/// تعتمد على محرك الصوت المدمج في نظام أندرويد (Google TTS / System Voice Engine)
/// تعمل 100% دون الحاجة إلى إنترنت وتدعم en-US و en-GB وتغيير الصوت والسرعة
class OfflineTtsService {
  static final OfflineTtsService _instance = OfflineTtsService._internal();
  factory OfflineTtsService() => _instance;
  OfflineTtsService._internal();

  FlutterTts? _flutterTts;
  bool _isInitialized = false;
  bool _isPlaying = false;
  bool _isEnglishPackAvailable = true;
  double _currentRate = 0.4; // معدل نطق هادئ ومناسب للتعلم
  String _currentLocale = 'en-US';
  VoidCallback? _onStartCallback;
  VoidCallback? _onCompleteCallback;
  void Function(String message)? _onErrorCallback;

  bool get isPlaying => _isPlaying;
  double get currentRate => _currentRate;
  String get currentLocale => _currentLocale;
  bool get isEnglishPackAvailable => _isEnglishPackAvailable;

  void setHandlers({
    VoidCallback? onStart,
    VoidCallback? onComplete,
    void Function(String message)? onError,
  }) {
    _onStartCallback = onStart;
    _onCompleteCallback = onComplete;
    _onErrorCallback = onError;
  }

  Future<void> init() async {
    if (_isInitialized) return;

    try {
      _flutterTts = FlutterTts();

      // إعدادات أندرويد المتقدمة لضمان النطق دون إنترنت
      if (!kIsWeb && Platform.isAndroid) {
        try {
          await _flutterTts?.setEngine('com.google.android.tts');
        } catch (_) {}
      }

      try {
        final langAvailable = await _flutterTts?.isLanguageAvailable(_currentLocale);
        if (langAvailable == false || langAvailable == 0) {
          _isEnglishPackAvailable = false;
        }
      } catch (_) {}

      await _flutterTts?.setLanguage(_currentLocale);
      await _flutterTts?.setSpeechRate(_currentRate);
      await _flutterTts?.setVolume(1.0);
      await _flutterTts?.setPitch(1.0);

      _flutterTts?.setStartHandler(() {
        _isPlaying = true;
        _onStartCallback?.call();
      });

      _flutterTts?.setCompletionHandler(() {
        _isPlaying = false;
        _onCompleteCallback?.call();
      });

      _flutterTts?.setCancelHandler(() {
        _isPlaying = false;
        _onCompleteCallback?.call();
      });

      _flutterTts?.setErrorHandler((msg) {
        _isPlaying = false;
        debugPrint('Offline TTS Error: $msg');
        _onErrorCallback?.call(msg.toString());
      });

      _isInitialized = true;
      await _applyMaleVoice();
    } catch (e) {
      debugPrint('Failed to initialize Flutter TTS: $e');
    }
  }

  /// صوت شبكي؟ أصوات Google TTS اللي فاسمها `-network` كاتحتاج إنترنت،
  /// وحنا كنضمنو بلي التطبيق كايستعمل غير أصوات محلية.
  static bool isNetworkVoice(String name) =>
      name.toLowerCase().contains('network');

  /// رسالة واضحة ملي ما كاينش صوت إنجليزي محلي على الجهاز.
  static const String noOfflineVoiceMessageAr =
      'النطق الإنجليزي ما كاينش أوفلاين على هاد الهاتف. نزّل حزمة الصوت الإنجليزي '
      'من إعدادات النظام (الإعدادات  -  اللغة والإدخال  -  تحويل النص إلى كلام  -  تثبيت '
      'بيانات الصوت)، ومن بعد عاود جرّب.';

  /// أصوات Google TTS الرجالية المحلية المعروفة (بالترتيب: الأوضح أولاً).
  /// الأصوات الشبكية (`-network`) محيدة عمداً: ما كنختاروهاش حتى إلا كانت
  /// الوحيدة المتوفرة، حيت التطبيق كيدّعي أنه أوفلاين 100%.
  static const List<String> _knownMaleVoices = [
    'en-us-x-iom-local',
    'en-us-x-iol-local',
    'en-us-x-tpd-local',
    'en-gb-x-rjs-local',
    'en-gb-x-gbd-local',
  ];

  String? selectedVoiceName;

  /// واش لقينا صوت إنجليزي محلي فعلاً على هاد الجهاز؟
  bool _hasLocalEnglishVoice = false;
  bool get hasLocalEnglishVoice => _hasLocalEnglishVoice;

  /// يختار صوت رجل واضح للنطق إن وُجد على الجهاز (الجهاز يحدد المتاح)
  static String? pickMaleVoiceName(List<Map<String, String>> voices, String locale) {
    final prefix = locale.toLowerCase().replaceAll('_', '-');
    // صوت شبكي ما كايتختارش أبداً، حتى إلا كان هو الوحيد فالقائمة.
    final localVoices =
        voices.where((v) => !isNetworkVoice(v['name'] ?? '')).toList();
    if (localVoices.isEmpty) return null;
    final sameLocale = localVoices
        .where((v) => (v['locale'] ?? '').toLowerCase().replaceAll('_', '-') == prefix)
        .toList();
    for (final pool in [sameLocale, localVoices]) {
      for (final known in _knownMaleVoices) {
        for (final v in pool) {
          if ((v['name'] ?? '').toLowerCase() == known) return v['name'];
        }
      }
      for (final v in pool) {
        final n = (v['name'] ?? '').toLowerCase();
        if (n.contains('male') && !n.contains('female')) return v['name'];
      }
    }
    return null;
  }

  Future<void> _applyMaleVoice() async {
    try {
      final voices = await getAvailableEnglishVoices();
      final name = pickMaleVoiceName(voices, _currentLocale);
      if (name == null) {
        // ما كاينش صوت رجالي محلي. إلا كان على الأقل صوت إنجليزي محلي
        // كنخليو المحرك يختار من عندو، وإلا كنعلنو بلي النطق ما كاينش أوفلاين.
        _hasLocalEnglishVoice = voices.isNotEmpty;
        return;
      }
      final locale = voices.firstWhere((v) => v['name'] == name)['locale'] ?? _currentLocale;
      await _flutterTts?.setVoice({'name': name, 'locale': locale});
      selectedVoiceName = name;
      _hasLocalEnglishVoice = true;
      await _flutterTts?.setPitch(0.9);
    } catch (e) {
      debugPrint('Male voice selection skipped: $e');
    }
  }

  /// تبديل اللغة بين الإنجليزية الأمريكية والبريطانية
  Future<bool> setLanguage(String locale) async {
    final normalized = (locale == 'en_GB' || locale == 'en-GB') ? 'en-GB' : 'en-US';
    _currentLocale = normalized;
    if (!_isInitialized) await init();
    try {
      final available = await _flutterTts?.isLanguageAvailable(normalized);
      if (available == false || available == 0) {
        _isEnglishPackAvailable = false;
        return false;
      }
      await _flutterTts?.setLanguage(normalized);
      await _applyMaleVoice();
      _isEnglishPackAvailable = true;
      return true;
    } catch (_) {
      return false;
    }
  }

  /// جلب الأصوات الإنجليزية المتاحة على الجهاز إن وُجدت
  /// الأصوات الإنجليزية المتاحة على الجهاز. الافتراضي: المحلية فقط،
  /// حيت الأصوات الشبكية كاتحتاج إنترنت وكاتخالف وعد «أوفلاين 100%».
  Future<List<Map<String, String>>> getAvailableEnglishVoices({
    bool localOnly = true,
  }) async {
    if (!_isInitialized) await init();
    try {
      final rawVoices = await _flutterTts?.getVoices;
      if (rawVoices is! List) return const [];
      final voices = <Map<String, String>>[];
      for (final item in rawVoices) {
        if (item is Map) {
          final name = item['name']?.toString() ?? '';
          final locale = item['locale']?.toString() ?? '';
          if (name.isEmpty || !locale.toLowerCase().startsWith('en')) continue;
          if (localOnly && isNetworkVoice(name)) continue;
          voices.add({'name': name, 'locale': locale});
        }
      }
      return voices;
    } catch (_) {
      return const [];
    }
  }

  /// تعيين صوت معين من الأصوات المتوفرة
  Future<void> setVoice(String name, String locale) async {
    if (!_isInitialized) await init();
    try {
      await _flutterTts?.setVoice({'name': name, 'locale': locale});
    } catch (_) {}
  }

  /// نطق جملة أو كلمة بالإنجليزية دون إنترنت
  Future<bool> speak(String text, {double? rate}) async {
    if (text.trim().isEmpty) return false;
    if (!_isInitialized) {
      await init();
    }

    // بلا حزمة صوت إنجليزي محلية ما كنحاولوش الشبكة فالصمت: كنقولوها للمستخدم.
    if (!_isEnglishPackAvailable) {
      _onErrorCallback?.call(noOfflineVoiceMessageAr);
      return false;
    }

    try {
      if (rate != null) {
        await _flutterTts?.setSpeechRate(rate);
      } else {
        await _flutterTts?.setSpeechRate(_currentRate);
      }

      await _flutterTts?.stop();
      final res = await _flutterTts?.speak(text);
      _isPlaying = true;
      return res != 0;
    } catch (e) {
      _isPlaying = false;
      debugPrint('Error speaking text offline: $e');
      return false;
    }
  }

  /// ضبط سرعة النطق (0.75x, 1.0x, 1.25x)
  Future<void> setRate(double rate) async {
    _currentRate = rate * 0.45; // معايرة تناسب محرك أندرويد
    try {
      await _flutterTts?.setSpeechRate(_currentRate);
    } catch (_) {}
  }

  /// إيقاف الصوت
  Future<void> stop() async {
    try {
      await _flutterTts?.stop();
      _isPlaying = false;
      _onCompleteCallback?.call();
    } catch (e) {
      debugPrint('Error stopping TTS: $e');
    }
  }
}
