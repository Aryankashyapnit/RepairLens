// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'diagnostic_models.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_DeviceSelection _$DeviceSelectionFromJson(Map<String, dynamic> json) =>
    _DeviceSelection(
      brand: json['brand'] as String,
      model: json['model'] as String,
      isManualEntry: json['isManualEntry'] as bool? ?? false,
    );

Map<String, dynamic> _$DeviceSelectionToJson(_DeviceSelection instance) =>
    <String, dynamic>{
      'brand': instance.brand,
      'model': instance.model,
      'isManualEntry': instance.isManualEntry,
    };

_SafetyHazardItem _$SafetyHazardItemFromJson(Map<String, dynamic> json) =>
    _SafetyHazardItem(
      id: json['id'] as String,
      title: json['title'] as String,
      subtitle: json['subtitle'] as String,
      isCritical: json['isCritical'] as bool? ?? false,
    );

Map<String, dynamic> _$SafetyHazardItemToJson(_SafetyHazardItem instance) =>
    <String, dynamic>{
      'id': instance.id,
      'title': instance.title,
      'subtitle': instance.subtitle,
      'isCritical': instance.isCritical,
    };

_DiagnosticFinding _$DiagnosticFindingFromJson(Map<String, dynamic> json) =>
    _DiagnosticFinding(
      ruleId: json['ruleId'] as String,
      probableCause: json['probableCause'] as String,
      severity: json['severity'] as String,
      recommendedChecks:
          (json['recommendedChecks'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          const <String>[],
    );

Map<String, dynamic> _$DiagnosticFindingToJson(_DiagnosticFinding instance) =>
    <String, dynamic>{
      'ruleId': instance.ruleId,
      'probableCause': instance.probableCause,
      'severity': instance.severity,
      'recommendedChecks': instance.recommendedChecks,
    };

_DiagnosticReportData _$DiagnosticReportDataFromJson(
  Map<String, dynamic> json,
) => _DiagnosticReportData(
  id: json['id'] as String,
  createdAt: DateTime.parse(json['createdAt'] as String),
  device: DeviceSelection.fromJson(json['device'] as Map<String, dynamic>),
  inputMode: $enumDecode(_$DiagnosticInputModeEnumMap, json['inputMode']),
  safetyCheckPassed: json['safetyCheckPassed'] as bool,
  status: $enumDecode(_$DiagnosticSessionStatusEnumMap, json['status']),
  confirmedObservations:
      (json['confirmedObservations'] as List<dynamic>?)
          ?.map((e) => e as String)
          .toList() ??
      const <String>[],
  possibleFaults:
      (json['possibleFaults'] as List<dynamic>?)
          ?.map((e) => DiagnosticFinding.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const <DiagnosticFinding>[],
  triggeredHazards:
      (json['triggeredHazards'] as List<dynamic>?)
          ?.map((e) => e as String)
          .toList() ??
      const <String>[],
  userNotes: json['userNotes'] as String? ?? '',
  excludePhotosOnExport: json['excludePhotosOnExport'] as bool? ?? false,
  isSamplePreview: json['isSamplePreview'] as bool? ?? false,
  serviceNotice: json['serviceNotice'] as String?,
);

Map<String, dynamic> _$DiagnosticReportDataToJson(
  _DiagnosticReportData instance,
) => <String, dynamic>{
  'id': instance.id,
  'createdAt': instance.createdAt.toIso8601String(),
  'device': instance.device,
  'inputMode': _$DiagnosticInputModeEnumMap[instance.inputMode]!,
  'safetyCheckPassed': instance.safetyCheckPassed,
  'status': _$DiagnosticSessionStatusEnumMap[instance.status]!,
  'confirmedObservations': instance.confirmedObservations,
  'possibleFaults': instance.possibleFaults,
  'triggeredHazards': instance.triggeredHazards,
  'userNotes': instance.userNotes,
  'excludePhotosOnExport': instance.excludePhotosOnExport,
  'isSamplePreview': instance.isSamplePreview,
  'serviceNotice': instance.serviceNotice,
};

const _$DiagnosticInputModeEnumMap = {
  DiagnosticInputMode.textOnly: 'textOnly',
  DiagnosticInputMode.cameraAndText: 'cameraAndText',
};

const _$DiagnosticSessionStatusEnumMap = {
  DiagnosticSessionStatus.draft: 'draft',
  DiagnosticSessionStatus.handoverReady: 'handoverReady',
  DiagnosticSessionStatus.criticalStop: 'criticalStop',
  DiagnosticSessionStatus.serviceUnavailable: 'serviceUnavailable',
};
