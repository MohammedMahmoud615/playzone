import 'package:flutter/material.dart';

abstract final class AppColors {
  // ============================================================
  // DARK THEME
  // ============================================================

  // Background & Surfaces
  static const background = Color(0xFF0A1128);
  static const surface = Color(0xFF101935);
  static const surfaceElevated = Color(0xFF162044);
  static const surfaceInteractive = Color(0xFF1E2A4A);
  static const outline = Color(0xFF27375E);

  // Primary - Electric Green
  static const primary = Color(0xFF00E676);
  static const onPrimary = Color(0xFF003A1C);
  static const primaryContainer = Color(0xFF064D2A);
  static const onPrimaryContainer = Color(0xFF8AFFB9);

  // Secondary - Cyan
  static const secondary = Color(0xFF00D2FF);
  static const onSecondary = Color(0xFF003544);
  static const secondaryContainer = Color(0xFF004D5E);
  static const onSecondaryContainer = Color(0xFF8BE9FF);

  // Tertiary - Amber
  static const tertiary = Color(0xFFF59E0B);
  static const onTertiary = Color(0xFF422A00);
  static const tertiaryContainer = Color(0xFF5C3D00);
  static const onTertiaryContainer = Color(0xFFFFDFA0);

  // Error
  static const error = Color(0xFFEF4444);
  static const onError = Colors.white;
  static const errorContainer = Color(0xFF5C1A1A);
  static const onErrorContainer = Color(0xFFFFB4AB);

  // Text
  static const textPrimary = Color(0xFFFFFFFF);
  static const textSecondary = Color(0xFFCBD5E1);
  static const textMuted = Color(0xFF94A3B8);

  // ============================================================
  // LIGHT THEME
  // ============================================================

  // Background & Surfaces
  static const lightBackground = Color(0xFFF6F8FC);
  static const lightSurface = Color(0xFFFFFFFF);
  static const lightSurfaceElevated = Color(0xFFF0F4FA);
  static const lightSurfaceInteractive = Color(0xFFE6ECF5);
  static const lightOutline = Color(0xFFD3DCEB);

  // Primary
  static const lightPrimary = Color(0xFF008F4C);
  static const lightOnPrimary = Colors.white;
  static const lightPrimaryContainer = Color(0xFFC8F7DD);
  static const lightOnPrimaryContainer = Color(0xFF00210E);

  // Secondary
  static const lightSecondary = Color(0xFF007F9C);
  static const lightOnSecondary = Colors.white;
  static const lightSecondaryContainer = Color(0xFFB8ECF7);
  static const lightOnSecondaryContainer = Color(0xFF001F28);

  // Tertiary
  static const lightTertiary = Color(0xFF9A6500);
  static const lightOnTertiary = Colors.white;
  static const lightTertiaryContainer = Color(0xFFFFE2AD);
  static const lightOnTertiaryContainer = Color(0xFF2E1B00);

  // Error
  static const lightError = Color(0xFFBA1A1A);
  static const lightOnError = Colors.white;
  static const lightErrorContainer = Color(0xFFFFDAD6);
  static const lightOnErrorContainer = Color(0xFF410002);

  // Text
  static const lightTextPrimary = Color(0xFF101828);
  static const lightTextSecondary = Color(0xFF475467);
  static const lightTextMuted = Color(0xFF667085);

  // ============================================================
  // COMMON
  // ============================================================

  static const white = Colors.white;
  static const black = Colors.black;
  static const transparent = Colors.transparent;
}