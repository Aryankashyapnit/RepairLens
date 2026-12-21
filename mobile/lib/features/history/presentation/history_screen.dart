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

/// V2 History Tab — past conversations & reports with top-right Settings gear.
class HistoryScreen extends ConsumerStatefulWidget {
  const HistoryScreen({super.key});

  @override
  ConsumerState<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends ConsumerState<HistoryScreen> {
  String _query = '';
  String _filter = 'All';

  static const _filters = ['All', 'Safe Checks', 'Safety Stops'];

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final historyAsync = ref.watch(historyControllerProvider);

    return Scaffold(
      appBar: RepairLensAppBar(
        title: 'History',
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: AppSpacing.xs),
            child: IconButton(
              icon: const Icon(LucideIcons.settings, size: 20),
              tooltip: 'Settings & Privacy',
              onPressed: () => context.push('/settings'),
            ),
          ),
        ],
      ),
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
                hintText: 'Search devices or issues',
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
                    'Safe Checks' => r.safetyCheckPassed,
                    'Safety Stops' =>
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
                          icon: LucideIcons.messageSquare,
                          title: 'No conversations yet',
                          message: 'All conversations and diagnostic summaries stay locally on your device.',
                          actionLabel: 'Ask RepairLens',
                          onAction: () => context.go('/home'),
                        ),
                      ],
                    ),
                  );
                }

                return ListView.separated(
                  padding: const EdgeInsets.all(AppSpacing.screenHorizontal),
                  itemCount: filtered.length + 1,
                  separatorBuilder: (_, _) =>
                      const SizedBox(height: AppSpacing.sm),
                  itemBuilder: (context, index) {
                    if (index == filtered.length) {
                      return Padding(
                        padding: const EdgeInsets.symmetric(
                          vertical: AppSpacing.md,
                        ),
                        child: Text(
                          'All conversations stay locally on your device.',
                          textAlign: TextAlign.center,
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      );
                    }
                    final r = filtered[index];
                    final isCritical =
                        r.status == DiagnosticSessionStatus.criticalStop;
                    return Material(
                      color: palette.surface,
                      borderRadius: BorderRadius.circular(AppRadii.lg),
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
                        borderRadius: BorderRadius.circular(AppRadii.lg),
                        child: Container(
                          padding: const EdgeInsets.all(AppSpacing.lg),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(AppRadii.lg),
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
                                          ? 'Conversational check'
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
                                          label: isCritical
                                              ? 'Critical stop'
                                              : 'Safe passed',
                                          kind: isCritical
                                              ? StatusChipKind.critical
                                              : StatusChipKind.confirmed,
                                        ),
                                        if (!isCritical)
                                          const StatusChip(
                                            label: 'Engine pending',
                                            kind: StatusChipKind.neutral,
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
              context.go('/scan');
            case 2:
              context.go('/history');
          }
        },
      ),
    );
  }
}
