import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../constants/app_colors.dart';

class AppTheme {
  const AppTheme._();

  static ThemeData build(Brightness brightness) {
    final dark = brightness == Brightness.dark;
    final colors = ColorScheme.fromSeed(
      seedColor: AppColors.arenaRed,
      brightness: brightness,
    ).copyWith(
      primary: dark ? AppColors.arenaRedDark : AppColors.arenaRed,
      onPrimary: dark ? AppColors.arenaOnPrimaryDark : Colors.white,
      surface: dark ? AppColors.darkBase : AppColors.lightBase,
      surfaceContainerLow:
          dark ? AppColors.darkSurface : const Color(0xFFF9F8FA),
      onSurface: dark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary,
      onSurfaceVariant:
          dark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
      secondaryContainer:
          dark ? AppColors.arenaTintDark : AppColors.arenaTint,
      onSecondaryContainer:
          dark ? AppColors.arenaOnTintDark : AppColors.arenaRed,
    );

    final base = ThemeData(colorScheme: colors, useMaterial3: true);
    return base.copyWith(
      scaffoldBackgroundColor: colors.surface,
      textTheme: GoogleFonts.beVietnamProTextTheme(base.textTheme).copyWith(
        titleLarge: GoogleFonts.beVietnamPro(
          fontSize: 19,
          fontWeight: FontWeight.w800,
          color: colors.onSurface,
        ),
        titleMedium: GoogleFonts.beVietnamPro(
          fontSize: 16,
          fontWeight: FontWeight.w700,
          color: colors.onSurface,
        ),
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: colors.surface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        titleTextStyle: GoogleFonts.beVietnamPro(
          fontSize: 21,
          fontWeight: FontWeight.w800,
          color: colors.onSurface,
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: dark ? AppColors.darkSurface : Colors.white,
        surfaceTintColor: Colors.transparent,
        height: 64,
        indicatorColor: Colors.transparent,
        iconTheme: WidgetStateProperty.resolveWith(
          (states) => IconThemeData(
            color: states.contains(WidgetState.selected)
                ? colors.primary
                : colors.onSurfaceVariant,
          ),
        ),
        labelTextStyle: WidgetStateProperty.resolveWith(
          (states) => TextStyle(
            color: states.contains(WidgetState.selected)
                ? colors.primary
                : colors.onSurfaceVariant,
            fontWeight: states.contains(WidgetState.selected)
                ? FontWeight.w700
                : FontWeight.w500,
            fontSize: 12,
          ),
        ),
      ),
      chipTheme: base.chipTheme.copyWith(
        side: BorderSide.none,
        backgroundColor: dark ? AppColors.darkElevated : AppColors.lightElevated,
        selectedColor: colors.secondaryContainer,
        shape: const StadiumBorder(),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: dark ? AppColors.darkSurface : Colors.white,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(48, 48),
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      ),
    );
  }
}
