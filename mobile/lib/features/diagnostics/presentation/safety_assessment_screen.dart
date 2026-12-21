import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/app_buttons.dart';
import '../../../core/widgets/repair_lens_app_bar.dart';
import '../../../core/widgets/safety_banner.dart';
import '../../../core/widgets/selectable_option_card.dart';
import '../application/diagnostic_controller.dart';
import '../data/diagnostic_catalog.dart';
import '../domain/diagnostic_models.dart';

/// Screen 5: Mandatory Safety Assessment (Step 2 of 4)
class SafetyAssessmentScreen extends ConsumerWidget {
  const SafetyAssessmentScreen({super.key});

  static const _icons = {
    'battery_swelling': LucideIcons.batteryWarning,
    'smoke_or_sparks': LucideIcons.flame,
    'idle_overheating': LucideIcons.thermometer,
    'liquid_exposure': LucideIcons.droplets,
    'exposed_glass': LucideIcons.alertTriangle,
  };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final palette = context.palette;
    final state = ref.watch(diagnosticControllerProvider);
    final notifier = ref.read(diagnosticControllerProvider.notifier);

    return Scaffold(
      appBar: RepairLensAppBar(
        title: 'Safety Check',
        onBack: () => context.pop(),
      ),
      body: Column(
        children: [
          const StepProgressBar(
            currentStep: 2,
            totalSteps: 4,
            isMandatory: true,
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(AppSpacing.screenHorizontal),
              children: [
                const SafetyBanner(
                  message: 'Required before troubleshooting. If any hazard below is present, do not open or charge the device.',
                ),
                const SizedBox(height: AppSpacing.lg),
                ...DiagnosticCatalog.safetyHazards.map((hazard) {
                  final answer =
                      state.hazardAnswers[hazard.id] ??
                      SafetyHazardAnswer.unanswered;
                  final isYes = answer == SafetyHazardAnswer.yes;
                  return Padding(
                    padding: const EdgeInsets.only(bottom: AppSpacing.md),
                    child: Container(
                      padding: const EdgeInsets.all(AppSpacing.lg),
                      decoration: BoxDecoration(
                        color: isYes
                            ? palette.criticalSurface
                            : palette.surface,
                        borderRadius: BorderRadius.circular(AppRadii.md),
                        border: Border.all(
                          color: isYes ? palette.critical : palette.border,
                          width: isYes ? 1.5 : 1,
                        ),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            _icons[hazard.id] ?? LucideIcons.shieldAlert,
                            size: 20,
                            color: isYes
                                ? palette.critical
                                : palette.textSecondary,
                          ),
                          const SizedBox(width: AppSpacing.md),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  hazard.title,
                                  style: Theme.of(context).textTheme.labelLarge,
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  hazard.subtitle,
                                  style: Theme.of(context).textTheme.bodySmall,
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: AppSpacing.sm),
                          SegmentedChoicePill<SafetyHazardAnswer>(
                            selected: answer == SafetyHazardAnswer.unanswered
                                ? null
                                : answer,
                            activeColor: isYes
                                ? palette.critical
                                : palette.primary,
                            options: const [
                              (value: SafetyHazardAnswer.yes, label: 'Yes'),
                              (value: SafetyHazardAnswer.no, label: 'No'),
                            ],
                            onSelected: (selected) {
                              notifier.setHazardAnswer(hazard.id, selected);
                              if (selected == SafetyHazardAnswer.yes) {
                                context.go('/safety/critical');
                              }
                            },
                          ),
                        ],
                      ),
                    ),
                  );
                }),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  'Selecting "Yes" on any hazard immediately interrupts troubleshooting and shows the Critical Safety Warning screen.',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
          ),
          StickyActionBar(
            children: [
              PrimaryButton(
                label: 'Confirm Safe to Continue',
                onPressed: state.safetyCheckPassed
                    ? () => context.push('/diagnose/symptoms')
                    : null,
              ),
              const SizedBox(height: AppSpacing.xs),
              TextButton(
                onPressed: () => context.push('/safety/critical'),
                child: Text(
                  "I'm not sure — show safety guide",
                  style: Theme.of(context).textTheme.labelMedium
                      ?.copyWith(color: palette.textSecondary),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
