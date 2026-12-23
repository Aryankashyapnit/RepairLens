import 'package:dio/dio.dart';

import '../../features/diagnostics/domain/diagnostic_models.dart';
import '../config/app_config.dart';

class ApiException implements Exception {
  const ApiException({
    required this.message,
    this.code = 'network_error',
    this.statusCode,
  });

  final String message;
  final String code;
  final int? statusCode;

  bool get isSafetyStop => code == 'critical_safety_stop';
  bool get isUnauthorized => statusCode == 401;
  bool get isNotFound => statusCode == 404;

  @override
  String toString() => 'ApiException($code, $statusCode): $message';
}

class BackendHealth {
  const BackendHealth({
    required this.status,
    required this.version,
    required this.supabaseStatus,
    required this.engineStatus,
    required this.aiStatus,
  });

  final String status;
  final String version;
  final String supabaseStatus;
  final String engineStatus;
  final String aiStatus;

  factory BackendHealth.fromJson(Map<String, dynamic> json) {
    final integrations =
        (json['integrations'] as Map<String, dynamic>?) ?? const {};
    return BackendHealth(
      status: (json['status'] as String?) ?? 'unknown',
      version: (json['version'] as String?) ?? 'unknown',
      supabaseStatus: (integrations['supabase'] as String?) ?? 'not_connected',
      engineStatus: (integrations['cpp_engine'] as String?) ?? 'not_connected',
      aiStatus: (integrations['ai_gemini'] as String?) ?? 'not_enabled',
    );
  }
}

class BackendSessionCreated {
  const BackendSessionCreated({
    required this.sessionId,
    required this.sessionToken,
    required this.status,
    required this.expiresAt,
  });

  final String sessionId;
  final String sessionToken;
  final String status;
  final DateTime expiresAt;
}

class BackendSafetyResult {
  const BackendSafetyResult({
    required this.status,
    required this.safetyCheckPassed,
    required this.triggeredHazards,
    required this.emergencySteps,
    required this.nextStep,
  });

  final String status;
  final bool safetyCheckPassed;
  final List<String> triggeredHazards;
  final List<String> emergencySteps;
  final String nextStep;
}

class BackendTurnResult {
  const BackendTurnResult({
    required this.status,
    required this.turnIndex,
    required this.assistantMessage,
    required this.triggeredHazards,
    required this.readyForReport,
  });

  final String status;
  final int turnIndex;
  final String assistantMessage;
  final List<String> triggeredHazards;
  final bool readyForReport;
}

/// Real Dio API client for RepairLens FastAPI backend (`/api/v1`).
class RepairLensApiClient {
  RepairLensApiClient({Dio? dio})
    : _dio =
          dio ??
          Dio(
            BaseOptions(
              baseUrl: AppConfig.apiBaseUrl,
              connectTimeout: AppConfig.connectTimeout,
              receiveTimeout: AppConfig.receiveTimeout,
              headers: const {
                'Accept': 'application/json',
                'Content-Type': 'application/json',
              },
            ),
          );

  final Dio _dio;

  Options _authOptions(String token) =>
      Options(headers: {'Authorization': 'Bearer $token'});

  ApiException _mapError(DioException e) {
    final statusCode = e.response?.statusCode;
    final data = e.response?.data;
    if (data is Map<String, dynamic> && data['error'] is Map<String, dynamic>) {
      final err = data['error'] as Map<String, dynamic>;
      return ApiException(
        message: (err['message'] as String?) ?? 'Request failed.',
        code: (err['code'] as String?) ?? 'api_error',
        statusCode: statusCode,
      );
    }
    if (statusCode == 502 || statusCode == 503) {
      return ApiException(
        message:
            'Cloud diagnostic server is waking up from sleep. Please wait a few seconds and retry.',
        code: 'service_waking',
        statusCode: statusCode,
      );
    }
    if (e.type == DioExceptionType.connectionTimeout ||
        e.type == DioExceptionType.receiveTimeout ||
        e.type == DioExceptionType.sendTimeout) {
      return const ApiException(
        message:
            'Backend request timed out (cloud server may be waking up from sleep). Please retry in a moment.',
        code: 'timeout',
      );
    }
    return const ApiException(
      message: 'Unable to reach RepairLens backend right now.',
      code: 'network_error',
    );
  }

