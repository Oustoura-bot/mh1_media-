import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/theme/app_theme.dart';

/// نافذة "قناة واتساب": بطاقة كحلية مدوّرة، أيقونة واتساب فوق، عنوان، شرح،
/// وزرّين (متابعة / تجاهل). نفس قواعد الهندسة: سطح واحد، scrim واحد، RTL.
class WhatsappChannelDialog extends StatelessWidget {
  const WhatsappChannelDialog({super.key});

  static const String channelUrl =
      'https://whatsapp.com/channel/0029VbEPZ6HKwqSbS5xgQF1D';

  /// أخضر واتساب الرسمي، غير للأيقونة.
  static const Color whatsappGreen = Color(0xFF25D366);

  Future<void> _follow(BuildContext context) async {
    final ok = await launchUrl(
      Uri.parse(channelUrl),
      mode: LaunchMode.externalApplication,
    );
    if (!context.mounted) return;
    if (ok) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Dialog(
        insetPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
        backgroundColor: AppColors.surface,
        // سطح مصمت 100%: بلا tint ديال Material 3 وبلا أي شفافية، باش حتى
        // حاجة من اللي مورا النافذة ما تبان من داخل البطاقة.
        surfaceTintColor: Colors.transparent,
        shadowColor: Colors.transparent,
        elevation: 0,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
          // نفس حدّ بطاقة "حول التطبيق": بلا هالة سوداء ثقيلة، والحدّ هو اللي
          // كيفصل البطاقة على الخلفية.
          side: const BorderSide(color: AppColors.border),
        ),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(24),
          ),
          child: Padding(
            padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 68,
                height: 68,
                decoration: BoxDecoration(
                  color: whatsappGreen,
                  borderRadius: BorderRadius.circular(22),
                ),
                child: const Icon(Icons.call_rounded, color: Colors.white, size: 36),
              ),
              const SizedBox(height: 16),
              const Text(
                'تنبيه هام',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: AppColors.textPrimary,
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
              const SizedBox(height: 10),
              const Text(
                'لكي تتوصل بجميع معلومات التطبيق وآخر الإضافات والتحديثات، يرجى متابعة قناتنا على واتساب.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 12.5,
                  height: 1.6,
                ),
              ),
              const SizedBox(height: 18),
              SizedBox(
                width: double.infinity,
                height: 48,
                child: FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: AppColors.background,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  ),
                  onPressed: () => _follow(context),
                  child: const Text(
                    'متابعة',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                  ),
                ),
              ),
              const SizedBox(height: 10),
              SizedBox(
                width: double.infinity,
                height: 48,
                child: OutlinedButton(
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.textPrimary,
                    side: const BorderSide(color: AppColors.border),
                    backgroundColor: Colors.transparent,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  ),
                  onPressed: () => Navigator.of(context).pop(),
                  child: const Text(
                    'تجاهل',
                    style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
                  ),
                ),
              ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

Future<void> showWhatsappChannelDialog(BuildContext context) {
  return showDialog<void>(
    context: context,
    builder: (_) => const WhatsappChannelDialog(),
  );
}
