import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppColors {
  // Exact colors from Figma
  static const primary       = Color(0xFF044937); // dark green bg
  static const primaryDark   = Color(0xFF022E23); // darker green
  static const primaryLight  = Color(0xFF0A6B50); // lighter green
  static const accent        = Color(0xFFABCC58); // yellow-green buttons
  static const formColor     = Color(0xFFD3CACA); // form/card color

  static const bgDark        = Color(0xFF044937);
  static const bgCard        = Color(0xFF033D2F);
  static const bgCardLight   = Color(0xFF055A44);
  static const bgLight       = Color(0xFF044937);
  static const bgCardWhite   = Color(0xFFD3CACA);

  static const danger        = Color(0xFFE53935);
  static const warning       = Color(0xFFFFA726);
  static const success       = Color(0xFFABCC58);
  static const info          = Color(0xFF4FC3F7);

  static const textPrimary   = Color(0xFFFFFFFF);
  static const textSecondary = Color(0xFFB0BEC5);
  static const textDark      = Color(0xFF044937);
  static const textMuted     = Color(0xFF78909C);
  static const urduText      = Color(0xFFCFD8DC);

  static const divider       = Color(0xFF0A5C45);
  static const lowStock      = Color(0xFFE53935);
  static const onTime        = Color(0xFFABCC58);
  static const missed        = Color(0xFFE53935);
  static const buttonText    = Color(0xFF044937);
}

class AppTheme {
  static ThemeData get dark => ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    scaffoldBackgroundColor: AppColors.bgDark,
    colorScheme: const ColorScheme.dark(
      primary: AppColors.accent,
      secondary: AppColors.accent,
      surface: AppColors.bgCard,
      error: AppColors.danger,
    ),
    textTheme: _textTheme(AppColors.textPrimary),
    appBarTheme: AppBarTheme(
      backgroundColor: AppColors.bgDark,
      elevation: 0,
      centerTitle: true,
      iconTheme: const IconThemeData(color: AppColors.textPrimary),
      titleTextStyle: GoogleFonts.poppins(
        color: AppColors.textPrimary,
        fontSize: 18,
        fontWeight: FontWeight.w600,
      ),
    ),
    bottomNavigationBarTheme: const BottomNavigationBarThemeData(
      backgroundColor: AppColors.bgCard,
      selectedItemColor: AppColors.accent,
      unselectedItemColor: AppColors.textSecondary,
      type: BottomNavigationBarType.fixed,
      elevation: 8,
    ),
    cardTheme: CardThemeData(
      color: AppColors.bgCard,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: AppColors.divider, width: 1),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: AppColors.formColor,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide.none,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide.none,
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: AppColors.accent, width: 2),
      ),
      hintStyle: GoogleFonts.poppins(color: Color(0xFF044937), fontSize: 14),
      labelStyle: GoogleFonts.poppins(color: Color(0xFF044937), fontSize: 14),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: AppColors.accent,
        foregroundColor: AppColors.buttonText,
        elevation: 0,
        padding: const EdgeInsets.symmetric(vertical: 16),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        textStyle: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.w600),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: AppColors.accent,
        side: const BorderSide(color: AppColors.accent),
        padding: const EdgeInsets.symmetric(vertical: 14),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        textStyle: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.w600),
      ),
    ),
  );

  static ThemeData get light => dark; // same theme for both

  static TextTheme _textTheme(Color base) => TextTheme(
    displayLarge:   GoogleFonts.poppins(fontSize: 32, fontWeight: FontWeight.w700, color: base),
    displayMedium:  GoogleFonts.poppins(fontSize: 26, fontWeight: FontWeight.w700, color: base),
    headlineLarge:  GoogleFonts.poppins(fontSize: 22, fontWeight: FontWeight.w600, color: base),
    headlineMedium: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.w600, color: base),
    titleLarge:     GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.w600, color: base),
    titleMedium:    GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.w500, color: base),
    bodyLarge:      GoogleFonts.poppins(fontSize: 15, fontWeight: FontWeight.w400, color: base),
    bodyMedium:     GoogleFonts.poppins(fontSize: 13, fontWeight: FontWeight.w400, color: base),
    bodySmall:      GoogleFonts.poppins(fontSize: 12, fontWeight: FontWeight.w400, color: base),
    labelLarge:     GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.w600, color: base),
  );
}
