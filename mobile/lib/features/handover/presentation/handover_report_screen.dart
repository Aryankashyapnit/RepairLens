import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/providers.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/app_buttons.dart';
import '../../../core/widgets/repair_lens_app_bar.dart';
import '../../../core/widgets/state_cards.dart';
import '../../../core/widgets/status_chip.dart';
import '../../diagnostics/application/diagnostic_controller.dart';
import '../../diagnostics/domain/diagnostic_models.dart';

/// Screen 12: Technician Handover Report
class HandoverReportScreen extends ConsumerStatefulWidget {
  const HandoverReportScreen({super.key});

  @override
  ConsumerState<HandoverReportScreen> createState() =>
      _HandoverReportScreenState();
}

class _HandoverReportScreenState extends ConsumerState<HandoverReportScreen> {
  late final TextEditingController _notesCtrl;

  @override
  void initState() {
    super.initState();
    final report = ref.read(diagnosticControllerProvider).latestReport;
    _notesCtrl = TextEditingController(text: report?.userNotes ?? '');
  }

  @override
  void dispose() {
    _notesCtrl.dispose();
    super.dispose();
  }

  Future<void> _copySummary(DiagnosticReportData report) async {
    final text = ref
        .read(reportRepositoryProvider)
        .formatPlainTextHandover(report);
    await Clipboard.setData(ClipboardData(text: text));
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Handover summary copied as plain text.')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final state = ref.watch(diagnosticControllerProvider);
    final notifier = ref.read(diagnosticControllerProvider.notifier);
    final report = state.latestReport;

    return Scaffold(
      appBar: RepairLensAppBar(
        title: 'Technician Handover',
        onBack: () => context.pop(),
        actions: [
          IconButton(
            icon: const Icon(LucideIcons.copy, size: 20),
            tooltip: 'Copy plain text',
            onPressed: report == null ? null : () => _copySummary(report),
          ),
        ],
      ),
      body: report == null
          ? const Padding(
              padding: EdgeInsets.all(AppSpacing.screenHorizontal),
              child: EmptyStateCard(
                title: 'No handover report ready',
                message: 'Run a diagnostic session before exporting a summary.',
              ),
            )
          : Column(
              children: [
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.all(AppSpacing.screenHorizontal),
                    children: [
                      Container(
                        decoration: BoxDecoration(
                          color: palette.surface,
                          borderRadius: BorderRadius.circular(AppRadii.lg),
                          border: Border.all(color: palette.border),
                        ),
                        clipBehavior: Clip.antiAlias,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(height: 5, color: palette.primary),
                            Padding(
                              padding: const EdgeInsets.all(AppSpacing.lg),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'RepairLens Handover Summary',
                                    style: Theme.of(context)
                                        .textTheme
                                        .titleLarge,
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    'Prepared for certified repair technician',
                                    style: Theme.of(context)
                                        .textTheme
                                        .bodySmall,
                                  ),
                                  const SizedBox(height: AppSpacing.sm),
                                  const StatusChip(
                                    label: 'No personal data included',
                                    kind: StatusChipKind.confirmed,
                                    icon: LucideIcons.lock,
                                  ),
                                  const SizedBox(height: AppSpacing.lg),
                                  Row(
                                    children: [
                                      _MetaCell(
                                        label: 'Device',
                                        value:
                                            '${report.device.brand} ${report.device.model}',
                                      ),
                                      _MetaCell(
                                        label: 'Input Mode',
                                        value:
                                            report.inputMode ==
                                                DiagnosticInputMode
                                                    .cameraAndText
                                            ? 'Camera + Text'
                                            : 'Text-only',
                                      ),
                                      _MetaCell(
                                        label: 'Safety Check',
                                        value: report.safetyCheckPassed
                                            ? 'Passed'
                                            : 'Hazard',
                                      ),
                                    ],
                                  ),
                                  const Divider(height: AppSpacing.xxl),
                                  Text(
                                    'Confirmed Observations (User-Reported)',
                                    style: Theme.of(context)
                                        .textTheme
                                        .labelLarge,
                                  ),
                                  const SizedBox(height: AppSpacing.xs),
                                  if (report.confirmedObservations.isEmpty)
                                    Text(
                                      'None recorded.',
                                      style: Theme.of(context)
                                          .textTheme
                                          .bodySmall,
                                    )
                                  else
                                    ...report.confirmedObservations.map(
                                      (o) => Padding(
                                        padding: const EdgeInsets.only(top: 4),
                                        child: Text('• $o'),
                                      ),
                                    ),
                                  const SizedBox(height: AppSpacing.lg),
                                  Text(
                                    'Possible Faults (Not Confirmed)',
                                    style: Theme.of(context)
                                        .textTheme
                                        .labelLarge,
                                  ),
                                  const SizedBox(height: AppSpacing.xs),
                                  Text(
                                    report.possibleFaults.isEmpty
                                        ? 'Pending C++ diagnostic engine integration. Technician bench check required.'
                                        : report.possibleFaults
                                              .map(
                                                (f) => '• ${f.probableCause}',
                                              )
                                              .join('\n'),
                                    style: Theme.of(context)
                                        .textTheme
                                        .bodySmall,
                                  ),
                                  const SizedBox(height: AppSpacing.lg),
                                  TextField(
                                    controller: _notesCtrl,
                                    onChanged: notifier.updateHandoverNotes,
                                    maxLines: 2,
                                    decoration: const InputDecoration(
                                      labelText: 'Notes for Technician',
                                      hintText: 'e.g., Prefer data preservation before reset',
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: AppSpacing.md),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.lg,
                          vertical: AppSpacing.xs,
                        ),
                        decoration: BoxDecoration(
                          color: palette.surface,
                          borderRadius: BorderRadius.circular(AppRadii.md),
                          border: Border.all(color: palette.border),
                        ),
                        child: SwitchListTile(
                          contentPadding: EdgeInsets.zero,
                          title: Text(
                            'Exclude attached photos when exporting',
                            style: Theme.of(context).textTheme.labelLarge,
                          ),
                          value: report.excludePhotosOnExport,
                          onChanged: notifier.toggleExcludePhotosOnExport,
                        ),
                      ),
                    ],
                  ),
                ),
                StickyActionBar(
                  children: [
                    PrimaryButton(
                      label: 'Copy Plain Text Summary',
                      icon: LucideIcons.copy,
                      onPressed: () => _copySummary(report),
                    ),
                  ],
                ),
              ],
            ),
    );
  }
}

class _MetaCell extends StatelessWidget {
  const _MetaCell({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: Theme.of(context).textTheme.labelSmall),
          const SizedBox(height: 2),
          Text(
            value,
            style: Theme.of(context).textTheme.labelMedium,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}
