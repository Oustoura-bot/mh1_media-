import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/services/microphone_permission_service.dart';
import '../../core/theme/app_theme.dart';
import '../../domain/models/voice_tutor_models.dart';
import '../providers/network_status_provider.dart';
import '../providers/onboarding_provider.dart';
import '../providers/tutor_provider.dart';
import '../providers/voice_tutor_provider.dart';
import '../widgets/connection_status_banner.dart';
import '../widgets/custom_modal_dialog.dart';
import '../widgets/custom_top_bar.dart';

/// شاشة المحادثة الصوتية الكاملة (Voice AI Tutor Screen)
/// تدعم حالات: الاستماع، المعالجة، انتظار الذكاء الاصطناعي، التحدث TTS، مقاطعة الصوت،
/// طلب صلاحية الميكروفون عند الضغط فقط، والتبديل للكتابة أو المساعد المحلي Offline بسلاسة.
class VoiceTutorScreen extends ConsumerStatefulWidget {
  final String? initialScenario;

  const VoiceTutorScreen({
    super.key,
    this.initialScenario,
  });

  @override
  ConsumerState<VoiceTutorScreen> createState() => _VoiceTutorScreenState();
}

class _VoiceTutorScreenState extends ConsumerState<VoiceTutorScreen> {
  final TextEditingController _typingController = TextEditingController();
  final TextEditingController _pendingController = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final onboarding = ref.read(onboardingProvider);
      final scenario =
          (widget.initialScenario != null && widget.initialScenario!.isNotEmpty)
              ? widget.initialScenario!
              : onboarding.primaryHobby;
      ref.read(voiceTutorProvider.notifier).initSession(scenarioId: scenario);
    });
  }

  @override
  void dispose() {
    _typingController.dispose();
    _pendingController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  String _formatDuration(int totalSeconds) {
    final m = (totalSeconds ~/ 60).toString().padLeft(2, '0');
    final s = (totalSeconds % 60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  Future<void> _onMicTap(VoiceTutorState state) async {
    final controller = ref.read(voiceTutorProvider.notifier);
    if (state.status == VoiceTutorStatus.listening) {
      await controller.stopListening();
      return;
    }
    if (!state.settings.voiceConsentAccepted) {
      if (!mounted) return;
      showDialog(
        context: context,
        builder: (ctx) => CustomModalDialog(
          title: 'إذن الميكروفون للتحدث',
          description: MicrophonePermissionService.permissionRationaleAr,
          primaryButtonText: 'موافق، ابدأ التحدث',
          secondaryButtonText: 'استخدام الكتابة',
          onPrimaryPressed: () {
            Navigator.of(ctx).pop();
            controller.acceptConsentAndStartListening();
          },
          onSecondaryPressed: () {
            Navigator.of(ctx).pop();
            controller.toggleTypingMode(true);
          },
        ),
      );
      return;
    }
    await controller.startListening();
  }

  Future<void> _onEndSession() async {
    final finished =
        await ref.read(voiceTutorProvider.notifier).endSession();
    if (!mounted || finished == null) return;
    final userTurns = finished.turns.where((t) => t.speaker == 'user').length;
    final pronText = finished.pronunciationScore != null
        ? 'نسبة التطابق التقريبية: ${(finished.pronunciationScore! * 100).round()}%'
        : 'تمت الجلسة بنجاح';
    showDialog(
      context: context,
      builder: (ctx) => CustomModalDialog(
        title: 'ملخص جلسة المحادثة الصوتية',
        description:
            'عدد جولاتك: $userTurns\nالتصحيحات المستفادة: ${finished.correctionsCount}\nكلمات متدرب عليها: ${finished.newWordsCount}\nالمدة: ${_formatDuration(finished.durationSeconds)}\n$pronText',
        primaryButtonText: 'العودة',
        secondaryButtonText: 'بدء جلسة جديدة',
        onPrimaryPressed: () {
          Navigator.of(ctx).pop();
          if (Navigator.of(context).canPop()) {
            Navigator.of(context).pop();
          } else {
            context.go('/home');
          }
        },
        onSecondaryPressed: () {
          Navigator.of(ctx).pop();
          ref
              .read(voiceTutorProvider.notifier)
              .initSession(scenarioId: finished.scenarioId);
        },
      ),
    );
  }

  void _scrollToBottom() {
    Future.delayed(const Duration(milliseconds: 120), () {
      if (mounted && _scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 280),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(voiceTutorProvider);
    final networkState = ref.watch(networkStatusProvider);
    final controller = ref.read(voiceTutorProvider.notifier);

    if (state.pendingTranscript.isNotEmpty &&
        _pendingController.text != state.pendingTranscript) {
      _pendingController.text = state.pendingTranscript;
    }

    final scenario = availableScenarios.firstWhere(
      (s) => s.id == state.scenarioId,
      orElse: () => availableScenarios.first,
    );
    final turns = state.session?.turns ?? const <VoiceTutorTurn>[];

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
        onRefreshPressed: () =>
            controller.initSession(scenarioId: state.scenarioId),
      ),
      body: SafeArea(
        child: Column(
          // تمديد الأطفال أفقياً يمنح لوحات التحكم والصفوف قيوداً finite.
          // بدون ذلك يأخذ Container السفلي عرضاً غير محدود في اختبارات
          // الواجهات والأجهزة الصغيرة، فتفشل Row/Column في حساب حجمها.
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // الترويسة: المجال، المستوى، شارة الحالة والوقت، وشريط الاتصال
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: const BoxDecoration(
                color: AppColors.surface,
                border: Border(bottom: BorderSide(color: AppColors.border)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.graphic_eq_rounded,
                          color: AppColors.primary, size: 20),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              scenario.titleAr,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: AppColors.textPrimary,
                                fontSize: 13,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Text(
                              'المستوى ${state.cefrLevel} • ${networkState.canUseOnlineAi ? 'Online + احتياطي محلي' : 'الوضع المحلي أوفلاين'}',
                              style: const TextStyle(
                                color: AppColors.textSecondary,
                                fontSize: 10.5,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: AppColors.background,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: AppColors.border),
                        ),
                        child: Text(
                          _formatDuration(state.elapsedSeconds),
                          style: const TextStyle(
                            color: AppColors.primary,
                            fontSize: 11.5,
                            fontWeight: FontWeight.bold,
                            fontFamily: AppTheme.fontFamilyEn,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      TextButton(
                        onPressed: _onEndSession,
                        style: TextButton.styleFrom(
                          foregroundColor: AppColors.error,
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 4),
                          minimumSize: Size.zero,
                        ),
                        child: const Text(
                          'إنهاء الجلسة',
                          style: TextStyle(
                              fontSize: 11.5, fontWeight: FontWeight.bold),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  const ConnectionStatusBanner(),
                  const SizedBox(height: 8),
                  // شريط اختيار اللهجة وحالة المساعد الصوتي
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: _statusColor(state.status).withValues(alpha: 0.16),
                          borderRadius: BorderRadius.circular(10),
                          border:
                              Border.all(color: _statusColor(state.status)),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              _statusIcon(state.status),
                              size: 14,
                              color: _statusColor(state.status),
                            ),
                            const SizedBox(width: 6),
                            Text(
                              state.statusLabelAr,
                              style: TextStyle(
                                color: _statusColor(state.status),
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const Spacer(),
                      InkWell(
                        onTap: () {
                          final nextLocale =
                              state.settings.localeId == 'en_US'
                                  ? 'en_GB'
                                  : 'en_US';
                          controller.updateSettings(
                            state.settings.copyWith(localeId: nextLocale),
                          );
                        },
                        borderRadius: BorderRadius.circular(10),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: AppColors.background,
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(color: AppColors.border),
                          ),
                          child: Text(
                            state.settings.localeId == 'en_GB'
                                ? 'EN-UK'
                                : 'EN-US',
                            style: const TextStyle(
                              color: AppColors.primary,
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                              fontFamily: AppTheme.fontFamilyEn,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      InkWell(
                        onTap: () =>
                            controller.toggleTypingMode(!state.isTypingMode),
                        borderRadius: BorderRadius.circular(10),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: state.isTypingMode
                                ? AppColors.primaryTurquoiseGlow
                                : AppColors.background,
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(
                              color: state.isTypingMode
                                  ? AppColors.primary
                                  : AppColors.border,
                            ),
                          ),
                          child: const Text(
                            'استخدام الكتابة',
                            style: TextStyle(
                              color: AppColors.textPrimary,
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            // إشعارات رفض الصلاحية أو التعذر الصوتي مع بدائل فورية
            if (state.status == VoiceTutorStatus.permissionDenied ||
                state.errorMessageAr != null)
              Container(
                width: double.infinity,
                margin: const EdgeInsets.fromLTRB(14, 10, 14, 0),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: AppColors.error),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      state.errorMessageAr ??
                          MicrophonePermissionService.deniedNoticeAr,
                      style: const TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: 11.5,
                        height: 1.4,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        if (state.status == VoiceTutorStatus.permissionDenied)
                          OutlinedButton.icon(
                            onPressed: controller.openMicSettings,
                            icon: const Icon(Icons.settings_rounded, size: 15),
                            label: const Text('فتح الإعدادات',
                                style: TextStyle(fontSize: 11)),
                            style: OutlinedButton.styleFrom(
                              foregroundColor: AppColors.primary,
                              side: const BorderSide(
                                  color: AppColors.borderTurquoise),
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 10, vertical: 6),
                              minimumSize: Size.zero,
                            ),
                          ),
                        const SizedBox(width: 8),
                        ElevatedButton.icon(
                          onPressed: () => controller.toggleTypingMode(true),
                          icon: const Icon(Icons.keyboard_rounded, size: 15),
                          label: const Text('التحويل للكتابة',
                              style: TextStyle(fontSize: 11)),
                          style: ElevatedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 10, vertical: 6),
                            minimumSize: Size.zero,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

            if (state.noticeAr != null && state.noticeAr!.isNotEmpty)
              Container(
                width: double.infinity,
                margin: const EdgeInsets.fromLTRB(14, 8, 14, 0),
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  color: AppColors.primaryTurquoiseGlow,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.borderTurquoise),
                ),
                child: Text(
                  state.noticeAr!,
                  style: const TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 11,
                  ),
                ),
              ),

            // سجل الحوار الصوتي والتصحيحات
            Expanded(
              child: ListView.separated(
                controller: _scrollController,
                padding: const EdgeInsets.all(16),
                itemCount: turns.length,
                separatorBuilder: (_, __) => const SizedBox(height: 10),
                itemBuilder: (context, idx) {
                  final turn = turns[idx];
                  final isUser = turn.speaker == 'user';
                  return Align(
                    alignment:
                        isUser ? Alignment.centerRight : Alignment.centerLeft,
                    child: Container(
                      constraints: BoxConstraints(
                        maxWidth: MediaQuery.of(context).size.width * 0.86,
                      ),
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: isUser
                            ? AppColors.primaryTurquoiseGlow
                            : AppColors.surface,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: isUser ? AppColors.primary : AppColors.border,
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(
                                isUser
                                    ? Icons.mic_rounded
                                    : Icons.smart_toy_rounded,
                                color: AppColors.primary,
                                size: 15,
                              ),
                              const SizedBox(width: 6),
                              Text(
                                isUser ? 'أنت' : 'المساعد الصوتي',
                                style: const TextStyle(
                                  color: AppColors.primary,
                                  fontSize: 11,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const Spacer(),
                              if (!isUser)
                                InkWell(
                                  onTap: () =>
                                      controller.speakReply(turn.transcript),
                                  child: const Icon(Icons.volume_up_rounded,
                                      color: AppColors.primary, size: 18),
                                ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          Directionality(
                            textDirection: TextDirection.ltr,
                            child: Text(
                              turn.transcript,
                              style: const TextStyle(
                                color: AppColors.textPrimary,
                                fontSize: 14,
                                fontFamily: AppTheme.fontFamilyEn,
                                fontWeight: FontWeight.w600,
                                height: 1.4,
                              ),
                            ),
                          ),
                          if (turn.replyAr != null &&
                              turn.replyAr!.isNotEmpty) ...[
                            const SizedBox(height: 6),
                            Text(
                              turn.replyAr!,
                              style: const TextStyle(
                                color: AppColors.textSecondary,
                                fontSize: 12,
                              ),
                            ),
                          ],
                          if (turn.correctedSentence != null &&
                              turn.explanationAr != null) ...[
                            const SizedBox(height: 8),
                            Container(
                              width: double.infinity,
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: AppColors.background,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                    color: AppColors.accentAmber),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Directionality(
                                    textDirection: TextDirection.ltr,
                                    child: Text(
                                      'التصحيح: ${turn.correctedSentence}',
                                      style: const TextStyle(
                                        color: AppColors.primary,
                                        fontSize: 12,
                                        fontWeight: FontWeight.bold,
                                        fontFamily: AppTheme.fontFamilyEn,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    turn.explanationAr!,
                                    style: const TextStyle(
                                      color: AppColors.textPrimary,
                                      fontSize: 11,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),

            // عرض النص المباشر أثناء الاستماع أو المراجعة قبل الإرسال
            if (state.liveTranscript.isNotEmpty ||
                state.status == VoiceTutorStatus.listening)
              Container(
                width: double.infinity,
                margin: const EdgeInsets.fromLTRB(14, 0, 14, 8),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: AppColors.primary),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'النص المباشر لكلامك:',
                      style: TextStyle(
                        color: AppColors.primary,
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Directionality(
                      textDirection: TextDirection.ltr,
                      child: Text(
                        state.liveTranscript.isEmpty
                            ? 'تحدث الآن بالإنجليزية...'
                            : state.liveTranscript,
                        style: const TextStyle(
                          color: AppColors.textPrimary,
                          fontSize: 13.5,
                          fontFamily: AppTheme.fontFamilyEn,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

            if (state.pendingTranscript.isNotEmpty &&
                !state.settings.autoSendAfterSilence)
              Container(
                margin: const EdgeInsets.fromLTRB(14, 0, 14, 8),
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: AppColors.borderTurquoise),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Directionality(
                        textDirection: TextDirection.ltr,
                        child: TextField(
                          controller: _pendingController,
                          style: const TextStyle(
                            color: AppColors.textPrimary,
                            fontSize: 13,
                            fontFamily: AppTheme.fontFamilyEn,
                          ),
                          decoration: const InputDecoration(
                            isDense: true,
                            border: InputBorder.none,
                            hintText: 'راجع النص ثم أرسله',
                          ),
                        ),
                      ),
                    ),
                    ElevatedButton(
                      onPressed: () {
                        controller.submitTranscript(_pendingController.text);
                        _scrollToBottom();
                      },
                      child: const Text('إرسال'),
                    ),
                  ],
                ),
              ),

            // لوحة التحكم السفلية: زر الميكروفون الكبير + أزرار TTS + الكتابة البديلة
            Container(
              padding: const EdgeInsets.fromLTRB(14, 10, 14, 14),
              decoration: const BoxDecoration(
                color: AppColors.surface,
                border: Border(top: BorderSide(color: AppColors.border)),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (state.isTypingMode) ...[
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: _typingController,
                            style: const TextStyle(
                              color: AppColors.textPrimary,
                              fontSize: 13,
                              fontFamily: AppTheme.fontFamilyEn,
                            ),
                            decoration: InputDecoration(
                              hintText: 'اكتب جملتك بالإنجليزية هنا...',
                              hintStyle: const TextStyle(
                                  color: AppColors.textSecondary, fontSize: 12),
                              filled: true,
                              fillColor: AppColors.background,
                              contentPadding: const EdgeInsets.symmetric(
                                  horizontal: 14, vertical: 10),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(14),
                                borderSide:
                                    const BorderSide(color: AppColors.border),
                              ),
                            ),
                            onSubmitted: (val) async {
                              _typingController.clear();
                              await controller.submitTranscript(val);
                              _scrollToBottom();
                            },
                          ),
                        ),
                        const SizedBox(width: 8),
                        IconButton(
                          onPressed: () async {
                            final text = _typingController.text;
                            _typingController.clear();
                            await controller.submitTranscript(text);
                            _scrollToBottom();
                          },
                          icon: const Icon(Icons.send_rounded,
                              color: AppColors.background),
                          style: IconButton.styleFrom(
                            backgroundColor: AppColors.primary,
                            padding: const EdgeInsets.all(12),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                  ],
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      IconButton(
                        tooltip: 'إعادة الاستماع',
                        onPressed: state.lastAiReplyEn.isEmpty
                            ? null
                            : controller.replayLastReply,
                        icon: const Icon(Icons.replay_rounded,
                            color: AppColors.primary),
                        style: IconButton.styleFrom(
                          backgroundColor: AppColors.background,
                          padding: const EdgeInsets.all(12),
                        ),
                      ),
                      ElevatedButton.icon(
                        onPressed: state.status == VoiceTutorStatus.waitingForAi
                            ? null
                            : () => _onMicTap(state),
                        style: ElevatedButton.styleFrom(
                          backgroundColor:
                              state.status == VoiceTutorStatus.listening
                                  ? AppColors.error
                                  : AppColors.primary,
                          foregroundColor:
                              state.status == VoiceTutorStatus.listening
                                  ? AppColors.textPrimary
                                  : AppColors.background,
                          padding: const EdgeInsets.symmetric(
                              horizontal: 24, vertical: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(20),
                          ),
                        ),
                        icon: Icon(
                          state.status == VoiceTutorStatus.listening
                              ? Icons.stop_rounded
                              : Icons.mic_rounded,
                          size: 24,
                        ),
                        label: Text(
                          state.status == VoiceTutorStatus.listening
                              ? 'إيقاف الاستماع'
                              : 'ابدأ التحدث',
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                      IconButton(
                        tooltip: 'إيقاف الصوت',
                        onPressed: state.status == VoiceTutorStatus.speaking
                            ? controller.stopSpeaking
                            : null,
                        icon: Icon(
                          Icons.volume_off_rounded,
                          color: state.status == VoiceTutorStatus.speaking
                              ? AppColors.error
                              : AppColors.textSecondary,
                        ),
                        style: IconButton.styleFrom(
                          backgroundColor: AppColors.background,
                          padding: const EdgeInsets.all(12),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Color _statusColor(VoiceTutorStatus status) {
    switch (status) {
      case VoiceTutorStatus.listening:
        return AppColors.error;
      case VoiceTutorStatus.speaking:
      case VoiceTutorStatus.waitingForAi:
      case VoiceTutorStatus.processingSpeech:
        return AppColors.primary;
      case VoiceTutorStatus.permissionDenied:
      case VoiceTutorStatus.error:
        return AppColors.error;
      case VoiceTutorStatus.offlineFallback:
        return AppColors.accentAmber;
      default:
        return AppColors.textSecondary;
    }
  }

  IconData _statusIcon(VoiceTutorStatus status) {
    switch (status) {
      case VoiceTutorStatus.listening:
        return Icons.mic_rounded;
      case VoiceTutorStatus.speaking:
        return Icons.volume_up_rounded;
      case VoiceTutorStatus.waitingForAi:
      case VoiceTutorStatus.processingSpeech:
        return Icons.hourglass_top_rounded;
      case VoiceTutorStatus.permissionDenied:
      case VoiceTutorStatus.error:
        return Icons.error_outline_rounded;
      case VoiceTutorStatus.offlineFallback:
        return Icons.offline_bolt_rounded;
      default:
        return Icons.record_voice_over_rounded;
    }
  }
}
