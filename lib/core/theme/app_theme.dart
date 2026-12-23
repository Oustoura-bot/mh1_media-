import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// نظام الألوان المعتمد للتطبيق بالوضع الداكن الاحترافي:
/// - الخلفية: #131521 لجميع الشاشات وشريط التنقل.
/// - الأسطح والبطاقات (Surface): #222530.
/// - اللون الرئيسي (Primary/Accent): #F89808 للأيقونة والنص النشط، الأزرار، العناصر المحددة، والمؤشرات.
/// - النص الأساسي والأيقونات غير النشطة: #FFFFFF.
/// - النص الثانوي: #9AA0B4.
/// - التنبيهات والأخطاء: #FF3B3B فقط.
class AppColors {
  // الخلفيات لجميع الشاشات وشريط الحالة وشريط التنقل (#131521)
  static const Color background = Color(0xFF131521);
  static const Color bottomNavBackground = Color(0xFF131521);

  // الأسطح والبطاقات والنوافذ المنبثقة (#222530)
  static const Color surface = Color(0xFF222530);
  static const Color surfaceLight = Color(0xFF2A2E3B);
  static const Color surfaceModal = Color(0xFF222530);
  static const Color border = Color(0xFF2E3342);

  // اللون الرئيسي واللكنة (#F89808)
  static const Color primary = Color(0xFFF89808);
  static const Color accent = Color(0xFFF89808);
  static const Color primaryTurquoise = Color(0xFFF89808);
  static const Color primaryTurquoiseHover = Color(0xFFE08A00);
  static const Color primaryTurquoiseGlow = Color(0x28F89808);
  static const Color borderTurquoise = Color(0x66F89808);
  static const Color accentTeal = Color(0xFFF89808);
  static const Color accentAmber = Color(0xFFFFB020);
  static const Color accentBlue = Color(0xFFF89808);

  // النصوص والأيقونات (#FFFFFF و #9AA0B4)
  static const Color textPrimary = Color(0xFFFFFFFF);
  static const Color textWhite = Color(0xFFFFFFFF);
  static const Color iconInactive = Color(0xFFFFFFFF);
  static const Color textSecondary = Color(0xFF9AA0B4);
  static const Color textMuted = Color(0xFF9AA0B4);
  static const Color textSubtle = Color(0xFF9AA0B4);

  // التنبيهات والأخطاء (#FF3B3B)
  static const Color alert = Color(0xFFFF3B3B);
  static const Color error = Color(0xFFFF3B3B);
  static const Color accentRed = Color(0xFFFF3B3B);
  static const Color liveBadge = Color(0xFFFF3B3B);

  // خط رقيق للفواصل وحدود الكروت (اتجاه B)
  static const Color hairline = Color(0x14FFFFFF);

  // خلفية شرائح صغيرة بلون orange شفاف
  static const Color primaryGlow = Color(0x1AF89808);

  // لون شفاف للمؤشرات النشطة بدون خلفية بيضاوية
  static const Color transparent = Color(0x00000000);

  // ورقة الشهادة: خلفية فاتحة بحال المرجع + حبر كحلي.
  static const Color certificatePaper = Color(0xFFFDFCF8);
  static const Color certificateInk = Color(0xFF0E1B2C);
  static const Color certificateInkSoft = Color(0xFF5F6672);
}

/// أبعاد وشبكة التباعد المعتمدة (8dp Grid & Geometry)
class AppDimens {
  static const double spacing8 = 8.0;
  static const double spacing16 = 16.0;
  static const double spacing24 = 24.0;
  static const double spacing32 = 32.0;

  // نصف القطر (Corner Radii: 16-20dp)
  static const double radiusInput = 16.0;
  static const double radiusCard = 20.0;
  static const double radiusButton = 16.0;
  static const double radiusChip = 999.0;
  static const double radiusDialog = 20.0;

  // الظلال والارتفاعات (Elevation = 0 دائماً)
  static const double elevationNone = 0.0;

  // مساحة اللمس الأدنى
  static const double minTouchTarget = 48.0;

