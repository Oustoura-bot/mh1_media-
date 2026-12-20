import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import '../../core/theme/app_theme.dart';

/// كلمة فورقة الأسبوع: الكلمة، معناها، وشحال من مرة غلط فيها.
class MissedWordEntry {
  const MissedWordEntry({
    required this.word,
    required this.meaningAr,
    required this.misses,
  });

  final String word;
  final String meaningAr;
  final int misses;
}

/// بطاقة مشاركة أسبوعية: 10 كلمات غلط فيهم المتعلم بزاف، كتتصور PNG
/// وكتشارك بلا إنترنت.
class WeeklyMissedWordsCard extends StatelessWidget {
  const WeeklyMissedWordsCard({
    super.key,
    required this.words,
    this.weekLabelAr = 'هاد الأسبوع',
  });

  final List<MissedWordEntry> words;
  final String weekLabelAr;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 340,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topRight,
          end: Alignment.bottomLeft,
          colors: [Color(0xFF2A2E3D), Color(0xFF161824)],
        ),
        borderRadius: BorderRadius.circular(26),
        border: Border.all(color: AppColors.borderTurquoise),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              RichText(
                text: const TextSpan(
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    fontFamily: AppTypography.fontArabic,
                    fontFamilyFallback: [AppTypography.fontLatin],
                  ),
                  children: [
                    TextSpan(text: 'Be', style: TextStyle(color: AppColors.textWhite)),
                    TextSpan(text: 'Fahm', style: TextStyle(color: AppColors.primary)),
                  ],
                ),
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.primaryTurquoiseGlow,
                  borderRadius: BorderRadius.circular(9),
                  border: Border.all(color: AppColors.borderTurquoise),
                ),
                child: Text(
                  weekLabelAr,
                  style: const TextStyle(color: AppColors.primary, fontSize: 10.5, fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          const Text(
            'كلمات خاصها مراجعة',
            style: TextStyle(color: AppColors.textWhite, fontSize: 16, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 2),
          const Text(
            'هادي الكلمات اللي غلط فيهم بزاف — راجعهم هاد السيمانة.',
            style: TextStyle(color: AppColors.textSecondary, fontSize: 10.5, height: 1.5),
          ),
          const SizedBox(height: 14),
          if (words.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 18),
              child: Text(
                'ما كاين حتى غلطة هاد الأسبوع. مزيان!',
                style: TextStyle(color: AppColors.textSecondary, fontSize: 12),
              ),
            )
          else
            for (var i = 0; i < words.length; i++)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Row(
                  children: [
                    SizedBox(
                      width: 18,
                      child: Text(
                        '${i + 1}',
                        style: const TextStyle(color: AppColors.textSecondary, fontSize: 11),
                      ),
                    ),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            words[i].word,
                            textDirection: TextDirection.ltr,
                            style: const TextStyle(
                              color: AppColors.textWhite,
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                              fontFamily: AppTypography.fontLatin,
                            ),
                          ),
                          if (words[i].meaningAr.isNotEmpty)
                            Text(
                              words[i].meaningAr,
                              style: const TextStyle(color: AppColors.textSecondary, fontSize: 10.5),
                            ),
                        ],
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                      decoration: BoxDecoration(
                        color: AppColors.background,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: Text(
                        '×${words[i].misses}',
                        style: const TextStyle(color: AppColors.error, fontSize: 10.5, fontWeight: FontWeight.bold),
                      ),
                    ),
                  ],
                ),
              ),
          const SizedBox(height: 8),
          const Text(
            'رحلة الإنجليزية 60 · BeFahm',
            style: TextStyle(color: AppColors.textSecondary, fontSize: 9.5),
          ),
        ],
      ),
    );
  }
}

/// حوار مشاركة ورقة الأسبوع: كيصور البطاقة PNG وكيشاركها.
class WeeklyMissedWordsDialog extends StatefulWidget {
  const WeeklyMissedWordsDialog({super.key, required this.words});

  final List<MissedWordEntry> words;

  @override
  State<WeeklyMissedWordsDialog> createState() => _WeeklyMissedWordsDialogState();
}

class _WeeklyMissedWordsDialogState extends State<WeeklyMissedWordsDialog> {
  final GlobalKey _cardKey = GlobalKey();
  bool _busy = false;
  String? _error;

  Future<void> _captureAndShare() async {
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final boundary = _cardKey.currentContext!.findRenderObject() as RenderRepaintBoundary;
      final image = await boundary.toImage(pixelRatio: 3.0);
      final data = await image.toByteData(format: ui.ImageByteFormat.png);
      final bytes = Uint8List.view(data!.buffer);
      final dir = await getTemporaryDirectory();
      final file = File('${dir.path}/befahm_weekly_words.png');
      await file.writeAsBytes(bytes, flush: true);
      await Share.shareXFiles(
        [XFile(file.path, mimeType: 'image/png')],
        text: 'كلمات الأسبوع فـBeFahm',
      );
      if (mounted) setState(() => _busy = false);
    } catch (_) {
      if (mounted) {
        setState(() {
          _busy = false;
          _error = 'ما قدرناش نشاركو الصورة. عاود جرب.';
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.all(20),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            RepaintBoundary(
              key: _cardKey,
              child: WeeklyMissedWordsCard(words: widget.words),
            ),
            const SizedBox(height: 12),
            if (_error != null)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Text(_error!, style: const TextStyle(color: AppColors.error, fontSize: 11)),
              ),
            SizedBox(
              height: 46,
              child: ElevatedButton.icon(
                onPressed: _busy ? null : _captureAndShare,
                icon: const Icon(Icons.share_rounded, size: 18),
                label: Text(_busy ? 'كايتصور...' : 'شارك الورقة'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: AppColors.background,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                ),
              ),
            ),
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('سد', style: TextStyle(color: AppColors.textSecondary)),
            ),
          ],
        ),
      ),
    );
  }
}
