import 'package:material_ui/material_ui.dart';
import 'package:google_fonts/google_fonts.dart';

class AppColors {
  static const Color navy = Color(0xFF0F1C2E);
  static const Color navyDark = Color(0xFF0A1422);
  static const Color navySurface = Color(0xFF16263D);
  static const Color gold = Color(0xFFD4AF37);
  static const Color goldSoft = Color(0xFFE8C968);
  static const Color ivory = Color(0xFFF6F1E6);
  static const Color boardLight = Color(0xFFF0D9B5);
  static const Color boardDark = Color(0xFF8B5A2B);
  static const Color danger = Color(0xFFB24A4A);
  static const Color success = Color(0xFF3D8B6E);
}

class AppTheme {
  static ThemeData get dark {
    final base = ThemeData.dark(useMaterial3: true);
    final displayFont = GoogleFonts.cinzel();
    final bodyFont = GoogleFonts.lato();
    final themed = base.textTheme.apply(
      bodyColor: AppColors.ivory,
      displayColor: AppColors.ivory,
    );

    // google_fonts returns legacy flutter TextTheme helpers; merge individual
    // TextStyle values so they stay compatible with material_ui's TextTheme.
    TextStyle? withFont(TextStyle? style, TextStyle font) =>
        style?.merge(font).copyWith(color: AppColors.ivory);

    return base.copyWith(
      scaffoldBackgroundColor: AppColors.navy,
      colorScheme: const ColorScheme.dark(
        primary: AppColors.gold,
        secondary: AppColors.goldSoft,
        surface: AppColors.navySurface,
        onPrimary: AppColors.navyDark,
        onSurface: AppColors.ivory,
        error: AppColors.danger,
      ),
      textTheme: themed.copyWith(
        displayLarge: withFont(themed.displayLarge, displayFont),
        displayMedium: withFont(themed.displayMedium, displayFont),
        displaySmall: withFont(themed.displaySmall, displayFont),
        headlineLarge: withFont(themed.headlineLarge, displayFont),
        headlineMedium: withFont(themed.headlineMedium, displayFont),
        headlineSmall: withFont(themed.headlineSmall, displayFont),
        titleLarge: withFont(themed.titleLarge, displayFont),
        bodyLarge: withFont(themed.bodyLarge, bodyFont),
        bodyMedium: withFont(themed.bodyMedium, bodyFont),
        bodySmall: withFont(themed.bodySmall, bodyFont),
        labelLarge: withFont(themed.labelLarge, bodyFont)
            ?.copyWith(fontWeight: FontWeight.w700),
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        foregroundColor: AppColors.gold,
        titleTextStyle: GoogleFonts.cinzel(
          color: AppColors.gold,
          fontSize: 22,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.5,
        ),
      ),
      cardTheme: CardThemeData(
        color: AppColors.navySurface.withValues(alpha: 0.95),
        elevation: 6,
        shadowColor: Colors.black54,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: BorderSide(color: AppColors.gold.withValues(alpha: 0.35)),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.gold,
          foregroundColor: AppColors.navyDark,
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          textStyle: GoogleFonts.lato(fontWeight: FontWeight.w800, fontSize: 16),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.gold,
          side: const BorderSide(color: AppColors.gold, width: 1.2),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          textStyle: GoogleFonts.lato(fontWeight: FontWeight.w700),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.navyDark.withValues(alpha: 0.6),
        labelStyle: const TextStyle(color: AppColors.goldSoft),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: AppColors.gold.withValues(alpha: 0.35)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.gold, width: 1.4),
        ),
      ),
      dividerColor: AppColors.gold.withValues(alpha: 0.2),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: AppColors.navySurface,
        contentTextStyle: const TextStyle(color: AppColors.ivory),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }
}
