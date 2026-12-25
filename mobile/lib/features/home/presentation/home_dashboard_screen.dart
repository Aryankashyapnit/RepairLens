import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/repair_lens_bottom_nav.dart';
import '../../../core/widgets/smartphone_illustration.dart';
import '../../diagnostics/application/diagnostic_controller.dart';
import '../../diagnostics/domain/diagnostic_models.dart';

class HomeDashboardScreen extends ConsumerStatefulWidget {
  const HomeDashboardScreen({super.key});

  @override
  ConsumerState<HomeDashboardScreen> createState() =>
      _HomeDashboardScreenState();
}

class _HomeDashboardScreenState extends ConsumerState<HomeDashboardScreen> {
  final _composerController = TextEditingController();
  final _picker = ImagePicker();

  static const _deviceCategoryTiles = [
    (
      id: 'smartphones',
      title: 'Smartphones',
      badge: 'Supported',
      icon: LucideIcons.smartphone,
      tint: Color(0xFFC34F24),
    ),
    (
      id: 'laptops',
      title: 'Computers',
      badge: 'Beta',
      icon: LucideIcons.laptop,
      tint: Color(0xFFB45309),
    ),
    (
      id: 'air_conditioners',
      title: 'AC',
      badge: 'Beta',
      icon: LucideIcons.wind,
      tint: Color(0xFF0369A1),
    ),
    (
      id: 'refrigerators',
      title: 'Refrigerator',
      badge: 'Beta',
      icon: LucideIcons.snowflake,
      tint: Color(0xFF0F766E),
    ),
    (
      id: 'washing_machines',
      title: 'Washing machine',
      badge: 'Beta',
      icon: LucideIcons.waves,
      tint: Color(0xFF4338CA),
    ),
    (
      id: 'televisions',
      title: 'TV',
      badge: 'Beta',
      icon: LucideIcons.tv,
      tint: Color(0xFF7C2D12),
    ),
    (
      id: 'kitchen_appliances',
      title: 'Kitchen appliances',
      badge: 'Safety',
      icon: LucideIcons.flame,
      tint: Color(0xFFB91C1C),
    ),
    (
      id: 'electrical_equipment',
      title: 'Electrical equipment',
      badge: 'Safety',
      icon: LucideIcons.zap,
      tint: Color(0xFFD97706),
    ),
    (
      id: 'auto',
      title: 'All devices',
      badge: 'Auto',
      icon: LucideIcons.cpu,
      tint: Color(0xFF57534E),
    ),
  ];

  bool _looksHazardous(String text) {
    final lower = text.toLowerCase();
    return lower.contains('swollen') ||
        lower.contains('bulging') ||
        lower.contains('smoke') ||
        lower.contains('burning') ||
        lower.contains('spark') ||
        lower.contains('shock') ||
        lower.contains('gas leak') ||
        lower.contains('refrigerant') ||
        lower.contains('water') ||
        lower.contains('liquid');
  }

  @override
  void dispose() {
    _composerController.dispose();
    super.dispose();
  }

