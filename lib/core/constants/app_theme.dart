import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'app_colors.dart';
import 'app_sizes.dart';

// ═══════════════════════════════════════
//  APP THEME — Luxury Green & Orange
// ═══════════════════════════════════════
class AppTheme {
  AppTheme._();

  // ── Typography ──────────────────────
  static TextTheme get _textTheme => TextTheme(
    displayLarge: GoogleFonts.outfit(
      fontSize: 57, fontWeight: FontWeight.bold, letterSpacing: -0.25,
    ),
    displayMedium: GoogleFonts.outfit(
      fontSize: 45, fontWeight: FontWeight.bold,
    ),
    displaySmall: GoogleFonts.outfit(
      fontSize: 36, fontWeight: FontWeight.bold,
    ),
    headlineLarge: GoogleFonts.outfit(
      fontSize: 32, fontWeight: FontWeight.w700,
    ),
    headlineMedium: GoogleFonts.outfit(
      fontSize: 28, fontWeight: FontWeight.w700,
    ),
    headlineSmall: GoogleFonts.outfit(
      fontSize: 24, fontWeight: FontWeight.w600,
    ),
    titleLarge: GoogleFonts.outfit(
      fontSize: 22, fontWeight: FontWeight.w600, letterSpacing: 0.0,
    ),
    titleMedium: GoogleFonts.outfit(
      fontSize: 16, fontWeight: FontWeight.w600, letterSpacing: 0.15,
    ),
    titleSmall: GoogleFonts.outfit(
      fontSize: 14, fontWeight: FontWeight.w600, letterSpacing: 0.1,
    ),
    bodyLarge: GoogleFonts.inter(
      fontSize: 16, fontWeight: FontWeight.w400, letterSpacing: 0.15,
    ),
    bodyMedium: GoogleFonts.inter(
      fontSize: 14, fontWeight: FontWeight.w400, letterSpacing: 0.25,
    ),
    bodySmall: GoogleFonts.inter(
      fontSize: 12, fontWeight: FontWeight.w400, letterSpacing: 0.4,
    ),
    labelLarge: GoogleFonts.outfit(
      fontSize: 14, fontWeight: FontWeight.w600, letterSpacing: 0.1,
    ),
    labelMedium: GoogleFonts.outfit(
      fontSize: 12, fontWeight: FontWeight.w600, letterSpacing: 0.5,
    ),
    labelSmall: GoogleFonts.outfit(
      fontSize: 11, fontWeight: FontWeight.w500, letterSpacing: 0.5,
    ),
  );

