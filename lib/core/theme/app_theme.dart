import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// نظام الألوان الصارم المعتمد للتطبيق بنمط BeOut الداكن:
/// - الخلفية: #12141F لجميع الشاشات.
/// - الأسطح والبطاقات (Surface): #1B1E2E.
/// - اللون الرئيسي (Primary/Accent): #00E0B0 للأيقونة والنص النشط، الأزرار، العناصر المحددة، المؤشرات، والشعار.
/// - النص الأساسي والأيقونات غير النشطة: #FFFFFF.
/// - النص الثانوي: #9AA0B4.
/// - التنبيهات والأخطاء وشارة المباشر (Live): #FF3B3B فقط.
/// - يمنع إضافة أي لون آخر.
class AppColors {
  // الخلفيات لجميع الشاشات وشريط الحالة وشريط التنقل (#12141F)
  static const Color background = Color(0xFF131521);
  static const Color bottomNavBackground = Color(0xFF131521);

  // الأسطح والبطاقات والنوافذ المنبثقة (#1B1E2E)
  static const Color surface = Color(0xFF222530);
  static const Color surfaceLight = Color(0xFF222530);
  static const Color surfaceModal = Color(0xFF222530);
  static const Color border = Color(0xFF222530);

  // اللون الرئيسي واللكنة (الفيروزي الساطع #00E0B0)
  static const Color primary = Color(0xFF46D9BD);
  static const Color accent = Color(0xFF46D9BD);
  static const Color primaryTurquoise = Color(0xFF46D9BD);
  static const Color primaryTurquoiseHover = Color(0xFF46D9BD);
  static const Color primaryTurquoiseGlow = Color(0x3346D9BD);
  static const Color borderTurquoise = Color(0x6646D9BD);
  static const Color accentTeal = Color(0xFF46D9BD);
  static const Color accentAmber = Color(0xFF46D9BD);
  static const Color accentBlue = Color(0xFF46D9BD);

  // النصوص والأيقونات (#FFFFFF و #9AA0B4)
  static const Color textPrimary = Color(0xFFFFFFFF);
  static const Color textWhite = Color(0xFFFFFFFF);
  static const Color iconInactive = Color(0xFFFFFFFF);
  static const Color textSecondary = Color(0xFF9AA0B4);
  static const Color textMuted = Color(0xFF9AA0B4);
  static const Color textSubtle = Color(0xFF9AA0B4);

  // التنبيهات والأخطاء وشارة المباشر (Live) فقط (#FF3B3B)
  static const Color alert = Color(0xFFFF3B3B);
  static const Color accentRed = Color(0xFFFF3B3B);
  static const Color liveBadge = Color(0xFFFF3B3B);

  // لون شفاف للمؤشرات النشطة بدون خلفية بيضاوية
  static const Color transparent = Color(0x00000000);
}

/// أبعاد وشبكة التباعد المعتمدة (8dp Grid & Geometry)
class AppDimens {
  // شبكة التباعد الأساسية
  static const double spacing8 = 8.0;
  static const double spacing16 = 16.0;
  static const double spacing24 = 24.0;
  static const double spacing32 = 32.0;

  // نصف القطر (Corner Radii)
  static const double radiusInput = 16.0;
  static const double radiusCard = 20.0;
  static const double radiusButton = 20.0;
  static const double radiusDialog = 20.0;

  // الظلال والارتفاعات (Elevation = 0 دائماً)
  static const double elevationNone = 0.0;

  // مساحة اللمس الأدنى
  static const double minTouchTarget = 48.0;

  // شريط التنقل السفلي
  static const double bottomNavHeight = 70.0;
  static const double bottomNavIconSize = 30.0;

  // أحجام الأيقونات
  static const double iconSize = 24.0;
  static const double iconSizeLarge = 28.0;
}

/// أنماط النصوص الثابتة (Typography)
/// - العربية: Tajawal (أو Cairo كبديل) - Bold للعناوين و Medium للنصوص.
/// - اللاتينية: Poppins - Bold للعناوين و Medium للنصوص.
/// - لا تستخدم أوزاناً رفيعة (Thin/Light/Regular) إطلاقاً.
class AppTypography {
  static const String fontArabic = 'Tajawal';
  static const String fontArabicFallback = 'Tajawal';
  static const String fontLatin = 'Gilroy';

