import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers.dart';
import '../../diagnostics/domain/diagnostic_models.dart';

class HistoryController extends AsyncNotifier<List<DiagnosticReportData>> {
  @override
  Future<List<DiagnosticReportData>> build() {
    return ref.watch(reportRepositoryProvider).loadReports();
  }

  Future<void> save(DiagnosticReportData report) async {
    await ref.read(reportRepositoryProvider).saveReport(report);
    ref.invalidateSelf();
    await future;
  }

  Future<void> deleteAll() async {
    await ref.read(reportRepositoryProvider).deleteAllReports();
    state = const AsyncData([]);
  }
}

final historyControllerProvider =
    AsyncNotifierProvider<HistoryController, List<DiagnosticReportData>>(
      HistoryController.new,
    );
