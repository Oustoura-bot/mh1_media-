import 'package:flutter/foundation.dart';
import 'package:audioplayers/audioplayers.dart';

/// خدمة تشغيل الملفات الصوتية المحلية الاختيارية (AudioPlaybackService)
class AudioPlaybackService {
  /// كيتصنع غير ملي كنحتاجوه: هكا الاختبارات اللي ما كتشغلش صوت ما كتحتاجش
  /// حتى بلوغين الصوت (audioplayers) يكون مسجل.
  AudioPlayer? _playerInstance;
  AudioPlayer get _player => _playerInstance ??= AudioPlayer();
  bool _isPlaying = false;

  bool get isPlaying => _isPlaying;

  /// audioplayers كيزيد `assets/` بوحدو على مسار الأصل، إذن إلا جا المسار
  /// كامل (كيفما كيرجعو `PhraseAudioAssets` و`WordAudioAssets`) كنحيدو البادئة.
  static String normalizeAssetPath(String assetPath) {
    final trimmed = assetPath.trim();
    if (trimmed.startsWith('assets/')) {
      return trimmed.substring('assets/'.length);
    }
    return trimmed;
  }

  Future<bool> playAsset(String assetPath, {double playbackRate = 1.0}) async {
    if (assetPath.trim().isEmpty) return false;
    try {
      await _player.stop();
      await _player.setPlaybackRate(playbackRate);
      await _player.play(AssetSource(normalizeAssetPath(assetPath)));
      _isPlaying = true;
      return true;
    } catch (e) {
      _isPlaying = false;
      debugPrint('AudioPlaybackService error: $e');
      return false;
    }
  }

  /// كتشغل ملف من assets وكتسنى يسالي (باش ما يتلاقاوش جوج أصوات).
  Future<bool> playAssetAndWait(String assetPath,
      {double playbackRate = 1.0, Duration timeout = const Duration(seconds: 20)}) async {
    if (assetPath.trim().isEmpty) return false;
    try {
      await _player.stop();
      await _player.setPlaybackRate(playbackRate);
      final done = _player.onPlayerComplete.first;
      await _player.play(AssetSource(normalizeAssetPath(assetPath)));
      _isPlaying = true;
      await done.timeout(timeout, onTimeout: () {});
      _isPlaying = false;
      return true;
    } catch (e) {
      _isPlaying = false;
      debugPrint('AudioPlaybackService wait error: $e');
      return false;
    }
  }

  /// تشغيل ملف من مساحة التطبيق (حزمة الصوت المنزلة).
  Future<bool> playFile(String filePath, {double playbackRate = 1.0}) async {
    if (filePath.trim().isEmpty) return false;
    try {
      await _player.stop();
      await _player.setPlaybackRate(playbackRate);
      await _player.play(DeviceFileSource(filePath));
      _isPlaying = true;
      return true;
    } catch (e) {
      _isPlaying = false;
      debugPrint('AudioPlaybackService file error: $e');
      return false;
    }
  }

  Future<void> setPlaybackRate(double rate) async {
    try {
      await _player.setPlaybackRate(rate);
    } catch (_) {}
  }

  Future<void> stop() async {
    try {
      await _player.stop();
    } catch (_) {}
    _isPlaying = false;
  }
}
