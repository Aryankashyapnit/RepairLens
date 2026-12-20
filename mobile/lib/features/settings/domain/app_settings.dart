import 'package:flutter/material.dart';

@immutable
class AppSettings {
  const AppSettings({
    this.themeMode = ThemeMode.light,
    this.textOnlyDefault = false,
    this.localOnlyHistory = true,
    this.onboardingComplete = false,
  });

  final ThemeMode themeMode;
  final bool textOnlyDefault;
  final bool localOnlyHistory;
  final bool onboardingComplete;

  AppSettings copyWith({
    ThemeMode? themeMode,
    bool? textOnlyDefault,
    bool? localOnlyHistory,
    bool? onboardingComplete,
  }) {
    return AppSettings(
      themeMode: themeMode ?? this.themeMode,
      textOnlyDefault: textOnlyDefault ?? this.textOnlyDefault,
      localOnlyHistory: localOnlyHistory ?? this.localOnlyHistory,
      onboardingComplete: onboardingComplete ?? this.onboardingComplete,
    );
  }
}
