import 'dart:io';
import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:crypto/crypto.dart';
import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';

import 'phrase_audio_assets.dart';

/// حزمة صوت جمل الأمثلة (869 جملة، ~4.7MB) كتتحمل مرة وحدة.
///
/// - كتتحقق من SHA-256 قبل ما تخدم أي ملف.
/// - كتتخزن فمساحة التطبيق، ومن بعد كتخدم بلا إنترنت.
/// - إلا فشل التحميل ما كيوقع والو: كل جملة كتستعمل محرك الهاتف (TTS) حتى
///   الفرصة الجاية، وكل تشغيل للتطبيق كيعاود المحاولة بهدوء.
class VoicePackService {
  VoicePackService._();

  /// رابط الحزمة (zip) وSHA-256 ديالها والحجم المتوقع.
  /// خاوي = ما كايناش حزمة منشورة، والخدمة ما كتدير والو.
  static const String packUrl = '';
  static const String packSha256 = '';
  static const int packBytes = 0;

  static const String _folder = 'voice_pack';
  static const String _marker = '.ready';

  static bool _running = false;

  static Future<Directory> _packDirectory() async {
    final base = await getApplicationSupportDirectory();
    final dir = Directory('${base.path}/$_folder');
    if (!await dir.exists()) {
      await dir.create(recursive: true);
    }
    return dir;
  }

  static bool get isConfigured => packUrl.isNotEmpty && packSha256.isNotEmpty;

  /// كتحمّل الحزمة إلا كانت ناقصة. كتتعيط منها فبداية التطبيق وما كتوقفش شي حاجة.
  static Future<void> ensureInstalled() async {
    if (!isConfigured || _running) return;
    _running = true;
    try {
      final dir = await _packDirectory();
      final marker = File('${dir.path}/$_marker');
      if (await marker.exists()) return;

      final bytes = await _download();
      if (bytes == null) return;
      if (sha256.convert(bytes).toString() != packSha256) {
        debugPrint('Voice pack checksum mismatch, keeping the device voice.');
        return;
      }

      final archive = ZipDecoder().decodeBytes(bytes);
      for (final entry in archive) {
        if (!entry.isFile) continue;
        final name = entry.name.split('/').last;
        if (!name.endsWith('.ogg')) continue;
        final file = File('${dir.path}/$name');
        await file.writeAsBytes(entry.content as List<int>, flush: true);
      }
      await marker.writeAsString('1', flush: true);
    } catch (e) {
      debugPrint('Voice pack download skipped: $e');
    } finally {
      _running = false;
    }
  }

  static Future<List<int>?> _download() async {
    final client = HttpClient()..connectionTimeout = const Duration(seconds: 20);
    try {
      final request = await client.getUrl(Uri.parse(packUrl));
      final response = await request.close();
      if (response.statusCode != 200) return null;
      final builder = BytesBuilder(copy: false);
      await for (final chunk in response) {
        builder.add(chunk);
      }
      return builder.takeBytes();
    } finally {
      client.close(force: true);
    }
  }

  /// كترجع مسار ملف الجملة إلا كانت الحزمة منزلة، وإلا null.
  static Future<String?> findPhrase(String text) async {
    if (!isConfigured || text.trim().isEmpty) return null;
    try {
      final dir = await _packDirectory();
      if (!await File('${dir.path}/$_marker').exists()) return null;
      final file = File('${dir.path}/${PhraseAudioAssets.keyFor(text)}.ogg');
      if (await file.exists()) return file.path;
    } catch (_) {}
    return null;
  }
}
