import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

import 'offline_tts_service.dart';

/// وضع الاستماع: كيقرا الحوار بصوت عالي جملة بجملة، وكيبقى خدام حتى ملي
/// تسد الشاشة، مع إشعار دائم فيه زر «وقف».
///
/// ملاحظة: الصوت كيجي من محرك النطق فالهاتف (offline). التحكم من شاشة القفل
/// (media buttons) كيحتاج audio_service، وهادشي مازال ما تزادش.
class ListeningModeService {
  ListeningModeService({
    OfflineTtsService? tts,
    FlutterLocalNotificationsPlugin? plugin,
  })  : _tts = tts ?? OfflineTtsService(),
        _plugin = plugin ?? FlutterLocalNotificationsPlugin();

  final OfflineTtsService _tts;
  final FlutterLocalNotificationsPlugin _plugin;

  static const int notificationId = 4210;
  static const String _channelId = 'befahm_listening';
  static const String _channelName = 'وضع الاستماع';
  static const String _channelDescription = 'إشعار دائم ملي كتسمع درس بلا شاشة';

  bool _initialized = false;
  bool _stopped = true;

  bool get isPlaying => !_stopped;

  Future<void> _ensureInitialized() async {
    if (_initialized) return;
    const android = AndroidInitializationSettings('@mipmap/ic_launcher');
    const ios = DarwinInitializationSettings();
    await _plugin.initialize(const InitializationSettings(android: android, iOS: ios));
    _initialized = true;
  }

  Future<void> _showNotification(String title) async {
    await _ensureInitialized();
    const details = NotificationDetails(
      android: AndroidNotificationDetails(
        _channelId,
        _channelName,
        channelDescription: _channelDescription,
        importance: Importance.low,
        priority: Priority.low,
        ongoing: true,
        autoCancel: false,
        onlyAlertOnce: true,
      ),
      iOS: DarwinNotificationDetails(),
    );
    await _plugin.show(notificationId, 'وضع الاستماع', title, details);
  }

  Future<void> _hideNotification() async {
    try {
      await _plugin.cancel(notificationId);
    } catch (error) {
      debugPrint('listening notification cancel failed: $error');
    }
  }

  /// كيبدا الاستماع على قائمة جمل. كيرجع ملي كيسالي ولا ملي كيتوقف.
  Future<void> play({
    required String title,
    required List<String> sentences,
    void Function(int index)? onSentence,
  }) async {
    if (sentences.isEmpty) return;
    _stopped = false;
    await _showNotification(title);
    for (var i = 0; i < sentences.length; i++) {
      if (_stopped) break;
      onSentence?.call(i);
      await _tts.speak(sentences[i]);
      // وقت تقريبي باش الجمل ما يتلاقاوش: كنستناو شحال من كلمة.
      final words = sentences[i].split(RegExp(r'\s+')).length;
      final waitMs = (900 + words * 380).clamp(1200, 9000);
      var waited = 0;
      while (waited < waitMs && !_stopped) {
        await Future<void>.delayed(const Duration(milliseconds: 200));
        waited += 200;
      }
    }
    _stopped = true;
    await _hideNotification();
  }

  Future<void> stop() async {
    _stopped = true;
    await _tts.stop();
    await _hideNotification();
  }
}