  Future<T> _withColdStartRetry<T>(Future<T> Function() fn) async {
    try {
      return await fn();
    } on DioException catch (e) {
      final code = e.response?.statusCode;
      final isColdStart =
          code == 502 ||
          code == 503 ||
          e.type == DioExceptionType.connectionTimeout ||
          e.type == DioExceptionType.receiveTimeout;
      if (!isColdStart) rethrow;
      await Future<void>.delayed(const Duration(seconds: 2));
      return await fn();
    }
  }

  Future<BackendHealth> checkHealth() async {
    try {
      final res = await _withColdStartRetry(
        () => _dio.get<Map<String, dynamic>>('/api/v1/health'),
      );
      return BackendHealth.fromJson(res.data ?? const {});
    } on DioException catch (e) {
      throw _mapError(e);
    }
  }

  Future<BackendSessionCreated> createSession({
    required DiagnosticInputMode inputMode,
    String deviceCategory = 'auto',
    String? initialPrompt,
    String? userInviteCode,
  }) async {
    if (!AppConfig.isCloudConfigured) {
      throw const ApiException(
        message:
            'Release build requires --dart-define=REPAIRLENS_API_BASE_URL=https://...',
        code: 'cloud_url_required',
      );
    }
    try {
      final res = await _dio.post<Map<String, dynamic>>(
        '/api/v1/sessions',
        data: {
          'input_mode': inputMode == DiagnosticInputMode.cameraAndText
              ? 'camera_and_text'
              : 'text_only',
          'device_category': deviceCategory,
          if (initialPrompt != null && initialPrompt.trim().isNotEmpty)
            'initial_prompt': initialPrompt.trim(),
        },
        options: (userInviteCode != null && userInviteCode.trim().isNotEmpty)
            ? Options(headers: {'X-Beta-Invite': userInviteCode.trim()})
            : null,
      );
      final data = res.data!;
      return BackendSessionCreated(
        sessionId: data['session_id'] as String,
        sessionToken: data['session_token'] as String,
        status: data['status'] as String,
        expiresAt: DateTime.parse(data['expires_at'] as String),
      );
    } on DioException catch (e) {
      throw _mapError(e);
    }
  }

  Future<BackendSafetyResult> submitSafety({
    required String sessionId,
    required String sessionToken,
    bool batterySwelling = false,
    bool smokeOrSparks = false,
    bool idleOverheating = false,
    bool liquidExposure = false,
    bool exposedGlass = false,
    bool electricalShock = false,
    bool exposedWiring = false,
    bool gasOrRefrigerant = false,
    bool movingParts = false,
    String additionalNotes = '',
  }) async {
    try {
      final res = await _dio.post<Map<String, dynamic>>(
        '/api/v1/sessions/$sessionId/safety',
        data: {
          'battery_swelling': batterySwelling,
          'smoke_or_sparks': smokeOrSparks,
          'idle_overheating': idleOverheating,
          'liquid_exposure': liquidExposure,
          'exposed_glass': exposedGlass,
          'electrical_shock': electricalShock,
          'exposed_wiring': exposedWiring,
          'gas_or_refrigerant': gasOrRefrigerant,
          'moving_parts': movingParts,
          'additional_notes': additionalNotes,
        },
        options: _authOptions(sessionToken),
      );
      final data = res.data!;
      return BackendSafetyResult(
        status: data['status'] as String,
        safetyCheckPassed: data['safety_check_passed'] as bool,
        triggeredHazards: List<String>.from(
          (data['triggered_hazards'] as List?) ?? const [],
        ),
        emergencySteps: List<String>.from(
          (data['emergency_steps'] as List?) ?? const [],
        ),
        nextStep: data['next_step'] as String,
      );
    } on DioException catch (e) {
      throw _mapError(e);
    }
  }

  Future<void> identifyDevice({
    required String sessionId,
    required String sessionToken,
    String deviceCategory = 'auto',
    required String brand,
    required String model,
    bool isManualEntry = false,
    bool isUnknownDevice = false,
  }) async {
    try {
      await _dio.post<Map<String, dynamic>>(
        '/api/v1/sessions/$sessionId/device',
        data: {
          'device_category': deviceCategory,
          'brand': brand,
          'model': model,
          'is_manual_entry': isManualEntry,
          'is_unknown_device': isUnknownDevice,
        },
        options: _authOptions(sessionToken),
      );
    } on DioException catch (e) {
      throw _mapError(e);
    }
  }

  Future<void> submitSymptoms({
    required String sessionId,
    required String sessionToken,
    required List<String> symptomIds,
    required String freeText,
  }) async {
    try {
      await _dio.post<Map<String, dynamic>>(
        '/api/v1/sessions/$sessionId/symptoms',
        data: {'symptom_ids': symptomIds, 'free_text': freeText},
        options: _authOptions(sessionToken),
      );
    } on DioException catch (e) {
      throw _mapError(e);
    }
  }

