import 'package:dio/dio.dart';

/// HTTP client prepared for future FastAPI backend integration.
/// No base URL, API keys, or live network calls are configured in V1 UI review.
Dio createRepairLensDio({String baseUrl = ''}) {
  return Dio(
    BaseOptions(
      baseUrl: baseUrl,
      connectTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 15),
      headers: const {
        'Accept': 'application/json',
        'Content-Type': 'application/json',
      },
    ),
  );
}
