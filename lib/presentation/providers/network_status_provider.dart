import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../core/config/app_config.dart';
import '../../core/services/connectivity_service.dart';

/// حالة خدمة الذكاء الاصطناعي السحابية مقارنة بالمساعد المحلي
enum AiServiceAvailability {
  readyOnline,
  cloudNotConfigured,
  unavailable,
  disabledByUser,
}

/// الحالة الشاملة للاتصال بالإنترنت وتوافر الميزات السحابية
class NetworkStatusState {
  final AppConnectionStatus connectionStatus;
  final AiServiceAvailability aiAvailability;
  final bool onlineAiOptIn;
  final bool isChecking;
  final bool hasCloudAiEndpoint;
  final DateTime? lastCheckedAt;
  final String statusMessageAr;

  const NetworkStatusState({
    required this.connectionStatus,
    required this.aiAvailability,
    this.onlineAiOptIn = false,
    this.isChecking = false,
    this.hasCloudAiEndpoint = false,
    this.lastCheckedAt,
    required this.statusMessageAr,
  });

  bool get isOnline => connectionStatus == AppConnectionStatus.online;
  bool get isOffline => connectionStatus == AppConnectionStatus.offline;
  bool get isConnecting => connectionStatus == AppConnectionStatus.connecting;

  bool get canUseOnlineAi =>
      isOnline &&
      onlineAiOptIn &&
      hasCloudAiEndpoint &&
      aiAvailability == AiServiceAvailability.readyOnline;

  NetworkStatusState copyWith({
    AppConnectionStatus? connectionStatus,
    AiServiceAvailability? aiAvailability,
    bool? onlineAiOptIn,
    bool? isChecking,
    bool? hasCloudAiEndpoint,
    DateTime? lastCheckedAt,
    String? statusMessageAr,
  }) {
    return NetworkStatusState(
      connectionStatus: connectionStatus ?? this.connectionStatus,
      aiAvailability: aiAvailability ?? this.aiAvailability,
      onlineAiOptIn: onlineAiOptIn ?? this.onlineAiOptIn,
      isChecking: isChecking ?? this.isChecking,
      hasCloudAiEndpoint: hasCloudAiEndpoint ?? this.hasCloudAiEndpoint,
      lastCheckedAt: lastCheckedAt ?? this.lastCheckedAt,
      statusMessageAr: statusMessageAr ?? this.statusMessageAr,
    );
  }
}

/// مزود إدارة حالة الاتصال والميزات الاختيارية عبر الإنترنت
class NetworkStatusNotifier extends StateNotifier<NetworkStatusState> {
  static const String _keyOnlineAiOptIn = 'ej60_online_ai_opt_in';
  final ConnectivityService _connectivityService;
  final bool _hasCloudEndpoint;

  NetworkStatusNotifier({
    ConnectivityService? connectivityService,
    bool? hasCloudEndpoint,
    bool autoCheck = true,
  })  : _connectivityService = connectivityService ?? ConnectivityService(),
        _hasCloudEndpoint = hasCloudEndpoint ?? AppConfig.isCloudAiConfigured,
        super(
          NetworkStatusState(
            connectionStatus: AppConnectionStatus.offline,
            aiAvailability: (hasCloudEndpoint ?? AppConfig.isCloudAiConfigured)
                ? AiServiceAvailability.unavailable
                : AiServiceAvailability.cloudNotConfigured,
            hasCloudAiEndpoint:
                hasCloudEndpoint ?? AppConfig.isCloudAiConfigured,
            statusMessageAr: 'تعمل دون إنترنت — المساعد المحلي متاح',
          ),
        ) {
    if (autoCheck) {
      _initAndCheck();
    }
  }

  Future<void> _initAndCheck() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      // افتراضياً مطفي: المستخدم هو اللي كيفعّلو من الإعدادات.
      final optIn = prefs.getBool(_keyOnlineAiOptIn) ?? false;
      state = state.copyWith(onlineAiOptIn: optIn);
    } catch (_) {}
    await checkConnectivity();
  }

  /// فحص الاتصال بالإنترنت وتحديث الحالة بشكل آمن دون تعطيل المستخدم
  Future<AppConnectionStatus> checkConnectivity() async {
    state = state.copyWith(
      connectionStatus: AppConnectionStatus.connecting,
      isChecking: true,
      statusMessageAr: 'جاري التحقق من الاتصال...',
    );

    final online = await _connectivityService.hasInternetConnection(
      timeout: AppConfig.connectivityCheckTimeout,
    );
    final now = DateTime.now();

    if (!online) {
      state = state.copyWith(
        connectionStatus: AppConnectionStatus.offline,
        aiAvailability: AiServiceAvailability.unavailable,
        isChecking: false,
        lastCheckedAt: now,
        statusMessageAr: 'تعمل دون إنترنت — المساعد المحلي متاح',
      );
      return AppConnectionStatus.offline;
    }

    if (!state.onlineAiOptIn) {
      state = state.copyWith(
        connectionStatus: AppConnectionStatus.online,
        aiAvailability: AiServiceAvailability.disabledByUser,
        isChecking: false,
        lastCheckedAt: now,
        statusMessageAr: 'متصل بالإنترنت — وضع التعلم المحلي نشط',
      );
      return AppConnectionStatus.online;
    }

    if (!_hasCloudEndpoint) {
      state = state.copyWith(
        connectionStatus: AppConnectionStatus.online,
        aiAvailability: AiServiceAvailability.cloudNotConfigured,
        isChecking: false,
        lastCheckedAt: now,
        statusMessageAr:
            'متصل بالإنترنت — المساعد المحلي متاح (الذكاء السحابي غير مفعّل)',
      );
      return AppConnectionStatus.online;
    }

    state = state.copyWith(
      connectionStatus: AppConnectionStatus.online,
      aiAvailability: AiServiceAvailability.readyOnline,
      isChecking: false,
      lastCheckedAt: now,
      statusMessageAr: 'متصل بالإنترنت — المساعد الذكي متاح',
    );
    return AppConnectionStatus.online;
  }

  /// تمييز خدمة الذكاء السحابي بأنها متعذرة مؤقتاً مع التبديل التلقائي للمساعد المحلي
  void markAiTemporarilyUnavailable([String? reasonAr]) {
    state = state.copyWith(
      aiAvailability: AiServiceAvailability.unavailable,
      statusMessageAr: reasonAr ??
          'تعذر الاتصال بخدمة الذكاء الاصطناعي، وسنستخدم المساعد المحلي الآن.',
    );
  }

  /// تفعيل أو إيقاف استخدام المساعد الذكي عبر الإنترنت من الإعدادات
  Future<void> setOnlineAiOptIn(bool enabled) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_keyOnlineAiOptIn, enabled);
    } catch (_) {}

    state = state.copyWith(onlineAiOptIn: enabled);
    await checkConnectivity();
  }
}

final connectivityServiceProvider = Provider<ConnectivityService>((ref) {
  return ConnectivityService();
});

final networkStatusProvider =
    StateNotifierProvider<NetworkStatusNotifier, NetworkStatusState>((ref) {
  return NetworkStatusNotifier(
    connectivityService: ref.watch(connectivityServiceProvider),
  );
});
