import 'dart:async';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/services/before_after_service.dart';
import '../../core/services/microphone_permission_service.dart';
import '../../core/services/native_recorder_service.dart';
import '../../core/services/study_reminder_service.dart';
import '../../core/theme/app_theme.dart';
import '../widgets/custom_top_bar.dart';

/// «قبل/بعد»: كتسجل جملة مرجعية اليوم، ومن بعد 30 يوم و60 يوم التطبيق
/// كيذكرك باش تعاودها وتسمع الفرق.
///
/// كلشي محلي: التسجيلات فالهاتف، والتذكيرات إشعارات محلية.
class BeforeAfterScreen extends StatefulWidget {
  const BeforeAfterScreen({super.key});

  @override
  State<BeforeAfterScreen> createState() => _BeforeAfterScreenState();
}

class _BeforeAfterScreenState extends State<BeforeAfterScreen> {
  static const List<String> _sentences = [
    'Hello, how are you?',
    'I have been learning English for thirty days.',
    'Could you repeat that a little slower, please?',
  ];

  static const int _reminderId30 = 4401;
  static const int _reminderId60 = 4402;

  final BeforeAfterService _service = BeforeAfterService();
  final NativeRecorderService _recorder = NativeRecorderService();
  final MicrophonePermissionService _permission = MicrophonePermissionService();
  AudioPlayer? _player;

