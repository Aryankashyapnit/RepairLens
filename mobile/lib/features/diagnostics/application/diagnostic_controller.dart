import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_client.dart';
import '../../../core/providers.dart';
import '../data/diagnostic_catalog.dart';
import '../domain/diagnostic_models.dart';

@immutable
class DiagnosticSessionState {
  const DiagnosticSessionState({
    this.backendSessionId,
    this.backendSessionToken,
    this.backendConnected = false,
    this.syncNotice,
    this.selectedCategory = 'auto',
    this.selectedBrand = '',
    this.selectedModel = '',
    this.isManualDevice = false,
    this.hazardAnswers = const {},
    this.selectedSymptomIds = const {},
    this.customSymptomText = '',
    this.inputMode = DiagnosticInputMode.textOnly,
    this.capturedImagePath,
    this.scanMode = 'device',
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

  final String? backendSessionId;
  final String? backendSessionToken;
  final bool backendConnected;
  final String? syncNotice;
  final String selectedCategory;
  final String selectedBrand;
  final String selectedModel;
  final bool isManualDevice;
  final Map<String, SafetyHazardAnswer> hazardAnswers;
  final Set<String> selectedSymptomIds;
  final String customSymptomText;
  final DiagnosticInputMode inputMode;
  final String? capturedImagePath;
  final String scanMode;
  final String imageNote;
  final Map<String, String> questionnaireAnswers;
  final int currentQuestionIndex;
  final bool criticalStopTriggered;
  final List<String> triggeredHazardTitles;
  final bool isOfflinePreview;
  final DiagnosticReportData? latestReport;
  final bool isSubmitting;
  final String? errorMessage;

  bool get hasRemoteSession =>
      backendSessionId != null && backendSessionToken != null;

  bool get isDeviceSelected =>
      selectedBrand.trim().isNotEmpty && selectedModel.trim().isNotEmpty;

  bool get hasActiveSession =>
      hasRemoteSession ||
      selectedSymptomsCount > 0 ||
      hazardAnswers.isNotEmpty ||
      questionnaireAnswers.isNotEmpty ||
      capturedImagePath != null;

  DeviceSelection get device => DeviceSelection(
    brand: selectedBrand.isEmpty ? 'Unknown' : selectedBrand,
    model: selectedModel.isEmpty ? 'Unspecified device' : selectedModel,
    isManualEntry: isManualDevice,
  );

  bool get allHazardsAnswered => DiagnosticCatalog.safetyHazardsForCategory(
    selectedCategory,
  ).every(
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
    String? backendSessionId,
    String? backendSessionToken,
    bool clearBackendSession = false,
    bool? backendConnected,
    String? syncNotice,
    bool clearSyncNotice = false,
    String? selectedCategory,
    String? selectedBrand,
    String? selectedModel,
    bool? isManualDevice,
    Map<String, SafetyHazardAnswer>? hazardAnswers,
    Set<String>? selectedSymptomIds,
    String? customSymptomText,
    DiagnosticInputMode? inputMode,
    String? capturedImagePath,
    bool clearImagePath = false,
    String? scanMode,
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
      backendSessionId: clearBackendSession
          ? null
          : (backendSessionId ?? this.backendSessionId),
      backendSessionToken: clearBackendSession
          ? null
          : (backendSessionToken ?? this.backendSessionToken),
      backendConnected: backendConnected ?? this.backendConnected,
      syncNotice: clearSyncNotice ? null : (syncNotice ?? this.syncNotice),
      selectedCategory: selectedCategory ?? this.selectedCategory,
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
      scanMode: scanMode ?? this.scanMode,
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
    String category = 'auto',
    String scanMode = 'device',
  }) {
    state = DiagnosticSessionState(
      inputMode: inputMode,
      selectedCategory: category,
      scanMode: scanMode,
    );
  }

  void setCategory(String category) {
    state = state.copyWith(selectedCategory: category);
  }

  /// Create a live backend session in FastAPI/Supabase if reachable.
  Future<void> ensureRemoteSession({String? initialPrompt}) async {
    if (state.hasRemoteSession) return;
    try {
      final inviteCode = await ref
          .read(secureStorageProvider)
          .readBetaInviteCode();
      final created = await ref
          .read(apiClientProvider)
          .createSession(
            inputMode: state.inputMode,
            deviceCategory: state.selectedCategory,
            initialPrompt: initialPrompt ?? state.customSymptomText,
            userInviteCode: inviteCode,
          );
      await ref
          .read(secureStorageProvider)
          .saveSession(
            sessionId: created.sessionId,
            token: created.sessionToken,
          );
      state = state.copyWith(
        backendSessionId: created.sessionId,
        backendSessionToken: created.sessionToken,
        backendConnected: true,
        clearSyncNotice: true,
        criticalStopTriggered: created.status == 'critical_stop',
      );
    } on ApiException catch (e) {
      state = state.copyWith(backendConnected: false, syncNotice: e.message);
    } catch (_) {
      state = state.copyWith(
        backendConnected: false,
        syncNotice: 'Running locally — backend not reachable right now.',
      );
    }
  }

  /// Sync mandatory safety assessment to backend.
  Future<void> syncSafetyToBackend() async {
    if (!state.hasRemoteSession) return;
    try {
      final res = await ref
          .read(apiClientProvider)
          .submitSafety(
            sessionId: state.backendSessionId!,
            sessionToken: state.backendSessionToken!,
            batterySwelling:
                state.hazardAnswers['battery_swelling'] ==
                SafetyHazardAnswer.yes,
            smokeOrSparks:
                state.hazardAnswers['smoke_or_sparks'] ==
                SafetyHazardAnswer.yes,
            idleOverheating:
                state.hazardAnswers['idle_overheating'] ==
                SafetyHazardAnswer.yes,
            liquidExposure:
                state.hazardAnswers['liquid_exposure'] ==
                SafetyHazardAnswer.yes,
            exposedGlass:
                state.hazardAnswers['exposed_glass'] == SafetyHazardAnswer.yes,
            electricalShock:
                state.hazardAnswers['electrical_shock'] ==
                SafetyHazardAnswer.yes,
            gasOrRefrigerant:
                state.hazardAnswers['gas_or_refrigerant'] ==
                SafetyHazardAnswer.yes,
            movingParts:
                state.hazardAnswers['moving_parts'] == SafetyHazardAnswer.yes,
          );
      if (!res.safetyCheckPassed) {
        state = state.copyWith(
          criticalStopTriggered: true,
          triggeredHazardTitles: res.triggeredHazards,
        );
      }
    } on ApiException catch (e) {
      if (e.isSafetyStop) {
        state = state.copyWith(criticalStopTriggered: true);
      } else {
        state = state.copyWith(syncNotice: e.message);
      }
    } catch (_) {}
  }

  /// Sync device identification & symptoms to backend.
  Future<void> syncDeviceAndSymptomsToBackend() async {
    if (!state.hasRemoteSession || !state.safetyCheckPassed) return;
    final api = ref.read(apiClientProvider);
    try {
      await api.identifyDevice(
        sessionId: state.backendSessionId!,
        sessionToken: state.backendSessionToken!,
        deviceCategory: state.selectedCategory,
        brand: state.selectedBrand,
        model: state.selectedModel,
        isManualEntry: state.isManualDevice,
        isUnknownDevice: state.selectedBrand.toLowerCase() == 'unknown',
      );
      await api.submitSymptoms(
        sessionId: state.backendSessionId!,
        sessionToken: state.backendSessionToken!,
        symptomIds: state.selectedSymptomIds.toList(),
        freeText: state.customSymptomText,
      );
    } on ApiException catch (e) {
      if (e.isSafetyStop) {
        state = state.copyWith(criticalStopTriggered: true);
      } else {
        state = state.copyWith(syncNotice: e.message);
      }
    } catch (_) {}
  }

  /// Sync a conversational turn to backend.
  Future<void> syncTurnToBackend({
    required String message,
    String? questionId,
    String? selectedOptionId,
  }) async {
    if (!state.hasRemoteSession || state.criticalStopTriggered) return;
    try {
      final res = await ref
          .read(apiClientProvider)
          .submitTurn(
            sessionId: state.backendSessionId!,
            sessionToken: state.backendSessionToken!,
            message: message,
            questionId: questionId,
            selectedOptionId: selectedOptionId,
          );
      if (res.status == 'critical_stop') {
        state = state.copyWith(
          criticalStopTriggered: true,
          triggeredHazardTitles: res.triggeredHazards,
        );
      }
    } on ApiException catch (e) {
      if (e.isSafetyStop) {
        state = state.copyWith(criticalStopTriggered: true);
      }
    } catch (_) {}
  }

  /// Delete the active remote session (if any) and clear secure credentials.
  Future<void> deleteActiveRemoteSession() async {
    if (state.hasRemoteSession) {
      try {
        await ref
            .read(apiClientProvider)
            .deleteSession(
              sessionId: state.backendSessionId!,
              sessionToken: state.backendSessionToken!,
            );
      } catch (_) {}
    }
    await ref.read(secureStorageProvider).clearSession();
    state = state.copyWith(clearBackendSession: true, backendConnected: false);
  }

  void selectDevice(String brand, String model, {bool isManual = false}) {
    state = state.copyWith(
      selectedBrand: brand,
      selectedModel: model,
      isManualDevice: isManual,
    );
  }

  Future<void> uploadAttachedPhoto() async {
    if (!state.hasRemoteSession ||
        !state.safetyCheckPassed ||
        state.capturedImagePath == null) {
      return;
    }
    try {
      await ref.read(apiClientProvider).uploadMedia(
            sessionId: state.backendSessionId!,
            sessionToken: state.backendSessionToken!,
            filePath: state.capturedImagePath!,
            consentConfirmed: true,
            scanMode: state.scanMode,
          );
    } on ApiException catch (e) {
      if (e.isSafetyStop) {
        state = state.copyWith(criticalStopTriggered: true);
      } else {
        state = state.copyWith(syncNotice: e.message);
      }
    } catch (_) {}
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
    final triggered = DiagnosticCatalog.safetyHazardsForCategory(
      state.selectedCategory,
    )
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
      if (state.hasRemoteSession) {
        try {
          final remoteReport = await ref
              .read(apiClientProvider)
              .getReport(
                sessionId: state.backendSessionId!,
                sessionToken: state.backendSessionToken!,
              );
          state = state.copyWith(
            latestReport: remoteReport,
            isSubmitting: false,
          );
          return remoteReport;
        } on ApiException catch (e) {
          state = state.copyWith(syncNotice: e.message);
        }
      }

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