  // Title: Bold 20sp
  static const TextStyle title = TextStyle(
    fontFamily: fontArabicFallback,
    fontSize: 20.0,
    fontWeight: FontWeight.w700,
    color: AppColors.textPrimary,
    letterSpacing: -0.2,
    height: 1.3,
  );

  // Subtitle: Bold 16sp
  static const TextStyle subtitle = TextStyle(
    fontFamily: fontArabicFallback,
    fontSize: 16.0,
    fontWeight: FontWeight.w700,
    color: AppColors.textPrimary,
    letterSpacing: -0.1,
    height: 1.3,
  );

  // Body: Medium 14sp
  static const TextStyle body = TextStyle(
    fontFamily: fontArabicFallback,
    fontSize: 14.0,
    fontWeight: FontWeight.w500,
    color: AppColors.textPrimary,
    height: 1.4,
  );

  // Caption: Medium 12sp بلون النص الثانوي #9AA0B4
  static const TextStyle caption = TextStyle(
    fontFamily: fontArabicFallback,
    fontSize: 12.0,
    fontWeight: FontWeight.w500,
    color: AppColors.textSecondary,
    height: 1.3,
  );

  // Button: Bold 16sp
  static const TextStyle button = TextStyle(
    fontFamily: fontArabicFallback,
    fontSize: 16.0,
    fontWeight: FontWeight.w700,
    color: AppColors.background,
    height: 1.2,
  );

  // NavLabel: Bold 12sp
  static const TextStyle navLabel = TextStyle(
    fontFamily: fontArabicFallback,
    fontSize: 12.0,
    fontWeight: FontWeight.w700,
    height: 1.2,
  );
}

/// ويدجت الحالة الفارغة المعتمدة: سطر عربي ثم سطر إنجليزي تحته بنفس الوزن والحجم
class AppEmptyState extends StatelessWidget {
  final String textArabic;
  final String textEnglish;
  final Widget? icon;