  // شريط التنقل العلوي والسفلي
  static const double topBarHeight = 52.0;
  static const double bottomNavHeight = 70.0;
  static const double bottomNavIconSize = 24.0;

  // أحجام الأيقونات
  static const double iconSize = 24.0;
  static const double iconSizeLarge = 28.0;
}

/// أنماط النصوص الثابتة (Typography)
/// خط واحد للتطبيق كاملاً: Tajawal (يدعم العربية واللاتينية)
class AppTypography {
  static const String fontArabic = 'Cairo';
  static const String fontArabicFallback = 'Cairo';
  /// نفس الخط للاتينية لضمان تناسق الشعار والأزرار والمحادثة
  static const String fontLatin = fontArabic;
  /// خط بديل للنطق الصوتي IPA فقط: Tajawal لا يحتوي رموز IPA
  static const String fontIpa = 'NotoSansIPA';

  // Title: Bold 20sp
  static const TextStyle title = TextStyle(
    fontFamily: fontArabic,
    fontSize: 24.0,
    fontWeight: FontWeight.w700,
    color: AppColors.textPrimary,
    letterSpacing: 0,
    height: 1.35,
  );

  // Subtitle: Bold 16sp
  static const TextStyle subtitle = TextStyle(
    fontFamily: fontArabic,
    fontSize: 17.0,
    fontWeight: FontWeight.w600,
    color: AppColors.textPrimary,
    letterSpacing: 0,
    height: 1.4,
  );

  // Body: Medium 14sp
  static const TextStyle body = TextStyle(
    fontFamily: fontArabic,
    fontSize: 14.5,
    fontWeight: FontWeight.w500,
    color: AppColors.textPrimary,
    height: 1.55,
  );

  // Caption: Medium 12sp
  static const TextStyle caption = TextStyle(
    fontFamily: fontArabic,
    fontSize: 11.5,
    fontWeight: FontWeight.w500,
    color: AppColors.textSecondary,
    letterSpacing: 0.2,
    height: 1.45,
  );

  // Button: Bold 16sp
  static const TextStyle button = TextStyle(
    fontFamily: fontArabic,
    fontSize: 15.0,
    fontWeight: FontWeight.w700,
    color: AppColors.background,
    height: 1.2,
  );

  /// نص النطق: عادةً حروف عربية، ولكن إلا كان IPA خام كايتستعمل خط
  /// NotoSansIPA كخط بديل باش رموز /ɡ ʊ ˈ ɔː ŋ ə/ ما يبانوش مربعات.
  static const List<String> pronunciationFallback = <String>[fontIpa];

  static const TextStyle pronunciation = TextStyle(
    fontFamily: fontArabic,
    fontFamilyFallback: pronunciationFallback,
    fontSize: 13,
    color: AppColors.textSecondary,
  );

  // NavLabel: Bold 12sp
  static const TextStyle navLabel = TextStyle(
    fontFamily: fontArabic,
    fontSize: 11.5,
    fontWeight: FontWeight.w700,
    height: 1.2,
  );
}

