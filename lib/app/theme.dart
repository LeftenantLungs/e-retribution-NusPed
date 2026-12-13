import 'package:flutter/material.dart';

class AppColors {
  AppColors._();
  static const black = Color(0xFF111111);
  static const darkGrey = Color(0xFF2B2B2B);
  static const midGrey = Color(0xFF757575);
  static const lightGrey = Color(0xFFE0E0E0);
  static const surface = Color(0xFFF5F5F5);
  static const white = Color(0xFFFFFFFF);
}

/// Spacing scale (multiples of 4).
class Sp {
  Sp._();
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 24;
  static const double xxl = 32;
}

class AppTheme {
  AppTheme._();

  static const double radius = 16;

  static ThemeData get light {
    const scheme = ColorScheme.light(
      primary: AppColors.darkGrey,
      onPrimary: AppColors.white,
      secondary: AppColors.midGrey,
      onSecondary: AppColors.white,
      surface: AppColors.white,
      onSurface: AppColors.black,
      outline: AppColors.lightGrey,
      error: AppColors.black,
      onError: AppColors.white,
    );
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(radius),
    );
    OutlineInputBorder border(Color c) => OutlineInputBorder(
          borderRadius: BorderRadius.circular(radius),
          borderSide: BorderSide(color: c),
        );

    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: AppColors.surface,
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.surface,
        foregroundColor: AppColors.black,
        elevation: 0,
        scrolledUnderElevation: 0,
      ),
      cardTheme: CardThemeData(
        color: AppColors.white,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(radius),
          side: const BorderSide(color: AppColors.lightGrey),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: AppColors.darkGrey,
          foregroundColor: AppColors.white,
          disabledBackgroundColor: AppColors.lightGrey,
          disabledForegroundColor: AppColors.midGrey,
          minimumSize: const Size.fromHeight(52),
          shape: shape,
          textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.white,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: Sp.lg, vertical: Sp.lg),
        hintStyle: const TextStyle(color: AppColors.midGrey),
        border: border(AppColors.lightGrey),
        enabledBorder: border(AppColors.lightGrey),
        focusedBorder: border(AppColors.darkGrey),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: AppColors.white,
        selectedColor: AppColors.darkGrey,
        side: const BorderSide(color: AppColors.lightGrey),
        labelStyle: const TextStyle(color: AppColors.black),
        secondaryLabelStyle: const TextStyle(color: AppColors.white),
        checkmarkColor: AppColors.white,
        shape: const StadiumBorder(),
      ),
      dividerColor: AppColors.lightGrey,
    );
  }
}
