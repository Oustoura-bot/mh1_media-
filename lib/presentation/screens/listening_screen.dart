import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/services/dialogue_personalizer.dart';
import '../../core/services/lesson_lookup.dart';
import '../../core/services/listening_mode_service.dart';
import '../../core/theme/app_theme.dart';
import '../providers/session_provider.dart';
import '../widgets/custom_top_bar.dart';

/// وضع الاستماع: كتسمع الحوار بلا ما تبقى فاتح الشاشة.
class ListeningScreen extends ConsumerStatefulWidget {
  const ListeningScreen({super.key, required this.lessonId});

  final String lessonId;

  @override
  ConsumerState<ListeningScreen> createState() => _ListeningScreenState();
}

class _ListeningScreenState extends ConsumerState<ListeningScreen> {
  final ListeningModeService _service = ListeningModeService();
  List<String> _sentences = const [];
  String _title = '';
  int _current = -1;
  bool _playing = false;

  @override
  void initState() {
    super.initState();
    _prepare();
  }

  @override
  void dispose() {
    _service.stop();
    super.dispose();
  }

  void _prepare() {
    final lesson = LessonLookup.findById(widget.lessonId);
    if (lesson == null) return;
    final displayName = ref.read(sessionProvider).profile?.displayName;
    final lines = DialoguePersonalizer.personalize(lesson.dialogue, displayName: displayName);
    _title = lesson.titleAr;
    _sentences = [
      for (final line in lines)
        if ((line['en'] ?? '').trim().isNotEmpty)
          '${line['speaker'] ?? ''}: ${line['en']}'.trim(),
    ];
    setState(() {});
  }

  Future<void> _toggle() async {
    if (_playing) {
      await _service.stop();
      if (mounted) setState(() => _playing = false);
      return;
    }
    if (_sentences.isEmpty) return;
    setState(() => _playing = true);
    await _service.play(
      title: _title,
      sentences: _sentences,
      onSentence: (index) {
        if (mounted) setState(() => _current = index);
      },
    );
    if (mounted) setState(() => _playing = false);
  }

  @override
  Widget build(BuildContext context) {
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
        onRefreshPressed: _prepare,
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
          children: [
            const Text(
              'وضع الاستماع',
              style: TextStyle(
                color: AppColors.textPrimary,
                fontSize: 21,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 6),
            const Text(
              'سمع الحوار بلا ما تبقى فاتح الشاشة: الصوت كيكمل والصورة مطفية. تقدر توقف من الزر لتحت.',
              style: TextStyle(color: AppColors.textSecondary, fontSize: 12, height: 1.5),
            ),
            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(22),
                border: Border.all(color: AppColors.border),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    _title,
                    style: const TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    _sentences.isEmpty
                        ? 'ما كايناش جمل فهاد الدرس.'
                        : '${_sentences.length} جملة',
                    style: const TextStyle(color: AppColors.textSecondary, fontSize: 11),
                  ),
                  const SizedBox(height: 14),
                  SizedBox(
                    height: 46,
                    child: ElevatedButton.icon(
                      onPressed: _sentences.isEmpty ? null : _toggle,
                      icon: Icon(_playing ? Icons.stop_rounded : Icons.play_arrow_rounded,
                          size: 20),
                      label: Text(
                        _playing ? 'وقف الاستماع' : 'بدا الاستماع',
                        style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        foregroundColor: AppColors.background,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(22),
                border: Border.all(color: AppColors.border),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (var i = 0; i < _sentences.length; i++) ...[
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(
                          i == _current ? Icons.graphic_eq_rounded : Icons.circle,
                          size: i == _current ? 16 : 6,
                          color: i == _current ? AppColors.primary : AppColors.textSecondary,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            _sentences[i],
                            style: TextStyle(
                              color: i == _current
                                  ? AppColors.textPrimary
                                  : AppColors.textSecondary,
                              fontSize: 12.5,
                              height: 1.5,
                              fontFamily: AppTypography.fontLatin,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
