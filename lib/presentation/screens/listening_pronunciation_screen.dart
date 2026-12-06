import '../../core/content/arabic_pronunciation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/services/speech_service.dart';
import '../../core/theme/app_theme.dart';
import '../providers/onboarding_provider.dart';
import '../widgets/custom_top_bar.dart';

/// شاشة الاستماع والنطق الصوتي (Listening & Pronunciation Screen)
/// تدعم الاستماع بسرعات (0.75x, 1.0x, 1.25x)، إعادة التشغيل، إخفاء النص الإنجليزي (الاستماع الأعمى)،
/// إخفاء/إظهار الترجمة العربية، ومعالجة أخطاء الصوت بأمان باللغة العربية.
class ListeningPronunciationScreen extends ConsumerStatefulWidget {
  const ListeningPronunciationScreen({super.key});

  @override
  ConsumerState<ListeningPronunciationScreen> createState() =>
      _ListeningPronunciationScreenState();
}

class _ListeningPronunciationScreenState
    extends ConsumerState<ListeningPronunciationScreen> {
  final SpeechService _speechService = SpeechService();

  SpeechPlaybackRate _selectedRate = SpeechPlaybackRate.normal;
  bool _isPlaying = false;
  bool _hideEnglishText = false; // وضع الاستماع الأعمى
  bool _showArabicTranslation = true;
  int _activeItemIndex = 0;
  String? _audioNotice;

  final List<Map<String, String>> _audioSamples = const [
    {
      'sentenceEn': 'Could you please direct me to the departure lounge?',
      'sentenceAr': 'هل يمكنك توجيهي إلى صالة المغادرة من فضلك؟',
      'phonetic': '/kʊd juː pliːz daɪˈrɛkt miː tuː ðə dɪˈpɑːtʃə laʊndʒ/',
      'context': 'السفر • السؤال عن الاتجاهات بالمطار',
    },
    {
      'sentenceEn': 'I have a connecting flight in Frankfurt with a two-hour layover.',
      'sentenceAr': 'لدي رحلة مواصلة في فرانكفورت مع توقف لمدة ساعتين.',
      'phonetic': '/aɪ hæv ə kəˈnɛktɪŋ flaɪt ɪn ˈfræŋkfɜːt/',
      'context': 'السفر • رحلات الترانزيت',
    },
    {
      'sentenceEn': 'The winger crossed the ball cleanly into the penalty box.',
      'sentenceAr': 'أرسل الجناح كرة عرضية متقنة إلى داخل منطقة الجزاء.',
      'phonetic': '/ðə ˈwɪŋə krɒst ðə bɔːl ˈkliːnli/',
      'context': 'كرة القدم • التكتيك والتمريرات',
    },
    {
      'sentenceEn': 'You should commit the branch and write tests for edge cases.',
      'sentenceAr': 'يجب عليك حفظ التعديل البرمجي وكتابة اختبارات للحالات الحرجة.',
      'phonetic': '/juː ʃʊd kəˈmɪt ðə brɑːntʃ ænd raɪt tɛsts/',
      'context': 'التقنية • إدارة الكود وضبط الجودة',
    },
    {
      'sentenceEn': 'Could we have a table for two near the window, please?',
      'sentenceAr': 'هل يمكننا الحصول على طاولة لشخصين بجانب النافذة من فضلك؟',
      'phonetic': '/kʊd wiː hæv ə ˈteɪbəl fɔː tuː/',
      'context': 'المطعم • الحجز والطلب',
    },
  ];

  Future<void> _playCurrent(String sentence) async {
    try {
      setState(() {
        _isPlaying = true;
        _audioNotice = null;
      });
      await _speechService.setPlaybackRate(_selectedRate);
      final ok = await _speechService.playOrSpeak(sentence);
      if (!mounted) return;
      if (!ok) {
        setState(() {
          _isPlaying = false;
          _audioNotice = SpeechService.getOfflineTtsGuidanceAr();
        });
      }
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _isPlaying = false;
        _audioNotice = SpeechService.getOfflineTtsGuidanceAr();
      });
    }
  }

  Future<void> _stopPlayback() async {
    await _speechService.stop();
    if (mounted) {
      setState(() => _isPlaying = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final onboarding = ref.watch(onboardingProvider);
    final hobbyContent = onboarding.activeHobbyContent;
    final samples = <Map<String, String>>[
      ...hobbyContent.listeningSamples,
      ..._audioSamples.where(
        (s) => !hobbyContent.listeningSamples.any((hs) => hs['sentenceEn'] == s['sentenceEn']),
      ),
    ];
    final safeIndex = _activeItemIndex.clamp(0, samples.length - 1);
    final activeSample = samples[safeIndex];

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
          _stopPlayback();
        },
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                'الاستماع والنطق الصوتي',
                style: TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 4),
              const Text(
                'استمع بتركيز، أعد الجملة بالسرعة المناسبة، واختبر فهمك دون نص',
                style: TextStyle(color: AppColors.textSecondary, fontSize: 12),
              ),
              const SizedBox(height: 14),

              // مفاتيح الاستماع الأعمى وإظهار الترجمة
              Row(
                children: [
                  Expanded(
                    child: _buildTogglePill(
                      icon: _hideEnglishText ? Icons.visibility_off_rounded : Icons.visibility_rounded,
                      label: _hideEnglishText ? 'إظهار النص الإنجليزي' : 'إخفاء النص (استماع أعمى)',
                      isActive: _hideEnglishText,
                      onTap: () => setState(() => _hideEnglishText = !_hideEnglishText),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _buildTogglePill(
                      icon: Icons.translate_rounded,
                      label: _showArabicTranslation ? 'إخفاء الترجمة' : 'إظهار الترجمة',
                      isActive: _showArabicTranslation,
                      onTap: () => setState(() => _showArabicTranslation = !_showArabicTranslation),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              OutlinedButton.icon(
                onPressed: () => context.push('/pronunciation-practice'),
                icon: const Icon(Icons.mic_rounded, size: 18, color: AppColors.primary),
                label: const Text(
                  'تدرّب على النطق بالميكروفون • Pronunciation Practice',
                  style: TextStyle(color: AppColors.primary, fontSize: 12, fontWeight: FontWeight.bold),
                ),
                style: OutlinedButton.styleFrom(
                  side: const BorderSide(color: AppColors.borderTurquoise),
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                ),
              ),
              const SizedBox(height: 14),

              // بطاقة مشغل الصوت المركزي
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: AppColors.borderTurquoise),
                ),
                child: Column(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: AppColors.primaryTurquoiseGlow,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        activeSample['context'] ?? 'تدريب صوتي',
                        style: const TextStyle(
                          color: AppColors.primary,
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),

                    if (_hideEnglishText)
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                        decoration: BoxDecoration(
                          color: AppColors.background,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: AppColors.border),
                        ),
                        child: const Column(
                          children: [
                            Icon(Icons.hearing_rounded, color: AppColors.primary, size: 28),
                            SizedBox(height: 6),
                            Text(
                              'وضع الاستماع الأعمى نشط: استمع جيداً ثم أظهر النص للتحقق من فهمك',
                              textAlign: TextAlign.center,
                              style: TextStyle(color: AppColors.textSecondary, fontSize: 12),
                            ),
                          ],
                        ),
                      )
                    else ...[
                      Directionality(
                        textDirection: TextDirection.ltr,
                        child: Text(
                          '"${activeSample['sentenceEn'] ?? ''}"',
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            color: AppColors.textPrimary,
                            fontSize: 17,
                            fontWeight: FontWeight.bold,
                            fontFamily: AppTheme.fontFamilyEn,
                            height: 1.4,
                          ),
                        ),
                      ),
                      if ((activeSample['phonetic'] ?? '').isNotEmpty) ...[
                        const SizedBox(height: 6),
                        Text(
                          pronunciationAr(activeSample['phonetic']!),
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: 13,
                            fontFamily: AppTypography.fontArabic,
                          ),
                        ),
                      ],
                    ],

                    if (_showArabicTranslation) ...[
                      const SizedBox(height: 12),
                      Text(
                        activeSample['sentenceAr'] ?? '',
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          color: AppColors.primary,
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],

                    if (_audioNotice != null) ...[
                      const SizedBox(height: 12),
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: AppColors.background,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: AppColors.error),
                        ),
                        child: Text(
                          _audioNotice!,
                          style: const TextStyle(color: AppColors.textPrimary, fontSize: 11),
                        ),
                      ),
                    ],
                    const SizedBox(height: 20),

                    // أزرار السرعة والتشغيل والإعادة
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10),
                          decoration: BoxDecoration(
                            color: AppColors.background,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: AppColors.border),
                          ),
                          child: DropdownButton<SpeechPlaybackRate>(
                            value: _selectedRate,
                            dropdownColor: AppColors.surface,
                            underline: const SizedBox(),
                            icon: const Icon(Icons.speed_rounded, color: AppColors.primary, size: 16),
                            items: SpeechPlaybackRate.values.map((rate) {
                              return DropdownMenuItem(
                                value: rate,
                                child: Text(
                                  rate.labelAr,
                                  style: const TextStyle(color: AppColors.textPrimary, fontSize: 11),
                                ),
                              );
                            }).toList(),
                            onChanged: (val) async {
                              if (val != null) {
                                setState(() => _selectedRate = val);
                                await _speechService.setPlaybackRate(val);
                              }
                            },
                          ),
                        ),
                        const SizedBox(width: 14),

                        // تشغيل / إيقاف
                        GestureDetector(
                          onTap: () {
                            if (_isPlaying) {
                              _stopPlayback();
                            } else {
                              _playCurrent(activeSample['sentenceEn'] ?? '');
                            }
                          },
                          child: Container(
                            width: 58,
                            height: 58,
                            decoration: const BoxDecoration(
                              color: AppColors.primary,
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                              _isPlaying ? Icons.stop_rounded : Icons.play_arrow_rounded,
                              color: AppColors.background,
                              size: 32,
                            ),
                          ),
                        ),
                        const SizedBox(width: 14),

                        // زر إعادة النطق
                        IconButton(
                          tooltip: 'إعادة الجملة',
                          onPressed: () => _playCurrent(activeSample['sentenceEn'] ?? ''),
                          icon: const Icon(Icons.replay_rounded, color: AppColors.primary, size: 24),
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
              const SizedBox(height: 16),

              const Text(
                'الجمل التدريبية المتوفرة:',
                style: TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),

              Expanded(
                child: ListView.separated(
                  itemCount: samples.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 8),
                  itemBuilder: (context, index) {
                    final item = samples[index];
                    final isSelected = safeIndex == index;
                    return InkWell(
                      onTap: () {
                        setState(() {
                          _activeItemIndex = index;
                          _isPlaying = false;
                        });
                        _playCurrent(item['sentenceEn'] ?? '');
                      },
                      borderRadius: BorderRadius.circular(16),
                      child: Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: isSelected ? AppColors.primaryTurquoiseGlow : AppColors.surface,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: isSelected ? AppColors.primary : AppColors.border,
                          ),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              isSelected ? Icons.volume_up_rounded : Icons.play_circle_outline_rounded,
                              color: isSelected ? AppColors.primary : AppColors.textSecondary,
                              size: 22,
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Directionality(
                                    textDirection: TextDirection.ltr,
                                    child: Text(
                                      _hideEnglishText
                                          ? 'جملة صوتية #${index + 1} (مخفية للتدريب)'
                                          : (item['sentenceEn'] ?? ''),
                                      style: TextStyle(
                                        color: isSelected ? AppColors.textPrimary : AppColors.textSecondary,
                                        fontWeight: FontWeight.bold,
                                        fontSize: 12,
                                        fontFamily: AppTheme.fontFamilyEn,
                                      ),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                  if (_showArabicTranslation) ...[
                                    const SizedBox(height: 2),
                                    Text(
                                      item['sentenceAr'] ?? '',
                                      style: const TextStyle(color: AppColors.textSecondary, fontSize: 11),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ],
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTogglePill({
    required IconData icon,
    required String label,
    required bool isActive,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
        decoration: BoxDecoration(
          color: isActive ? AppColors.primaryTurquoiseGlow : AppColors.surface,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: isActive ? AppColors.primary : AppColors.border,
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: isActive ? AppColors.primary : AppColors.textSecondary, size: 16),
            const SizedBox(width: 6),
            Flexible(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: isActive ? AppColors.primary : AppColors.textPrimary,
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
