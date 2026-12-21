import 'package:material_ui/material_ui.dart';

class AppColors {
  AppColors._();
  static const navy = Color(0xFF153544);
  static const navyDark = Color(0xFF102B3C);
  static const teal = Color(0xFF1D8F7D);
  static const sandPattern = Color(0xFFE7DFD5);
  static const border = Color(0xFFE4E6EB);

  static const black = Color(0xFF102B3C);
  static const darkGrey = Color(0xFF153544);
  static const midGrey = Color(0xFF6B7682);
  static const hintGrey = Color(0xFF8C96A3);
  static const lightGrey = Color(0xFFE4E6EB);
  static const surface = Color(0xFFF7F9FB);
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

  static const double radius = 14;

  static ThemeData get light {
    const scheme = ColorScheme.light(
      primary: AppColors.navy,
      onPrimary: AppColors.white,
      secondary: AppColors.teal,
      onSecondary: AppColors.white,
      surface: AppColors.white,
      onSurface: AppColors.navyDark,
      outline: AppColors.border,
      error: Color(0xFFB3261E),
      onError: AppColors.white,
    );
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(radius),
    );
    OutlineInputBorder border(Color c, {double width = 1.1}) =>
        OutlineInputBorder(
          borderRadius: BorderRadius.circular(radius),
          borderSide: BorderSide(color: c, width: width),
        );

    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: AppColors.surface,
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.surface,
        foregroundColor: AppColors.navyDark,
        elevation: 0,
        scrolledUnderElevation: 0,
      ),
      cardTheme: CardThemeData(
        color: AppColors.white,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(radius),
          side: const BorderSide(color: AppColors.border),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: AppColors.navy,
          foregroundColor: AppColors.white,
          disabledBackgroundColor: AppColors.lightGrey,
          disabledForegroundColor: AppColors.midGrey,
          minimumSize: const Size.fromHeight(54),
          padding: const EdgeInsets.symmetric(horizontal: 20),
          shape: shape,
          textStyle: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.1,
          ),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.white,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: Sp.lg, vertical: 16),
        hintStyle: const TextStyle(
          color: AppColors.hintGrey,
          fontSize: 15,
          fontWeight: FontWeight.w400,
        ),
        border: border(AppColors.border),
        enabledBorder: border(AppColors.border),
        focusedBorder: border(AppColors.navy, width: 1.5),
      ),
      chipTheme: const ChipThemeData(
        backgroundColor: AppColors.white,
        selectedColor: AppColors.navy,
        side: BorderSide(color: AppColors.border),
        labelStyle: TextStyle(color: AppColors.navyDark),
        secondaryLabelStyle: TextStyle(color: AppColors.white),
        checkmarkColor: AppColors.white,
        shape: StadiumBorder(),
      ),
      dividerColor: AppColors.border,
    );
  }
}
