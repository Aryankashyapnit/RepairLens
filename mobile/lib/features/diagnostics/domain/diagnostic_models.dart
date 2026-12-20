import 'package:freezed_annotation/freezed_annotation.dart';

part 'diagnostic_models.freezed.dart';
part 'diagnostic_models.g.dart';

enum DiagnosticInputMode { textOnly, cameraAndText }

enum DiagnosticSessionStatus {
  draft,
  handoverReady,
  criticalStop,
  serviceUnavailable,
}

enum SafetyHazardAnswer { unanswered, yes, no }

@freezed
sealed class DeviceSelection with _$DeviceSelection {
  const factory DeviceSelection({
    required String brand,
    required String model,
    @Default(false) bool isManualEntry,
  }) = _DeviceSelection;

  factory DeviceSelection.fromJson(Map<String, dynamic> json) =>
      _$DeviceSelectionFromJson(json);
}

@freezed
sealed class SafetyHazardItem with _$SafetyHazardItem {
  const factory SafetyHazardItem({
    required String id,
    required String title,
    required String subtitle,
    @Default(false) bool isCritical,
  }) = _SafetyHazardItem;

  factory SafetyHazardItem.fromJson(Map<String, dynamic> json) =>
      _$SafetyHazardItemFromJson(json);
}

@freezed
sealed class DiagnosticFinding with _$DiagnosticFinding {
  const factory DiagnosticFinding({
    required String ruleId,
    required String probableCause,
    required String severity,
    @Default(<String>[]) List<String> recommendedChecks,
  }) = _DiagnosticFinding;

  factory DiagnosticFinding.fromJson(Map<String, dynamic> json) =>
      _$DiagnosticFindingFromJson(json);
}

@freezed
sealed class DiagnosticReportData with _$DiagnosticReportData {
  const factory DiagnosticReportData({
    required String id,
    required DateTime createdAt,
    required DeviceSelection device,
    required DiagnosticInputMode inputMode,
    required bool safetyCheckPassed,
    required DiagnosticSessionStatus status,
    @Default(<String>[]) List<String> confirmedObservations,
    @Default(<DiagnosticFinding>[]) List<DiagnosticFinding> possibleFaults,
    @Default(<String>[]) List<String> triggeredHazards,
    @Default('') String userNotes,
    @Default(false) bool excludePhotosOnExport,
    @Default(false) bool isSamplePreview,
    String? serviceNotice,
  }) = _DiagnosticReportData;

  factory DiagnosticReportData.fromJson(Map<String, dynamic> json) =>
      _$DiagnosticReportDataFromJson(json);
}
