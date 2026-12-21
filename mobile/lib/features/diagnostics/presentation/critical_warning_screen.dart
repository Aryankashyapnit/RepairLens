import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/app_buttons.dart';
import '../../../core/widgets/safety_banner.dart';
import '../../../core/widgets/status_chip.dart';
import '../../history/application/history_controller.dart';
import '../application/diagnostic_controller.dart';

/// Screen 11: Critical Safety Warning
/// Deliberately omits the bottom navigation bar to keep focus on safety.
class CriticalSafetyWarningScreen extends ConsumerWidget {
  const CriticalSafetyWarningScreen({super.key});

  static const _safeSteps = [
    'Unplug from the charger and turn off the phone if safe to do so.',
    'Place it on a non-flammable surface away from bedding, paper, or direct heat.',
    'Do not puncture, compress, or attempt DIY battery removal.',
    'If you see smoke or fire, leave the area and contact local emergency services.',
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final palette = context.palette;
    final state = ref.watch(diagnosticControllerProvider);

    return Scaffold(
      backgroundColor: palette.background,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.screenHorizontal,
                AppSpacing.sm,
                AppSpacing.sm,
                AppSpacing.sm,
              ),
              child: Row(
                children: [
                  const StatusChip(
                    label: 'CRITICAL SAFETY STOP',
                    kind: StatusChipKind.critical,
                    icon: LucideIcons.shieldAlert,
                  ),
                  const Spacer(),
                  IconButton(
                    icon: const Icon(LucideIcons.x),
                    tooltip: 'Return home',
                    onPressed: () => context.go('/home'),
                  ),
                ],
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(AppSpacing.screenHorizontal),
                children: [
                  CriticalAlertHero(
                    headline: 'Stop troubleshooting immediately',
                    message: state.triggeredHazardTitles.isEmpty
                        ? 'If a smartphone shows battery swelling, smoke, liquid exposure, or overheating while idle, do not open, press, or charge the device.'
                        : 'You reported: ${state.triggeredHazardTitles.join(', ')}. Do not open, press, or charge this device.',
                  ),
                  const SizedBox(height: AppSpacing.xl),
                  Text(
                    'Immediate Safe Actions',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: AppSpacing.md),
                  ...List.generate(_safeSteps.length, (i) {
                    return Padding(
                      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                      child: Container(
                        padding: const EdgeInsets.all(AppSpacing.lg),
                        decoration: BoxDecoration(
                          color: palette.surface,
                          borderRadius: BorderRadius.circular(AppRadii.md),
                          border: Border.all(color: palette.border),
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              width: 24,
                              height: 24,
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                color: palette.criticalSurface,
                                shape: BoxShape.circle,
                              ),
                              child: Text(
                                '${i + 1}',
                                style: Theme.of(context).textTheme.labelMedium
                                    ?.copyWith(color: palette.critical),
                              ),
                            ),
                            const SizedBox(width: AppSpacing.md),
                            Expanded(
                              child: Text(
                                _safeSteps[i],
                                style: Theme.of(context).textTheme.bodyMedium
                                    ?.copyWith(color: palette.textPrimary),
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  }),
                  const SizedBox(height: AppSpacing.md),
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
                        Row(
                          children: [
                            Icon(
                              LucideIcons.mapPin,
                              size: 18,
                              color: palette.critical,
                            ),
                            const SizedBox(width: AppSpacing.sm),
                            Text(
                              'Certified repair or e-waste facility',
                              style: Theme.of(context).textTheme.labelLarge,
                            ),
                          ],
                        ),
                        const SizedBox(height: AppSpacing.xs),
                        Text(
                          'Have a qualified technician inspect and safely handle the lithium-ion battery.',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            StickyActionBar(
              children: [
                PrimaryButton(
                  label: 'Save Warning Summary for Technician',
                  icon: LucideIcons.fileWarning,
                  isCritical: true,
                  onPressed: () async {
                    final report = ref
                        .read(diagnosticControllerProvider.notifier)
                        .buildCriticalWarningReport();
                    await ref
                        .read(historyControllerProvider.notifier)
                        .save(report);
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Warning summary saved locally.'),
                        ),
                      );
                      context.go('/history');
                    }
                  },
                ),
                const SizedBox(height: AppSpacing.sm),
                SecondaryButton(
                  label: 'Return to Home',
                  onPressed: () => context.go('/home'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
