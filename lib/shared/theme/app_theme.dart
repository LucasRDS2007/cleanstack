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

    OutlineInputBorder inputBorder(Color color, [double width = 1]) =>
        OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: color, width: width),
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
      // Assim a paleta também é interpolada na troca de tema.
      extensions: [c],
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
      inputDecorationTheme: InputDecorationThemeData(
        filled: true,
        fillColor: c.surface,
        hintStyle: TextStyle(color: c.textSecondary),
        errorStyle: TextStyle(color: c.error, fontWeight: FontWeight.w600),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 14,
        ),
        enabledBorder: inputBorder(c.border),
        focusedBorder: inputBorder(c.secondary, 1.5),
        errorBorder: inputBorder(c.error),
        focusedErrorBorder: inputBorder(c.error, 1.5),
        disabledBorder: inputBorder(c.border),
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
