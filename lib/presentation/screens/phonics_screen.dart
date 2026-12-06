import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../core/content/phonics_data.dart';
import '../../core/services/offline_tts_service.dart';
import '../../core/theme/app_theme.dart';

/// أصوات الإنجليزية (Phonics): 44 صوتاً مع شرح عربي وكلمات للتقليد بصوت رجل واضح
class PhonicsScreen extends StatefulWidget {
  const PhonicsScreen({super.key});

  @override
  State<PhonicsScreen> createState() => _PhonicsScreenState();
}

class _PhonicsScreenState extends State<PhonicsScreen> {
  String _kind = 'vowel';
  final _tts = OfflineTtsService();

  static const _tabs = {
    'vowel': 'حروف علة',
    'diphthong': 'أصوات مزدوجة',
    'consonant': 'حروف ساكنة',
    'pairs': 'أزواج متشابهة',
  };

  Future<void> _say(String text, {bool slow = false}) async {
    await _tts.speak(text, rate: slow ? 0.25 : 0.4);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('أصوات الإنجليزية (Phonics)'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded),
          onPressed: () => context.canPop() ? context.pop() : context.go('/home'),
        ),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
            child: Text(
              'اضغط على الكلمة لتسمعها بصوت رجل، ثم كرّرها بعده. اضغط 🐢 لسماعها ببطء.',
              style: const TextStyle(color: AppColors.textSecondary, fontSize: 13),
            ),
          ),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            child: Row(
              children: [
                for (final e in _tabs.entries)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: ChoiceChip(
                      label: Text(e.value),
                      selected: _kind == e.key,
                      selectedColor: AppColors.primary,
                      labelStyle: TextStyle(
                        color: _kind == e.key ? AppColors.background : AppColors.textPrimary,
                        fontWeight: FontWeight.bold,
                      ),
                      onSelected: (_) => setState(() => _kind = e.key),
                    ),
                  ),
              ],
            ),
          ),
          Expanded(child: _kind == 'pairs' ? _pairs() : _sounds()),
        ],
      ),
    );
  }

  Widget _sounds() {
    final list = PhonicsData.sounds.where((s) => s.kind == _kind).toList();
    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: list.length,
      separatorBuilder: (_, __) => const SizedBox(height: 12),
      itemBuilder: (_, i) {
        final s = list[i];
        return Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: AppColors.border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                    decoration: BoxDecoration(
                      color: AppColors.background,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      '/${s.ipa}/',
                      style: const TextStyle(
                        color: AppColors.primary,
                        fontSize: 24,
                        fontFamily: AppTypography.fontIpa,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Text(
                    s.keyWord,
                    style: const TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      fontFamily: AppTypography.fontLatin,
                    ),
                  ),
                  const Spacer(),
                  IconButton(
                    tooltip: 'استمع',
                    onPressed: () => _say(s.keyWord),
                    icon: const Icon(Icons.volume_up_rounded, color: AppColors.primary),
                  ),
                  IconButton(
                    tooltip: 'ببطء',
                    onPressed: () => _say(s.keyWord, slow: true),
                    icon: const Text('🐢', style: TextStyle(fontSize: 20)),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(s.tipAr, style: const TextStyle(color: AppColors.textPrimary, fontSize: 14, height: 1.5)),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                textDirection: TextDirection.ltr,
                children: [
                  for (final w in s.words)
                    ActionChip(
                      backgroundColor: AppColors.surfaceLight,
                      label: Text(w, style: const TextStyle(color: AppColors.textPrimary, fontFamily: AppTypography.fontLatin)),
                      avatar: const Icon(Icons.play_arrow_rounded, color: AppColors.primary, size: 18),
                      onPressed: () => _say(w),
                    ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _pairs() {
    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: PhonicsData.pairs.length + 1,
      separatorBuilder: (_, __) => const SizedBox(height: 10),
      itemBuilder: (_, i) {
        if (i == 0) {
          return const Text(
            'كلمات متشابهة النطق يخلط فيها العرب كثيراً. اسمع الاثنتين وانتبه للفرق.',
            style: TextStyle(color: AppColors.textSecondary, fontSize: 13),
          );
        }
        final p = PhonicsData.pairs[i - 1];
        return Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.border),
          ),
          child: Row(
            textDirection: TextDirection.ltr,
            children: [
              TextButton.icon(
                onPressed: () => _say(p.a),
                icon: const Icon(Icons.volume_up_rounded, color: AppColors.primary),
                label: Text(p.a, style: const TextStyle(color: AppColors.textPrimary, fontSize: 17, fontFamily: AppTypography.fontLatin)),
              ),
              const Text('≠', style: TextStyle(color: AppColors.textSecondary)),
              TextButton.icon(
                onPressed: () => _say(p.b),
                icon: const Icon(Icons.volume_up_rounded, color: AppColors.primary),
                label: Text(p.b, style: const TextStyle(color: AppColors.textPrimary, fontSize: 17, fontFamily: AppTypography.fontLatin)),
              ),
              const Spacer(),
              Text(p.sounds, style: const TextStyle(color: AppColors.primary, fontFamily: AppTypography.fontIpa)),
            ],
          ),
        );
      },
    );
  }
}
