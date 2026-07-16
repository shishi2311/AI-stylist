import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Palette from the hi-fi wireframes: cream / cocoa / dusty rose.
abstract class AppColors {
  static const cream = Color(0xFFFBF4F1);
  static const cocoa = Color(0xFF5C4A4A);
  static const rose = Color(0xFFEFC2CD);
  static const surface = Color(0xFFFFFCFA);
  static const skLight = Color(0xFFF5E9E6);
  static const skDark = Color(0xFFEEDCD8);
  static const camBg = Color(0xFF4E3E40);
  static const camStripe = Color(0xFF57464A);

  static Color cocoaFaded(double opacity) => cocoa.withValues(alpha: opacity);
}

abstract class AppText {
  /// Prata — serif display headings ("hh" in the wireframe).
  static TextStyle heading(double size, {Color color = AppColors.cocoa}) =>
      GoogleFonts.prata(fontSize: size, color: color, letterSpacing: 0.2, height: 1.15);

  /// Karla — body / UI text.
  static TextStyle body(double size,
          {Color? color, FontWeight weight = FontWeight.w400, TextDecoration? decoration}) =>
      GoogleFonts.karla(
          fontSize: size,
          color: color ?? AppColors.cocoa,
          fontWeight: weight,
          decoration: decoration,
          decorationColor: color ?? AppColors.cocoa);

  /// Space Mono — meta labels (counts, percentages, dates).
  static TextStyle mono(double size, {Color? color}) => GoogleFonts.spaceMono(
      fontSize: size, color: color ?? AppColors.cocoaFaded(.5), fontWeight: FontWeight.w500);
}

ThemeData buildTheme() => ThemeData(
      useMaterial3: true,
      scaffoldBackgroundColor: AppColors.cream,
      colorScheme: ColorScheme.fromSeed(
        seedColor: AppColors.cocoa,
        primary: AppColors.cocoa,
        secondary: AppColors.rose,
        surface: AppColors.cream,
      ),
      textTheme: GoogleFonts.karlaTextTheme(),
      splashFactory: InkSparkle.splashFactory,
    );
