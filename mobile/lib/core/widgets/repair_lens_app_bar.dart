import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';

class RepairLensAppBar extends StatelessWidget implements PreferredSizeWidget {
  const RepairLensAppBar({
    required this.title,
    this.subtitle,
    this.onBack,
    this.actions,
    this.showBorder = true,
    super.key,
  });

  final String title;
  final String? subtitle;
  final VoidCallback? onBack;
  final List<Widget>? actions;
  final bool showBorder;

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return AppBar(
      automaticallyImplyLeading: false,
      leading: onBack != null
          ? IconButton(
              icon: const Icon(LucideIcons.arrowLeft, size: 20),
              onPressed: onBack,
              tooltip: 'Back',
            )
          : null,
      title: subtitle == null
          ? Text(title)
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: Theme.of(context).textTheme.titleLarge),
                Text(
                  subtitle!,
                  style: Theme.of(context).textTheme.bodySmall
                      ?.copyWith(color: palette.textMuted, fontSize: 12),
                ),
              ],
            ),
      actions: actions,
      bottom: showBorder
          ? PreferredSize(
              preferredSize: const Size.fromHeight(1),
              child: Divider(color: palette.border, height: 1),
            )
          : null,
    );
  }
}

class StepProgressBar extends StatelessWidget {
  const StepProgressBar({
    required this.currentStep,
    required this.totalSteps,
    this.label,
    this.isMandatory = false,
    super.key,
  });

  final int currentStep;
  final int totalSteps;
  final String? label;
  final bool isMandatory;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final progress = (currentStep / totalSteps).clamp(0.0, 1.0);
    return Container(
      color: palette.surface,
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.screenHorizontal,
        AppSpacing.sm,
        AppSpacing.screenHorizontal,
        AppSpacing.md,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                label ?? 'Step $currentStep of $totalSteps',
                style: Theme.of(context).textTheme.labelMedium
                    ?.copyWith(color: palette.primary),
              ),
              if (isMandatory) ...[
                const SizedBox(width: AppSpacing.sm),
                Text(
                  '· Mandatory',
                  style: Theme.of(context).textTheme.labelMedium
                      ?.copyWith(color: palette.warningOnSurface),
                ),
              ],
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          ClipRRect(
            borderRadius: BorderRadius.circular(AppRadii.pill),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 5,
              backgroundColor: palette.surfaceElevated,
              valueColor: AlwaysStoppedAnimation<Color>(palette.primary),
            ),
          ),
        ],
      ),
    );
  }
}
