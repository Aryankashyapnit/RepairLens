import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/repair_lens_app_bar.dart';
import '../../../core/widgets/selectable_option_card.dart';
import '../../../core/widgets/status_chip.dart';
import '../../diagnostics/application/diagnostic_controller.dart';
import '../../history/application/history_controller.dart';
import '../application/settings_controller.dart';

/// V2 Consumer Settings & Privacy (pushed from top-right gear button; no bottom nav).
/// Contains no development-only or debug toggles.
class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  Future<void> _confirmDeleteAll(BuildContext context, WidgetRef ref) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete all local history?'),
        content: const Text(
          'This removes every saved diagnostic conversation and handover summary from this device.',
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

  void _showPrivacyNotice(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadii.xl)),
      ),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.all(AppSpacing.xxl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Privacy & AI Notice',
              style: Theme.of(ctx).textTheme.titleLarge,
            ),
            const SizedBox(height: AppSpacing.md),
            Text(
              '• Diagnostic history is stored locally on your device.\n'
              '• Photos are strictly optional and are never uploaded without your confirmation.\n'
              '• Live AI analysis and the rule engine are not connected yet — RepairLens never shows fake accuracy percentages.\n'
              '• Always consult a certified technician before opening a sealed smartphone.',
              style: Theme.of(ctx).textTheme.bodyMedium,
            ),
            const SizedBox(height: AppSpacing.lg),
            Align(
              alignment: Alignment.centerRight,
              child: TextButton(
                onPressed: () => Navigator.of(ctx).pop(),
                child: const Text('Close'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final palette = context.palette;
    final settings = ref.watch(settingsControllerProvider);
    final notifier = ref.read(settingsControllerProvider.notifier);

    return Scaffold(
      appBar: RepairLensAppBar(
        title: 'Settings & Privacy',
        onBack: () => context.canPop() ? context.pop() : context.go('/home'),
      ),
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
            'Assistant & Safety',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: AppSpacing.sm),
          _SettingsGroupCard(
            children: [
              SwitchListTile(
                title: const Text('Text-only by default'),
                subtitle: const Text('Skip camera prompts automatically'),
                value: settings.textOnlyDefault,
                onChanged: notifier.setTextOnlyDefault,
              ),
              const Divider(),
              const ListTile(
                leading: Icon(LucideIcons.lock, size: 18),
                title: Text('Mandatory safety checks'),
                trailing: StatusChip(
                  label: 'Always On',
                  kind: StatusChipKind.confirmed,
                ),
              ),
              const Divider(),
              ListTile(
                leading: const Icon(LucideIcons.shieldAlert, size: 18),
                title: const Text('Urgent safety guide'),
                trailing: const Icon(LucideIcons.chevronRight, size: 18),
                onTap: () => context.push('/safety/critical'),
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
                title: const Text('Keep history on this device'),
                subtitle: const Text('Store diagnostic summaries locally only'),
                value: settings.localOnlyHistory,
                onChanged: notifier.setLocalOnlyHistory,
              ),
              const Divider(),
              ListTile(
                leading: const Icon(LucideIcons.image, size: 18),
                title: const Text('Clear cached photos'),
                trailing: const Icon(LucideIcons.chevronRight, size: 18),
                onTap: () {
                  ref
                      .read(diagnosticControllerProvider.notifier)
                      .setCapturedImage(null);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Temporary photo attachment cleared.'),
                    ),
                  );
                },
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
              const Divider(),
              ListTile(
                leading: const Icon(LucideIcons.info, size: 18),
                title: const Text('Privacy & AI notice'),
                subtitle: const Text('How optional photos and AI are handled'),
                trailing: const Icon(LucideIcons.chevronRight, size: 18),
                onTap: () => _showPrivacyNotice(context),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),
          Text('About', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: AppSpacing.sm),
          _SettingsGroupCard(
            children: [
              ListTile(
                title: const Text('Version'),
                trailing: Text(
                  'RepairLens 2.0',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ),
              const Divider(),
              Padding(
                padding: const EdgeInsets.all(AppSpacing.lg),
                child: Text(
                  'Informational guidance only. Always consult a certified repair technician before opening a device.',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),
        ],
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
