import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/services/speech_service.dart';
import '../../core/services/sync_service.dart';
import '../../core/theme/app_theme.dart';
import '../../data/repositories/remote_content_repository.dart';
import '../../data/repositories/user_session_repository.dart';
import '../../data/repositories/voice_tutor_repository.dart';
import '../../domain/models/voice_tutor_models.dart';
import '../providers/network_status_provider.dart';
import '../providers/onboarding_provider.dart';
import '../providers/session_provider.dart';
import '../widgets/connection_status_banner.dart';
import '../widgets/custom_modal_dialog.dart';
import '../widgets/custom_top_bar.dart';

/// شاشة الإعدادات والخصوصية وتخصيص الخطة (Settings & Privacy Screen)
/// تحفظ الخطة، مدة التعلم اليومي، الهواية، وتفضيلات الصوت وتتيح إعادة اختبار تحديد المستوى أو تسجيل الخروج أو حذف الحساب.
class SettingsPrivacyScreen extends ConsumerStatefulWidget {
  const SettingsPrivacyScreen({super.key});

  @override
  ConsumerState<SettingsPrivacyScreen> createState() =>
      _SettingsPrivacyScreenState();
}

class _SettingsPrivacyScreenState extends ConsumerState<SettingsPrivacyScreen> {
  final UserSessionRepository _sessionRepo = UserSessionRepository();
  final SyncService _syncService = SyncService();
  final RemoteContentRepository _remoteContentRepo = RemoteContentRepository();
  final VoiceTutorRepository _voiceRepo = VoiceTutorRepository();

