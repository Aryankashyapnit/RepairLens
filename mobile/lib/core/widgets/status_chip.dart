import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';

enum StatusChipKind { confirmed, possible, critical, neutral }

/// Semantic pill badge. Never displays fabricated percentage accuracy scores.
class StatusChip extends StatelessWidget {
  const StatusChip({
    required this.label,
    required this.kind,
    this.icon,
    super.key,
  });

  final String label;
  final StatusChipKind kind;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final (bg, fg, borderColor) = switch (kind) {
      StatusChipKind.confirmed => (
        palette.primarySoft,
        palette.primary,
        palette.primary.withValues(alpha: 0.25),
      ),
      StatusChipKind.possible => (
        palette.warningSurface,
        palette.warningOnSurface,
        palette.warning,
      ),
      StatusChipKind.critical => (
        palette.criticalSurface,
        palette.criticalOnSurface,
        palette.critical.withValues(alpha: 0.5),
      ),
      StatusChipKind.neutral => (
        palette.neutralBadgeBg,
        palette.neutralBadgeText,
        palette.border,
      ),
    };

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm + 2,
        vertical: AppSpacing.xs + 1,
      ),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(AppRadii.pill),
        border: Border.all(color: borderColor),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 13, color: fg),
            const SizedBox(width: 4),
          ],
          Flexible(
            child: Text(
              label,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.labelMedium
                  ?.copyWith(color: fg, fontSize: 11),
            ),
          ),
        ],
      ),
    );
  }
}

class DeviceBadge extends StatelessWidget {
  const DeviceBadge({required this.label, this.icon, super.key});

  final String label;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.xs + 2,
      ),
      decoration: BoxDecoration(
        color: palette.primarySoft,
        borderRadius: BorderRadius.circular(AppRadii.pill),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 14, color: palette.primary),
            const SizedBox(width: 6),
          ],
          Flexible(
            child: Text(
              label,
              style: Theme.of(context).textTheme.labelMedium
                  ?.copyWith(color: palette.primary),
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}
