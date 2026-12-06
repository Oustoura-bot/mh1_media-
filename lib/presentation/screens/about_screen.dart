import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../core/config/about_links.dart';
import '../../core/theme/app_theme.dart';

/// شاشة "حول التطبيق": المطورون، إعادة التشغيل، التواصل، المشاركة، الخروج، الإعدادات
class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  void _soon(BuildContext context) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('هذا الرابط سيُضاف قريباً')),
    );
  }

  Widget _devRow(String name, String role, IconData icon, String handle) {
    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: () => launchUrl(Uri.parse('https://www.instagram.com/$handle'),
          mode: LaunchMode.externalApplication),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        decoration: BoxDecoration(
          color: AppColors.surfaceLight,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Row(
          textDirection: TextDirection.ltr,
          children: [
            const Icon(Icons.chevron_left, color: AppColors.accent),
            const Spacer(),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(name,
                    style: const TextStyle(
                        color: AppColors.textPrimary, fontWeight: FontWeight.bold, fontSize: 16)),
                const SizedBox(height: 2),
                Text(role,
                    style: const TextStyle(color: AppColors.textSecondary, fontSize: 13)),
              ],
            ),
            const SizedBox(width: 12),
            Icon(icon, color: AppColors.accent),
          ],
        ),
      ),
    );
  }

  void _developers(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => Dialog(
        backgroundColor: AppColors.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 10),
                decoration: BoxDecoration(
                  color: AppColors.accent,
                  borderRadius: BorderRadius.circular(30),
                ),
                child: const Text('معلومات المطورين',
                    style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
              ),
              const SizedBox(height: 16),
              _devRow('mouh ait mbark', 'مبرمج التطبيق', Icons.code, 'mh1_media'),
              const SizedBox(height: 10),
              _devRow('Abdennacer Chakir', 'مصمم واجهة المستخدم', Icons.brush, 'ab__chakir'),
              const SizedBox(height: 10),
              _devRow('Med Amine', 'النشر والتواصل مع المستخدمين', Icons.campaign, 'leosedeas'),
            ],
          ),
        ),
      ),
    );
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
      _AboutItem(Icons.code_rounded, 'معلومات جميع مطورين التطبيق', () => _developers(context)),
      _AboutItem(Icons.refresh_rounded, 'إعادة تشغيل التطبيق', () => context.go('/splash')),
      _AboutItem(Icons.support_agent_rounded, 'للتواصل أو الإبلاغ عن مشكلة', () => _contact(context)),
      _AboutItem(Icons.ios_share_rounded, 'مشاركة التطبيق مع الآخرين', _share),
      _AboutItem(Icons.logout_rounded, 'خروج من التطبيق', () => SystemNavigator.pop()),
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
            padding: const EdgeInsets.all(20),
            child: Container(
              padding: const EdgeInsets.fromLTRB(12, 18, 12, 14),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: AppColors.border),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Image.asset('assets/images/befahm_header_logo.png', height: 40, fit: BoxFit.contain),
                  const SizedBox(height: 14),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 8),
                    decoration: BoxDecoration(color: AppColors.primary, borderRadius: BorderRadius.circular(20)),
                    child: const Text(
                      'حول التطبيق',
                      style: TextStyle(color: AppColors.background, fontWeight: FontWeight.bold, fontSize: 15),
                    ),
                  ),
                  const SizedBox(height: 14),
                  for (final it in items) _row(it),
                  const SizedBox(height: 8),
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
            ),
          ),
        ),
      ),
    );
  }

  Widget _row(_AboutItem it) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Material(
        color: AppColors.surfaceLight,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: it.onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
            child: Row(
              children: [
                Icon(it.icon, color: AppColors.primary, size: 28),
                const SizedBox(width: 14),
                Expanded(
                  child: Text(
                    it.title,
                    style: const TextStyle(color: AppColors.textPrimary, fontSize: 14, fontWeight: FontWeight.w600),
                  ),
                ),
                const Icon(Icons.chevron_left_rounded, color: AppColors.primary),
              ],
            ),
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
