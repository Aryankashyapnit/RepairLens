import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:repairlens_mobile/app/app.dart';
import 'package:repairlens_mobile/core/providers.dart';
import 'package:repairlens_mobile/core/storage/local_storage_service.dart';
import 'package:repairlens_mobile/features/diagnostics/application/diagnostic_controller.dart';
import 'package:repairlens_mobile/features/diagnostics/data/diagnostic_catalog.dart';
import 'package:repairlens_mobile/features/diagnostics/domain/diagnostic_models.dart';
import 'package:repairlens_mobile/features/history/data/history_repository.dart';
import 'package:repairlens_mobile/features/settings/application/settings_controller.dart';

Future<ProviderContainer> _createTestContainer({
  Map<String, Object> initialPrefs = const {},
}) async {
  SharedPreferences.setMockInitialValues(initialPrefs);
  final prefs = await SharedPreferences.getInstance();
  return ProviderContainer(
    overrides: [
      localStorageProvider.overrideWithValue(LocalStorageService(prefs)),
    ],
  );
}

void main() {
  test('honest placeholder repository never fabricates faults', () async {
    final container = await _createTestContainer();
    addTearDown(container.dispose);

    final repo = container.read(diagnosticRepositoryProvider);
    final report = await repo.runDiagnostic(
      device: const DeviceSelection(brand: 'Google', model: 'Pixel 8'),
      inputMode: DiagnosticInputMode.textOnly,
      safetyCheckPassed: true,
      confirmedObservations: const ['Rapid battery drain (user-reported)'],
      answers: const {'onset': 'past_week'},
      userNotes: '',
    );

    expect(report.status, DiagnosticSessionStatus.serviceUnavailable);
    expect(report.possibleFaults, isEmpty);
    expect(report.serviceNotice, isNotNull);
  });

  test('safety assessment flags critical stop on any Yes hazard', () async {
    final container = await _createTestContainer();
    addTearDown(container.dispose);

    final notifier = container.read(diagnosticControllerProvider.notifier);
    for (final h in DiagnosticCatalog.safetyHazards) {
      notifier.setHazardAnswer(h.id, SafetyHazardAnswer.no);
    }
    expect(
      container.read(diagnosticControllerProvider).safetyCheckPassed,
      isTrue,
    );

    notifier.setHazardAnswer('battery_swelling', SafetyHazardAnswer.yes);
    final updated = container.read(diagnosticControllerProvider);
    expect(updated.criticalStopTriggered, isTrue);
    expect(updated.safetyCheckPassed, isFalse);
    expect(
      updated.triggeredHazardTitles,
      contains('Battery swelling or lifted screen'),
    );
  });

  test('questionnaire idle warmth option triggers critical stop', () async {
    final container = await _createTestContainer();
    addTearDown(container.dispose);

    final notifier = container.read(diagnosticControllerProvider.notifier);
    notifier.answerQuestion(
      'warmth_context',
      'while_idle',
      triggersCritical: true,
      hazardLabel: 'Even while idle / screen off',
    );
    expect(
      container.read(diagnosticControllerProvider).criticalStopTriggered,
      isTrue,
    );
  });

  test('settings theme mode and onboarding persist locally', () async {
    final container = await _createTestContainer();
    addTearDown(container.dispose);

    final settings = container.read(settingsControllerProvider.notifier);
    await settings.completeOnboarding();
    await settings.setThemeMode(ThemeMode.dark);
    await settings.setTextOnlyDefault(true);

    final state = container.read(settingsControllerProvider);
    expect(state.onboardingComplete, isTrue);
    expect(state.themeMode, ThemeMode.dark);
    expect(state.textOnlyDefault, isTrue);
  });

  test(
    'local report repository saves, loads, formats handover, and clears',
    () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final repo = LocalReportRepository(LocalStorageService(prefs));

      final sample = DiagnosticReportData(
        id: 'test-1',
        createdAt: DateTime(2026, 12, 20),
        device: const DeviceSelection(brand: 'Google', model: 'Pixel 8'),
        inputMode: DiagnosticInputMode.textOnly,
        safetyCheckPassed: true,
        status: DiagnosticSessionStatus.serviceUnavailable,
        confirmedObservations: const ['Rapid battery drain (user-reported)'],
        isSamplePreview: true,
      );

      await repo.saveReport(sample);
      final loaded = await repo.loadReports();
      expect(loaded, hasLength(1));
      expect(loaded.first.device.model, 'Pixel 8');

      final text = repo.formatPlainTextHandover(sample);
      expect(text, contains('Google Pixel 8'));
      expect(text, contains('Confirmed Observations'));
      expect(text, isNot(contains('%')));

      await repo.deleteAllReports();
      expect(await repo.loadReports(), isEmpty);
    },
  );

  testWidgets('V3 boots to onboarding, lands on orange-ivory home, 3 tabs', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          localStorageProvider.overrideWithValue(LocalStorageService(prefs)),
        ],
        child: const RepairLensApp(),
      ),
    );

    await tester.pump(const Duration(seconds: 1));
    await tester.pumpAndSettle();

    expect(find.text('Diagnose safely before you repair'), findsOneWidget);
    await tester.tap(find.text('Skip'));
    await tester.pumpAndSettle();

    expect(find.text("What's not working?"), findsOneWidget);
    expect(find.text('Home'), findsOneWidget);
    expect(find.text('Scan'), findsOneWidget);
    expect(find.text('History'), findsOneWidget);
    expect(find.text('Diagnose'), findsNothing);
    expect(find.text('Settings'), findsNothing);
    expect(find.byTooltip('Settings & Privacy'), findsOneWidget);
  });

  testWidgets(
    'V3 Smartphones category opens unified conversation, 5-item safety check, device sheet, and follow-up',
    (tester) async {
      SharedPreferences.setMockInitialValues({
        LocalStorageService.keyOnboardingComplete: true,
      });
      final prefs = await SharedPreferences.getInstance();

      tester.view.physicalSize = const Size(1170, 2532);
      tester.view.devicePixelRatio = 3.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            localStorageProvider.overrideWithValue(LocalStorageService(prefs)),
          ],
          child: const RepairLensApp(),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Smartphones'));
      await tester.pumpAndSettle();

      expect(find.text('Quick safety check (0/5)'), findsOneWidget);

      // Answer No to all 5 contextual safety items
      for (var i = 0; i < 5; i++) {
        final noChip = find.text('No').at(i);
        await tester.ensureVisible(noChip);
        await tester.tap(noChip);
        await tester.pump(const Duration(milliseconds: 100));
      }
      await tester.pumpAndSettle();

      // Compact device bottom sheet opens automatically
      expect(find.text('Which device is having issues?'), findsOneWidget);
      await tester.tap(find.text('Unknown'));
      await tester.pumpAndSettle();

      expect(find.text('When did you first notice the issue?'), findsOneWidget);
    },
  );

  testWidgets('Universal AC category shows electrical/refrigerant safety checks and triggers critical stop', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({
      LocalStorageService.keyOnboardingComplete: true,
    });
    final prefs = await SharedPreferences.getInstance();

    tester.view.physicalSize = const Size(1170, 2532);
    tester.view.devicePixelRatio = 3.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          localStorageProvider.overrideWithValue(LocalStorageService(prefs)),
        ],
        child: const RepairLensApp(),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    await tester.pumpAndSettle();

    await tester.tap(find.text('AC'));
    await tester.pumpAndSettle();

    // AC uses 4 electrical/refrigerant safety checks, not smartphone screen checks
    expect(find.text('Quick safety check (0/4)'), findsOneWidget);
    expect(find.text('Hissing pipe or chemical/gas odor'), findsOneWidget);

    await tester.tap(find.text('Yes').first);
    await tester.pumpAndSettle();

    expect(find.text('CRITICAL SAFETY STOP'), findsOneWidget);
    expect(find.text('Stop troubleshooting immediately'), findsOneWidget);
  });
}
