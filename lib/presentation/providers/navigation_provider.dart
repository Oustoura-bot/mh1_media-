import 'package:flutter_riverpod/flutter_riverpod.dart';

/// تبويبات الشريط السفلي الرئيسية (مطابقة لتصميم الصورة مع تكييفها للتطبيق التعليمي)
enum MainTab {
  plan,        // مباريات / الخطة اليومية
  lessons,     // قنوات / الدروس والوحدات
  review,      // مراجعة لايتنر
  tutor,       // AI Tutor
  stats,       // الإحصائيات والتقدم
}

final activeTabProvider = StateProvider<MainTab>((ref) => MainTab.plan);

/// مسار الشاشة الحالية في التدفق الأولي (Onboarding Flow)
enum OnboardingStep {
  welcome,
  duration,
  dailyTime,
  goal,
  hobbies,
  placementTestIntro,
  mainApp,
}

final onboardingStepProvider = StateProvider<OnboardingStep>((ref) => OnboardingStep.welcome);
