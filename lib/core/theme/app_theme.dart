import 'package:flutter/material.dart';

import 'app_colors.dart';
import 'app_text_styles.dart';

abstract final class AppTheme {
  // =========================================================
  // DARK THEME
  // =========================================================

  static ThemeData get darkTheme {
    const colorScheme = ColorScheme.dark(
      brightness: Brightness.dark,

      // =====================================================
      // Primary
      // =====================================================

      primary: AppColors.primary,
      onPrimary: AppColors.onPrimary,
      primaryContainer: AppColors.primaryContainer,
      onPrimaryContainer: AppColors.onPrimaryContainer,

      // =====================================================
      // Secondary
      // =====================================================

      secondary: AppColors.secondary,
      onSecondary: AppColors.onSecondary,
      secondaryContainer: AppColors.secondaryContainer,
      onSecondaryContainer: AppColors.onSecondaryContainer,

      // =====================================================
      // Tertiary
      // =====================================================

      tertiary: AppColors.tertiary,
      onTertiary: AppColors.onTertiary,
      tertiaryContainer: AppColors.tertiaryContainer,
      onTertiaryContainer: AppColors.onTertiaryContainer,

      // =====================================================
      // Error
      // =====================================================

      error: AppColors.error,
      onError: AppColors.onError,
      errorContainer: AppColors.errorContainer,
      onErrorContainer: AppColors.onErrorContainer,

      // =====================================================
      // Surface
      // =====================================================

      surface: AppColors.surface,
      onSurface: AppColors.textPrimary,

      surfaceContainerLowest: AppColors.background,
      surfaceContainerLow: AppColors.surface,
      surfaceContainer: AppColors.surfaceElevated,
      surfaceContainerHigh: AppColors.surfaceInteractive,
      surfaceContainerHighest: AppColors.outline,

      // =====================================================
      // Outline
      // =====================================================

      outline: AppColors.outline,
      onSurfaceVariant: AppColors.textSecondary,
    );

    return ThemeData(
      // =====================================================
      // Base
      // =====================================================

      useMaterial3: true,
      brightness: Brightness.dark,
      fontFamily: 'MyCustomFont',
      colorScheme: colorScheme,

      scaffoldBackgroundColor: AppColors.background,

      textTheme: AppTextStyles.textTheme(colorScheme),

      // =====================================================
      // AppBar
      // =====================================================

      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.background,
        foregroundColor: AppColors.textPrimary,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
      ),

      // =====================================================
      // Card
      // =====================================================

      cardTheme: CardThemeData(
        color: AppColors.surface,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: const BorderSide(
            color: AppColors.outline,
            width: 1,
          ),
        ),
      ),

