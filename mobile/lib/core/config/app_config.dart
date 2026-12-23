import 'package:flutter/foundation.dart';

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

  /// Optional private beta invite code passed via `--dart-define=REPAIRLENS_BETA_INVITE=...`.
  static const String betaInviteCode = String.fromEnvironment(
    'REPAIRLENS_BETA_INVITE',
    defaultValue: '',
  );

  static bool get usesHttps => apiBaseUrl.startsWith('https://');
  static bool get isLocalhost =>
      apiBaseUrl.contains('127.0.0.1') || apiBaseUrl.contains('localhost');

  /// Prevents release builds from silently falling back to localhost.
  static bool get isCloudConfigured =>
      !kReleaseMode || (usesHttps && !isLocalhost);

  static const Duration connectTimeout = Duration(seconds: 10);
  static const Duration receiveTimeout = Duration(seconds: 15);
}
