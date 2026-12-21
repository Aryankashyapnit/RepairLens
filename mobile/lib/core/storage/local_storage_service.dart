import 'package:shared_preferences/shared_preferences.dart';

/// Key-value local persistence for settings, onboarding, and local history.
class LocalStorageService {
  LocalStorageService(this._prefs);

  final SharedPreferences _prefs;

  static const keyOnboardingComplete = 'repairlens_onboarding_complete';
  static const keyThemeMode = 'repairlens_theme_mode';
  static const keyTextOnlyDefault = 'repairlens_text_only_default';
  static const keyLocalOnlyHistory = 'repairlens_local_only_history';
  static const keyHistoryEntries = 'repairlens_history_entries';

  bool get isOnboardingComplete =>
      _prefs.getBool(keyOnboardingComplete) ?? false;

  Future<void> setOnboardingComplete(bool value) async {
    await _prefs.setBool(keyOnboardingComplete, value);
  }

  String get themeMode => _prefs.getString(keyThemeMode) ?? 'light';

  Future<void> setThemeMode(String value) async {
    await _prefs.setString(keyThemeMode, value);
  }

  bool get textOnlyDefault => _prefs.getBool(keyTextOnlyDefault) ?? false;

  Future<void> setTextOnlyDefault(bool value) async {
    await _prefs.setBool(keyTextOnlyDefault, value);
  }

  bool get localOnlyHistory => _prefs.getBool(keyLocalOnlyHistory) ?? true;

  Future<void> setLocalOnlyHistory(bool value) async {
    await _prefs.setBool(keyLocalOnlyHistory, value);
  }

  String? get historyJson => _prefs.getString(keyHistoryEntries);

  Future<void> setHistoryJson(String json) async {
    await _prefs.setString(keyHistoryEntries, json);
  }

  Future<void> clearHistory() async {
    await _prefs.remove(keyHistoryEntries);
  }
}