      // =====================================================
      // Elevated Button
      // =====================================================

      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primary,
          foregroundColor: AppColors.onPrimary,
          minimumSize: const Size.fromHeight(52),
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          textStyle: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),

      // =====================================================
      // Outlined Button
      // =====================================================

      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.secondary,
          minimumSize: const Size.fromHeight(52),
          side: const BorderSide(
            color: AppColors.secondary,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          textStyle: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),

      // =====================================================
      // Text Button
      // =====================================================

      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: AppColors.primary,
          textStyle: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),

      // =====================================================
      // Input
      // =====================================================

      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.surface,

        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 15,
        ),

        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(
            color: AppColors.outline,
          ),
        ),

        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(
            color: AppColors.outline,
          ),
        ),

        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(
            color: AppColors.primary,
            width: 1.5,
          ),
        ),

        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(
            color: AppColors.error,
          ),
        ),

        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(
            color: AppColors.error,
            width: 1.5,
          ),
        ),

        hintStyle: const TextStyle(
          color: AppColors.textMuted,
        ),

        labelStyle: const TextStyle(
          color: AppColors.textSecondary,
        ),

        floatingLabelStyle: const TextStyle(
          color: AppColors.primary,
          fontWeight: FontWeight.w600,
        ),

        prefixIconColor: AppColors.textSecondary,
        suffixIconColor: AppColors.textSecondary,
      ),

      // =====================================================
      // Navigation Bar
      // =====================================================

      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: AppColors.surface,
        elevation: 0,
        height: 70,

        indicatorColor: AppColors.primaryContainer,

        iconTheme: WidgetStateProperty.resolveWith<IconThemeData?>(
          (states) {
            if (states.contains(WidgetState.selected)) {
              return const IconThemeData(
                color: AppColors.primary,
              );
            }

            return const IconThemeData(
              color: AppColors.textMuted,
            );
          },
        ),

        labelTextStyle:
            WidgetStateProperty.resolveWith<TextStyle?>(
          (states) {
            if (states.contains(WidgetState.selected)) {
              return const TextStyle(
                color: AppColors.primary,
                fontWeight: FontWeight.w600,
                fontSize: 12,
              );
            }

            return const TextStyle(
              color: AppColors.textMuted,
              fontSize: 12,
            );
          },
        ),
      ),

      // =====================================================
      // Divider
      // =====================================================

      dividerTheme: const DividerThemeData(
        color: AppColors.outline,
        thickness: 1,
        space: 1,
      ),

      // =====================================================
      // Icon
      // =====================================================

      iconTheme: const IconThemeData(
        color: AppColors.textSecondary,
      ),

      // =====================================================
      // Chip
      // =====================================================

      chipTheme: ChipThemeData(
        backgroundColor: AppColors.surfaceElevated,
        selectedColor: AppColors.primaryContainer,

        side: const BorderSide(
          color: AppColors.outline,
        ),

        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
        ),

        labelStyle: const TextStyle(
          color: AppColors.textPrimary,
          fontSize: 13,
          fontWeight: FontWeight.w500,
        ),

        secondaryLabelStyle: const TextStyle(
          color: AppColors.primary,
          fontSize: 13,
          fontWeight: FontWeight.w600,
        ),

        padding: const EdgeInsets.symmetric(
          horizontal: 10,
          vertical: 6,
        ),
      ),

      // =====================================================
      // Checkbox
      // =====================================================

      checkboxTheme: CheckboxThemeData(
        fillColor: WidgetStateProperty.resolveWith<Color?>(
          (states) {
            if (states.contains(WidgetState.selected)) {
              return AppColors.primary;
            }

            return AppColors.surfaceInteractive;
          },
        ),

        checkColor: WidgetStateProperty.all(
          AppColors.onPrimary,
        ),

        side: const BorderSide(
          color: AppColors.outline,
        ),

        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(5),
        ),
      ),

      // =====================================================
      // Switch
      // =====================================================

      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith<Color?>(
          (states) {
            if (states.contains(WidgetState.selected)) {
              return AppColors.primary;
            }

            return AppColors.textMuted;
          },
        ),

        trackColor: WidgetStateProperty.resolveWith<Color?>(
          (states) {
            if (states.contains(WidgetState.selected)) {
              return AppColors.primaryContainer;
            }

            return AppColors.surfaceInteractive;
          },
        ),

        trackOutlineColor:
            WidgetStateProperty.all(AppColors.outline),
      ),

      // =====================================================
      // Progress Indicator
      // =====================================================

      progressIndicatorTheme: const ProgressIndicatorThemeData(
        color: AppColors.primary,
        linearTrackColor: AppColors.surfaceInteractive,
        circularTrackColor: AppColors.surfaceInteractive,
      ),

      // =====================================================
      // Floating Action Button
      // =====================================================

      floatingActionButtonTheme:
          const FloatingActionButtonThemeData(
        backgroundColor: AppColors.primary,
        foregroundColor: AppColors.onPrimary,
        elevation: 0,
      ),

      // =====================================================
      // Dialog
      // =====================================================

      dialogTheme: DialogThemeData(
        backgroundColor: AppColors.surface,
        elevation: 0,

        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
          side: const BorderSide(
            color: AppColors.outline,
          ),
        ),

        titleTextStyle: const TextStyle(
          color: AppColors.textPrimary,
          fontSize: 20,
          fontWeight: FontWeight.w700,
        ),

        contentTextStyle: const TextStyle(
          color: AppColors.textSecondary,
          fontSize: 14,
          height: 1.5,
        ),
      ),

      // =====================================================
      // Bottom Sheet
      // =====================================================

      bottomSheetTheme: const BottomSheetThemeData(
        backgroundColor: AppColors.surface,
        elevation: 0,
        showDragHandle: true,
        dragHandleColor: AppColors.textMuted,

        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(24),
          ),
        ),
      ),
    );
  }

  // =========================================================
  // LIGHT THEME
  // =========================================================

  static ThemeData get lightTheme {
    const colorScheme = ColorScheme.light(
      brightness: Brightness.light,

      // =====================================================
      // Primary
      // =====================================================

      primary: AppColors.lightPrimary,
      onPrimary: AppColors.lightOnPrimary,
      primaryContainer: AppColors.lightPrimaryContainer,
      onPrimaryContainer: AppColors.lightOnPrimaryContainer,

      // =====================================================
      // Secondary
      // =====================================================

      secondary: AppColors.lightSecondary,
      onSecondary: AppColors.lightOnSecondary,
      secondaryContainer: AppColors.lightSecondaryContainer,
      onSecondaryContainer: AppColors.lightOnSecondaryContainer,

      // =====================================================
      // Tertiary
      // =====================================================

      tertiary: AppColors.lightTertiary,
      onTertiary: AppColors.lightOnTertiary,
      tertiaryContainer: AppColors.lightTertiaryContainer,
      onTertiaryContainer: AppColors.lightOnTertiaryContainer,

      // =====================================================
      // Error
      // =====================================================

      error: AppColors.lightError,
      onError: AppColors.lightOnError,
      errorContainer: AppColors.lightErrorContainer,
      onErrorContainer: AppColors.lightOnErrorContainer,

      // =====================================================
      // Surface
      // =====================================================

      surface: AppColors.lightSurface,
      onSurface: AppColors.lightTextPrimary,

      surfaceContainerLowest: AppColors.lightBackground,
      surfaceContainerLow: AppColors.lightSurface,
      surfaceContainer: AppColors.lightSurfaceElevated,
      surfaceContainerHigh: AppColors.lightSurfaceInteractive,
      surfaceContainerHighest: AppColors.lightOutline,

      // =====================================================
      // Outline
      // =====================================================

      outline: AppColors.lightOutline,
      onSurfaceVariant: AppColors.lightTextSecondary,
    );

    return ThemeData(
      // =====================================================
      // Base
      // =====================================================

      useMaterial3: true,
      brightness: Brightness.light,
      fontFamily: 'MyCustomFont',
      colorScheme: colorScheme,

      scaffoldBackgroundColor: AppColors.lightBackground,

      textTheme: AppTextStyles.textTheme(colorScheme),

      // =====================================================
      // AppBar
      // =====================================================

      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.lightBackground,
        foregroundColor: AppColors.lightTextPrimary,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
      ),

      // =====================================================
      // Card
      // =====================================================

      cardTheme: CardThemeData(
        color: AppColors.lightSurface,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: const BorderSide(
            color: AppColors.lightOutline,
            width: 1,
          ),
        ),
      ),

      // =====================================================
      // Elevated Button
      // =====================================================

      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.lightPrimary,
          foregroundColor: AppColors.lightOnPrimary,
          minimumSize: const Size.fromHeight(52),
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          textStyle: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),

      // =====================================================
      // Outlined Button
      // =====================================================

      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.lightSecondary,
          minimumSize: const Size.fromHeight(52),
          side: const BorderSide(
            color: AppColors.lightSecondary,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          textStyle: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),

      // =====================================================
      // Text Button
      // =====================================================

      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: AppColors.lightPrimary,
          textStyle: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),

      // =====================================================
      // Input
      // =====================================================

      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.lightSurface,

        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 15,
        ),

        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(
            color: AppColors.lightOutline,
          ),
        ),

        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(
            color: AppColors.lightOutline,
          ),
        ),

        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(
            color: AppColors.lightPrimary,
            width: 1.5,
          ),
        ),

        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(
            color: AppColors.lightError,
          ),
        ),

        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(
            color: AppColors.lightError,
            width: 1.5,
          ),
        ),

        hintStyle: const TextStyle(
          color: AppColors.lightTextMuted,
        ),

        labelStyle: const TextStyle(
          color: AppColors.lightTextSecondary,
        ),

        floatingLabelStyle: const TextStyle(
          color: AppColors.lightPrimary,
          fontWeight: FontWeight.w600,
        ),

        prefixIconColor: AppColors.lightTextSecondary,
        suffixIconColor: AppColors.lightTextSecondary,
      ),

      // =====================================================
      // Navigation Bar
      // =====================================================

      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: AppColors.lightSurface,
        elevation: 0,
        height: 70,

        indicatorColor: AppColors.lightPrimaryContainer,

        iconTheme: WidgetStateProperty.resolveWith<IconThemeData?>(
          (states) {
            if (states.contains(WidgetState.selected)) {
              return const IconThemeData(
                color: AppColors.lightPrimary,
              );
            }

            return const IconThemeData(
              color: AppColors.lightTextMuted,
            );
          },
        ),

        labelTextStyle:
            WidgetStateProperty.resolveWith<TextStyle?>(
          (states) {
            if (states.contains(WidgetState.selected)) {
              return const TextStyle(
                color: AppColors.lightPrimary,
                fontWeight: FontWeight.w600,
                fontSize: 12,
              );
            }

            return const TextStyle(
              color: AppColors.lightTextMuted,
              fontSize: 12,
            );
          },
        ),
      ),

      // =====================================================
      // Divider
      // =====================================================

      dividerTheme: const DividerThemeData(
        color: AppColors.lightOutline,
        thickness: 1,
        space: 1,
      ),

      // =====================================================
      // Icon
      // =====================================================

      iconTheme: const IconThemeData(
        color: AppColors.lightTextSecondary,
      ),

      // =====================================================
      // Chip
      // =====================================================

      chipTheme: ChipThemeData(
        backgroundColor: AppColors.lightSurfaceElevated,
        selectedColor: AppColors.lightPrimaryContainer,

        side: const BorderSide(
          color: AppColors.lightOutline,
        ),

        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
        ),

        labelStyle: const TextStyle(
          color: AppColors.lightTextPrimary,
          fontSize: 13,
          fontWeight: FontWeight.w500,
        ),

        secondaryLabelStyle: const TextStyle(
          color: AppColors.lightPrimary,
          fontSize: 13,
          fontWeight: FontWeight.w600,
        ),

        padding: const EdgeInsets.symmetric(
          horizontal: 10,
          vertical: 6,
        ),
      ),

      // =====================================================
      // Checkbox
      // =====================================================

      checkboxTheme: CheckboxThemeData(
        fillColor: WidgetStateProperty.resolveWith<Color?>(
          (states) {
            if (states.contains(WidgetState.selected)) {
              return AppColors.lightPrimary;
            }

            return AppColors.lightSurfaceInteractive;
          },
        ),

        checkColor: WidgetStateProperty.all(
          AppColors.lightOnPrimary,
        ),

        side: const BorderSide(
          color: AppColors.lightOutline,
        ),

        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(5),
        ),
      ),

      // =====================================================
      // Switch
      // =====================================================

      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith<Color?>(
          (states) {
            if (states.contains(WidgetState.selected)) {
              return AppColors.lightPrimary;
            }

            return AppColors.lightTextMuted;
          },
        ),

        trackColor: WidgetStateProperty.resolveWith<Color?>(
          (states) {
            if (states.contains(WidgetState.selected)) {
              return AppColors.lightPrimaryContainer;
            }

            return AppColors.lightSurfaceInteractive;
          },
        ),

        trackOutlineColor:
            WidgetStateProperty.all(AppColors.lightOutline),
      ),

      // =====================================================
      // Progress Indicator
      // =====================================================

      progressIndicatorTheme: const ProgressIndicatorThemeData(
        color: AppColors.lightPrimary,
        linearTrackColor: AppColors.lightSurfaceInteractive,
        circularTrackColor: AppColors.lightSurfaceInteractive,
      ),

      // =====================================================
      // Floating Action Button
      // =====================================================

      floatingActionButtonTheme:
          const FloatingActionButtonThemeData(
        backgroundColor: AppColors.lightPrimary,
        foregroundColor: AppColors.lightOnPrimary,
        elevation: 0,
      ),

      // =====================================================
      // Dialog
      // =====================================================

      dialogTheme: DialogThemeData(
        backgroundColor: AppColors.lightSurface,
        elevation: 0,

        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
          side: const BorderSide(
            color: AppColors.lightOutline,
          ),
        ),

        titleTextStyle: const TextStyle(
          color: AppColors.lightTextPrimary,
          fontSize: 20,
          fontWeight: FontWeight.w700,
        ),

        contentTextStyle: const TextStyle(
          color: AppColors.lightTextSecondary,
          fontSize: 14,
          height: 1.5,
        ),
      ),

      // =====================================================
      // Bottom Sheet
      // =====================================================

      bottomSheetTheme: const BottomSheetThemeData(
        backgroundColor: AppColors.lightSurface,
        elevation: 0,
        showDragHandle: true,
        dragHandleColor: AppColors.lightTextMuted,

        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(24),
          ),
        ),
      ),
    );
  }
}