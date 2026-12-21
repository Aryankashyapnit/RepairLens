import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';

class SafetyBanner extends StatelessWidget {
  const SafetyBanner({
    required this.message,
    this.actionLabel,
    this.onAction,
    this.title,
    super.key,
  });

  final String message;
  final String? title;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md + 2),
      decoration: BoxDecoration(
        color: palette.warningSurface,
        borderRadius: BorderRadius.circular(AppRadii.lg),
        border: Border.all(color: palette.warning),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            LucideIcons.shieldAlert,
            size: 20,
            color: palette.warningOnSurface,
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (title != null) ...[
                  Text(
                    title!,
                    style: Theme.of(context).textTheme.labelLarge
                        ?.copyWith(color: palette.warningOnSurface),
                  ),
                  const SizedBox(height: 2),
                ],
                Text(
                  message,
                  style: Theme.of(context).textTheme.bodySmall
                      ?.copyWith(color: palette.warningOnSurface),
                ),
                if (actionLabel != null && onAction != null) ...[
                  const SizedBox(height: AppSpacing.xs),
                  InkWell(
                    onTap: onAction,
                    child: Text(
                      actionLabel!,
                      style: Theme.of(context).textTheme.labelMedium?.copyWith(
                        color: palette.warningOnSurface,
                        decoration: TextDecoration.underline,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class CriticalAlertHero extends StatelessWidget {
  const CriticalAlertHero({
    required this.headline,
    required this.message,
    super.key,
  });

  final String headline;
  final String message;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Container(
      padding: const EdgeInsets.all(AppSpacing.xl),
      decoration: BoxDecoration(
        color: palette.criticalSurface,
        borderRadius: BorderRadius.circular(AppRadii.lg),
        border: Border.all(color: palette.critical, width: 2),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(AppSpacing.md),
            decoration: BoxDecoration(
              color: palette.critical.withValues(alpha: 0.12),
              shape: BoxShape.circle,
            ),
            child: Icon(
              LucideIcons.octagonAlert,
              size: 32,
              color: palette.critical,
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          Text(
            headline,
            style: Theme.of(context).textTheme.headlineSmall
                ?.copyWith(color: palette.criticalOnSurface),
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            message,
            style: Theme.of(context).textTheme.bodyMedium
                ?.copyWith(color: palette.textPrimary),
          ),
        ],
      ),
    );
  }
}
