import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/theme/app_theme.dart';
import '../providers/onboarding_provider.dart';

/// شاشة البداية (~2 ثانية): الشعار يظهر تدريجياً، وفي الأسفل شعار الشركة
/// وأعمدة التحميل كمجموعة واحدة. أثناء ذلك نحمّل الاختيارات المحفوظة للمستخدم،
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
      body: SplashLayout(fade: _fade, bars: _bars),
    );
  }
}

/// هندسة السبلاش وحدها، مفصولة على قصد باش تتصوّر فالاختبارات بنفس الأرقام
/// اللي كتخدم بيها الشاشة الحقيقية.
///
/// - شعار BeFahm: 33% من عرض الشاشة، فالوسط أفقياً، ومركزه فـ45% من الارتفاع.
/// - شعار novaPro: 25% من العرض، تحته مباشرة أعمدة التحميل بفراغ 12dp،
///   والمجموعة كاملة كتوقف على 5% من أسفل الشاشة (فوق منطقة الإيماءة).
///   بهادشي مركز novaPro كيوصل ~90% من الارتفاع: إلا حطّينا مركزه هو فـ95%
///   الأعمدة اللي تحته كتخرج على الشاشة.
class SplashLayout extends StatelessWidget {
  const SplashLayout({super.key, required this.fade, required this.bars});

  final Animation<double> fade;
  final Animation<double> bars;

  static const double wordmarkWidthFactor = 0.33;
  static const double wordmarkCentreFactor = 0.45;
  static const double novaproWidthFactor = 0.25;
  static const double groupBottomMarginFactor = 0.05;
  static const double groupGap = 12;

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final curved = CurvedAnimation(parent: fade, curve: Curves.easeOut);

    return Stack(
      children: [
        Align(
          alignment: Alignment(0, wordmarkCentreFactor * 2 - 1),
          child: FadeTransition(
            opacity: curved,
            child: Image.asset(
              'assets/images/befahm_header_logo.png',
              width: size.width * wordmarkWidthFactor,
              fit: BoxFit.contain,
            ),
          ),
        ),
        Align(
          alignment: Alignment.bottomCenter,
          child: Padding(
            padding: EdgeInsets.only(bottom: size.height * groupBottomMarginFactor),
            child: FadeTransition(
              opacity: curved,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Image.asset(
                    'assets/images/novapro_logo.png',
                    width: size.width * novaproWidthFactor,
                    fit: BoxFit.contain,
                  ),
                  const SizedBox(height: groupGap),
                  LoadingBars(controller: bars),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class LoadingBars extends StatelessWidget {
  final Animation<double> controller;
  const LoadingBars({super.key, required this.controller});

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
