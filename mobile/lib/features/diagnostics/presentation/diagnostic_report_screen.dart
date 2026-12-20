import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/app_buttons.dart';
import '../../../core/widgets/repair_lens_app_bar.dart';
import '../../../core/widgets/safety_banner.dart';
import '../../../core/widgets/state_cards.dart';
import '../../../core/widgets/status_chip.dart';
import '../../history/application/history_controller.dart';
import '../application/diagnostic_controller.dart';
import '../domain/diagnostic_models.dart';

/// Screen 10: Diagnostic Report
/// Clearly distinguishes confirmed observations from possible faults.
/// Never displays fabricated diagnostic accuracy percentages.
class DiagnosticReportScreen extends ConsumerWidget {
  const DiagnosticReportScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final palette = context.palette;
    final state = ref.watch(diagnosticControllerProvider);
    final report = state.latestReport;

    return Scaffold(
      appBar: RepairLensAppBar(
        title: 'Diagnostic Report',
        onBack: () => context.pop(),
        actions: [
          IconButton(
            icon: const Icon(LucideIcons.share2, size: 20),
            tooltip: 'Create handover',
            onPressed: report == null
                ? null
                : () => context.push('/report/handover'),
          ),
        ],
      ),
      body: report == null
          ? const Padding(
              padding: EdgeInsets.all(AppSpacing.screenHorizontal),
              child: EmptyStateCard(
                title: 'No report generated yet',
                message: 'Complete the safety check and symptom flow first.',
              ),
            )
          : Column(
              children: [
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.all(AppSpacing.screenHorizontal),
                    children: [
                      if (state.isOfflinePreview) ...[
                        const OfflineBanner(),
                        const SizedBox(height: AppSpacing.md),
                      ],
                      Container(
                        padding: const EdgeInsets.all(AppSpacing.lg),
                        decoration: BoxDecoration(
                          color: palette.surface,
                          borderRadius: BorderRadius.circular(AppRadii.lg),
                          border: Border.all(color: palette.border),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '${report.device.brand} ${report.device.model}',
                              style: Theme.of(context).textTheme.titleLarge,
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '${report.inputMode == DiagnosticInputMode.cameraAndText ? 'Camera + Text' : 'Text-only'} · ${report.safetyCheckPassed ? 'Safety check passed' : 'Safety alert triggered'}',
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                            const SizedBox(height: AppSpacing.sm),
                            Wrap(
                              spacing: AppSpacing.xs,
                              runSpacing: AppSpacing.xs,
                              children: [
                                StatusChip(
                                  label: report.safetyCheckPassed
                                      ? 'Safe check passed'
                                      : 'Critical stop',
                                  kind: report.safetyCheckPassed
                                      ? StatusChipKind.confirmed
                                      : StatusChipKind.critical,
                                ),
                                const StatusChip(
                                  label: 'Engine integration pending',
                                  kind: StatusChipKind.neutral,
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: AppSpacing.lg),
                      _SectionHeader(
                        title: 'Confirmed Observations',
                        chipLabel: 'User-reported',
                        kind: StatusChipKind.confirmed,
                        icon: LucideIcons.checkCircle2,
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      Container(
                        padding: const EdgeInsets.all(AppSpacing.lg),
                        decoration: BoxDecoration(
                          color: palette.surface,
                          borderRadius: BorderRadius.circular(AppRadii.md),
                          border: Border.all(color: palette.border),
                        ),
                        child: report.confirmedObservations.isEmpty
                            ? Text(
                                'No observations recorded.',
                                style: Theme.of(context).textTheme.bodySmall,
                              )
                            : Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: report.confirmedObservations
                                    .map(
                                      (obs) => Padding(
                                        padding: const EdgeInsets.only(
                                          bottom: AppSpacing.xs,
                                        ),
                                        child: Row(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Icon(
                                              LucideIcons.checkCircle2,
                                              size: 16,
                                              color: palette.primary,
                                            ),
                                            const SizedBox(
                                              width: AppSpacing.sm,
                                            ),
                                            Expanded(
                                              child: Text(
                                                obs,
                                                style: Theme.of(context)
                                                    .textTheme
                                                    .bodyMedium
                                                    ?.copyWith(
                                                      color:
                                                          palette.textPrimary,
                                                    ),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    )
                                    .toList(),
                              ),
                      ),
                      const SizedBox(height: AppSpacing.lg),
                      _SectionHeader(
                        title: 'Possible Faults to Verify',
                        chipLabel: 'Not confirmed',
                        kind: StatusChipKind.possible,
                        icon: LucideIcons.helpCircle,
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      if (report.possibleFaults.isEmpty)
                        Container(
                          padding: const EdgeInsets.all(AppSpacing.lg),
                          decoration: BoxDecoration(
                            color: palette.surface,
                            borderRadius: BorderRadius.circular(AppRadii.md),
                            border: Border.all(color: palette.border),
                          ),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Icon(
                                LucideIcons.info,
                                size: 18,
                                color: palette.textSecondary,
                              ),
                              const SizedBox(width: AppSpacing.sm),
                              Expanded(
                                child: Text(
                                  report.serviceNotice ?? 'Diagnostic engine is not connected yet. No synthetic faults or accuracy percentages are displayed.',
                                  style: Theme.of(context).textTheme.bodySmall,
                                ),
                              ),
                            ],
                          ),
                        )
                      else
                        ...report.possibleFaults.map(
                          (fault) => Padding(
                            padding: const EdgeInsets.only(
                              bottom: AppSpacing.sm,
                            ),
                            child: Container(
                              padding: const EdgeInsets.all(AppSpacing.lg),
                              decoration: BoxDecoration(
                                color: palette.surface,
                                borderRadius: BorderRadius.circular(
                                  AppRadii.md,
                                ),
                                border: Border.all(color: palette.border),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    fault.probableCause,
                                    style: Theme.of(context)
                                        .textTheme
                                        .labelLarge,
                                  ),
                                  const SizedBox(height: 4),
                                  StatusChip(
                                    label: 'Possible fault · ${fault.severity}',
                                    kind: StatusChipKind.possible,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      const SizedBox(height: AppSpacing.lg),
                      Container(
                        padding: const EdgeInsets.all(AppSpacing.lg),
                        decoration: BoxDecoration(
                          color: palette.surface,
                          borderRadius: BorderRadius.circular(AppRadii.md),
                          border: Border.all(color: palette.border),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Safe Next Steps',
                              style: Theme.of(context).textTheme.labelLarge,
                            ),
                            const SizedBox(height: AppSpacing.sm),
                            const Text(
                              '• Back up important data if the device is responsive.',
                            ),
                            const SizedBox(height: 4),
                            const Text(
                              '• Test with a certified charger and cable where relevant.',
                            ),
                            const SizedBox(height: 4),
                            const Text(
                              '• Stop immediately if the device becomes hot, swollen, or emits odor.',
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: AppSpacing.md),
                      const SafetyBanner(
                        title: 'Professional referral',
                        message: 'Opening a smartphone can damage seals or puncture the lithium-ion battery. Visit a certified repair technician for internal inspection.',
                      ),
                    ],
                  ),
                ),
                StickyActionBar(
                  children: [
                    PrimaryButton(
                      label: 'Create Technician Handover',
                      icon: LucideIcons.fileText,
                      onPressed: () => context.push('/report/handover'),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    SecondaryButton(
                      label: 'Save to Local History',
                      icon: LucideIcons.bookmark,
                      onPressed: () async {
                        await ref
                            .read(historyControllerProvider.notifier)
                            .save(report);
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text(
                                'Saved locally to Diagnostic History.',
                              ),
                            ),
                          );
                        }
                      },
                    ),
                  ],
                ),
              ],
            ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({
    required this.title,
    required this.chipLabel,
    required this.kind,
    required this.icon,
  });

  final String title;
  final String chipLabel;
  final StatusChipKind kind;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(title, style: Theme.of(context).textTheme.titleMedium),
        ),
        StatusChip(label: chipLabel, kind: kind, icon: icon),
      ],
    );
  }
}
