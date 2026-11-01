import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';
import '../widgets/custom_top_bar.dart';

/// الشاشة 12: شاشة الاستماع والنطق (Listening & Pronunciation Screen)
/// تدعم الاستماع بسرعات متعددة (0.8x, 1.0x) وعرض المقاطع الصوتية والنطق الصحيح
class ListeningPronunciationScreen extends StatefulWidget {
  const ListeningPronunciationScreen({super.key});

  @override
  State<ListeningPronunciationScreen> createState() => _ListeningPronunciationScreenState();
}

class _ListeningPronunciationScreenState extends State<ListeningPronunciationScreen> {
  double _speed = 1.0;
  bool _isPlaying = false;
  int _activeItemIndex = 0;

  final List<Map<String, String>> _audioSamples = [
    {
      'sentenceEn': 'Could you please direct me to the departure lounge?',
      'sentenceAr': 'هل يمكنك توجيهي إلى صالة المغادرة من فضلك؟',
      'phonetic': '/kʊd juː pliːz daɪˈrɛkt miː tuː ðə dɪˈpɑːtʃə laʊndʒ/',
      'context': 'المطار • السؤال عن الاتجاهات',
    },
    {
      'sentenceEn': 'I have a connecting flight in Frankfurt with two hours layover.',
      'sentenceAr': 'لدي رحلة مواصلة في فرانكفورت مع توقف لمدة ساعتين.',
      'phonetic': '/aɪ hæv ə kəˈnɛktɪŋ flaɪt ɪn ˈfræŋkfɜːt wɪð tuː ˈaʊəz ˈleɪˌoʊvə/',
      'context': 'المطار • رحلات الترانزيت',
    },
    {
      'sentenceEn': 'Excuse me, is this the final boarding call for flight BA142?',
      'sentenceAr': 'معذرة، هل هذا هو النداء الأخير لصعود الرحلة BA142؟',
      'phonetic': '/ɪkˈskjuːz miː, ɪz ðɪs ðə ˈfaɪnl ˈbɔːdɪŋ kɔːl fɔː flaɪt/',
      'context': 'المطار • نداء البوابة',
    },
  ];

  @override
  Widget build(BuildContext context) {
    final activeSample = _audioSamples[_activeItemIndex];

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: CustomTopBar(
        onMenuPressed: () => Navigator.of(context).pop(),
        onRefreshPressed: () {},
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // العنوان
              const Text(
                'الاستماع والنطق الصوتي المتقن',
                style: TextStyle(
                  color: AppColors.textWhite,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 4),
              const Text(
                'استمع إلى النطق الصوتي الطبيعي وتدرب على مخارج الحروف الإنجليزية',
                style: TextStyle(color: AppColors.textMuted, fontSize: 12),
              ),
              const SizedBox(height: 20),

              // بطاقة مشغل الصوت المركزي
              Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: AppColors.borderTurquoise),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.primaryTurquoise.withOpacity(0.08),
                      blurRadius: 30,
                    ),
                  ],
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
                        activeSample['context']!,
                        style: const TextStyle(color: AppColors.primaryTurquoise, fontSize: 11, fontWeight: FontWeight.bold),
                      ),
                    ),
                    const SizedBox(height: 18),

                    Text(
                      '"${activeSample['sentenceEn']!}"',
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: AppColors.textWhite,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        fontFamily: 'Roboto',
                        height: 1.4,
                      ),
                    ),
                    const SizedBox(height: 8),

                    Text(
                      activeSample['phonetic']!,
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: AppColors.textMuted, fontSize: 12, fontFamily: 'Roboto'),
                    ),
                    const SizedBox(height: 14),

                    Text(
                      activeSample['sentenceAr']!,
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: AppColors.primaryTurquoise, fontSize: 13, fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(height: 24),

                    // أزرار التحكم في التشغيل والسرعة
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        // ضبط السرعة
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: AppColors.background,
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(color: AppColors.border),
                          ),
                          child: DropdownButton<double>(
                            value: _speed,
                            dropdownColor: AppColors.surface,
                            underline: const SizedBox(),
                            icon: const Icon(Icons.speed_rounded, color: AppColors.primaryTurquoise, size: 16),
                            items: const [
                              DropdownMenuItem(value: 0.8, child: Text('0.8x بطيء', style: TextStyle(color: AppColors.textWhite, fontSize: 11))),
                              DropdownMenuItem(value: 1.0, child: Text('1.0x عادي', style: TextStyle(color: AppColors.textWhite, fontSize: 11))),
                              DropdownMenuItem(value: 1.2, child: Text('1.2x سريع', style: TextStyle(color: AppColors.textWhite, fontSize: 11))),
                            ],
                            onChanged: (val) {
                              if (val != null) setState(() => _speed = val);
                            },
                          ),
                        ),
                        const SizedBox(width: 16),

                        // زر التشغيل الدائري
                        GestureDetector(
                          onTap: () {
                            setState(() => _isPlaying = !_isPlaying);
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(_isPlaying ? 'جاري التشغيل بسرعة ${_speed}x...' : 'تم إيقاف الصوت مؤقتاً'),
                                duration: const Duration(milliseconds: 700),
                              ),
                            );
                          },
                          child: Container(
                            width: 60,
                            height: 60,
                            decoration: BoxDecoration(
                              color: AppColors.primaryTurquoise,
                              shape: BoxShape.circle,
                              boxShadow: [
                                BoxShadow(
                                  color: AppColors.primaryTurquoise.withOpacity(0.4),
                                  blurRadius: 20,
                                ),
                              ],
                            ),
                            child: Icon(
                              _isPlaying ? Icons.pause_rounded : Icons.play_arrow_rounded,
                              color: const Color(0xFF090D16),
                              size: 34,
                            ),
                          ),
                        ),
                        const SizedBox(width: 16),

                        // زر التسجيل والتدريب على النطق
                        IconButton(
                          onPressed: () {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('جارٍ الاستماع لنطقك ومطابقته بالصوت المرجعي أوفلاين')),
                            );
                          },
                          icon: const Icon(Icons.mic_rounded, color: AppColors.primaryTurquoise, size: 26),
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
              const SizedBox(height: 20),

              // قائمة الجمل المتاحة
              const Text(
                'الجمل التدريبية المتوفرة:',
                style: TextStyle(color: AppColors.textWhite, fontSize: 13, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 10),

              Expanded(
                child: ListView.separated(
                  itemCount: _audioSamples.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 10),
                  itemBuilder: (context, index) {
                    final item = _audioSamples[index];
                    final isSelected = _activeItemIndex == index;
                    return InkWell(
                      onTap: () {
                        setState(() {
                          _activeItemIndex = index;
                          _isPlaying = false;
                        });
                      },
                      borderRadius: BorderRadius.circular(16),
                      child: Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: isSelected ? const Color(0xFF142436) : AppColors.surface,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: isSelected ? AppColors.primaryTurquoise : AppColors.border,
                            width: isSelected ? 1.5 : 1,
                          ),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              isSelected ? Icons.volume_up_rounded : Icons.play_circle_outline_rounded,
                              color: isSelected ? AppColors.primaryTurquoise : AppColors.textMuted,
                              size: 22,
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    item['sentenceEn']!,
                                    style: TextStyle(
                                      color: isSelected ? AppColors.textWhite : AppColors.textMuted,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 12,
                                      fontFamily: 'Roboto',
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    item['sentenceAr']!,
                                    style: const TextStyle(color: AppColors.textSubtle, fontSize: 10),
                                  ),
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
}
