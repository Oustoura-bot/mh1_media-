import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import '../../core/services/achievements_engine.dart';
import '../../core/theme/app_theme.dart';

/// بطاقة مشاركة: صورة PNG ديال السلسلة والإنجاز، بلا إنترنت.
class AchievementShareCard extends StatelessWidget {
  const AchievementShareCard({
    super.key,
    required this.displayName,
    required this.streakDays,
    required this.days,
    required this.wordsMastered,
    required this.minutes,
  });

  final String displayName;
  final int streakDays;
  final int days;
  final int wordsMastered;
  final int minutes;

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
              const Icon(Icons.emoji_events_rounded, color: AppColors.primary, size: 22),
            ],
          ),
          const SizedBox(height: 18),
          Text(
            displayName.isEmpty ? 'المتعلم' : displayName,
            style: const TextStyle(
              color: AppColors.textPrimary,
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 4),
          const Text(
            'سلسلة التعلم ديالي',
            style: TextStyle(color: AppColors.textSecondary, fontSize: 11.5),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              _Stat(value: '$streakDays', label: 'يوم متتالي'),
              const SizedBox(width: 10),
              _Stat(value: '$days', label: 'يوم فالخطة'),
              const SizedBox(width: 10),
              _Stat(value: '$wordsMastered', label: 'كلمة'),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            'تعلّمت $minutes دقيقة بالإنجليزية حتى دابا.',
            style: const TextStyle(color: AppColors.textSecondary, fontSize: 11, height: 1.5),
          ),
        ],
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({required this.value, required this.label});

  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 6),
        decoration: BoxDecoration(
          color: const Color(0xFF1B1E2B),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.surfaceLight),
        ),
        child: Column(
          children: [
            Text(
              value,
              style: const TextStyle(
                color: AppColors.primary,
                fontSize: 17,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 3),
            Text(label,
                textAlign: TextAlign.center,
                style: const TextStyle(color: AppColors.textSecondary, fontSize: 9.5)),
          ],
        ),
      ),
    );
  }
}

/// حوار المشاركة: كيوري البطاقة، كيصورها PNG، وكيشاركها.
class ShareCardDialog extends StatefulWidget {
  const ShareCardDialog({super.key, required this.stats, required this.displayName});

  final AchievementStats stats;
  final String displayName;

  @override
  State<ShareCardDialog> createState() => _ShareCardDialogState();
}

class _ShareCardDialogState extends State<ShareCardDialog> {
  final GlobalKey _cardKey = GlobalKey();
  bool _busy = false;
  String? _error;

  Future<void> _captureAndShare() async {
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final boundary =
          _cardKey.currentContext!.findRenderObject() as RenderRepaintBoundary;
      final image = await boundary.toImage(pixelRatio: 3.0);
      final data = await image.toByteData(format: ui.ImageByteFormat.png);
      final bytes = Uint8List.view(data!.buffer);
      final dir = await getTemporaryDirectory();
      final file = File('${dir.path}/befahm_achievement.png');
      await file.writeAsBytes(bytes, flush: true);
      await Share.shareXFiles(
        [XFile(file.path, mimeType: 'image/png')],
        text: 'سلسلة التعلم ديالي فـBeFahm: ${widget.stats.currentStreak} يوم',
      );
      if (mounted) setState(() => _busy = false);
    } catch (error) {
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
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          RepaintBoundary(
            key: _cardKey,
            child: AchievementShareCard(
              displayName: widget.displayName,
              streakDays: widget.stats.currentStreak,
              days: widget.stats.studyDaysCount,
              wordsMastered: widget.stats.wordsMastered,
              minutes: widget.stats.totalMinutes,
            ),
          ),
          const SizedBox(height: 14),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              TextButton(
                onPressed: _busy ? null : () => Navigator.of(context).pop(),
                child: const Text('سير', style: TextStyle(color: AppColors.textSecondary)),
              ),
              const SizedBox(width: 10),
              ElevatedButton.icon(
                onPressed: _busy ? null : _captureAndShare,
                icon: _busy
                    ? const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.share_rounded, size: 18),
                label: const Text('شارك ولا سجل',
                    style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.bold)),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: AppColors.background,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                ),
              ),
            ],
          ),
          if (_error != null) ...[
            const SizedBox(height: 8),
            Text(_error!, style: const TextStyle(color: AppColors.error, fontSize: 11)),
          ],
        ],
      ),
    );
  }
}