/// ويدجت الحالة الفارغة المعتمدة: سطر عربي ثم سطر إنجليزي تحته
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
              style: AppTypography.caption.copyWith(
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

/// أيقونة القائمة العلوية المميزة: ثلاث خطوط أفقية مستديرة #F89808
class AppMenuIcon extends StatelessWidget {
  final VoidCallback? onTap;

  const AppMenuIcon({super.key, this.onTap});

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

/// شريط الصفحات الداخلية الموحد بأسلوب BeOut.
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
  Size get preferredSize => const Size.fromHeight(AppDimens.topBarHeight);

  @override
  Widget build(BuildContext context) {
    return AppBar(
      toolbarHeight: AppDimens.topBarHeight,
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

/// إعداد الثيم الشامل Material 3 للتطبيق الداكن
class AppTheme {
  static const String fontFamilyAr = AppTypography.fontArabic;
  static const String fontFamilyEn = AppTypography.fontLatin;

  static ThemeData get darkTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      fontFamily: AppTypography.fontArabic,
      // Cairo ما فيهش رموز IPA: NotoSansIPA كيتستعمل غير ملي كينقص الحرف.
      fontFamilyFallback: const <String>[AppTypography.fontIpa],
      scaffoldBackgroundColor: AppColors.background,
      canvasColor: AppColors.background,
      cardColor: AppColors.surface,
      dialogBackgroundColor: AppColors.surface,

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

      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.background,
        elevation: AppDimens.elevationNone,
        scrolledUnderElevation: AppDimens.elevationNone,
        centerTitle: true,
        toolbarHeight: AppDimens.topBarHeight,
        iconTheme: IconThemeData(
          color: AppColors.textPrimary,
          size: AppDimens.iconSize,
        ),
        titleTextStyle: AppTypography.title,
        systemOverlayStyle: SystemUiOverlayStyle(
          statusBarColor: AppColors.background,
          statusBarIconBrightness: Brightness.light,
          statusBarBrightness: Brightness.dark,
          systemNavigationBarColor: AppColors.background,
          systemNavigationBarIconBrightness: Brightness.light,
        ),
      ),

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
          fontFamily: AppTypography.fontArabic,
          fontWeight: FontWeight.w700,
          fontSize: 12.0,
          color: AppColors.primary,
        ),
        unselectedLabelStyle: TextStyle(
          fontFamily: AppTypography.fontArabic,
          fontWeight: FontWeight.w500,
          fontSize: 12.0,
          color: AppColors.iconInactive,
        ),
        type: BottomNavigationBarType.fixed,
      ),

      navigationBarTheme: NavigationBarThemeData(
        height: AppDimens.bottomNavHeight,
        backgroundColor: AppColors.background,
        elevation: AppDimens.elevationNone,
        indicatorColor: AppColors.transparent,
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
              fontFamily: AppTypography.fontArabic,
              fontWeight: FontWeight.w700,
              fontSize: 12.0,
              color: AppColors.primary,
            );
          }
          return const TextStyle(
            fontFamily: AppTypography.fontArabic,
            fontWeight: FontWeight.w500,
            fontSize: 12.0,
            color: AppColors.iconInactive,
          );
        }),
      ),

      cardTheme: CardTheme(
        color: AppColors.surface,
        elevation: AppDimens.elevationNone,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppDimens.radiusCard),
          side: const BorderSide(color: AppColors.hairline),
        ),
      ),

      // فواصل رقيقة بلون شفاف: تفصل بلا ما تبان خطوط قوية.
      dividerTheme: const DividerThemeData(
        color: AppColors.hairline,
        thickness: 1,
        space: 1,
      ),

      // شرائح صغيرة مدورة (المستوى، المدة، الحالة).
      chipTheme: ChipThemeData(
        backgroundColor: AppColors.primaryGlow,
        selectedColor: AppColors.primaryGlow,
        labelStyle: AppTypography.caption.copyWith(
          color: AppColors.primary,
          fontWeight: FontWeight.w600,
        ),
        side: BorderSide.none,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppDimens.radiusChip),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      ),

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
            vertical: 12.0,
          ),
        ),
      ),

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
          borderSide: const BorderSide(color: AppColors.border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppDimens.radiusInput),
          borderSide: const BorderSide(color: AppColors.border),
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

      dialogTheme: DialogTheme(
        backgroundColor: AppColors.surface,
        elevation: AppDimens.elevationNone,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppDimens.radiusDialog),
        ),
        titleTextStyle: AppTypography.title,
        contentTextStyle: AppTypography.body,
      ),

      textTheme: const TextTheme(
        headlineMedium: AppTypography.title,
        titleMedium: AppTypography.subtitle,
        bodyMedium: AppTypography.body,
        bodySmall: AppTypography.caption,
        labelLarge: AppTypography.button,
        labelSmall: AppTypography.navLabel,
      ).apply(fontFamily: AppTypography.fontArabic),
    );
  }
}
