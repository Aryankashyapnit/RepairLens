import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';

/// Simplified V2 3-tab bottom navigation: Home | Scan | History.
/// Settings is accessed from the top-right gear button on top-level screens.
class RepairLensBottomNav extends StatelessWidget {
  const RepairLensBottomNav({
    required this.currentIndex,
    required this.onTap,
    this.isDarkOverlay = false,
    super.key,
  });

  final int currentIndex;
  final ValueChanged<int> onTap;
  final bool isDarkOverlay;

  @override
  Widget build(BuildContext context) {
    final palette = isDarkOverlay ? RepairLensPalette.dark : context.palette;
    const items = [
      (icon: LucideIcons.home, label: 'Home'),
      (icon: LucideIcons.scan, label: 'Scan'),
      (icon: LucideIcons.history, label: 'History'),
    ];

    return Container(
      decoration: BoxDecoration(
        color: isDarkOverlay
            ? palette.surface.withValues(alpha: 0.94)
            : palette.surface,
        border: Border(top: BorderSide(color: palette.border)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.md,
            vertical: AppSpacing.xs,
          ),
          child: Row(
            children: List.generate(items.length, (index) {
              final item = items[index];
              final isSelected = index == currentIndex;
              final color = isSelected ? palette.primary : palette.textMuted;
              return Expanded(
                child: InkWell(
                  onTap: () => onTap(index),
                  borderRadius: BorderRadius.circular(AppRadii.md),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      vertical: AppSpacing.sm,
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.md,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: isSelected
                                ? palette.primarySoft
                                : Colors.transparent,
                            borderRadius: BorderRadius.circular(AppRadii.pill),
                          ),
                          child: Icon(item.icon, size: 20, color: color),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          item.label,
                          style: Theme.of(context).textTheme.labelMedium
                              ?.copyWith(
                                color: color,
                                fontWeight: isSelected
                                    ? FontWeight.w700
                                    : FontWeight.w500,
                              ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }),
          ),
        ),
      ),
    );
  }
}
