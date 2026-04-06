import 'dart:ui';
import 'package:flutter/material.dart';
import '../constants/app_colors.dart';
import '../constants/app_sizes.dart';

// ═══════════════════════════════════════
//  GLASS CARD — Premium glassmorphic card
// ═══════════════════════════════════════
class GlassCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry? padding;
  final double? width;
  final double? height;
  final double borderRadius;
  final double blurSigma;
  final Color? tintColor;
  final Color? borderColor;
  final VoidCallback? onTap;
  final Gradient? gradient;

  const GlassCard({
    super.key,
    required this.child,
    this.padding,
    this.width,
    this.height,
    this.borderRadius = AppSizes.radiusXl,
    this.blurSigma = AppSizes.blurMd,
    this.tintColor,
    this.borderColor,
    this.onTap,
    this.gradient,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final effectiveTint = tintColor ?? (isDark ? AppColors.glassDark : AppColors.glassLight);
    final effectiveBorder = borderColor ?? (isDark ? AppColors.glassBorderDark : AppColors.glassBorderLight);

    return GestureDetector(
      onTap: onTap,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(borderRadius),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: blurSigma, sigmaY: blurSigma),
          child: Container(
            width: width,
            height: height,
            padding: padding ?? const EdgeInsets.all(AppSizes.cardPadding),
            decoration: BoxDecoration(
              gradient: gradient,
              color: gradient == null ? effectiveTint : null,
              borderRadius: BorderRadius.circular(borderRadius),
              border: Border.all(color: effectiveBorder, width: 1),
            ),
            child: child,
          ),
        ),
      ),
    );
  }
}

// ═══════════════════════════════════════
//  GRADIENT CARD — Non-blur gradient card
// ═══════════════════════════════════════
class GradientCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry? padding;
  final Gradient gradient;
  final double borderRadius;
  final VoidCallback? onTap;
  final double? width;
  final double? height;

  const GradientCard({
    super.key,
    required this.child,
    this.padding,
    this.gradient = AppColors.cardGradient,
    this.borderRadius = AppSizes.radiusXl,
    this.onTap,
    this.width,
    this.height,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final effectiveGradient = gradient;
    final effectiveBorder = isDark ? AppColors.glassBorderDark : AppColors.glassBorderLight;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: width,
        height: height,
        padding: padding ?? const EdgeInsets.all(AppSizes.cardPadding),
        decoration: BoxDecoration(
          gradient: effectiveGradient,
          borderRadius: BorderRadius.circular(borderRadius),
          border: Border.all(color: effectiveBorder, width: 1),
          boxShadow: [
            BoxShadow(
              color: isDark 
                  ? AppColors.primaryGreenMed.withOpacity(0.15) 
                  : Colors.black.withOpacity(0.04),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: child,
      ),
    );
  }
}
