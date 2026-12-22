import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../core/config/about_links.dart';
import '../../core/theme/app_theme.dart';
import '../widgets/befahm_whatsapp_mark.dart';
import '../widgets/whatsapp_channel_dialog.dart';

/// شاشة "حول التطبيق": المطورون، إعادة التشغيل، التواصل، المشاركة، الخروج، الإعدادات
///
/// هندسة الصفوف مأخوذة من BeOut، وبنسب من ارتفاع الشاشة باش تبقى هي هي على كل
/// مقاس: الصف 4.75% من الارتفاع، والفراغ بين الصفوف 1.0%. الأيقونة فالحد الأيمن،
/// والعنوان حدّاها بفراغ ثابت 10dp، والسهم (‹) فالحد الأيسر.
class AboutScreen extends StatefulWidget {
  const AboutScreen({super.key});

  @override
  State<AboutScreen> createState() => _AboutScreenState();
}

class _AboutScreenState extends State<AboutScreen> {
  // النافذة (البطاقة) كتبان غير ملي ما كاينش dialog فوقها: سطح واحد فكل مرة.
  bool _sheetVisible = true;

  /// 4.75% من ارتفاع الشاشة (كان 56dp ثابت = 5.84%).
  static const double _rowHeightFactor = 0.0475;

  /// 1.0% من ارتفاع الشاشة بين الصفوف.
  static const double _rowGapFactor = 0.010;

  static const double _rowPadding = 12;
  static const double _iconLabelGap = 10;
  static const double _labelChevronGap = 8;

