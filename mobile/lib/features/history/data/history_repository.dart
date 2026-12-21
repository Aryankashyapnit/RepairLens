import 'dart:convert';

import '../../../core/services/report_repository.dart';
import '../../../core/storage/local_storage_service.dart';
import '../../diagnostics/domain/diagnostic_models.dart';

class LocalReportRepository implements ReportRepository {
  LocalReportRepository(this._storage);

  final LocalStorageService _storage;

  @override
  Future<List<DiagnosticReportData>> loadReports() async {
    final raw = _storage.historyJson;
    if (raw == null || raw.isEmpty) return const [];
    try {
      final decoded = jsonDecode(raw) as List<dynamic>;
      return decoded
          .whereType<Map<String, dynamic>>()
          .map(DiagnosticReportData.fromJson)
          .toList();
    } catch (_) {
      return const [];
    }
  }

  @override
  Future<void> saveReport(DiagnosticReportData report) async {
    final current = await loadReports();
    final updated = [report, ...current.where((item) => item.id != report.id)];
    await _storage.setHistoryJson(
      jsonEncode(updated.map((e) => e.toJson()).toList()),
    );
  }

  @override
  Future<void> deleteAllReports() => _storage.clearHistory();

  @override
  String formatPlainTextHandover(DiagnosticReportData report) {
    final buffer = StringBuffer()
      ..writeln('RepairLens Technician Handover Summary')
      ..writeln('Device: ${report.device.brand} ${report.device.model}')
      ..writeln(
        'Input Mode: ${report.inputMode == DiagnosticInputMode.cameraAndText ? 'Camera + Text' : 'Text-only'}',
      )
      ..writeln(
        'Safety Check: ${report.safetyCheckPassed ? 'Passed (0 hazards reported)' : 'CRITICAL HAZARD REPORTED'}',
      )
      ..writeln()
      ..writeln('Confirmed Observations (User-Reported):');
    if (report.confirmedObservations.isEmpty) {
      buffer.writeln('- None recorded');
    } else {
      for (final item in report.confirmedObservations) {
        buffer.writeln('- $item');
      }
    }
    buffer
      ..writeln()
      ..writeln('Possible Faults (Not Confirmed):');
    if (report.possibleFaults.isEmpty) {
      buffer.writeln(
        '- Diagnostic engine not connected yet. Professional inspection recommended.',
      );
    } else {
      for (final fault in report.possibleFaults) {
        buffer.writeln('- ${fault.probableCause} (${fault.severity})');
      }
    }
    if (report.triggeredHazards.isNotEmpty) {
      buffer
        ..writeln()
        ..writeln('Triggered Safety Hazards:');
      for (final hazard in report.triggeredHazards) {
        buffer.writeln('- $hazard');
      }
    }
    if (report.userNotes.trim().isNotEmpty) {
      buffer
        ..writeln()
        ..writeln('Notes for Technician:')
        ..writeln(report.userNotes.trim());
    }
    return buffer.toString();
  }
}