  int _selectedDuration = 60;
  int _dailyMinutes = 15;
  String _selectedHobby = 'travel';
  bool _autoPlayAudio = true;
  double _speechRate = 1.0;
  bool _darkMode = true;
  MicrophoneSettings _micSettings = const MicrophoneSettings();
  Map<String, dynamic>? _retakeInfo;
  bool _isLoading = true;
  bool _isSyncingNow = false;
  int _pendingSyncCount = 0;
  DateTime? _lastSyncedAt;
  int _cachedRemoteCount = 0;

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    final settings = await _sessionRepo.getUserSettings();
    final retake = await _sessionRepo.checkRetakeEligibility();
    final pendingSync = await _syncService.getPendingRecords();
    final lastSynced = await _syncService.getLastSyncedAt();
    final remoteCached = await _remoteContentRepo.getCachedRemoteVocabulary();
    final userId = await _sessionRepo.getActiveUserId();
    final micSettings = await _voiceRepo.getMicrophoneSettings(userId);
    if (!mounted) return;
    setState(() {
      _selectedDuration = (settings['durationDays'] as int?) ?? 60;
      _dailyMinutes = (settings['dailyMinutes'] as int?) ?? 15;
      _selectedHobby = (settings['hobbyKey'] as String?) ?? 'travel';
      _autoPlayAudio = (settings['autoPlayAudio'] as bool?) ?? true;
      _speechRate = ((settings['speechRate'] as num?) ?? 1.0).toDouble();
      _darkMode = (settings['darkMode'] as bool?) ?? true;
      _micSettings = micSettings;
      _retakeInfo = retake;
      _pendingSyncCount = pendingSync.length;
      _lastSyncedAt = lastSynced;
      _cachedRemoteCount = remoteCached.length;
      _isLoading = false;
    });
  }

  Future<void> _saveMicSettings(MicrophoneSettings next) async {
    final userId = await _sessionRepo.getActiveUserId();
    await _voiceRepo.saveMicrophoneSettings(userId: userId, settings: next);
    if (!mounted) return;
    setState(() => _micSettings = next);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('تم حفظ تفضيلات الصوت والميكروفون'),
        backgroundColor: AppColors.surface,
        duration: Duration(milliseconds: 1100),
      ),
    );
  }

  Future<void> _handleManualSync() async {
    setState(() => _isSyncingNow = true);
    await ref.read(networkStatusProvider.notifier).checkConnectivity();
    final syncResult = await _syncService.syncNow();
    final fetchResult = await _remoteContentRepo.fetchAndCacheLessons();
    if (!mounted) return;
    setState(() {
      _isSyncingNow = false;
      _pendingSyncCount = syncResult.pendingCount;
      _lastSyncedAt = syncResult.lastSyncedAt ?? _lastSyncedAt;
      _cachedRemoteCount = fetchResult.totalCachedCount;
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('${syncResult.messageAr}\n${fetchResult.messageAr}'),
        backgroundColor: AppColors.surface,
        duration: const Duration(seconds: 3),
      ),
    );
  }

  Future<void> _persistSettings({
    int? durationDays,
    int? dailyMinutes,
    String? hobbyKey,
    bool? autoPlayAudio,
    double? speechRate,
    bool? darkMode,
  }) async {
    await _sessionRepo.saveUserSettings(
      durationDays: durationDays,
      dailyMinutes: dailyMinutes,
      hobbyKey: hobbyKey,
      autoPlayAudio: autoPlayAudio,
      speechRate: speechRate,
      darkMode: darkMode,
    );

    if (durationDays != null) {
      ref.read(onboardingProvider.notifier).setDays(durationDays);
    }
    if (dailyMinutes != null) {
      ref.read(onboardingProvider.notifier).setDailyMinutes(dailyMinutes);
    }
    if (speechRate != null) {
      final rateEnum = SpeechPlaybackRate.values.firstWhere(
        (r) => (r.rate - speechRate).abs() < 0.05,
        orElse: () => SpeechPlaybackRate.normal,
      );
      await SpeechService().setPlaybackRate(rateEnum);
    }

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('تم حفظ الإعدادات وتحديث خطتك بنجاح'),
        backgroundColor: AppColors.surface,
        duration: Duration(milliseconds: 1200),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final session = ref.watch(sessionProvider);
    final profile = session.profile;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: CustomTopBar(
        onMenuPressed: () {
          if (Navigator.of(context).canPop()) {
            Navigator.of(context).pop();
          } else {
            context.go('/home');
          }
        },
        onRefreshPressed: _loadSettings,
      ),
      body: SafeArea(
        child: _isLoading
            ? const Center(child: CircularProgressIndicator(color: AppColors.primary))
            : ListView(
                padding: const EdgeInsets.all(20.0),
                children: [
                  const Text(
                    'الإعدادات وتخصيص الخطة',
                    style: TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'إدارة الخطة التعليمية، تفضيلات النطق، وبياناتك المحلية',
                    style: TextStyle(color: AppColors.textSecondary, fontSize: 12),
                  ),
                  const SizedBox(height: 18),

                  // بطاقة الملف الشخصي
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 46,
                          height: 46,
                          decoration: BoxDecoration(
                            color: AppColors.primaryTurquoiseGlow,
                            shape: BoxShape.circle,
                            border: Border.all(color: AppColors.borderTurquoise),
                          ),
                          child: const Icon(Icons.person_outline_rounded, color: AppColors.primary, size: 24),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                profile?.displayName ?? 'المتعلم',
                                style: const TextStyle(
                                  color: AppColors.textPrimary,
                                  fontSize: 14,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                (profile?.email.isNotEmpty == true)
                                    ? profile!.email
                                    : (session.isGuest ? 'حساب ضيف محلي' : 'حساب محلي دون إنترنت'),
                                style: const TextStyle(color: AppColors.textSecondary, fontSize: 11),
                              ),
                            ],
                          ),
                        ),
                        OutlinedButton(
                          style: OutlinedButton.styleFrom(
                            foregroundColor: AppColors.primary,
                            side: const BorderSide(color: AppColors.borderTurquoise),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                            minimumSize: Size.zero,
                          ),
                          onPressed: () => context.push('/profile'),
                          child: const Text('الملف الشخصي', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold)),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),

                  // تخصيص الخطة التعليمية
                  Container(
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'تخصيص الخطة اليومية',
                          style: TextStyle(
                            color: AppColors.textPrimary,
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 14),
                        _buildDropdownRow<int>(
                          label: 'مدة الرحلة التعليمية',
                          value: _selectedDuration,
                          items: const [
                            DropdownMenuItem(value: 14, child: Text('14 يوماً (مكثف)')),
                            DropdownMenuItem(value: 30, child: Text('30 يوماً (شهر)')),
                            DropdownMenuItem(value: 60, child: Text('60 يوماً (متوازن)')),
                            DropdownMenuItem(value: 90, child: Text('90 يوماً (شامل)')),
                          ],
                          onChanged: (val) {
                            if (val != null) {
                              setState(() => _selectedDuration = val);
                              _persistSettings(durationDays: val);
                            }
                          },
                        ),
                        const Divider(color: AppColors.border, height: 24),
                        _buildDropdownRow<int>(
                          label: 'وقت الدراسة اليومي',
                          value: _dailyMinutes,
                          items: const [
                            DropdownMenuItem(value: 5, child: Text('5 دقائق')),
                            DropdownMenuItem(value: 10, child: Text('10 دقائق')),
                            DropdownMenuItem(value: 15, child: Text('15 دقيقة (موصى به)')),
                            DropdownMenuItem(value: 20, child: Text('20 دقيقة')),
                            DropdownMenuItem(value: 30, child: Text('30 دقيقة')),
                            DropdownMenuItem(value: 45, child: Text('45 دقيقة')),
                            DropdownMenuItem(value: 60, child: Text('60 دقيقة')),
                          ],
                          onChanged: (val) {
                            if (val != null) {
                              setState(() => _dailyMinutes = val);
                              _persistSettings(dailyMinutes: val);
                            }
                          },
                        ),
                        const Divider(color: AppColors.border, height: 24),
                        _buildDropdownRow<String>(
                          label: 'الهواية وسياق الدروس',
                          value: _selectedHobby,
                          items: const [
                            DropdownMenuItem(value: 'travel', child: Text('السفر والسياحة')),
                            DropdownMenuItem(value: 'football', child: Text('كرة القدم والرياضة')),
                            DropdownMenuItem(value: 'technology', child: Text('التقنية والبرمجة')),
                            DropdownMenuItem(value: 'cooking', child: Text('الطبخ والمطاعم')),
                            DropdownMenuItem(value: 'business', child: Text('العمل والأعمال')),
                            DropdownMenuItem(value: 'fitness', child: Text('اللياقة والصحة')),
                          ],
                          onChanged: (val) {
                            if (val != null) {
                              setState(() => _selectedHobby = val);
                              _persistSettings(hobbyKey: val);
                            }
                          },
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),

                  // تفضيلات الصوت والمظهر
                  Container(
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'تفضيلات الصوت والعرض',
                          style: TextStyle(
                            color: AppColors.textPrimary,
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 10),
                        SwitchListTile(
                          contentPadding: EdgeInsets.zero,
                          title: const Text(
                            'تشغيل النطق التلقائي في البطاقات',
                            style: TextStyle(color: AppColors.textPrimary, fontSize: 12),
                          ),
                          subtitle: const Text(
                            'يعتمد على محرك النطق المحلي في الجهاز',
                            style: TextStyle(color: AppColors.textSecondary, fontSize: 10),
                          ),
                          value: _autoPlayAudio,
                          activeColor: AppColors.primary,
                          onChanged: (val) {
                            setState(() => _autoPlayAudio = val);
                            _persistSettings(autoPlayAudio: val);
                          },
                        ),
                        const Divider(color: AppColors.border, height: 18),
                        _buildDropdownRow<double>(
                          label: 'سرعة النطق الافتراضية',
                          value: _speechRate,
                          items: const [
                            DropdownMenuItem(value: 0.75, child: Text('0.75x بطيء')),
                            DropdownMenuItem(value: 1.0, child: Text('1.0x طبيعي')),
                            DropdownMenuItem(value: 1.25, child: Text('1.25x سريع')),
                          ],
                          onChanged: (val) {
                            if (val != null) {
                              setState(() => _speechRate = val);
                              _persistSettings(speechRate: val);
                            }
                          },
                        ),
                        const Divider(color: AppColors.border, height: 18),
                        SwitchListTile(
                          contentPadding: EdgeInsets.zero,
                          title: const Text(
                            'المظهر الداكن المريح للعين',
                            style: TextStyle(color: AppColors.textPrimary, fontSize: 12),
                          ),
                          subtitle: const Text(
                            'ألوان داكنة موحدة لتركيز أفضل أثناء الدراسة',
                            style: TextStyle(color: AppColors.textSecondary, fontSize: 10),
                          ),
                          value: _darkMode,
                          activeColor: AppColors.primary,
                          onChanged: (val) {
                            setState(() => _darkMode = val);
                            _persistSettings(darkMode: val);
                          },
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),

                  // إعادة اختبار تحديد المستوى
                  Container(
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text(
                              'اختبار تحديد المستوى التكيفي',
                              style: TextStyle(
                                color: AppColors.textPrimary,
                                fontSize: 14,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                              decoration: BoxDecoration(
                                color: AppColors.primaryTurquoiseGlow,
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(color: AppColors.borderTurquoise),
                              ),
                              child: Text(
                                (_retakeInfo?['canRetake'] == true)
                                    ? 'متاح الآن'
                                    : 'متبقي ${_retakeInfo?['daysRemaining'] ?? 30} يوم',
                                style: const TextStyle(
                                  color: AppColors.primary,
                                  fontSize: 10,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        const Text(
                          'يُوصى بإعادة الاختبار كل 30 يوماً لقياس التقدم الفعلي وتحديث مسارك.',
                          style: TextStyle(color: AppColors.textSecondary, fontSize: 11, height: 1.4),
                        ),
                        const SizedBox(height: 12),
                        SizedBox(
                          width: double.infinity,
                          child: OutlinedButton.icon(
                            style: OutlinedButton.styleFrom(
                              foregroundColor: AppColors.primary,
                              side: const BorderSide(color: AppColors.borderTurquoise),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                              padding: const EdgeInsets.symmetric(vertical: 12),
                            ),
                            onPressed: () => _confirmRetakePlacement(context),
                            icon: const Icon(Icons.refresh_rounded, size: 18),
                            label: const Text(
                              'إعادة اختبار تحديد المستوى',
                              style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),

                  // الاتصال والمزامنة والذكاء الاصطناعي والخصوصية
                  Container(
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const Text(
                          'الذكاء الاصطناعي والمزامنة والخصوصية',
                          style: TextStyle(
                            color: AppColors.textPrimary,
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 10),
                        const ConnectionStatusBanner(),
                        const SizedBox(height: 8),
                        SwitchListTile(
                          contentPadding: EdgeInsets.zero,
                          title: const Text(
                            'تفعيل المساعد الذكي عند توفر الإنترنت',
                            style: TextStyle(
                                color: AppColors.textPrimary, fontSize: 12),
                          ),
                          subtitle: const Text(
                            'يتحوّل تلقائياً إلى المساعد المحلي Offline عند انقطاع الإنترنت أو تعذر الخدمة.',
                            style: TextStyle(
                                color: AppColors.textSecondary, fontSize: 10),
                          ),
                          value: ref.watch(networkStatusProvider).onlineAiOptIn,
                          activeColor: AppColors.primary,
                          onChanged: (val) => ref
                              .read(networkStatusProvider.notifier)
                              .setOnlineAiOptIn(val),
                        ),
                        const Divider(color: AppColors.border, height: 18),
                        Text(
                          _lastSyncedAt != null
                              ? 'آخر مزامنة: ${_lastSyncedAt!.toLocal().toString().substring(0, 16)} • سجلات قيد الانتظار: $_pendingSyncCount • كلمات إضافية مخزنة: $_cachedRemoteCount'
                              : 'سجلات محلية بانتظار المزامنة: $_pendingSyncCount • كلمات إضافية مخزنة: $_cachedRemoteCount',
                          style: const TextStyle(
                              color: AppColors.textSecondary, fontSize: 11),
                        ),
                        const SizedBox(height: 10),
                        ElevatedButton.icon(
                          onPressed: _isSyncingNow ? null : _handleManualSync,
                          icon: _isSyncingNow
                              ? const SizedBox(
                                  width: 16,
                                  height: 16,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: AppColors.background,
                                  ),
                                )
                              : const Icon(Icons.sync_rounded, size: 18),
                          label: Text(
                            _isSyncingNow
                                ? 'جاري المزامنة وتحديث المحتوى...'
                                : 'مزامنة الآن وتحديث المحتوى',
                            style: const TextStyle(
                                fontSize: 12, fontWeight: FontWeight.bold),
                          ),
                        ),
                        const SizedBox(height: 10),
                        const Text(
                          'ملاحظة الخصوصية: بياناتك التعليمية وكلمات المرور محفوظة محلياً على جهازك. لا يتم إرسال أي نص لخادم خارجي إلا عند تفعيل المساعد المتصل وإرسال رسالة يدوياً.',
                          style: TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: 10.5,
                            height: 1.45,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),

                  // إعدادات الصوت والميكروفون والخصوصية
                  Container(
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const Text(
                          'إعدادات الميكروفون وخصوصية الصوت',
                          style: TextStyle(
                            color: AppColors.textPrimary,
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 10),
                        _buildDropdownRow<String>(
                          label: 'لهجة النطق والاستماع',
                          value: _micSettings.localeId,
                          items: const [
                            DropdownMenuItem(value: 'en_US', child: Text('الأمريكية (en-US)')),
                            DropdownMenuItem(value: 'en_GB', child: Text('البريطانية (en-GB)')),
                          ],
                          onChanged: (val) {
                            if (val != null) {
                              _saveMicSettings(_micSettings.copyWith(localeId: val));
                            }
                          },
                        ),
                        const Divider(color: AppColors.border, height: 18),
                        SwitchListTile(
                          contentPadding: EdgeInsets.zero,
                          title: const Text(
                            'إرسال الكلام تلقائياً بعد التوقف',
                            style: TextStyle(color: AppColors.textPrimary, fontSize: 12),
                          ),
                          subtitle: const Text(
                            'أو إيقافه لمراجعة النص المكتشف قبل الإرسال',
                            style: TextStyle(color: AppColors.textSecondary, fontSize: 10),
                          ),
                          value: _micSettings.autoSendAfterSilence,
                          activeColor: AppColors.primary,
                          onChanged: (val) => _saveMicSettings(
                            _micSettings.copyWith(autoSendAfterSilence: val),
                          ),
                        ),
                        SwitchListTile(
                          contentPadding: EdgeInsets.zero,
                          title: const Text(
                            'نطق ردود المساعد الذكي تلقائياً',
                            style: TextStyle(color: AppColors.textPrimary, fontSize: 12),
                          ),
                          value: _micSettings.autoSpeakAiReplies,
                          activeColor: AppColors.primary,
                          onChanged: (val) => _saveMicSettings(
                            _micSettings.copyWith(autoSpeakAiReplies: val),
                          ),
                        ),
                        const SizedBox(height: 6),
                        const Text(
                          'سياسة الخصوصية الصوتية: لا يطلب التطبيق إذن الميكروفون إلا عند الضغط على «ابدأ التحدث»، ولا يخزّن ملفات صوتية دائمة. عند تفعيل المساعد الذكي Online يُرسل النص المحوّل فقط لخادم الوسيط الآمن دون أي مفتاح سري في التطبيق.',
                          style: TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: 10.5,
                            height: 1.45,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            Expanded(
                              child: OutlinedButton.icon(
                                onPressed: () async {
                                  final userId = await _sessionRepo.getActiveUserId();
                                  await _voiceRepo.deleteVoiceSessions(userId);
                                  if (!context.mounted) return;
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                      content: Text('تم حذف جميع جلسات المحادثة الصوتية'),
                                      backgroundColor: AppColors.surface,
                                    ),
                                  );
                                },
                                icon: const Icon(Icons.mic_off_rounded, size: 15, color: AppColors.accentAmber),
                                label: const Text(
                                  'حذف جلسات الصوت',
                                  style: TextStyle(fontSize: 11, color: AppColors.accentAmber),
                                ),
                                style: OutlinedButton.styleFrom(
                                  side: const BorderSide(color: AppColors.accentAmber),
                                  padding: const EdgeInsets.symmetric(vertical: 10),
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: OutlinedButton.icon(
                                onPressed: () async {
                                  final userId = await _sessionRepo.getActiveUserId();
                                  await _voiceRepo.deletePronunciationAttempts(userId);
                                  if (!context.mounted) return;
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                      content: Text('تم حذف سجل محاولات النطق'),
                                      backgroundColor: AppColors.surface,
                                    ),
                                  );
                                },
                                icon: const Icon(Icons.record_voice_over_rounded, size: 15, color: AppColors.accentAmber),
                                label: const Text(
                                  'حذف محاولات النطق',
                                  style: TextStyle(fontSize: 11, color: AppColors.accentAmber),
                                ),
                                style: OutlinedButton.styleFrom(
                                  side: const BorderSide(color: AppColors.accentAmber),
                                  padding: const EdgeInsets.symmetric(vertical: 10),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),

                  // معلومات التطبيق والحساب
                  Container(
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const Text(
                          'الحساب ومعلومات التطبيق',
                          style: TextStyle(
                            color: AppColors.textPrimary,
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 6),
                        const Text(
                          'mh1_learn • الإصدار 1.0.0 • يعمل بكامل وظائفه أوفلاين ويدعم المزامنة أونلاين',
                          style: TextStyle(color: AppColors.textSecondary, fontSize: 11),
                        ),
                        const SizedBox(height: 14),
                        OutlinedButton.icon(
                          style: OutlinedButton.styleFrom(
                            foregroundColor: AppColors.textPrimary,
                            side: const BorderSide(color: AppColors.border),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                            padding: const EdgeInsets.symmetric(vertical: 12),
                          ),
                          onPressed: () async {
                            await ref.read(sessionProvider.notifier).signOut();
                            if (context.mounted) {
                              context.go('/login');
                            }
                          },
                          icon: const Icon(Icons.logout_rounded, size: 18),
                          label: const Text(
                            'تسجيل الخروج',
                            style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                          ),
                        ),
                        const SizedBox(height: 10),
                        OutlinedButton.icon(
                          style: OutlinedButton.styleFrom(
                            foregroundColor: AppColors.error,
                            side: const BorderSide(color: AppColors.error),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                            padding: const EdgeInsets.symmetric(vertical: 12),
                          ),
                          onPressed: () => _confirmDataReset(context),
                          icon: const Icon(Icons.delete_outline_rounded, size: 18),
                          label: const Text(
                            'حذف جميع بياناتي',
                            style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
      ),
    );
  }

  Widget _buildDropdownRow<T>({
    required String label,
    required T value,
    required List<DropdownMenuItem<T>> items,
    required ValueChanged<T?> onChanged,
  }) {
    final hasMatch = items.any((item) => item.value == value);
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Text(label, style: const TextStyle(color: AppColors.textSecondary, fontSize: 12)),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10),
          decoration: BoxDecoration(
            color: AppColors.background,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: AppColors.border),
          ),
          child: DropdownButton<T>(
            value: hasMatch ? value : items.first.value,
            dropdownColor: AppColors.surface,
            underline: const SizedBox(),
            items: items,
            onChanged: onChanged,
            style: const TextStyle(
              color: AppColors.primary,
              fontFamily: AppTheme.fontFamilyAr,
              fontSize: 11,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ],
    );
  }

  void _confirmRetakePlacement(BuildContext context) {
    final canRetake = _retakeInfo?['canRetake'] == true;
    final daysRemaining = _retakeInfo?['daysRemaining'] ?? 30;

    showDialog(
      context: context,
      builder: (ctx) => CustomModalDialog(
        title: canRetake ? 'إعادة اختبار تحديد المستوى' : 'تأكيد إعادة التقييم',
        description: canRetake
            ? 'هل ترغب في بدء اختبار تحديد مستوى جديد؟ سيتم تحديث مستواك وحفظ النتيجة الجديدة.'
            : 'لم يمر 30 يوماً على اختبارك السابق (متبقي $daysRemaining يوماً). هل ترغب في إعادته الآن رغم ذلك؟',
        primaryButtonText: 'نعم، ابدأ الاختبار',
        secondaryButtonText: 'إلغاء',
        onPrimaryPressed: () async {
          Navigator.of(ctx).pop();
          await _sessionRepo.resetForRetake(bypassCooldown: true);
          if (mounted) {
            context.push('/placement-test?retake=true');
          }
        },
        onSecondaryPressed: () => Navigator.of(ctx).pop(),
      ),
    );
  }

  void _confirmDataReset(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => CustomModalDialog(
        title: 'حذف الحساب المحلي',
        description:
            'سيتم حذف بيانات التقدم والمحفوظات للحساب الحالي من هذا الجهاز ولا يمكن التراجع عن هذه الخطوة.',
        primaryButtonText: 'تأكيد الحذف',
        secondaryButtonText: 'إلغاء',
        primaryButtonColor: AppColors.error,
        onPrimaryPressed: () async {
          Navigator.of(ctx).pop();
          await ref.read(sessionProvider.notifier).deleteAccount();
          await _sessionRepo.clearAllUserData();
          if (mounted) {
            context.go('/welcome');
          }
        },
        onSecondaryPressed: () => Navigator.of(ctx).pop(),
      ),
    );
  }
}
