import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/app_buttons.dart';
import '../../../core/widgets/repair_lens_app_bar.dart';
import '../../../core/widgets/selectable_option_card.dart';
import '../application/diagnostic_controller.dart';
import '../data/diagnostic_catalog.dart';

/// Screen 4: Device Brand and Model Selection (Step 1 of 4)
class DeviceSelectionScreen extends ConsumerStatefulWidget {
  const DeviceSelectionScreen({super.key});

  @override
  ConsumerState<DeviceSelectionScreen> createState() =>
      _DeviceSelectionScreenState();
}

class _DeviceSelectionScreenState extends ConsumerState<DeviceSelectionScreen> {
  final _searchController = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _showManualEntrySheet() async {
    final brandCtrl = TextEditingController();
    final modelCtrl = TextEditingController();
    final confirmed = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadii.xl)),
      ),
      builder: (ctx) => Padding(
        padding: EdgeInsets.fromLTRB(
          AppSpacing.xl,
          AppSpacing.xl,
          AppSpacing.xl,
          MediaQuery.of(ctx).viewInsets.bottom + AppSpacing.xl,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Enter device manually',
              style: Theme.of(ctx).textTheme.titleLarge,
            ),
            const SizedBox(height: AppSpacing.md),
            TextField(
              controller: brandCtrl,
              decoration: const InputDecoration(
                labelText: 'Brand',
                hintText: 'e.g., Nothing, Asus, Vivo',
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            TextField(
              controller: modelCtrl,
              decoration: const InputDecoration(
                labelText: 'Model',
                hintText: 'e.g., Phone (2a)',
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            PrimaryButton(
              label: 'Save Device',
              onPressed: () => Navigator.of(ctx).pop(true),
            ),
          ],
        ),
      ),
    );
    if (confirmed == true && mounted) {
      ref
          .read(diagnosticControllerProvider.notifier)
          .setManualDevice(brand: brandCtrl.text, model: modelCtrl.text);
    }
    brandCtrl.dispose();
    modelCtrl.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final state = ref.watch(diagnosticControllerProvider);
    final notifier = ref.read(diagnosticControllerProvider.notifier);

    final brands = DiagnosticCatalog.brandsAndModels.keys.toList();
    final models =
        (DiagnosticCatalog.brandsAndModels[state.selectedBrand] ??
                const <String>[])
            .where(
              (m) =>
                  _query.isEmpty ||
                  m.toLowerCase().contains(_query) ||
                  state.selectedBrand.toLowerCase().contains(_query),
            )
            .toList();

    return Scaffold(
      appBar: RepairLensAppBar(
        title: 'Select Device',
        onBack: () => context.pop(),
      ),
      body: Column(
        children: [
          const StepProgressBar(currentStep: 1, totalSteps: 4),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(AppSpacing.screenHorizontal),
              children: [
                TextField(
                  controller: _searchController,
                  onChanged: (v) =>
                      setState(() => _query = v.trim().toLowerCase()),
                  decoration: const InputDecoration(
                    prefixIcon: Icon(LucideIcons.search, size: 18),
                    hintText:
                        'Search brand or model (e.g., Pixel 8, iPhone 15)',
                  ),
                ),
                const SizedBox(height: AppSpacing.xl),
                Text(
                  'Popular Brands',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: AppSpacing.md),
                GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: brands.length,
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 3,
                    mainAxisSpacing: AppSpacing.sm,
                    crossAxisSpacing: AppSpacing.sm,
                    childAspectRatio: 2.2,
                  ),
                  itemBuilder: (context, index) {
                    final brand = brands[index];
                    final selected =
                        !state.isManualDevice && state.selectedBrand == brand;
                    return Material(
                      color: selected ? palette.primarySoft : palette.surface,
                      borderRadius: BorderRadius.circular(AppRadii.md),
                      child: InkWell(
                        onTap: () => notifier.selectBrand(brand),
                        borderRadius: BorderRadius.circular(AppRadii.md),
                        child: Container(
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(AppRadii.md),
                            border: Border.all(
                              color: selected
                                  ? palette.primary
                                  : palette.border,
                              width: selected ? 1.8 : 1,
                            ),
                          ),
                          child: Text(
                            brand,
                            style: Theme.of(context).textTheme.labelLarge
                                ?.copyWith(
                                  color: selected
                                      ? palette.primary
                                      : palette.textPrimary,
                                ),
                          ),
                        ),
                      ),
                    );
                  },
                ),
                const SizedBox(height: AppSpacing.xl),
                Text(
                  state.isManualDevice
                      ? 'Manual Device Entry'
                      : 'Select Model (${state.selectedBrand})',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: AppSpacing.md),
                if (state.isManualDevice)
                  SelectableOptionCard(
                    title: '${state.selectedBrand} ${state.selectedModel}',
                    subtitle: 'Entered manually',
                    leadingIcon: LucideIcons.smartphone,
                    selected: true,
                    onTap: _showManualEntrySheet,
                  )
                else
                  ...models.map(
                    (model) => Padding(
                      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                      child: SelectableOptionCard(
                        title: model,
                        selected: state.selectedModel == model,
                        onTap: () => notifier.selectModel(model),
                      ),
                    ),
                  ),
                const SizedBox(height: AppSpacing.sm),
                TextButton.icon(
                  onPressed: _showManualEntrySheet,
                  icon: Icon(
                    LucideIcons.edit3,
                    size: 16,
                    color: palette.primary,
                  ),
                  label: Text(
                    'Model not listed? Enter manually',
                    style: Theme.of(context).textTheme.labelLarge
                        ?.copyWith(color: palette.primary),
                  ),
                ),
              ],
            ),
          ),
          StickyActionBar(
            children: [
              PrimaryButton(
                label: 'Continue to Safety Check',
                onPressed: state.selectedModel.isEmpty
                    ? null
                    : () => context.push('/diagnose/safety-check'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
