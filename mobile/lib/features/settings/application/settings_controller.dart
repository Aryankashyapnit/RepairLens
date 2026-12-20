import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers.dart';
import '../domain/app_settings.dart';

class SettingsController extends Notifier<AppSettings> {
  @override
  AppSettings build() {
    final storage = ref.watch(localStorageProvider);
    final rawTheme = storage.themeMode;
    final themeMode = switch (rawTheme) {
      'dark' => ThemeMode.dark,
      'system' => ThemeMode.system,
      _ => ThemeMode.light,
    };
    return AppSettings(
      themeMode: themeMode,
      textOnlyDefault: storage.textOnlyDefault,
      localOnlyHistory: storage.localOnlyHistory,
      onboardingComplete: storage.isOnboardingComplete,
    );
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    final raw = switch (mode) {
      ThemeMode.dark => 'dark',
      ThemeMode.system => 'system',
      ThemeMode.light => 'light',
    };
    await ref.read(localStorageProvider).setThemeMode(raw);
    state = state.copyWith(themeMode: mode);
  }

  Future<void> setTextOnlyDefault(bool value) async {
    await ref.read(localStorageProvider).setTextOnlyDefault(value);
    state = state.copyWith(textOnlyDefault: value);
  }

  Future<void> setLocalOnlyHistory(bool value) async {
    await ref.read(localStorageProvider).setLocalOnlyHistory(value);
    state = state.copyWith(localOnlyHistory: value);
  }

  Future<void> completeOnboarding() async {
    await ref.read(localStorageProvider).setOnboardingComplete(true);
    state = state.copyWith(onboardingComplete: true);
  }
}

final settingsControllerProvider =
    NotifierProvider<SettingsController, AppSettings>(SettingsController.new);
