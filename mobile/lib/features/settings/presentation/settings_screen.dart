import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/repair_lens_app_bar.dart';
import '../../../core/widgets/repair_lens_bottom_nav.dart';
import '../../../core/widgets/selectable_option_card.dart';
import '../../../core/widgets/status_chip.dart';
import '../../diagnostics/application/diagnostic_controller.dart';
import '../../history/application/history_controller.dart';
import '../application/settings_controller.dart';

/// Screen 14: Settings and Privacy
class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  Future<void> _confirmDeleteAll(BuildContext context, WidgetRef ref) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete all local history?'),
        content: const Text(
          'This removes every saved diagnostic session and handover summary from this device.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(
              'Delete',
              style: TextStyle(color: context.palette.critical),
            ),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await ref.read(historyControllerProvider.notifier).deleteAll();
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Local diagnostic history deleted.')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final palette = context.palette;
    final settings = ref.watch(settingsControllerProvider);
    final notifier = ref.read(settingsControllerProvider.notifier);
    final offlinePreview = ref
        .watch(diagnosticControllerProvider)
        .isOfflinePreview;

    return Scaffold(
      appBar: const RepairLensAppBar(title: 'Settings & Privacy'),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.screenHorizontal),
        children: [
          Text('Appearance', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: AppSpacing.sm),
          _SettingsGroupCard(
            children: [
              Padding(
                padding: const EdgeInsets.all(AppSpacing.lg),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Theme',
                      style: Theme.of(context).textTheme.labelLarge,
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    SegmentedChoicePill<ThemeMode>(
                      selected: settings.themeMode,
                      onSelected: notifier.setThemeMode,
                      options: const [
                        (value: ThemeMode.light, label: 'Light'),
                        (value: ThemeMode.dark, label: 'Dark'),
                        (value: ThemeMode.system, label: 'System'),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),
          Text(
            'Diagnostics & Safety',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: AppSpacing.sm),
          _SettingsGroupCard(
            children: [
              SwitchListTile(
                title: const Text('Text-only mode by default'),
                subtitle: const Text('Skip camera prompts automatically'),
                value: settings.textOnlyDefault,
                onChanged: notifier.setTextOnlyDefault,
              ),
              const Divider(),
              ListTile(
                leading: const Icon(LucideIcons.lock, size: 18),
                title: const Text('Mandatory safety check'),
                trailing: const StatusChip(
                  label: 'Always On',
                  kind: StatusChipKind.confirmed,
                ),
              ),
              const Divider(),
              ListTile(
                leading: const Icon(LucideIcons.shieldAlert, size: 18),
                title: const Text('Safety emergency guide'),
                trailing: const Icon(LucideIcons.chevronRight, size: 18),
                onTap: () => context.push('/safety/critical'),
              ),
              const Divider(),
              SwitchListTile(
                title: const Text('Simulate offline banner'),
                subtitle: const Text('Development preview for offline state'),
                value: offlinePreview,
                onChanged: (v) => ref
                    .read(diagnosticControllerProvider.notifier)
                    .setOfflinePreview(v),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),
          Text(
            'Privacy & Data',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: AppSpacing.sm),
          _SettingsGroupCard(
            children: [
              SwitchListTile(
                title: const Text('Local-only diagnostic history'),
                subtitle: const Text('Keep sessions on this device only'),
                value: settings.localOnlyHistory,
                onChanged: notifier.setLocalOnlyHistory,
              ),
              const Divider(),
              ListTile(
                leading: Icon(
                  LucideIcons.trash2,
                  size: 18,
                  color: palette.critical,
                ),
                title: Text(
                  'Delete all local history',
                  style: TextStyle(color: palette.critical),
                ),
                onTap: () => _confirmDeleteAll(context, ref),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),
          Text(
            'About RepairLens',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: AppSpacing.sm),
          _SettingsGroupCard(
            children: [
              ListTile(
                title: const Text('Version'),
                trailing: Text(
                  '0.1.0 (V1 UI Review)',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ),
              const Divider(),
              Padding(
                padding: const EdgeInsets.all(AppSpacing.lg),
                child: Text(
                  'RepairLens provides informational guidance only and does not replace certified repair professionals. Live backend and C++ engine integration are not active in this build.',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),
        ],
      ),
      bottomNavigationBar: RepairLensBottomNav(
        currentIndex: 3,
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

class _SettingsGroupCard extends StatelessWidget {
  const _SettingsGroupCard({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Container(
      decoration: BoxDecoration(
        color: palette.surface,
        borderRadius: BorderRadius.circular(AppRadii.lg),
        border: Border.all(color: palette.border),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(children: children),
    );
  }
}
