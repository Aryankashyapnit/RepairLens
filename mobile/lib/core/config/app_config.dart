/// Environment-based runtime configuration passed via `--dart-define`.
///
/// Never embed Supabase service keys, AI API keys, or secrets in Flutter.
abstract final class AppConfig {
  /// Base URL of the FastAPI backend.
  ///
  /// For cloud beta release APKs/AABs, pass:
  /// `--dart-define=REPAIRLENS_API_BASE_URL=https://<your-cloud-run-url>`
  ///
  /// For physical Android devices over USB, run:
  /// `adb reverse tcp:8000 tcp:8000`
  static const String apiBaseUrl = String.fromEnvironment(
    'REPAIRLENS_API_BASE_URL',
    defaultValue: 'http://127.0.0.1:8000',
  );

  static bool get usesHttps => apiBaseUrl.startsWith('https://');
  static bool get isLocalhost =>
      apiBaseUrl.contains('127.0.0.1') || apiBaseUrl.contains('localhost');

  static const Duration connectTimeout = Duration(seconds: 10);
  static const Duration receiveTimeout = Duration(seconds: 15);
}