  const AppEmptyState({
    super.key,
    required this.textArabic,
    required this.textEnglish,
    this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppDimens.spacing24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            if (icon != null) ...[
              icon!,
              const SizedBox(height: AppDimens.spacing16),
            ],
            Text(
              textArabic,
              style: AppTypography.subtitle,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppDimens.spacing8),
            Text(
              textEnglish,
              style: AppTypography.subtitle.copyWith(
                fontFamily: AppTypography.fontLatin,
                color: AppColors.textSecondary,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

/// أيقونة القائمة العلوية المميزة: ثلاث خطوط خضراء أفقية مستديرة #00E0B0
class BeOutMenuIcon extends StatelessWidget {
  final VoidCallback? onTap;

  const BeOutMenuIcon({super.key, this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        width: AppDimens.minTouchTarget,
        height: AppDimens.minTouchTarget,
        alignment: Alignment.center,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 22,
              height: 3,
              decoration: BoxDecoration(
                color: AppColors.primary,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 4),
            Container(
              width: 16,
              height: 3,
              decoration: BoxDecoration(
                color: AppColors.primary,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 4),
            Container(
              width: 22,
              height: 3,
              decoration: BoxDecoration(
                color: AppColors.primary,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// الشريط العلوي Top Bar المعتمد:
/// - زر القائمة (ثلاث خطوط خضراء أفقية مستديرة) على البداية (Start)
/// - الشعار الأبيض في الوسط (Center)
/// - زر التحديث الأبيض على النهاية (End)
/// - بدون ظل (Elevation = 0) وبنفس لون الخلفية #12141F
class BeOutTopAppBar extends StatelessWidget implements PreferredSizeWidget {
  final VoidCallback? onMenuTap;
  final VoidCallback? onRefreshTap;
  final Widget? centerWidget;

  const BeOutTopAppBar({
    super.key,
    this.onMenuTap,
    this.onRefreshTap,
    this.centerWidget,
  });

  @override
  Size get preferredSize => const Size.fromHeight(45.0);

  @override
  Widget build(BuildContext context) {
    return AppBar(
      backgroundColor: AppColors.background,
      elevation: AppDimens.elevationNone,
      scrolledUnderElevation: AppDimens.elevationNone,
      centerTitle: true,
      leading: BeOutMenuIcon(onTap: onMenuTap),
      title: centerWidget ??
          RichText(
            textAlign: TextAlign.center,
            text: const TextSpan(
              style: TextStyle(
                fontFamily: AppTypography.fontLatin,
                fontSize: 18.0,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
              children: [
                TextSpan(
                  text: 'English ',
                  style: TextStyle(color: AppColors.primary),
                ),
                TextSpan(
                  text: 'Journey 60',
                  style: TextStyle(color: AppColors.textPrimary),
                ),
              ],
            ),
          ),
      actions: [
        IconButton(
          icon: const Icon(
            Icons.refresh_rounded,
            color: AppColors.textPrimary,
            size: AppDimens.iconSize,
          ),
          onPressed: onRefreshTap,
          tooltip: 'تحديث',
        ),
      ],
    );
  }
}

/// شريط الصفحات الداخلية: نفس هوية BeOut مع زر رجوع اختياري.
/// يُستخدم في الدروس والاختبارات والإعدادات والمصادقة حتى لا تختلف الواجهات.
class BeOutSubPageAppBar extends StatelessWidget implements PreferredSizeWidget {
  final Widget? leading;
  final Widget? title;
  final List<Widget>? actions;

  const BeOutSubPageAppBar({
    super.key,
    this.leading,
    this.title,
    this.actions,
  });

  @override
  Size get preferredSize => const Size.fromHeight(45.0);

  @override
  Widget build(BuildContext context) {
    return AppBar(
      toolbarHeight: 45.0,
      backgroundColor: AppColors.background,
      elevation: AppDimens.elevationNone,
      scrolledUnderElevation: AppDimens.elevationNone,
      centerTitle: true,
      leading: leading,
      title: title,
      actions: actions,
    );
  }
}

/// إعداد الثيم الشامل Material3 والتطبيق الصارم للتصميم المعتمد
class AppTheme {
  static ThemeData get darkTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      scaffoldBackgroundColor: AppColors.background,
      canvasColor: AppColors.background,
      cardColor: AppColors.surface,
      dialogBackgroundColor: AppColors.surface,

      // ألوان النظام
      colorScheme: const ColorScheme.dark(
        primary: AppColors.primary,
        onPrimary: AppColors.background,
        secondary: AppColors.accent,
        onSecondary: AppColors.background,
        surface: AppColors.surface,
        onSurface: AppColors.textPrimary,
        error: AppColors.alert,
        onError: AppColors.textPrimary,
      ),

      // إعداد شريط الحالة والنظام
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.background,
        toolbarHeight: 45.0,
        elevation: AppDimens.elevationNone,
        scrolledUnderElevation: AppDimens.elevationNone,
        centerTitle: true,
        iconTheme: IconThemeData(
          color: AppColors.textPrimary,
          size: AppDimens.iconSize,
        ),
        titleTextStyle: TextStyle(
          fontFamily: AppTypography.fontLatin,
          fontSize: 16.0,
          fontWeight: FontWeight.w700,
          color: AppColors.textPrimary,
        ),
        systemOverlayStyle: SystemUiOverlayStyle(
          statusBarColor: AppColors.background,
          statusBarIconBrightness: Brightness.light,
          statusBarBrightness: Brightness.dark,
          systemNavigationBarColor: AppColors.background,
          systemNavigationBarIconBrightness: Brightness.light,
        ),
      ),

      // شريط التنقل السفلي المعتمد (ارتفاع 72dp، مؤشر شفاف، أيقونات 28dp، ألوان محددة)
      bottomNavigationBarTheme: const BottomNavigationBarThemeData(
        backgroundColor: AppColors.background,
        elevation: AppDimens.elevationNone,
        selectedItemColor: AppColors.primary,
        unselectedItemColor: AppColors.iconInactive,
        selectedIconTheme: IconThemeData(
          color: AppColors.primary,
          size: AppDimens.bottomNavIconSize,
        ),
        unselectedIconTheme: IconThemeData(
          color: AppColors.iconInactive,
          size: AppDimens.bottomNavIconSize,
        ),
        selectedLabelStyle: TextStyle(
          fontFamily: AppTypography.fontArabicFallback,
          fontWeight: FontWeight.w700,
          fontSize: 12.0,
          color: AppColors.primary,
        ),
        unselectedLabelStyle: TextStyle(
          fontFamily: AppTypography.fontArabicFallback,
          fontWeight: FontWeight.w500,
          fontSize: 12.0,
          color: AppColors.iconInactive,
        ),
        type: BottomNavigationBarType.fixed,
      ),

      // إعدادات شريط التنقل الحديث NavigationBar (Navigation Bar Material 3)
      navigationBarTheme: NavigationBarThemeData(
        height: AppDimens.bottomNavHeight,
        backgroundColor: AppColors.background,
        elevation: AppDimens.elevationNone,
        indicatorColor: AppColors.transparent, // شفاف تماماً لإلغاء pill background
        iconTheme: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return const IconThemeData(
              color: AppColors.primary,
              size: AppDimens.bottomNavIconSize,
            );
          }
          return const IconThemeData(
            color: AppColors.iconInactive,
            size: AppDimens.bottomNavIconSize,
          );
        }),
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return const TextStyle(
              fontFamily: AppTypography.fontArabicFallback,
              fontWeight: FontWeight.w700,
              fontSize: 12.0,
              color: AppColors.primary,
            );
          }
          return const TextStyle(
            fontFamily: AppTypography.fontArabicFallback,
            fontWeight: FontWeight.w500,
            fontSize: 12.0,
            color: AppColors.iconInactive,
          );
        }),
      ),

      // البطاقات: نصف قطر 20dp، بدون ظل، خلفية #1B1E2E
      cardTheme: CardTheme(
        color: AppColors.surface,
        elevation: AppDimens.elevationNone,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppDimens.radiusCard),
        ),
      ),

      // الأزرار الرئيسية: نصف قطر 20dp، ارتفاع 48dp على الأقل، بدون ظل
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primary,
          foregroundColor: AppColors.background,
          elevation: AppDimens.elevationNone,
          minimumSize: const Size.fromHeight(AppDimens.minTouchTarget),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppDimens.radiusButton),
          ),
          textStyle: AppTypography.button,
          padding: const EdgeInsets.symmetric(
            horizontal: AppDimens.spacing24,
            vertical: AppDimens.spacing16,
          ),
        ),
      ),

      // حقول الإدخال: نصف قطر 16dp، خلفية #1B1E2E، نصوص بيضاء وثانوية
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.surface,
        hintStyle: AppTypography.caption,
        labelStyle: AppTypography.body,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppDimens.spacing16,
          vertical: AppDimens.spacing16,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppDimens.radiusInput),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppDimens.radiusInput),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppDimens.radiusInput),
          borderSide: const BorderSide(color: AppColors.primary, width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppDimens.radiusInput),
          borderSide: const BorderSide(color: AppColors.alert, width: 1.5),
        ),
      ),

      // النوافذ المنبثقة: نصف قطر 20dp، خلفية #1B1E2E، بدون ظل
      dialogTheme: DialogTheme(
        backgroundColor: AppColors.surface,
        elevation: AppDimens.elevationNone,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppDimens.radiusDialog),
        ),
        titleTextStyle: AppTypography.title,
        contentTextStyle: AppTypography.body,
      ),

      // الأنماط النصية العامة
      textTheme: const TextTheme(
        headlineMedium: AppTypography.title,
        titleMedium: AppTypography.subtitle,
        bodyMedium: AppTypography.body,
        bodySmall: AppTypography.caption,
        labelLarge: AppTypography.button,
        labelSmall: AppTypography.navLabel,
      ),
    );
  }
}
