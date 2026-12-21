import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/app_buttons.dart';
import '../../../core/widgets/repair_lens_app_bar.dart';
import '../application/diagnostic_controller.dart';
import '../domain/diagnostic_models.dart';

/// Screen 8: Image Preview
class ImagePreviewScreen extends ConsumerStatefulWidget {
  const ImagePreviewScreen({super.key});

  @override
  ConsumerState<ImagePreviewScreen> createState() => _ImagePreviewScreenState();
}

class _ImagePreviewScreenState extends ConsumerState<ImagePreviewScreen> {
  late final TextEditingController _noteCtrl;

  @override
  void initState() {
    super.initState();
    _noteCtrl = TextEditingController(
      text: ref.read(diagnosticControllerProvider).imageNote,
    );
  }

  @override
  void dispose() {
    _noteCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final state = ref.watch(diagnosticControllerProvider);
    final notifier = ref.read(diagnosticControllerProvider.notifier);
    final imagePath = state.capturedImagePath;

    return Scaffold(
      appBar: RepairLensAppBar(
        title: 'Review Photo',
        onBack: () => context.pop(),
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(AppSpacing.screenHorizontal),
              children: [
                AspectRatio(
                  aspectRatio: 4 / 3,
                  child: Container(
                    decoration: BoxDecoration(
                      color: palette.surfaceElevated,
                      borderRadius: BorderRadius.circular(AppRadii.lg),
                      border: Border.all(color: palette.border),
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        if (imagePath != null &&
                            !kIsWeb &&
                            File(imagePath).existsSync())
                          Image.file(File(imagePath), fit: BoxFit.cover)
                        else
                          Center(
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  LucideIcons.image,
                                  size: 48,
                                  color: palette.textMuted,
                                ),
                                const SizedBox(height: AppSpacing.sm),
                                Text(
                                  imagePath != null
                                      ? 'Photo attached locally'
                                      : 'No photo selected',
                                  style: Theme.of(context).textTheme.bodySmall,
                                ),
                              ],
                            ),
                          ),
                        Positioned(
                          top: AppSpacing.md,
                          left: AppSpacing.md,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: AppSpacing.sm + 2,
                              vertical: AppSpacing.xs + 1,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.black.withValues(alpha: 0.65),
                              borderRadius: BorderRadius.circular(
                                AppRadii.pill,
                              ),
                            ),
                            child: const Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  LucideIcons.lock,
                                  size: 12,
                                  color: Colors.white,
                                ),
                                SizedBox(width: 4),
                                Text(
                                  'Processed only after confirmation',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 11,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),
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
                      Text(
                        'Photo quality check',
                        style: Theme.of(context).textTheme.labelLarge,
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      _CheckRow(
                        icon: LucideIcons.checkCircle2,
                        color: palette.primary,
                        text: 'Well lit and in focus',
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      _CheckRow(
                        icon: LucideIcons.checkCircle2,
                        color: palette.primary,
                        text: 'Area of concern is visible',
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      _CheckRow(
                        icon: LucideIcons.info,
                        color: palette.textSecondary,
                        text: 'Avoid capturing personal info on screen',
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                Container(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  decoration: BoxDecoration(
                    color: palette.primarySoft,
                    borderRadius: BorderRadius.circular(AppRadii.md),
                  ),
                  child: Text(
                    'Photos help narrow down observations — they are never treated as confirmed faults on their own. AI photo analysis is not connected in this V1 build.',
                    style: Theme.of(context).textTheme.bodySmall
                        ?.copyWith(color: palette.textPrimary),
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                TextField(
                  controller: _noteCtrl,
                  onChanged: notifier.setImageNote,
                  decoration: const InputDecoration(
                    labelText: 'Add a short note (optional)',
                    hintText: 'e.g., Visible gap near left edge',
                  ),
                ),
              ],
            ),
          ),
          StickyActionBar(
            children: [
              PrimaryButton(
                label: 'Use Photo & Continue',
                onPressed: () => context.push('/diagnose/questionnaire'),
              ),
              const SizedBox(height: AppSpacing.sm),
              Row(
                children: [
                  Expanded(
                    child: SecondaryButton(
                      label: 'Retake',
                      icon: LucideIcons.rotateCcw,
                      onPressed: () {
                        notifier.setCapturedImage(null);
                        context.pop();
                      },
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: SecondaryButton(
                      label: 'Skip — Text Only',
                      icon: LucideIcons.messageSquareText,
                      onPressed: () {
                        notifier.setCapturedImage(null);
                        notifier.setInputMode(DiagnosticInputMode.textOnly);
                        context.push('/diagnose/questionnaire');
                      },
                    ),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _CheckRow extends StatelessWidget {
  const _CheckRow({
    required this.icon,
    required this.color,
    required this.text,
  });

  final IconData icon;
  final Color color;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 16, color: color),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          child: Text(text, style: Theme.of(context).textTheme.bodySmall),
        ),
      ],
    );
  }
}
