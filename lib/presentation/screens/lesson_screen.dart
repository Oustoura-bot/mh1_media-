import '../../core/content/arabic_pronunciation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/theme/app_theme.dart';
import '../../core/services/offline_tts_service.dart';
import '../../core/services/curriculum_service.dart';
import '../../core/services/lesson_lookup.dart';
import '../../core/services/study_time_history.dart';
import '../../core/services/dialogue_personalizer.dart';
import '../../data/datasources/local/content/comprehensive_curriculum_data.dart';
import '../providers/onboarding_provider.dart';
import '../providers/selected_lesson_provider.dart';
import '../providers/session_provider.dart';
import '../widgets/custom_top_bar.dart';
import '../widgets/word_picture.dart';

/// الشاشة 9: شاشة الدرس التفاعلي (Lesson Screen)
/// تعرض المفردات الصوتية، العبارات السياقية، والمحادثة الثنائية وفق الهواية المختارة
class LessonScreen extends ConsumerStatefulWidget {
  const LessonScreen({super.key});

  @override
  ConsumerState<LessonScreen> createState() => _LessonScreenState();
}

class _LessonScreenState extends ConsumerState<LessonScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;

  /// المفردات فيها جزئين: «أساسي» اللي كيتعلم فالجلسة، و«توسّع» اللي
  /// كيتزاد من بعد بلا ما يحس المتعلم بواجب يحفظ كلشي مرة وحدة.
  bool _showExpansion = false;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    // بداية جلسة: كنسجلو الساعة باش نقترحو «الوقت الذكي» من بعد.
    StudyTimeHistory.recordSessionStart();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final onboarding = ref.watch(onboardingProvider);
    // الدرس المختار من قائمة الدروس (إن وُجد) يحدد العنوان والمحتوى معاً؛
    // وإلا نعرض وحدة الهواية الافتراضية كما كان سابقاً.
    final selectedLessonId = ref.watch(selectedLessonIdProvider);
    // البحث كيشمل دروس الخطة ودروس «تدريب زايد» اللي برا الخطة.
    final selectedLesson = LessonLookup.findById(selectedLessonId);
    // سمية المتعلم فالمحتوى (الحوار، المفردات، العبارات) كتجي من الحساب
    // المسجل؛ إلا ما كانش كتعرض "المتعلم" وماشي سمية شخص آخر.
    final displayName = ref.watch(sessionProvider).profile?.displayName;
    final hobbyContent = DialoguePersonalizer.personalizeLesson(
      selectedLesson != null
          ? CurriculumService.contentFromLesson(selectedLesson)
          : onboarding.activeHobbyContent,
      displayName: displayName,
    );

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: CustomTopBar(
        onMenuPressed: () => Navigator.of(context).pop(),
        onRefreshPressed: () {},
      ),
      body: Column(
        children: [
          // رأس الدرس المخصص للهواية
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
            decoration: const BoxDecoration(
              color: AppColors.surface,
              border: Border(bottom: BorderSide(color: AppColors.border)),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Flexible(
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                              decoration: BoxDecoration(
                                color: AppColors.primaryTurquoiseGlow,
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(hobbyContent.hobbyIcon, color: AppColors.primaryTurquoise, size: 12),
                                  const SizedBox(width: 4),
                                  Flexible(
                                    child: Text(
                                      '${onboarding.currentLevel.code} • ${hobbyContent.hobbyTitleAr}',
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        color: AppColors.primaryTurquoise,
                                        fontSize: 10,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          // Flexible باش السطر ما يفيضش فالشاشات الضيقة
                          // ولا ملي المستخدم كيكبر خط النظام.
                          Flexible(
                            child: Text(
                              '${onboarding.selectedDailyMinutes} دقيقة • أوفلاين 100%',
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(color: AppColors.textMuted, fontSize: 11),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(
                        hobbyContent.unitTitleAr,
                        style: const TextStyle(
                          color: AppColors.textWhite,
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        hobbyContent.unitTitleEn,
                        style: const TextStyle(
                          color: AppColors.textMuted,
                          fontSize: 12,
                          fontFamily: AppTypography.fontLatin,
                        ),
                      ),
                      if (hobbyContent.objectiveAr.trim().isNotEmpty) ...[
                        const SizedBox(height: 6),
                        Text(
                          hobbyContent.objectiveAr,
                          style: const TextStyle(
                            color: AppColors.primaryTurquoise,
                            fontSize: 11,
                            height: 1.45,
                          ),
                        ),
                      ],
                      if (hobbyContent.levelNoteAr.trim().isNotEmpty) ...[
                        const SizedBox(height: 6),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Icon(Icons.info_outline_rounded,
                                color: AppColors.accentAmber, size: 13),
                            const SizedBox(width: 5),
                            Expanded(
                              child: Text(
                                hobbyContent.levelNoteAr,
                                style: const TextStyle(
                                  color: AppColors.accentAmber,
                                  fontSize: 10.5,
                                  height: 1.45,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),

          // شريط التبويب الفرعي
          Container(
            color: AppColors.background,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: TabBar(
              controller: _tabController,
              indicatorColor: AppColors.primaryTurquoise,
              indicatorWeight: 3,
              labelColor: AppColors.primaryTurquoise,
              unselectedLabelColor: AppColors.textMuted,
              labelStyle: const TextStyle(fontWeight: FontWeight.bold, fontFamily: AppTypography.fontArabic, fontSize: 13),
              tabs: const [
                Tab(text: 'المفردات (Vocab)'),
                Tab(text: 'العبارات (Phrases)'),
                Tab(text: 'المحادثة (Dialogue)'),
              ],
            ),
          ),

          // المحتوى المتغير للتبويب
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                _buildVocabTab(hobbyContent),
                _buildPhrasesTab(hobbyContent),
                _buildDialogueTab(hobbyContent),
              ],
            ),
          ),

          // زر الانتقال لاختبار الإتقان في الأسفل
          Container(
            padding: const EdgeInsets.all(16),
            decoration: const BoxDecoration(
              color: AppColors.surface,
              border: Border(top: BorderSide(color: AppColors.border)),
            ),
            child: SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primaryTurquoise,
                  foregroundColor: const Color(0xFF090D16),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                ),
                onPressed: () {
                  context.push('/mastery-quiz');
                },
                icon: const Icon(Icons.arrow_forward_rounded, size: 18),
                label: Text(
                  'بدء اختبار إتقان كلمات (${hobbyContent.hobbyTitleAr})',
                  style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 13),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildVocabTab(HobbyLessonContent content) {
    final expansion = content.expansionVocabList;
    final hasExpansion = expansion.isNotEmpty;
    final words = _showExpansion ? expansion : content.vocabList;
    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: words.length + (hasExpansion ? 1 : 0),
      separatorBuilder: (_, __) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        if (hasExpansion && index == 0) {
          return _VocabularyScopeSwitch(
            coreCount: content.vocabList.length,
            expansionCount: expansion.length,
            showExpansion: _showExpansion,
            onChanged: (value) => setState(() => _showExpansion = value),
          );
        }
        final item = words[hasExpansion ? index - 1 : index];
        return Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: AppColors.border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Row(
                      children: [
                        WordPicture(
                          id: item['id'] ?? '',
                          word: item['word']!,
                          topicKey: item['topicKey'] ?? content.hobbyKey,
                          size: 64,
                        ),
                        const SizedBox(width: 12),
                        Flexible(child:                   Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text(
                            item['word']!,
                            style: const TextStyle(
                              color: AppColors.textWhite,
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              fontFamily: AppTypography.fontLatin,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            item['partOfSpeech']!,
                            style: const TextStyle(color: AppColors.primaryTurquoise, fontSize: 10),
                          ),
                        ],
                      ),
                      Text(
                        pronunciationAr(item['phonetic']!),
                        style: AppTypography.pronunciation
                            .copyWith(color: AppColors.textMuted, fontSize: 12),
                      ),
                    ],
                  )),
                      ],
                    ),
                  ),
                  IconButton(
                    onPressed: () {
                      OfflineTtsService().speak(item['word']!);
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text('نطق "${item['word']}" أوفلاين'),
                          duration: const Duration(milliseconds: 1000),
                        ),
                      );
                    },
                    icon: const Icon(Icons.volume_up_rounded, color: AppColors.primaryTurquoise),
                    style: IconButton.styleFrom(backgroundColor: AppColors.background),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.background,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  item['arabic']!,
                  style: const TextStyle(color: AppColors.primaryTurquoise, fontWeight: FontWeight.bold, fontSize: 13),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                item['sentence']!,
                style: const TextStyle(
                  color: AppColors.textWhite,
                  fontSize: 12,
                  fontStyle: FontStyle.italic,
                  fontFamily: AppTypography.fontLatin,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                item['sentenceAr']!,
                style: const TextStyle(color: AppColors.textMuted, fontSize: 11),
              ),
            ],
          ),
        );
      },
    );
  }

  /// الدرس المختار حالياً (ولا null إلا كنّا فمحتوى الهواية الافتراضي).
  CurriculumLessonData? _selectedLesson() {
    final id = ref.watch(selectedLessonIdProvider);
    if (id == null) return null;
    for (final l in ComprehensiveCurriculumData.allLessons) {
      if (l.id == id) return l;
    }
    return null;
  }

  /// ملاحظات الاستعمال والأخطاء الشائعة ديال الدرس (إلا كانو).
  Widget? _buildLessonNotes() {
    final lesson = _selectedLesson();
    final notes = lesson?.usageNotesAr ?? const <String>[];
    final mistakes = lesson?.commonMistakes ?? const <Map<String, String>>[];
    if (notes.isEmpty && mistakes.isEmpty) {
      return null;
    }
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (notes.isNotEmpty) ...[
            const Text(
              'ملاحظات على الاستعمال',
              style: TextStyle(
                color: AppColors.primaryTurquoise,
                fontSize: 12,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 6),
            for (final note in notes)
              Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Text(
                  '• $note',
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 11,
                    height: 1.45,
                  ),
                ),
              ),
          ],
          if (mistakes.isNotEmpty) ...[
            const SizedBox(height: 8),
            const Text(
              'أخطاء شائعة',
              style: TextStyle(
                color: AppColors.primaryTurquoise,
                fontSize: 12,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 6),
            for (final mistake in mistakes)
              Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '✗ ${mistake['wrong'] ?? ''}  →  ✓ ${mistake['right'] ?? ''}',
                      style: const TextStyle(
                        color: AppColors.textWhite,
                        fontSize: 11,
                        height: 1.4,
                      ),
                    ),
                    if ((mistake['whyAr'] ?? '').isNotEmpty)
                      Text(
                        mistake['whyAr']!,
                        style: const TextStyle(
                          color: AppColors.textMuted,
                          fontSize: 10,
                          height: 1.4,
                        ),
                      ),
                  ],
                ),
              ),
          ],
        ],
      ),
    );
  }

  Widget _buildPhrasesTab(HobbyLessonContent content) {
    final list = ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: content.phrasesList.length,
      separatorBuilder: (_, __) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        final item = content.phrasesList[index];
        return Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: AppColors.border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      item['phraseEn']!,
                      style: const TextStyle(
                        color: AppColors.textWhite,
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        fontFamily: AppTypography.fontLatin,
                      ),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.volume_up_rounded, color: AppColors.primaryTurquoise, size: 20),
                    onPressed: () {
                      OfflineTtsService().speak(item['phraseEn']!);
                    },
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                item['phraseAr']!,
                style: const TextStyle(color: AppColors.primaryTurquoise, fontSize: 13, fontWeight: FontWeight.bold),
              ),
              if (item['tip'] != null && item['tip']!.isNotEmpty) ...[
                const SizedBox(height: 8),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: AppColors.background,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('💡 ', style: TextStyle(fontSize: 12)),
                      Expanded(
                        child: Text(
                          item['tip']!,
                          style: const TextStyle(color: AppColors.textMuted, fontSize: 11),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        );
      },
    );

    final notes = _buildLessonNotes();
    if (notes == null) {
      return list;
    }
    return Column(
      children: [
        Expanded(child: list),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
          child: notes,
        ),
      ],
    );
  }

  Widget _buildDialogueTab(HobbyLessonContent content) {
    // الحوار وصل هنا بسمية المتعلم مبدلة من personalizeLesson فـbuild.
    final dialogLines = content.dialogueLines;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: AppColors.primaryTurquoiseGlow,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppColors.borderTurquoise),
          ),
          child: Row(
            children: [
              const Icon(Icons.record_voice_over_rounded, color: AppColors.primaryTurquoise, size: 20),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'استمع لمحادثة ${content.hobbyTitleAr} بصوت طبيعي يعمل أوفلاين',
                  style: const TextStyle(color: AppColors.textWhite, fontSize: 11, fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        // وضع الاستماع: الصوت كيكمل حتى ملي تسد الشاشة.
        SizedBox(
          height: 44,
          child: OutlinedButton.icon(
            onPressed: () {
              final id = ref.read(selectedLessonIdProvider);
              if (id != null) {
                context.push('/listen/$id');
              }
            },
            icon: const Icon(Icons.headphones_rounded, size: 18, color: AppColors.primary),
            label: const Text(
              'وضع الاستماع (بلا شاشة)',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                color: AppColors.primary,
              ),
            ),
            style: OutlinedButton.styleFrom(
              backgroundColor: const Color(0xFF1B1E2B),
              side: const BorderSide(color: AppColors.borderTurquoise),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
            ),
          ),
        ),
        const SizedBox(height: 14),
        ...dialogLines.map((line) {
          final isUser = line['speaker'] == 'You' || line['speaker'] == 'أنت';
          return Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: isUser ? const Color(0xFF142436) : AppColors.surface,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: isUser ? AppColors.primaryTurquoise.withValues(alpha: 0.4) : AppColors.border,
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        line['speaker']!,
                        style: TextStyle(
                          color: isUser ? AppColors.primaryTurquoise : AppColors.textMuted,
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.volume_up_rounded, color: AppColors.primaryTurquoise, size: 18),
                        onPressed: () {
                          OfflineTtsService().speak(line['en']!);
                        },
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    line['en']!,
                    style: const TextStyle(
                      color: AppColors.textWhite,
                      fontSize: 13,
                      fontFamily: AppTypography.fontLatin,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    line['ar']!,
                    style: const TextStyle(color: AppColors.textMuted, fontSize: 11),
                  ),
                ],
              ),
            ),
          );
        }),
      ],
    );
  }
}

