import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

// ui-kit renk paleti
const Color kBackgroundLight = Color(0xFFEEF1F8);
const Color kBackgroundCard = Color(0xFFF2F6FF);
const Color kPrimary = Color(0xFF7553F6);
const Color kPrimaryDark = Color(0xFF5E43D4);
const Color kDarkBlue = Color(0xFF17203A);
const Color kDarkBlueCard = Color(0xFF25254B);
const Color kBorderLight = Color(0xFFDEE3F2);
const Color kShadowLight = Color(0xFF4A5367);
const Color kTextMuted = Color(0xFF6B7280);
const Color kSuccess = Color(0xFF10B981);
const Color kError = Color(0xFFEF4444);

const double kRadiusCard = 20;
const double kRadiusButton = 16;
const double kRadiusNav = 24;

OutlineInputBorder get kInputBorder => OutlineInputBorder(
      borderRadius: BorderRadius.circular(kRadiusButton),
      borderSide: const BorderSide(color: kBorderLight, width: 1),
    );

ThemeData getAppTheme() {
  return ThemeData(
    useMaterial3: true,
    scaffoldBackgroundColor: kBackgroundLight,
    colorScheme: ColorScheme.fromSeed(
      seedColor: kPrimary,
      primary: kPrimary,
      surface: kBackgroundLight,
      brightness: Brightness.light,
      error: kError,
    ),
    textTheme: GoogleFonts.poppinsTextTheme().apply(
      bodyColor: kDarkBlue,
      displayColor: kDarkBlue,
    ),
    appBarTheme: AppBarTheme(
      centerTitle: true,
      elevation: 0,
      backgroundColor: Colors.transparent,
      foregroundColor: kDarkBlue,
      titleTextStyle: GoogleFonts.poppins(
        fontSize: 20,
        fontWeight: FontWeight.w600,
        color: kDarkBlue,
      ),
    ),
    cardTheme: CardThemeData(
      color: Colors.white,
      elevation: 0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(kRadiusCard)),
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        foregroundColor: Colors.white,
        backgroundColor: kPrimary,
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(kRadiusButton)),
        elevation: 0,
        textStyle: GoogleFonts.poppins(fontWeight: FontWeight.w600, fontSize: 16),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: kPrimary,
        side: const BorderSide(color: kBorderLight),
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(kRadiusButton)),
        textStyle: GoogleFonts.poppins(fontWeight: FontWeight.w500, fontSize: 16),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: Colors.white,
      border: kInputBorder,
      enabledBorder: kInputBorder,
      focusedBorder: kInputBorder.copyWith(borderSide: const BorderSide(color: kPrimary, width: 2)),
      errorBorder: kInputBorder.copyWith(borderSide: const BorderSide(color: kError)),
      contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      hintStyle: GoogleFonts.poppins(color: kTextMuted),
    ),
  );
}