  Future<Map<String, dynamic>> uploadMedia({
    required String sessionId,
    required String sessionToken,
    required String filePath,
    required bool consentConfirmed,
    String scanMode = 'device',
  }) async {
    try {
      final formData = FormData.fromMap({
        'consent_confirmed': consentConfirmed.toString(),
        'scan_mode': scanMode,
        'file': await MultipartFile.fromFile(filePath),
      });
      final res = await _dio.post<Map<String, dynamic>>(
        '/api/v1/sessions/$sessionId/media',
        data: formData,
        options: _authOptions(sessionToken),
      );
      return res.data ?? const {};
    } on DioException catch (e) {
      throw _mapError(e);
    }
  }

  Future<BackendTurnResult> submitTurn({
    required String sessionId,
    required String sessionToken,
    required String message,
    String? questionId,
    String? selectedOptionId,
  }) async {
    try {
      final res = await _dio.post<Map<String, dynamic>>(
        '/api/v1/sessions/$sessionId/turns',
        data: {
          'message': message,
          'question_id': ?questionId,
          'selected_option_id': ?selectedOptionId,
        },
        options: _authOptions(sessionToken),
      );
      final data = res.data!;
      return BackendTurnResult(
        status: data['status'] as String,
        turnIndex: data['turn_index'] as int,
        assistantMessage: data['assistant_message'] as String,
        triggeredHazards: List<String>.from(
          (data['triggered_hazards'] as List?) ?? const [],
        ),
        readyForReport: data['ready_for_report'] as bool,
      );
    } on DioException catch (e) {
      throw _mapError(e);
    }
  }

  Future<DiagnosticReportData> getReport({
    required String sessionId,
    required String sessionToken,
  }) async {
    try {
      final res = await _dio.get<Map<String, dynamic>>(
        '/api/v1/sessions/$sessionId/report',
        options: _authOptions(sessionToken),
      );
      final data = res.data!;
      final rawCauses = (data['possible_causes'] as List?) ?? const [];
      final statusStr = data['status'] as String;
      final sessionStatus = switch (statusStr) {
        'critical_stop' => DiagnosticSessionStatus.criticalStop,
        'completed' => DiagnosticSessionStatus.draft,
        _ => DiagnosticSessionStatus.serviceUnavailable,
      };
      return DiagnosticReportData(
        id: data['report_id'] as String,
        createdAt: DateTime.parse(data['generated_at'] as String),
        device: DeviceSelection(
          brand: (data['device_brand'] as String?) ?? 'Unknown',
          model: (data['device_model'] as String?) ?? 'Unspecified device',
        ),
        inputMode: data['input_mode'] == 'camera_and_text'
            ? DiagnosticInputMode.cameraAndText
            : DiagnosticInputMode.textOnly,
        safetyCheckPassed: data['safety_check_passed'] as bool,
        status: sessionStatus,
        confirmedObservations: List<String>.from(
          (data['confirmed_observations'] as List?) ?? const [],
        ),
        possibleFaults: rawCauses
            .whereType<Map<String, dynamic>>()
            .map(
              (c) => DiagnosticFinding(
                ruleId: c['rule_id'] as String,
                probableCause: c['probable_cause'] as String,
                severity: c['severity'] as String,
                recommendedChecks: List<String>.from(
                  (c['recommended_checks'] as List?) ?? const [],
                ),
              ),
            )
            .toList(),
        serviceNotice: data['service_notice'] as String?,
        userNotes: (data['ai_summary'] as String?) ?? '',
      );
    } on DioException catch (e) {
      throw _mapError(e);
    }
  }

  Future<void> submitFeedback({
    required String sessionId,
    required String sessionToken,
    required bool helpful,
    String comment = '',
  }) async {
    try {
      await _dio.post<Map<String, dynamic>>(
        '/api/v1/sessions/$sessionId/feedback',
        data: {'helpful': helpful, 'comment': comment},
        options: _authOptions(sessionToken),
      );
    } on DioException catch (e) {
      throw _mapError(e);
    }
  }

  Future<void> deleteSession({
    required String sessionId,
    required String sessionToken,
  }) async {
    try {
      await _dio.delete<Map<String, dynamic>>(
        '/api/v1/sessions/$sessionId',
        options: _authOptions(sessionToken),
      );
    } on DioException catch (e) {
      throw _mapError(e);
    }
  }
}