/// تبديل بين المفردات «الأساسية» و«التوسّع» فدرس واحد.
///
/// الهدف: المتعلم ما يحسش بواجب يحفظ 14 كلمة مرة وحدة؛ كيحفظ 6-8 أساسية
/// فالجلسة، والباقي كيبقى متاح هنا وكيدخل للمراجعة المتباعدة من بعد.
class _VocabularyScopeSwitch extends StatelessWidget {
  const _VocabularyScopeSwitch({
    required this.coreCount,
    required this.expansionCount,
    required this.showExpansion,
    required this.onChanged,
  });

  final int coreCount;
  final int expansionCount;
  final bool showExpansion;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              _segment(
                label: 'أساسي ($coreCount)',
                selected: !showExpansion,
                onTap: () => onChanged(false),
              ),
              const SizedBox(width: 8),
              _segment(
                label: 'توسّع ($expansionCount)',
                selected: showExpansion,
                onTap: () => onChanged(true),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            showExpansion
                ? 'هادو كلمات زايدة على الدرس. ما خاصكش تحفظهم دابا، غير عرفهم وكيدخلو للمراجعة من بعد.'
                : 'هادو الكلمات الأساسية اللي كتتعلم فهاد الدرس. الباقي فخانة «توسّع».',
            style: const TextStyle(color: AppColors.textMuted, fontSize: 10.5, height: 1.5),
          ),
        ],
      ),
    );
  }

  Widget _segment({
    required String label,
    required bool selected,
    required VoidCallback onTap,
  }) {
    return Expanded(
      child: InkWell(
        borderRadius: BorderRadius.circular(10),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 8),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: selected ? AppColors.primaryTurquoiseGlow : AppColors.background,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: selected ? AppColors.borderTurquoise : AppColors.border,
            ),
          ),
          child: Text(
            label,
            style: TextStyle(
              color: selected ? AppColors.primaryTurquoise : AppColors.textMuted,
              fontSize: 11.5,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ),
    );
  }
}
