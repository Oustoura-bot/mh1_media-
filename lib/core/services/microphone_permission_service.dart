import 'package:permission_handler/permission_handler.dart';

/// حالة صلاحية الميكروفون في وقت التشغيل
enum MicPermissionState {
  granted,
  denied,
  permanentlyDenied,
  restricted,
  unavailable,
}

/// واجهة قابلة للحقن والاختبار لإدارة صلاحيات النظام
abstract class MicPermissionAdapter {
  Future<MicPermissionState> checkStatus();
  Future<MicPermissionState> requestPermission();
  Future<bool> openSettings();
}

/// التنفيذ الفعلي عبر permission_handler
class PermissionHandlerAdapter implements MicPermissionAdapter {
  @override
  Future<MicPermissionState> checkStatus() async {
    try {
      final status = await Permission.microphone.status;
      return _mapStatus(status);
    } catch (_) {
      return MicPermissionState.unavailable;
    }
  }

  @override
  Future<MicPermissionState> requestPermission() async {
    try {
      final status = await Permission.microphone.request();
      return _mapStatus(status);
    } catch (_) {
      return MicPermissionState.unavailable;
    }
  }

  @override
  Future<bool> openSettings() async {
    try {
      return await openAppSettings();
    } catch (_) {
      return false;
    }
  }

  MicPermissionState _mapStatus(PermissionStatus status) {
    if (status.isGranted || status.isLimited) {
      return MicPermissionState.granted;
    }
    if (status.isPermanentlyDenied) {
      return MicPermissionState.permanentlyDenied;
    }
    if (status.isRestricted) {
      return MicPermissionState.restricted;
    }
    return MicPermissionState.denied;
  }
}

/// خدمة طلب صلاحية الميكروفون عند الحاجة فقط مع رسائل عربية واضحة
class MicrophonePermissionService {
  static const String permissionRationaleAr =
      'نحتاج إلى استخدام الميكروفون لتحويل كلامك إلى نص وتقييم نطقك أثناء تمارين الإنجليزية.\n\n'
      'لن يتم تسجيل صوتك بشكل دائم، ولن يتم إرساله إلى الإنترنت إلا عند موافقتك واستخدام المساعد السحابي.';

  static const String deniedNoticeAr =
      'لم يتم السماح بالميكروفون. يمكنك تفعيل الصلاحية من إعدادات الهاتف أو استخدام الكتابة بدلًا من التحدث.';

  final MicPermissionAdapter _adapter;

  static final MicrophonePermissionService _instance =
      MicrophonePermissionService._internal(PermissionHandlerAdapter());

  factory MicrophonePermissionService() => _instance;

  MicrophonePermissionService.withAdapter(MicPermissionAdapter adapter)
      : _adapter = adapter;

  MicrophonePermissionService._internal(this._adapter);

  Future<MicPermissionState> checkMicrophoneStatus() {
    return _adapter.checkStatus();
  }

  /// يطلب صلاحية الميكروفون فقط عند بدء التحدث أو تدريب النطق
  Future<MicPermissionState> requestMicrophonePermission() {
    return _adapter.requestPermission();
  }

  Future<bool> openSystemSettings() {
    return _adapter.openSettings();
  }
}
