import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/theme/app_theme.dart';
import '../../core/services/offline_tts_service.dart';
import '../providers/onboarding_provider.dart';
import '../widgets/custom_top_bar.dart';
import '../widgets/isometric_pitch_widget.dart';

/// الشاشة 11: شاشة مراجعة الكلمات المتباعدة (Spaced Repetition / Leitner Screen)
/// تدعم تقليب البطاقة الفلاشية، والصناديق الخمسة حسب الهواية، وعند اكتمال المراجعة تعرض الملعب 3D الآيزومتري
class SpacedRepetitionScreen extends ConsumerStatefulWidget {
  const SpacedRepetitionScreen({super.key});

  @override
  ConsumerState<SpacedRepetitionScreen> createState() => _SpacedRepetitionScreenState();
}

class _SpacedRepetitionScreenState extends ConsumerState<SpacedRepetitionScreen> {
  int _activeBox = 2;
  bool _isFlipped = false;
  int _currentCardIdx = 0;
  bool _showEmptyStatePitch = false;

  final List<Map<String, String>> _dueCards = [
    {
      'word': 'Boarding Pass',
      'phonetic': '/ˈbɔːdɪŋ pɑːs/',
      'meaningAr': 'بطاقة صعود الطائرة',
      'sentenceEn': 'Show your boarding pass at the gate.',
      'sentenceAr': 'أظهر بطاقة الصعود عند البوابة.',
      'box': 'الصندوق 2 • كل 3 أيام',
    },
    {
      'word': 'Baggage Claim',
      'phonetic': '/ˈbæɡɪdʒ kleɪm/',
      'meaningAr': 'منطقة استلام الأمتعة',
      'sentenceEn': 'Where is the baggage claim area?',
      'sentenceAr': 'أين توجد منطقة استلام الأمتعة؟',
      'box': 'الصندوق 2 • كل 3 أيام',
    },
    {
      'word': 'Delay',
      'phonetic': '/dɪˈleɪ/',
      'meaningAr': 'تأخير في الموعد',
      'sentenceEn': 'The flight has a 30-minute delay.',
      'sentenceAr': 'الرحلة بها تأخير لمدة 30 دقيقة.',
      'box': 'الصندوق 2 • كل 3 أيام',
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: CustomTopBar(
        onMenuPressed: () => Navigator.of(context).pop(),
        onRefreshPressed: () {
          setState(() {
            _showEmptyStatePitch = !_showEmptyStatePitch;
          });
        },
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // العنوان والوصف
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'مراجعة الكلمات المتباعدة (لايتنر)',
                        style: TextStyle(
                          color: AppColors.textWhite,
                          fontSize: 17,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      SizedBox(height: 2),
                      Text(
                        'الذاكرة الدائمة وفق منحنى النسيان لإبينغهاوس',
                        style: TextStyle(color: AppColors.textMuted, fontSize: 11),
                      ),
                    ],
                  ),
                  IconButton(
                    onPressed: () {
                      setState(() {
                        _showEmptyStatePitch = !_showEmptyStatePitch;
                      });
                    },
                    icon: Icon(
                      _showEmptyStatePitch ? Icons.view_carousel_rounded : Icons.sports_soccer_rounded,
                      color: AppColors.primaryTurquoise,
                    ),
                    tooltip: 'التبديل للملعب 3D الآيزومتري',
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // الصناديق الخمسة (Boxes 1 to 5)
              Row(
                children: List.generate(5, (index) {
                  final boxNum = index + 1;
                  final isSelected = _activeBox == boxNum;
                  return Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 2.0),
                      child: InkWell(
                        onTap: () {
                          setState(() {
                            _activeBox = boxNum;
                            _isFlipped = false;
                            _currentCardIdx = 0;
                          });
                        },
                        borderRadius: BorderRadius.circular(12),
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 8),
                          decoration: BoxDecoration(
                            color: isSelected ? AppColors.primaryTurquoiseGlow : AppColors.surface,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: isSelected ? AppColors.primaryTurquoise : AppColors.border,
                              width: isSelected ? 1.5 : 1,
                            ),
                          ),
                          child: Column(
                            children: [
                              Text(
                                'ص $boxNum',
                                style: TextStyle(
                                  color: isSelected ? AppColors.primaryTurquoise : AppColors.textWhite,
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                boxNum == 1
                                    ? 'يومي'
                                    : boxNum == 2
                                        ? '3 أيام'
                                        : boxNum == 3
                                            ? '7 أيام'
                                            : boxNum == 4
                                                ? '14 يوم'
                                                : '30 يوم',
                                style: const TextStyle(color: AppColors.textSubtle, fontSize: 9),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  );
                }),
              ),
              const SizedBox(height: 20),

              // المحتوى: إما بطاقة الفلاش أو الملعب 3D
              Expanded(
                child: _showEmptyStatePitch
                    ? _buildIsometricPitchEmptyState()
                    : _buildFlashcardView(),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildIsometricPitchEmptyState() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const SizedBox(
          width: 220,
          height: 180,
          child: IsometricPitchWidget(
            showText: false,
          ),
        ),
        const SizedBox(height: 16),
        const Text(
          'ليس هناك أي بطاقات مستحقة للمراجعة الأن',
          textAlign: TextAlign.center,
          style: TextStyle(
            color: AppColors.textWhite,
            fontSize: 16,
            fontWeight: FontWeight.w900,
          ),
        ),
        const SizedBox(height: 4),
        const Text(
          'No review cards are available right now',
          textAlign: TextAlign.center,
          style: TextStyle(
            color: AppColors.textMuted,
            fontSize: 12,
            fontFamily: 'Roboto',
          ),
        ),
        const SizedBox(height: 20),
        ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF15E5B4),
            foregroundColor: const Color(0xFF090D16),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          ),
          onPressed: () {
            setState(() {
              _showEmptyStatePitch = false;
            });
          },
          child: const Text('العودة للبطاقات المتاحة', style: TextStyle(fontWeight: FontWeight.w900)),
        ),
      ],
    );
  }

  Widget _buildFlashcardView() {
    final hobbyContent = ref.watch(onboardingProvider).activeHobbyContent;
    final dueCards = hobbyContent.flashcards.isNotEmpty ? hobbyContent.flashcards : _dueCards;
    final card = dueCards[_currentCardIdx % dueCards.length];

    return Column(
      children: [
        Expanded(
          child: GestureDetector(
            onTap: () {
              setState(() {
                _isFlipped = !_isFlipped;
              });
            },
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              width: double.infinity,
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: AppColors.borderTurquoise, width: 1.5),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.primaryTurquoise.withOpacity(0.08),
                    blurRadius: 30,
                    offset: const Offset(0, 10),
                  ),
                ],
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: AppColors.primaryTurquoiseGlow,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      card['box']!,
                      style: const TextStyle(color: AppColors.primaryTurquoise, fontSize: 11, fontWeight: FontWeight.bold),
                    ),
                  ),
                  const Spacer(),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        card['word']!,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          color: AppColors.textWhite,
                          fontSize: 30,
                          fontWeight: FontWeight.w900,
                          fontFamily: 'Roboto',
                        ),
                      ),
                      const SizedBox(width: 8),
                      IconButton(
                        onPressed: () {
                          OfflineTtsService().speak(card['word']!);
                        },
                        icon: const Icon(Icons.volume_up_rounded, color: AppColors.primaryTurquoise, size: 24),
                        style: IconButton.styleFrom(backgroundColor: AppColors.background),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    card['phonetic']!,
                    style: const TextStyle(color: AppColors.textMuted, fontSize: 14, fontFamily: 'Roboto'),
                  ),
                  const SizedBox(height: 20),
                  if (_isFlipped) ...[
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      decoration: BoxDecoration(
                        color: AppColors.background,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        card['meaningAr']!,
                        style: const TextStyle(color: AppColors.primaryTurquoise, fontSize: 18, fontWeight: FontWeight.bold),
                      ),
                    ),
                    const SizedBox(height: 14),
                    Text(
                      '"${card['sentenceEn']!}"',
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: AppColors.textWhite, fontSize: 13, fontStyle: FontStyle.italic, fontFamily: 'Roboto'),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      card['sentenceAr']!,
                      style: const TextStyle(color: AppColors.textMuted, fontSize: 12),
                    ),
                  ] else ...[
                    const Text(
                      'اضغط على البطاقة لكشف المعنى العربي والمثال',
                      style: TextStyle(color: AppColors.textSubtle, fontSize: 12),
                    ),
                  ],
                  const Spacer(),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: const [
                      Icon(Icons.touch_app_rounded, color: AppColors.primaryTurquoise, size: 16),
                      SizedBox(width: 4),
                      Text('انقر للقلب', style: TextStyle(color: AppColors.primaryTurquoise, fontSize: 11)),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: 20),

        // أزرار اتخاذ القرار في التكرار المتباعد
        Row(
          children: [
            Expanded(
              child: OutlinedButton(
                style: OutlinedButton.styleFrom(
                  side: const BorderSide(color: Color(0xFFFF4D4D)),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
                onPressed: () {
                  setState(() {
                    if (dueCards.isNotEmpty) {
                      if (_currentCardIdx + 1 >= dueCards.length) {
                        _showEmptyStatePitch = true;
                        _currentCardIdx = 0;
                      } else {
                        _currentCardIdx++;
                      }
                    }
                    _isFlipped = false;
                  });
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('تمت إعادة الكلمة إلى الصندوق 1 للمراجعة غداً')),
                  );
                },
                child: const Text('لم أتذكر (صندوق 1)', style: TextStyle(color: Color(0xFFFF4D4D), fontWeight: FontWeight.bold, fontSize: 12)),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primaryTurquoise,
                  foregroundColor: const Color(0xFF090D16),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
                onPressed: () {
                  setState(() {
                    if (dueCards.isNotEmpty) {
                      if (_currentCardIdx + 1 >= dueCards.length) {
                        _showEmptyStatePitch = true;
                        _currentCardIdx = 0;
                      } else {
                        _currentCardIdx++;
                      }
                    }
                    _isFlipped = false;
                  });
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('رائع! ترقية الكلمة للصندوق التالي')),
                  );
                },
                child: const Text('تذكرتها بسهولة', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 12)),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
