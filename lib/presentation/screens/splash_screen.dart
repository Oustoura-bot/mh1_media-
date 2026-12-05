import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/theme/app_theme.dart';
import '../providers/onboarding_provider.dart';

/// شاشة البداية (~2 ثانية): الشعار يظهر تدريجياً في المنتصف على الخلفية الكحلية،
/// وفي الأسفل أعمدة تحميل متحركة. أثناء ذلك نحمّل الاختيارات المحفوظة للمستخدم،
/// ثم ننتقل إلى '/' حيث يطبّق الموجّه القواعد (تخطي التهيئة إن كانت مكتملة).
class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen> with TickerProviderStateMixin {
  late final AnimationController _fade;
  late final AnimationController _bars;

  @override
  void initState() {
    super.initState();
    _fade = AnimationController(vsync: this, duration: const Duration(milliseconds: 1000))..forward();
    _bars = AnimationController(vsync: this, duration: const Duration(milliseconds: 900))..repeat();

    final loaded = ref.read(onboardingProvider.notifier).load();
    final minWait = Future<void>.delayed(const Duration(milliseconds: 2000));
    Future.wait([loaded, minWait]).then((_) {
      if (mounted) context.go('/');
    });
  }

  @override
  void dispose() {
    _fade.dispose();
    _bars.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: Center(
                child: FadeTransition(
                  opacity: CurvedAnimation(parent: _fade, curve: Curves.easeOut),
                  child: Image.asset(
                    'assets/images/befahm_header_logo.png',
                    width: MediaQuery.of(context).size.width * 0.6,
                    fit: BoxFit.contain,
                  ),
                ),
              ),
            ),
            // شعار الشركة أسفل الشاشة (في السبلاش فقط)
            FadeTransition(
              opacity: CurvedAnimation(parent: _fade, curve: Curves.easeOut),
              child: Image.asset(
                'assets/images/novapro_logo.png',
                height: 40,
                fit: BoxFit.contain,
              ),
            ),
            const SizedBox(height: 40),
            _LoadingBars(controller: _bars),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }
}

class _LoadingBars extends StatelessWidget {
  final Animation<double> controller;
  const _LoadingBars({required this.controller});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: controller,
      builder: (context, _) {
        return SizedBox(
          height: 26,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              for (var i = 0; i < 5; i++)
                Container(
                  width: 4,
                  height: 8 + 18 * (0.5 + 0.5 * math.sin(2 * math.pi * (controller.value + i * 0.18))),
                  margin: const EdgeInsets.symmetric(horizontal: 2),
                  decoration: BoxDecoration(
                    color: AppColors.primary,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}
