import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/app_buttons.dart';
import '../../../core/widgets/repair_lens_app_bar.dart';
import '../../../core/widgets/repair_lens_bottom_nav.dart';
import '../../../core/widgets/safety_banner.dart';
import '../../../core/widgets/state_cards.dart';
import '../../../core/widgets/status_chip.dart';
import '../../diagnostics/application/diagnostic_controller.dart';
import '../../diagnostics/domain/diagnostic_models.dart';
import '../../history/application/history_controller.dart';

/// Screen 3: Home Dashboard
class HomeDashboardScreen extends ConsumerWidget {
  const HomeDashboardScreen({super.key});

  void _startFlow(
    BuildContext context,
    WidgetRef ref, {
    required DiagnosticInputMode mode,
  }) {
    ref
        .read(diagnosticControllerProvider.notifier)
        .resetSession(inputMode: mode);
    context.push('/diagnose/device');
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final palette = context.palette;
    final historyAsync = ref.watch(historyControllerProvider);
    final isOffline = ref.watch(diagnosticControllerProvider).isOfflinePreview;

    return Scaffold(
      appBar: RepairLensAppBar(
        title: 'RepairLens',
        subtitle: 'Safe troubleshooting workspace',
        actions: [
          IconButton(
            icon: const Icon(LucideIcons.info, size: 20),
            tooltip: 'Safety guide',
            onPressed: () => context.push('/safety/critical'),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.screenHorizontal),
        children: [
          if (isOffline) ...[
            OfflineBanner(
              onRetry: () => ref
                  .read(diagnosticControllerProvider.notifier)
                  .setOfflinePreview(false),
            ),
            const SizedBox(height: AppSpacing.md),
          ],
          SafetyBanner(
            message: 'Swollen battery, smoke, or liquid? Stop immediately and view safety guidance.',
            actionLabel: 'View guide',
            onAction: () => context.push('/safety/critical'),
          ),
          const SizedBox(height: AppSpacing.lg),
          Container(
            padding: const EdgeInsets.all(AppSpacing.xl),
            decoration: BoxDecoration(
              color: palette.surface,
              borderRadius: BorderRadius.circular(AppRadii.lg),
              border: Border.all(color: palette.border),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Start a diagnostic session',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  'Every session begins with a quick mandatory safety check.',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                const SizedBox(height: AppSpacing.lg),
                PrimaryButton(
                  label: 'Start Diagnosis',
                  icon: LucideIcons.stethoscope,
                  onPressed: () => _startFlow(
                    context,
                    ref,
                    mode: DiagnosticInputMode.cameraAndText,
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                SecondaryButton(
                  label: 'Text-Only Diagnosis',
                  icon: LucideIcons.messageSquareText,
                  onPressed: () => _startFlow(
                    context,
                    ref,
                    mode: DiagnosticInputMode.textOnly,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          Row(
            children: [
              Expanded(
                child: _QuickActionCard(
                  icon: LucideIcons.camera,
                  title: 'AI Camera Scan',
                  badge: 'Optional',
                  onTap: () => _startFlow(
                    context,
                    ref,
                    mode: DiagnosticInputMode.cameraAndText,
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: _QuickActionCard(
                  icon: LucideIcons.smartphone,
                  title: 'Device Profiles',
                  badge: 'Step 1',
                  onTap: () => _startFlow(
                    context,
                    ref,
                    mode: DiagnosticInputMode.textOnly,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xl),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Recent Diagnostics',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              TextButton(
                onPressed: () => context.go('/history'),
                child: Text(
                  'View all',
                  style: Theme.of(context).textTheme.labelMedium
                      ?.copyWith(color: palette.primary),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          historyAsync.when(
            loading: () =>
                const LoadingSkeletonCard(message: 'Loading local history...'),
            error: (_, _) => ErrorStateCard(
              title: 'Could not read local history',
              message: 'Your safety checks remain available.',
              onRetry: () => ref.invalidate(historyControllerProvider),
            ),
            data: (items) {
              if (items.isEmpty) {
                return EmptyStateCard(
                  title: 'No saved reports yet',
                  message: 'Completed sessions stay locally on your device for technician handover.',
                  icon: LucideIcons.fileClock,
                  actionLabel: 'Start Diagnosis',
                  onAction: () => _startFlow(
                    context,
                    ref,
                    mode: DiagnosticInputMode.textOnly,
                  ),
                );
              }
              return Column(
                children: items.take(2).map((report) {
                  return Padding(
                    padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                    child: _RecentReportCard(report: report),
                  );
                }).toList(),
              );
            },
          ),
          const SizedBox(height: AppSpacing.lg),
        ],
      ),
      bottomNavigationBar: RepairLensBottomNav(
        currentIndex: 0,
        onTap: (index) {
          switch (index) {
            case 0:
              context.go('/home');
            case 1:
              _startFlow(context, ref, mode: DiagnosticInputMode.textOnly);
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

class _QuickActionCard extends StatelessWidget {
  const _QuickActionCard({
    required this.icon,
    required this.title,
    required this.badge,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String badge;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Material(
      color: palette.surface,
      borderRadius: BorderRadius.circular(AppRadii.lg),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadii.lg),
        child: Container(
          padding: const EdgeInsets.all(AppSpacing.lg),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppRadii.lg),
            border: Border.all(color: palette.border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Icon(icon, size: 22, color: palette.primary),
                  StatusChip(label: badge, kind: StatusChipKind.neutral),
                ],
              ),
              const SizedBox(height: AppSpacing.md),
              Text(title, style: Theme.of(context).textTheme.labelLarge),
            ],
          ),
        ),
      ),
    );
  }
}

class _RecentReportCard extends ConsumerWidget {
  const _RecentReportCard({required this.report});

  final DiagnosticReportData report;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final palette = context.palette;
    final isCritical = report.status == DiagnosticSessionStatus.criticalStop;
    return Material(
      color: palette.surface,
      borderRadius: BorderRadius.circular(AppRadii.md),
      child: InkWell(
        onTap: () {
          ref
              .read(diagnosticControllerProvider.notifier)
              .loadReportForViewing(report);
          context.push(isCritical ? '/safety/critical' : '/diagnose/report');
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
                      '${report.device.brand} ${report.device.model}',
                      style: Theme.of(context).textTheme.labelLarge,
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    StatusChip(
                      label: isCritical
                          ? 'Critical stop'
                          : 'Draft · Service pending',
                      kind: isCritical
                          ? StatusChipKind.critical
                          : StatusChipKind.possible,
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
  }
}
