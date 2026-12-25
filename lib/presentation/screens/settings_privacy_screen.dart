import 'package:flutter/material.dart';
import 'package:file_selector/file_selector.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:share_plus/share_plus.dart';
import '../../core/services/privacy_settings.dart';
import '../../core/services/coach_voice_service.dart';
import '../../core/services/sound_effects_service.dart';
import '../../core/services/speech_service.dart';
import '../../core/services/study_reminder_settings.dart';
import '../../core/services/sync_service.dart';
import '../../core/theme/app_theme.dart';
import '../../data/providers/database_provider.dart';
import '../../data/providers/study_achievements_provider.dart';
import '../../data/repositories/backup_service.dart';
import '../../data/repositories/remote_content_repository.dart';
import '../../data/repositories/user_session_repository.dart';
import '../../data/repositories/voice_tutor_repository.dart';
import '../../domain/models/session_models.dart';
import '../../domain/models/voice_tutor_models.dart';
import '../providers/network_status_provider.dart';
import '../providers/session_provider.dart';
import '../widgets/connection_status_banner.dart';
import '../widgets/custom_modal_dialog.dart';
import '../widgets/custom_top_bar.dart';
import 'local_coach_screen.dart';

/// شاشة الإعدادات والخصوصية وتخصيص الخطة (Settings & Privacy Screen)
/// الخطة ثابتة (60 يوماً، 15 دقيقة، هدف المحادثة). تحفظ تفضيلات الصوت وتتيح إعادة اختبار تحديد المستوى أو تسجيل الخروج أو حذف الحساب.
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

  bool _autoPlayAudio = true;

  /// المؤثرات الصوتية (صحيحة/غالطة/نهاية/ضغطة) — ON افتراضياً.
  bool _soundEffects = true;
  bool _coachVoice = true;
  double _speechRate = 1.0;
  bool _darkMode = true;
  bool _offlineOnly = false;
  MicrophoneSettings _micSettings = const MicrophoneSettings();
  Map<String, dynamic>? _retakeInfo;
  StudyReminderSettings? _reminder;
  bool _reminderNotificationsAllowed = true;
  bool _isLoading = true;

  /// واش حمّلنا الإعدادات مرة على الأقل؟ (باش ما نبدلوش الشاشة بسبينر كيخلي
  /// السكرول يطير للفوق كل مرة كيتضغط زر.)
  bool _loadedOnce = false;

  /// كنحافظو على موضع السكرول بين التحديثات.
  final ScrollController _scrollController = ScrollController();
  bool _isSyncingNow = false;
  DateTime? _lastSyncedAt;

  /// آخر نسخة احتياطية تصدرت من هاد الجهاز (ولا null إلا ما كانتش).
  DateTime? _lastBackupAt;

  /// واش آخر مزامنة نجحت؟ (لون السطر: أخضر ولا برتقالي)
  bool _lastSyncOk = true;

  static const String _lastBackupKey = 'ej60_last_backup_at';
  static const String _lastSyncOkKey = 'ej60_last_sync_ok';

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  /// كيرجع السكرول داخل الحد الأقصى من بعد ما يتبدل طول المحتوى.
  void _clampScroll() {
    if (!mounted || !_scrollController.hasClients) return;
    final position = _scrollController.position;
    if (position.pixels > position.maxScrollExtent) {
      _scrollController.jumpTo(position.maxScrollExtent);
    }
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _loadSettings() async {
    final settings = await _sessionRepo.getUserSettings();
    final retake = await _sessionRepo.checkRetakeEligibility();
    final lastSynced = await _syncService.getLastSyncedAt();
    final userId = await _sessionRepo.getActiveUserId();
    final micSettings = await _voiceRepo.getMicrophoneSettings(userId);
    final offlineOnly = await PrivacySettings.offlineOnly();
    final reminderService = ref.read(studyReminderServiceProvider);
    final reminder = await reminderService.loadSettings();
    final reminderAllowed = await reminderService.notificationsAllowed();
    final prefs = await SharedPreferences.getInstance();
    final lastBackupRaw = prefs.getString(_lastBackupKey);
    final lastSyncOk = prefs.getBool(_lastSyncOkKey) ?? true;
    final soundEffects = prefs.getBool(SoundEffectsService.prefsKey) ?? true;
    final coachVoice = prefs.getBool(CoachVoiceService.prefsKey) ?? true;
    if (!mounted) return;
    setState(() {
      _reminder = reminder;
      _reminderNotificationsAllowed = reminderAllowed;
      _autoPlayAudio = (settings['autoPlayAudio'] as bool?) ?? true;
      _offlineOnly = offlineOnly;
      _speechRate = ((settings['speechRate'] as num?) ?? 1.0).toDouble();
      _darkMode = (settings['darkMode'] as bool?) ?? true;
      _micSettings = micSettings;
      _retakeInfo = retake;
      _lastSyncedAt = lastSynced;
      _lastBackupAt = lastBackupRaw == null ? null : DateTime.tryParse(lastBackupRaw);
      _lastSyncOk = lastSyncOk;
      _soundEffects = soundEffects;
      _coachVoice = coachVoice;
      _isLoading = false;
      _loadedOnce = true;
    });
    // إلا قصّر المحتوى (سطر تفرغ، صف تحيد)، ما كنخليوش السكرول فوق الحد
    // الأقصى: هادشي هو اللي كان كيخلي فراغ خاوي فالأسفل.
    WidgetsBinding.instance.addPostFrameCallback((_) => _clampScroll());
  }

  /// نسخة احتياطية: كيتصدر التقدم كامل فملف JSON وكيتشارك (واتساب، تيليغرام،
  /// Google Drive...) باش يبقى عند المستخدم حتى إلا مسح التطبيق ولا بدّل التيليفون.
  Future<void> _exportBackup() async {
    final userId = await _sessionRepo.getActiveUserId();
    final db = ref.read(databaseProvider);
    BackupExportResult exported;
    try {
      exported = await BackupService(db).exportToFile(userId: userId);
    } catch (error) {
      await _showBackupMessage('تعذّر تصدير النسخة. عاود جرّب.', isError: true);
      return;
    }
    if (!mounted) return;
    final backupAt = DateTime.now();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_lastBackupKey, backupAt.toIso8601String());
    if (mounted) setState(() => _lastBackupAt = backupAt);
    await showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: AppColors.surface,
        title: const Text('نسخة احتياطية',
            style: TextStyle(color: AppColors.textPrimary, fontSize: 14)),
        content: Text(
          'تصدرت النسخة: ${exported.lessons} درس، ${exported.days} يوم، '
          '${exported.reviewCards} بطاقة مراجعة، ${exported.words} كلمة فالقاموس.\n\n'
          'شارك الملف باش تحفظو فـGoogle Drive ولا تصيفطو لراسك فواتساب ولا تيليغرام.',
          style: const TextStyle(
              color: AppColors.textSecondary, fontSize: 12, height: 1.6),
        ),
        actions: [
          TextButton(
            onPressed: () async {
              await Clipboard.setData(ClipboardData(text: exported.json));
              if (!dialogContext.mounted) return;
              Navigator.of(dialogContext).pop();
              await _showBackupMessage(
                  'تنسخ محتوى النسخة. لصقو فملف JSON إلا بغيت.');
            },
            child: const Text('انسخ الكود'),
          ),
          TextButton(
            onPressed: () async {
              Navigator.of(dialogContext).pop();
              await _shareBackupFile(exported.fileName);
            },
            child: const Text('شارك الملف'),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('سير'),
          ),
        ],
      ),
    );
  }

  Future<void> _shareBackupFile(String fileName) async {
    final dir = await getTemporaryDirectory();
    final path = p.join(dir.path, fileName);
    try {
      await Share.shareXFiles(
        [XFile(path, mimeType: 'application/json', name: fileName)],
        text: 'نسخة احتياطية ديال BeFahm',
      );
    } catch (error) {
      await _showBackupMessage(
        'تعذّر فتح المشاركة. جرّب «انسخ الكود» وحفظو فملف JSON.',
        isError: true,
      );
    }
  }

  /// استرجاع: كيختار المستخدم ملف النسخة، كيتحقق منو، ومن بعد كيترجع التقدم.
  Future<void> _importBackup() async {
    XFile? picked;
    try {
      picked = await openFile(
        acceptedTypeGroups: const [
          XTypeGroup(label: 'JSON', extensions: ['json', 'txt']),
        ],
      );
    } catch (error) {
      await _showBackupMessage(
        'تعذّر فتح ملفات التيليفون. جرّب ملف JSON آخر.',
        isError: true,
      );
      return;
    }
    if (picked == null) return;

    String raw;
    try {
      raw = await picked.readAsString();
    } catch (error) {
      await _showBackupMessage('تعذّر قراءة الملف. جرّب ملف آخر.', isError: true);
      return;
    }

    final validationError = BackupService.validate(raw);
    if (validationError != null) {
      await _showBackupMessage(validationError, isError: true);
      return;
    }

    final userId = await _sessionRepo.getActiveUserId();
    final db = ref.read(databaseProvider);
    if (!mounted) return;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: AppColors.surface,
        title: const Text('استرجاع نسخة احتياطية',
            style: TextStyle(color: AppColors.textPrimary, fontSize: 14)),
        content: const Text(
          'غادي يترجع التقدم من هاد الملف فوق التقدم اللي فالجهاز. '
          'ما كيتحيد حتى شي، غير كيتزاد وكيتصلح. نكمل؟',
          style: TextStyle(
              color: AppColors.textSecondary, fontSize: 12, height: 1.6),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('لا'),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('استرجع'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;

    final result =
        await BackupService(db).importFromJson(raw: raw, userId: userId);
    if (!mounted) return;
    await _showBackupMessage(result.messageAr, isError: !result.ok);
  }

  Future<void> _showBackupMessage(String text, {bool isError = false}) async {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(text),
        backgroundColor: isError ? const Color(0xFF5A1F1F) : AppColors.surface,
        duration: const Duration(seconds: 5),
      ),
    );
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
    final ok = syncResult.syncedToCloud || syncResult.pendingCount == 0;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_lastSyncOkKey, ok);
    if (!mounted) return;
    setState(() {
      _isSyncingNow = false;
      _lastSyncedAt = syncResult.lastSyncedAt ?? DateTime.now();
      _lastSyncOk = ok;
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
    bool? autoPlayAudio,
    double? speechRate,
    bool? darkMode,
  }) async {
    await _sessionRepo.saveUserSettings(
      autoPlayAudio: autoPlayAudio,
      speechRate: speechRate,
      darkMode: darkMode,
    );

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
  @override
  Widget build(BuildContext context) {
    // من بعد كل rebuild كنضمنو بلي السكرول مازال داخل الحد الأقصى.
    WidgetsBinding.instance.addPostFrameCallback((_) => _clampScroll());
    final session = ref.watch(sessionProvider);
    final profile = session.profile;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: CustomTopBar(
        // بلا لوغو BeFahm فالإعدادات (طلب المستخدم).
        showBrand: false,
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
        // السبينر غير فأول تحميل. من بعد، الشاشة كتبقى هي هي والسكرول
        // كيبقى فبلاصتو — قبل، كل تحديث كان كيرجع الصفحة للفوق.
        child: (_isLoading && !_loadedOnce)
            ? const Center(child: CircularProgressIndicator(color: AppColors.primary))
            : ListView(
                controller: _scrollController,
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
                children: [
                  const Text(
                    'الإعدادات وتخصيص الخطة',
                    style: TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 21,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'تفضيلات النطق والميكروفون وبياناتك المحلية',
                    style: TextStyle(color: AppColors.textSecondary, fontSize: 12),
                  ),
                  const SizedBox(height: 18),
                  _profileCard(profile, session),
                  const SizedBox(height: 14),
                  _planCard(context),
                  const SizedBox(height: 14),
                  _audioCard(),
                  const SizedBox(height: 14),
                  _levelTestCard(context),
                  const SizedBox(height: 14),
                  _syncCard(),
                  const SizedBox(height: 14),
                  _micCard(context),
                  const SizedBox(height: 14),
                  _accountCard(context),
                ],
              ),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // لغة تصميم موحدة: كارت واحد، ترويسة واحدة، صفوف بنفس المسافات
  // ---------------------------------------------------------------------------

  Widget _card({required Widget child, EdgeInsetsGeometry? padding}) {
    return Container(
      padding: padding ?? const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: AppColors.border),
      ),
      child: child,
    );
  }

  Widget _iconChip(IconData icon) {
    return Container(
      width: 30,
      height: 30,
      decoration: BoxDecoration(
        color: AppColors.primaryTurquoiseGlow,
        borderRadius: BorderRadius.circular(9),
        border: Border.all(color: AppColors.borderTurquoise),
      ),
      child: Icon(icon, color: AppColors.primary, size: 16),
    );
  }

  Widget _badge(String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
      decoration: BoxDecoration(
        color: AppColors.primaryTurquoiseGlow,
        borderRadius: BorderRadius.circular(9),
        border: Border.all(color: AppColors.borderTurquoise),
      ),
      child: Text(
        text,
        style: const TextStyle(
          color: AppColors.primary,
          fontSize: 10.5,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Widget _cardHeader(IconData icon, String title, {String? badge}) {
    return Row(
      children: [
        _iconChip(icon),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            title,
            style: const TextStyle(
              color: AppColors.textPrimary,
              fontSize: 13.5,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        if (badge != null) _badge(badge),
      ],
    );
  }

  /// صف إعداد: النص فالأول (يمين)، والـcontrol فآخر السطر.
  Widget _settingRow({
    required String title,
    String? subtitle,
    required Widget control,
    bool first = false,
  }) {
    return Container(
      padding: EdgeInsets.only(top: first ? 0 : 12, bottom: 12),
      decoration: first
          ? null
          : const BoxDecoration(
              border: Border(top: BorderSide(color: AppColors.surfaceLight)),
            ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(color: AppColors.textPrimary, fontSize: 12.5),
                ),
                if (subtitle != null) ...[
                  const SizedBox(height: 3),
                  Text(
                    subtitle,
                    style: const TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 10.5,
                      height: 1.5,
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(width: 12),
          control,
        ],
      ),
    );
  }

  Widget _switchControl({required bool value, required ValueChanged<bool> onChanged}) {
    return Switch(
      value: value,
      activeColor: AppColors.primary,
      activeTrackColor: AppColors.primaryTurquoiseGlow,
      inactiveThumbColor: const Color(0xFF7A8194),
      inactiveTrackColor: const Color(0xFF2E3342),
      onChanged: onChanged,
    );
  }

  Widget _dropdownPill<T>({
    required T value,
    required List<DropdownMenuItem<T>> items,
    required ValueChanged<T?> onChanged,
  }) {
    final hasMatch = items.any((item) => item.value == value);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10),
      decoration: BoxDecoration(
        color: const Color(0xFF1B1E2B),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.surfaceLight),
      ),
      child: DropdownButton<T>(
        value: hasMatch ? value : items.first.value,
        dropdownColor: AppColors.surface,
        underline: const SizedBox(),
        isDense: true,
        items: items,
        onChanged: onChanged,
        icon: const Icon(Icons.expand_more_rounded, color: AppColors.textSecondary, size: 16),
        style: const TextStyle(
          color: AppColors.textPrimary,
          fontFamily: AppTheme.fontFamilyAr,
          fontSize: 11.5,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Widget _outlineButton({
    required IconData icon,
    required String label,
    required VoidCallback? onPressed,
    Color? color,
    Color? labelColor,
  }) {
    final tint = color ?? AppColors.textPrimary;
    final textTint = labelColor ?? tint;
    return SizedBox(
      height: 46,
      child: OutlinedButton.icon(
        onPressed: onPressed == null
            ? null
            : () {
                // ضغطة زر خفيفة (كتحترم الصامت والـtoggle).
                SoundEffectsService.instance.tap();
                onPressed();
              },
        icon: Icon(icon, size: 17, color: tint),
        label: Text(
          label,
          style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: textTint),
        ),
        style: OutlinedButton.styleFrom(
          backgroundColor: const Color(0xFF1B1E2B),
          side: BorderSide(color: color == null ? AppColors.border : color.withValues(alpha: 0.55)),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        ),
      ),
    );
  }

  /// «اليوم 08:12» إلا كان نفس النهار، وإلا التاريخ مع الوقت.
  String _formatWhen(DateTime value) {
    final local = value.toLocal();
    final now = DateTime.now();
    final hm = '${local.hour.toString().padLeft(2, '0')}:${local.minute.toString().padLeft(2, '0')}';
    final sameDay = local.year == now.year && local.month == now.month && local.day == now.day;
    if (sameDay) return 'اليوم $hm';
    final ymd =
        '${local.year}-${local.month.toString().padLeft(2, '0')}-${local.day.toString().padLeft(2, '0')}';
    return '$ymd $hm';
  }

  /// سطر رابط داخل الكارت: نفس هندسة السطور، بلا زخرفة.
  Widget _linkRow(String label, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 9),
        child: Row(
          children: [
            Expanded(
              child: Text(
                label,
                style: const TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 12.5,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            const Icon(Icons.chevron_left_rounded, size: 18, color: AppColors.textSecondary),
          ],
        ),
      ),
    );
  }

  Widget _statBox(String label, String value) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 11, horizontal: 6),
        decoration: BoxDecoration(
          color: const Color(0xFF1B1E2B),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.surfaceLight),
        ),
        child: Column(
          children: [
            Text(label, style: const TextStyle(color: AppColors.textSecondary, fontSize: 10)),
            const SizedBox(height: 5),
            Text(
              value,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: AppColors.textPrimary,
                fontSize: 13.5,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _noteBox(String text) {
    return Container(
      margin: const EdgeInsets.only(top: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFF1B1E2B),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.surfaceLight),
      ),
      child: Text(
        text,
        style: const TextStyle(color: AppColors.textSecondary, fontSize: 10.5, height: 1.55),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // الأقسام
  // ---------------------------------------------------------------------------

  Widget _profileCard(LocalUserProfile? profile, ActiveUserSession session) {
    final name = profile?.displayName ?? 'المتعلم';
    final email = (profile?.email.isNotEmpty == true)
        ? profile!.email
        : (session.isGuest ? 'حساب ضيف محلي' : 'حساب محلي دون إنترنت');

    return InkWell(
      borderRadius: BorderRadius.circular(22),
      onTap: () => context.push('/profile'),
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            begin: Alignment.topRight,
            end: Alignment.bottomLeft,
            colors: [Color(0xFF2A2E3D), Color(0xFF1F2230)],
          ),
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: AppColors.borderTurquoise),
        ),
        child: Column(
          children: [
            Row(
              children: [
                Container(
                  width: 58,
                  height: 58,
                  decoration: BoxDecoration(
                    color: AppColors.primaryTurquoiseGlow,
                    shape: BoxShape.circle,
                    border: Border.all(color: AppColors.borderTurquoise),
                  ),
                  child: const Icon(Icons.person_outline_rounded, color: AppColors.primary, size: 28),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: AppColors.textPrimary,
                          fontSize: 16.5,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        email,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        textDirection: TextDirection.ltr,
                        textAlign: TextAlign.right,
                        style: const TextStyle(color: AppColors.textSecondary, fontSize: 11.5),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                // chevron وحدو: الكارت كامل كيتفتح، والإيميل كياخد بلاصة كافية.
                const Icon(Icons.chevron_left_rounded, color: AppColors.primary, size: 22),
              ],
            ),
            const SizedBox(height: 14),
            Container(height: 1, color: AppColors.border),
            const SizedBox(height: 12),
            Row(
              children: const [
                Icon(Icons.verified_rounded, color: AppColors.primary, size: 14),
                SizedBox(width: 6),
                Expanded(
                  child: Text(
                    'حساب مرتبط ومزامن — التقدم محفوظ فالسحابة',
                    style: TextStyle(color: AppColors.textSecondary, fontSize: 11),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _planCard(BuildContext context) {
    return _card(
      child: Column(
        children: [
          _cardHeader(Icons.schedule_rounded, 'خطتك', badge: 'ثابتة'),
          const SizedBox(height: 12),
          Row(
            children: [
              _statBox('المدة', '60 يوماً'),
              const SizedBox(width: 10),
              _statBox('يومياً', '15 دقيقة'),
              const SizedBox(width: 10),
              _statBox('الهدف', 'المحادثة'),
            ],
          ),
          _reminderRow(context),
        ],
      ),
    );
  }

  /// التذكير اليومي: مدخل مباشر لشاشة اختيار الوقيتة.
  /// قبل هاد الصف كان الوحيد هو شاشة الإنجازات، فالمستخدم ما كانش
  /// كيلقى فين يبدل وقت التذكير.
  Widget _reminderRow(BuildContext context) {
    final reminder = _reminder;
    final blocked = reminderBlockedBySystem(
      settings: reminder,
      notificationsAllowed: _reminderNotificationsAllowed,
    );
    final status = reminderStatusLabel(
      settings: reminder,
      notificationsAllowed: _reminderNotificationsAllowed,
    );

    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: () async {
        await context.push('/study-time');
        await _loadSettings();
      },
      child: _settingRow(
        title: 'التذكير اليومي بالدرس',
        subtitle: blocked
            ? 'الإشعارات مطفية فالهاتف، فالتذكير ما غاديش يوصل. دخل وسمح بها.'
            : 'إشعار محلي فالهاتف، بلا إنترنت وبلا حساب. كتختار الوقيتة بنفسك.',
        control: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              status,
              style: TextStyle(
                color: blocked ? AppColors.accentAmber : AppColors.primary,
                fontSize: 11.5,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(width: 4),
            const Icon(Icons.chevron_left_rounded, color: AppColors.primary, size: 18),
          ],
        ),
      ),
    );
  }

  Widget _audioCard() {
    return _card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _cardHeader(Icons.volume_up_rounded, 'الصوت والعرض'),
          const SizedBox(height: 12),
          _settingRow(
            first: true,
            title: 'تشغيل النطق التلقائي في البطاقات',
            subtitle: 'يعتمد على محرك النطق المحلي في الجهاز',
            control: _switchControl(
              value: _autoPlayAudio,
              onChanged: (val) {
                setState(() => _autoPlayAudio = val);
                _persistSettings(autoPlayAudio: val);
              },
            ),
          ),
          _settingRow(
            title: 'المدرب المحلي (تجريبي)',
            subtitle: 'موديل صغير مدمج كيخدم بلا إنترنت — إلا فشل كيرجع للمدرب العادي',
            control: TextButton(
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (context) => const LocalCoachScreen(),
                ),
              ),
              child: const Text('فتح'),
            ),
          ),
          _settingRow(
            title: 'صوت المدرب فـ«قولها بالإنجليزية»',
            subtitle: 'كيهدر بالعربية، وإلا بالإنجليزية إلا ما كانش صوت عربي منصّب فالهاتف',
            control: _switchControl(
              value: _coachVoice,
              onChanged: (val) async {
                setState(() => _coachVoice = val);
                final prefs = await SharedPreferences.getInstance();
                await prefs.setBool(CoachVoiceService.prefsKey, val);
              },
            ),
          ),
          _settingRow(
            title: 'المؤثرات الصوتية',
            subtitle: 'أصوات قصيرة للجواب الصحيح والغلط ونهاية الدرس — كتحترم الصامت',
            control: _switchControl(
              value: _soundEffects,
              onChanged: (val) async {
                setState(() => _soundEffects = val);
                await SoundEffectsService.instance.setEnabled(val);
                if (val) {
                  await SoundEffectsService.instance.tap();
                }
              },
            ),
          ),
          _settingRow(
            title: 'سرعة النطق الافتراضية',
            subtitle: 'كتطبق على البطاقات والحوارات',
            control: _dropdownPill<double>(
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
          ),
          _settingRow(
            title: 'المظهر الداكن المريح للعين',
            subtitle: 'ألوان داكنة موحدة لتركيز أفضل أثناء الدراسة',
            control: _switchControl(
              value: _darkMode,
              onChanged: (val) {
                setState(() => _darkMode = val);
                _persistSettings(darkMode: val);
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _levelTestCard(BuildContext context) {
    final canRetake = _retakeInfo?['canRetake'] == true;
    return _card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _cardHeader(
            Icons.quiz_rounded,
            'اختبار تحديد المستوى',
            badge: canRetake ? 'متاح الآن' : 'متبقي ${_retakeInfo?['daysRemaining'] ?? 30} يوم',
          ),
          const SizedBox(height: 10),
          const Text(
            'يُوصى بإعادة الاختبار كل 30 يوماً لقياس التقدم الفعلي وتحديث مسارك.',
            style: TextStyle(color: AppColors.textSecondary, fontSize: 11, height: 1.5),
          ),
          const SizedBox(height: 12),
          _outlineButton(
            icon: Icons.refresh_rounded,
            label: 'إعادة اختبار تحديد المستوى',
            onPressed: () => _confirmRetakePlacement(context),
          ),
        ],
      ),
    );
  }

  Widget _syncCard() {
    return _card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _cardHeader(Icons.sync_rounded, 'المزامنة والخصوصية'),
          const SizedBox(height: 12),
          // ارتفاع ثابت: نص الحالة كيتبدل (سطر ولا جوج) وما خاصوش يبدل طول الصفحة.
          const SizedBox(height: 44, child: ConnectionStatusBanner()),
          const SizedBox(height: 8),
          _settingRow(
            title: 'تفعيل المساعد الذكي عند توفر الإنترنت',
            subtitle: 'يتحوّل تلقائياً إلى المساعد المحلي Offline عند انقطاع الإنترنت أو تعذر الخدمة.',
            control: _switchControl(
              value: ref.watch(networkStatusProvider).onlineAiOptIn,
              onChanged: (val) =>
                  ref.read(networkStatusProvider.notifier).setOnlineAiOptIn(val),
            ),
          ),
          _settingRow(
            title: 'وضع بلا اتصالات خارجية',
            subtitle: 'يمنع المساعد السحابي والمحتوى السحابي والمزامنة. كل شي كيبقى محلي فالجهاز.',
            control: _switchControl(
              value: _offlineOnly,
              onChanged: (val) async {
                await PrivacySettings.setOfflineOnly(val);
                if (!mounted) return;
                setState(() => _offlineOnly = val);
              },
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _outlineButton(
                  icon: Icons.download_rounded,
                  label: 'نسخة احتياطية',
                  onPressed: _exportBackup,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _outlineButton(
                  icon: Icons.restore_rounded,
                  label: 'استرجاع',
                  onPressed: _importBackup,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          // سطر حالة النسخة الاحتياطية: ارتفاع ثابت باش الصفحة ما تبدلش طولها.
          SizedBox(
            height: 16,
            child: Center(
              child: Text(
                _lastBackupAt == null
                    ? 'ما كاين حتى نسخة احتياطية'
                    : 'آخر نسخة: ${_formatWhen(_lastBackupAt!)}',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(color: AppColors.textSecondary, fontSize: 10.5),
              ),
            ),
          ),
          const SizedBox(height: 10),
          SizedBox(
            height: 46,
            child: ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: AppColors.background,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
              ),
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
                _isSyncingNow ? 'جاري المزامنة وتحديث المحتوى...' : 'مزامنة الآن وتحديث المحتوى',
                style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
              ),
            ),
          ),
          const SizedBox(height: 10),
          // الارتفاع محجوز: القيم كتوصل من بعد التحميل، وبلا هادشي السطر
          // كيظهر متأخر وكيدفع اللي تحتو (كيحس المستخدم بالشاشة كتقلب).
          SizedBox(
            height: 18,
            child: Center(
              child: Text(
                _lastSyncedAt != null
                    ? 'آخر مزامنة: ${_formatWhen(_lastSyncedAt!)}'
                    : 'ما كاين حتى مزامنة دابا',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: _lastSyncedAt == null
                      ? AppColors.textSecondary
                      : (_lastSyncOk ? AppColors.primary : AppColors.accentAmber),
                  fontSize: 10.5,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
          _noteBox(
            'ملاحظة الخصوصية: بياناتك التعليمية وكلمات المرور محفوظة محلياً على جهازك. لا يتم إرسال أي نص لخادم خارجي إلا عند تفعيل المساعد المتصل وإرسال رسالة يدوياً.',
          ),
        ],
      ),
    );
  }

  Widget _micCard(BuildContext context) {
    return _card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _cardHeader(Icons.mic_rounded, 'الميكروفون وخصوصية الصوت'),
          const SizedBox(height: 12),
          _settingRow(
            first: true,
            title: 'لهجة النطق والاستماع',
            control: _dropdownPill<String>(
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
          ),
          _settingRow(
            title: 'إرسال الكلام تلقائياً بعد التوقف',
            subtitle: 'أو إيقافه لمراجعة النص المكتشف قبل الإرسال',
            control: _switchControl(
              value: _micSettings.autoSendAfterSilence,
              onChanged: (val) => _saveMicSettings(
                _micSettings.copyWith(autoSendAfterSilence: val),
              ),
            ),
          ),
          _settingRow(
            title: 'نطق ردود المساعد الذكي تلقائياً',
            control: _switchControl(
              value: _micSettings.autoSpeakAiReplies,
              onChanged: (val) => _saveMicSettings(
                _micSettings.copyWith(autoSpeakAiReplies: val),
              ),
            ),
          ),
          _noteBox(
            'النص الكامل لسياسة الخصوصية تحط فشاشة «سياسة الخصوصية» (الحساب والتطبيق ← سياسة الخصوصية).',
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _outlineButton(
                  icon: Icons.mic_off_rounded,
                  label: 'حذف جلسات الصوت',
                  color: AppColors.accentAmber,
                  onPressed: () => _confirmVoiceSessionsDelete(context),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _outlineButton(
                  icon: Icons.record_voice_over_rounded,
                  label: 'حذف محاولات النطق',
                  color: AppColors.accentAmber,
                  onPressed: () => _confirmPronunciationDelete(context),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  /// تأكيد قبل الخروج: بلا ما نمسحو داتا، ولكن خاص المستخدم يعرف بلي غادي
  /// يحتاج يعاود يدخل بالإيميل وكلمة السر.
  void _confirmLogout(BuildContext context) {
    showDialog<void>(
      context: context,
      builder: (ctx) => CustomModalDialog(
        title: 'تسجيل الخروج؟',
        description: 'غادي تحتاج تعاود تدخل بالإيميل وكلمة السر.',
        primaryButtonText: 'خروج',
        primaryButtonColor: AppColors.error,
        onPrimaryPressed: () async {
          Navigator.of(ctx).pop();
          await ref.read(sessionProvider.notifier).signOut();
          if (context.mounted) context.go('/login');
        },
        secondaryButtonText: 'إلغاء',
        onSecondaryPressed: () => Navigator.of(ctx).pop(),
      ),
    );
  }

  Widget _accountCard(BuildContext context) {
    return _card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _cardHeader(Icons.person_outline_rounded, 'الحساب والتطبيق'),
          const SizedBox(height: 10),
          const Text(
            'BeFahm • الإصدار 1.0.0 • يعمل بكامل وظائفه أوفلاين ويدعم المزامنة أونلاين',
            style: TextStyle(color: AppColors.textSecondary, fontSize: 11, height: 1.5),
          ),
          const SizedBox(height: 6),
          _linkRow('المطورون', () => context.push('/about')),
          _linkRow('سياسة الخصوصية', () => context.push('/privacy')),
          _linkRow('شروط الاستخدام', () => context.push('/terms')),
          const SizedBox(height: 12),
          _outlineButton(
            icon: Icons.logout_rounded,
            label: 'تسجيل الخروج',
            // خطر، ولكن أخف من «حذف جميع بياناتي»: نص أحمر وإطار رمادي.
            color: AppColors.border,
            labelColor: AppColors.error,
            onPressed: () => _confirmLogout(context),
          ),
          const SizedBox(height: 10),
          _outlineButton(
            icon: Icons.delete_outline_rounded,
            label: 'حذف جميع بياناتي',
            color: AppColors.error,
            onPressed: () => _confirmDataReset(context),
          ),
        ],
      ),
    );
  }


  /// حذف جلسات الصوت: تأكيد واضح، من بعد نتيجة واضحة (شحال تحيد / ما كان والو).
  void _confirmVoiceSessionsDelete(BuildContext context) {
    showDialog<void>(
      context: context,
      builder: (ctx) => CustomModalDialog(
        title: 'حذف جلسات الصوت',
        description:
            'غادي نحيّدو من هاد الجهاز جميع جلسات المحادثة الصوتية المحفوظة. التقدم والبطاقات وما كاين شي حاجة أخرى ما كاتتحيدش. هاد الخطوة ما يمكنش نرجعوها.',
        primaryButtonText: 'حذف الجلسات',
        secondaryButtonText: 'إلغاء',
        primaryButtonColor: AppColors.accentAmber,
        onPrimaryPressed: () async {
          Navigator.of(ctx).pop();
          final userId = await _sessionRepo.getActiveUserId();
          final removed = await _voiceRepo.deleteVoiceSessions(userId);
          if (!context.mounted) return;
          _showDeleteResult(context, removed, 'جلسة صوتية');
        },
        onSecondaryPressed: () => Navigator.of(ctx).pop(),
      ),
    );
  }

  /// حذف محاولات النطق: تأكيد واضح، من بعد نتيجة واضحة.
  void _confirmPronunciationDelete(BuildContext context) {
    showDialog<void>(
      context: context,
      builder: (ctx) => CustomModalDialog(
        title: 'حذف محاولات النطق',
        description:
            'غادي نحيّدو من هاد الجهاز سجل محاولات النطق والتقييمات المحفوظة. التقدم والبطاقات وما كاين شي حاجة أخرى ما كاتتحيدش. هاد الخطوة ما يمكنش نرجعوها.',
        primaryButtonText: 'حذف المحاولات',
        secondaryButtonText: 'إلغاء',
        primaryButtonColor: AppColors.accentAmber,
        onPrimaryPressed: () async {
          Navigator.of(ctx).pop();
          final userId = await _sessionRepo.getActiveUserId();
          final removed = await _voiceRepo.deletePronunciationAttempts(userId);
          if (!context.mounted) return;
          _showDeleteResult(context, removed, 'محاولة نطق');
        },
        onSecondaryPressed: () => Navigator.of(ctx).pop(),
      ),
    );
  }

  void _showDeleteResult(BuildContext context, int removed, String unit) {
    final message = removed < 0
        ? 'ما قدرناش نحيدو $unit. عاود جرّب.'
        : removed == 0
            ? 'ما كان حتى شي حاجة محفوظة، ما تحيد حتى شي حاجة.'
            : 'تحيدو $removed $unit من هاد الجهاز.';
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: AppColors.surface,
      ),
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
