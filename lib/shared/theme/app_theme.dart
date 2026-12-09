import 'package:flutter/material.dart';

import 'app_colors.dart';

class AppTheme {
  const AppTheme._();

  static const String _fontFamily = 'Inter';

  static ThemeData get light => _build(Brightness.light, AppColors.light);
  static ThemeData get dark => _build(Brightness.dark, AppColors.dark);

  static ThemeData _build(Brightness brightness, AppColors c) {
    final colorScheme = ColorScheme(
      brightness: brightness,
      primary: c.primary,
      onPrimary: c.onPrimary,
      secondary: c.secondary,
      onSecondary: c.onSecondary,
      surface: c.surface,
      onSurface: c.textPrimary,
      error: c.error,
      onError: Colors.white,
    );

    const buttonTextStyle = TextStyle(
      fontFamily: _fontFamily,
      fontSize: 14,
      fontWeight: FontWeight.w700,
    );
    const buttonPadding = EdgeInsets.symmetric(horizontal: 12, vertical: 10);
    const buttonMinimumSize = Size(0, 48);
    final buttonShape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(10),
    );

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      fontFamily: _fontFamily,
      // O espaçamento padrão do Material é pensado para a Roboto.
      typography: Typography.material2021(
        colorScheme: colorScheme,
        englishLike: Typography.englishLike2021.apply(letterSpacingFactor: 0),
      ),
      colorScheme: colorScheme,
      scaffoldBackgroundColor: c.background,
      dividerColor: c.border,
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          textStyle: buttonTextStyle,
          padding: buttonPadding,
          minimumSize: buttonMinimumSize,
          shape: buttonShape,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: c.textPrimary,
          side: BorderSide(color: c.textPrimary),
          textStyle: buttonTextStyle,
          padding: buttonPadding,
          minimumSize: buttonMinimumSize,
          shape: buttonShape,
        ),
      ),
      appBarTheme: AppBarThemeData(
        backgroundColor: c.appBar,
        foregroundColor: c.onAppBar,
        surfaceTintColor: Colors.transparent,
        shadowColor: c.primary,
        elevation: 6,
        scrolledUnderElevation: 6,
      ),
    );
  }
}
