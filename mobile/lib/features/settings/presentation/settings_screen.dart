import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/repair_lens_app_bar.dart';
import '../../../core/providers.dart';
import '../../history/application/history_controller.dart';
import '../application/settings_controller.dart';

/// Minimal consumer Settings screen. No development-only toggles.
class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  Future<void> _showBetaInviteDialog(BuildContext context, WidgetRef ref) async {
    final storage = ref.read(secureStorageProvider);
    final existing = await storage.readBetaInviteCode();
    if (!context.mounted) return;
    final ctrl = TextEditingController(text: existing ?? '');
    final saved = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Private Beta Invite Code'),
        content: TextField(
          controller: ctrl,
          obscureText: true,
          decoration: const InputDecoration(
            hintText: 'Paste your beta invite code',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () async {
              await storage.clearBetaInviteCode();
              if (ctx.mounted) Navigator.of(ctx).pop(false);
            },
            child: const Text('Clear'),
          ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Save'),
          ),
        ],
      ),
    );
    if (saved == true && ctrl.text.trim().isNotEmpty) {
      await storage.saveBetaInviteCode(ctrl.text.trim());
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Beta invite code saved securely.')),
        );
      }
    }
    ctrl.dispose();
  }

  Future<void> _confirmDeleteAll(BuildContext context, WidgetRef ref) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete all local history?'),
        content: const Text(
          'This removes every saved diagnostic summary from this device.',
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

  void _showPrivacySheet(BuildContext context) {
    final palette = context.palette;
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: palette.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadii.xl)),
      ),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.xl),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Privacy & Data',
                style: Theme.of(ctx).textTheme.titleLarge,
              ),
              const SizedBox(height: AppSpacing.md),
              Text(
                '• Photos are strictly optional and only uploaded with your consent.\n'
                '• Diagnostic history is stored locally on your phone and can be deleted anytime.\n'
                '• RepairLens never displays fabricated accuracy percentages.',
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
        title: 'Settings',
        onBack: () => context.canPop() ? context.pop() : context.go('/home'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.screenHorizontal),
        children: [
          Text(
            'Appearance',
            style: Theme.of(context).textTheme.labelMedium?.copyWith(
                  color: palette.textMuted,
                ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Container(
            padding: const EdgeInsets.all(AppSpacing.md),
            decoration: BoxDecoration(
              color: palette.surface,
              borderRadius: BorderRadius.circular(AppRadii.lg),
              border: Border.all(color: palette.border),
            ),
            child: SegmentedButton<ThemeMode>(
              segments: const [
                ButtonSegment(
                  value: ThemeMode.system,
                  label: Text('System'),
                  icon: Icon(LucideIcons.smartphone, size: 16),
                ),
                ButtonSegment(
                  value: ThemeMode.light,
                  label: Text('Light'),
                  icon: Icon(LucideIcons.sun, size: 16),
                ),
                ButtonSegment(
                  value: ThemeMode.dark,
                  label: Text('Dark'),
                  icon: Icon(LucideIcons.moon, size: 16),
                ),
              ],
              selected: {settings.themeMode},
              onSelectionChanged: (s) => notifier.setThemeMode(s.first),
            ),
          ),
          const SizedBox(height: AppSpacing.xl),
          Material(
            color: palette.surface,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppRadii.lg),
              side: BorderSide(color: palette.border),
            ),
            clipBehavior: Clip.antiAlias,
            child: Column(
              children: [
                ListTile(
                  leading: Icon(LucideIcons.keyRound, color: palette.primary),
                  title: const Text('Private beta access'),
                  subtitle: const Text('Enter your invite code'),
                  trailing: const Icon(LucideIcons.chevronRight, size: 18),
                  onTap: () => _showBetaInviteDialog(context, ref),
                ),
                Divider(height: 1, color: palette.border),
                ListTile(
                  leading: Icon(LucideIcons.lock, color: palette.primary),
                  title: const Text('Privacy & data'),
                  trailing: const Icon(LucideIcons.chevronRight, size: 18),
                  onTap: () => _showPrivacySheet(context),
                ),
                Divider(height: 1, color: palette.border),
                ListTile(
                  leading: Icon(LucideIcons.shieldAlert, color: palette.primary),
                  title: const Text('Safety information'),
                  trailing: const Icon(LucideIcons.chevronRight, size: 18),
                  onTap: () => context.push('/safety/critical'),
                ),
                Divider(height: 1, color: palette.border),
                ListTile(
                  leading: Icon(LucideIcons.trash2, color: palette.critical),
                  title: Text(
                    'Delete local history',
                    style: TextStyle(color: palette.critical),
                  ),
                  onTap: () => _confirmDeleteAll(context, ref),
                ),
                Divider(height: 1, color: palette.border),
                ListTile(
                  leading: Icon(LucideIcons.messageSquareHeart, color: palette.primary),
                  title: const Text('Feedback'),
                  subtitle: const Text('Share thoughts inside any diagnostic result'),
                  onTap: () => ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('You can rate helpfulness at the bottom of any Diagnostic Result.'),
                    ),
                  ),
                ),
                Divider(height: 1, color: palette.border),
                ListTile(
                  leading: Icon(LucideIcons.info, color: palette.primary),
                  title: const Text('About RepairLens'),
                  trailing: const Icon(LucideIcons.chevronRight, size: 18),
                  onTap: () => context.push('/about'),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.xl),
          Center(
            child: Text(
              'RepairLens v1.0.0',
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ),
        ],
      ),
    );
  }
}