  BeforeAfterState _state = const BeforeAfterState();
  bool _loading = true;
  bool _recording = false;
  bool _busy = false;
  String _sentence = _sentences.first;
  String? _status;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _player?.dispose();
    if (_recording) _recorder.cancel();
    super.dispose();
  }

  Future<void> _load() async {
    final state = await _service.load();
    if (!mounted) return;
    setState(() {
      _state = state;
      _sentence = state.reference?.sentenceEn ?? _sentences.first;
      _loading = false;
    });
  }

  Future<void> _toggleRecording() async {
    if (_busy) return;
    if (_recording) {
      await _stop();
      return;
    }
    var permission = await _permission.checkMicrophoneStatus();
    if (permission != MicPermissionState.granted) {
      permission = await _permission.requestMicrophonePermission();
    }
    if (!mounted) return;
    if (permission != MicPermissionState.granted) {
      setState(() => _status = 'خاصك إذن الميكروفون باش تسجل.');
      return;
    }
    try {
      await _recorder.start();
      if (!mounted) return;
      setState(() {
        _recording = true;
        _status = 'كيتسجل... هضر الجملة دابا.';
      });
    } catch (_) {
      setState(() => _status = 'ما قدرناش نبداو التسجيل.');
    }
  }

  Future<void> _stop() async {
    String? path;
    try {
      path = await _recorder.stop();
    } catch (_) {
      path = null;
    }
    if (!mounted) return;
    setState(() => _recording = false);
    if (path == null) {
      setState(() => _status = 'ما تسجل حتى حاجة. عاود المحاولة.');
      return;
    }
    final take = BeforeAfterTake(
      sentenceEn: _sentence,
      path: path,
      recordedAt: DateTime.now(),
    );
    setState(() => _busy = true);
    if (_state.hasReference) {
      await _service.saveAfter(take);
    } else {
      await _service.saveReference(take);
      await _scheduleReminders(take.recordedAt);
    }
    final state = await _service.load();
    if (!mounted) return;
    setState(() {
      _state = state;
      _busy = false;
      _status = _state.hasReference && !_state.hasAfter
          ? 'تسجل المرجع. غادي نذكرك بعد 30 يوم و60 يوم.'
          : 'تسجل. سمع الجوج وقارن.';
    });
  }

  /// تذكير مرة وحدة بعد 30 يوم و60 يوم.
  Future<void> _scheduleReminders(DateTime recordedAt) async {
    try {
      final adapter = FlutterLocalNotificationsAdapter();
      final exact = await adapter.exactAlarmsAllowed();
      for (final entry in <int, int>{_reminderId30: 30, _reminderId60: 60}.entries) {
        await adapter.scheduleOnce(
          id: entry.key,
          title: 'قبل/بعد: ${entry.value} يوم',
          body: 'عاود سجل «$_sentence» وسمع الفرق مع التسجيل ديالك من ${entry.value} يوم هادي.',
          fireAt: recordedAt.add(Duration(days: entry.value)),
          exact: exact,
        );
      }
    } catch (_) {
      // بلا إذن إشعارات: التذكير كيبان فالشاشة واخا هكاك.
    }
  }

  Future<void> _play(String path) async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      final player = _player ??= AudioPlayer();
      await player.stop();
      await player.play(DeviceFileSource(path));
      await player.onPlayerComplete.first.timeout(const Duration(seconds: 20));
    } catch (_) {
      // ما قدرناش نشغلو الملف.
    }
    if (mounted) setState(() => _busy = false);
  }

  Future<void> _compare() async {
    final reference = _state.reference;
    final after = _state.after;
    if (reference == null || after == null) return;
    await _play(reference.path);
    if (!mounted) return;
    await _play(after.path);
  }

  Future<void> _reset() async {
    await _service.clear();
    await _load();
    if (!mounted) return;
    setState(() => _status = 'تحيد كلشي. تقدر تبدا من جديد.');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: CustomTopBar(
        title: 'قبل/بعد',
        onMenuPressed: () {
          if (Navigator.of(context).canPop()) {
            Navigator.of(context).pop();
          } else {
            context.go('/stats');
          }
        },
      ),
      body: SafeArea(
        child: _loading
            ? const Center(child: CircularProgressIndicator(color: AppColors.primary))
            : ListView(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
                children: [
                  _introCard(),
                  const SizedBox(height: 14),
                  if (!_state.hasReference) _sentencePicker(),
                  const SizedBox(height: 12),
                  _recordCard(),
                  if (_state.hasReference) ...[
                    const SizedBox(height: 14),
                    _timelineCard(),
                  ],
                  if (_status != null) ...[
                    const SizedBox(height: 12),
                    Text(
                      _status!,
                      textAlign: TextAlign.center,
                      style: AppTypography.caption.copyWith(color: AppColors.textSecondary),
                    ),
                  ],
                ],
              ),
      ),
    );
  }

  Widget _introCard() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppDimens.radiusCard),
        border: Border.all(color: AppColors.borderTurquoise),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'سجل صوتك اليوم، وسمع الفرق من بعد',
            style: AppTypography.body.copyWith(
              color: AppColors.primary,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'كنسجلو جملة مرجعية، ومن بعد 30 يوم و60 يوم كنذكرك باش تعاودها. '
            'التسجيلات كتبع ليك غير فالهاتف ديالك.',
            style: AppTypography.caption.copyWith(color: AppColors.textSecondary, height: 1.5),
          ),
        ],
      ),
    );
  }

  Widget _sentencePicker() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('اختار الجملة', style: AppTypography.caption.copyWith(color: AppColors.textSecondary)),
        const SizedBox(height: 6),
        for (final sentence in _sentences)
          Padding(
            padding: const EdgeInsets.only(bottom: 6),
            child: InkWell(
              borderRadius: BorderRadius.circular(AppDimens.radiusInput),
              onTap: _recording ? null : () => setState(() => _sentence = sentence),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(AppDimens.radiusInput),
                  border: Border.all(
                    color: sentence == _sentence ? AppColors.primary : AppColors.border,
                  ),
                ),
                child: Text(
                  sentence,
                  textDirection: TextDirection.ltr,
                  style: AppTypography.body.copyWith(
                    fontFamily: AppTypography.fontLatin,
                    color: sentence == _sentence ? AppColors.primary : AppColors.textPrimary,
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }

  Widget _recordCard() {
    final label = _state.hasReference ? 'سجل «بعد»' : 'سجل «قبل»';
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppDimens.radiusCard),
        border: Border.all(color: _recording ? AppColors.alert : AppColors.border),
      ),
      child: Column(
        children: [
          Text(
            _state.reference?.sentenceEn ?? _sentence,
            textDirection: TextDirection.ltr,
            style: AppTypography.subtitle.copyWith(
              fontFamily: AppTypography.fontLatin,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            height: 46,
            child: ElevatedButton.icon(
              onPressed: _busy ? null : _toggleRecording,
              icon: Icon(_recording ? Icons.stop_circle_rounded : Icons.mic_rounded, size: 18),
              label: Text(_recording ? 'وقف التسجيل' : label),
            ),
          ),
        ],
      ),
    );
  }

  Widget _timelineCard() {
    final now = DateTime.now();
    final milestones = BeforeAfterService.milestones(_state, now);
    final days = BeforeAfterService.daysSince(_state, now);
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppDimens.radiusCard),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'المسار: نهار $days من بعد «قبل»',
            style: AppTypography.body.copyWith(
              color: AppColors.textPrimary,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 10),
          _milestoneRow(
            label: 'قبل (المرجع)',
            detail: _formatDate(_state.reference!.recordedAt),
            color: AppColors.primary,
          ),
          for (final milestone in milestones)
            _milestoneRow(
              label: '${milestone.day} يوم',
              detail: milestone.done
                  ? 'تعاود التسجيل'
                  : (milestone.isDue(now)
                      ? 'وصل الوقت — سجل «بعد»'
                      : 'باقي ${milestone.dueAt.difference(now).inDays} يوم'),
              color: milestone.isDue(now)
                  ? AppColors.accentAmber
                  : (milestone.done ? AppColors.primary : AppColors.textMuted),
            ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: _busy ? null : () => _play(_state.reference!.path),
                  icon: const Icon(Icons.play_arrow_rounded, size: 16, color: AppColors.primary),
                  label: const Text('سمع «قبل»',
                      style: TextStyle(color: AppColors.primary, fontSize: 12)),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: _busy || !_state.hasAfter ? null : _compare,
                  icon: const Icon(Icons.compare_arrows_rounded, size: 16, color: AppColors.primary),
                  label: const Text('قارن الجوج',
                      style: TextStyle(color: AppColors.primary, fontSize: 12)),
                ),
              ),
            ],
          ),
          if (_state.hasAfter)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(
                'آخر «بعد»: ${_formatDate(_state.after!.recordedAt)}',
                style: AppTypography.caption.copyWith(color: AppColors.textSecondary),
              ),
            ),
          TextButton(
            onPressed: _busy ? null : _reset,
            child: const Text('بدا من جديد',
                style: TextStyle(color: AppColors.textMuted, fontSize: 11)),
          ),
        ],
      ),
    );
  }

  Widget _milestoneRow({required String label, required String detail, required Color color}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        children: [
          Icon(Icons.circle, size: 8, color: color),
          const SizedBox(width: 8),
          Text(label, style: AppTypography.body.copyWith(color: color)),
          const Spacer(),
          Text(detail, style: AppTypography.caption.copyWith(color: AppColors.textSecondary)),
        ],
      ),
    );
  }

  String _formatDate(DateTime date) =>
      '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year}';
}