  // ── Dark Theme ───────────────────────
  static ThemeData get dark => ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    colorScheme: const ColorScheme.dark(
      primary: AppColors.primaryGreenLight,
      onPrimary: Colors.white,
      primaryContainer: AppColors.primaryGreenMed,
      onPrimaryContainer: AppColors.primaryGreenMint,
      secondary: AppColors.secondaryOrangeMed,
      onSecondary: Colors.white,
      secondaryContainer: AppColors.secondaryOrange,
      onSecondaryContainer: AppColors.secondaryOrangeLight,
      surface: AppColors.surfaceDark,
      onSurface: AppColors.textOnDark,
      surfaceContainerHighest: AppColors.cardDark,
      error: AppColors.error,
      onError: Colors.white,
    ),
    scaffoldBackgroundColor: AppColors.surfaceDark,
    textTheme: _textTheme.apply(
      bodyColor: AppColors.textOnDark,
      displayColor: AppColors.textOnDark,
    ),
    appBarTheme: AppBarTheme(
      backgroundColor: Colors.transparent,
      elevation: 0,
      centerTitle: false,
      titleTextStyle: GoogleFonts.outfit(
        fontSize: 22, fontWeight: FontWeight.w700,
        color: AppColors.textOnDark,
      ),
      iconTheme: const IconThemeData(color: AppColors.textOnDark),
    ),
    cardTheme: CardThemeData(
      color: AppColors.cardDark,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppSizes.radiusXl),
        side: const BorderSide(color: AppColors.glassBorderDark, width: 1),
      ),
      margin: EdgeInsets.zero,
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: AppColors.primaryGreenLight,
        foregroundColor: Colors.white,
        elevation: 0,
        minimumSize: const Size(double.infinity, AppSizes.buttonHeightMd),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppSizes.radiusXl),
        ),
        textStyle: GoogleFonts.outfit(
          fontSize: 16, fontWeight: FontWeight.w600,
        ),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: AppColors.primaryGreenLight,
        textStyle: GoogleFonts.outfit(
          fontSize: 14, fontWeight: FontWeight.w600,
        ),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: AppColors.primaryGreenLight,
        side: const BorderSide(color: AppColors.primaryGreenLight),
        minimumSize: const Size(double.infinity, AppSizes.buttonHeightMd),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppSizes.radiusXl),
        ),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: AppColors.cardDark,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppSizes.radiusLg),
        borderSide: const BorderSide(color: AppColors.glassBorderDark),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppSizes.radiusLg),
        borderSide: const BorderSide(color: AppColors.glassBorderDark),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppSizes.radiusLg),
        borderSide: const BorderSide(color: AppColors.primaryGreenLight, width: 2),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppSizes.radiusLg),
        borderSide: const BorderSide(color: AppColors.error),
      ),
      hintStyle: GoogleFonts.inter(color: AppColors.textTertiary, fontSize: 14),
      labelStyle: GoogleFonts.inter(color: AppColors.textOnDarkSub),
      contentPadding: const EdgeInsets.symmetric(
        horizontal: AppSizes.md, vertical: AppSizes.md,
      ),
    ),
    bottomNavigationBarTheme: const BottomNavigationBarThemeData(
      backgroundColor: AppColors.cardDark,
      selectedItemColor: AppColors.primaryGreenLight,
      unselectedItemColor: AppColors.textTertiary,
      elevation: 0,
      type: BottomNavigationBarType.fixed,
    ),
    dividerTheme: const DividerThemeData(
      color: AppColors.glassBorderDark,
      thickness: 1,
      space: 0,
    ),
    iconTheme: const IconThemeData(color: AppColors.textOnDark),
    chipTheme: ChipThemeData(
      backgroundColor: AppColors.cardDark,
      selectedColor: AppColors.primaryGreenMed,
      labelStyle: GoogleFonts.outfit(fontSize: 12, fontWeight: FontWeight.w500),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppSizes.radiusCircle),
        side: const BorderSide(color: AppColors.glassBorderDark),
      ),
    ),
    switchTheme: SwitchThemeData(
      thumbColor: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.selected)) return AppColors.primaryGreenLight;
        return AppColors.textTertiary;
      }),
      trackColor: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.selected)) return AppColors.primaryGreenMed.withOpacity(0.4);
        return AppColors.cardDark2;
      }),
    ),
    snackBarTheme: SnackBarThemeData(
      backgroundColor: AppColors.cardDark2,
      contentTextStyle: GoogleFonts.inter(color: AppColors.textOnDark),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppSizes.radiusMd),
      ),
      behavior: SnackBarBehavior.floating,
    ),
  );

  // ── Light Theme ───────────────────────
  static ThemeData get light => ThemeData(
    useMaterial3: true,
    brightness: Brightness.light,
    colorScheme: ColorScheme.fromSeed(
      seedColor: AppColors.primaryGreen,
      brightness: Brightness.light,
      primary: AppColors.primaryGreen,
      surface: const Color(0xFFF1F8E9),
      onSurface: AppColors.textPrimary,
    ).copyWith(
      secondary: AppColors.secondaryOrangeMed,
    ),
    scaffoldBackgroundColor: const Color(0xFFF1F8E9),
    textTheme: _textTheme.apply(
      bodyColor: AppColors.textPrimary,
      displayColor: AppColors.textPrimary,
      decorationColor: AppColors.textPrimary,
    ),
    appBarTheme: AppBarTheme(
      backgroundColor: Colors.transparent,
      elevation: 0,
      centerTitle: false,
      titleTextStyle: GoogleFonts.outfit(
        fontSize: 22, fontWeight: FontWeight.w700,
        color: AppColors.textPrimary,
      ),
      iconTheme: const IconThemeData(color: AppColors.textPrimary),
    ),
    cardTheme: CardThemeData(
      color: Colors.white,
      elevation: 2,
      shadowColor: Colors.black.withOpacity(0.08),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppSizes.radiusXl),
        side: BorderSide(color: Colors.black.withOpacity(0.05), width: 1),
      ),
      margin: EdgeInsets.zero,
    ),
    iconTheme: const IconThemeData(color: AppColors.textPrimary, size: 22),
  );
}
