import 'package:material_ui/material_ui.dart';
import 'package:google_fonts/google_fonts.dart';

/// Neutral Coastal Slate palette directly from Figma `00 · Brand Kit` (Zero Neon).
class AppColors {
  AppColors._();

  static const inkAbyss = Color(0xFF0B1A22);
  static const inkMid = Color(0xFF132A37);
  static const inkDeep = Color(0xFF0E202A);
  static const marineSlate = Color(0xFF0F2D3D);
  static const harborSlate = Color(0xFF1A3B4C);
  static const harborBorder = Color(0xFF2B5266);
  static const harborCard = Color(0xFF142C39);
  static const harborCardBorder = Color(0xFF224457);
  static const harborStrip = Color(0xFF122936);
  static const harborStripBorder = Color(0xFF1F3D4E);
  static const avatarDark = Color(0xFF254A5D);
  static const coastalAccent = Color(0xFF1D5B72);

  static const textPrimary = Color(0xFF0F1D27);
  static const textSlate = Color(0xFF334155);
  static const textSecondary = Color(0xFF475569);
  static const textMuted = Color(0xFF64748B);
  static const textSubtle = Color(0xFF94A3B8);

  static const heroText = Color(0xFFF8FAFC);
  static const heroSub = Color(0xFFC6D5DE);
  static const heroMuted = Color(0xFFB6C7D1);
  static const heroAccent = Color(0xFF94B4C1);
  static const heroTint = Color(0xFFDCECF0);

  static const border = Color(0xFFE2E8F0);
  static const borderStrong = Color(0xFFCBD5E1);
  static const mistNeutral = Color(0xFFEEF2F5);
  static const softCoastalTint = Color(0xFFE6F0F4);
  static const softCoastalBorder = Color(0xFFCFE0E8);
  static const selectedCardBg = Color(0xFFF4F8FA);
  static const alabaster = Color(0xFFF7F9FB);
  static const white = Color(0xFFFFFFFF);

  static const valid = Color(0xFF166534);
  static const validBorder = Color(0xFF2E7D4B);
  static const validBg = Color(0xFFE8F5EC);
  static const onlineDot = Color(0xFF4ADE80);

  static const warning = Color(0xFF9A5B06);
  static const warningBg = Color(0xFFFDF3E3);

  static const invalid = Color(0xFF991B1B);
  static const invalidBg = Color(0xFFFDECEC);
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

class AppText {
  AppText._();

  static TextStyle display(
    double size, {
    Color color = AppColors.textPrimary,
    FontWeight weight = FontWeight.w700,
    double? height,
    double? letterSpacing,
  }) =>
      GoogleFonts.plusJakartaSans(
        fontSize: size,
        fontWeight: weight,
        color: color,
        height: height,
        letterSpacing: letterSpacing,
      );

  static TextStyle body(
    double size, {
    Color color = AppColors.textSecondary,
    FontWeight weight = FontWeight.w400,
    double? height,
    double? letterSpacing,
  }) =>
      GoogleFonts.inter(
        fontSize: size,
        fontWeight: weight,
        color: color,
        height: height,
        letterSpacing: letterSpacing,
      );
}

class AppTheme {
  AppTheme._();

  static const double radiusCard = 18;
  static const double radiusSheet = 28;
  static const double radiusInput = 14;
  static const double radiusPill = 25;

  static ThemeData get light {
    const scheme = ColorScheme.light(
      primary: AppColors.marineSlate,
      onPrimary: AppColors.white,
      secondary: AppColors.coastalAccent,
      onSecondary: AppColors.white,
      surface: AppColors.white,
      onSurface: AppColors.textPrimary,
      outline: AppColors.border,
      error: AppColors.invalid,
      onError: AppColors.white,
    );

    OutlineInputBorder inputBorder(Color color, {double width = 1}) =>
        OutlineInputBorder(
          borderRadius: BorderRadius.circular(radiusInput),
          borderSide: BorderSide(color: color, width: width),
        );

    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: AppColors.inkAbyss,
      fontFamily: GoogleFonts.inter().fontFamily,
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.inkAbyss,
        foregroundColor: AppColors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.alabaster,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
        hintStyle: AppText.body(13, color: AppColors.textSubtle),
        border: inputBorder(AppColors.border),
        enabledBorder: inputBorder(AppColors.border),
        focusedBorder: inputBorder(AppColors.marineSlate, width: 1.5),
      ),
      dividerColor: AppColors.border,
    );
  }
}

String formatIdr(int amount) {
  final s = amount.toString();
  final buf = StringBuffer();
  for (var i = 0; i < s.length; i++) {
    final fromEnd = s.length - i;
    if (i > 0 && fromEnd % 3 == 0) buf.write(',');
    buf.write(s[i]);
  }
  return 'Rp ${buf.toString()}';
}
