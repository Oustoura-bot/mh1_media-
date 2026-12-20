import 'dart:convert';
import 'dart:io';

import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'phrase_audio_assets.dart';

/// تسجيل محفوظ (أحسن محاولة) لجملة وحدة فـوضع الظل الصوتي.
class ShadowingTake {
  const ShadowingTake({
    required this.sentenceKey,
    required this.path,
    required this.savedAt,
    required this.attempts,
  });

  /// مفتاح الجملة = نفس مفتاح ملف الصوت المرفق.
  final String sentenceKey;

  /// مسار ملف التسجيل المحفوظ، ولا null إلا ما تسجل حتى حاجة.
  final String? path;
  final DateTime? savedAt;

  /// شحال من مرة عاود المتعلم الجملة (كيتزاد حتى بلا ما يخبي).
  final int attempts;

  bool get hasTake => path != null && path!.isNotEmpty;

  ShadowingTake copyWith({String? path, DateTime? savedAt, int? attempts}) {
    return ShadowingTake(
      sentenceKey: sentenceKey,
      path: path ?? this.path,
      savedAt: savedAt ?? this.savedAt,
      attempts: attempts ?? this.attempts,
    );
  }

  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      if (path != null) 'path': path,
      if (savedAt != null) 'savedAt': savedAt!.toIso8601String(),
      'attempts': attempts,
    };
  }
}

/// خزان التسجيلات المحلية: ملف واحد لكل جملة فمجلد التطبيق + فهرس فـSharedPreferences.
///
/// كلشي محلي: التسجيل كيتخزن فمجلد المستندات ديال التطبيق، والفهرس غير مسارات.
class ShadowingTakeStore {
  ShadowingTakeStore({
    Future<Directory> Function()? directoryProvider,
    Future<SharedPreferences> Function()? prefsProvider,
  })  : _directoryProvider = directoryProvider ?? _defaultDirectory,
        _prefsProvider = prefsProvider ?? SharedPreferences.getInstance;

  static const String storageKey = 'befahm_shadowing_takes';

  final Future<Directory> Function() _directoryProvider;
  final Future<SharedPreferences> Function() _prefsProvider;

  static Future<Directory> _defaultDirectory() async {
    final base = await getApplicationDocumentsDirectory();
    final dir = Directory('${base.path}/shadowing');
    if (!dir.existsSync()) {
      await dir.create(recursive: true);
    }
    return dir;
  }

  static String keyForSentence(String sentenceEn) =>
      PhraseAudioAssets.keyFor(sentenceEn);

  /// فك الفهرس من نص JSON (دالة نقية، كتستعمل فالتستات).
  static Map<String, ShadowingTake> decodeIndex(String? raw) {
    if (raw == null || raw.trim().isEmpty) return <String, ShadowingTake>{};
    final result = <String, ShadowingTake>{};
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! Map) return result;
      decoded.forEach((key, value) {
        if (key is! String || value is! Map) return;
        final path = value['path'];
        final savedAt = value['savedAt'];
        final attempts = value['attempts'];
        result[key] = ShadowingTake(
          sentenceKey: key,
          path: path is String && path.isNotEmpty ? path : null,
          savedAt: savedAt is String ? DateTime.tryParse(savedAt) : null,
          attempts: attempts is int ? attempts : 0,
        );
      });
    } catch (_) {
      return <String, ShadowingTake>{};
    }
    return result;
  }

  static String encodeIndex(Map<String, ShadowingTake> takes) {
    return jsonEncode(
      takes.map((key, take) => MapEntry(key, take.toMap())),
    );
  }

  Future<Map<String, ShadowingTake>> load() async {
    try {
      final prefs = await _prefsProvider();
      return decodeIndex(prefs.getString(storageKey));
    } catch (_) {
      return <String, ShadowingTake>{};
    }
  }

  Future<Map<String, ShadowingTake>> _persist(
    Map<String, ShadowingTake> takes,
  ) async {
    final prefs = await _prefsProvider();
    await prefs.setString(storageKey, encodeIndex(takes));
    return takes;
  }

  /// كيتزاد عدد المحاولات بلا ما يتبدل التسجيل المحفوظ.
  Future<Map<String, ShadowingTake>> recordAttempt(String sentenceEn) async {
    final takes = await load();
    final key = keyForSentence(sentenceEn);
    final current = takes[key] ??
        ShadowingTake(sentenceKey: key, path: null, savedAt: null, attempts: 0);
    takes[key] = current.copyWith(attempts: current.attempts + 1);
    return _persist(takes);
  }

  /// كيحفظ أحسن محاولة: كينسخ الملف المؤقت لمجلد التطبيق ويسجل المسار.
  Future<Map<String, ShadowingTake>> saveBest({
    required String sentenceEn,
    required String recordedPath,
    DateTime? savedAt,
  }) async {
    final source = File(recordedPath);
    if (!source.existsSync()) {
      throw StateError('recording_missing');
    }
    final dir = await _directoryProvider();
    if (!dir.existsSync()) {
      await dir.create(recursive: true);
    }
    final key = keyForSentence(sentenceEn);
    final target = File('${dir.path}/$key.m4a');
    await source.copy(target.path);

    final takes = await load();
    final current = takes[key] ??
        ShadowingTake(sentenceKey: key, path: null, savedAt: null, attempts: 0);
    takes[key] = ShadowingTake(
      sentenceKey: key,
      path: target.path,
      savedAt: savedAt ?? DateTime.now(),
      attempts: current.attempts == 0 ? 1 : current.attempts,
    );
    return _persist(takes);
  }

  /// كيحيّد التسجيل المحفوظ (كنخليو عدد المحاولات).
  Future<Map<String, ShadowingTake>> removeTake(String sentenceEn) async {
    final takes = await load();
    final key = keyForSentence(sentenceEn);
    final current = takes[key];
    if (current != null && current.hasTake) {
      try {
        final file = File(current.path!);
        if (file.existsSync()) await file.delete();
      } catch (_) {}
    }
    takes[key] = ShadowingTake(
      sentenceKey: key,
      path: null,
      savedAt: null,
      attempts: current?.attempts ?? 0,
    );
    return _persist(takes);
  }
}
