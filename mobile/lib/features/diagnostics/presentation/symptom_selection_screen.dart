import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/app_buttons.dart';
import '../../../core/widgets/repair_lens_app_bar.dart';
import '../../../core/widgets/selectable_option_card.dart';
import '../../../core/widgets/status_chip.dart';
import '../../settings/application/settings_controller.dart';
import '../application/diagnostic_controller.dart';
import '../data/diagnostic_catalog.dart';

/// Screen 6: Symptom Selection (Step 3 of 4)
class SymptomSelectionScreen extends ConsumerStatefulWidget {
  const SymptomSelectionScreen({super.key});

  @override
  ConsumerState<SymptomSelectionScreen> createState() =>
      _SymptomSelectionScreenState();
}

class _SymptomSelectionScreenState
    extends ConsumerState<SymptomSelectionScreen> {
  String _selectedCategory = 'All';
  String _searchQuery = '';
  late final TextEditingController _customCtrl;

  @override
  void initState() {
    super.initState();
    _customCtrl = TextEditingController(
      text: ref.read(diagnosticControllerProvider).customSymptomText,
    );
  }

  @override
  void dispose() {
    _customCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final state = ref.watch(diagnosticControllerProvider);
    final notifier = ref.read(diagnosticControllerProvider.notifier);
    final textOnlyDefault = ref
        .watch(settingsControllerProvider)
        .textOnlyDefault;

    final filtered = DiagnosticCatalog.symptoms.where((s) {
      final matchesCategory =
          _selectedCategory == 'All' || s.category == _selectedCategory;
      final matchesQuery =
          _searchQuery.isEmpty ||
          s.title.toLowerCase().contains(_searchQuery) ||
          s.category.toLowerCase().contains(_searchQuery);
      return matchesCategory && matchesQuery;
    }).toList();

    return Scaffold(
      appBar: RepairLensAppBar(
        title: 'Select Symptoms',
        onBack: () => context.pop(),
      ),
      body: Column(
        children: [
          const StepProgressBar(currentStep: 3, totalSteps: 4),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(AppSpacing.screenHorizontal),
              children: [
                DeviceBadge(
                  label:
                      '${state.device.brand} ${state.device.model} · Safety check passed',
                  icon: LucideIcons.shieldCheck,
                ),
                const SizedBox(height: AppSpacing.md),
                TextField(
                  onChanged: (v) =>
                      setState(() => _searchQuery = v.trim().toLowerCase()),
                  decoration: const InputDecoration(
                    prefixIcon: Icon(LucideIcons.search, size: 18),
                    hintText:
                        'Search symptoms (e.g., screen, battery, charging)',
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                SizedBox(
                  height: 36,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: DiagnosticCatalog.symptomCategories.length,
                    separatorBuilder: (_, _) =>
                        const SizedBox(width: AppSpacing.sm),
                    itemBuilder: (context, index) {
                      final cat = DiagnosticCatalog.symptomCategories[index];
                      final active = cat == _selectedCategory;
                      return ChoiceChip(
                        label: Text(cat),
                        selected: active,
                        onSelected: (_) =>
                            setState(() => _selectedCategory = cat),
                        selectedColor: palette.primary,
                        backgroundColor: palette.surface,
                        labelStyle: Theme.of(context).textTheme.labelMedium
                            ?.copyWith(
                              color: active
                                  ? Colors.white
                                  : palette.textSecondary,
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
                const SizedBox(height: AppSpacing.lg),
                ...filtered.map(
                  (symptom) => Padding(
                    padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                    child: SelectableOptionCard(
                      title: symptom.title,
                      subtitle: symptom.category,
                      selected: state.selectedSymptomIds.contains(symptom.id),
                      isMultiSelect: true,
                      onTap: () => notifier.toggleSymptom(symptom.id),
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                TextField(
                  controller: _customCtrl,
                  onChanged: notifier.setCustomSymptomText,
                  maxLines: 2,
                  decoration: const InputDecoration(
                    labelText: 'Describe another symptom (optional)',
                    hintText:
                        'e.g., Phone restarts when battery drops below 20%',
                  ),
                ),
                if (!textOnlyDefault) ...[
                  const SizedBox(height: AppSpacing.lg),
                  Container(
                    padding: const EdgeInsets.all(AppSpacing.lg),
                    decoration: BoxDecoration(
                      color: palette.surface,
                      borderRadius: BorderRadius.circular(AppRadii.lg),
                      border: Border.all(color: palette.border),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(
                              LucideIcons.camera,
                              size: 20,
                              color: palette.primary,
                            ),
                            const SizedBox(width: AppSpacing.sm),
                            Expanded(
                              child: Text(
                                'Have a photo? Optional AI Camera Scan',
                                style: Theme.of(context).textTheme.labelLarge,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: AppSpacing.xs),
                        Text(
                          'Camera is optional — you can continue with text only.',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                        const SizedBox(height: AppSpacing.md),
                        SecondaryButton(
                          label: 'Open Scanner',
                          icon: LucideIcons.scan,
                          onPressed: () => context.push('/diagnose/camera'),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
          StickyActionBar(
            children: [
              PrimaryButton(
                label: 'Continue (${state.selectedSymptomsCount} selected)',
                onPressed: state.selectedSymptomsCount > 0
                    ? () {
                        notifier.setQuestionIndex(0);
                        context.push('/diagnose/questionnaire');
                      }
                    : null,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
