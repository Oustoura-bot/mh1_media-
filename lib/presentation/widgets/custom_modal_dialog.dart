import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';

/// النافذة المنبثقة الاحترافية - مطابقة بنسبة 100% للتصميم في Screenshot_20261029_201234_BeOut
/// مع دعم الإدخال، الأزرار، والتوقيع المتدرج أسفل النافذة
class CustomModalDialog extends StatelessWidget {
  final String title;
  final String description;
  final Widget? contentWidget;
  final String primaryButtonText;
  final VoidCallback onPrimaryPressed;
  final String? secondaryButtonText;
  final VoidCallback? onSecondaryPressed;
  final bool showPasswordPinBox;

  const CustomModalDialog({
    super.key,
    required this.title,
    required this.description,
    this.contentWidget,
    required this.primaryButtonText,
    required this.onPrimaryPressed,
    this.secondaryButtonText,
    this.onSecondaryPressed,
    this.showPasswordPinBox = false,
  });

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 24),
      child: Container(
        padding: const EdgeInsets.fromLTRB(22, 24, 22, 18),
        decoration: BoxDecoration(
          color: const Color(0xFF161B26), // اللون المطابق للبطاقة في الصورة 2
          borderRadius: BorderRadius.circular(26),
          border: Border.all(
            color: const Color(0xFF263248),
            width: 1.2,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.7),
              blurRadius: 40,
              offset: const Offset(0, 15),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // 1. العنوان الرئيسي
            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: AppColors.textWhite,
                fontSize: 18,
                fontWeight: FontWeight.w900,
                fontFamily: 'Cairo',
              ),
            ),
            const SizedBox(height: 12),

            // 2. الوصف التوضيحي
            Text(
              description,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: Color(0xFFE2E8F0),
                fontSize: 13,
                height: 1.6,
                fontFamily: 'Cairo',
              ),
            ),
            const SizedBox(height: 18),

            // 3. صندوق كلمة السر المضلل × × × × المطابق للصورة 2
            if (showPasswordPinBox)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 14),
                decoration: BoxDecoration(
                  color: const Color(0xFF0E121B),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: const Color(0xFF1E2536),
                    width: 1,
                  ),
                ),
                child: const Text(
                  '×  ×  ×  ×',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 8,
                  ),
                ),
              ),

            if (contentWidget != null) ...[
              const SizedBox(height: 12),
              contentWidget!,
            ],

            const SizedBox(height: 18),

            // 4. أزرار التحكم (زر الحصول على كلمة السر الأخضر الفيروزي + زر الدخول)
            Row(
              children: [
                if (secondaryButtonText != null) ...[
                  Expanded(
                    flex: 4,
                    child: SizedBox(
                      height: 48,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF1E3A3A),
                          foregroundColor: AppColors.primaryTurquoise,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                            side: const BorderSide(color: Color(0xFF00E5B0), width: 0.8),
                          ),
                        ),
                        onPressed: onSecondaryPressed,
                        child: Text(
                          secondaryButtonText!,
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.bold,
                            fontFamily: 'Cairo',
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                ],
                Expanded(
                  flex: 6,
                  child: SizedBox(
                    height: 48,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF15E5B4), // لون الفيروز الساطع في الصورة 2
                        foregroundColor: const Color(0xFF090D16),
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      onPressed: onPrimaryPressed,
                      child: Text(
                        primaryButtonText,
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w900,
                          fontFamily: 'Cairo',
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 22),

            // 5. التوقيع المطابق للصورة 2 بالأسفل:
            // Medx Dev
            // Mouh Tecno
            // Med Amine
            // Abdennacer Chakir
            // مع أعمدة المعادل الصوتي الفيروزية
            Column(
              children: [
                RichText(
                  textAlign: TextAlign.center,
                  text: const TextSpan(
                    style: TextStyle(
                      fontFamily: 'Cairo',
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                      height: 1.3,
                    ),
                    children: [
                      TextSpan(text: 'Medx ', style: TextStyle(color: Color(0xFF00E5B0))),
                      TextSpan(text: 'Dev\n', style: TextStyle(color: Color(0xFF8B9BB4))),
                      TextSpan(text: 'Mouh ', style: TextStyle(color: Color(0xFF00E5B0))),
                      TextSpan(text: 'Tecno\n', style: TextStyle(color: Color(0xFF8B9BB4))),
                      TextSpan(text: 'Med ', style: TextStyle(color: Color(0xFF00E5B0))),
                      TextSpan(text: 'Amine\n', style: TextStyle(color: Color(0xFF8B9BB4))),
                      TextSpan(text: 'Abdennacer ', style: TextStyle(color: Color(0xFF00E5B0))),
                      TextSpan(text: 'Chakir', style: TextStyle(color: Color(0xFF8B9BB4))),
                    ],
                  ),
                ),
                const SizedBox(height: 8),

                // مؤشر الخطوط العمودية الخمسة
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Container(width: 3.5, height: 10, decoration: BoxDecoration(color: const Color(0xFF00E5B0), borderRadius: BorderRadius.circular(2))),
                    const SizedBox(width: 3),
                    Container(width: 3.5, height: 16, decoration: BoxDecoration(color: const Color(0xFF00E5B0), borderRadius: BorderRadius.circular(2))),
                    const SizedBox(width: 3),
                    Container(width: 3.5, height: 22, decoration: BoxDecoration(color: const Color(0xFF00E5B0), borderRadius: BorderRadius.circular(2))),
                    const SizedBox(width: 3),
                    Container(width: 3.5, height: 14, decoration: BoxDecoration(color: const Color(0xFF00E5B0), borderRadius: BorderRadius.circular(2))),
                    const SizedBox(width: 3),
                    Container(width: 3.5, height: 9, decoration: BoxDecoration(color: const Color(0xFF00E5B0), borderRadius: BorderRadius.circular(2))),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
