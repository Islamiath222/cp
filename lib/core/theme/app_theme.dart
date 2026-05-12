import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppColors {
  AppColors._();
  static const black = Color(0xFF0A0A0A);
  static const surface1 = Color(0xFF141414);
  static const surface2 = Color(0xFF1C1C1C);
  static const surface3 = Color(0xFF252525);
  static const surface4 = Color(0xFF2E2E2E);
  static const pink = Color(0xFFFF2D95);
  static const Color bg = black;
  static const pinkDim = Color(0x1FFF2D95);
  static const pinkSoft = Color(0x0FFF2D95);
  static const textPrimary = Color(0xFFF0F0F0);
  static const textSecondary = Color(0xFF999999);
  static const textTertiary = Color(0xFF666666);
  static const border = Color(0x12FFFFFF);
  static const border2 = Color(0x1FFFFFFF);
  static const green = Color(0xFF00D46A);
  static const amber = Color(0xFFFFB030);
  static const red = Color(0xFFFF4545);
  static const blue = Color(0xFF3B9EFF);
  static const greenDim = Color(0x1A00D46A);
  static const amberDim = Color(0x1AFFB030);
  static const redDim = Color(0x1AFF4545);
}

class AppTheme {
  AppTheme._();

  static ThemeData get dark => ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: AppColors.black,
        colorScheme: const ColorScheme.dark(
          primary: AppColors.pink,
          surface: AppColors.surface1,
          onSurface: AppColors.textPrimary,
        ),
        textTheme: GoogleFonts.dmSansTextTheme(ThemeData.dark().textTheme).copyWith(
          displayLarge: GoogleFonts.syne(
              color: AppColors.textPrimary, fontWeight: FontWeight.w800),
          displayMedium: GoogleFonts.syne(
              color: AppColors.textPrimary, fontWeight: FontWeight.w700),
          titleLarge: GoogleFonts.syne(
              color: AppColors.textPrimary, fontWeight: FontWeight.w700),
          titleMedium: GoogleFonts.syne(
              color: AppColors.textPrimary, fontWeight: FontWeight.w600),
          bodyLarge: GoogleFonts.dmSans(color: AppColors.textPrimary),
          bodyMedium: GoogleFonts.dmSans(color: AppColors.textSecondary),
          bodySmall: GoogleFonts.dmSans(color: AppColors.textTertiary),
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: AppColors.surface1,
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: AppColors.border),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: AppColors.border),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: AppColors.pink),
          ),
          hintStyle: GoogleFonts.dmSans(color: AppColors.textTertiary),
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.pink,
            foregroundColor: Colors.white,
            minimumSize: const Size(double.infinity, 52),
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14)),
            textStyle: GoogleFonts.syne(
                fontWeight: FontWeight.w700, fontSize: 15),
          ),
        ),
        useMaterial3: true,
      );
}

class AppRadius {
  AppRadius._();
  static const sm = 8.0;
  static const md = 12.0;
  static const lg = 16.0;
  static const xl = 20.0;
  static const xxl = 28.0;
  static const full = 100.0;
}

class AppSpacing {
  AppSpacing._();
  static const xs = 4.0;
  static const sm = 8.0;
  static const md = 12.0;
  static const lg = 16.0;
  static const xl = 20.0;
  static const xxl = 28.0;
}
