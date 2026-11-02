import 'package:flutter/material.dart';

/// نظام الألوان المستوحى من التصميم المرفق:
/// خلفية كحلية داكنة فائقة النقاء (#0B0F19)، وعناصر (#151C2C)، مع لون فيروزي ساطع (#00E5B0).
class AppColors {
  // الخلفيات
  static const Color background = Color(0xFF0B0F19);
  static const Color surface = Color(0xFF141C2B);
  static const Color surfaceLight = Color(0xFF1C263A);
  static const Color surfaceModal = Color(0xFF161F30);

  // اللون الفيروزي المميز (مطابق للأيقونات والأزرار في الصورة)
  static const Color primaryTurquoise = Color(0xFF00E5B0);
  static const Color primaryTurquoiseHover = Color(0xFF00C799);
  static const Color primaryTurquoiseGlow = Color(0x3300E5B0);
  static const Color accentTeal = Color(0xFF00E5B0);

  // الألوان الثانوية
  static const Color accentAmber = Color(0xFFFFB703);
  static const Color accentRed = Color(0xFFFF4D4D);
  static const Color accentBlue = Color(0xFF3A86FF);

  // النصوص
  static const Color textWhite = Color(0xFFFFFFFF);
  static const Color textMuted = Color(0xFF8B9BB4);
  static const Color textSubtle = Color(0xFF5A6B85);

  // الحدود والظلال
  static const Color border = Color(0xFF222D42);
  static const Color borderTurquoise = Color(0x6600E5B0);
  static const Color bottomNavBackground = Color(0xFF0F1523);
}

class AppTheme {
  static ThemeData get darkTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      scaffoldBackgroundColor: AppColors.background,
      fontFamily: 'Cairo',
      colorScheme: const ColorScheme.dark(
        primary: AppColors.primaryTurquoise,
        surface: AppColors.surface,
        onSurface: AppColors.textWhite,
        onPrimary: Color(0xFF0B0F19),
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.background,
        elevation: 0,
        centerTitle: true,
        titleTextStyle: TextStyle(
          color: AppColors.textWhite,
          fontSize: 20,
          fontWeight: FontWeight.w900,
          fontFamily: 'Cairo',
        ),
      ),
      bottomNavigationBarTheme: const BottomNavigationBarThemeData(
        backgroundColor: AppColors.bottomNavBackground,
        selectedItemColor: AppColors.primaryTurquoise,
        unselectedItemColor: AppColors.textMuted,
        selectedLabelStyle: TextStyle(
          fontWeight: FontWeight.bold,
          fontSize: 12,
          fontFamily: 'Cairo',
        ),
        unselectedLabelStyle: TextStyle(
          fontSize: 11,
          fontFamily: 'Cairo',
        ),
        type: BottomNavigationBarType.fixed,
        elevation: 8,
      ),
    );
  }
}
