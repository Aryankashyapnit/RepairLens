import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../features/history/data/history_repository.dart';
import 'config/app_config.dart';
import 'network/api_client.dart';
import 'network/dio_client.dart';
import 'services/diagnostic_engine_client.dart';
import 'services/diagnostic_repository.dart';
import 'services/report_repository.dart';
import 'services/session_repository.dart';
import 'services/vision_analysis_service.dart';
import 'storage/local_storage_service.dart';
import 'storage/secure_storage_service.dart';

final localStorageProvider = Provider<LocalStorageService>((ref) {
  throw UnimplementedError('localStorageProvider must be overridden in main()');
});

final secureStorageProvider = Provider<SecureStorageService>(
  (ref) => SecureStorageService(),
);

final dioProvider = Provider<Dio>(
  (ref) => createRepairLensDio(baseUrl: AppConfig.apiBaseUrl),
);

final apiClientProvider = Provider<RepairLensApiClient>(
  (ref) => RepairLensApiClient(dio: ref.watch(dioProvider)),
);

final backendHealthProvider = FutureProvider<BackendHealth>(
  (ref) => ref.watch(apiClientProvider).checkHealth(),
);

final diagnosticEngineClientProvider = Provider<DiagnosticEngineClient>(
  (ref) => const UnavailableDiagnosticEngineClient(),
);

final visionAnalysisServiceProvider = Provider<VisionAnalysisService>(
  (ref) => const UnavailableVisionAnalysisService(),
);

final diagnosticRepositoryProvider = Provider<DiagnosticRepository>(
  (ref) => const HonestPlaceholderDiagnosticRepository(),
);

final sessionRepositoryProvider = Provider<SessionRepository>(
  (ref) => const LocalOnlySessionRepository(),
);

final reportRepositoryProvider = Provider<ReportRepository>(
  (ref) => LocalReportRepository(ref.watch(localStorageProvider)),
);
