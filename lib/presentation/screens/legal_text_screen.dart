import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/theme/app_theme.dart';
import '../widgets/custom_top_bar.dart';

/// شاشة نص قانوني (سياسة الخصوصية / شروط الاستخدام): قابلة للقراءة والنسخ،
/// وعندها مسار ثابت باش يتحط فـPlay Store.
class LegalTextScreen extends StatelessWidget {
  const LegalTextScreen({
    super.key,
    required this.titleAr,
    required this.sections,
  });

  final String titleAr;
  final List<({String heading, String body})> sections;

  /// سياسة الخصوصية: نفس النص اللي كان فشاشة الميكروفون، منظّم ففقرات.
  factory LegalTextScreen.privacy() => const LegalTextScreen(
        titleAr: 'سياسة الخصوصية',
        sections: [
          (
            heading: 'الميكروفون',
            body: 'لا يطلب التطبيق إذن الميكروفون إلا عند الضغط على «ابدأ التحدث»، '
                'ولا يخزّن ملفات صوتية دائمة.',
          ),
          (
            heading: 'المساعد الذكي على الإنترنت',
            body: 'عند تفعيل المساعد الذكي Online يُرسل النص المحوّل فقط لخادم الوسيط '
                'الآمن، دون أي مفتاح سري في التطبيق.',
          ),
          (
            heading: 'وضع «بلا اتصال»',
            body: 'وضع «بلا اتصالات خارجية» كيمنع المساعد السحابي والمحتوى السحابي '
                'والمزامنة. كل شي كيبقى محلي فالجهاز.',
          ),
          (
            heading: 'بياناتك التعليمية',
            body: 'التقدم والبطاقات والقواميس محفوظة محلياً على جهازك، وكتتزامن غير '
                'ملي تفعّل المزامنة بنفسك.',
          ),
        ],
      );

  /// شروط الاستخدام: قصيرة وصريحة، بلا وعود ما كايناش.
  factory LegalTextScreen.terms() => const LegalTextScreen(
        titleAr: 'شروط الاستخدام',
        sections: [
          (
            heading: 'الخدمة',
            body: 'BeFahm أداة تعليمية مساعدة. المحتوى تعليمي وماشي شهادة معتمدة، '
                'وما كيعوّضش تكوين رسمي ولا امتحان معترف بيه.',
          ),
          (
            heading: 'الحساب',
            body: 'نتا مسؤول على كلمة المرور ديالك وعلى الجهاز اللي كتستعمل فيه التطبيق. '
                'البيانات محلية فالجهاز، وإلا مسحتي التطبيق بلا نسخة احتياطية ما كنقدروش نرجعوها.',
          ),
          (
            heading: 'الاستعمال العادل',
            body: 'ممنوع إعادة بيع المحتوى ولا نشر ديالو كمنتج. الاستعمال الشخصي والتعليمي مسموح.',
          ),
        ],
      );

  String get _plainText => [
        titleAr,
        '',
        for (final section in sections) ...[
          section.heading,
          section.body,
          '',
        ],
      ].join('\n');

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: CustomTopBar(
        showBrand: false,
        onMenuPressed: () {
          if (Navigator.of(context).canPop()) {
            Navigator.of(context).pop();
          }
        },
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
          children: [
            Text(
              titleAr,
              style: const TextStyle(
                color: AppColors.textPrimary,
                fontSize: 21,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 14),
            for (final section in sections) ...[
              Text(
                section.heading,
                style: const TextStyle(
                  color: AppColors.primary,
                  fontSize: 13.5,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                section.body,
                style: const TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 12.5,
                  height: 1.6,
                ),
              ),
              const SizedBox(height: 14),
            ],
            SizedBox(
              height: 46,
              child: OutlinedButton.icon(
                onPressed: () async {
                  await Clipboard.setData(ClipboardData(text: _plainText));
                  if (!context.mounted) return;
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('تنسخ النص كامل.')),
                  );
                },
                icon: const Icon(Icons.copy_rounded, size: 18),
                label: const Text(
                  'نسخ النص',
                  style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.bold),
                ),
                style: OutlinedButton.styleFrom(
                  backgroundColor: const Color(0xFF1B1E2B),
                  side: const BorderSide(color: AppColors.border),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
