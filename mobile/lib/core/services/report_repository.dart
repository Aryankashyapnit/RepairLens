import '../../features/diagnostics/domain/diagnostic_models.dart';

/// Abstract repository for saving, loading, and exporting diagnostic reports.
abstract interface class ReportRepository {
  Future<List<DiagnosticReportData>> loadReports();
  Future<void> saveReport(DiagnosticReportData report);
  Future<void> deleteAllReports();
  String formatPlainTextHandover(DiagnosticReportData report);
}
