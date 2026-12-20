import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/repair_lens_app_bar.dart';
import '../../../core/widgets/repair_lens_bottom_nav.dart';
import '../../../core/widgets/state_cards.dart';
import '../../../core/widgets/status_chip.dart';
import '../../diagnostics/application/diagnostic_controller.dart';
import '../../diagnostics/domain/diagnostic_models.dart';
import '../application/history_controller.dart';

/// Screen 13: Diagnostic History
class HistoryScreen extends ConsumerStatefulWidget {
  const HistoryScreen({super.key});

  @override
  ConsumerState<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends ConsumerState<HistoryScreen> {
  String _query = '';
  String _filter = 'All';

  static const _filters = ['All', 'Safe Check', 'Critical Stop'];

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final historyAsync = ref.watch(historyControllerProvider);

    return Scaffold(
      appBar: const RepairLensAppBar(title: 'Diagnostic History'),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.screenHorizontal,
              AppSpacing.md,
              AppSpacing.screenHorizontal,
              AppSpacing.sm,
            ),
            child: TextField(
              onChanged: (v) => setState(() => _query = v.trim().toLowerCase()),
              decoration: const InputDecoration(
                prefixIcon: Icon(LucideIcons.search, size: 18),
                hintText: 'Search by device or symptom',
              ),
            ),
          ),
          SizedBox(
            height: 40,
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.screenHorizontal,
              ),
              scrollDirection: Axis.horizontal,
              itemCount: _filters.length,
              separatorBuilder: (_, _) => const SizedBox(width: AppSpacing.sm),
              itemBuilder: (context, index) {
                final f = _filters[index];
                final active = f == _filter;
                return ChoiceChip(
                  label: Text(f),
                  selected: active,
                  onSelected: (_) => setState(() => _filter = f),
                  selectedColor: palette.primary,
                  backgroundColor: palette.surface,
                  labelStyle: Theme.of(context).textTheme.labelMedium?.copyWith(
                    color: active ? Colors.white : palette.textSecondary,
                  ),
                  side: BorderSide(
                    color: active ? palette.primary : palette.border,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(AppRadii.pill),
                  ),
                );
              },
            ),
          ),
          Expanded(
            child: historyAsync.when(
              loading: () => const Padding(
                padding: EdgeInsets.all(AppSpacing.screenHorizontal),
                child: LoadingSkeletonCard(message: 'Loading history...'),
              ),
              error: (_, _) => Padding(
                padding: const EdgeInsets.all(AppSpacing.screenHorizontal),
                child: ErrorStateCard(
                  title: 'Could not load history',
                  message: 'Please retry reading local storage.',
                  onRetry: () => ref.invalidate(historyControllerProvider),
                ),
              ),
              data: (reports) {
                final filtered = reports.where((r) {
                  final matchesFilter = switch (_filter) {
                    'Safe Check' => r.safetyCheckPassed,
                    'Critical Stop' =>
                      r.status == DiagnosticSessionStatus.criticalStop,
                    _ => true,
                  };
                  final matchesQuery =
                      _query.isEmpty ||
                      '${r.device.brand} ${r.device.model}'
                          .toLowerCase()
                          .contains(_query) ||
                      r.confirmedObservations.any(
                        (o) => o.toLowerCase().contains(_query),
                      );
                  return matchesFilter && matchesQuery;
                }).toList();

                if (filtered.isEmpty) {
                  return Padding(
                    padding: const EdgeInsets.all(AppSpacing.screenHorizontal),
                    child: Column(
                      children: [
                        EmptyStateCard(
                          icon: LucideIcons.fileClock,
                          title: 'No diagnostic sessions yet',
                          message: 'History is stored locally on your device. No fake accuracy scores are stored.',
                          actionLabel: 'Start Diagnosis',
                          onAction: () {
                            ref
                                .read(diagnosticControllerProvider.notifier)
                                .resetSession();
                            context.push('/diagnose/device');
                          },
                        ),
                      ],
                    ),
                  );
                }

                return ListView.separated(
                  padding: const EdgeInsets.all(AppSpacing.screenHorizontal),
                  itemCount: filtered.length,
                  separatorBuilder: (_, _) =>
                      const SizedBox(height: AppSpacing.sm),
                  itemBuilder: (context, index) {
                    final r = filtered[index];
                    final isCritical =
                        r.status == DiagnosticSessionStatus.criticalStop;
                    return Material(
                      color: palette.surface,
                      borderRadius: BorderRadius.circular(AppRadii.md),
                      child: InkWell(
                        onTap: () {
                          ref
                              .read(diagnosticControllerProvider.notifier)
                              .loadReportForViewing(r);
                          context.push(
                            isCritical
                                ? '/safety/critical'
                                : '/diagnose/report',
                          );
                        },
                        borderRadius: BorderRadius.circular(AppRadii.md),
                        child: Container(
                          padding: const EdgeInsets.all(AppSpacing.lg),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(AppRadii.md),
                            border: Border.all(color: palette.border),
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      '${r.device.brand} ${r.device.model}',
                                      style: Theme.of(context)
                                          .textTheme
                                          .labelLarge,
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      r.confirmedObservations.isEmpty
                                          ? 'Diagnostic session'
                                          : r.confirmedObservations.first,
                                      style: Theme.of(context)
                                          .textTheme
                                          .bodySmall,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                    const SizedBox(height: AppSpacing.sm),
                                    Wrap(
                                      spacing: AppSpacing.xs,
                                      children: [
                                        StatusChip(
                                          label:
                                              r.inputMode ==
                                                  DiagnosticInputMode
                                                      .cameraAndText
                                              ? 'Camera + Text'
                                              : 'Text-only',
                                          kind: StatusChipKind.neutral,
                                        ),
                                        StatusChip(
                                          label: isCritical
                                              ? 'Critical stop'
                                              : 'Saved draft',
                                          kind: isCritical
                                              ? StatusChipKind.critical
                                              : StatusChipKind.possible,
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                              Icon(
                                LucideIcons.chevronRight,
                                size: 18,
                                color: palette.textMuted,
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
      bottomNavigationBar: RepairLensBottomNav(
        currentIndex: 2,
        onTap: (index) {
          switch (index) {
            case 0:
              context.go('/home');
            case 1:
              ref.read(diagnosticControllerProvider.notifier).resetSession();
              context.push('/diagnose/device');
            case 2:
              context.go('/history');
            case 3:
              context.go('/settings');
          }
        },
      ),
    );
  }
}
