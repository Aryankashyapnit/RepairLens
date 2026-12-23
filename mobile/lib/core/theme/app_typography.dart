import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'app_colors.dart';

TextTheme buildRepairLensTextTheme(RepairLensPalette palette) {
  final fontFamily = GoogleFonts.plusJakartaSans().fontFamily;
  final base = ThemeData(
    brightness: palette == RepairLensPalette.dark
        ? Brightness.dark
        : Brightness.light,
  ).textTheme.apply(fontFamily: fontFamily);

  return base.copyWith(
    displaySmall: base.displaySmall?.copyWith(
      fontFamily: fontFamily,
      fontSize: 28,
      fontWeight: FontWeight.w800,
      height: 1.18,
      letterSpacing: -0.6,
      color: palette.textPrimary,
    ),
    headlineSmall: base.headlineSmall?.copyWith(
      fontFamily: fontFamily,
      fontSize: 22,
      fontWeight: FontWeight.w700,
      height: 1.25,
      letterSpacing: -0.4,
      color: palette.textPrimary,
    ),
    titleLarge: base.titleLarge?.copyWith(
      fontFamily: fontFamily,
      fontSize: 18,
      fontWeight: FontWeight.w700,
      height: 1.3,
      letterSpacing: -0.2,
      color: palette.textPrimary,
    ),
    titleMedium: base.titleMedium?.copyWith(
      fontFamily: fontFamily,
      fontSize: 16,
      fontWeight: FontWeight.w600,
      height: 1.35,
      letterSpacing: -0.15,
      color: palette.textPrimary,
    ),
    bodyMedium: base.bodyMedium?.copyWith(
      fontFamily: fontFamily,
      fontSize: 14,
      fontWeight: FontWeight.w400,
      height: 1.5,
      color: palette.textSecondary,
    ),
    bodySmall: base.bodySmall?.copyWith(
      fontFamily: fontFamily,
      fontSize: 13,
      fontWeight: FontWeight.w400,
      height: 1.45,
      color: palette.textSecondary,
    ),
    labelLarge: base.labelLarge?.copyWith(
      fontFamily: fontFamily,
      fontSize: 14,
      fontWeight: FontWeight.w600,
      height: 1.2,
      color: palette.textPrimary,
    ),
    labelMedium: base.labelMedium?.copyWith(
      fontFamily: fontFamily,
      fontSize: 12,
      fontWeight: FontWeight.w600,
      height: 1.2,
      letterSpacing: 0.1,
      color: palette.textPrimary,
    ),
    labelSmall: base.labelSmall?.copyWith(
      fontFamily: fontFamily,
      fontSize: 11,
      fontWeight: FontWeight.w600,
      height: 1.25,
      letterSpacing: 0.5,
      color: palette.textMuted,
    ),
  );
}
