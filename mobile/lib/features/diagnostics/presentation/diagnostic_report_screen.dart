import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/providers.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/repair_lens_app_bar.dart';
import '../../../core/widgets/state_cards.dart';
import '../../history/application/history_controller.dart';
import '../application/diagnostic_controller.dart';

/// Consumer-friendly Diagnostic Results page.
class DiagnosticReportScreen extends ConsumerStatefulWidget {
  const DiagnosticReportScreen({super.key});

  @override
  ConsumerState<DiagnosticReportScreen> createState() =>
      _DiagnosticReportScreenState();
}

class _DiagnosticReportScreenState
    extends ConsumerState<DiagnosticReportScreen> {
  bool? _helpfulFeedback;
  bool _sendingFeedback = false;

  Future<void> _sendFeedback(bool helpful) async {
    if (_sendingFeedback) return;
    setState(() {
      _helpfulFeedback = helpful;
      _sendingFeedback = true;
    });
    final session = ref.read(diagnosticControllerProvider);
    if (session.hasRemoteSession) {
      try {
        await ref.read(apiClientProvider).submitFeedback(
              sessionId: session.backendSessionId!,
              sessionToken: session.backendSessionToken!,
              helpful: helpful,
            );
      } catch (_) {}
    }
    if (mounted) {
      setState(() => _sendingFeedback = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Thanks for your feedback.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final state = ref.watch(diagnosticControllerProvider);
    final report = state.latestReport;

    return Scaffold(
      appBar: RepairLensAppBar(
        title: 'Diagnostic Results',
        onBack: () => context.canPop() ? context.pop() : context.go('/home'),
        actions: [
          IconButton(
            icon: const Icon(LucideIcons.share2, size: 20),
            tooltip: 'Technician handover',
            onPressed:
                report == null ? null : () => context.push('/report/handover'),
          ),
        ],
      ),
      body: report == null
          ? const Padding(
              padding: EdgeInsets.all(AppSpacing.screenHorizontal),
              child: EmptyStateCard(
                title: 'No results yet',
                message:
                    'Start a diagnostic conversation to see your results.',
              ),
            )
          : ListView(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.screenHorizontal,
                AppSpacing.md,
                AppSpacing.screenHorizontal,
                AppSpacing.xxl,
              ),
              children: [
                // Header device & safety pill
                Row(
                  children: [
                    Icon(
                      LucideIcons.smartphone,
                      size: 18,
                      color: palette.primary,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        '${report.device.brand} ${report.device.model}',
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: report.safetyCheckPassed
                            ? palette.primarySoft
                            : palette.criticalSurface,
                        borderRadius: BorderRadius.circular(AppRadii.pill),
                      ),
                      child: Text(
                        report.safetyCheckPassed
                            ? 'Safety passed'
                            : 'Critical stop',
                        style: Theme.of(context).textTheme.labelMedium?.copyWith(
                              color: report.safetyCheckPassed
                                  ? palette.primaryPressed
                                  : palette.criticalOnSurface,
                            ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.lg),

                // Service notice / explanation when present
                if (report.serviceNotice != null &&
                    report.serviceNotice!.trim().isNotEmpty) ...[
                  Container(
                    padding: const EdgeInsets.all(AppSpacing.lg),
                    decoration: BoxDecoration(
                      color: palette.primarySoft.withValues(alpha: 0.65),
                      borderRadius: BorderRadius.circular(AppRadii.xl),
                      border: Border.all(
                        color: palette.primary.withValues(alpha: 0.25),
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(
                              LucideIcons.sparkles,
                              size: 17,
                              color: palette.primary,
                            ),
                            const SizedBox(width: 6),
                            Text(
                              'Summary & status',
                              style: Theme.of(context).textTheme.titleMedium,
                            ),
                          ],
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        Text(
                          report.serviceNotice!,
                          style: Theme.of(context)
                              .textTheme
                              .bodyMedium
                              ?.copyWith(color: palette.textPrimary),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                ],

                // Observed evidence
                if (report.confirmedObservations.isNotEmpty) ...[
                  _SectionCard(
                    title: 'What you observed',
                    icon: LucideIcons.eye,
                    palette: palette,
                    child: Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: report.confirmedObservations.map((obs) {
                        return Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 7,
                          ),
                          decoration: BoxDecoration(
                            color: palette.background,
                            borderRadius: BorderRadius.circular(AppRadii.pill),
                            border: Border.all(color: palette.border),
                          ),
                          child: Text(
                            obs,
                            style: Theme.of(context).textTheme.bodySmall
                                ?.copyWith(color: palette.textPrimary),
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                ],

                // Possible causes
                _SectionCard(
                  title: 'Possible causes',
                  icon: LucideIcons.wrench,
                  palette: palette,
                  child: report.possibleFaults.isEmpty
                      ? Text(
                          (report.serviceNotice != null &&
                                  (report.serviceNotice!
                                          .toLowerCase()
                                          .contains('experimental') ||
                                      report.serviceNotice!
                                          .toLowerCase()
                                          .contains('unsupported')))
                              ? 'This device category is currently in safety-first beta review. Follow the safe steps and consult a qualified technician below.'
                              : 'Not enough specific evidence yet. Add details or consult a technician for an in-person check.',
                          style: Theme.of(context).textTheme.bodyMedium,
                        )
                      : Column(
                          children: report.possibleFaults.map((fault) {
                            return Padding(
                              padding: const EdgeInsets.only(bottom: 12),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Container(
                                    margin: const EdgeInsets.only(top: 6),
                                    width: 7,
                                    height: 7,
                                    decoration: BoxDecoration(
                                      color: palette.primary,
                                      shape: BoxShape.circle,
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          fault.probableCause,
                                          style: Theme.of(context)
                                              .textTheme
                                              .labelLarge,
                                        ),
                                        if (fault.recommendedChecks.isNotEmpty) ...[
                                          const SizedBox(height: 2),
                                          Text(
                                            fault.recommendedChecks.join(' • '),
                                            style: Theme.of(context)
                                                .textTheme
                                                .bodySmall,
                                          ),
                                        ],
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            );
                          }).toList(),
                        ),
                ),
                const SizedBox(height: AppSpacing.md),

                // Safe next actions
                _SectionCard(
                  title: 'Safe next steps',
                  icon: LucideIcons.checkCircle2,
                  palette: palette,
                  child: Column(
                    children: const [
                      'Back up important photos and data before service.',
                      'Check your cable, adapter, and wall outlet with a known-good accessory.',
                      'Do not pry open sealed housings or handle damaged batteries.',
                    ].map((step) {
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Icon(
                              LucideIcons.chevronRight,
                              size: 16,
                              color: palette.primary,
                            ),
                            const SizedBox(width: 6),
                            Expanded(
                              child: Text(
                                step,
                                style: Theme.of(context)
                                    .textTheme
                                    .bodyMedium
                                    ?.copyWith(color: palette.textPrimary),
                              ),
                            ),
                          ],
                        ),
                      );
                    }).toList(),
                  ),
                ),
                const SizedBox(height: AppSpacing.md),

                // Professional referral
                _SectionCard(
                  title: 'When to visit a technician',
                  icon: LucideIcons.building2,
                  palette: palette,
                  child: Text(
                    'If symptoms persist after basic external checks, or if there is physical damage or overheating, visit an authorized repair center.',
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                ),
                const SizedBox(height: AppSpacing.md),

                // Expandable source references
                Container(
                  decoration: BoxDecoration(
                    color: palette.surface,
                    borderRadius: BorderRadius.circular(AppRadii.lg),
                    border: Border.all(color: palette.border),
                  ),
                  child: ExpansionTile(
                    shape: const Border(),
                    leading: Icon(
                      LucideIcons.bookOpen,
                      size: 18,
                      color: palette.textSecondary,
                    ),
                    title: Text(
                      'Sources & methodology',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    childrenPadding: const EdgeInsets.fromLTRB(
                      AppSpacing.lg,
                      0,
                      AppSpacing.lg,
                      AppSpacing.lg,
                    ),
                    children: [
                      Text(
                        'Guidance is grounded in manufacturer support documentation and reviewed non-invasive checks. RepairLens provides informational hypotheses, not a certified hardware inspection.',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),

                // Feedback card
                Container(
                  padding: const EdgeInsets.all(AppSpacing.lg),
                  decoration: BoxDecoration(
                    color: palette.surface,
                    borderRadius: BorderRadius.circular(AppRadii.lg),
                    border: Border.all(color: palette.border),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          'Was this summary helpful?',
                          style: Theme.of(context).textTheme.labelLarge,
                        ),
                      ),
                      IconButton.outlined(
                        tooltip: 'Helpful',
                        onPressed: () => _sendFeedback(true),
                        style: IconButton.styleFrom(
                          backgroundColor: _helpfulFeedback == true
                              ? palette.primarySoft
                              : null,
                        ),
                        icon: Icon(
                          LucideIcons.thumbsUp,
                          size: 18,
                          color: _helpfulFeedback == true
                              ? palette.primary
                              : palette.textSecondary,
                        ),
                      ),
                      const SizedBox(width: 8),
                      IconButton.outlined(
                        tooltip: 'Not helpful',
                        onPressed: () => _sendFeedback(false),
                        style: IconButton.styleFrom(
                          backgroundColor: _helpfulFeedback == false
                              ? palette.criticalSurface
                              : null,
                        ),
                        icon: Icon(
                          LucideIcons.thumbsDown,
                          size: 18,
                          color: _helpfulFeedback == false
                              ? palette.critical
                              : palette.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.xl),

                // Primary & secondary actions
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: () => context.push('/report/handover'),
                    style: FilledButton.styleFrom(
                      backgroundColor: palette.primary,
                      padding: const EdgeInsets.symmetric(vertical: 15),
                    ),
                    icon: const Icon(LucideIcons.fileText, size: 18),
                    label: const Text('Share Technician Summary'),
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: () async {
                      await ref
                          .read(historyControllerProvider.notifier)
                          .save(report);
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Saved to Diagnostic History.'),
                          ),
                        );
                      }
                    },
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                    icon: const Icon(LucideIcons.bookmark, size: 18),
                    label: const Text('Save to History'),
                  ),
                ),
              ],
            ),
    );
  }
}

class _SectionCard extends StatelessWidget {
  const _SectionCard({
    required this.title,
    required this.icon,
    required this.palette,
    required this.child,
  });

  final String title;
  final IconData icon;
  final RepairLensPalette palette;
  final Widget child;

  @override
  Widget build(BuildContext context) {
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
              Icon(icon, size: 17, color: palette.primary),
              const SizedBox(width: 8),
              Text(title, style: Theme.of(context).textTheme.titleMedium),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          child,
        ],
      ),
    );
  }
}
