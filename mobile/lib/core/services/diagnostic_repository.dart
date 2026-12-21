import '../../features/diagnostics/domain/diagnostic_models.dart';

/// Abstract repository coordinating a diagnostic evaluation request.
abstract interface class DiagnosticRepository {
  Future<DiagnosticReportData> runDiagnostic({
    required DeviceSelection device,
    required DiagnosticInputMode inputMode,
    required bool safetyCheckPassed,
    required List<String> confirmedObservations,
    required Map<String, String> answers,
    required String userNotes,
  });
}

class HonestPlaceholderDiagnosticRepository implements DiagnosticRepository {
  const HonestPlaceholderDiagnosticRepository();

  @override
  Future<DiagnosticReportData> runDiagnostic({
    required DeviceSelection device,
    required DiagnosticInputMode inputMode,
    required bool safetyCheckPassed,
    required List<String> confirmedObservations,
    required Map<String, String> answers,
    required String userNotes,
  }) async {
    return DiagnosticReportData(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      createdAt: DateTime.now(),
      device: device,
      inputMode: inputMode,
      safetyCheckPassed: safetyCheckPassed,
      status: DiagnosticSessionStatus.serviceUnavailable,
      confirmedObservations: confirmedObservations,
      possibleFaults: const [],
      userNotes: userNotes,
      serviceNotice: 'Live diagnostic engine and AI analysis are not connected in this V1 UI build. No synthetic faults or certainty percentages are shown.',
    );
  }
}
