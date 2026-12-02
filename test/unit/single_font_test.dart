import 'package:flutter_test/flutter_test.dart';
import 'package:english_journey_60/core/theme/app_theme.dart';

void main() {
  test('one font for Arabic and Latin across the theme', () {
    expect(AppTypography.fontLatin, AppTypography.fontArabic);
    final theme = AppTheme.darkTheme;
    expect(theme.textTheme.bodyLarge?.fontFamily, AppTypography.fontArabic);
    expect(theme.textTheme.labelLarge?.fontFamily, AppTypography.fontArabic);
    expect(theme.textTheme.titleLarge?.fontFamily, AppTypography.fontArabic);
  });
}
