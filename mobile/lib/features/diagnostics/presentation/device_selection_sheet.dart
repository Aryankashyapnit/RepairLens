import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../application/diagnostic_controller.dart';
import '../data/diagnostic_catalog.dart';

/// Compact bottom sheet for identifying the smartphone under diagnosis.
/// Supports: This phone, Another phone, search, manual entry, and Unknown.
Future<void> showDeviceSelectionSheet(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Colors.transparent,
    builder: (_) => const _DeviceSelectionSheet(),
  );
}

class _DeviceSelectionSheet extends ConsumerStatefulWidget {
  const _DeviceSelectionSheet();

  @override
  ConsumerState<_DeviceSelectionSheet> createState() =>
      _DeviceSelectionSheetState();
}

class _DeviceSelectionSheetState extends ConsumerState<_DeviceSelectionSheet> {
  final _searchController = TextEditingController();
  final _manualBrandController = TextEditingController();
  final _manualModelController = TextEditingController();
  bool _showManual = false;
  String _query = '';

  @override
  void dispose() {
    _searchController.dispose();
    _manualBrandController.dispose();
    _manualModelController.dispose();
    super.dispose();
  }

  void _select(String brand, String model, {bool manual = false}) {
    final notifier = ref.read(diagnosticControllerProvider.notifier);
    notifier.selectDevice(brand, model, isManual: manual);
    notifier.syncDeviceAndSymptomsToBackend();
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    final entries = <(String brand, String model)>[];
    final selectedCat = ref.watch(diagnosticControllerProvider).selectedCategory;
    DiagnosticCatalog.brandsForCategory(selectedCat).forEach((brand, models) {
      for (final model in models) {
        final combined = '$brand $model'.toLowerCase();
        if (_query.isEmpty || combined.contains(_query.toLowerCase())) {
          entries.add((brand, model));
        }
      }
    });

    return Material(
      color: palette.surface,
      borderRadius: const BorderRadius.vertical(
        top: Radius.circular(AppRadii.xl),
      ),
      clipBehavior: Clip.antiAlias,
      child: Container(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.of(context).size.height * 0.82,
        ),
        padding: EdgeInsets.only(bottom: bottomInset),
        child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const SizedBox(height: 10),
          Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: palette.border,
              borderRadius: BorderRadius.circular(AppRadii.pill),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.xl,
              AppSpacing.lg,
              AppSpacing.xl,
              AppSpacing.md,
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Which device is having issues?',
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Choose this device, search models, or enter manually.',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
                IconButton(
                  onPressed: () => Navigator.of(context).pop(),
                  icon: Icon(LucideIcons.x, color: palette.textMuted),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xl),
            child: Row(
              children: [
                Expanded(
                  child: _QuickChoiceTile(
                    icon: LucideIcons.smartphone,
                    title: 'This phone',
                    subtitle: Platform.isAndroid
                        ? 'Current Android device'
                        : 'Current device',
                    palette: palette,
                    onTap: () => _select(
                      Platform.isAndroid ? 'Android' : 'Current',
                      'This device',
                      manual: true,
                    ),
                  ),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: _QuickChoiceTile(
                    icon: LucideIcons.helpCircle,
                    title: 'Unknown',
                    subtitle: 'Skip model lookup',
                    palette: palette,
                    onTap: () => _select('Unknown', 'Unspecified device'),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xl),
            child: TextField(
              controller: _searchController,
              onChanged: (v) => setState(() => _query = v.trim()),
              decoration: InputDecoration(
                hintText: 'Search Vivo, Oppo, Realme, Xiaomi, Samsung, Apple...',
                prefixIcon: Icon(LucideIcons.search, size: 18, color: palette.textMuted),
                suffixIcon: _query.isNotEmpty
                    ? IconButton(
                        icon: const Icon(LucideIcons.x, size: 16),
                        onPressed: () {
                          _searchController.clear();
                          setState(() => _query = '');
                        },
                      )
                    : null,
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          if (_showManual)
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.xl,
                vertical: AppSpacing.sm,
              ),
              child: Container(
                padding: const EdgeInsets.all(AppSpacing.lg),
                decoration: BoxDecoration(
                  color: palette.background,
                  borderRadius: BorderRadius.circular(AppRadii.lg),
                  border: Border.all(color: palette.border),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      'Enter another phone manually',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    TextField(
                      controller: _manualBrandController,
                      decoration: const InputDecoration(
                        hintText: 'Brand (e.g. Vivo, Realme, iQOO)',
                      ),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    TextField(
                      controller: _manualModelController,
                      decoration: const InputDecoration(
                        hintText: 'Model (e.g. V40 Pro, Narzo 70)',
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    Row(
                      children: [
                        TextButton(
                          onPressed: () => setState(() => _showManual = false),
                          child: const Text('Cancel'),
                        ),
                        const Spacer(),
                        FilledButton(
                          onPressed: () {
                            final b = _manualBrandController.text.trim();
                            final m = _manualModelController.text.trim();
                            if (b.isEmpty && m.isEmpty) return;
                            _select(
                              b.isEmpty ? 'Other' : b,
                              m.isEmpty ? 'Unspecified model' : m,
                              manual: true,
                            );
                          },
                          style: FilledButton.styleFrom(
                            backgroundColor: palette.primary,
                          ),
                          child: const Text('Use this model'),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            )
          else
            Flexible(
              child: ListView.separated(
                shrinkWrap: true,
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.xl,
                  AppSpacing.xs,
                  AppSpacing.xl,
                  AppSpacing.lg,
                ),
                itemCount: entries.length + 1,
                separatorBuilder: (_, _) => const SizedBox(height: 6),
                itemBuilder: (context, index) {
                  if (index == entries.length) {
                    return ListTile(
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(AppRadii.md),
                        side: BorderSide(color: palette.border),
                      ),
                      leading: Icon(LucideIcons.pencil, color: palette.primary),
                      title: const Text('Another phone (enter manually)'),
                      subtitle: const Text('Type any brand or model name'),
                      onTap: () => setState(() => _showManual = true),
                    );
                  }
                  final item = entries[index];
                  return ListTile(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(AppRadii.md),
                      side: BorderSide(color: palette.border),
                    ),
                    leading: Icon(
                      LucideIcons.smartphone,
                      size: 18,
                      color: palette.primary,
                    ),
                    title: Text('${item.$1} ${item.$2}'),
                    trailing: Icon(
                      LucideIcons.chevronRight,
                      size: 16,
                      color: palette.textMuted,
                    ),
                    onTap: () => _select(item.$1, item.$2),
                  );
                },
              ),
            ),
        ],
      ),
      ),
    );
  }
}

class _QuickChoiceTile extends StatelessWidget {
  const _QuickChoiceTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.palette,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final RepairLensPalette palette;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppRadii.lg),
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.md),
        decoration: BoxDecoration(
          color: palette.primarySoft.withValues(alpha: 0.5),
          borderRadius: BorderRadius.circular(AppRadii.lg),
          border: Border.all(color: palette.border),
        ),
        child: Row(
          children: [
            Icon(icon, size: 20, color: palette.primary),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: Theme.of(context).textTheme.labelLarge),
                  Text(
                    subtitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
