import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../core/theme/app_theme.dart';
import '../widgets/custom_modal_dialog.dart';

class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(22, 18, 22, 28),
          children: [
            Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
              _brand(),
              Container(padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7), decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(12)), child: const Row(children: [Icon(Icons.wifi_off_rounded, color: AppColors.primary, size: 15), SizedBox(width: 5), Text('Offline', style: TextStyle(color: AppColors.primary, fontSize: 11, fontWeight: FontWeight.bold))])),
            ]),
            const SizedBox(height: 34),
            Container(
              height: 250,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(borderRadius: BorderRadius.circular(28), gradient: const LinearGradient(colors: [Color(0xFF1C2734), Color(0xFF1B1E2E)], begin: Alignment.topRight, end: Alignment.bottomLeft), border: Border.all(color: AppColors.border)),
              child: Stack(children: [
                Positioned(left: -15, bottom: -24, child: Icon(Icons.auto_stories_rounded, size: 180, color: AppColors.primary.withOpacity(.08))),
                Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisAlignment: MainAxisAlignment.end, children: [
                  Container(width: 52, height: 52, decoration: BoxDecoration(color: AppColors.primary.withOpacity(.15), borderRadius: BorderRadius.circular(17)), child: const Icon(Icons.travel_explore_rounded, color: AppColors.primary, size: 28)),
                  const SizedBox(height: 20),
                  const Text('رحلتك الإنجليزية،\nبطريقتك أنت', style: TextStyle(color: AppColors.textPrimary, fontSize: 27, fontWeight: FontWeight.w900, height: 1.15)),
                  const SizedBox(height: 7),
                  const Text('Learn English through the things you love.', style: TextStyle(color: AppColors.textSecondary, fontSize: 12, fontFamily: AppTypography.fontLatin)),
                ]),
              ]),
            ),
            const SizedBox(height: 24),
            const Text('ابدأ بخيار يناسبك', style: AppTypography.subtitle),
            const SizedBox(height: 5),
            const Text('Start with an account or explore as a guest', style: AppTypography.caption),
            const SizedBox(height: 14),
            SizedBox(height: 54, child: ElevatedButton.icon(onPressed: () => context.push('/register'), icon: const Icon(Icons.person_add_alt_1_rounded), label: const Text('إنشاء حساب محلي'))),
            const SizedBox(height: 10),
            SizedBox(height: 52, child: OutlinedButton.icon(onPressed: () => context.push('/login'), icon: const Icon(Icons.login_rounded), label: const Text('تسجيل الدخول'))),
            const SizedBox(height: 10),
            TextButton.icon(onPressed: () => context.push('/duration'), icon: const Icon(Icons.explore_outlined, size: 19), label: const Text('المتابعة كضيف')),
            const SizedBox(height: 16),
            InkWell(onTap: () => _showOfflineNoticeModal(context), borderRadius: BorderRadius.circular(15), child: Container(padding: const EdgeInsets.all(13), decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(15)), child: const Row(children: [Icon(Icons.verified_user_outlined, color: AppColors.primary, size: 18), SizedBox(width: 9), Expanded(child: Text('بياناتك تبقى على جهازك، والتعلم الأساسي يعمل دون إنترنت.', style: AppTypography.caption))]))),
          ],
        ),
      ),
    );
  }

  Widget _brand() => const Row(children: [Icon(Icons.auto_awesome_rounded, color: AppColors.primary, size: 22), SizedBox(width: 8), Text('English Journey 60', style: TextStyle(color: AppColors.textPrimary, fontSize: 17, fontWeight: FontWeight.w900))]);

  void _showOfflineNoticeModal(BuildContext context) {
    showDialog(context: context, builder: (ctx) => CustomModalDialog(title: 'تعلم دون إنترنت', description: 'الدروس والمفردات والاختبارات الأساسية تعمل محلياً على جهازك، ولا تحتاج إلى اتصال مستمر بالإنترنت.', primaryButtonText: 'فهمت', onPrimaryPressed: () => Navigator.of(ctx).pop()));
  }
}
