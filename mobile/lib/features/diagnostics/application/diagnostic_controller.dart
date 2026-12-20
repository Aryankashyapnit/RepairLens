import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers.dart';
import '../data/diagnostic_catalog.dart';
import '../domain/diagnostic_models.dart';

@immutable
class DiagnosticSessionState {
  const DiagnosticSessionState({
    this.selectedBrand = 'Google',
    this.selectedModel = 'Pixel 8',
    this.isManualDevice = false,
    this.hazardAnswers = const {},
    this.selectedSymptomIds = const {},
    this.customSymptomText = '',
    this.inputMode = DiagnosticInputMode.textOnly,
    this.capturedImagePath,
    this.imageNote = '',
    this.questionnaireAnswers = const {},
    this.currentQuestionIndex = 0,
    this.criticalStopTriggered = false,
    this.triggeredHazardTitles = const [],
    this.isOfflinePreview = false,
    this.latestReport,
    this.isSubmitting = false,
    this.errorMessage,
  });

  final String selectedBrand;
  final String selectedModel;
  final bool isManualDevice;
  final Map<String, SafetyHazardAnswer> hazardAnswers;
  final Set<String> selectedSymptomIds;
  final String customSymptomText;
  final DiagnosticInputMode inputMode;
  final String? capturedImagePath;
  final String imageNote;
  final Map<String, String> questionnaireAnswers;
  final int currentQuestionIndex;
  final bool criticalStopTriggered;
  final List<String> triggeredHazardTitles;
  final bool isOfflinePreview;
  final DiagnosticReportData? latestReport;
  final bool isSubmitting;
  final String? errorMessage;

  DeviceSelection get device => DeviceSelection(
    brand: selectedBrand,
    model: selectedModel,
    isManualEntry: isManualDevice,
  );

  bool get allHazardsAnswered => DiagnosticCatalog.safetyHazards.every(
    (h) =>
        (hazardAnswers[h.id] ?? SafetyHazardAnswer.unanswered) !=
        SafetyHazardAnswer.unanswered,
  );

  bool get safetyCheckPassed =>
      allHazardsAnswered &&
      !hazardAnswers.values.contains(SafetyHazardAnswer.yes) &&
      !criticalStopTriggered;

  int get selectedSymptomsCount =>
      selectedSymptomIds.length + (customSymptomText.trim().isNotEmpty ? 1 : 0);

  DiagnosticSessionState copyWith({
    String? selectedBrand,
    String? selectedModel,
    bool? isManualDevice,
    Map<String, SafetyHazardAnswer>? hazardAnswers,
    Set<String>? selectedSymptomIds,
    String? customSymptomText,
    DiagnosticInputMode? inputMode,
    String? capturedImagePath,
    bool clearImagePath = false,
    String? imageNote,
    Map<String, String>? questionnaireAnswers,
    int? currentQuestionIndex,
    bool? criticalStopTriggered,
    List<String>? triggeredHazardTitles,
    bool? isOfflinePreview,
    DiagnosticReportData? latestReport,
    bool? isSubmitting,
    String? errorMessage,
    bool clearError = false,
  }) {
    return DiagnosticSessionState(
      selectedBrand: selectedBrand ?? this.selectedBrand,
      selectedModel: selectedModel ?? this.selectedModel,
      isManualDevice: isManualDevice ?? this.isManualDevice,
      hazardAnswers: hazardAnswers ?? this.hazardAnswers,
      selectedSymptomIds: selectedSymptomIds ?? this.selectedSymptomIds,
      customSymptomText: customSymptomText ?? this.customSymptomText,
      inputMode: inputMode ?? this.inputMode,
      capturedImagePath: clearImagePath
          ? null
          : (capturedImagePath ?? this.capturedImagePath),
      imageNote: imageNote ?? this.imageNote,
      questionnaireAnswers: questionnaireAnswers ?? this.questionnaireAnswers,
      currentQuestionIndex: currentQuestionIndex ?? this.currentQuestionIndex,
      criticalStopTriggered:
          criticalStopTriggered ?? this.criticalStopTriggered,
      triggeredHazardTitles:
          triggeredHazardTitles ?? this.triggeredHazardTitles,
      isOfflinePreview: isOfflinePreview ?? this.isOfflinePreview,
      latestReport: latestReport ?? this.latestReport,
      isSubmitting: isSubmitting ?? this.isSubmitting,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }
}

class DiagnosticController extends Notifier<DiagnosticSessionState> {
  @override
  DiagnosticSessionState build() => const DiagnosticSessionState();

  void resetSession({
    DiagnosticInputMode inputMode = DiagnosticInputMode.textOnly,
  }) {
    state = DiagnosticSessionState(inputMode: inputMode);
  }

  void selectBrand(String brand) {
    final models = DiagnosticCatalog.brandsAndModels[brand] ?? const [];
    state = state.copyWith(
      selectedBrand: brand,
      selectedModel: models.isNotEmpty ? models.first : '',
      isManualDevice: false,
    );
  }

  void selectModel(String model) {
    state = state.copyWith(selectedModel: model, isManualDevice: false);
  }

