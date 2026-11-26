import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/services/speech_service.dart';
import '../../core/theme/app_theme.dart';
import '../providers/network_status_provider.dart';
import '../providers/onboarding_provider.dart';
import '../providers/tutor_provider.dart';
import '../widgets/connection_status_banner.dart';
import '../widgets/custom_top_bar.dart';

/// شاشة المساعد التفاعلي للمحادثة الإنجليزية (يعمل Online و Offline بسلاسة تامة)
/// تغطي 10 سيناريوهات حياتية وهوايات مع تصحيح عربي ذكي، تكيّف مع مستوى CEFR، وحفظ محلي للمحادثات
class OfflineTutorScreen extends ConsumerStatefulWidget {
  final String? initialScenario;

  const OfflineTutorScreen({
    super.key,
    this.initialScenario,
  });

  @override
  ConsumerState<OfflineTutorScreen> createState() => _OfflineTutorScreenState();
}

class _OfflineTutorScreenState extends ConsumerState<OfflineTutorScreen> {
  final TextEditingController _textController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final SpeechService _speechService = SpeechService();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _initScenario();
    });
  }

  @override
  void didUpdateWidget(covariant OfflineTutorScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.initialScenario != null &&
        widget.initialScenario!.isNotEmpty &&
        widget.initialScenario != oldWidget.initialScenario) {
      ref.read(tutorProvider.notifier).switchScenario(widget.initialScenario!);
    }
  }

  void _initScenario() {
    final onboarding = ref.read(onboardingProvider);
    final scenario =
        (widget.initialScenario != null && widget.initialScenario!.isNotEmpty)
            ? widget.initialScenario!
            : onboarding.primaryHobby;
    ref.read(tutorProvider.notifier).switchScenario(scenario);
  }

  @override
  void dispose() {
    _textController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _speakSafely(String text) async {
    final ok = await _speechService.playOrSpeak(text);
    if (!ok && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(SpeechService.getOfflineTtsGuidanceAr()),
          backgroundColor: AppColors.surface,
        ),
      );
    }
  }

  Future<void> _sendMessage(String text) async {
    if (text.trim().isEmpty) return;
    _textController.clear();
    await ref.read(tutorProvider.notifier).sendMessage(text.trim());

    Future.delayed(const Duration(milliseconds: 120), () {
      if (mounted && _scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final tutorState = ref.watch(tutorProvider);
    final networkState = ref.watch(networkStatusProvider);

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
        onRefreshPressed: () {
          ref.read(tutorProvider.notifier).switchScenario(
                tutorState.activeScenarioId,
                resetSaved: true,
              );
        },
      ),
      body: SafeArea(
        child: Column(
          children: [
            // شريط معلومات المحادثة والاتصال والتقرير
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: const BoxDecoration(
                color: AppColors.surface,
                border: Border(bottom: BorderSide(color: AppColors.border)),
              ),
              child: Column(
                children: [
                  Row(
                    children: [
                      const Icon(Icons.smart_toy_rounded,
                          color: AppColors.primary, size: 20),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          networkState.canUseOnlineAi
                              ? 'المساعد الذكي (متصل + وضع محلي احتياطي)'
                              : 'المساعد التعليمي (الوضع المحلي السريع)',
                          style: const TextStyle(
                            color: AppColors.textPrimary,
                            fontSize: 12.5,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      TextButton.icon(
                        onPressed: tutorState.isLoading
                            ? null
                            : () {
                                ref.read(tutorProvider.notifier).switchScenario(
                                      tutorState.activeScenarioId,
                                      resetSaved: true,
                                    );
                              },
                        icon: const Icon(Icons.restart_alt_rounded,
                            size: 16, color: AppColors.textSecondary),
                        label: const Text(
                          'جديد',
                          style: TextStyle(
                              fontSize: 11, color: AppColors.textSecondary),
                        ),
                      ),
                      const SizedBox(width: 4),
                      ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primary,
                          foregroundColor: AppColors.background,
                          elevation: 0,
                          padding: const EdgeInsets.symmetric(
                              horizontal: 10, vertical: 6),
                          minimumSize: Size.zero,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                        onPressed: () => context.push(
                            '/voice-tutor?scenario=${tutorState.activeScenarioId}'),
                        icon: const Icon(Icons.mic_rounded, size: 15),
                        label: const Text(
                          'صوتي',
                          style: TextStyle(
                              fontSize: 11, fontWeight: FontWeight.bold),
                        ),
                      ),
                      const SizedBox(width: 4),
                      ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primaryTurquoiseGlow,
                          foregroundColor: AppColors.primary,
                          elevation: 0,
                          padding: const EdgeInsets.symmetric(
                              horizontal: 10, vertical: 6),
                          minimumSize: Size.zero,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                            side: const BorderSide(
                                color: AppColors.borderTurquoise),
                          ),
                        ),
                        onPressed: () => context.push('/report'),
                        icon: const Icon(Icons.analytics_rounded, size: 15),
                        label: const Text(
                          'التقرير',
                          style: TextStyle(
                              fontSize: 11, fontWeight: FontWeight.bold),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  ConnectionStatusBanner(
                    onRetryPressed: () => ref
                        .read(tutorProvider.notifier)
                        .retryConnectionAndLastMessage(),
                  ),
                ],
              ),
            ),

            // إشعار التبديل التلقائي بين Online و Offline عند وجوده
            if (tutorState.lastNoticeAr != null &&
                tutorState.lastNoticeAr!.isNotEmpty)
              Container(
                width: double.infinity,
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                color: AppColors.primaryTurquoiseGlow,
                child: Row(
                  children: [
                    const Icon(Icons.info_outline_rounded,
                        color: AppColors.primary, size: 15),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        tutorState.lastNoticeAr!,
                        style: const TextStyle(
                          color: AppColors.textPrimary,
                          fontSize: 11,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

            // شريط السيناريوهات العشرة الأساسية
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              color: AppColors.background,
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    _buildScenarioChip('airport', '✈️ السفر والمطار',
                        tutorState.activeScenarioId),
                    const SizedBox(width: 6),
                    _buildScenarioChip(
                        'hotel', '🏨 الفندق', tutorState.activeScenarioId),
                    const SizedBox(width: 6),
                    _buildScenarioChip('restaurant', '🍽️ المطعم',
                        tutorState.activeScenarioId),
                    const SizedBox(width: 6),
                    _buildScenarioChip(
                        'business', '💼 العمل', tutorState.activeScenarioId),
                    const SizedBox(width: 6),
                    _buildScenarioChip(
                        'study', '🎓 الدراسة', tutorState.activeScenarioId),
                    const SizedBox(width: 6),
                    _buildScenarioChip(
                        'shopping', '🛍️ التسوق', tutorState.activeScenarioId),
                    const SizedBox(width: 6),
                    _buildScenarioChip(
                        'health', '🩺 الصحة', tutorState.activeScenarioId),
                    const SizedBox(width: 6),
                    _buildScenarioChip('football_tactics', '⚽ كرة القدم',
                        tutorState.activeScenarioId),
                    const SizedBox(width: 6),
                    _buildScenarioChip('tech_review', '💻 التقنية',
                        tutorState.activeScenarioId),
                    const SizedBox(width: 6),
                    _buildScenarioChip('introductions', '👋 الحياة اليومية',
                        tutorState.activeScenarioId),
                  ],
                ),
              ),
            ),

            // قائمة رسائل المحادثة
            Expanded(
              child: tutorState.messages.isEmpty
                  ? const Center(
                      child: Text(
                        'اختر سيناريو أو اكتب أول جملة بالإنجليزية لتبدأ المحادثة.',
                        style: TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 13,
                        ),
                      ),
                    )
                  : ListView.separated(
                      controller: _scrollController,
                      padding: const EdgeInsets.all(16),
                      itemCount: tutorState.messages.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 12),
                      itemBuilder: (context, index) {
                        final msg = tutorState.messages[index];
                        final isUser = msg.sender == 'user';

                        return Align(
                          alignment: isUser
                              ? Alignment.centerRight
                              : Alignment.centerLeft,
                          child: Container(
                            constraints: BoxConstraints(
                              maxWidth:
                                  MediaQuery.of(context).size.width * 0.86,
                            ),
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              color: isUser
                                  ? AppColors.primaryTurquoiseGlow
                                  : AppColors.surface,
                              borderRadius: BorderRadius.only(
                                topLeft: const Radius.circular(18),
                                topRight: const Radius.circular(18),
                                bottomLeft: Radius.circular(isUser ? 18 : 4),
                                bottomRight: Radius.circular(isUser ? 4 : 18),
                              ),
                              border: Border.all(
                                color: isUser
                                    ? AppColors.primary
                                    : AppColors.border,
                              ),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Icon(
                                      isUser
                                          ? Icons.person_rounded
                                          : (msg.isFromOnlineAi
                                              ? Icons.auto_awesome_rounded
                                              : Icons.smart_toy_rounded),
                                      color: AppColors.primary,
                                      size: 15,
                                    ),
                                    const SizedBox(width: 6),
                                    Text(
                                      isUser
                                          ? 'أنت'
                                          : (msg.isFromOnlineAi
                                              ? 'المساعد الذكي (Online)'
                                              : 'المساعد المحلي • ${msg.level}'),
                                      style: const TextStyle(
                                        color: AppColors.primary,
                                        fontSize: 11,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    const Spacer(),
                                    if (!isUser)
                                      InkWell(
                                        onTap: () => _speakSafely(msg.textEn),
                                        borderRadius: BorderRadius.circular(12),
                                        child: const Padding(
                                          padding: EdgeInsets.all(4.0),
                                          child: Icon(Icons.volume_up_rounded,
                                              color: AppColors.primary,
                                              size: 18),
                                        ),
                                      ),
                                  ],
                                ),
                                const SizedBox(height: 6),

                                Directionality(
                                  textDirection: TextDirection.ltr,
                                  child: Text(
                                    msg.textEn,
                                    style: const TextStyle(
                                      color: AppColors.textPrimary,
                                      fontSize: 14,
                                      fontFamily: AppTheme.fontFamilyEn,
                                      fontWeight: FontWeight.w600,
                                      height: 1.4,
                                    ),
                                  ),
                                ),

                                if (msg.textAr != null &&
                                    msg.textAr!.isNotEmpty) ...[
                                  const SizedBox(height: 6),
                                  Text(
                                    msg.textAr!,
                                    style: const TextStyle(
                                      color: AppColors.textSecondary,
                                      fontSize: 12,
                                      height: 1.35,
                                    ),
                                  ),
                                ],

                                // تصحيح نحوي وشرح نوع الخطأ بالعربية
                                if (msg.correctedSentenceEn != null &&
                                    msg.grammarCorrectionAr != null) ...[
                                  const SizedBox(height: 10),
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
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          'ملاحظة تعليمية (${msg.mistakeType}):',
                                          style: const TextStyle(
                                            color: AppColors.accentAmber,
                                            fontSize: 11,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                        const SizedBox(height: 2),
                                        Directionality(
                                          textDirection: TextDirection.ltr,
                                          child: Text(
                                            'الصحيح: ${msg.correctedSentenceEn}',
                                            style: const TextStyle(
                                              color: AppColors.primary,
                                              fontSize: 12,
                                              fontWeight: FontWeight.bold,
                                              fontFamily: AppTheme.fontFamilyEn,
                                            ),
                                          ),
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          msg.grammarCorrectionAr!,
                                          style: const TextStyle(
                                              color: AppColors.textPrimary,
                                              fontSize: 11),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],

                                // اقتراح أفضل عبارة طبيعية
                                if (msg.bestPhraseEn != null) ...[
                                  const SizedBox(height: 8),
                                  Container(
                                    width: double.infinity,
                                    padding: const EdgeInsets.all(10),
                                    decoration: BoxDecoration(
                                      color: AppColors.background,
                                      borderRadius: BorderRadius.circular(12),
                                      border: Border.all(
                                          color: AppColors.borderTurquoise),
                                    ),
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        const Text(
                                          'صياغة طبيعية مقترحة:',
                                          style: TextStyle(
                                            color: AppColors.primary,
                                            fontSize: 10,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                        const SizedBox(height: 2),
                                        Directionality(
                                          textDirection: TextDirection.ltr,
                                          child: Text(
                                            msg.bestPhraseEn!,
                                            style: const TextStyle(
                                              color: AppColors.textPrimary,
                                              fontSize: 12,
                                              fontWeight: FontWeight.bold,
                                              fontFamily: AppTheme.fontFamilyEn,
                                            ),
                                          ),
                                        ),
                                        if (msg.bestPhraseAr != null)
                                          Text(
                                            msg.bestPhraseAr!,
                                            style: const TextStyle(
                                                color: AppColors.textSecondary,
                                                fontSize: 10),
                                          ),
                                      ],
                                    ),
                                  ),
                                ],

                                // مقترحات الرد السريعة
                                if (msg.quickSuggestionsEn.isNotEmpty) ...[
                                  const SizedBox(height: 10),
                                  Wrap(
                                    spacing: 6,
                                    runSpacing: 6,
                                    children: msg.quickSuggestionsEn.map((sug) {
                                      return InkWell(
                                        onTap: tutorState.isLoading
                                            ? null
                                            : () => _sendMessage(sug),
                                        borderRadius: BorderRadius.circular(10),
                                        child: Container(
                                          padding: const EdgeInsets.symmetric(
                                              horizontal: 10, vertical: 6),
                                          decoration: BoxDecoration(
                                            color: AppColors.background,
                                            borderRadius:
                                                BorderRadius.circular(10),
                                            border: Border.all(
                                                color: AppColors.border),
                                          ),
                                          child: Text(
                                            sug,
                                            style: const TextStyle(
                                              color: AppColors.textPrimary,
                                              fontSize: 11,
                                              fontFamily: AppTheme.fontFamilyEn,
                                            ),
                                          ),
                                        ),
                                      );
                                    }).toList(),
                                  ),
                                ],
                              ],
                            ),
                          ),
                        );
                      },
                    ),
            ),

            if (tutorState.isLoading)
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                child: Row(
                  children: [
                    SizedBox(
                      width: 14,
                      height: 14,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: AppColors.primary,
                      ),
                    ),
                    SizedBox(width: 8),
                    Text(
                      'جاري تحليل الجملة وتجهيز الرد التعليمي...',
                      style: TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
              ),

            // حقل الإدخال الحر وإرسال الرسالة
            Container(
              padding: const EdgeInsets.all(12),
              decoration: const BoxDecoration(
                color: AppColors.surface,
                border: Border(top: BorderSide(color: AppColors.border)),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _textController,
                      enabled: !tutorState.isLoading,
                      style: const TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: 13,
                        fontFamily: AppTheme.fontFamilyEn,
                      ),
                      decoration: InputDecoration(
                        hintText: 'اكتب ردك بالإنجليزية أو اختر اقتراحاً...',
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
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                          borderSide:
                              const BorderSide(color: AppColors.primary),
                        ),
                      ),
                      onSubmitted: _sendMessage,
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton(
                    tooltip: 'المحادثة الصوتية',
                    onPressed: () => context.push(
                        '/voice-tutor?scenario=${tutorState.activeScenarioId}'),
                    icon: const Icon(Icons.mic_rounded, color: AppColors.primary),
                    style: IconButton.styleFrom(
                      backgroundColor: AppColors.background,
                      padding: const EdgeInsets.all(12),
                    ),
                  ),
                  const SizedBox(width: 6),
                  IconButton(
                    onPressed: tutorState.isLoading
                        ? null
                        : () => _sendMessage(_textController.text),
                    icon: const Icon(Icons.send_rounded,
                        color: AppColors.background),
                    style: IconButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      padding: const EdgeInsets.all(12),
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

  Widget _buildScenarioChip(String id, String label, String activeId) {
    final isSelected = activeId == id;
    return InkWell(
      onTap: () => ref.read(tutorProvider.notifier).switchScenario(id),
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primary : AppColors.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
              color: isSelected ? AppColors.primary : AppColors.border),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isSelected ? AppColors.background : AppColors.textPrimary,
            fontWeight: FontWeight.bold,
            fontSize: 11,
          ),
        ),
      ),
    );
  }
}
