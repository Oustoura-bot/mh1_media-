import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../core/config/about_links.dart';
import '../../core/theme/app_theme.dart';
import '../widgets/whatsapp_channel_dialog.dart';

/// شاشة "حول التطبيق": المطورون، إعادة التشغيل، التواصل، المشاركة، الخروج، الإعدادات
///
/// هندسة الصفوف (نمط BeOut): الأيقونة فالحد الأيمن، والعنوان حدّاها بفراغ ثابت
/// 10dp، والسهم فالحد الأيسر. كل الصفوف نفس الارتفاع (56dp) ونفس الفراغ بيناتهم
/// (8dp) ونفس الحشو الأفقي (12dp).
class AboutScreen extends StatefulWidget {
  const AboutScreen({super.key});

  @override
  State<AboutScreen> createState() => _AboutScreenState();
}

class _AboutScreenState extends State<AboutScreen> {
  // النافذة (البطاقة) كتبان غير ملي ما كاينش dialog فوقها: نافذة وحدة فكل مرة.
  bool _sheetVisible = true;

  static const double _rowHeight = 56;
  static const double _rowGap = 8;
  static const double _rowPadding = 12;
  static const double _iconLabelGap = 10;
  static const double _labelChevronGap = 8;

  void _soon(BuildContext context) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('هذا الرابط سيُضاف قريباً')),
    );
  }

  /// صف واحد: أيقونة يمين + عنوان حدّاها + سهم يسار، بنفس الهندسة فكل مكان.
  Widget _row({
    required IconData icon,
    required Widget label,
    required VoidCallback onTap,
    required Color iconColor,
  }) {
    return SizedBox(
      height: _rowHeight,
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
                Icon(icon, color: iconColor, size: 22),
                const SizedBox(width: _iconLabelGap),
                Expanded(child: label),
                const SizedBox(width: _labelChevronGap),
                Icon(Icons.chevron_left_rounded, color: iconColor, size: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _itemRow(_AboutItem it) {
    return Padding(
      padding: const EdgeInsets.only(bottom: _rowGap),
      child: _row(
        icon: it.icon,
        iconColor: AppColors.primary,
        onTap: it.onTap,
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

  Widget _devRow(String name, String role, IconData icon, String handle) {
    return Padding(
      padding: const EdgeInsets.only(bottom: _rowGap),
      child: _row(
        icon: icon,
        iconColor: AppColors.accent,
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
                fontSize: 13,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              role,
              textAlign: TextAlign.start,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: AppColors.textSecondary,
                fontSize: 11,
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// معلومات المطورين: نفس هندسة صفوف الإعدادات، بلا بطاقة داخلية وبلا شارة
  /// عنوان طايحة على الحد. النافذة اللي تحتها كتتحيّد، ومن كتسدّ كترجع.
  Future<void> _developers() async {
    setState(() => _sheetVisible = false);
    await showDialog<void>(
      context: context,
      builder: (ctx) => Directionality(
        textDirection: TextDirection.rtl,
        child: Dialog(
          insetPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
          backgroundColor: AppColors.surface,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
          child: Padding(
            padding: const EdgeInsets.all(_rowPadding),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Padding(
                  padding: EdgeInsets.only(bottom: 12),
                  child: Text(
                    'معلومات المطورين',
                    style: TextStyle(
                      color: AppColors.accent,
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                    ),
                  ),
                ),
                _devRow('mouh ait mbark', 'مبرمج التطبيق', Icons.code, 'mh1_media'),
                _devRow('Abdennacer Chakir', 'مصمم واجهة المستخدم', Icons.brush, 'ab__chakir'),
                _devRow('Med Amine', 'النشر والتواصل مع المستخدمين', Icons.campaign, 'leosedeas'),
              ],
            ),
          ),
        ),
      ),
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
    final items = <_AboutItem>[
      _AboutItem(Icons.code_rounded, 'معلومات جميع مطورين التطبيق', _developers),
      _AboutItem(Icons.refresh_rounded, 'إعادة تشغيل التطبيق', () => context.go('/splash')),
      _AboutItem(Icons.support_agent_rounded, 'للتواصل أو الإبلاغ عن مشكلة', () => _contact(context)),
      _AboutItem(Icons.ios_share_rounded, 'مشاركة التطبيق مع الآخرين', _share),
      _AboutItem(Icons.logout_rounded, 'خروج من التطبيق', () => SystemNavigator.pop()),
      _AboutItem(Icons.chat_rounded, 'قناة التطبيق على واتساب',
          () => showWhatsappChannelDialog(context)),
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
                    padding: const EdgeInsets.all(_rowPadding),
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
                        for (final it in items) _itemRow(it),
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
  final IconData icon;
  final String title;
  final VoidCallback onTap;
  const _AboutItem(this.icon, this.title, this.onTap);
}
