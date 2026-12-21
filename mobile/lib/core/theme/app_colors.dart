import 'package:flutter/material.dart';

/// Semantic color tokens derived from `docs/design-system.md`.
/// Supports both light and dark modes via [RepairLensPalette].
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
    primary: Color(0xFF176B61),
    primaryPressed: Color(0xFF11524A),
    primarySoft: Color(0xFFE6F2F0),
    background: Color(0xFFF5F8F6),
    surface: Color(0xFFFFFFFF),
    surfaceElevated: Color(0xFFF0F4F2),
    border: Color(0xFFDCE4E1),
    textPrimary: Color(0xFF182A2C),
    textSecondary: Color(0xFF526669),
    textMuted: Color(0xFF7A8D90),
    warning: Color(0xFFE9B949),
    warningSurface: Color(0xFFFDF6E2),
    warningOnSurface: Color(0xFF4A3500),
    critical: Color(0xFFDC2626),
    criticalSurface: Color(0xFFFEECEB),
    criticalOnSurface: Color(0xFF991B1B),
    neutralBadgeBg: Color(0xFFE8EFF0),
    neutralBadgeText: Color(0xFF2D4245),
  );

  static const dark = RepairLensPalette(
    primary: Color(0xFF3BA396),
    primaryPressed: Color(0xFF2C877C),
    primarySoft: Color(0xFF163632),
    background: Color(0xFF0F1717),
    surface: Color(0xFF162222),
    surfaceElevated: Color(0xFF1E2E2E),
    border: Color(0xFF2B3E3E),
    textPrimary: Color(0xFFE9F0EF),
    textSecondary: Color(0xFFA3B7B8),
    textMuted: Color(0xFF6E8687),
    warning: Color(0xFFF0C65E),
    warningSurface: Color(0xFF332910),
    warningOnSurface: Color(0xFFF7DF9C),
    critical: Color(0xFFF87171),
    criticalSurface: Color(0xFF3B1616),
    criticalOnSurface: Color(0xFFFCA5A5),
    neutralBadgeBg: Color(0xFF223333),
    neutralBadgeText: Color(0xFFC6D5D5),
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
  RepairLensPalette lerp(
    covariant ThemeExtension<RepairLensPalette>? other,
    double t,
  ) {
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
      warningOnSurface: Color.lerp(
        warningOnSurface,
        other.warningOnSurface,
        t,
      )!,
      critical: Color.lerp(critical, other.critical, t)!,
      criticalSurface: Color.lerp(criticalSurface, other.criticalSurface, t)!,
      criticalOnSurface: Color.lerp(
        criticalOnSurface,
        other.criticalOnSurface,
        t,
      )!,
      neutralBadgeBg: Color.lerp(neutralBadgeBg, other.neutralBadgeBg, t)!,
      neutralBadgeText: Color.lerp(
        neutralBadgeText,
        other.neutralBadgeText,
        t,
      )!,
    );
  }
}

extension RepairLensThemeContext on BuildContext {
  RepairLensPalette get palette =>
      Theme.of(this).extension<RepairLensPalette>() ?? RepairLensPalette.light;
}
