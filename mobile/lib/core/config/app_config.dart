/// Environment-based runtime configuration passed via `--dart-define`.
///
/// Never embed Supabase service keys, AI API keys, or secrets in Flutter.
abstract final class AppConfig {
  /// Base URL of the FastAPI backend.
  ///
  /// For physical Android devices over USB, run:
  /// `adb reverse tcp:8000 tcp:8000`
  /// so `http://127.0.0.1:8000` reaches the local FastAPI server directly.
  static const String apiBaseUrl = String.fromEnvironment(
    'REPAIRLENS_API_BASE_URL',
    defaultValue: 'http://127.0.0.1:8000',
  );

  static const Duration connectTimeout = Duration(seconds: 10);
  static const Duration receiveTimeout = Duration(seconds: 15);
}
