import 'package:flutter/material.dart';
import '../../core/content/word_emoji.dart';
import '../../core/theme/app_theme.dart';

/// صورة الكلمة: مقطع متحرك قصير إن وُجد (assets/videos/<id>.gif)، ثم الصورة
/// (assets/images/words/<id>.webp)، ثم الإيموجي. تُستعمل في المراجعة والدروس.
class WordPicture extends StatelessWidget {
  final String id;
  final String word;
  final String topicKey;
  final double size; // الضلع الكامل للمربع

  const WordPicture({
    super.key,
    required this.id,
    required this.word,
    this.topicKey = '',
    this.size = 56,
  });

  @override
  Widget build(BuildContext context) {
    final emoji = WordEmoji.of(word, topicKey: topicKey);
    final radius = size >= 80 ? 24.0 : 14.0;
    final fallback = Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(color: AppColors.border),
      ),
      child: Text(emoji, style: TextStyle(fontSize: size * 0.55)),
    );
    if (id.isEmpty) return fallback;
    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: Image.asset(
        'assets/videos/$id.gif',
        width: size,
        height: size,
        fit: BoxFit.cover,
        gaplessPlayback: true,
        errorBuilder: (_, __, ___) => Image.asset(
          'assets/images/words/$id.webp',
          width: size,
          height: size,
          fit: BoxFit.cover,
          errorBuilder: (_, __, ___) => fallback,
        ),
      ),
    );
  }
}