  void _startWithPrompt() {
    final text = _composerController.text.trim();
    if (text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Describe what is happening or pick an issue below.'),
        ),
      );
      return;
    }
    final notifier = ref.read(diagnosticControllerProvider.notifier);
    notifier.resetSession(inputMode: DiagnosticInputMode.textOnly);
    notifier.setCustomSymptomText(text);
    notifier.ensureRemoteSession(initialPrompt: text);
    _composerController.clear();
    context.push('/assistant');
  }

  void _startCategory(String categoryId, String title) {
    final notifier = ref.read(diagnosticControllerProvider.notifier);
    notifier.resetSession(
      inputMode: DiagnosticInputMode.textOnly,
      category: categoryId,
    );
    if (categoryId != 'auto') {
      notifier.setCustomSymptomText('Checking $title issue');
    }
    notifier.ensureRemoteSession(
      initialPrompt: categoryId == 'auto' ? null : 'Checking $title issue',
    );
    context.push('/assistant');
  }

  Future<void> _pickFromGallery() async {
    try {
      final file = await _picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 1600,
        imageQuality: 85,
      );
      if (file == null || !mounted) return;
      final notifier = ref.read(diagnosticControllerProvider.notifier);
      notifier.resetSession(inputMode: DiagnosticInputMode.cameraAndText);
      notifier.setCapturedImage(file.path);
      if (_composerController.text.trim().isNotEmpty) {
        notifier.setCustomSymptomText(_composerController.text.trim());
      }
      notifier.ensureRemoteSession(
        initialPrompt: _composerController.text.trim().isNotEmpty
            ? _composerController.text.trim()
            : 'Attached smartphone photo for exterior inspection',
      );
      _composerController.clear();
      context.push('/assistant');
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not access gallery right now.')),
      );
    }
  }

  void _showSafetyHelpSheet() {
    final palette = context.palette;
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: palette.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadii.xl)),
      ),
      builder: (_) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.xl),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(LucideIcons.shieldAlert, color: palette.critical),
                  const SizedBox(width: AppSpacing.sm),
                  Text(
                    'When to stop immediately',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.md),
              Text(
                'Do not charge, press, or open a phone showing battery swelling, smoke, sparks, burning odor, extreme idle heat, or recent liquid immersion. Move it to a non-flammable surface and seek certified repair.',
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              const SizedBox(height: AppSpacing.lg),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: () {
                    Navigator.of(context).pop();
                    context.push('/safety/critical');
                  },
                  style: FilledButton.styleFrom(
                    backgroundColor: palette.critical,
                  ),
                  child: const Text('View emergency safety steps'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final session = ref.watch(diagnosticControllerProvider);
    final liveText = _composerController.text;
    final showInlineHazardAlert = _looksHazardous(liveText);

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.screenHorizontal,
            AppSpacing.md,
            AppSpacing.screenHorizontal,
            AppSpacing.xxl,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Clean brand header + top-right Safety Help & Settings
              Row(
                children: [
                  const RepairLensLogoMark(size: 34),
                  const SizedBox(width: AppSpacing.sm),
                  Text(
                    'RepairLens',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const Spacer(),
                  IconButton(
                    tooltip: 'Safety help',
                    onPressed: _showSafetyHelpSheet,
                    icon: Icon(
                      LucideIcons.shieldAlert,
                      size: 20,
                      color: palette.textSecondary,
                    ),
                  ),
                  IconButton(
                    tooltip: 'Settings & Privacy',
                    onPressed: () => context.push('/settings'),
                    icon: Icon(
                      LucideIcons.settings,
                      size: 20,
                      color: palette.textSecondary,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.md),

              // Original smartphone diagnostic illustration
              const SmartphoneDiagnosticIllustration(height: 92),
              const SizedBox(height: AppSpacing.sm),

              // Consumer AI hero heading
              Center(
                child: Text(
                  "What's not working?",
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.displaySmall,
                ),
              ),
              const SizedBox(height: AppSpacing.xs),
              Center(
                child: Text(
                  'Scan Anything. Understand the Problem.',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ),
              const SizedBox(height: AppSpacing.xl),

              // Resume session pill when applicable
              if (session.hasActiveSession) ...[
                InkWell(
                  onTap: () => context.push('/assistant'),
                  borderRadius: BorderRadius.circular(AppRadii.lg),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.lg,
                      vertical: AppSpacing.md,
                    ),
                    decoration: BoxDecoration(
                      color: palette.primarySoft,
                      borderRadius: BorderRadius.circular(AppRadii.lg),
                      border: Border.all(
                        color: palette.primary.withValues(alpha: 0.25),
                      ),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          LucideIcons.messageSquareDot,
                          size: 18,
                          color: palette.primary,
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        Expanded(
                          child: Text(
                            session.isDeviceSelected
                                ? 'Resume ${session.selectedBrand} ${session.selectedModel} check'
                                : 'Resume your active diagnostic check',
                            style: Theme.of(context)
                                .textTheme
                                .labelLarge
                                ?.copyWith(color: palette.primaryPressed),
                          ),
                        ),
                        Icon(
                          LucideIcons.arrowRight,
                          size: 16,
                          color: palette.primary,
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
              ],

              // Natural-language composer card
              Container(
                padding: const EdgeInsets.all(AppSpacing.md),
                decoration: BoxDecoration(
                  color: palette.surface,
                  borderRadius: BorderRadius.circular(AppRadii.xl),
                  border: Border.all(color: palette.border),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.04),
                      blurRadius: 18,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    TextField(
                      controller: _composerController,
                      minLines: 2,
                      maxLines: 4,
                      onChanged: (_) => setState(() {}),
                      textInputAction: TextInputAction.send,
                      onSubmitted: (_) => _startWithPrompt(),
                      decoration: const InputDecoration(
                        hintText: 'Describe your device problem or upload a photo.',
                        border: InputBorder.none,
                        enabledBorder: InputBorder.none,
                        focusedBorder: InputBorder.none,
                        filled: false,
                        contentPadding: EdgeInsets.symmetric(
                          horizontal: AppSpacing.sm,
                          vertical: AppSpacing.xs,
                        ),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Row(
                      children: [
                        IconButton(
                          tooltip: 'Open camera scan',
                          onPressed: () => context.go('/scan'),
                          icon: Icon(
                            LucideIcons.camera,
                            size: 20,
                            color: palette.textSecondary,
                          ),
                        ),
                        IconButton(
                          tooltip: 'Attach gallery photo',
                          onPressed: _pickFromGallery,
                          icon: Icon(
                            LucideIcons.image,
                            size: 20,
                            color: palette.textSecondary,
                          ),
                        ),
                        const Spacer(),
                        Semantics(
                          button: true,
                          label: 'Start diagnosis',
                          child: InkWell(
                            onTap: _startWithPrompt,
                            borderRadius: BorderRadius.circular(AppRadii.pill),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: AppSpacing.lg,
                                vertical: 10,
                              ),
                              decoration: BoxDecoration(
                                color: palette.primary,
                                borderRadius:
                                    BorderRadius.circular(AppRadii.pill),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    'Start',
                                    style: Theme.of(context)
                                        .textTheme
                                        .labelLarge
                                        ?.copyWith(
                                          color: Theme.of(context).brightness ==
                                                  Brightness.dark
                                              ? const Color(0xFF151311)
                                              : Colors.white,
                                        ),
                                  ),
                                  const SizedBox(width: 6),
                                  Icon(
                                    LucideIcons.arrowUp,
                                    size: 16,
                                    color: Theme.of(context).brightness ==
                                            Brightness.dark
                                        ? const Color(0xFF151311)
                                        : Colors.white,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              // Context-sensitive immediate safety warning
              if (showInlineHazardAlert) ...[
                const SizedBox(height: AppSpacing.md),
                Container(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  decoration: BoxDecoration(
                    color: palette.criticalSurface,
                    borderRadius: BorderRadius.circular(AppRadii.lg),
                    border: Border.all(
                      color: palette.critical.withValues(alpha: 0.35),
                    ),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        LucideIcons.triangleAlert,
                        size: 20,
                        color: palette.critical,
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      Expanded(
                        child: Text(
                          'Possible safety hazard mentioned. Unplug the phone and tap Diagnose for emergency steps.',
                          style: Theme.of(context)
                              .textTheme
                              .bodySmall
                              ?.copyWith(color: palette.criticalOnSurface),
                        ),
                      ),
                    ],
                  ),
                ),
              ],

              const SizedBox(height: AppSpacing.md),

              // 4 intuitive entry pills connected to the same diagnostic session
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    _QuickActionPill(
                      icon: LucideIcons.scanLine,
                      label: 'Scan a device',
                      palette: palette,
                      onTap: () => context.go('/scan?mode=device'),
                    ),
                    const SizedBox(width: 8),
                    _QuickActionPill(
                      icon: LucideIcons.alertCircle,
                      label: 'Scan an error code',
                      palette: palette,
                      onTap: () => context.go('/scan?mode=error_code'),
                    ),
                    const SizedBox(width: 8),
                    _QuickActionPill(
                      icon: LucideIcons.tag,
                      label: 'Scan a model label',
                      palette: palette,
                      onTap: () => context.go('/scan?mode=nameplate'),
                    ),
                    const SizedBox(width: 8),
                    _QuickActionPill(
                      icon: LucideIcons.messageSquare,
                      label: 'Describe a problem',
                      palette: palette,
                      onTap: () => _startCategory('auto', 'Describe a problem'),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: AppSpacing.lg),
              Text(
                'Device categories',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: AppSpacing.md),

              // 9-tile universal device category grid
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: _deviceCategoryTiles.length,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 3,
                  mainAxisSpacing: AppSpacing.sm,
                  crossAxisSpacing: AppSpacing.sm,
                  childAspectRatio: 1.05,
                ),
                itemBuilder: (context, index) {
                  final item = _deviceCategoryTiles[index];
                  return InkWell(
                    onTap: () => _startCategory(item.id, item.title),
                    borderRadius: BorderRadius.circular(AppRadii.lg),
                    child: Container(
                      padding: const EdgeInsets.all(AppSpacing.sm),
                      decoration: BoxDecoration(
                        color: palette.surface,
                        borderRadius: BorderRadius.circular(AppRadii.lg),
                        border: Border.all(color: palette.border),
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Container(
                            width: 36,
                            height: 36,
                            decoration: BoxDecoration(
                              color: item.tint.withValues(alpha: 0.12),
                              borderRadius: BorderRadius.circular(AppRadii.sm),
                            ),
                            child: Icon(item.icon, size: 18, color: item.tint),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            item.title,
                            textAlign: TextAlign.center,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: Theme.of(context).textTheme.labelMedium,
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: RepairLensBottomNav(
        currentIndex: 0,
        onTap: (idx) {
          if (idx == 1) context.go('/scan');
          if (idx == 2) context.go('/history');
        },
      ),
    );
  }
}

class _QuickActionPill extends StatelessWidget {
  const _QuickActionPill({
    required this.icon,
    required this.label,
    required this.palette,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final RepairLensPalette palette;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ActionChip(
      avatar: Icon(icon, size: 15, color: palette.primary),
      label: Text(
        label,
        style: Theme.of(context).textTheme.labelMedium,
      ),
      backgroundColor: palette.surface,
      side: BorderSide(color: palette.border),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadii.pill),
      ),
      onPressed: onTap,
    );
  }
}
