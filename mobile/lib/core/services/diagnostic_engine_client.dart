import '../../features/diagnostics/domain/diagnostic_models.dart';

/// Abstract client for Komal's C++ rule-based diagnostic engine (via FastAPI).
abstract interface class DiagnosticEngineClient {
  Future<DiagnosticEngineResponse> evaluate({
    required DeviceSelection device,
    required List<String> symptoms,
    required Map<String, String> questionnaireAnswers,
  });
}

class DiagnosticEngineResponse {
  const DiagnosticEngineResponse({
    required this.isAvailable,
    this.findings = const [],
    this.message,
  });

  final bool isAvailable;
  final List<DiagnosticFinding> findings;
  final String? message;
}

/// Honest placeholder implementation until FastAPI <-> C++ engine integration.
class UnavailableDiagnosticEngineClient implements DiagnosticEngineClient {
  const UnavailableDiagnosticEngineClient();

  @override
  Future<DiagnosticEngineResponse> evaluate({
    required DeviceSelection device,
    required List<String> symptoms,
    required Map<String, String> questionnaireAnswers,
  }) async {
    return const DiagnosticEngineResponse(
      isAvailable: false,
      message: 'Rule-based diagnostic engine is not connected yet. Your confirmed observations have been recorded without fabricating diagnostic results.',
    );
  }
}
