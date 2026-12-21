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

/// V2 Structured Diagnostic Summary.
/// Shows Visible Observations, Possible Causes (no fake %), Reviewed Safe Guidance,
/// and Professional Referral.
class DiagnosticReportScreen extends ConsumerWidget {
  const DiagnosticReportScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final palette = context.palette;
    final state = ref.watch(diagnosticControllerProvider);
    final report = state.latestReport;

    return Scaffold(
      appBar: RepairLensAppBar(
        title: 'Diagnostic Summary',
        onBack: () => context.canPop() ? context.pop() : context.go('/home'),
        actions: [
          IconButton(
            icon: const Icon(LucideIcons.share2, size: 20),
            tooltip: 'Prepare handover',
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
                title: 'No summary yet',
                message: 'Start a diagnostic conversation to see your structured summary.',
              ),
            )
          : Column(
              children: [
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.all(AppSpacing.screenHorizontal),
                    children: [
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
                            const SizedBox(height: AppSpacing.sm),
                            Wrap(
                              spacing: AppSpacing.xs,
                              runSpacing: AppSpacing.xs,
                              children: [
                                StatusChip(
                                  label: report.safetyCheckPassed
                                      ? 'Safety passed'
                                      : 'Critical stop',
                                  kind: report.safetyCheckPassed
                                      ? StatusChipKind.confirmed
                                      : StatusChipKind.critical,
                                  icon: LucideIcons.shieldCheck,
                                ),
                                const StatusChip(
                                  label: 'Engine pending',
                                  kind: StatusChipKind.neutral,
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: AppSpacing.lg),
                      _SummaryCard(
                        title: 'Visible Observations',
                        chipLabel: 'Confirmed',
                        chipKind: StatusChipKind.confirmed,
                        icon: LucideIcons.eye,
                        child: report.confirmedObservations.isEmpty
                            ? Text(
                                'No observations recorded yet.',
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
                                        child: Text('• $obs'),
                                      ),
                                    )
                                    .toList(),
                              ),
                      ),
                      const SizedBox(height: AppSpacing.md),
                      _SummaryCard(
                        title: 'Possible Causes',
                        chipLabel: 'Not confirmed',
                        chipKind: StatusChipKind.possible,
                        icon: LucideIcons.wrench,
                        child: report.possibleFaults.isEmpty
                            ? Text(
                                report.serviceNotice ?? "Live rule engine isn't connected yet. Once connected, verified candidate causes will appear here without fake certainty scores.",
                                style: Theme.of(context).textTheme.bodySmall,
                              )
                            : Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: report.possibleFaults
                                    .map(
                                      (f) => Padding(
                                        padding: const EdgeInsets.only(
                                          bottom: AppSpacing.xs,
                                        ),
                                        child: Text(
                                          '• ${f.probableCause} (${f.severity})',
                                        ),
                                      ),
                                    )
                                    .toList(),
                              ),
                      ),
                      const SizedBox(height: AppSpacing.md),
                      if (report.userNotes.trim().isNotEmpty) ...[
                        _SummaryCard(
                          title: 'Plain-Language Summary',
                          chipLabel: 'AI Explanation',
                          chipKind: StatusChipKind.confirmed,
                          icon: LucideIcons.sparkles,
                          child: Text(
                            report.userNotes.trim(),
                            style: Theme.of(context).textTheme.bodyMedium,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.md),
                      ],
                      _SummaryCard(
                        title: 'Reviewed Safe Guidance',
                        chipLabel: 'Non-invasive',
                        chipKind: StatusChipKind.neutral,
                        icon: LucideIcons.shieldCheck,
                        child: const Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '• Back up important data while the phone is responsive.',
                            ),
                            SizedBox(height: 4),
                            Text(
                              '• Try a certified charging cable and adapter.',
                            ),
                            SizedBox(height: 4),
                            Text(
                              '• Stop immediately if the phone gets hot or smells unusual.',
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: AppSpacing.md),
                      const SafetyBanner(
                        title: 'Professional Referral',
                        message: 'Avoid opening sealed phones or touching the battery. A certified repair shop can run safe bench power tests.',
                      ),
                    ],
                  ),
                ),
                StickyActionBar(
                  children: [
                    PrimaryButton(
                      label: 'Prepare Technician Handover',
                      icon: LucideIcons.fileText,
                      onPressed: () => context.push('/report/handover'),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    SecondaryButton(
                      label: 'Save to History',
                      icon: LucideIcons.bookmark,
                      onPressed: () async {
                        await ref
                            .read(historyControllerProvider.notifier)
                            .save(report);
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Saved locally to History.'),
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

class _SummaryCard extends StatelessWidget {
  const _SummaryCard({
    required this.title,
    required this.chipLabel,
    required this.chipKind,
    required this.icon,
    required this.child,
  });

  final String title;
  final String chipLabel;
  final StatusChipKind chipKind;
  final IconData icon;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: palette.surface,
        borderRadius: BorderRadius.circular(AppRadii.lg),
        border: Border.all(color: palette.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 18, color: palette.primary),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Text(
                  title,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
              StatusChip(label: chipLabel, kind: chipKind),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          child,
        ],
      ),
    );
  }
}