  void setManualDevice({required String brand, required String model}) {
    state = state.copyWith(
      selectedBrand: brand.trim().isEmpty ? 'Other' : brand.trim(),
      selectedModel: model.trim().isEmpty ? 'Unspecified model' : model.trim(),
      isManualDevice: true,
    );
  }

  void setHazardAnswer(String hazardId, SafetyHazardAnswer answer) {
    final next = Map<String, SafetyHazardAnswer>.from(state.hazardAnswers)
      ..[hazardId] = answer;
    final triggered = DiagnosticCatalog.safetyHazards
        .where((h) => next[h.id] == SafetyHazardAnswer.yes)
        .map((h) => h.title)
        .toList();
    state = state.copyWith(
      hazardAnswers: next,
      triggeredHazardTitles: triggered,
      criticalStopTriggered: triggered.isNotEmpty,
    );
  }

  void toggleSymptom(String symptomId) {
    final next = Set<String>.from(state.selectedSymptomIds);
    if (next.contains(symptomId)) {
      next.remove(symptomId);
    } else {
      next.add(symptomId);
    }
    state = state.copyWith(selectedSymptomIds: next);
  }

  void setCustomSymptomText(String text) {
    state = state.copyWith(customSymptomText: text);
  }

  void setInputMode(DiagnosticInputMode mode) {
    state = state.copyWith(inputMode: mode);
  }

  void setCapturedImage(String? path) {
    if (path == null) {
      state = state.copyWith(
        clearImagePath: true,
        inputMode: DiagnosticInputMode.textOnly,
      );
    } else {
      state = state.copyWith(
        capturedImagePath: path,
        inputMode: DiagnosticInputMode.cameraAndText,
      );
    }
  }

  void setImageNote(String note) {
    state = state.copyWith(imageNote: note);
  }

  void answerQuestion(
    String questionId,
    String optionId, {
    bool triggersCritical = false,
    String? hazardLabel,
  }) {
    final nextAnswers = Map<String, String>.from(state.questionnaireAnswers)
      ..[questionId] = optionId;
    if (triggersCritical) {
      final hazards = {
        ...state.triggeredHazardTitles,
        hazardLabel ?? 'Reported thermal hazard while idle',
      }.toList();
      state = state.copyWith(
        questionnaireAnswers: nextAnswers,
        criticalStopTriggered: true,
        triggeredHazardTitles: hazards,
      );
    } else {
      state = state.copyWith(questionnaireAnswers: nextAnswers);
    }
  }

  void setQuestionIndex(int index) {
    state = state.copyWith(currentQuestionIndex: index);
  }

  void setOfflinePreview(bool offline) {
    state = state.copyWith(isOfflinePreview: offline);
  }

  DiagnosticReportData buildCriticalWarningReport() {
    final report = DiagnosticReportData(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      createdAt: DateTime.now(),
      device: state.device,
      inputMode: state.inputMode,
      safetyCheckPassed: false,
      status: DiagnosticSessionStatus.criticalStop,
      confirmedObservations: state.triggeredHazardTitles,
      triggeredHazards: state.triggeredHazardTitles,
      userNotes: 'Critical safety stop triggered during screening.',
    );
    state = state.copyWith(latestReport: report);
    return report;
  }

  Future<DiagnosticReportData> generateReport() async {
    state = state.copyWith(isSubmitting: true, clearError: true);
    try {
      final observations = <String>[
        for (final s in DiagnosticCatalog.symptoms)
          if (state.selectedSymptomIds.contains(s.id))
            '${s.title} (user-reported)',
        if (state.customSymptomText.trim().isNotEmpty)
          '${state.customSymptomText.trim()} (user-reported)',
        if (state.capturedImagePath != null)
          'Photo attached locally (not analyzed by AI yet)',
        if (state.imageNote.trim().isNotEmpty)
          'Photo note: ${state.imageNote.trim()}',
      ];
      final repo = ref.read(diagnosticRepositoryProvider);
      final report = await repo.runDiagnostic(
        device: state.device,
        inputMode: state.inputMode,
        safetyCheckPassed: state.safetyCheckPassed,
        confirmedObservations: observations,
        answers: state.questionnaireAnswers,
        userNotes: state.imageNote,
      );
      state = state.copyWith(latestReport: report, isSubmitting: false);
      return report;
    } catch (e) {
      state = state.copyWith(
        isSubmitting: false,
        errorMessage: 'Unable to prepare diagnostic report right now.',
      );
      rethrow;
    }
  }

  void toggleExcludePhotosOnExport(bool value) {
    final current = state.latestReport;
    if (current != null) {
      state = state.copyWith(
        latestReport: current.copyWith(excludePhotosOnExport: value),
      );
    }
  }

  void updateHandoverNotes(String notes) {
    final current = state.latestReport;
    if (current != null) {
      state = state.copyWith(latestReport: current.copyWith(userNotes: notes));
    }
  }

  void loadReportForViewing(DiagnosticReportData report) {
    state = state.copyWith(
      selectedBrand: report.device.brand,
      selectedModel: report.device.model,
      isManualDevice: report.device.isManualEntry,
      latestReport: report,
    );
  }
}

final diagnosticControllerProvider =
    NotifierProvider<DiagnosticController, DiagnosticSessionState>(
      DiagnosticController.new,
    );
