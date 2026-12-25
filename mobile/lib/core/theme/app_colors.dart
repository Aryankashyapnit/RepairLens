import 'package:flutter/material.dart';

/// RepairLens V3 consumer AI color tokens (warm ivory + terracotta orange).
@immutable
class RepairLensPalette extends ThemeExtension<RepairLensPalette> {
  const RepairLensPalette({
    required this.primary,
    required this.primaryPressed,
    required this.primarySoft,
    required this.background,
    required this.surface,
    required this.surfaceElevated,
    required this.border,
    required this.textPrimary,
    required this.textSecondary,
    required this.textMuted,
    required this.warning,
    required this.warningSurface,
    required this.warningOnSurface,
    required this.critical,
    required this.criticalSurface,
    required this.criticalOnSurface,
    required this.neutralBadgeBg,
    required this.neutralBadgeText,
  });

  final Color primary;
  final Color primaryPressed;
  final Color primarySoft;
  final Color background;
  final Color surface;
  final Color surfaceElevated;
  final Color border;
  final Color textPrimary;
  final Color textSecondary;
  final Color textMuted;
  final Color warning;
  final Color warningSurface;
  final Color warningOnSurface;
  final Color critical;
  final Color criticalSurface;
  final Color criticalOnSurface;
  final Color neutralBadgeBg;
  final Color neutralBadgeText;

  static const light = RepairLensPalette(
    primary: Color(0xFFC34F24),
    primaryPressed: Color(0xFFA23F1A),
    primarySoft: Color(0xFFFBE8D9),
    background: Color(0xFFFAF7F2),
    surface: Color(0xFFFFFFFF),
    surfaceElevated: Color(0xFFF4EFE7),
    border: Color(0xFFE8E1DA),
    textPrimary: Color(0xFF231F1B),
    textSecondary: Color(0xFF667069),
    textMuted: Color(0xFF8C867F),
    warning: Color(0xFFD97706),
    warningSurface: Color(0xFFFEF3C7),
    warningOnSurface: Color(0xFF78350F),
    critical: Color(0xFFB91C1C),
    criticalSurface: Color(0xFFFEE2E2),
    criticalOnSurface: Color(0xFF7F1D1D),
    neutralBadgeBg: Color(0xFFF1ECE5),
    neutralBadgeText: Color(0xFF4A443E),
  );

  static const dark = RepairLensPalette(
    primary: Color(0xFFF29A70),
    primaryPressed: Color(0xFFE07D4F),
    primarySoft: Color(0xFF3A251B),
    background: Color(0xFF151311),
    surface: Color(0xFF211E1A),
    surfaceElevated: Color(0xFF2C2822),
    border: Color(0xFF38322B),
    textPrimary: Color(0xFFF7F1EB),
    textSecondary: Color(0xFFB9B0A7),
    textMuted: Color(0xFF8A8178),
    warning: Color(0xFFF59E0B),
    warningSurface: Color(0xFF382912),
    warningOnSurface: Color(0xFFFDE68A),
    critical: Color(0xFFF87171),
    criticalSurface: Color(0xFF3B1818),
    criticalOnSurface: Color(0xFFFECACA),
    neutralBadgeBg: Color(0xFF2E2924),
    neutralBadgeText: Color(0xFFD8D0C8),
  );

  @override
  RepairLensPalette copyWith({
    Color? primary,
    Color? primaryPressed,
    Color? primarySoft,
    Color? background,
    Color? surface,
    Color? surfaceElevated,
    Color? border,
    Color? textPrimary,
    Color? textSecondary,
    Color? textMuted,
    Color? warning,
    Color? warningSurface,
    Color? warningOnSurface,
    Color? critical,
    Color? criticalSurface,
    Color? criticalOnSurface,
    Color? neutralBadgeBg,
    Color? neutralBadgeText,
  }) {
    return RepairLensPalette(
      primary: primary ?? this.primary,
      primaryPressed: primaryPressed ?? this.primaryPressed,
      primarySoft: primarySoft ?? this.primarySoft,
      background: background ?? this.background,
      surface: surface ?? this.surface,
      surfaceElevated: surfaceElevated ?? this.surfaceElevated,
      border: border ?? this.border,
      textPrimary: textPrimary ?? this.textPrimary,
      textSecondary: textSecondary ?? this.textSecondary,
      textMuted: textMuted ?? this.textMuted,
      warning: warning ?? this.warning,
      warningSurface: warningSurface ?? this.warningSurface,
      warningOnSurface: warningOnSurface ?? this.warningOnSurface,
      critical: critical ?? this.critical,
      criticalSurface: criticalSurface ?? this.criticalSurface,
      criticalOnSurface: criticalOnSurface ?? this.criticalOnSurface,
      neutralBadgeBg: neutralBadgeBg ?? this.neutralBadgeBg,
      neutralBadgeText: neutralBadgeText ?? this.neutralBadgeText,
    );
  }

  @override
  RepairLensPalette lerp(ThemeExtension<RepairLensPalette>? other, double t) {
    if (other is! RepairLensPalette) return this;
    return RepairLensPalette(
      primary: Color.lerp(primary, other.primary, t)!,
      primaryPressed: Color.lerp(primaryPressed, other.primaryPressed, t)!,
      primarySoft: Color.lerp(primarySoft, other.primarySoft, t)!,
      background: Color.lerp(background, other.background, t)!,
      surface: Color.lerp(surface, other.surface, t)!,
      surfaceElevated: Color.lerp(surfaceElevated, other.surfaceElevated, t)!,
      border: Color.lerp(border, other.border, t)!,
      textPrimary: Color.lerp(textPrimary, other.textPrimary, t)!,
      textSecondary: Color.lerp(textSecondary, other.textSecondary, t)!,
      textMuted: Color.lerp(textMuted, other.textMuted, t)!,
      warning: Color.lerp(warning, other.warning, t)!,
      warningSurface: Color.lerp(warningSurface, other.warningSurface, t)!,
      warningOnSurface:
          Color.lerp(warningOnSurface, other.warningOnSurface, t)!,
      critical: Color.lerp(critical, other.critical, t)!,
      criticalSurface: Color.lerp(criticalSurface, other.criticalSurface, t)!,
      criticalOnSurface:
          Color.lerp(criticalOnSurface, other.criticalOnSurface, t)!,
      neutralBadgeBg: Color.lerp(neutralBadgeBg, other.neutralBadgeBg, t)!,
      neutralBadgeText:
          Color.lerp(neutralBadgeText, other.neutralBadgeText, t)!,
    );
  }
}

extension RepairLensThemeContext on BuildContext {
  RepairLensPalette get palette =>
      Theme.of(this).extension<RepairLensPalette>() ?? RepairLensPalette.light;
}
