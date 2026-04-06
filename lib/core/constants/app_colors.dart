import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

// ═══════════════════════════════════════
//  APP COLORS — Luxury Green & Orange
// ═══════════════════════════════════════
class AppColors {
  AppColors._();

  // Primary Green Palette
  static const Color primaryGreen = Color(0xFF1B5E20);
  static const Color primaryGreenMed = Color(0xFF2E7D32);
  static const Color primaryGreenLight = Color(0xFF4CAF50);
  static const Color primaryGreenSoft = Color(0xFF81C784);
  static const Color primaryGreenMint = Color(0xFFA5D6A7);

  // Secondary Orange Palette
  static const Color secondaryOrange = Color(0xFFE65100);
  static const Color secondaryOrangeMed = Color(0xFFFF9800);
  static const Color secondaryOrangeLight = Color(0xFFFFB74D);
  static const Color secondaryOrangeGold = Color(0xFFFFD54F);

  // Gold & Achievement
  static const Color gold = Color(0xFFFFD700);
  static const Color goldLight = Color(0xFFFFEE58);
  static const Color goldDark = Color(0xFFFFA000);

  // Surfaces — Dark Mode
  static const Color surfaceDark = Color(0xFF0A1A0C);
  static const Color surfaceDark2 = Color(0xFF0F2211);
  static const Color surfaceDark3 = Color(0xFF152E17);
  static const Color cardDark = Color(0xFF1A3D1E);
  static const Color cardDark2 = Color(0xFF1E4522);

  // Surfaces — Light Mode
  static const Color surfaceLight = Color(0xFFF1F8E9);
  static const Color surfaceLight2 = Color(0xFFE8F5E9);
  static const Color cardLight = Color(0xFFFFFFFF);

  // Glass Effect
  static const Color glassDark = Color(0x14FFFFFF);   // 8% white
  static const Color glassLight = Color(0x1A000000);   // 10% black
  static const Color glassBorderDark = Color(0x33FFFFFF);  // 20% white border
  static const Color glassBorderLight = Color(0x26000000); // 15% black border

  // Semantic Colors
  static const Color success = Color(0xFF4CAF50);
  static const Color warning = Color(0xFFFF9800);
  static const Color error = Color(0xFFEF5350);
  static const Color info = Color(0xFF42A5F5);

  // Text Colors
  static const Color textPrimary = Color(0xFF1A1A1A);
  static const Color textSecondary = Color(0xFF616161);
  static const Color textTertiary = Color(0xFF9E9E9E);
  static const Color textOnDark = Color(0xFFF5F5F5);
  static const Color textOnDarkSub = Color(0xFFBDBDBD);

  // Gradients
  static const LinearGradient sunriseGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [
      Color(0xFF0D1B0F),
      Color(0xFF1B3A1E),
      Color(0xFF2E5C33),
    ],
  );

  static const LinearGradient primaryGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF2E7D32), Color(0xFF1B5E20)],
  );

  static const LinearGradient orangeGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFFFF9800), Color(0xFFE65100)],
  );

  static const LinearGradient goldGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFFFFEE58), Color(0xFFFFD700), Color(0xFFFFA000)],
  );

  static const LinearGradient cardGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF1A3D1E), Color(0xFF0F2211)],
  );
}
