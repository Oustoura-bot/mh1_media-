import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/services/study_reminder_service.dart';
import '../../core/services/study_reminder_settings.dart';
import '../../core/services/study_time_history.dart';
import '../../core/theme/app_theme.dart';
import '../widgets/study_time_suggestion_card.dart';
import '../../data/providers/study_achievements_provider.dart';
import '../../data/repositories/user_session_repository.dart';

/// شاشة اختيار وقيتة الدراسة اليومية + تفعيل التذكير.
///
/// كتبان فالتسجيل (بعد ما يخلق المستخدم حسابو) وكتفتح من بعد من شاشة
/// الإنجازات، فالمستخدم كيبدل الوقيتة فأي وقت بلا ما يفقد تقدمه.
class StudyTimeScreen extends ConsumerStatefulWidget {
  const StudyTimeScreen({super.key, this.fromOnboarding = false});

  final bool fromOnboarding;

  @override
  ConsumerState<StudyTimeScreen> createState() => _StudyTimeScreenState();
}

class _StudyTimeScreenState extends ConsumerState<StudyTimeScreen> {
  StudyReminderSettings _settings = StudyReminderSettings.defaults;
  bool _loading = true;
  bool _saving = false;
  bool _permissionAllowed = true;

  /// الوقت المقترح من عادة المستخدم (آخر 14 يوم). null إلا ما كانش معطيات.
  StudyTimeSuggestion? _suggestion;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final service = ref.read(studyReminderServiceProvider);
    final settings = await service.loadSettings();
    final allowed = await service.notificationsAllowed();
    final suggestion = await StudyTimeHistory.suggestion();
    if (!mounted) return;
    setState(() {
      _settings = settings;
      _permissionAllowed = allowed;
      _suggestion = suggestion;
      _loading = false;
    });
  }

  Future<void> _askPermission() async {
    final service = ref.read(studyReminderServiceProvider);
    final granted = await service.requestPermission();
    if (!mounted) return;
    setState(() => _permissionAllowed = granted);
    if (!granted) {
      await _offerOpenSettings();
    }
  }

  Future<void> _offerOpenSettings() async {
    if (!mounted) return;
    final open = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.surfaceModal,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
        title: const Text('الإشعارات مازال مطفية', style: TextStyle(color: AppColors.textWhite, fontSize: 16, fontWeight: FontWeight.bold)),
        content: const Text(
          'إلا رفضت الإذن، ما تقدرش توصلك التذكيرات. تقدر تفعّلها من إعدادات الهاتف: BeFahm ثم الإشعارات.',
          style: TextStyle(color: AppColors.textMuted, fontSize: 13, height: 1.5),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('من بعد', style: TextStyle(color: AppColors.textMuted)),
          ),
          ElevatedButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('حل الإعدادات'),
          ),
        ],
      ),
    );
    if (open == true) {
      await ref.read(studyReminderServiceProvider).openNotificationSettings();
    }
  }

  Future<void> _pickCustomTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: _settings.hour, minute: _settings.minute),
      helpText: 'اختار وقيتة الدراسة',
      cancelText: 'إلغاء',
      confirmText: 'تأكيد',
    );
    if (picked == null || !mounted) return;
    setState(() {
      _settings = _settings.copyWith(
        hour: picked.hour,
        minute: picked.minute,
        presetKey: StudyReminderSettings.presetKeyFor(picked.hour, picked.minute),
      );
    });
  }

  /// كتطبق الوقت المقترح بضغطة وحدة وكتحفظ.
  Future<void> _applySuggestion(StudyTimeSuggestion suggestion) async {
    setState(() {
      _settings = _settings.copyWith(
        hour: suggestion.hour,
        minute: suggestion.minute,
        presetKey: StudyReminderSettings.presetKeyFor(
          suggestion.hour,
          suggestion.minute,
        ),
      );
    });
    await _save();
  }

  Future<void> _save() async {
    if (_saving) return;
    setState(() => _saving = true);
    final service = ref.read(studyReminderServiceProvider);
    final repo = ref.read(studyProgressRepositoryProvider);

    if (_settings.enabled && !_permissionAllowed) {
      final granted = await service.requestPermission();
      if (mounted) setState(() => _permissionAllowed = granted);
    }

    await service.saveSettings(_settings);

    try {
      final userId = await UserSessionRepository().getActiveUserId();
      final todayMinutes = await repo.minutesOnDay(userId, DateTime.now());
      final stats = await repo.loadStats(
        userId: userId,
        today: DateTime.now(),
        goalMinutes: _settings.goalMinutes,
      );
      await service.apply(
        settings: _settings,
        todayMinutes: todayMinutes,
        goalMinutes: _settings.goalMinutes,
        streakDays: stats.currentStreak,
      );
    } catch (_) {
      // الإعدادات كتتحفظ محلياً فكل الحالات؛ الإشعارات كتعاود تتبرمج عند فتح التطبيق.
    }

    if (!mounted) return;
    setState(() => _saving = false);

    if (widget.fromOnboarding) {
      context.go('/home');
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            _settings.enabled
                ? 'تسجل: تذكير كل نهار فـ${_settings.timeLabel}'
                : 'تسجل: التذكير مطفي',
          ),
        ),
      );
      if (context.canPop()) {
        context.pop();
      } else {
        context.go('/home');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: BeOutSubPageAppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_forward_ios_rounded, color: AppColors.textWhite, size: 20),
          onPressed: () {
            if (widget.fromOnboarding) {
              context.go('/home');
            } else if (context.canPop()) {
              context.pop();
            } else {
              context.go('/home');
            }
          },
        ),
        title: const Text('وقيتة الدراسة'),
      ),
      body: SafeArea(
        child: _loading
            ? const Center(child: CircularProgressIndicator(color: AppColors.primary))
            : ListView(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
                children: [
                  const Text('فأي وقيتة تحب تقرا فيها؟', style: AppTypography.title),
                  const SizedBox(height: 6),
                  const Text(
                    'كنصيفطو ليك تذكير كل نهار فديك الوقيتة بالضبط، وإلا ما دخلتيش كنشجعوك باش ما تفوتش نهار.',
                    style: AppTypography.caption,
                  ),
                  if (_suggestion != null) ...[
                    const SizedBox(height: 14),
                    StudyTimeSuggestionCard(
                      suggestion: _suggestion!,
                      alreadySelected: _settings.hour == _suggestion!.hour &&
                          _settings.minute == _suggestion!.minute,
                      busy: _saving,
                      onApply: () => _applySuggestion(_suggestion!),
                    ),
                  ],
                  const SizedBox(height: 18),
                  ...studyTimePresets.map(_buildPresetCard),
                  const SizedBox(height: 10),
                  _buildCustomTimeCard(),
                  const SizedBox(height: 18),
                  _buildNotificationCard(),
                  const SizedBox(height: 18),
                  _buildPreviewCard(),
                  const SizedBox(height: 22),
                  SizedBox(
                    height: 52,
                    child: ElevatedButton(
                      onPressed: _saving ? null : _save,
                      child: _saving
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.textWhite),
                            )
                          : Text(widget.fromOnboarding ? 'حفظ والبدء' : 'حفظ التغييرات'),
                    ),
                  ),
                  if (widget.fromOnboarding) ...[
                    const SizedBox(height: 8),
                    TextButton(
                      onPressed: () => context.go('/home'),
                      child: const Text('من بعد', style: TextStyle(color: AppColors.textMuted)),
                    ),
                  ],
                ],
              ),
      ),
    );
  }

  Widget _buildPresetCard(StudyTimePreset preset) {
    final isSelected = _settings.presetKey == preset.key;
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: InkWell(
        borderRadius: BorderRadius.circular(AppDimens.radiusCard),
        onTap: () => setState(() {
          _settings = _settings.copyWith(
            hour: preset.hour,
            minute: preset.minute,
            presetKey: preset.key,
          );
        }),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
          decoration: BoxDecoration(
            color: isSelected ? AppColors.surfaceLight : AppColors.surface,
            borderRadius: BorderRadius.circular(AppDimens.radiusCard),
            border: Border.all(
              color: isSelected ? AppColors.primary : AppColors.border,
              width: isSelected ? 1.6 : 1,
            ),
          ),
          child: Row(
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: isSelected ? AppColors.primary : AppColors.background,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(
                  _presetIcon(preset.iconKey),
                  size: 21,
                  color: isSelected ? AppColors.background : AppColors.textMuted,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${preset.labelAr} · ${preset.timeLabel}',
                      style: const TextStyle(color: AppColors.textWhite, fontSize: 14, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 2),
                    Text(preset.hintAr, style: const TextStyle(color: AppColors.textSubtle, fontSize: 11)),
                  ],
                ),
              ),
              if (isSelected)
                const Icon(Icons.check_circle_rounded, color: AppColors.primary, size: 21),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCustomTimeCard() {
    final isCustom = _settings.presetKey == 'custom';
    return InkWell(
      borderRadius: BorderRadius.circular(AppDimens.radiusCard),
      onTap: _pickCustomTime,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
        decoration: BoxDecoration(
          color: isCustom ? AppColors.surfaceLight : AppColors.surface,
          borderRadius: BorderRadius.circular(AppDimens.radiusCard),
          border: Border.all(
            color: isCustom ? AppColors.primary : AppColors.border,
            width: isCustom ? 1.6 : 1,
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: isCustom ? AppColors.primary : AppColors.background,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(
                Icons.access_time_rounded,
                size: 21,
                color: isCustom ? AppColors.background : AppColors.textMuted,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    isCustom ? 'وقت خاص · ${_settings.timeLabel}' : 'وقت خاص',
                    style: const TextStyle(color: AppColors.textWhite, fontSize: 14, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 2),
                  const Text(
                    'اختار الساعة اللي بغيتي بالضبط',
                    style: TextStyle(color: AppColors.textSubtle, fontSize: 11),
                  ),
                ],
              ),
            ),
            const Icon(Icons.chevron_left_rounded, color: AppColors.textMuted),
          ],
        ),
      ),
    );
  }

  Widget _buildNotificationCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppDimens.radiusCard),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.notifications_active_rounded, color: AppColors.primary, size: 20),
              const SizedBox(width: 8),
              const Expanded(
                child: Text(
                  'تذكير يومي',
                  style: TextStyle(color: AppColors.textWhite, fontSize: 14, fontWeight: FontWeight.bold),
                ),
              ),
              Switch(
                value: _settings.enabled,
                activeColor: AppColors.primary,
                onChanged: (value) async {
                  setState(() => _settings = _settings.copyWith(enabled: value));
                  if (value && !_permissionAllowed) {
                    await _askPermission();
                  }
                },
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            _settings.enabled
                ? 'غادي يوصلك إشعار كل نهار فـ${_settings.timeLabel}، وإلا ما كمّلتيش 15 دقيقة غادي يوصلك إشعار تشجيع من بعد ساعتين.'
                : 'التذكير مطفي. تقدر تفتحه فأي وقت من هنا.',
            style: const TextStyle(color: AppColors.textMuted, fontSize: 12, height: 1.5),
          ),
          if (!_permissionAllowed) ...[
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.accentAmber.withValues(alpha: 0.10),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AppColors.accentAmber.withValues(alpha: 0.35)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'خصنا إذن الإشعارات',
                    style: TextStyle(color: AppColors.accentAmber, fontSize: 13, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'أندرويد 13 وكثر كيطلب منك تسمح بالإشعارات. بلا هاد الإذن ما تقدرش توصلك التذكيرات.',
                    style: TextStyle(color: AppColors.textMuted, fontSize: 11.5, height: 1.5),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      ElevatedButton(
                        style: ElevatedButton.styleFrom(minimumSize: const Size(0, 38)),
                        onPressed: _askPermission,
                        child: const Text('سمح بالإشعارات', style: TextStyle(fontSize: 12)),
                      ),
                      const SizedBox(width: 8),
                      TextButton(
                        onPressed: _offerOpenSettings,
                        child: const Text('إعدادات الهاتف', style: TextStyle(color: AppColors.textMuted, fontSize: 12)),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildPreviewCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(AppDimens.radiusCard),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'شنو غادي يوصلك',
            style: TextStyle(color: AppColors.textSecondary, fontSize: 11.5, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 10),
          _previewRow('وقت الدرس ديالك ⏰', 'فـ${_settings.timeLabel} · كل نهار'),
          const SizedBox(height: 8),
          _previewRow('ما تستسلمش 💪', 'فـ${_encouragementPreviewTime()} · غير إلا ما كمّلتيش'),
        ],
      ),
    );
  }

  Widget _previewRow(String title, String subtitle) {
    return Row(
      children: [
        const Icon(Icons.smartphone_rounded, size: 16, color: AppColors.textMuted),
        const SizedBox(width: 8),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: const TextStyle(color: AppColors.textWhite, fontSize: 12.5, fontWeight: FontWeight.bold)),
              Text(subtitle, style: const TextStyle(color: AppColors.textSubtle, fontSize: 11)),
            ],
          ),
        ),
      ],
    );
  }

  String _encouragementPreviewTime() {
    final target = StudyReminderPlanner.nextEncouragementOccurrence(
      DateTime.now(),
      _settings.hour,
      _settings.minute,
    );
    if (target == null) return '—';
    return '${target.hour.toString().padLeft(2, '0')}:${target.minute.toString().padLeft(2, '0')}';
  }

  IconData _presetIcon(String key) {
    switch (key) {
      case 'sunrise':
        return Icons.wb_twilight_rounded;
      case 'sun':
        return Icons.wb_sunny_rounded;
      case 'sunset':
        return Icons.nights_stay_outlined;
      case 'moon':
        return Icons.bedtime_rounded;
      default:
        return Icons.access_time_rounded;
    }
  }
}