  void _soon(BuildContext context) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('هذا الرابط سيُضاف قريباً')),
    );
  }

  /// السهم كيشير لليسار (‹) فـRTL: كنديرو Directionality LTR باش Flutter ما
  /// يقلبوش (Material كيعكس الأيقونات الاتجاهية فـRTL).
  Widget _chevron(Color color) {
    return Directionality(
      textDirection: TextDirection.ltr,
      child: Icon(Icons.chevron_left_rounded, color: color, size: 20),
    );
  }

  /// صف واحد: أيقونة يمين + عنوان حدّاها + سهم يسار، بنفس الهندسة فكل مكان.
  Widget _row({
    IconData? icon,
    Widget? iconWidget,
    required Widget label,
    required VoidCallback onTap,
    required Color iconColor,
    required double height,
  }) {
    return SizedBox(
      height: height,
      child: Material(
        color: AppColors.surfaceLight,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: _rowPadding),
            child: Row(
              children: [
                iconWidget ?? Icon(icon, color: iconColor, size: 20),
                const SizedBox(width: _iconLabelGap),
                Expanded(child: label),
                const SizedBox(width: _labelChevronGap),
                _chevron(iconColor),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _itemRow(_AboutItem it, double height, double gap) {
    return Padding(
      padding: EdgeInsets.only(bottom: gap),
      child: _row(
        icon: it.icon,
        iconWidget: it.iconWidget,
        iconColor: AppColors.primary,
        onTap: it.onTap,
        height: height,
        label: Text(
          it.title,
          textAlign: TextAlign.start,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            color: AppColors.textPrimary,
            fontSize: 12.5,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }

  Widget _devRow(String name, String role, IconData icon, String handle, double height, double gap) {
    return Padding(
      padding: EdgeInsets.only(bottom: gap),
      child: _row(
        icon: icon,
        iconColor: AppColors.accent,
        height: height,
        onTap: () => launchUrl(
          Uri.parse('https://www.instagram.com/$handle'),
          mode: LaunchMode.externalApplication,
        ),
        label: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              name,
              textAlign: TextAlign.start,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: AppColors.textPrimary,
                fontWeight: FontWeight.bold,
                fontSize: 12.5,
              ),
            ),
            const SizedBox(height: 1),
            Text(
              role,
              textAlign: TextAlign.start,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: AppColors.textSecondary,
                fontSize: 10.5,
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// معلومات المطورين: نفس هندسة صفوف الإعدادات، والشارة داخل البطاقة ماشي
  /// طايحة على حدّها. النافذة اللي تحتها كتتحيّد، ومن كتسدّ كترجع.
  Future<void> _developers() async {
    setState(() => _sheetVisible = false);
    await showDialog<void>(
      context: context,
      builder: (ctx) {
        final size = MediaQuery.sizeOf(ctx);
        final rowHeight = size.height * _rowHeightFactor;
        final gap = size.height * _rowGapFactor;
        return Directionality(
          textDirection: TextDirection.rtl,
          child: Dialog(
            insetPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
            backgroundColor: AppColors.surface,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(14, 16, 14, 14),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 5),
                    decoration: BoxDecoration(
                      color: AppColors.accent,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: const Text(
                      'معلومات المطورين',
                      style: TextStyle(
                        color: Colors.black,
                        fontWeight: FontWeight.bold,
                        fontSize: 13,
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  _devRow('mouh ait mbark', 'مبرمج التطبيق', Icons.code, 'mh1_media', rowHeight, gap),
                  _devRow('Abdennacer Chakir', 'مصمم واجهة المستخدم', Icons.brush, 'ab__chakir', rowHeight, gap),
                  _devRow('Med Amine', 'النشر والتواصل مع المستخدمين', Icons.campaign, 'leosedeas', rowHeight, gap),
                  _devRow('Mohamed Elkahya', 'مطور مساعد', Icons.engineering_rounded, 'm.elkahyagk', rowHeight, gap),
                ],
              ),
            ),
          ),
        );
      },
    );
    if (!mounted) return;
    setState(() => _sheetVisible = true);
  }

  Future<void> _contact(BuildContext context) async {
    if (AboutLinks.contactEmail.isEmpty) {
      _soon(context);
      return;
    }
    final uri = Uri(
      scheme: 'mailto',
      path: AboutLinks.contactEmail,
      queryParameters: {'subject': 'BeFahm: تواصل / إبلاغ عن مشكلة'},
    );
    final ok = await launchUrl(uri);
    if (!ok && context.mounted) _soon(context);
  }

  void _share() {
    final text = AboutLinks.shareUrl.isEmpty
        ? AboutLinks.shareText
        : '${AboutLinks.shareText}\n${AboutLinks.shareUrl}';
    Share.share(text);
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final rowHeight = size.height * _rowHeightFactor;
    final gap = size.height * _rowGapFactor;

    final items = <_AboutItem>[
      _AboutItem(Icons.groups_rounded, 'معلومات جميع مطورين التطبيق', _developers),
      _AboutItem(Icons.refresh_rounded, 'إعادة تشغيل التطبيق', () => context.go('/splash')),
      _AboutItem(Icons.headset_mic_rounded, 'للتواصل أو الإبلاغ عن مشكلة', () => _contact(context)),
      _AboutItem(Icons.ios_share_rounded, 'مشاركة التطبيق مع الآخرين', _share),
      _AboutItem(Icons.logout_rounded, 'خروج من التطبيق', () => SystemNavigator.pop()),
      _AboutItem(
        null,
        'قناة التطبيق على واتساب',
        () => showWhatsappChannelDialog(context),
        // فـ20dp الفقاعة والسمّاعة كيدوبو، فالسمّاعة وحدها هي اللي كتقرا.
        iconWidget: const BefahmWhatsappHandset(size: 20),
      ),
      _AboutItem(Icons.settings_rounded, 'الإعدادات', () => context.push('/settings')),
    ];

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('حول التطبيق'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded),
          onPressed: () => context.canPop() ? context.pop() : context.go('/home'),
        ),
      ),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: _sheetVisible
                ? Container(
                    padding: const EdgeInsets.fromLTRB(14, 16, 14, 14),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 5),
                          decoration: BoxDecoration(
                            color: AppColors.primary,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: const Text(
                            'حول التطبيق',
                            style: TextStyle(
                              color: AppColors.background,
                              fontWeight: FontWeight.bold,
                              fontSize: 13,
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),
                        for (final it in items) _itemRow(it, rowHeight, gap),
                        const SizedBox(height: 4),
                        const Directionality(
                          textDirection: TextDirection.ltr,
                          child: Text(
                            AboutLinks.copyright,
                            textAlign: TextAlign.center,
                            style: TextStyle(color: AppColors.textSecondary, fontSize: 11),
                          ),
                        ),
                      ],
                    ),
                  )
                : const SizedBox.shrink(),
          ),
        ),
      ),
    );
  }
}

class _AboutItem {
  final IconData? icon;

  /// علامة مرسومة بدل الأيقونة (حالياً غير علامة قناة واتساب).
  final Widget? iconWidget;
  final String title;
  final VoidCallback onTap;
  const _AboutItem(this.icon, this.title, this.onTap, {this.iconWidget});
}
