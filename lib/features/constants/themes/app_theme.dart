import 'package:cinescope_movie_app/features/constants/colors/app_color.dart';

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppTheme {
  // Light Theme
  static ThemeData lightTheme = ThemeData(
    useMaterial3: true,
    brightness: .light,
    scaffoldBackgroundColor: AppColor.background,

    colorScheme: ColorScheme.light(
      surface: AppColor.darkText,
      onSurface: AppColor.lightGreyText,

      onPrimary: AppColor.lightText,

      outline: AppColor.darkBorder,
    ),

    // Default Text
    fontFamily: GoogleFonts.instrumentSans().fontFamily,

    // Typography
    textTheme: TextTheme(
      // Display
      displayLarge: GoogleFonts.alata(
        fontSize: 36,
        fontWeight: FontWeight.w400,
        height: 42 / 36,
        letterSpacing: -0.5,
      ),

      // Headlines
      headlineLarge: GoogleFonts.alata(
        fontSize: 24,
        fontWeight: FontWeight.w400,
        height: 30 / 24,
        letterSpacing: -0.2,
      ),

      headlineMedium: GoogleFonts.alata(
        fontSize: 20,
        fontWeight: FontWeight.w400,
        height: 26 / 20,
        letterSpacing: -0.1,
      ),

      headlineSmall: GoogleFonts.alata(
        fontSize: 16,
        fontWeight: FontWeight.w400,
        height: 22 / 16,
        letterSpacing: 0.1,
      ),

      // Titles
      titleLarge: GoogleFonts.instrumentSans(
        fontSize: 18,
        fontWeight: FontWeight.w600,
        height: 24 / 18,
      ),

      titleMedium: GoogleFonts.instrumentSans(
        fontSize: 16,
        fontWeight: FontWeight.w600,
        height: 22 / 16,
      ),

      // Body
      bodyLarge: GoogleFonts.instrumentSans(
        fontSize: 15,
        fontWeight: FontWeight.w400,
        height: 22 / 15,
      ),

      bodyMedium: GoogleFonts.instrumentSans(
        fontSize: 14,
        fontWeight: FontWeight.w400,
        height: 20 / 14,
      ),

      bodySmall: GoogleFonts.instrumentSans(
        fontSize: 12,
        fontWeight: FontWeight.w400,
        height: 16 / 12,
      ),

      // Labels
      labelLarge: GoogleFonts.instrumentSans(
        fontSize: 14,
        fontWeight: FontWeight.w600,
        height: 18 / 14,
      ),

      labelMedium: GoogleFonts.instrumentSans(
        fontSize: 12,
        fontWeight: FontWeight.w600,
        height: 16 / 12,
      ),

      labelSmall: GoogleFonts.instrumentSans(
        fontSize: 11,
        fontWeight: FontWeight.w500,
        height: 14 / 11,
      ),
    ),
  );

  // dart Theme
  static ThemeData darkTheme = lightTheme.copyWith(
    brightness: .dark,
    scaffoldBackgroundColor: Color(0xFF0D0D12),
    colorScheme: ColorScheme.dark(
      surface: AppColor.lightText,
      onSurface: AppColor.darkGreyText,

      onPrimary: AppColor.darkText,

      outline: AppColor.lightBorder,
    ),
  );

  // Monospace Font
  static TextStyle monoMD = GoogleFonts.splineSansMono(
    fontSize: 12,
    fontWeight: FontWeight.w500,
    height: 16 / 12,
  );
}
